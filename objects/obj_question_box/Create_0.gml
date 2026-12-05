event_inherited();
panel_w = 640;
panel_h = 180;
panel_x = (room_width-panel_w)*0.5;
panel_y = (room_height-panel_h)*0.5;
title = "";

text_pad = 26;
line_h = 20;
btn_w = 100;
btn_h = 34;
lines = [];
cfg = undefined;
armed = false;
btn_yes = {x:0, y:0, w:btn_w, h:btn_h, label:"Yes"};
btn_no = {x:0, y:0, w:btn_w, h:btn_h, label:"No"};

wrap_text = function(_s, _w) {
	var _out = [];
	var _paras = string_split(_s, "\n");
	for (var _p = 0; _p < array_length(_paras); _p += 1) {
		var _para = _paras[_p];
		var _line = "";
		var _space = 0;
		for (var _i = 1; _i <= string_length(_para); _i += 1) {
			var _ch = string_char_at(_para, _i);
			if (_line != "" && string_width(_line + _ch) > _w) {
				if (_space > 0) {
					array_push(_out, string_copy(_line, 1, _space-1));
					_line = string_copy(_line, _space+1, string_length(_line)-_space);
				} else {
					array_push(_out, _line);
					_line = "";
				}
				_space = 0;
			}
			_line += _ch;
			if (_ch == " ") _space = string_length(_line);
		}
		array_push(_out, _line);
	}
	if (array_length(_out) == 0) _out = [""];
	return _out;
}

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
	btn_yes.x = panel_x+panel_w-text_pad-btn_w;
	btn_yes.y = panel_y+panel_h-22-btn_h;
	btn_no.x = btn_yes.x-btn_w-10;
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
