//api_chart
lua_api_table_add = function(_which, _time, _val, _what) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_time)) return lua_api_err("EARG", _what + ": time must be a number");
	if (!lua_api_isnum(_val)) return lua_api_err("EARG", _what + ": val must be a number");
	if (_val <= 0) return lua_api_err("EVAL", _what + ": val must be greater than 0");
	if (_time < 0) return lua_api_err("ETIME", _what + ": time must not be negative");
	var _hit = undefined;
	var _fresh = undefined;
	with (maker) {
		var _list = (_which == 0) ? bpm_list : sc_list;
		for (var _i = 0; _i < array_length(_list); _i += 1) {
			if (_list[_i].time == _time) {
				_hit = _list[_i];
				break;
			}
		}
	}
	lua_op_begin_step();
	if (is_struct(_hit)) {
		undo_tbl_set(_which, _hit);
		_hit.val = _val;
	} else {
		with (maker) {
			if (_which == 0) _fresh = new BPM(_time, _val);
			else _fresh = new SC(_time, _val);
			undo_tbl_add(_which, _fresh);
			if (_which == 0) array_push(bpm_list, _fresh);
			else array_push(sc_list, _fresh);
		}
	}
	lua_op_end_step();
	lua_op_touch(4);
	return true;
};

lua_api_table_del = function(_which, _time, _what) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_time)) return lua_api_err("EARG", _what + ": time must be a number");
	var _idx = -1;
	with (maker) {
		var _list = (_which == 0) ? bpm_list : sc_list;
		for (var _i = 0; _i < array_length(_list); _i += 1) {
			if (_list[_i].time == _time) {
				_idx = _i;
				break;
			}
		}
	}
	if (_idx < 0) return lua_api_err("ETIME", _what + ": no segment starts at " + string(_time));
	lua_op_begin_step();
	with (maker) {
		if (_which == 0) {
			undo_tbl_del(0, bpm_list[_idx], _idx);
			array_delete(bpm_list, _idx, 1);
		} else {
			undo_tbl_del(1, sc_list[_idx], _idx);
			array_delete(sc_list, _idx, 1);
		}
	}
	lua_op_end_step();
	lua_op_touch(4);
	return true;
};

lua_api_bpm_add = function(_time, _val) {
	return lua_api_table_add(0, _time, _val, "bpm.add");
};
lua_api_bpm_del = function(_time) {
	return lua_api_table_del(0, _time, "bpm.del");
};
lua_api_sc_add = function(_time, _val) {
	return lua_api_table_add(1, _time, _val, "sc.add");
};
lua_api_sc_del = function(_time) {
	return lua_api_table_del(1, _time, "sc.del");
};

lua_api_chart_offset = function(_val) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_val)) return lua_api_err("EARG", "offset must be a number");
	lua_op_begin_step();
	maker.OFFSET = _val;
	lua_op_end_step();
	lua_op_touch(2);
	return true;
};

lua_api_chart_beat = function(_val) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_val)) return lua_api_err("EARG", "beat must be a number");
	if (_val <= 0) return lua_api_err("EVAL", "beat must be greater than 0");
	lua_op_begin_step();
	maker.BEAT = _val;
	lua_op_end_step();
	lua_op_touch(2);
	return true;
};

lua_api_chart_oya = function(_nid) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_nid)) return lua_api_err("EARG", "oya must be a note id (0 = no parent)");
	if (_nid > 0) {
		var _n = lua_op_find(_nid);
		if (!is_struct(_n)) return lua_api_err("ENID", "note " + string(_nid) + " does not exist");
		lua_op_begin_step();
		maker.current_oya = _nid;
		maker.current_oya_ref = _n;
		lua_op_end_step();
		return true;
	}
	lua_op_begin_step();
	maker.current_oya = 0;
	maker.current_oya_ref = undefined;
	lua_op_end_step();
	return true;
};

lua_api_chart_ss = function(_ss) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_ss)) return lua_api_err("EARG", "beat must be a number");
	maker.current_ss=_ss;
	return true;
};


lua_api_batch_begin = function(_label) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	return lua_op_group_begin(_label);
};

lua_api_batch_commit = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	return lua_op_group_end();
};

lua_api_batch_cancel = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	return lua_op_group_cancel();
};

lua_api_mode = function(_mode) {
	var _check = lua_api_check();
	if (_check != "") return _check;
	lua_op_mode = (string(_mode) == "run") ? "run" : "op";
	return lua_op_mode;
};

lua_api_strict = function(_on) {
	var _check = lua_api_check();
	if (_check != "") return _check;
	lua_op_strict = (_on == true || _on == 1);
	return lua_op_strict;
};

lua_api_rollback = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	if (lua_op_txn) {
		undo_rollback();
		lua_op_txn = false;
	}
	lua_op_group = false;
	lua_op_label = lua_op_run_label;
	lua_op_index = undefined;
	lua_op_unwind();
	return true;
};

/// @description 脚本主动报错中止：返回 ESCRIPT，由 Lua 侧转成 error(msg, 2)
lua_api_error = function(_message) {
	var _text = (_message == undefined) ? "" : string(_message);
	if (_text == "") _text = "the action stopped";
	return lua_api_err("ESCRIPT", _text);
};

lua_api_note_struct = function(_n) {
	return {
		nid: _n.nid,
		ichi: _n.ichi,
		pos: _n.pos,
		width: _n.width,
		kind: _n.kind,
		up: string(_n.up),
		oya: _n.oya,
		dndir: string(_n.dndir),
		ms: _n.ms,
		dms: _n.dms,
	};
};

lua_api_q_chart = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	lua_op_refresh();
	var _alive = 0;
	with (maker) {
		for (var _i = 0; _i < array_length(note_list); _i += 1) {
			var _n = note_list[_i];
			if (is_struct(_n) && _n.nid >= 0 && _n.kind >= 1) _alive += 1;
		}
	}
	return {
		offset: maker.OFFSET,
		beat: maker.BEAT,
		bpmn: array_length(maker.bpm_list),
		scn: array_length(maker.sc_list),
		notes: _alive,
		nextnid: maker.next_nid,
		cursor: maker.current_ss,
		lane: maker.current_pos,
		wari: maker.current_wari,
		playing: maker.play ? 1 : 0,
		oya: maker.current_oya,
	};
};

lua_api_q_note = function(_nid) {
	var _check = lua_api_check();
	if (_check != "") return _check;
	if (!lua_api_isnum(_nid)) return lua_api_err("EARG", "nid must be a number");
	lua_op_refresh();
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) return undefined;
	return lua_api_note_struct(_n);
};

lua_api_q_notes = function(_from, _to) {
	var _check = lua_api_check();
	if (_check != "") return _check;
	if (is_undefined(_from)) _from = -infinity;
	if (is_undefined(_to)) _to = infinity;
	if (!lua_api_isnum(_from) || !lua_api_isnum(_to)) return lua_api_err("EARG", "from/to must be numbers");
	lua_op_refresh();
	var _hits = [];
	with (maker) {
		for (var _i = 0; _i < array_length(note_list); _i += 1) {
			var _n = note_list[_i];
			if (!is_struct(_n) || _n.nid < 0 || _n.kind < 1) continue;
			if (_n.ichi < _from || _n.ichi >= _to) continue;
			array_push(_hits, _n);
		}
	}
	var _out = [];
	for (var _j = 0; _j < array_length(_hits); _j += 1) {
		array_push(_out, lua_api_note_struct(_hits[_j]));
	}
	return _out;
};

//api_selection
// 把 Lua 传来的 nid 表读成音符数组；参数不合法时返回以 "!" 开头的错误字符串
lua_api_sel_nids = function(_nids) {
	var _is_lua,_len,_i,_v,_n;
	_is_lua = is_lua_ref(_nids) && _nids.type() == "table";
	if (_is_lua) _len = _nids.length();
	else if (is_array(_nids)) _len = array_length(_nids);
	else return lua_api_err("EARG", "nids must be an array of note ids");

	var _out = [];
	for (_i = 1; _i <= _len; _i += 1) {
		_v = _is_lua ? _nids.get(_i) : _nids[_i-1];
		if (!lua_api_isnum(_v)) return lua_api_err("EARG", "nids[" + string(_i-1) + "] must be a number");
		_n = lua_op_find(_v);
		if (!is_struct(_n) || _n.nid < 0 || _n.kind < 1) return lua_api_err("ENID", "note " + string(_v) + " does not exist");
		array_push(_out, _n);
	}
	return _out;
};

lua_api_selection_get = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	lua_op_refresh();
	var _out = [];
	var _hits = maker.sel_notes();
	for (var _i = 0; _i < array_length(_hits); _i += 1) {
		array_push(_out, lua_api_note_struct(_hits[_i]));
	}
	return _out;
};

/// @param _mode 0 替换，1 追加，2 移除
lua_api_selection_edit = function(_mode, _nids) {
	var _check = lua_api_check();
	if (_check != "") return _check;
	var _hits = lua_api_sel_nids(_nids);
	if (is_string(_hits)) return _hits;
	with (maker) {
		if (_mode == 0) sel = {};
		for (var _i = 0; _i < array_length(_hits); _i += 1) {
			var _key = string(_hits[_i].nid);
			if (_mode == 2) {
				if (variable_struct_exists(sel, _key)) variable_struct_remove(sel, _key);
			} else {
				sel[$ _key] = true;
			}
		}
	}
	return true;
};

lua_api_selection_set = function(_nids) {
	return lua_api_selection_edit(0, _nids);
};

lua_api_selection_add = function(_nids) {
	return lua_api_selection_edit(1, _nids);
};

lua_api_selection_remove = function(_nids) {
	return lua_api_selection_edit(2, _nids);
};

lua_api_selection_clear = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	maker.sel = {};
	return true;
};

lua_api_q_table = function(_which) {
	var _check = lua_api_check();
	if (_check != "") return _check;
	lua_op_refresh();
	var _times = [];
	var _vals = [];
	with (maker) {
		var _list = (_which == 0) ? bpm_list : sc_list;
		for (var _i = 0; _i < array_length(_list); _i += 1) {
			array_push(_times, _list[_i].time);
			array_push(_vals, _list[_i].val);
		}
	}
	var _out = [];
	for (var _j = 0; _j < array_length(_times); _j += 1) {
		array_push(_out, { time: _times[_j], val: _vals[_j] });
	}
	return _out;
};

lua_api_q_bpm = function() {
	return lua_api_q_table(0);
};

lua_api_q_sc = function() {
	return lua_api_q_table(1);
};

lua_api_q_is_tail = function(nid) {
	var _check = lua_api_check();
	if (_check != "") return _check; 
    if (!lua_api_isnum(nid)) return lua_api_err("EARG", "nid must be a number");
    var _n = lua_op_find(nid);
    if (!is_struct(_n)) return lua_api_err("ENID", "note " + string(nid) + " does not exist");
    return tail(_n.kind);
};

lua_api_q_undo = function() {
	var _check = lua_api_check();
	if (_check != "") return _check;
	var _u = global.undo;
	if (!is_struct(_u)) return { depth: 0, redo: 0, label: "" };
	var _depth = array_length(_u.stack);
	var _label = "";
	if (_depth > 0) {
		var _t = _u.stack[_depth-1];
		if (is_struct(_t)) _label = string(_t.label);
	}
	return { depth: _depth, redo: array_length(_u.redo), label: _label };
};

//api_ease
lua_api_ease_table = {
	linear: easeLinear,
	inSine: easeInSine,
	outSine: easeOutSine,
	inOutSine: easeInOutSine,
	inQuad: easeInQuad,
	outQuad: easeOutQuad,
	inOutQuad: easeInOutQuad,
	inCubic: easeInCubic,
	outCubic: easeOutCubic,
	inOutCubic: easeInOutCubic,
	inQuart: easeInQuart,
	outQuart: easeOutQuart,
	inOutQuart: easeInOutQuart,
	inQuint: easeInQuint,
	outQuint: easeOutQuint,
	inOutQuint: easeInOutQuint,
	inExpo: easeInExpo,
	outExpo: easeOutExpo,
	inOutExpo: easeInOutExpo,
	inCirc: easeInCirc,
	outCirc: easeOutCirc,
	inOutCirc: easeInOutCirc,
	inBack: easeInBack,
	outBack: easeOutBack,
	inOutBack: easeInOutBack,
	inElastic: easeInElastic,
	outElastic: easeOutElastic,
	inOutElastic: easeInOutElastic,
	inBounce: easeInBounce,
	outBounce: easeOutBounce,
	inOutBounce: easeInOutBounce,
};

lua_api_ease_names = function() {
	var _names = variable_struct_get_names(lua_api_ease_table);
	array_sort(_names, true);
	return string_join_ext("\n", _names);
};

lua_api_ease = function(_name, _t) {
	if (!is_string(_name)) return lua_api_err("EARG", "name must be a string");
	if (!lua_api_isnum(_t)) return lua_api_err("EARG", "t must be a number");
	if (!variable_struct_exists(lua_api_ease_table, _name)) {
		return lua_api_err("ENAME", "unknown easing \"" + string(_name) + "\"; api.ease_names lists the valid names");
	}
	var _fn = lua_api_ease_table[$ _name];
	return _fn(_t);
};
