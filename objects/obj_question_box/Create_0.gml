event_inherited();
panel_w = 640;
panel_h = 180;
panel_x = (room_width-panel_w)*0.5;
panel_y = (room_height-panel_h)*0.5;
title = "";

text_pad = 26;
line_h = 20;
btn_w = 200;
btn_h = 34;
lines = [];
cfg = undefined;
armed = false;
btn_yes = {x:0, y:0, w:btn_w, h:btn_h, label:"Yes"};
btn_no = {x:0, y:0, w:btn_w, h:btn_h, label:"No"};

setup = function(_cfg) {
	cfg = _cfg;
	var _text = "";
	if (variable_struct_exists(_cfg, "text") && !is_undefined(_cfg.text)) _text = string(_cfg.text);
	if (variable_struct_exists(_cfg, "yes") && !is_undefined(_cfg.yes)) btn_yes.label = string(_cfg.yes);
	if (variable_struct_exists(_cfg, "no") && !is_undefined(_cfg.no)) btn_no.label = string(_cfg.no);

	var _f = draw_get_font();
	draw_set_font(global.FONT);
	line_h = string_height("Ag");
	lines = wrap_text(_text, panel_w-text_pad*2);
	draw_set_font(_f);

	panel_h = 30+array_length(lines)*line_h+24+btn_h+22;
	panel_y = (room_height-panel_h)*0.5;
	btn_yes.x = panel_x+text_pad;
	btn_yes.y = panel_y+panel_h-22-btn_h;
	btn_no.x = panel_x+panel_w-text_pad-btn_w;
	btn_no.y = btn_yes.y;
	armed = false;
	keyboard_string = "";
}

finish = function(_yes) {
	var _c = cfg;
	cfg = undefined;
	keyboard_string = "";
	ui_close();
	if (is_struct(_c)) {
		if (_yes) {
			if (variable_struct_exists(_c, "on_yes") && !is_undefined(_c.on_yes)) _c.on_yes();
		} else if (variable_struct_exists(_c, "on_no") && !is_undefined(_c.on_no)) {
			_c.on_no();
		}
	}
	instance_destroy();
}
