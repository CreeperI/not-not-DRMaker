function script_window_open(_text = "",save_addr=undefined) {
	var _win = instance_find(obj_script_window, 0);
	if (_win != noone) return _win;
	if (ui_blocked()) return noone;
	_win = instance_create_depth(0, 0, -9999, obj_script_window);
	if (is_string(_text) && _text != "") 
        _win.set_text(_text);
    _win.set_save_addr(save_addr);
	return _win;
}

function script_panel_open() {
	var _win = instance_find(obj_script_panel, 0);
	if (_win != noone) return _win;
	if (ui_blocked()) return noone;
	return instance_create_depth(0, 0, -9999, obj_script_panel);
}

function script_ui_ctx() {
	var _ctx = {};
	if (instance_exists(maker)) {
		_ctx.cursor = maker.current_ss;
		_ctx.lane = maker.current_pos;
		_ctx.wari = maker.current_wari;
		_ctx.offset = maker.OFFSET;
		_ctx.beat = maker.BEAT;
		_ctx.bpmn = array_length(maker.bpm_list);
		_ctx.scn = array_length(maker.sc_list);
		_ctx.nextnid = maker.next_nid;
		_ctx.oya = maker.current_oya;
		_ctx.playing = maker.play;
		_ctx.notes = array_length(maker.note_list);
	}
	return _ctx;
}
