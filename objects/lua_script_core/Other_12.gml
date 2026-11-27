//api_ops_note
lua_op_note_of = function(_args) {
	var _nid = lua_op_target(_args, "nid");
	if (is_undefined(_nid)) {
		lua_op_fail("EARG", "missing note id");
		return undefined;
	}
	var _n = lua_op_find(_nid);
	if (!is_struct(_n)) {
		lua_op_fail("ENID", "note " + string(_nid) + " does not exist");
		return undefined;
	}
	return _n;
};

lua_op_note_add = function(_args) {
	var _h = lua_op_num(_args, "h");
	var _ichi = lua_op_num(_args, "ichi");
	var _pos = lua_op_num(_args, "pos");
	var _width = lua_op_num(_args, "width", 1);
	var _kind = lua_op_num(_args, "kind", 1);
	var _up = lua_op_str(_args, "up", "1");
	var _dndir = lua_op_str(_args, "dndir", "");
	if (is_undefined(_h) || _h < 1) return lua_op_fail("EARG", "note.add: missing handle");
	if (is_undefined(_ichi)) return lua_op_fail("EARG", "note.add: ichi must be a number");
	if (is_undefined(_pos)) return lua_op_fail("EARG", "note.add: pos must be a number");
	if (is_undefined(_width)) return lua_op_fail("EARG", "note.add: width must be a number");
	if (!lua_op_kind_ok(_kind)) {
		return lua_op_fail("EKIND", "note.add: kind must be an integer in 1.." + string(lua_op_kind_max()));
	}
	var _oya = 0;
	var _oya_h = 0;
	if (variable_struct_exists(_args, "oya")) {
		var _ref = lua_op_ref(_args, "oya");
		if (is_undefined(_ref)) return lua_op_fail("EARG", "note.add: oya must be a note id or a note reference");
		_oya = _ref.nid;
		_oya_h = _ref.h;
	}
	var _n = undefined;
	var _nid = -1;
	with (maker) {
		var _ms = (current_ss_to_realtime(_ichi) - OFFSET)*1000;
		_n = new note(next_nid, _kind, _ichi, _pos, _width, _up, _oya, _ms,
			scr_SHINDO_to_DSHINDO(_ms+OFFSET*1000), _dndir, 0, nsc_parser(_up));
		array_push(note_list, _n);
		next_nid += 1;
		undo_touch_new(_n);
		_nid = _n.nid;
	}
	lua_op_handle_set(_h, _nid);
	if (is_struct(lua_op_index)) lua_op_index[$ string(_nid)] = _n;
	if (is_struct(_n) && _oya_h > 0) array_push(lua_op_pending, { n: _n, h: _oya_h });
	lua_op_touch(1);
	return true;
};

lua_op_note_del = function(_args) {
	var _n = lua_op_note_of(_args);
	if (!is_struct(_n)) return false;
	var _nid = _n.nid;
	note_kill(_n);
	if (is_struct(lua_op_index)) variable_struct_remove(lua_op_index, string(_nid));
	lua_op_touch(1);
	return true;
};

lua_op_note_set = function(_args) {
	var _n = lua_op_note_of(_args);
	if (!is_struct(_n)) return false;

	var _ichi = lua_op_num(_args, "ichi");
	var _pos = lua_op_num(_args, "pos");
	var _width = lua_op_num(_args, "width");
	var _kind = lua_op_num(_args, "kind");
	var _up = variable_struct_exists(_args, "up") ? lua_op_str(_args, "up") : undefined;
	var _dndir = variable_struct_exists(_args, "dndir") ? lua_op_str(_args, "dndir") : undefined;
	var _oya = undefined;
	if (variable_struct_exists(_args, "oya")) {
		_oya = lua_op_target(_args, "oya");
		if (is_undefined(_oya)) return lua_op_fail("ENID", "note.set: oya does not point to an existing note");
	}
	if (variable_struct_exists(_args, "ichi") && is_undefined(_ichi)) return lua_op_fail("EARG", "note.set: ichi must be a number");
	if (variable_struct_exists(_args, "pos") && is_undefined(_pos)) return lua_op_fail("EARG", "note.set: pos must be a number");
	if (variable_struct_exists(_args, "width") && is_undefined(_width)) return lua_op_fail("EARG", "note.set: width must be a number");
	if (variable_struct_exists(_args, "kind")) {
		if (is_undefined(_kind)) return lua_op_fail("EARG", "note.set: kind must be a number");
		if (!lua_op_kind_ok(_kind)) {
			return lua_op_fail("EKIND", "note.set: kind must be an integer in 1.." + string(lua_op_kind_max()));
		}
	}

	var _timing = false;
	if (!is_undefined(_ichi) && _n.ichi != _ichi) _timing = true;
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
	lua_op_touch(_timing ? 3 : 1);
	return true;
};
