event_inherited();

panel_w = 1200;
panel_h = 720;
panel_x = (room_width-panel_w)*0.5;
panel_y = (room_height-panel_h)*0.5;
title = "Lua Script";

var _old_font = draw_get_font();
draw_set_font(fnt_consolas);
char_w = string_width("MMMMMMMMMM")/10;
line_h = string_height("Ag");
draw_set_font(_old_font);

gutter_w = 46;
edit_x = panel_x+20;
edit_y = panel_y+50;
edit_w = panel_w-40;
edit_h = 520;
text_x = edit_x+gutter_w+6;
max_cols = max(8, floor((edit_x+edit_w-10-text_x)/char_w));
visible_lines = max(1, floor((edit_h-10)/line_h));
output_x = edit_x;
output_y = edit_y+edit_h+14;
output_max = 4;

btn_h = 34;
btn_y = panel_y+panel_h-46;
buttons = [
	{label:"Run",   action:"run",   x:panel_x+panel_w-352, y:btn_y, w:104, hover:false},
	{label:"Clear", action:"clear", x:panel_x+panel_w-236, y:btn_y, w:104, hover:false},
	{label:"Close", action:"close", x:panel_x+panel_w-120, y:btn_y, w:104, hover:false},
];

lines = [""];
caret_line = 0;
caret_col = 0;
sel_line = -1;
sel_col = -1;
scroll_y = 0;
scroll_x = 0;
output_lines = [];
output_ok = true;
mouse_guard = mouse_check_button(mb_left);
keyboard_string = "";

sel_on = function() {
	return sel_line >= 0 && (sel_line != caret_line || sel_col != caret_col);
}

sel_from = function() {
	if (sel_line < caret_line || (sel_line == caret_line && sel_col < caret_col)) return [sel_line, sel_col];
	return [caret_line, caret_col];
}

sel_to = function() {
	if (sel_line < caret_line || (sel_line == caret_line && sel_col < caret_col)) return [caret_line, caret_col];
	return [sel_line, sel_col];
}

set_caret = function(_l, _c, _extend = false) {
	_l = clamp(_l, 0, array_length(lines)-1);
	_c = clamp(_c, 0, string_length(lines[_l]));
	if (_extend) {
		if (sel_line < 0) {
			sel_line = caret_line;
			sel_col = caret_col;
		}
	} else {
		sel_line = -1;
		sel_col = -1;
	}
	caret_line = _l;
	caret_col = _c;
}

sel_text = function() {
	if (!sel_on()) return "";
	var _a = sel_from();
	var _b = sel_to();
	if (_a[0] == _b[0]) return string_copy(lines[_a[0]], _a[1]+1, _b[1]-_a[1]);
	var _s = string_copy(lines[_a[0]], _a[1]+1, string_length(lines[_a[0]])-_a[1]);
	for (var _i = _a[0]+1; _i < _b[0]; _i += 1) _s += "\n" + lines[_i];
	return _s + "\n" + string_copy(lines[_b[0]], 1, _b[1]);
}

delete_sel = function() {
	if (!sel_on()) return false;
	var _a = sel_from();
	var _b = sel_to();
	lines[_a[0]] = string_copy(lines[_a[0]], 1, _a[1])
	             + string_copy(lines[_b[0]], _b[1]+1, string_length(lines[_b[0]])-_b[1]);
	if (_b[0] > _a[0]) array_delete(lines, _a[0]+1, _b[0]-_a[0]);
	caret_line = _a[0];
	caret_col = _a[1];
	sel_line = -1;
	sel_col = -1;
	return true;
}

insert_text = function(_s) {
	if (_s == "") return;
	_s = string_replace_all(_s, "\t", "    ");
	delete_sel();
	var _p = string_split(_s, "\n");
	var _cur = lines[caret_line];
	var _head = string_copy(_cur, 1, caret_col);
	var _tail = string_copy(_cur, caret_col+1, string_length(_cur)-caret_col);
	var _n = array_length(_p);
	lines[caret_line] = _head + _p[0];
	if (_n > 1) {
		for (var _i = 1; _i < _n; _i += 1) array_insert(lines, caret_line+_i, _p[_i]);
		lines[caret_line+_n-1] = _p[_n-1] + _tail;
		caret_line = caret_line+_n-1;
		caret_col = string_length(_p[_n-1]);
	} else {
		lines[caret_line] += _tail;
		caret_col += string_length(_s);
	}
}

backspace = function() {
	if (delete_sel()) return;
	if (caret_col > 0) {
		lines[caret_line] = string_delete(lines[caret_line], caret_col, 1);
		caret_col -= 1;
	} else if (caret_line > 0) {
		var _prev = lines[caret_line-1];
		caret_col = string_length(_prev);
		lines[caret_line-1] = _prev + lines[caret_line];
		array_delete(lines, caret_line, 1);
		caret_line -= 1;
	}
}

del_forward = function() {
	if (delete_sel()) return;
	if (caret_col < string_length(lines[caret_line])) {
		lines[caret_line] = string_delete(lines[caret_line], caret_col+1, 1);
	} else if (caret_line < array_length(lines)-1) {
		lines[caret_line] += lines[caret_line+1];
		array_delete(lines, caret_line+1, 1);
	}
}

word_left = function() {
	if (caret_col == 0) {
		if (caret_line > 0) set_caret(caret_line-1, string_length(lines[caret_line-1]));
		return;
	}
	var _l = lines[caret_line];
	var _c = caret_col;
	while (_c > 0 && string_char_at(_l, _c) == " ") _c -= 1;
	while (_c > 0 && string_char_at(_l, _c) != " ") _c -= 1;
	set_caret(caret_line, _c);
}

word_right = function() {
	var _len = string_length(lines[caret_line]);
	if (caret_col >= _len) {
		if (caret_line < array_length(lines)-1) set_caret(caret_line+1, 0);
		return;
	}
	var _l = lines[caret_line];
	var _c = caret_col;
	while (_c < _len && string_char_at(_l, _c+1) != " ") _c += 1;
	while (_c < _len && string_char_at(_l, _c+1) == " ") _c += 1;
	set_caret(caret_line, _c);
}

select_all = function() {
	sel_line = 0;
	sel_col = 0;
	set_caret(array_length(lines)-1, string_length(lines[array_length(lines)-1]), true);
}

get_text = function() {
	var _s = lines[0];
	for (var _i = 1; _i < array_length(lines); _i += 1) _s += "\n" + lines[_i];
	return _s;
}

set_text = function(_t) {
	_t = string_replace_all(string_replace_all(_t, "\r\n", "\n"), "\r", "\n");
	_t = string_replace_all(_t, "\t", "    ");
	lines = string_split(_t, "\n");
	if (array_length(lines) == 0) lines = [""];
	caret_line = 0;
	caret_col = 0;
	sel_line = -1;
	sel_col = -1;
	scroll_y = 0;
	scroll_x = 0;
}

copy_sel = function() {
	clipboard_set_text(sel_on() ? sel_text() : get_text());
}

cut_sel = function() {
	if (sel_on()) {
		clipboard_set_text(sel_text());
		delete_sel();
	} else {
		clipboard_set_text(get_text());
		clear_all();
	}
}

paste = function() {
	if (!clipboard_has_text()) return;
	insert_text(clipboard_get_text());
}

clear_all = function() {
	lines = [""];
	caret_line = 0;
	caret_col = 0;
	sel_line = -1;
	sel_col = -1;
	scroll_y = 0;
	scroll_x = 0;
	output_lines = [];
	output_ok = true;
}

output_add = function(_line, _ok) {
	array_push(output_lines, _line);
	while (array_length(output_lines) > output_max) array_delete(output_lines, 0, 1);
	output_ok = _ok;
}

run_script = function() {
	var _code = get_text();
	output_lines = [];
	if (string_length(_code) == 0) {
		output_add("nothing to run", false);
		return;
	}
	var _core = variable_global_exists("lua_scripts") ? global.lua_scripts : noone;
	if (!instance_exists(_core) || !variable_instance_exists(_core, "compile")) {
		show_debug_message("[lua] core missing or not initialized (id " + string(_core) + "), recreating");
		_core = instance_create_depth(0, 0, 0, lua_script_core);
		global.lua_scripts = _core;
		if (!variable_instance_exists(_core, "compile")) {
			output_add("core init failed, see console", false);
			return;
		}
	}
	var _name = "scratch";
	if (string_pos("api.register", _code) > 0) {
		var _compiled = _core.compile(_name, _code);
		if (!_compiled.ok) {
			var _err = string_split(_compiled.err, "\n");
			for (var _i = 0; _i < min(output_max, array_length(_err)); _i += 1) output_add(_err[_i], false);
			return;
		}
		var _actions = _core.actions(_name);
		if (array_length(_actions) == 0) {
			output_add("no actions registered", false);
			return;
		}
		for (var _j = 0; _j < array_length(_actions); _j += 1) {
			var _action = _actions[_j];
			var _result = _core.run(_name, _action.aid, script_ui_ctx());
			if (_result.ok) {
				output_add("[" + _action.aid + "] " + _result.result, true);
			} else {
				output_add("[" + _action.aid + "] " + _result.err, false);
			}
		}
		return;
	}
	var _scratch = _core.eval(_code, script_ui_ctx());
	if (_scratch.ok) {
		output_add("ok: " + string(_scratch.result), true);
	} else {
		var _lines = string_split(_scratch.err, "\n");
		for (var _k = 0; _k < min(output_max, array_length(_lines)); _k += 1) output_add(_lines[_k], false);
	}
}
