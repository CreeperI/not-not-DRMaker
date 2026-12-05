event_inherited();
btn_w = 64;
btn_h = 64;
btn_down = function() {
	return ui_hold(mb_any);
}
btn_activate = function() {
	if (show_question("Are you sure to EXIT ?")) game_end();
}
