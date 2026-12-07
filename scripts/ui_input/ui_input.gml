// 有弹窗打开或正在拾取时，编辑器主界面屏蔽输入
function ui_blocked() {
	return pick_active() || ui_modal_open();
}

function ui_modal_open() {
	return variable_global_exists("ui_modal") && !is_undefined(global.ui_modal) && instance_exists(global.ui_modal);
}

function ui_camera_reset() {
	if (!instance_exists(maker)) return;
	var _cam = view_get_camera(0);
	camera_set_view_pos(_cam, 0, camera_get_view_y(_cam));
}

function ui_camera_pan_begin() {
	if (!instance_exists(maker)) return 0;
	var _cam = view_get_camera(0);
	var _x = camera_get_view_x(_cam);
	camera_set_view_pos(_cam, 0, camera_get_view_y(_cam));
	return _x;
}

function ui_camera_pan_end(_x) {
	if (!instance_exists(maker)) return;
	var _cam = view_get_camera(0);
	camera_set_view_pos(_cam, _x, camera_get_view_y(_cam));
}

function ui_open(_inst) {
	global.ui_modal = _inst;
	ui_camera_reset();
}

function ui_close() {
	global.ui_modal = undefined;
	if (!instance_exists(maker)) return;
	var _cam = view_get_camera(0);
	camera_set_view_pos(_cam, -maker.dis_xport, camera_get_view_y(_cam));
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
