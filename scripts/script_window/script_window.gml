/// @description 打开脚本输入窗口；已经开着时直接把那个实例返回。
/// @param _text 可选，预填进编辑区的文本
function script_window_open(_text = "") {
	var _win = instance_find(obj_script_window, 0);
	if (_win != noone) return _win;
	if (ui_blocked()) return noone;
	_win = instance_create_depth(0, 0, -9999, obj_script_window);
	if (is_string(_text) && _text != "") _win.set_text(_text);
	return _win;
}

/// @description 打开脚本面板（扫描 EXTERNAL TOOLS/scripts、按 schema 生成参数界面）；已经开着时返回已有实例
function script_panel_open() {
	var _win = instance_find(obj_script_panel, 0);
	if (_win != noone) return _win;
	if (ui_blocked()) return noone;
	return instance_create_depth(0, 0, -9999, obj_script_panel);
}
