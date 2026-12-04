local _dbg = debug

__api = {}
__api_source = nil
__scripts = {}
__pending = nil
__left = 0
__budget = 2000000

local function _s(v)
	if v == nil then return "" end
	if type(v) == "boolean" then
		if v then return "true" else return "false" end
	end
	return tostring(v)
end

local function _kv(text)
	local res = {}
	for line in string.gmatch(text or "", "[^\r\n]+") do
		local k, v = string.match(line, "^([^=]+)=(.*)$")
		if k ~= nil then
			local n = tonumber(v)
			if n ~= nil then v = n end
			res[k] = v
		end
	end
	return res
end

local function _saved(text)
	local res, cur = {}, nil
	for line in string.gmatch(text or "", "[^\r\n]+") do
		local sec = string.match(line, "^%[([^%]]+)%]$")
		if sec ~= nil then
			cur = {}
			res[sec] = cur
		else
			local k, v = string.match(line, "^([^=]+)=(.*)$")
			if k ~= nil and cur ~= nil then cur[k] = v end
		end
	end
	return res
end

local function _clamp(v, lo, hi)
	if type(v) == "number" then
		if lo ~= nil and v < lo then v = lo end
		if hi ~= nil and v > hi then v = hi end
	end
	return v
end

local function _number_or(value, fallback)
	local n = tonumber(value)
	if n == nil then n = tonumber(fallback) end
	if n == nil then n = 0 end
	return n
end

local function _param_number(value, fallback, label, strict)
	if value == nil then return _number_or(value, fallback) end
	local n = tonumber(value)
	if n ~= nil then return n end
	if not strict then return _number_or(value, fallback) end
	if type(value) == "string" and string.match(value, "^%s*$") then
		return _number_or(value, fallback)
	end
	error("parameter \"" .. label .. "\" is not a number: " .. _s(value), 0)
end

local function _check_param(key, d)
	if type(d) ~= "table" then error("api.register param definition must be a table: " .. _s(key), 2) end
	local t = d.type or "any"
	if t ~= "int" and t ~= "number" and t ~= "range" and t ~= "bool" and t ~= "string" and t ~= "enum" and t ~= "beat" and t ~= "nid" and t ~= "any" then
		error("api.register unknown param type: " .. _s(t), 2)
	end
	if t == "enum" and (type(d.values) ~= "table" or #d.values == 0) then
		error("api.register enum param needs a values array: " .. _s(key), 2)
	end
	if t == "range" then
		if tonumber(d.min) == nil or tonumber(d.max) == nil then
			error("api.register range param needs numeric min and max: " .. _s(key), 2)
		end
		if d.step ~= nil and (tonumber(d.step) == nil or tonumber(d.step) <= 0) then
			error("api.register range param needs a positive step: " .. _s(key), 2)
		end
	end
end

local function _param_keys(schema)
	local keys = {}
	if #schema > 0 and type(schema[1]) == "table" and (schema[1].key ~= nil or schema[1].name ~= nil) then
		for i = 1, #schema do
			local d = schema[i]
			local key = d.key or d.name
			if type(key) ~= "string" or key == "" then
				error("api.register array params need a key field (entry #" .. i .. ")", 2)
			end
			if schema[key] ~= nil then error("api.register duplicate param key: " .. key, 2) end
			_check_param(key, d)
			schema[key] = d
			keys[#keys + 1] = key
		end
		for i = #schema, 1, -1 do
			if type(schema[i]) == "table" then schema[i] = nil end
		end
	else
		for key, d in pairs(schema) do
			_check_param(key, d)
			keys[#keys + 1] = key
		end
		table.sort(keys)
	end
	return keys
end

local function _resolve(schema, raw, strict)
	local cfg = {}
	raw = raw or {}
	for key, def in pairs(schema or {}) do
		local t = def.type or "any"
		local want = raw[key]
		local label = _s(def.label or key)
		local v
		if t == "int" then
			v = math.floor(_param_number(want, def.default, label, strict))
			v = _clamp(v, def.min, def.max)
		elseif t == "number" or t == "beat" then
			v = _param_number(want, def.default, label, strict)
			v = _clamp(v, def.min, def.max)
		elseif t == "nid" then
			v = math.floor(_param_number(want, def.default, label, strict))
			v = _clamp(v, def.min, def.max)
		elseif t == "range" then
			local base = tonumber(def.min) or 0
			local step = tonumber(def.step) or 1
			v = _clamp(_param_number(want, def.default, label, strict), def.min, def.max)
			if step > 0 then
				v = base + math.floor((v - base) / step + 0.5) * step
			end
			v = _clamp(v, def.min, def.max)
		elseif t == "bool" then
			if want == nil then
				v = def.default and true or false
			else
				v = (want == "true" or want == "1" or want == 1 or want == true)
			end
		elseif t == "enum" then
			local vals = def.values or {}
			v = nil
			if want ~= nil then
				for i = 1, #vals do
					if _s(vals[i]) == _s(want) then v = vals[i] end
				end
			end
			if v == nil then v = def.default end
		else
			if want == nil then
				v = def.default
			else
				v = tostring(want)
			end
		end
		cfg[key] = v
	end
	return cfg
end

local function _watch()
	__left = __left - 1000
	if __left < 0 then
		error("script exceeded the instruction budget (infinite loop?)", 0)
	end
end

local function _guarded(fn, ...)
	__left = __budget
	_dbg.sethook(_watch, "", 1000)
	local ok, res = pcall(fn, ...)
	_dbg.sethook()
	return ok, res
end

local function _env_index(_, key)
	if key == "api" then return __api end
	return __api[key]
end

function __register(id, label, desc, params, func_run)
	local p = __pending
	if p == nil then error("api.register can only be called while the script is loading", 2) end
	if type(label) == "function" then
		func_run = label
		label, desc, params = nil, nil, nil
	elseif type(desc) == "function" then
		func_run = desc
		desc, params = nil, nil
	elseif type(params) == "function" then
		func_run = params
		params = nil
	end
	if type(id) ~= "string" or id == "" then
		error("api.register expects a non-empty id string as the first argument", 2)
	end
	if type(func_run) ~= "function" then
		error("api.register expects the run function as the last argument", 2)
	end
	if label ~= nil and type(label) ~= "string" then
		error("api.register expects label as a string (second argument)", 2)
	end
	if desc ~= nil and type(desc) ~= "string" then
		error("api.register expects desc as a string (third argument)", 2)
	end
	if params ~= nil and type(params) ~= "table" then
		error("api.register expects params as a table (fourth argument)", 2)
	end
	if p.bucket[id] ~= nil then error("api.register duplicate action id: " .. id, 2) end

	local schema = params or {}
	local keys = _param_keys(schema)

	local raw = p.saved[id]
	local cfg = _resolve(schema, raw)
	p.bucket[id] = {
		id = id,
		label = label or id,
		desc = desc or "",
		run = func_run,
		schema = schema,
		raw = raw,
		cfg = cfg,
	}

	__gml_action(p.script, id, label or id, desc or "")
	for i = 1, #keys do
		local key = keys[i]
		local d = schema[key]
		__gml_param(p.script, id, key, d.type or "any", _s(d.default), _s(d.min), _s(d.max), _s(d.step),
			d.label or key, table.concat(d.values or {}, ","))
	end
	return cfg
end

function __load(script_id, src, saved_text)
	local p = { script = script_id, bucket = {}, saved = _saved(saved_text) }
	__pending = p
	local env = setmetatable({}, { __index = _env_index })
	local chunk, err = load(src, "@" .. script_id .. ".lua", "t", env)
	if chunk == nil then
		__pending = nil
		return "syntax error: " .. tostring(err)
	end
	local ok, e = _guarded(chunk)
	__pending = nil
	if not ok then
		return "runtime error: " .. tostring(e)
	end
	local count = 0
	for _ in pairs(p.bucket) do count = count + 1 end
	if count == 0 then
		return "the script did not register any action"
	end
	__scripts[script_id] = p.bucket
	return ""
end


function __run(script_id, action_id, ctx_text)
	local bucket = __scripts[script_id]
	if bucket == nil then return "0\nscript is not loaded: " .. _s(script_id) end
	local act = bucket[action_id]
	if act == nil then return "0\naction not found: " .. _s(action_id) end
	local okc, cfg = pcall(_resolve, act.schema, act.raw, true)
	if not okc then return "0\n" .. tostring(cfg) end
	local ctx = _kv(ctx_text)
	ctx.script = script_id
	ctx.action = action_id
	ctx.params = cfg
	local ok, res = _guarded(act.run, ctx, cfg)
	if not ok then return "0\n" .. tostring(res) end
	return "1\n" .. _s(res)
end


function __unload(script_id)
	__scripts[script_id] = nil
end

function __eval(src, ctx_text)
	local ctx = _kv(ctx_text)
	ctx.script = "scratch"
	ctx.action = "scratch"
	ctx.params = {}
	_G.ctx = ctx
	_G.api = __api
	local chunk, err = load(src, "@scratch.lua", "t")
	if chunk == nil then return "0\nsyntax error: " .. tostring(err) end
	local ok, res = _guarded(chunk)
	if not ok then return "0\n" .. tostring(res) end
	return "1\n" .. _s(res)
end


function __api_set(name, value)
	__api[name] = value
end

function __api_fill_base()
	local libs = { "string", "math", "table", "utf8" }
	for i = 1, #libs do __api[libs[i]] = _G[libs[i]] end
	local base = { "assert", "error", "ipairs", "pairs", "next", "select", "tonumber", "tostring",
		"type", "pcall", "xpcall", "rawequal", "rawlen", "rawget", "rawset",
		"setmetatable", "getmetatable" }
	for i = 1, #base do
		if _G[base[i]] ~= nil then __api[base[i]] = _G[base[i]] end
	end
	__api.unpack = table.unpack or unpack
	return 1
end

-- ===== 把 GML 侧的 api 表挂进 Lua =====
-- GML 传进来的是 struct of methods 和一份方法路径清单（"note.add" 这种）。
-- 每个方法包一层：GML 侧用返回值 "!代码\t消息" 表示失败，这里翻成 Lua 的 error，
-- 所以脚本报错时行号就是它自己调用 API 的那一行。

local function _wrap_api(path, fn)
	return function(...)
		local res = fn(...)
		if type(res) == "string" and string.sub(res, 1, 1) == "!" then
			local code, msg = string.match(res, "^!([^\t]*)\t(.*)$")
			msg = msg or string.sub(res, 2)
			if code == "ESCRIPT" then error(msg, 2) end
			error(path .. ": " .. msg, 2)
		end
		return res
	end
end

-- 沿路径下钻到父表，返回 (父表, 末段键名, GML 侧的值)
local function _api_walk(name)
	local parts = {}
	for part in string.gmatch(name, "[^%.]+") do parts[#parts + 1] = part end
	if #parts == 0 then return nil end
	local node = __api
	local src = __api_source
	for i = 1, #parts - 1 do
		local key = parts[i]
		local gml = nil
		if src ~= nil then gml = src[key] end
		if type(node[key]) ~= "table" then node[key] = {} end
		node = node[key]
		src = gml
	end
	local key = parts[#parts]
	local gml = nil
	if src ~= nil then gml = src[key] end
	return node, key, gml
end

local function _api_path(name)
	local node, key, gml = _api_walk(name)
	if node == nil then return end
	if gml ~= nil then node[key] = _wrap_api(name, gml) end
end

-- 名单类：GML 侧给一段换行分隔的文本，这里转成 Lua 数组
local function _api_list(name)
	local node, key, gml = _api_walk(name)
	if node == nil then return end
	local list = {}
	if type(gml) == "string" then
		for item in string.gmatch(gml, "[^\r\n]+") do list[#list + 1] = item end
	end
	node[key] = list
end

function __api_mount(source, names, lists)
	__api_source = source
	__api_fill_base()
	__api.register = __register
	setmetatable(__api, {
		__index = function(_, key)
			if __api_source == nil then return nil end
			return __api_source[key]
		end
	})
	for name in string.gmatch(names or "", "[^\r\n]+") do
		_api_path(name)
	end
	for name in string.gmatch(lists or "", "[^\r\n]+") do
		_api_list(name)
	end
	return 1
end
