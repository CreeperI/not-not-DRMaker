event_inherited();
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
	maker.cur_xport += 400;
	maker.update_view();
}
