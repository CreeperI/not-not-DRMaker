/// @param _cfg {text, yes, no}
/// @return UiPromise
function question_box_open(_cfg) {
	if (ui_blocked()) return ui_promise_reject(global.ui_cancel);
	var _qb = instance_create_depth(0, 0, -9999, obj_question_box);
	return _qb.setup(_cfg);
}
