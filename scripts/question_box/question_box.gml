/// @param _cfg {text, yes, no, on_yes, on_no}
function question_box_open(_cfg) {
	if (ui_blocked()) return noone;
	var _qb = instance_create_depth(0, 0, -9999, obj_question_box);
	_qb.setup(_cfg);
	return _qb;
}
