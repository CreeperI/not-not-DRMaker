event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	maker.current_up = !maker.current_up;
}
