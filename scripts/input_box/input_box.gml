/// @param _cfg {title, value, on_confirm, on_cancel}
function input_box_open(_cfg) {
	if (ui_blocked()) return noone;
	var _ib = instance_create_depth(0, 0, -9999, obj_input_text);
	_ib.setup(_cfg);
	return _ib;
}
