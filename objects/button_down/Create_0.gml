event_inherited();
btn_w = 64;
btn_h = 64;
btn_down = function() {
	return ui_hold(mb_any);
}
btn_trigger = function() {
	return ui_release(mb_any);
}
btn_visible = function() {
	return !maker.play;
}
btn_activate = function() {
	if (ui_release(mb_left) && maker.current_ss > 0) maker.current_ss -= 1;
	if (ui_release(mb_right)) {
		if (maker.current_ss >= 10) maker.current_ss -= 10;
		else maker.current_ss = 0;
	}
}
