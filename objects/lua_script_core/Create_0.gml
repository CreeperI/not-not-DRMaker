persistent = true;

if (!variable_global_exists("g_apollo_trouble") || global.g_apollo_trouble) {
	show_debug_message("[lua] apollo not initialized, core skipped");
	exit;
}

lua_state = undefined;
lua_ready = false;
lua_log = [];
lua_log_error = false;
lua_saved = {};
lua_meta = {};
global.lua_scripts = self;

lua_push_log = function(_text, _is_error = false) {
	array_push(lua_log, string(_text));
	if (array_length(lua_log) > 200) array_delete(lua_log, 0, 1);
	lua_log_error = _is_error;
	show_debug_message("[lua] " + string(_text));
};

lua_push_warn = function(_text) {
	lua_push_log(string(_text), true);
};

lua_emit_action = function(_script, _action, _label, _desc) {
	var _script_meta = lua_meta[$ _script];
	if (!is_struct(_script_meta)) {
		_script_meta = {};
		lua_meta[$ _script] = _script_meta;
	}
	_script_meta[$ _action] = { label: string(_label), desc: string(_desc), params: [] };
};

lua_emit_param = function(_script, _action, _key, _type, _def, _min, _max, _label, _values) {
	var _script_meta = lua_meta[$ _script];
	if (!is_struct(_script_meta)) return;
	var _action_meta = _script_meta[$ _action];
	if (!is_struct(_action_meta)) return;
	var _list = _action_meta.params;
	array_push(_list, {
		key: string(_key),
		kind: string(_type),
		def: string(_def),
		lo: string(_min),
		hi: string(_max),
		label: string(_label),
		values: string(_values),
	});
	_action_meta.params = _list;
};

lua_saved_text = function(_script) {
	var _text = "";
	var _script_saved = lua_saved[$ _script];
	if (!is_struct(_script_saved)) return _text;
	var _actions = array_sort(variable_struct_get_names(_script_saved), true);
	for (var _i = 0; _i < array_length(_actions); _i++) {
		var _action = _actions[_i];
		var _values = _script_saved[$ _action];
		if (!is_struct(_values)) continue;
		_text += "[" + _action + "]\n";
		var _keys = array_sort(variable_struct_get_names(_values), true);
		for (var _j = 0; _j < array_length(_keys); _j++) {
			_text += _keys[_j] + "=" + string(_values[$ _keys[_j]]) + "\n";
		}
	}
	return _text;
};

lua_ctx_text = function(_ctx) {
	var _text = "";
	if (!is_struct(_ctx)) return _text;
	var _keys = variable_struct_get_names(_ctx);
	for (var _i = 0; _i < array_length(_keys); _i++) {
		var _value = _ctx[$ _keys[_i]];
		if (is_struct(_value) || is_array(_value) || is_method(_value)) continue;
		_text += _keys[_i] + "=" + string(_value) + "\n";
	}
	return _text;
};

compile = function(_script, _source) {
	if (!lua_ready) return { ok: false, err: "lua runtime is not ready" };
	lua_meta[$ _script] = {};
	var _error = lua_state.call("__load", _script, _source, lua_saved_text(_script));
	if (!is_string(_error)) _error = "compile returned nothing";
	if (_error != "") {
		lua_push_log("[" + _script + "] " + _error, true);
		return { ok: false, err: _error };
	}
	return { ok: true, err: "" };
};

run = function(_script, _action, _ctx = undefined) {
	if (!lua_ready) return { ok: false, result: undefined, err: "lua runtime is not ready" };
	var _raw = lua_state.call("__run", _script, _action, lua_ctx_text(_ctx));
	if (!is_string(_raw)) _raw = "0\nrun returned nothing";
	var _split = string_pos("\n", _raw);
	if (_split <= 0) return { ok: false, result: undefined, err: _raw };
	var _ok = string_copy(_raw, 1, _split - 1) == "1";
	var _payload = string_delete(_raw, 1, _split);
	if (_ok) return { ok: true, result: _payload, err: "" };
	lua_push_log("[" + _script + "." + _action + "] " + _payload, true);
	return { ok: false, result: undefined, err: _payload };
};

actions = function(_script) {
	var _out = [];
	var _script_meta = lua_meta[$ _script];
	if (!is_struct(_script_meta)) return _out;
	var _ids = array_sort(variable_struct_get_names(_script_meta), true);
	for (var _i = 0; _i < array_length(_ids); _i++) {
		var _action_meta = _script_meta[$ _ids[_i]];
		if (!is_struct(_action_meta)) continue;
		array_push(_out, { aid: _ids[_i], label: _action_meta.label, desc: _action_meta.desc });
	}
	return _out;
};

params = function(_script, _action) {
	var _script_meta = lua_meta[$ _script];
	if (!is_struct(_script_meta)) return [];
	var _action_meta = _script_meta[$ _action];
	if (!is_struct(_action_meta)) return [];
	return _action_meta.params;
};

get_param = function(_script, _action, _key) {
	var _script_saved = lua_saved[$ _script];
	if (!is_struct(_script_saved)) return undefined;
	var _values = _script_saved[$ _action];
	if (!is_struct(_values)) return undefined;
	if (!variable_struct_exists(_values, _key)) return undefined;
	return _values[$ _key];
};

set_param = function(_script, _action, _key, _value) {
	var _script_saved = lua_saved[$ _script];
	if (!is_struct(_script_saved)) {
		_script_saved = {};
		lua_saved[$ _script] = _script_saved;
	}
	var _values = _script_saved[$ _action];
	if (!is_struct(_values)) {
		_values = {};
		_script_saved[$ _action] = _values;
	}
	_values[$ _key] = _value;
};

unload = function(_script) {
	variable_struct_remove(lua_meta, _script);
	if (lua_ready) lua_state.call("__unload", _script);
};

lua_api_version = "1";

lua_api_log = function(_text = "") {
	lua_push_log(string(_text), false);
};

lua_api_warn = function(_text = "") {
	lua_push_log(string(_text), true);
};

lua_api_print = function() {
	var _text = "";
	for (var _i = 0; _i < argument_count; _i++) {
		if (_i > 0) _text += " ";
		_text += string(argument[_i]);
	}
	lua_push_log(_text, false);
};

lua_api_build = function() {
	if (!is_struct(lua_state)) return false;
	if (lua_state.call("__api_fill_base") != 1) return false;
	lua_state.call("__api_set", "version", lua_api_version);
	lua_state.call("__api_set", "log", lua_api_log);
	lua_state.call("__api_set", "warn", lua_api_warn);
	lua_state.call("__api_set", "print", lua_api_print);
	return true;
};

api_set = function(_name, _value) {
	if (!lua_ready) return false;
	lua_state.call("__api_set", _name, _value);
	return true;
};

lua_runtime = @'
local _dbg = debug

__api = {}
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

local function _resolve(schema, raw)
	local cfg = {}
	raw = raw or {}
	for key, def in pairs(schema or {}) do
		local t = def.type or "any"
		local want = raw[key]
		local v
		if want == nil then
			v = def.default
		elseif t == "int" then
			v = math.floor(tonumber(want) or def.default or 0)
		elseif t == "number" then
			v = tonumber(want) or def.default or 0
		elseif t == "bool" then
			v = (want == "true" or want == "1" or want == 1 or want == true)
		elseif t == "enum" then
			local vals = def.values or {}
			v = nil
			for i = 1, #vals do
				if _s(vals[i]) == _s(want) then v = vals[i] end
			end
			if v == nil then v = def.default end
		else
			v = tostring(want)
		end
		if t == "int" or t == "number" then
			v = _clamp(v, def.min, def.max)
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

function __register(def)
	local p = __pending
	if p == nil then error("api.register can only be called while the script is loading", 2) end
	if type(def) ~= "table" then error("api.register expects a table", 2) end
	if type(def.run) ~= "function" then error("api.register is missing the run function", 2) end
	local aid = def.id
	if type(aid) ~= "string" or aid == "" then error("api.register is missing id", 2) end
	if p.bucket[aid] ~= nil then error("api.register duplicate action id: " .. aid, 2) end

	local params = def.params or {}
	local keys = {}
	for key, d in pairs(params) do
		if type(d) ~= "table" then error("api.register param definition must be a table: " .. _s(key), 2) end
		local t = d.type or "any"
		if t ~= "int" and t ~= "number" and t ~= "bool" and t ~= "string" and t ~= "enum" and t ~= "any" then
			error("api.register unknown param type: " .. _s(t), 2)
		end
		if t == "enum" and (type(d.values) ~= "table" or #d.values == 0) then
			error("api.register enum param needs a values array: " .. _s(key), 2)
		end
		keys[#keys + 1] = key
	end
	table.sort(keys)

	local cfg = _resolve(params, p.saved[aid])
	p.bucket[aid] = {
		id = aid,
		label = def.label or aid,
		desc = def.desc or "",
		run = def.run,
		cfg = cfg,
	}

	__gml_action(p.script, aid, def.label or aid, def.desc or "")
	for i = 1, #keys do
		local key = keys[i]
		local d = params[key]
		__gml_param(p.script, aid, key, d.type or "any", _s(d.default), _s(d.min), _s(d.max), d.label or key, table.concat(d.values or {}, ","))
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
	local ctx = _kv(ctx_text)
	ctx.script = script_id
	ctx.action = action_id
	ctx.params = act.cfg
	local ok, res = _guarded(act.run, ctx, act.cfg)
	if not ok then return "0\n" .. tostring(res) end
	return "1\n" .. _s(res)
end

function __unload(script_id)
	__scripts[script_id] = nil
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

__api.register = __register
';

lua_install = function() {
	lua_ready = false;
	var _state = new LuaState();
	lua_state = _state;
	_state.set("__gml_action", lua_emit_action);
	_state.set("__gml_param", lua_emit_param);
	var _old_handler = global.g_lua_error_handler;
	var _error = "";
	global.g_lua_error_handler = function(_state_arg, _text) { _error = string(_text); };
	_state.addCode(lua_runtime);
	global.g_lua_error_handler = _old_handler;
	if (_error != "") {
		lua_push_log("lua runtime install failed: " + _error, true);
		return false;
	}
	if (!lua_api_build()) {
		lua_push_log("lua api build failed", true);
		return false;
	}
	lua_ready = true;
	return true;
};

lua_selftest = function() {
	var _source = @'
api.register{
	id = "demo",
	label = "Demo action",
	params = {
		times = { type = "int", default = 2, min = 1, max = 5, label = "repeat count" },
		tag = { type = "string", default = "hi", label = "prefix" },
	},
	run = function(ctx, cfg)
		local parts = {}
		for i = 1, cfg.times do parts[i] = cfg.tag .. i end
		api.log("cursor=" .. tostring(ctx.cursor) .. " lane=" .. tostring(ctx.lane))
		return table.concat(parts, ",")
	end,
}

api.register{
	id = "noop",
	label = "No-op",
	run = function(ctx) return "nothing" end,
}
';
	var _out = compile("demo", _source);
	if (!_out.ok) {
		lua_push_log("selftest: compile failed: " + _out.err, true);
		return false;
	}
	var _actions = actions("demo");
	lua_push_log("selftest: actions=" + string(array_length(_actions)));
	for (var _i = 0; _i < array_length(_actions); _i++) {
		lua_push_log("selftest: action " + _actions[_i].aid + " / " + _actions[_i].label);
	}
	var _params = params("demo", "demo");
	for (var _j = 0; _j < array_length(_params); _j++) {
		var _param = _params[_j];
		lua_push_log("selftest: param " + _param.key + " kind=" + _param.kind + " default=" + _param.def + " label=" + _param.label);
	}
	set_param("demo", "demo", "times", 3);
	set_param("demo", "demo", "tag", "x");
	if (!compile("demo", _source).ok) {
		lua_push_log("selftest: recompile with saved values failed", true);
		return false;
	}
	var _run = run("demo", "demo", { cursor: 12.5, lane: 3 });
	if (!_run.ok) {
		lua_push_log("selftest: run failed: " + _run.err, true);
		return false;
	}
	lua_push_log("selftest: result=" + _run.result);
	var _missing = run("demo", "missing", {});
	lua_push_log("selftest: missing action: " + _missing.err);
	unload("demo");
	lua_push_log("selftest: done");
	return true;
};

if (lua_install()) {
	show_debug_message("[lua] core ready");
} else {
	show_debug_message("[lua] init failed, scripting unavailable");
}
