var _ctrl = keyboard_check(vk_control);
var _shift = keyboard_check(vk_shift);

if (keyboard_check_pressed(vk_escape)) {
	save_and_close();
	exit;
}

if (_ctrl && keyboard_check_pressed(vk_enter)) {
	run_script();
	exit;
}

if (mouse_guard && !mouse_check_button(mb_left)) mouse_guard = false;

for (var _bi = 0; _bi < array_length(buttons); _bi += 1) {
	var _btn = buttons[_bi];
	_btn.hover = point_in_rectangle(ui_mouse_x(), mouse_y, _btn.x, _btn.y, _btn.x+_btn.w, _btn.y+btn_h);
	if (!mouse_guard && _btn.hover && mouse_check_button_pressed(mb_left)) {
		switch (_btn.action) {
			case "run":   run_script(); break;
			case "clear": clear_all(); break;
			case "close": save_and_close(); exit;
		}
	}
}

if (!mouse_guard && mouse_check_button_pressed(mb_left)
	&& point_in_rectangle(ui_mouse_x(), mouse_y, edit_x, edit_y, edit_x+edit_w, edit_y+edit_h)) {
	edit.set_caret(edit.scroll_y+floor((mouse_y-edit_y-5)/line_h), edit.scroll_x+floor((ui_mouse_x()-text_x)/char_w), _shift);
}

if (point_in_rectangle(ui_mouse_x(), mouse_y, edit_x, edit_y, edit_x+edit_w, edit_y+edit_h)) {
	if (mouse_wheel_up()) edit.scroll_y -= 3;
	if (mouse_wheel_down()) edit.scroll_y += 3;
}

var _typed = keyboard_string;
keyboard_string = "";
edit.handle_input(_typed);
edit.ensure_visible(visible_lines, max_cols);
