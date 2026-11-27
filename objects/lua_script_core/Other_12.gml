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

lua_api_note_set = function(_nid, _ichi, _pos, _width, _kind, _up, _oya, _dndir) {
	var _check = lua_api_check_edit();
	if (_check != "") return _check;
	if (!lua_api_isnum(_nid)) return lua_api_err("EARG", "nid must be a number");
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) return lua_api_err("ENID", "note " + string(_nid) + " does not exist");
	if (!is_undefined(_ichi) && !lua_api_isnum(_ichi)) return lua_api_err("EARG", "ichi must be a number");
	if (!is_undefined(_pos) && !lua_api_isnum(_pos)) return lua_api_err("EARG", "pos must be a number");
	if (!is_undefined(_width) && (!lua_api_isnum(_width) || _width < 0)) return lua_api_err("EARG", "width must be a non-negative number");
	if (!is_undefined(_kind) && !lua_api_kind_ok(_kind)) return lua_api_err("EKIND", "kind must be an integer in 1.." + string(lua_api_kind_max()));
	if (!is_undefined(_oya) && (!lua_api_isnum(_oya) || _oya < 0)) return lua_api_err("EARG", "oya must be a note id (0 = no parent)");
	if (!is_undefined(_up) && !is_string(_up)) _up = string(_up);
	if (!is_undefined(_dndir) && !is_string(_dndir)) _dndir = string(_dndir);
	if (is_undefined(_ichi) && is_undefined(_pos) && is_undefined(_width) && is_undefined(_kind)
		&& is_undefined(_up) && is_undefined(_oya) && is_undefined(_dndir)) {
		return lua_api_err("EARG", "no field to change");
	}

	var _timing = (!is_undefined(_ichi) && _n.ichi != _ichi);
	lua_op_begin_step();
	undo_touch(_n);
	if (!is_undefined(_ichi)) _n.ichi = _ichi;
	if (!is_undefined(_pos)) _n.pos = _pos;
	if (!is_undefined(_width)) _n.width = _width;
	if (!is_undefined(_kind)) _n.kind = _kind;
	if (!is_undefined(_oya)) _n.oya = _oya;
	if (!is_undefined(_dndir)) _n.dndir = _dndir;
	if (!is_undefined(_up)) {
		_n.up = _up;
		_n.up_arr = nsc_parser(_up);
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
