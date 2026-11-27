//api_ops_core
lua_op_ver = 1;
lua_op_max = 100000;
lua_op_handlers = {};
lua_op_handle = [];
lua_op_handle_sent = 0;
lua_op_pending = [];
lua_op_index = undefined;
lua_op_touched = 0;
lua_op_mode = "op";
lua_op_strict = false;
lua_op_group = false;
lua_op_txn = false;
lua_op_label = "Script";
lua_op_run_label = "Script";
lua_op_serial = 0;
lua_op_code = "";
lua_op_msg = "";

lua_op_fail = function(_code, _msg) {
	lua_op_code = string(_code);
	lua_op_msg = string(_msg);
	return false;
};

lua_op_touch = function(_bits) {
	lua_op_touched = lua_op_touched | _bits;
};

lua_op_result = function(_code, _idx, _ln, _msg) {
	var _text = string(_msg);
	_text = string_replace_all(_text, "\t", " ");
	_text = string_replace_all(_text, "\n", " ");
	return "err\t" + string(_idx) + "\t" + string(_ln) + "\t" + string(_code) + "\t" + _text;
};

lua_op_escape = function(_text) {
	var _out = string_replace_all(string(_text), "\\", "\\\\");
	_out = string_replace_all(_out, "\t", "\\t");
	_out = string_replace_all(_out, "\n", "\\n");
	return _out;
};

lua_op_unescape = function(_text) {
	if (string_pos("\\", _text) <= 0) return _text;
	var _out = "";
	var _len = string_length(_text);
	for (var _i = 1; _i <= _len; _i += 1) {
		var _c = string_char_at(_text, _i);
		if (_c == "\\" && _i < _len) {
			_i += 1;
			_c = string_char_at(_text, _i);
			if (_c == "t") _c = "\t";
			else if (_c == "n") _c = "\n";
		}
		_out += _c;
	}
	return _out;
};

/// @description 一行的解析结果：[0] = 操作名，[1] = 参数字典（键是字符串，值未转义）
lua_op_parse = function(_line) {
	var _parts = string_split(_line, "\t");
	var _args = {};
	for (var _i = 1; _i < array_length(_parts); _i += 1) {
		var _tok = _parts[_i];
		var _eq = string_pos("=", _tok);
		if (_eq <= 1) continue;
		_args[$ string_copy(_tok, 1, _eq-1)] = lua_op_unescape(string_delete(_tok, 1, _eq));
	}
	return [_parts[0], _args];
};

lua_op_num_ex = function(_text) {
	if (!is_string(_text) || _text == "") return undefined;
	var _digits = _text;
	_digits = string_replace_all(_digits, "-", "");
	_digits = string_replace_all(_digits, "+", "");
	_digits = string_replace_all(_digits, ".", "");
	_digits = string_replace_all(_digits, "e", "");
	_digits = string_replace_all(_digits, "E", "");
	if (_digits == "" || string_digits(_digits) != _digits) return undefined;
	var _value = real(_text);
	if (is_nan(_value) || is_infinity(_value)) return undefined;
	return _value;
};

lua_op_num = function(_args, _key, _def = undefined) {
	if (!variable_struct_exists(_args, _key)) return _def;
	return lua_op_num_ex(_args[$ _key]);
};

lua_op_str = function(_args, _key, _def = "") {
	if (!variable_struct_exists(_args, _key)) return _def;
	return _args[$ _key];
};

/// @description 音符引用解析：裸数字是 nid，"#n" 是本次运行的第 n 个新建音符句柄
lua_op_target = function(_args, _key) {
	if (!variable_struct_exists(_args, _key)) return undefined;
	var _text = _args[$ _key];
	if (string_char_at(_text, 1) == "#") {
		var _h = lua_op_num_ex(string_delete(_text, 1, 1));
		if (is_undefined(_h) || _h < 1 || _h > array_length(lua_op_handle)) return undefined;
		var _nid = lua_op_handle[_h-1];
		if (_nid < 0) return undefined;
		return _nid;
	}
	return lua_op_num_ex(_text);
};

lua_op_handle_set = function(_h, _nid) {
	while (array_length(lua_op_handle) < _h) array_push(lua_op_handle, -1);
	lua_op_handle[_h-1] = _nid;
};

/// @description 允许"父音符还没建出来"的引用：先记下句柄，冲刷结束时统一回填。
///              只给 note.add 用 —— 别的操作必须引用已经存在的音符。
/// @returns {struct} { nid, h }；h 非 0 表示待回填的句柄
lua_op_ref = function(_args, _key) {
	if (!variable_struct_exists(_args, _key)) return undefined;
	var _text = _args[$ _key];
	if (string_char_at(_text, 1) == "#") {
		var _h = lua_op_num_ex(string_delete(_text, 1, 1));
		if (is_undefined(_h) || _h < 1) return undefined;
		if (_h <= array_length(lua_op_handle) && lua_op_handle[_h-1] >= 0) {
			return { nid: lua_op_handle[_h-1], h: 0 };
		}
		return { nid: 0, h: _h };
	}
	var _nid = lua_op_num_ex(_text);
	if (is_undefined(_nid)) return undefined;
	return { nid: _nid, h: 0 };
};

lua_op_resolve_pending = function() {
	for (var _i = 0; _i < array_length(lua_op_pending); _i += 1) {
		var _p = lua_op_pending[_i];
		var _n = _p.n;
		lua_op_pending[_i] = undefined;
		if (!is_struct(_n) || _n.nid < 0) continue;
		var _h = _p.h;
		if (_h >= 1 && _h <= array_length(lua_op_handle) && lua_op_handle[_h-1] >= 0) {
			_n.oya = lua_op_handle[_h-1];
		} else {
			_n.oya = 0;
		}
	}
	lua_op_pending = [];
};

lua_op_kind_max = function() {
	if (!instance_exists(maker)) return 27;
	return array_length(maker.onpu_text) - 1;
};

lua_op_kind_ok = function(_kind) {
	if (is_undefined(_kind)) return false;
	return (_kind >= 1 && _kind == floor(_kind) && _kind <= lua_op_kind_max());
};

lua_op_index_build = function() {
	lua_op_index = {};
	if (!instance_exists(maker)) return;
	var _idx = lua_op_index;
	with (maker) {
		for (var _i = 0; _i < array_length(note_list); _i += 1) {
			var _n = note_list[_i];
			if (is_struct(_n) && _n.nid >= 0) _idx[$ string(_n.nid)] = _n;
		}
	}
};

lua_op_find = function(_nid) {
	if (!is_struct(lua_op_index)) lua_op_index_build();
	if (!is_struct(lua_op_index)) return undefined;
	var _n = lua_op_index[$ string(_nid)];
	if (!is_struct(_n) || _n.nid != _nid) return undefined;
	return _n;
};

lua_op_begin_run = function(_args, _script, _action) {
	if (lua_op_txn) {
		undo_commit();
		lua_op_txn = false;
	}
	lua_op_group = false;
	lua_op_handle = [];
	lua_op_handle_sent = 0;
	lua_op_pending = [];
	lua_op_index = undefined;
	lua_op_touched = 0;
	lua_op_code = "";
	lua_op_msg = "";
	lua_op_mode = lua_op_str(_args, "mode", "op");
	lua_op_strict = (lua_op_num(_args, "strict", 0) != 0);
	lua_op_label = lua_op_str(_args, "label", string(_script) + "." + string(_action));
	lua_op_run_label = lua_op_label;
	var _ver = lua_op_num(_args, "ver", 0);
	if (_ver != lua_op_ver) {
		return lua_op_result("EVER", 0, 0, "protocol version mismatch: lua " + string(_ver) + " / gml " + string(lua_op_ver));
	}
	if (!is_struct(global.undo)) return lua_op_result("EUNDO", 0, 0, "undo stack is not initialized");
	if (maker.play) return lua_op_result("EPLAY", 0, 0, "the chart cannot be edited while playing");
	if (is_struct(maker.drag_note)) return lua_op_result("EBUSY", 0, 0, "the chart cannot be edited while a note is being dragged");
	lua_op_serial = global.undo.serial;
	return "";
};

lua_op_group_begin = function(_args) {
	if (lua_op_group) return lua_op_result("EBATCH", 0, 0, "batch.begin: a batch is already open");
	if (lua_op_txn) {
		undo_commit();
		lua_op_txn = false;
	}
	lua_op_group = true;
	var _label = lua_op_str(_args, "label", "");
	if (_label != "") lua_op_label = _label;
	undo_begin(lua_op_label, true);
	lua_op_txn = true;
	return "";
};

lua_op_group_end = function() {
	if (!lua_op_group) return lua_op_result("EBATCH", 0, 0, "batch.end: no batch is open");
	if (lua_op_txn) {
		undo_commit();
		lua_op_txn = false;
	}
	lua_op_group = false;
	lua_op_label = lua_op_run_label;
	return "";
};

lua_op_group_cancel = function() {
	if (lua_op_txn) {
		undo_rollback();
		lua_op_txn = false;
	}
	lua_op_group = false;
};

lua_op_begin_step = function() {
	if (lua_op_group || lua_op_mode == "run") {
		if (!lua_op_txn) {
			undo_begin(lua_op_label, true);
			lua_op_txn = true;
		}
		return;
	}
	undo_begin(lua_op_label, true);
	lua_op_txn = true;
};

lua_op_end_step = function() {
	if (lua_op_group || lua_op_mode == "run") return;
	undo_commit();
	lua_op_txn = false;
};

/// @description 把本次运行已经提交的撤回条目全部倒回来（strict 模式出错时用）
lua_op_unwind = function() {
	var _u = global.undo;
	if (!is_struct(_u)) return;
	while (array_length(_u.stack) > 0) {
		var _last = array_length(_u.stack) - 1;
		var _t = _u.stack[_last];
		if (!is_struct(_t) || _t.serial <= lua_op_serial) break;
		array_delete(_u.stack, _last, 1);
		undo_apply(_t, false);
	}
	_u.redo = [];
};

lua_op_step_fail = function() {
	if (lua_op_txn) {
		undo_rollback();
		lua_op_txn = false;
	}
	lua_op_group = false;
	if (lua_op_strict) lua_op_unwind();
};

lua_op_finish_run = function() {
	lua_op_group = false;
	if (lua_op_txn) {
		undo_commit();
		lua_op_txn = false;
	}
};

lua_op_refresh = function() {
	var _touched = lua_op_touched;
	if (_touched == 0) return;
	lua_op_touched = 0;
	if ((_touched & 4) != 0 && instance_exists(maker)) {
		with (maker) {
			bpm_narabi();
			sc_narabi();
		}
	}
	chart_refresh((_touched & 6) != 0);
};

/// @description 执行一批操作。由 Lua 侧 __gml_ops 调用。
/// @param _final 1 = 这次运行的最后一次冲刷，收口批次并重算派生数据
/// @returns {string} "ok" + 句柄行，或 "err\t<op>\t<line>\t<code>\t<msg>"
lua_op_recv = function(_script, _action, _payload, _final) {
	if (!instance_exists(maker)) return lua_op_result("ENOMAKER", 0, 0, "no editor instance");
	var _lines = string_split(string(_payload), "\n");
	if (array_length(_lines) > lua_op_max + 8) {
		return lua_op_result("EBIG", 0, 0, "too many operations in one flush: " + string(array_length(_lines)));
	}
	var _finalize = (_final != 0);
	var _index = 0;
	var _control = "";
	var _name, _args, _ln, _handler, _ok;
	for (var _i = 0; _i < array_length(_lines); _i += 1) {
		var _line = _lines[_i];
		if (_line == "") continue;
		var _parsed = lua_op_parse(_line);
		_name = _parsed[0];
		_args = _parsed[1];
		if (_name == "#run") {
			_control = lua_op_begin_run(_args, _script, _action);
			if (_control != "") return _control;
			continue;
		}
		if (_name == "#begin") {
			_control = lua_op_group_begin(_args);
			if (_control != "") return _control;
			continue;
		}
		if (_name == "#end") {
			_control = lua_op_group_end();
			if (_control != "") return _control;
			continue;
		}
		if (_name == "#cancel") {
			lua_op_group_cancel();
			continue;
		}
		_index += 1;
		_ln = lua_op_num(_args, "ln", 0);
		_handler = lua_op_handlers[$ _name];
		if (!is_method(_handler)) return lua_op_result("EOP", _index, _ln, "unknown operation: " + string(_name));
		lua_op_code = "";
		lua_op_msg = "";
		lua_op_begin_step();
		_ok = false;
		try {
			_ok = _handler(_args);
		} catch (_e) {
			lua_op_fail("EOP", string(_name) + " crashed: " + string(_e.message));
			_ok = false;
		}
		if (_ok) {
			lua_op_end_step();
			continue;
		}
		lua_op_step_fail();
		lua_op_resolve_pending();
		lua_op_refresh();
		if (lua_op_code == "") lua_op_fail("EOP", "operation " + string(_name) + " failed");
		return lua_op_result(lua_op_code, _index, _ln, lua_op_msg);
	}
	if (_finalize) lua_op_finish_run();
	lua_op_resolve_pending();
	lua_op_refresh();
	var _out = ["ok"];
	for (var _h = lua_op_handle_sent; _h < array_length(lua_op_handle); _h += 1) {
		array_push(_out, "h\t" + string(_h+1) + "\t" + string(lua_op_handle[_h]));
	}
	lua_op_handle_sent = array_length(lua_op_handle);
	return string_join_ext("\n", _out);
};
