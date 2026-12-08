event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	input_box_open({
		title: "Change the global BPM to :",
		value: string(maker.bpm_list[0].val)
	})
	.Then(method(self, function(_s) {
		undo_begin("Change BPM");
		undo_tbl_set(0, maker.bpm_list[0]);
		maker.bpm_list[0].val = real(_s);
		maker.bpm_dirty = true;
	}));
}
