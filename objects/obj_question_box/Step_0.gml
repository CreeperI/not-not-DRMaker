keyboard_string = "";

if (!armed) {
	armed = true;
	exit;
}

if (keyboard_check_pressed(vk_escape)) {
	finish(false);
	exit;
}

if (keyboard_check_pressed(vk_enter)) {
	finish(true);
	exit;
}

if (mouse_check_button_released(mb_left)) {
	if (point_in_rectangle(ui_mouse_x(), mouse_y, btn_yes.x, btn_yes.y, btn_yes.x+btn_yes.w, btn_yes.y+btn_yes.h)) {
		finish(true);
		exit;
	}
	if (point_in_rectangle(ui_mouse_x(), mouse_y, btn_no.x, btn_no.y, btn_no.x+btn_no.w, btn_no.y+btn_no.h)) {
		finish(false);
		exit;
	}
}
