btn_w = sprite_width;
btn_h = sprite_height;
btn_idx_idle = 0;
btn_idx_hover = 1;
btn_idx_down = 0;

btn_hovered = function() {
	return mouse_in(x, y, x+btn_w, y+btn_h);
}

btn_down = function() {
	return ui_press(mb_any);
}

btn_trigger = function() {
	return ui_release(mb_left);
}

btn_index = function() {
	if (!btn_hovered()) return btn_idx_idle;
	if (btn_down()) return btn_idx_down;
	return btn_idx_hover;
}

btn_visible = function() {
	return true;
}

btn_activate = function() {
}
