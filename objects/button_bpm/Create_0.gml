event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	undo_begin("Change BPM");
	undo_tbl_set(0, maker.bpm_list[0]);
	maker.bpm_list[0].val = real(get_string("Change the global BPM to :", string(maker.bpm_list[0].val)));
}
