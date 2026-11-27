//api_ops_chart
/// @description BPM / SC 段按时间定位：同 time 的段直接替换（见方案第 3 条）
lua_op_table_add = function(_args, _which, _what) {
	var _time = lua_op_num(_args, "time");
	var _val = lua_op_num(_args, "val");
	if (is_undefined(_time)) return lua_op_fail("EARG", _what + ": time must be a number");
	if (is_undefined(_val)) return lua_op_fail("EARG", _what + ": val must be a number");
	if (_val <= 0) return lua_op_fail("EVAL", _what + ": val must be greater than 0");
	if (_time < 0) return lua_op_fail("ETIME", _what + ": time must not be negative");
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
		if (is_struct(_hit)) {
			undo_tbl_set(_which, _hit);
			_hit.val = _val;
		} else if (_which == 0) {
			_fresh = new BPM(_time, _val);
		} else {
			_fresh = new SC(_time, _val);
		}
		if (is_struct(_fresh)) {
			undo_tbl_add(_which, _fresh);
			if (_which == 0) array_push(bpm_list, _fresh);
			else array_push(sc_list, _fresh);
		}
	}
	lua_op_touch(4);
	return true;
};

lua_op_table_del = function(_args, _which, _what) {
	var _time = lua_op_num(_args, "time");
	if (is_undefined(_time)) return lua_op_fail("EARG", _what + ": time must be a number");
	var _idx = -1;
	with (maker) {
		var _list = (_which == 0) ? bpm_list : sc_list;
		for (var _i = 0; _i < array_length(_list); _i += 1) {
			if (_list[_i].time == _time) {
				_idx = _i;
				break;
			}
		}
		if (_idx >= 0) {
			undo_tbl_del(_which, _list[_idx], _idx);
			if (_which == 0) array_delete(bpm_list, _idx, 1);
			else array_delete(sc_list, _idx, 1);
		}
	}
	if (_idx < 0) return lua_op_fail("ETIME", _what + ": no segment starts at " + string(_time));
	lua_op_touch(4);
	return true;
};

lua_op_bpm_add = function(_args) {
	return lua_op_table_add(_args, 0, "bpm.add");
};
lua_op_bpm_del = function(_args) {
	return lua_op_table_del(_args, 0, "bpm.del");
};
lua_op_sc_add = function(_args) {
	return lua_op_table_add(_args, 1, "sc.add");
};
lua_op_sc_del = function(_args) {
	return lua_op_table_del(_args, 1, "sc.del");
};

lua_op_chart_offset = function(_args) {
	var _val = lua_op_num(_args, "val");
	if (is_undefined(_val)) return lua_op_fail("EARG", "chart.offset: val must be a number");
	maker.OFFSET = _val;
	lua_op_touch(2);
	return true;
};

lua_op_chart_beat = function(_args) {
	var _val = lua_op_num(_args, "val");
	if (is_undefined(_val)) return lua_op_fail("EARG", "chart.beat: val must be a number");
	if (_val <= 0) return lua_op_fail("EVAL", "chart.beat: val must be greater than 0");
	maker.BEAT = _val;
	lua_op_touch(2);
	return true;
};

lua_op_chart_oya = function(_args) {
	var _nid = lua_op_target(_args, "nid");
	if (is_undefined(_nid)) return lua_op_fail("EARG", "chart.oya: nid must be a note id or reference");
	if (_nid <= 0) {
		maker.current_oya = 0;
		maker.current_oya_ref = undefined;
		return true;
	}
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) return lua_op_fail("ENID", "chart.oya: note " + string(_nid) + " does not exist");
	maker.current_oya = _nid;
	maker.current_oya_ref = _n;
	return true;
};

// ===== 查询 =====
lua_op_row = function(_n, _idx) {
	return string(_idx) + "\t" + string(_n.nid) + "\t" + string(_n.ichi) + "\t" + string(_n.pos) + "\t"
		+ string(_n.width) + "\t" + string(_n.kind) + "\t" + lua_op_escape(_n.up) + "\t" + string(_n.oya) + "\t"
		+ lua_op_escape(_n.dndir) + "\t" + string(_n.ms) + "\t" + string(_n.dms);
};

lua_op_q_chart = function() {
	var _notes = 0;
	with (maker) {
		for (var _i = 0; _i < array_length(note_list); _i += 1) {
			var _n = note_list[_i];
			if (is_struct(_n) && _n.nid >= 0 && _n.kind >= 1) _notes += 1;
		}
	}
	return "offset=" + string(maker.OFFSET) + "\tbeat=" + string(maker.BEAT)
		+ "\tbpmn=" + string(array_length(maker.bpm_list)) + "\tscn=" + string(array_length(maker.sc_list))
		+ "\tnotes=" + string(_notes) + "\tnextnid=" + string(maker.next_nid)
		+ "\tcursor=" + string(maker.current_ss) + "\tlane=" + string(maker.current_pos)
		+ "\twari=" + string(maker.current_wari) + "\tplaying=" + string(maker.play ? 1 : 0)
		+ "\toya=" + string(maker.current_oya);
};

lua_op_q_notes = function(_args) {
	var _from = lua_op_num(_args, "from", -infinity);
	var _to = lua_op_num(_args, "to", infinity);
	var _hits = [];
	var _at = [];
	with (maker) {
		for (var _i = 0; _i < array_length(note_list); _i += 1) {
			var _n = note_list[_i];
			if (!is_struct(_n) || _n.nid < 0 || _n.kind < 1) continue;
			if (_n.ichi < _from || _n.ichi >= _to) continue;
			array_push(_hits, _n);
			array_push(_at, _i);
		}
	}
	var _rows = [];
	for (var _j = 0; _j < array_length(_hits); _j += 1) {
		array_push(_rows, lua_op_row(_hits[_j], _at[_j]));
	}
	if (array_length(_rows) == 0) return "";
	return string_join_ext("\n", _rows);
};

lua_op_q_note = function(_args) {
	var _nid = lua_op_target(_args, "nid");
	if (is_undefined(_nid)) return "";
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) return "";
	return lua_op_row(_n, -1);
};

lua_op_q_table = function(_which) {
	var _times = [];
	var _vals = [];
	with (maker) {
		var _list = (_which == 0) ? bpm_list : sc_list;
		for (var _i = 0; _i < array_length(_list); _i += 1) {
			array_push(_times, _list[_i].time);
			array_push(_vals, _list[_i].val);
		}
	}
	var _rows = [];
	for (var _j = 0; _j < array_length(_times); _j += 1) {
		array_push(_rows, string(_j) + "\t" + string(_times[_j]) + "\t" + string(_vals[_j]));
	}
	if (array_length(_rows) == 0) return "";
	return string_join_ext("\n", _rows);
};

lua_op_q_undo = function() {
	var _u = global.undo;
	if (!is_struct(_u)) return "depth=0\tredo=0\tlabel=";
	var _n = array_length(_u.stack);
	var _label = "";
	if (_n > 0) {
		var _t = _u.stack[_n-1];
		if (is_struct(_t)) _label = lua_op_escape(_t.label);
	}
	return "depth=" + string(_n) + "\tredo=" + string(array_length(_u.redo)) + "\tlabel=" + _label;
};

lua_op_query = function(_text) {
	if (!instance_exists(maker)) return "err\tENOMAKER\tno editor instance";
	var _parsed = lua_op_parse(string(_text));
	var _name = _parsed[0];
	var _args = _parsed[1];
	if (_name == "chart") return "ok\n" + lua_op_q_chart();
	if (_name == "notes") return "ok\n" + lua_op_q_notes(_args);
	if (_name == "note") return "ok\n" + lua_op_q_note(_args);
	if (_name == "bpm") return "ok\n" + lua_op_q_table(0);
	if (_name == "sc") return "ok\n" + lua_op_q_table(1);
	if (_name == "undo") return "ok\n" + lua_op_q_undo();
	return "err\tEOP\tunknown query: " + string(_name);
};

lua_op_build_handlers = function() {
	lua_op_handlers = {};
	lua_op_handlers[$ "note.add"] = method(self, lua_op_note_add);
	lua_op_handlers[$ "note.del"] = method(self, lua_op_note_del);
	lua_op_handlers[$ "note.set"] = method(self, lua_op_note_set);
	lua_op_handlers[$ "bpm.add"] = method(self, lua_op_bpm_add);
	lua_op_handlers[$ "bpm.del"] = method(self, lua_op_bpm_del);
	lua_op_handlers[$ "sc.add"] = method(self, lua_op_sc_add);
	lua_op_handlers[$ "sc.del"] = method(self, lua_op_sc_del);
	lua_op_handlers[$ "chart.offset"] = method(self, lua_op_chart_offset);
	lua_op_handlers[$ "chart.beat"] = method(self, lua_op_chart_beat);
	lua_op_handlers[$ "chart.oya"] = method(self, lua_op_chart_oya);
};
