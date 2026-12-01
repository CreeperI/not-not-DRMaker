event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	undo_begin("Change OFFSET");
	maker.OFFSET = real(get_string("Change the OFFSET to :", string(maker.OFFSET)));
}
