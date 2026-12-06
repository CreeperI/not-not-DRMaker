if (open) {
	if (log_slash_pressed() || keyboard_check_pressed(vk_escape)) {
		open = false;
		ui_close();
		keyboard_clear(vk_escape);
	} else {
		if (mouse_wheel_up()) scroll += 1;
		if (mouse_wheel_down()) scroll -= 1;
	}
} else if (!ui_blocked() && log_slash_pressed()) {
	open = true;
	scroll = 0;
	history_dirty = true;
	ui_open(self);
}
