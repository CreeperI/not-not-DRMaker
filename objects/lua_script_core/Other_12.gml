//api_note
lua_api_note_add = function(_ichi, _pos, _width, _kind, _up, _oya, _dndir) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_ichi)) return lua_api_err("EARG", "ichi must be a number");
	if (!lua_api_isnum(_pos)) return lua_api_err("EARG", "pos must be a number");
	if (is_undefined(_width)) _width = 1;
	if (is_undefined(_kind)) _kind = 1;
	if (is_undefined(_up)) _up = "1";
	if (is_undefined(_oya)) _oya = 0;
	if (is_undefined(_dndir)) _dndir = "";
	if (!lua_api_isnum(_width) || _width < 0) return lua_api_err("EARG", "width must be a non-negative number");
	if (!lua_api_kind_ok(_kind)) return lua_api_err("EKIND", "kind must be an integer in 1.." + string(lua_api_kind_max()));
	if (!lua_api_isnum(_oya) || _oya < 0) return lua_api_err("EARG", "oya must be a note id (0 = no parent)");
	_up = string(_up);
	_dndir = string(_dndir);

	var _n = undefined;
	var _nid = -1;
	lua_op_begin_step();
	with (maker) {
		var _ms = (current_ss_to_realtime(_ichi) - OFFSET)*1000;
		_n = new note(next_nid, _kind, _ichi, _pos, _width, _up, _oya, _ms,
			scr_SHINDO_to_DSHINDO(_ms+OFFSET*1000), _dndir, 0, nsc_parser(_up));
		array_push(note_list, _n);
		next_nid += 1;
		undo_touch_new(_n);
		_nid = _n.nid;
	}
	lua_op_end_step();
	if (is_struct(lua_op_index)) lua_op_index[$ string(_nid)] = _n;
	lua_op_touch(1);
	return _nid;
};

lua_api_note_set = function(_nid, _key, _val) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_nid)) return lua_api_err("EARG", "nid must be a number");
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) return lua_api_err("ENID", "note " + string(_nid) + " does not exist");
	if (!is_string(_key)) return lua_api_err("EARG", "key must be a string, for example \"pos\"");
	if (_key != "ichi" && _key != "pos" && _key != "width" && _key != "kind" && _key != "up" && _key != "oya" && _key != "dndir") {
		return lua_api_err("EKEY", "unknown note field \"" + string(_key) + "\"; expected ichi, pos, width, kind, up, oya or dndir");
	}
	if (is_undefined(_val)) return lua_api_err("EARG", _key + ": value is required");
	if (_key == "up" || _key == "dndir") {
		if (!is_string(_val) && !lua_api_isnum(_val)) return lua_api_err("EARG", _key + " must be a string");
		_val = string(_val);
	} else {
		if (!lua_api_isnum(_val)) return lua_api_err("EARG", _key + " must be a number");
		if (_key == "width" && _val < 0) return lua_api_err("EARG", "width must be a non-negative number");
		if (_key == "oya" && _val < 0) return lua_api_err("EARG", "oya must be a note id (0 = no parent)");
		if (_key == "kind" && !lua_api_kind_ok(_val)) return lua_api_err("EKIND", "kind must be an integer in 1.." + string(lua_api_kind_max()));
	}

	var _timing = (_key == "ichi" && _n.ichi != _val);
	lua_op_begin_step();
	undo_touch(_n);
	if (_key == "ichi") _n.ichi = _val;
	else if (_key == "pos") _n.pos = _val;
	else if (_key == "width") _n.width = _val;
	else if (_key == "kind") _n.kind = _val;
	else if (_key == "oya") _n.oya = _val;
	else if (_key == "dndir") _n.dndir = _val;
	else if (_key == "up") {
		_n.up = _val;
		_n.up_arr = nsc_parser(_val);
	}
	lua_op_end_step();
	lua_op_touch(_timing ? 3 : 1);
	return true;
};

lua_api_note_del = function(_nid) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_nid)) return lua_api_err("EARG", "nid must be a number");
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) return lua_api_err("ENID", "note " + string(_nid) + " does not exist");
	lua_op_begin_step();
	note_kill(_n);
	lua_op_end_step();
	if (is_struct(lua_op_index)) variable_struct_remove(lua_op_index, string(_nid));
	lua_op_touch(1);
	return true;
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
		is_tail: tail(_n.kind),
	};
};

lua_api_note_get = function(_nid) {
	var _check = lua_api_check();
	if (_check != "") return _check;
	if (!lua_api_isnum(_nid)) return lua_api_err("EARG", "nid must be a number");
	lua_op_refresh();
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) return undefined;
	return lua_api_note_struct(_n);
};

lua_api_note_get_range = function(_from, _to) {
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

