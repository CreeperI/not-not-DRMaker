event_inherited();
panel_w = 720;
panel_h = 192;
panel_x = (room_width-panel_w)*0.5;
panel_y = (room_height-panel_h)*0.5;
title = "Input";
title_lines = [""];
line_h = 20;
armed = false;

text_pad = 12;
field_x = panel_x+24;
field_y = panel_y+62;
field_w = panel_w-48;
field_h = 44;
field_text_w = field_w-text_pad*2;
text_x = field_x+text_pad;

btn_w = 200;
btn_h = 34;
btn_ok = {x:panel_x+48, y:panel_y+panel_h-24-btn_h, w:btn_w, h:btn_h};
btn_cancel = {x:panel_x+panel_w-48-btn_w, y:btn_ok.y, w:btn_w, h:btn_h};

edit = new TextEdit(false);
cfg = undefined;
view_px = 0;

setup = function(_cfg) {
	cfg = _cfg;
	if (variable_struct_exists(_cfg, "title") && !is_undefined(_cfg.title)) title = _cfg.title;
	var _val = "";
	if (variable_struct_exists(_cfg, "value") && !is_undefined(_cfg.value)) _val = string(_cfg.value);

	var _f = draw_get_font();
	draw_set_font(global.FONT);
	line_h = string_height("Ag");
	title_lines = wrap_text(title, panel_w-48);
	var _extra = (array_length(title_lines)-1)*line_h;
	panel_h = 192+_extra;
	panel_y = (room_height-panel_h)*0.5;
	field_y = panel_y+62+_extra;
	btn_ok.y = panel_y+panel_h-24-btn_h;
	btn_cancel.y = btn_ok.y;
	draw_set_font(_f);

	edit.set_text(_val);
	edit.select_all();
	view_px = 0;
	ensure_caret();
	armed = false;
	keyboard_string = "";
}

ensure_caret = function() {
	var _f = draw_get_font();
	draw_set_font(global.FONT);
	var _x = edit.col_x(0, edit.caret_col);
	draw_set_font(_f);
	if (_x-view_px > field_text_w-16) view_px = _x-(field_text_w-16);
	if (_x-view_px < 0) view_px = _x;
	view_px = max(0, view_px);
}

set_caret_from_mouse = function(_mx) {
	var _f = draw_get_font();
	draw_set_font(global.FONT);
	var _px = _mx-text_x+view_px;
	var _len = string_length(edit.lines[0]);
	var _c = 0;
	while (_c < _len && edit.col_x(0, _c+1) <= _px) _c += 1;
	draw_set_font(_f);
	edit.set_caret(0, _c, keyboard_check(vk_shift));
	ensure_caret();
}

confirm = function() {
	finish(true);
}

cancel = function() {
	finish(false);
}

finish = function(_ok) {
	var _c = cfg;
	var _s = edit.get_text();
	cfg = undefined;
	keyboard_string = "";
	ui_close();
	if (is_struct(_c)) {
		if (_ok) {
			if (variable_struct_exists(_c, "on_confirm") && !is_undefined(_c.on_confirm)) _c.on_confirm(_s);
		} else if (variable_struct_exists(_c, "on_cancel") && !is_undefined(_c.on_cancel)) {
			_c.on_cancel();
		}
	}
	instance_destroy();
}
