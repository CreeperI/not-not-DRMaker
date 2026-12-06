function log_box_get() {
	if (variable_global_exists("log_box") && instance_exists(global.log_box)) return global.log_box;
	var _box = instance_create_depth(0, 0, -100000, obj_log);
	global.log_box = _box;
	return _box;
}

// 191 = VK_OEM_2，也就是主键盘区的 "/"
function log_slash_pressed() {
	return keyboard_check_pressed(191) || keyboard_check_pressed(vk_divide);
}

function log_push(_text, _opts = undefined) {
	var _box = log_box_get();
	_box.push(_text, _opts);
}

function log_clear() {
	if (variable_global_exists("log_box") && instance_exists(global.log_box)) global.log_box.clear();
}
