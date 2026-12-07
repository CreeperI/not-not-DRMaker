var _typed = keyboard_string;
keyboard_string = "";

if (!armed) {
	armed = true;
	exit;
}

if (keyboard_check_pressed(vk_escape)) {
	cancel();
	exit;
}

if (keyboard_check_pressed(vk_enter)) {
	confirm();
	exit;
}

edit.handle_input(_typed);

if (mouse_check_button_pressed(mb_left)
	&& point_in_rectangle(ui_mouse_x(), mouse_y, field_x, field_y, field_x+field_w, field_y+field_h)) {
	set_caret_from_mouse(ui_mouse_x());
}

if (mouse_check_button_released(mb_left)) {
	if (point_in_rectangle(ui_mouse_x(), mouse_y, btn_ok.x, btn_ok.y, btn_ok.x+btn_ok.w, btn_ok.y+btn_ok.h)) {
		confirm();
		exit;
	}
	if (point_in_rectangle(ui_mouse_x(), mouse_y, btn_cancel.x, btn_cancel.y, btn_cancel.x+btn_cancel.w, btn_cancel.y+btn_cancel.h)) {
		cancel();
		exit;
	}
}

ensure_caret();
