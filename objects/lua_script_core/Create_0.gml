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

lua_push_log = function(_text, _is_error = false, _keep = undefined) {
	if (is_undefined(_keep)) _keep = _is_error;
	array_push(lua_log, string(_text));
	if (array_length(lua_log) > 200) array_delete(lua_log, 0, 1);
	lua_log_error = _is_error;
	show_debug_message("[lua] " + string(_text));
	log_push(string(_text), {
		color: _is_error ? make_colour_rgb(255, 110, 95) : c_white,
		keep: _keep,
		hold: _is_error ? 8 : 4,
	});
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

/// @description 解析 Lua 返回的 "1\n<结果>" 或 "0\n<错误>"
lua_call_result = function(_tag, _raw) {
	if (!is_string(_raw)) _raw = "0\n" + string(_tag) + " returned nothing";
	var _split = string_pos("\n", _raw);
	if (_split <= 0) return { ok: false, result: undefined, err: _raw };
	var _ok = string_copy(_raw, 1, _split-1) == "1";
	var _payload = string_delete(_raw, 1, _split);
	if (_ok) return { ok: true, result: _payload, err: "" };
	lua_push_log("[" + string(_tag) + "] " + _payload, true);
	return { ok: false, result: undefined, err: _payload };
};

run = function(_script, _action, _ctx = undefined) {
	if (!lua_ready) return { ok: false, result: undefined, err: "lua runtime is not ready" };
	lua_op_session_begin(_script + "." + _action);
	var _raw = lua_state.call("__run", _script, _action, lua_ctx_text(_ctx));
	var _out = lua_call_result(_script + "." + _action, _raw);
	lua_op_session_end(_out.ok);
	return _out;
};

eval = function(_source, _ctx = undefined) {
	if (!lua_ready) return { ok: false, result: undefined, err: "lua runtime is not ready" };
	lua_op_session_begin("scratch");
	var _raw = lua_state.call("__eval", _source, lua_ctx_text(_ctx));
	var _out = lua_call_result("scratch", _raw);
	lua_op_session_end(_out.ok);
	return _out;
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

// 必须先跑完 User Event 1..3 定义好各方法，再跑 User Event 0 建立 lua_apis
event_user(1);
event_user(2);
event_user(3);
event_user(0);

lua_api_build = function() {
	if (!is_struct(lua_state)) return false;
	if (!is_struct(lua_apis)) return false;
	return lua_state.call("__api_mount", lua_apis, lua_api_paths_text(), lua_api_lists_text()) == 1;
};

api_set = function(_name, _value) {
	if (!lua_ready) return false;
	lua_apis[$ _name] = _value;
	return lua_api_build();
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


if (lua_install()) {
	show_debug_message("[lua] core ready");
} else {
	show_debug_message("[lua] init failed, scripting unavailable");
}
