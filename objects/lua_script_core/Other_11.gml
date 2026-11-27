//api_state
lua_op_session = false;
lua_op_mode = "op";
lua_op_strict = false;
lua_op_group = false;
lua_op_txn = false;
lua_op_label = "Script";
lua_op_run_label = "Script";
lua_op_serial = 0;
lua_op_touched = 0;
lua_op_index = undefined;

/// @description API 失败时的返回值：Lua 侧包装层看到 "!" 开头就会 error()，
///              所以 GML 这边永远不抛异常（异常会被 Apollo 的 catch 吞掉，脚本还会继续跑）。
lua_api_err = function(_code, _msg) {
	var _text = string(_msg);
	_text = string_replace_all(_text, "\t", " ");
	_text = string_replace_all(_text, "\n", " ");
	return "!" + string(_code) + "\t" + _text;
};

/// @description Lua 传过来的数只可能是 real / int64，这里排除掉别的类型
lua_api_isnum = function(_value) {
	if (is_undefined(_value) || is_bool(_value) || is_string(_value)) return false;
	if (is_struct(_value) || is_array(_value) || is_method(_value)) return false;
	return !is_nan(_value) && !is_infinity(_value);
};

lua_api_check = function() {
	if (!lua_op_session) return lua_api_err("ESESSION", "the editor API can only be used inside an action");
	if (!instance_exists(maker)) return lua_api_err("ENOMAKER", "no editor instance");
	return "";
};

lua_api_check_edit = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	if (maker.play) return lua_api_err("EPLAY", "the chart cannot be edited while playing");
	if (is_struct(maker.drag_note)) return lua_api_err("EBUSY", "the chart cannot be edited while a note is being dragged");
	return "";
};

lua_api_kind_max = function() {
	if (!instance_exists(maker)) return 27;
	return array_length(maker.onpu_text) - 1;
};

lua_api_kind_ok = function(_kind) {
	if (!lua_api_isnum(_kind)) return false;
	return (_kind >= 1 && _kind == floor(_kind) && _kind <= lua_api_kind_max());
};

lua_op_touch = function(_bits) {
	lua_op_touched = lua_op_touched | _bits;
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

/// @description 按 nid 取音符（一次运行内只建一次索引，避免每个操作都线性扫）
lua_op_find = function(_nid) {
	if (!is_struct(lua_op_index)) lua_op_index_build();
	if (!is_struct(lua_op_index)) return undefined;
	var _n = lua_op_index[$ string(_nid)];
	if (!is_struct(_n) || _n.nid != _nid) return undefined;
	return _n;
};

/// @description 一次脚本运行 = 一个会话：期间所有 API 调用都在这里记账
lua_op_session_begin = function(_label) {
	if (lua_op_txn) {
		undo_commit();
		lua_op_txn = false;
	}
	lua_op_session = true;
	lua_op_group = false;
	lua_op_index = undefined;
	lua_op_touched = 0;
	lua_op_label = string(_label);
	lua_op_run_label = lua_op_label;
	lua_op_serial = is_struct(global.undo) ? global.undo.serial : 0;
};

/// @description 收口：成功 → 提交打开的事务；失败 → 回滚它（strict 时连本次运行已提交的一起倒回）
lua_op_session_end = function(_ok) {
	if (_ok) {
		lua_op_finish_run();
	} else {
		if (lua_op_txn) {
			undo_rollback();
			lua_op_txn = false;
		}
		lua_op_group = false;
		if (lua_op_strict) lua_op_unwind();
		lua_op_index = undefined;
	}
	lua_op_refresh();
	lua_op_session = false;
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

lua_op_group_begin = function(_label) {
	if (lua_op_group) return lua_api_err("EBATCH", "a batch is already open");
	if (lua_op_txn) {
		undo_commit();
		lua_op_txn = false;
	}
	lua_op_group = true;
	if (!is_undefined(_label) && string(_label) != "") lua_op_label = string(_label);
	undo_begin(lua_op_label, true);
	lua_op_txn = true;
	return true;
};

lua_op_group_end = function() {
	if (!lua_op_group) return lua_api_err("EBATCH", "no batch is open");
	if (lua_op_txn) {
		undo_commit();
		lua_op_txn = false;
	}
	lua_op_group = false;
	lua_op_label = lua_op_run_label;
	return true;
};

lua_op_group_cancel = function() {
	if (!lua_op_group) return lua_api_err("EBATCH", "no batch is open");
	if (lua_op_txn) {
		undo_rollback();
		lua_op_txn = false;
	}
	lua_op_group = false;
	lua_op_label = lua_op_run_label;
	lua_op_index = undefined;
	return true;
};

/// @description 把本次运行已经提交的撤回条目全部倒回来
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
