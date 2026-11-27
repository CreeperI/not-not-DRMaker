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

local function _resolve(schema, raw)
	local cfg = {}
	raw = raw or {}
	for key, def in pairs(schema or {}) do
		local t = def.type or "any"
		local want = raw[key]
		local v
		if t == "int" then
			v = math.floor(_number_or(want, def.default))
			v = _clamp(v, def.min, def.max)
		elseif t == "number" then
			v = _number_or(want, def.default)
			v = _clamp(v, def.min, def.max)
		elseif t == "range" then
			local base = tonumber(def.min) or 0
			local step = tonumber(def.step) or 1
			v = _clamp(_number_or(want, def.default), def.min, def.max)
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
	local keys = {}
	for key, d in pairs(schema) do
		if type(d) ~= "table" then error("api.register param definition must be a table: " .. _s(key), 2) end
		local t = d.type or "any"
		if t ~= "int" and t ~= "number" and t ~= "range" and t ~= "bool" and t ~= "string" and t ~= "enum" and t ~= "any" then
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
		keys[#keys + 1] = key
	end
	table.sort(keys)

	local cfg = _resolve(schema, p.saved[id])
	p.bucket[id] = {
		id = id,
		label = label or id,
		desc = desc or "",
		run = func_run,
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

-- ===== 谱面编辑操作队列 =====
-- 一次 API 调用只往队列里塞一行文本，真正改谱面是在 __gml_ops 里按顺序执行。
-- 撤回粒度由 GML 侧决定：默认每个操作一条，batch.begin/commit 包住的算一条。

local _ops = {
	queue = {},
	refs = {},
	mode = "op",
	strict = false,
	lines = true,
	group = false,
	run = false,
	seed = false,
	label = "",
	script = "",
	action = "",
	ver = 1,
}

local _ops_flush

local function _esc(v)
	if type(v) == "number" then return string.format("%.17g", v) end
	local s = tostring(v)
	s = s:gsub("\\", "\\\\")
	s = s:gsub("\t", "\\t")
	s = s:gsub("\r", "\\n")
	s = s:gsub("\n", "\\n")
	return s
end

local function _unesc(s)
	if type(s) ~= "string" then return s end
	return (s:gsub("\\(.)", function(c)
		if c == "t" then return "\t" end
		if c == "n" then return "\n" end
		return c
	end))
end

local function _number(v)
	if type(v) == "number" then
		if v ~= v or v == math.huge or v == -math.huge then return nil end
		return v
	end
	if type(v) == "string" then
		local n = tonumber(v)
		if n == nil or n ~= n or n == math.huge or n == -math.huge then return nil end
		return n
	end
	return nil
end

local _ref_mt = {}
_ref_mt.__index = _ref_mt

function _ref_mt:id()
	local e = _ops_flush(false)
	if e ~= nil then error(e, 0) end
	return self.nid
end

function _ref_mt.__tostring(self)
	if self.nid ~= nil then return "note#" .. tostring(self.nid) end
	return "note#" .. tostring(self.h) .. "?"
end

local function _new_ref()
	local h = #_ops.refs + 1
	local ref = setmetatable({ h = h }, _ref_mt)
	_ops.refs[h] = ref
	return ref
end

local function _ids(v)
	if type(v) == "number" then
		local n = _number(v)
		if n == nil then return nil end
		return _esc(n)
	end
	if type(v) == "table" and getmetatable(v) == _ref_mt then
		if v.nid ~= nil then return _esc(v.nid) end
		return "#" .. tostring(v.h)
	end
	return nil
end

local function _need_run()
	if not _ops.run then
		error("the chart can only be edited from inside a script action", 3)
	end
end

local function _run_line()
	_ops.mode = (__api.mode == "run") and "run" or "op"
	_ops.strict = (__api.strict == true)
	_ops.lines = (__api.lines ~= false)
	return table.concat({
		"#run",
		"mode=" .. _ops.mode,
		"strict=" .. (_ops.strict and "1" or "0"),
		"label=" .. _esc(_ops.label == "" and _ops.script or _ops.label),
		"ver=" .. tostring(_ops.ver),
	}, "\t")
end

local function _seed()
	if not _ops.seed then return end
	_ops.seed = false
	_ops.queue[#_ops.queue + 1] = _run_line()
end

local function _emit(name, fields)
	_seed()
	local ln = 0
	if _ops.lines and _dbg ~= nil then
		local info = _dbg.getinfo(3, "l")
		if info ~= nil then ln = info.currentline or 0 end
	end
	local out = { name }
	for i = 1, #fields do out[#out + 1] = fields[i][1] .. "=" .. fields[i][2] end
	out[#out + 1] = "ln=" .. tostring(ln)
	_ops.queue[#_ops.queue + 1] = table.concat(out, "\t")
end

local function _split(line)
	local out, pos = {}, 1
	while true do
		local at = string.find(line, "\t", pos, true)
		if at == nil then
			out[#out + 1] = string.sub(line, pos)
			return out
		end
		out[#out + 1] = string.sub(line, pos, at - 1)
		pos = at + 1
	end
end

local function _finish_reply(reply)
	if type(reply) ~= "string" then return "the editor did not reply to __gml_ops" end
	local head, rest = string.match(reply, "^([^\r\n]*)\r?\n?(.*)$")
	head = head or ""
	if head == "ok" then
		for line in string.gmatch(rest or "", "[^\r\n]+") do
			local k, h, nid = string.match(line, "^(%a+)\t(%d+)\t(%-?%d+)$")
			if k == "h" then
				local ref = _ops.refs[tonumber(h)]
				if ref ~= nil then ref.nid = tonumber(nid) end
			end
		end
		return nil
	end
	local _, ln, _, msg = string.match(head, "^err\t(%d+)\t(%d+)\t(%a+)\t(.*)$")
	_ops.queue = {}
	_ops.group = false
	if msg == nil then return "script operation failed: " .. tostring(reply) end
	return string.format("%s.lua:%s: %s", _ops.script, ln, msg)
end

function _ops_flush(final)
	if #_ops.queue == 0 and not final and not _ops.seed then return nil end
	_seed()
	local payload = table.concat(_ops.queue, "\n")
	_ops.queue = {}
	return _finish_reply(__gml_ops(_ops.script, _ops.action, payload, final and 1 or 0))
end

local function _qflush()
	local e = _ops_flush(false)
	if e ~= nil then error(e, 0) end
end

local function _ask(name, fields)
	local out = { name }
	fields = fields or {}
	for i = 1, #fields do out[#out + 1] = fields[i][1] .. "=" .. fields[i][2] end
	local text = __gml_query(table.concat(out, "\t"))
	if type(text) ~= "string" then error("the editor did not reply to __gml_query", 0) end
	local lines = {}
	for line in string.gmatch(text, "[^\r\n]+") do lines[#lines + 1] = line end
	if lines[1] ~= "ok" then
		local _, msg = string.match(lines[1] or "", "^err\t(%a+)\t(.*)$")
		error("query failed: " .. tostring(msg or text), 0)
	end
	return lines
end

local function _kvline(line)
	local out = {}
	for _, tok in ipairs(_split(line or "")) do
		local k, v = string.match(tok, "^([^=]+)=(.*)$")
		if k ~= nil then out[k] = _number(v) or _unesc(v) end
	end
	return out
end

local function _noterow(line)
	local f = _split(line)
	return {
		idx = tonumber(f[1]),
		nid = tonumber(f[2]),
		ichi = tonumber(f[3]),
		pos = tonumber(f[4]),
		width = tonumber(f[5]),
		kind = tonumber(f[6]),
		up = _unesc(f[7]),
		oya = tonumber(f[8]),
		dndir = _unesc(f[9]),
		ms = tonumber(f[10]),
		dms = tonumber(f[11]),
	}
end

local function _ops_start(script, action, label)
	_ops.queue = {}
	_ops.refs = {}
	_ops.group = false
	_ops.run = true
	_ops.seed = true
	_ops.script = script
	_ops.action = action
	_ops.label = (label == nil) and "" or label
end

local function _ops_stop()
	_ops.run = false
	_ops.seed = false
	_ops.queue = {}
	_ops.refs = {}
	_ops.group = false
end

function __run(script_id, action_id, ctx_text)
	local bucket = __scripts[script_id]
	if bucket == nil then return "0\nscript is not loaded: " .. _s(script_id) end
	local act = bucket[action_id]
	if act == nil then return "0\naction not found: " .. _s(action_id) end
	local ctx = _kv(ctx_text)
	ctx.script = script_id
	ctx.action = action_id
	ctx.params = act.cfg
	_ops_start(script_id, action_id, act.label)
	local ok, res = _guarded(act.run, ctx, act.cfg)
	if not ok then
		_ops_stop()
		return "0\n" .. tostring(res)
	end
	local e = _ops_flush(true)
	_ops_stop()
	if e ~= nil then return "0\n" .. e end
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
	_ops_start("scratch", "scratch", "Script")
	local ok, res = _guarded(chunk)
	if not ok then
		_ops_stop()
		return "0\n" .. tostring(res)
	end
	local e = _ops_flush(true)
	_ops_stop()
	if e ~= nil then return "0\n" .. e end
	return "1\n" .. _s(res)
end

function __api_set(name, value)
	__api[name] = value
end

-- ===== 脚本作者用的 api.* =====

local api_note = {}

function api_note.add(t)
	_need_run()
	t = t or {}
	local ichi = _number(t.ichi)
	local pos = _number(t.pos)
	local width = (t.width == nil) and 1 or _number(t.width)
	local kind = (t.kind == nil) and 1 or _number(t.kind)
	if ichi == nil then error("note.add: ichi must be a number", 2) end
	if pos == nil then error("note.add: pos must be a number", 2) end
	if width == nil or width < 0 then error("note.add: width must be a non-negative number", 2) end
	if kind == nil or kind < 1 then error("note.add: kind must be a positive number", 2) end
	local ref = _new_ref()
	local fields = {
		{ "h", tostring(ref.h) },
		{ "ichi", _esc(ichi) },
		{ "pos", _esc(pos) },
		{ "width", _esc(width) },
		{ "kind", _esc(kind) },
	}
	if t.up ~= nil then fields[#fields + 1] = { "up", _esc(tostring(t.up)) } end
	if t.dndir ~= nil then fields[#fields + 1] = { "dndir", _esc(tostring(t.dndir)) } end
	if t.oya ~= nil then
		local oya = _ids(t.oya)
		if oya == nil then error("note.add: oya must be a note id or a note reference", 2) end
		fields[#fields + 1] = { "oya", oya }
	end
	_emit("note.add", fields)
	return ref
end

function api_note.set(id, t)
	_need_run()
	local target = _ids(id)
	if target == nil then error("note.set: the first argument must be a note id or a note reference", 2) end
	t = t or {}
	local fields = { { "nid", target } }
	local function put(key, value)
		if value == nil then return end
		local n = _number(value)
		if n == nil then error("note.set: " .. key .. " must be a number", 2) end
		fields[#fields + 1] = { key, _esc(n) }
	end
	put("ichi", t.ichi)
	put("pos", t.pos)
	put("width", t.width)
	put("kind", t.kind)
	if t.up ~= nil then fields[#fields + 1] = { "up", _esc(tostring(t.up)) } end
	if t.dndir ~= nil then fields[#fields + 1] = { "dndir", _esc(tostring(t.dndir)) } end
	if t.oya ~= nil then
		local oya = _ids(t.oya)
		if oya == nil then error("note.set: oya must be a note id or a note reference", 2) end
		fields[#fields + 1] = { "oya", oya }
	end
	if #fields < 2 then error("note.set: no field to change", 2) end
	_emit("note.set", fields)
end

function api_note.del(id)
	_need_run()
	local target = _ids(id)
	if target == nil then error("note.del: the argument must be a note id or a note reference", 2) end
	_emit("note.del", { { "nid", target } })
end

local function api_table_add(op, what)
	return function(time, val)
		_need_run()
		local t = _number(time)
		local v = _number(val)
		if t == nil then error(what .. ": time must be a number", 2) end
		if v == nil then error(what .. ": val must be a number", 2) end
		_emit(op .. ".add", { { "time", _esc(t) }, { "val", _esc(v) } })
	end
end

local function api_table_del(op, what)
	return function(time)
		_need_run()
		local t = _number(time)
		if t == nil then error(what .. ": time must be a number", 2) end
		_emit(op .. ".del", { { "time", _esc(t) } })
	end
end

local api_bpm = { add = api_table_add("bpm", "bpm.add"), del = api_table_del("bpm", "bpm.del") }
local api_sc = { add = api_table_add("sc", "sc.add"), del = api_table_del("sc", "sc.del") }

local api_chart = {}

function api_chart.offset(val)
	_need_run()
	local n = _number(val)
	if n == nil then error("chart.offset: val must be a number", 2) end
	_emit("chart.offset", { { "val", _esc(n) } })
end

function api_chart.beat(val)
	_need_run()
	local n = _number(val)
	if n == nil then error("chart.beat: val must be a number", 2) end
	_emit("chart.beat", { { "val", _esc(n) } })
end

function api_chart.oya(id)
	_need_run()
	local target = _ids(id)
	if target == nil then error("chart.oya: must be a note id, a note reference or 0", 2) end
	_emit("chart.oya", { { "nid", target } })
end

local api_batch = {}

function api_batch.begin(label)
	_need_run()
	if _ops.group then error("batch.begin: a batch is already open", 2) end
	_ops.group = true
	_emit("#begin", { { "label", _esc(label or "") } })
end

function api_batch.commit()
	if not _ops.group then error("batch.commit: no batch is open", 2) end
	_ops.group = false
	_emit("#end", {})
end

function api_batch.cancel()
	if not _ops.group then error("batch.cancel: no batch is open", 2) end
	_ops.group = false
	_emit("#cancel", {})
end

function __api_flush()
	local e = _ops_flush(false)
	if e ~= nil then error(e, 0) end
end

local api_q = {}

function api_q.chart()
	_qflush()
	return _kvline(_ask("chart")[2])
end

function api_q.notes(from, to)
	_qflush()
	local fields = {}
	if from ~= nil then
		local n = _number(from)
		if n == nil then error("q.notes: from must be a number", 2) end
		fields[#fields + 1] = { "from", _esc(n) }
	end
	if to ~= nil then
		local n = _number(to)
		if n == nil then error("q.notes: to must be a number", 2) end
		fields[#fields + 1] = { "to", _esc(n) }
	end
	local lines = _ask("notes", fields)
	local out = {}
	for i = 2, #lines do out[#out + 1] = _noterow(lines[i]) end
	return out
end

function api_q.note(id)
	_qflush()
	local target = _ids(id)
	if target == nil then error("q.note: the argument must be a note id or a note reference", 2) end
	local lines = _ask("note", { { "nid", target } })
	if lines[2] == nil then return nil end
	return _noterow(lines[2])
end

local function api_table_query(name)
	return function()
		_qflush()
		local lines = _ask(name)
		local out = {}
		for i = 2, #lines do
			local f = _split(lines[i])
			out[#out + 1] = { index = tonumber(f[1]), time = tonumber(f[2]), val = tonumber(f[3]) }
		end
		return out
	end
end

api_q.bpm = api_table_query("bpm")
api_q.sc = api_table_query("sc")

function api_q.undo()
	_qflush()
	return _kvline(_ask("undo")[2])
end

function __api_fill_ops()
	__api.note = api_note
	__api.bpm = api_bpm
	__api.sc = api_sc
	__api.chart = api_chart
	__api.batch = api_batch
	__api.q = api_q
	__api.flush = __api_flush
	__api.mode = "op"
	__api.strict = false
	__api.lines = true
	return 1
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

function __api_mount(source)
	__api_source = source
	__api_fill_base()
	__api_fill_ops()
	__api.register = __register
	setmetatable(__api, {
		__index = function(_, key)
			if __api_source == nil then return nil end
			return __api_source[key]
		end
	})
	return 1
end
