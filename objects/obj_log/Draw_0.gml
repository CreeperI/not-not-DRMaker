var _ui_cam_x = ui_camera_pan_begin();

var _old_font = draw_get_font();
var _old_col = draw_get_color();
var _old_alpha = draw_get_alpha();
var _old_ha = draw_get_halign();
var _old_va = draw_get_valign();

draw_set_font(global.FONT);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
line_h = string_height("Ag") + 6;

for (var _ci = array_length(active)-1; _ci >= 0; _ci -= 1) {
	if (alpha_of(active[_ci]) < 0) array_delete(active, _ci, 1);
}

if (open) {
	var _px = 12;
	var _pw = max_w + 24;
	var _pbot = room_height - 30;
	var _pad = 10;

	if (history_dirty) {
		history_flat = [];
		for (var _hi = 0; _hi < array_length(history); _hi += 1) {
			var _hm = history[_hi];
			var _hl = lines_of(_hm);
			for (var _hj = 0; _hj < array_length(_hl); _hj += 1) {
				array_push(history_flat, { text: _hl[_hj], color: _hm.color });
			}
		}
		history_dirty = false;
	}

	var _total = array_length(history_flat);
	var _max_h = room_height - 70;
	var _fit = max(1, floor((_max_h - _pad*2) / line_h));
	var _max_scroll = max(0, _total - _fit);
	scroll = clamp(scroll, 0, _max_scroll);

	var _rows = min(_total, _fit);
	if (_total <= 0) _rows = 1;
	var _ptop = _pbot - (_pad*2 + _rows*line_h);

	draw_set_alpha(0.5);
	draw_set_color(c_black);
	draw_rectangle(_px, _ptop, _px+_pw, _pbot, false);
	draw_set_alpha(1);

	if (_total <= 0) {
		draw_set_color(c_gray);
		ui_text(_px+12, _ptop+_pad, "no stored log");
	} else {
		var _draw_n = min(_fit, _total - scroll);
		for (var _k = 0; _k < _draw_n; _k += 1) {
			var _idx = _total - 1 - scroll - _k;
			if (_idx < 0) break;
			var _entry = history_flat[_idx];
			var _ly = _pbot - _pad - (_k+1)*line_h;
			draw_set_color(_entry.color);
			ui_text(_px+12, _ly, _entry.text);
		}
	}
} else {
	var _x = 16;
	var _y = room_height - 18;
	var _trows = 0;
	for (var _ti = array_length(active)-1; _ti >= 0; _ti -= 1) {
		var _m = active[_ti];
		var _a = alpha_of(_m);
		if (_a <= 0) continue;
		var _ls = lines_of(_m);
		var _n = array_length(_ls);
		if (_trows > 0 && _trows + _n > max_lines) break;
		var _top = _y - _n*line_h;

		draw_set_alpha(0.4 * _a);
		draw_set_color(c_black);
		draw_rectangle(_x-4, _top, _x+max_w+4, _y, false);

		for (var _j = 0; _j < _n; _j += 1) {
			var _ty = _top + _j*line_h + 3;
			draw_set_alpha(0.5 * _a);
			draw_set_color(c_black);
			ui_text(_x+1, _ty+1, _ls[_j]);
			draw_set_alpha(_a);
			draw_set_color(_m.color);
			ui_text(_x, _ty, _ls[_j]);
		}

		_y = _top - 4;
		_trows += _n;
	}
}

draw_set_font(_old_font);
draw_set_color(_old_col);
draw_set_alpha(_old_alpha);
draw_set_halign(_old_ha);
draw_set_valign(_old_va);

ui_camera_pan_end(_ui_cam_x);
