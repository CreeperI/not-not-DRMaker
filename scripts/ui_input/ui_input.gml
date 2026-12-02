// 有弹窗打开或正在拾取时，编辑器主界面屏蔽输入
function ui_blocked() {
	return pick_active() || (!is_undefined(global.ui_modal) && instance_exists(global.ui_modal));
}

function ui_open(_inst) {
	global.ui_modal = _inst;
}

function ui_close() {
	global.ui_modal = undefined;
}

function ui_press(_b = mb_left) {
	return !ui_blocked() && mouse_check_button_pressed(_b);
}

function ui_release(_b = mb_left) {
	return !ui_blocked() && mouse_check_button_released(_b);
}

function ui_hold(_b = mb_left) {
	return !ui_blocked() && mouse_check_button(_b);
}

function ui_key_press(_k) {
	return !ui_blocked() && keyboard_check_pressed(_k);
}

function ui_key_hold(_k) {
	return !ui_blocked() && keyboard_check(_k);
}

function ui_wheel_up() {
	return !ui_blocked() && mouse_wheel_up();
}

function ui_wheel_down() {
	return !ui_blocked() && mouse_wheel_down();
}
