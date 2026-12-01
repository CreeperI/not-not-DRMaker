event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	maker.current_oya = get_integer("Change the PARENT to :", maker.current_oya);
	maker.current_oya_ref = note_by_nid(maker.note_list, maker.current_oya);
}
