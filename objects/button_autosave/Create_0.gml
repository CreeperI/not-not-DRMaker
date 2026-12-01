event_inherited();
btn_w = 128;
btn_h = 64;
btn_index = function() {
	return btn_hovered() ? !maker.AUTOSAVE : maker.AUTOSAVE;
}
btn_activate = function() {
	maker.AUTOSAVE = !maker.AUTOSAVE;
}
