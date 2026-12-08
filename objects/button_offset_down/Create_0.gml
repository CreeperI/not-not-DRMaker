event_inherited();
btn_w = 32;
btn_h = 32;
btn_down = function() {
	return ui_hold(mb_any);
}
btn_trigger = function() {
	return ui_release(mb_any);
}
btn_activate = function() {
	if (ui_release(mb_left)) {
		undo_begin("Change OFFSET");
		maker.OFFSET -= 0.01;
		maker.bpm_dirty = true;
	}
	if (ui_release(mb_right)) {
		undo_begin("Change OFFSET");
		maker.OFFSET -= 0.1;
		maker.bpm_dirty = true;
	}
}
