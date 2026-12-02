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
lua_api_version = "3";

lua_api_log = function(_text = "") {
	lua_push_log(string(_text), false);
};

lua_api_warn = function(_text = "") {
	lua_push_log(string(_text), true);
};

lua_api_print = function() {
	var _text = "";
	for (var _i = 0; _i < argument_count; _i += 1) {
		if (_i > 0) _text += " ";
		_text += string(argument[_i]);
	}
	lua_push_log(_text, false);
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
	},
	bpm: {
		add: method(self, lua_api_bpm_add),
		del: method(self, lua_api_bpm_del),
	},
	sc: {
		add: method(self, lua_api_sc_add),
		del: method(self, lua_api_sc_del),
	},
	chart: {
		offset: method(self, lua_api_chart_offset),
		beat: method(self, lua_api_chart_beat),
		oya: method(self, lua_api_chart_oya),
		set_cursor:method(self, lua_api_chart_ss)
	},
	batch: {
		start: method(self, lua_api_batch_begin),
		finish: method(self, lua_api_batch_commit),
		cancel: method(self, lua_api_batch_cancel),
	},
	query: {
		chart: method(self, lua_api_q_chart),
		single_note: method(self, lua_api_q_note),
		notes: method(self, lua_api_q_notes),
		bpm: method(self, lua_api_q_bpm),
		sc: method(self, lua_api_q_sc),
		undo: method(self, lua_api_q_undo),
        is_tail: method(self, lua_api_q_is_tail),
	},
	selection: {
		get: method(self, lua_api_selection_get),
		set: method(self, lua_api_selection_set),
		add: method(self, lua_api_selection_add),
		remove: method(self, lua_api_selection_remove),
		clear: method(self, lua_api_selection_clear),
	},
	
};
