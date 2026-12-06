/*
新增 Lua API 的步骤：
1. 在本文件的 `lua_apis` 里登记方法，如 `chart: { trim = method(self, lua_api_chart_trim) }`。
2. 在 `Other_12.gml`（音符）或 `Other_13.gml`（其它）里写实现：
   - 先调 `lua_api_check_edit()`（只读用 `lua_api_check()`）并校验参数；
   - 再调 `lua_op_begin_step()`、修改数据、`lua_op_end_step()`；
   - 最后用 `lua_op_touch(1|2|4)` 标记改动范围（1=音符，2=时间换算，4=BPM/SC 表）。
   - 成功返回 `true` 或具体值，失败返回 `lua_api_err("错误码", "原因")`。
缓存（小节分组、`ms`/`dms`、表排序）会在脚本结束时统一更新，方法内不用自己算。
*/

//@description API Initilaize
lua_api_version = "4";

lua_api_log = function(_text = "") {
	lua_push_log(string(_text), false, true);
};

lua_api_warn = function(_text = "") {
	lua_push_log(string(_text), true, true);
};

lua_api_print = function() {
	var _text = "";
	for (var _i = 0; _i < argument_count; _i += 1) {
		if (_i > 0) _text += " ";
		_text += string(argument[_i]);
	}
	lua_push_log(_text, false, false);
};

lua_api_hex2 = function(_s) {
	var _v = 0;
	for (var _i = 1; _i <= string_length(_s); _i += 1) {
		var _d = string_pos(string_upper(string_char_at(_s, _i)), "0123456789ABCDEF");
		if (_d <= 0) return -1;
		_v = _v*16 + (_d-1);
	}
	return _v;
};

lua_api_color = function(_v) {
	if (is_undefined(_v)) return c_white;
	if (lua_api_isnum(_v)) {
		var _n = floor(_v);
		var _r = (_n div 65536) mod 256;
		var _g = (_n div 256) mod 256;
		var _b = _n mod 256;
		return make_colour_rgb(_r, _g, _b);
	}
	var _s = string(_v);
	if (string_char_at(_s, 1) == "#") _s = string_delete(_s, 1, 1);
	if (string_length(_s) != 6) return undefined;
	var _r = lua_api_hex2(string_copy(_s, 1, 2));
	var _g = lua_api_hex2(string_copy(_s, 3, 2));
	var _b = lua_api_hex2(string_copy(_s, 5, 2));
	if (_r < 0 || _g < 0 || _b < 0) return undefined;
	return make_colour_rgb(_r, _g, _b);
};

lua_api_message_opt = function(_opts, _key) {
	if (is_undefined(_opts)) return undefined;
	if (is_lua_ref(_opts) && _opts.type() == "table") return _opts.get(_key);
	if (is_struct(_opts) && variable_struct_exists(_opts, _key)) return _opts[$ _key];
	return undefined;
};

lua_api_message = function(_text = "", _opts = undefined) {
	if (is_undefined(_text)) _text = "";
	var _color = lua_api_message_opt(_opts, "color");
	var _fade_in = lua_api_message_opt(_opts, "fade_in");
	var _hold = lua_api_message_opt(_opts, "hold");
	var _fade_out = lua_api_message_opt(_opts, "fade_out");
	var _keep = lua_api_message_opt(_opts, "keep");

	if (is_undefined(_color)) {
		_color = c_white;
	} else {
		_color = lua_api_color(_color);
		if (is_undefined(_color)) return lua_api_err("EARG", "color must be \"#RRGGBB\"");
	}
	if (is_undefined(_fade_in)) {
		_fade_in = 0.15;
	} else if (!lua_api_isnum(_fade_in) || _fade_in < 0) {
		return lua_api_err("EARG", "fade_in must be a non-negative number");
	}
	if (is_undefined(_hold)) {
		_hold = 4;
	} else if (!lua_api_isnum(_hold)) {
		return lua_api_err("EARG", "hold must be a number");
	}
	if (is_undefined(_fade_out)) {
		_fade_out = 0.6;
	} else if (!lua_api_isnum(_fade_out) || _fade_out < 0) {
		return lua_api_err("EARG", "fade_out must be a non-negative number");
	}
	if (is_undefined(_keep)) {
		_keep = false;
	} else {
		_keep = (_keep == true || _keep == 1 || string(_keep) == "true");
	}

	log_push(string(_text), {
		color: _color,
		fade_in: _fade_in,
		hold: _hold,
		fade_out: _fade_out,
		keep: _keep,
	});
	return true;
};

/// @description 收集 lua_apis 内所有方法的路径（如 "notes.add"），供 Lua 侧包装错误处理
lua_api_paths = function(_node, _prefix, _out) {
	var _names = variable_struct_get_names(_node);
	for (var _i = 0; _i < array_length(_names); _i += 1) {
		var _key = _names[_i];
		var _value = _node[$ _key];
		var _path = (_prefix == "") ? _key : _prefix + "." + _key;
		if (is_method(_value)) {
			array_push(_out, _path);
		} else if (is_struct(_value)) {
			_out = lua_api_paths(_value, _path, _out);
		}
	}
	return _out;
};

lua_api_paths_text = function() {
	var _list = lua_api_paths(lua_apis, "", []);
	if (array_length(_list) <= 0) return "";
	return string_join_ext("\n", _list);
};

/// @description 值为换行分隔文本的字段名，Lua 侧会转成数组
lua_api_list_paths = ["ease_names"];

lua_api_lists_text = function() {
	return string_join_ext("\n", lua_api_list_paths);
};

lua_apis = {
	version: lua_api_version,
	log: method(self, lua_api_log),
	warn: method(self, lua_api_warn),
	print: method(self, lua_api_print),
	message: method(self, lua_api_message),
	mode: method(self, lua_api_mode),
	strict: method(self, lua_api_strict),
	rollback: method(self, lua_api_rollback),
	error: method(self, lua_api_error),
	ease: method(self, lua_api_ease),
	ease_names: lua_api_ease_names(),
	notes: {
		add: method(self, lua_api_note_add),
		set: method(self, lua_api_note_set),
		del: method(self, lua_api_note_del),
		get: method(self, lua_api_note_get),
		get_range: method(self, lua_api_note_get_range),
	},
	bpm: {
		add: method(self, lua_api_bpm_add),
		del: method(self, lua_api_bpm_del),
		get: method(self, lua_api_bpm_get),
	},
	sc: {
		add: method(self, lua_api_sc_add),
		del: method(self, lua_api_sc_del),
		get: method(self, lua_api_sc_get),
	},
	chart: {
		offset: method(self, lua_api_chart_offset),
		beat: method(self, lua_api_chart_beat),
		oya: method(self, lua_api_chart_oya),
		set_cursor: method(self, lua_api_chart_ss),
	},
	undo: {
		get: method(self, lua_api_undo_get),
	},
	batch: {
		start: method(self, lua_api_batch_begin),
		finish: method(self, lua_api_batch_commit),
		cancel: method(self, lua_api_batch_cancel),
	},
	selection: {
		get: method(self, lua_api_selection_get),
		set: method(self, lua_api_selection_set),
		add: method(self, lua_api_selection_add),
		remove: method(self, lua_api_selection_remove),
		clear: method(self, lua_api_selection_clear),
	},
	
};
