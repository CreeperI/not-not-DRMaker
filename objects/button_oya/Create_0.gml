event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	input_box_open({
		title: "Change the PARENT to :",
		value: string(maker.current_oya),
		on_confirm: method(self, function(_s) {
			maker.current_oya = int64(real(_s));
			maker.current_oya_ref = note_by_nid(maker.note_list, maker.current_oya);
		})
	});
}
