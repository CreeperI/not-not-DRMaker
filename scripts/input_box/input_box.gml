/// @param _cfg {title, value}
/// @return UiPromise
function input_box_open(_cfg) {
	if (ui_blocked()) return ui_promise_reject(global.ui_cancel);
	var _ib = instance_create_depth(0, 0, -9999, obj_input_text);
	return _ib.setup(_cfg);
}
