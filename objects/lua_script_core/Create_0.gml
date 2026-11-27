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

lua_emit_param = function(_script, _action, _key, _type, _def, _min, _max, _step, _label, _values) {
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
		step: string(_step),
		label: string(_label),
		values: string(_values),
	});
	_action_meta.params = _list;
};

lua_saved_text = function(_script) {
	var _text = "";
	var _script_saved = lua_saved[$ _script];
	if (!is_struct(_script_saved)) return _text;
	var _actions = variable_struct_get_names(_script_saved);
	array_sort(_actions, true);
	for (var _i = 0; _i < array_length(_actions); _i++) {
		var _action = _actions[_i];
		var _values = _script_saved[$ _action];
		if (!is_struct(_values)) continue;
		_text += "[" + _action + "]\n";
		var _keys = variable_struct_get_names(_values);
		array_sort(_keys, true);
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
	if (array_length(actions(_script)) == 0) {
		_error = "no action was registered (the lua->gml callback did not arrive)";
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
	var _ok = string_copy(_raw, 1, _split-1) == "1";
	var _payload = string_delete(_raw, 1, _split);
	if (_ok) return { ok: true, result: _payload, err: "" };
	lua_push_log("[" + _script + "." + _action + "] " + _payload, true);
	return { ok: false, result: undefined, err: _payload };
};

eval = function(_source, _ctx = undefined) {
	if (!lua_ready) return { ok: false, result: undefined, err: "lua runtime is not ready" };
	var _raw = lua_state.call("__eval", _source, lua_ctx_text(_ctx));
	if (!is_string(_raw)) _raw = "0\neval returned nothing";
	var _split = string_pos("\n", _raw);
	if (_split <= 0) return { ok: false, result: undefined, err: _raw };
	var _ok = string_copy(_raw, 1, _split-1) == "1";
	var _payload = string_delete(_raw, 1, _split);
	if (_ok) return { ok: true, result: _payload, err: "" };
	lua_push_log("[scratch] " + _payload, true);
	return { ok: false, result: undefined, err: _payload };
};

actions = function(_script) {
	var _out = [];
	var _script_meta = lua_meta[$ _script];
	if (!is_struct(_script_meta)) return _out;
	var _ids = variable_struct_get_names(_script_meta);
	array_sort(_ids, true);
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

//api init
event_user(0);
event_user(1);
event_user(2);
event_user(3);
lua_op_build_handlers();

lua_api_build = function() {
	if (!is_struct(lua_state)) return false;
	if (!is_struct(lua_apis)) return false;
	return lua_state.call("__api_mount", lua_apis) == 1;
};

api_set = function(_name, _value) {
	if (!lua_ready) return false;
	lua_apis[$ _name] = _value;
	return true;
};

lua_runtime_path = global.EXTERNAL_TOOLS_PATH+"core/lua_runtime.lua";

lua_read_runtime = function() {
	if (!file_exists(lua_runtime_path)) return "";
	var _bin = file_bin_open(lua_runtime_path, 0);
	if (_bin < 0) return "";
	var _size = file_bin_size(_bin);
	if (_size <= 0) {
		file_bin_close(_bin);
		return "";
	}
	var _buf = buffer_create(_size+1, buffer_grow, 1);
	for (var _i = 0; _i < _size; _i++) {
		var _byte = file_bin_read_byte(_bin);
		if (_byte < 0) break;
		buffer_write(_buf, buffer_u8, _byte);
	}
	file_bin_close(_bin);
	buffer_write(_buf, buffer_u8, 0);
	buffer_seek(_buf, buffer_seek_start, 0);
	var _src = buffer_read(_buf, buffer_text);
	buffer_delete(_buf);
	return _src;
};

lua_install = function() {
	lua_ready = false;
	var _state = new LuaState();
	lua_state = _state;
	_state.set("__gml_action", method(self, lua_emit_action));
	_state.set("__gml_param", method(self, lua_emit_param));
	_state.set("__gml_ops", method(self, lua_op_recv));
	_state.set("__gml_query", method(self, lua_op_query));
	var _runtime_source = lua_read_runtime();
	if (_runtime_source == "") {
		lua_push_log("lua runtime file missing: " + lua_runtime_path, true);
		return false;
	}
	var _old_handler = global.g_lua_error_handler;
	global.lua_install_error = "";
	global.g_lua_error_handler = function(_state_arg, _text) { global.lua_install_error = string(_text); };
	_state.addCode(_runtime_source);
	global.g_lua_error_handler = _old_handler;
	if (global.lua_install_error != "") {
		lua_push_log("lua runtime install failed: " + global.lua_install_error, true);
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
api.register("demo", "Demo action", "Logs the context and echoes the configured tag", {
	times = { type = "int", default = 2, label = "repeat count" },
	tag = { type = "string", default = "hi", label = "prefix" },
	amount = { type = "range", default = 0.5, min = 0, max = 1, step = 0.25, label = "amount" },
}, function(ctx, cfg)
	local parts = {}
	for i = 1, cfg.times do parts[i] = cfg.tag .. i end
	api.log("cursor=" .. tostring(ctx.cursor) .. " lane=" .. tostring(ctx.lane))
	return table.concat(parts, ",")
end)

api.register("noop", "No-op", "Does nothing", nil, function(ctx) return "nothing" end)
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
