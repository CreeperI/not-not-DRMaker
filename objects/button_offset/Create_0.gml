event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	input_box_open({
		title: "Change the OFFSET to :",
		value: string(maker.OFFSET)
	})
	.Then(method(self, function(_s) {
		undo_begin("Change OFFSET");
		maker.OFFSET = real(_s);
		maker.bpm_dirty = true;
	}));
}
