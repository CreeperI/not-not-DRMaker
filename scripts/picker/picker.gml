#macro PICK_BEAT 0
#macro PICK_NID 1

global.pick = undefined;

function pick_active() {
	return is_struct(global.pick);
}

/// @description 开始拾取：_mode 为 PICK_BEAT / PICK_NID，_cb 收到取到的值
function pick_begin(_mode, _cb) {
	global.pick = { mode: _mode, cb: _cb, armed: false };
	return true;
}

function pick_cancel() {
	global.pick = undefined;
}
