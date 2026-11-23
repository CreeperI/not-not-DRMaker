var _shift = keyboard_check(vk_shift);
var _ctrl = keyboard_check(vk_control);

if (keyboard_check_pressed(vk_escape)) {
	close();
	exit;
}

if (mouse_guard && !mouse_check_button(mb_left)) mouse_guard = false;

for (var _bi = 0; _bi < array_length(buttons); _bi += 1) {
	var _btn = buttons[_bi];
	_btn.hover = point_in_rectangle(mouse_x, mouse_y, _btn.x, _btn.y, _btn.x+_btn.w, _btn.y+btn_h);
	if (!mouse_guard && _btn.hover && mouse_check_button_pressed(mb_left)) {
		switch (_btn.action) {
			case "run":   run_script(); break;
			case "clear": clear_all(); break;
			case "close": close(); exit;
		}
	}
}

if (!mouse_guard && mouse_check_button_pressed(mb_left)
	&& point_in_rectangle(mouse_x, mouse_y, edit_x, edit_y, edit_x+edit_w, edit_y+edit_h)) {
	set_caret(scroll_y+floor((mouse_y-edit_y-5)/line_h), scroll_x+floor((mouse_x-text_x)/char_w), _shift);
}

if (point_in_rectangle(mouse_x, mouse_y, edit_x, edit_y, edit_x+edit_w, edit_y+edit_h)) {
	if (mouse_wheel_up()) scroll_y -= 3;
	if (mouse_wheel_down()) scroll_y += 3;
}

if (_ctrl) {
	if (keyboard_check_pressed(ord("A"))) select_all();
	if (keyboard_check_pressed(ord("C"))) copy_sel();
	if (keyboard_check_pressed(ord("X"))) cut_sel();
	if (keyboard_check_pressed(ord("V"))) paste();
	if (keyboard_check_pressed(vk_enter)) run_script();
}

if (keyboard_check_pressed(vk_backspace)) backspace();
if (keyboard_check_pressed(vk_delete)) del_forward();
if (keyboard_check_pressed(vk_tab)) insert_text("    ");

if (keyboard_check_pressed(vk_enter) && !_ctrl) {
	var _el = lines[caret_line];
	var _ind = "";
	for (var _pi = 1; _pi <= string_length(_el); _pi += 1) {
		if (string_char_at(_el, _pi) != " ") break;
		_ind += " ";
	}
	insert_text("\n" + _ind);
}

if (keyboard_check_pressed(vk_left)) {
	if (!_shift && sel_on()) {
		var _sa = sel_from();
		set_caret(_sa[0], _sa[1]);
	} else if (_ctrl) {
		word_left();
	} else if (caret_col > 0) {
		set_caret(caret_line, caret_col-1, _shift);
	} else if (caret_line > 0) {
		set_caret(caret_line-1, string_length(lines[caret_line-1]), _shift);
	}
}

if (keyboard_check_pressed(vk_right)) {
	if (!_shift && sel_on()) {
		var _sb = sel_to();
		set_caret(_sb[0], _sb[1]);
	} else if (_ctrl) {
		word_right();
	} else if (caret_col < string_length(lines[caret_line])) {
		set_caret(caret_line, caret_col+1, _shift);
	} else if (caret_line < array_length(lines)-1) {
		set_caret(caret_line+1, 0, _shift);
	}
}

if (keyboard_check_pressed(vk_up) && caret_line > 0) {
	set_caret(caret_line-1, min(caret_col, string_length(lines[caret_line-1])), _shift);
}

if (keyboard_check_pressed(vk_down) && caret_line < array_length(lines)-1) {
	set_caret(caret_line+1, min(caret_col, string_length(lines[caret_line+1])), _shift);
}

if (keyboard_check_pressed(vk_home)) {
	if (_ctrl) set_caret(0, 0, _shift); else set_caret(caret_line, 0, _shift);
}

if (keyboard_check_pressed(vk_end)) {
	if (_ctrl) set_caret(array_length(lines)-1, string_length(lines[array_length(lines)-1]), _shift);
	else set_caret(caret_line, string_length(lines[caret_line]), _shift);
}

if (keyboard_check_pressed(vk_pageup)) set_caret(max(0, caret_line-visible_lines), caret_col, _shift);
if (keyboard_check_pressed(vk_pagedown)) set_caret(min(array_length(lines)-1, caret_line+visible_lines), caret_col, _shift);

var _typed = keyboard_string;
if (_typed != "") {
	keyboard_string = "";
	var _clean = "";
	for (var _ti = 1; _ti <= string_length(_typed); _ti += 1) {
		var _ch = string_char_at(_typed, _ti);
		var _oc = ord(_ch);
		if (_oc >= 32 && _oc != 127) _clean += _ch;
	}
	if (_clean != "") insert_text(_clean);
}

scroll_y = clamp(scroll_y, 0, max(0, array_length(lines)-visible_lines));
if (caret_line < scroll_y) scroll_y = caret_line;
if (caret_line >= scroll_y+visible_lines) scroll_y = caret_line-visible_lines+1;
scroll_y = clamp(scroll_y, 0, max(0, array_length(lines)-visible_lines));

if (caret_col < scroll_x) scroll_x = caret_col;
if (caret_col > scroll_x+max_cols-1) scroll_x = caret_col-max_cols+1;
scroll_x = max(0, scroll_x);
