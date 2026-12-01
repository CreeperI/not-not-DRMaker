event_inherited();
btn_index = function() {
	return btn_hovered() ? 1 : maker.edit_mode;
}
btn_activate = function() {
	maker.edit_mode = !maker.edit_mode;
}
