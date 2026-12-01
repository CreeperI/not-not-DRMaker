event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	undo_begin("Change BEAT");
	maker.BEAT = real(get_string("Change the global BEAT to :", string(maker.BEAT)));
}
