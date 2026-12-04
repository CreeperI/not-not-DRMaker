/// @param _cfg {title, value, on_confirm, on_cancel}
function input_box_open(_cfg) {
	var _ib = variable_global_exists("input_box_id") ? global.input_box_id : noone;
	if (instance_exists(_ib) && _ib.active) {
		_ib.ask(_cfg);
		return _ib;
	}
	if (ui_blocked()) return noone;
	_ib = instance_create_depth(0, 0, -10000, obj_input_text);
	global.input_box_id = _ib;
	_ib.ask(_cfg);
	return _ib;
}
