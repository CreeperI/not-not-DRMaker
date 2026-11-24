event_inherited();

var _old_font = draw_get_font();
var _old_col = draw_get_color();
var _old_alpha = draw_get_alpha();
var _old_ha = draw_get_halign();
var _old_va = draw_get_valign();

draw_set_font(global.FONT);
draw_set_alpha(1);
draw_set_valign(fa_top);
draw_set_halign(fa_left);
draw_set_color(c_white);
draw_text(panel_x+18, panel_y+16, title);

draw_set_halign(fa_right);
draw_set_color(c_gray);
draw_text(panel_x+panel_w-18, panel_y+16, "F2 / Esc close    Ctrl+Enter run    wheel scrolls");

draw_set_halign(fa_left);
draw_set_color($161616);
draw_rectangle(list_x, list_y, list_x+list_w, list_y+list_h, false);

var _rows = floor(list_h/row_h);
var _last_row = min(array_length(scripts), list_scroll+_rows);
for (var _li = list_scroll; _li < _last_row; _li++) {
	var _ry = list_y+(_li-list_scroll)*row_h;
	if (_li == cur_script) {
		draw_set_color($3a3a3a);
		draw_rectangle(list_x+2, _ry+2, list_x+list_w-2, _ry+row_h-2, false);
	}
	draw_set_color(scripts[_li].ok ? $d0d0d0 : c_red);
	draw_set_valign(fa_middle);
	draw_text(list_x+12, _ry+row_h*0.5, scripts[_li].id);
	draw_set_valign(fa_top);
}
if (array_length(scripts) == 0) {
	draw_set_color(c_gray);
	draw_set_valign(fa_top);
	draw_text(list_x+12, list_y+12, "no scripts found");
}

for (var _ai = 0; _ai < array_length(action_rects); _ai++) {
	var _ar = action_rects[_ai];
	var _on = (_ar.index == cur_action);
	var _ahot = rect_hit(_ar);
	draw_set_color(_on ? $FF9922 : (_ahot ? $6a6a6a : $3a3a3a));
	draw_rectangle(_ar.x, _ar.y, _ar.x+_ar.w, _ar.y+_ar.h, false);
	draw_set_color(_on ? c_black : c_white);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	var _alabel = scripts[cur_script].actions[_ar.index].label;
	if (_alabel == "") _alabel = scripts[cur_script].actions[_ar.index].aid;
	draw_text(_ar.x+_ar.w*0.5, _ar.y+_ar.h*0.5, _alabel);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
}

if (cur_script >= 0 && cur_action >= 0) {
	draw_set_color(c_gray);
	draw_set_valign(fa_top);
	draw_text(main_x, desc_y, fit_text(scripts[cur_script].actions[cur_action].desc, main_w));
}

draw_set_color($141414);
draw_rectangle(main_x-8, param_y-6, main_x+main_w+8, param_y+param_h+4, false);

for (var _fi = 0; _fi < array_length(fields); _fi++) {
	var _fy = field_y(_fi);
	if (_fy+param_row_h <= param_y || _fy >= param_y+param_h) continue;
	var _fd = fields[_fi];
	var _mid = _fy+param_row_h*0.5;
	var _label = _fd.label;
	if ((_fd.kind == "int" || _fd.kind == "number") && (_fd.lo != "" || _fd.hi != "")) {
		_label += " ("+(_fd.lo == "" ? "..." : _fd.lo)+".."+(_fd.hi == "" ? "..." : _fd.hi)+")";
	}
	draw_set_color(c_gray);
	draw_set_halign(fa_left);
	draw_set_valign(fa_middle);
	draw_text(main_x, _mid, fit_text(_label, ctrl_x-main_x-16));

	switch (_fd.kind) {
		case "int":
		case "number":
		case "string":
		case "any":
		{
			var _thot = point_in_rectangle(mouse_x, mouse_y, ctrl_x, _fy+12, ctrl_x+340, _fy+44);
			draw_set_color((focus == _fi) ? $2a2a2a : (_thot ? $242424 : $1a1a1a));
			draw_rectangle(ctrl_x, _fy+12, ctrl_x+340, _fy+44, false);
			draw_set_color((focus == _fi) ? $cccccc : $555555);
			draw_rectangle(ctrl_x, _fy+12, ctrl_x+340, _fy+44, true);
			if (focus == _fi && _fd.te.sel_on()) {
				var _sel_a = _fd.te.sel_from();
				var _sel_b = _fd.te.sel_to();
				var _sel_x0 = clamp(ctrl_x+8+_fd.te.col_x(0, _sel_a[1]), ctrl_x+8, ctrl_x+332);
				var _sel_x1 = clamp(ctrl_x+8+_fd.te.col_x(0, _sel_b[1]), ctrl_x+8, ctrl_x+332);
				draw_set_color(make_color_rgb(90, 140, 220));
				draw_set_alpha(0.45);
				draw_rectangle(_sel_x0, _fy+16, _sel_x1, _fy+40, false);
				draw_set_alpha(1);
			}
			draw_set_color($e0e0e0);
			draw_set_halign(fa_left);
			draw_set_valign(fa_middle);
			draw_text(ctrl_x+8, _mid, fit_text(_fd.te.get_text(), 324));
			if (focus == _fi) {
				var _cx = min(ctrl_x+8+_fd.te.col_x(0, _fd.te.caret_col), ctrl_x+332);
				draw_set_color(c_white);
				draw_line(_cx, _fy+16, _cx, _fy+40);
			}
			break;
		}
		case "range":
		{
			var _lo = (_fd.lo == "") ? 0 : real(_fd.lo);
			var _hi = (_fd.hi == "") ? _lo : real(_fd.hi);
			var _t = (_hi == _lo) ? 0 : clamp((_fd.num-_lo)/(_hi-_lo), 0, 1);
			var _tx = ctrl_x+_t*460;
			draw_set_color($2a2a2a);
			draw_rectangle(ctrl_x, _fy+24, ctrl_x+460, _fy+34, false);
			draw_set_color($FF9922);
			draw_rectangle(ctrl_x, _fy+24, _tx, _fy+34, false);
			draw_set_color(c_white);
			draw_rectangle(_tx-4, _fy+18, _tx+4, _fy+40, false);
			draw_set_color($d0d0d0);
			draw_set_halign(fa_left);
			draw_set_valign(fa_middle);
			draw_text(ctrl_x+470, _mid, num_text(_fd.num));
			break;
		}
		case "bool":
		{
			var _bhot = point_in_rectangle(mouse_x, mouse_y, ctrl_x, _fy+12, ctrl_x+30, _fy+42);
			draw_set_color(_fd.on ? $FF9922 : (_bhot ? $3a3a3a : $242424));
			draw_rectangle(ctrl_x, _fy+14, ctrl_x+28, _fy+42, false);
			draw_set_color($888888);
			draw_rectangle(ctrl_x, _fy+14, ctrl_x+28, _fy+42, true);
			if (_fd.on) {
				draw_set_color(c_white);
				draw_line(ctrl_x+6, _fy+28, ctrl_x+12, _fy+35);
				draw_line(ctrl_x+12, _fy+35, ctrl_x+22, _fy+20);
			}
			draw_set_color(c_gray);
			draw_set_valign(fa_middle);
			draw_text(ctrl_x+38, _mid, _fd.on ? "on" : "off");
			break;
		}
		case "enum":
		{
			var _ehot = point_in_rectangle(mouse_x, mouse_y, ctrl_x, _fy+12, ctrl_x+340, _fy+44);
			draw_set_color((_ehot || open_enum == _fi) ? $2a2a2a : $1a1a1a);
			draw_rectangle(ctrl_x, _fy+12, ctrl_x+340, _fy+44, false);
			draw_set_color($555555);
			draw_rectangle(ctrl_x, _fy+12, ctrl_x+340, _fy+44, true);
			draw_set_color($e0e0e0);
			draw_set_valign(fa_middle);
			draw_set_halign(fa_left);
			if (array_length(_fd.values) > 0) draw_text(ctrl_x+8, _mid, _fd.values[_fd.sel]);
			draw_set_halign(fa_right);
			draw_set_color(c_gray);
			draw_text(ctrl_x+330, _mid, "v");
			draw_set_halign(fa_left);
			break;
		}
	}
}

draw_set_valign(fa_top);
draw_set_halign(fa_left);
draw_set_color(status_ok ? c_green : c_red);
draw_text(main_x, status_y, fit_text(status, main_w));

if (!is_undefined(core) && instance_exists(core) && variable_instance_exists(core, "lua_log")) {
	var _log = core.lua_log;
	var _start = max(0, array_length(_log)-log_lines);
	for (var _gi = _start; _gi < array_length(_log); _gi++) {
		draw_set_color(c_gray);
		draw_text(main_x, log_y+(_gi-_start)*20, fit_text(_log[_gi], main_w));
	}
}

var _btns = [[btn_run, "Run"], [btn_refresh, "Refresh"], [btn_close, "Close"]];
for (var _bi = 0; _bi < array_length(_btns); _bi++) {
	var _r = _btns[_bi][0];
	draw_set_color(rect_hit(_r) ? $FF9922 : $3a3a3a);
	draw_rectangle(_r.x, _r.y, _r.x+_r.w, _r.y+_r.h, false);
	draw_set_color(c_white);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_text(_r.x+_r.w*0.5, _r.y+_r.h*0.5, _btns[_bi][1]);
}

if (open_enum >= 0 && open_enum < array_length(fields)) {
	var _ef = fields[open_enum];
	var _efy = field_y(open_enum);
	if (_efy+param_row_h > param_y && _efy < param_y+param_h) {
		var _dy = _efy+44;
		var _n = array_length(_ef.values);
		draw_set_color($0b0b0b);
		draw_rectangle(ctrl_x, _dy, ctrl_x+300, _dy+_n*24+4, false);
		draw_set_color($555555);
		draw_rectangle(ctrl_x, _dy, ctrl_x+300, _dy+_n*24+4, true);
		draw_set_halign(fa_left);
		draw_set_valign(fa_middle);
		for (var _vi = 0; _vi < _n; _vi++) {
			var _viy = _dy+_vi*24;
			draw_set_color(point_in_rectangle(mouse_x, mouse_y, ctrl_x, _viy, ctrl_x+300, _viy+24)
				? $3a3a3a : ((_vi == _ef.sel) ? $242424 : $0b0b0b));
			draw_rectangle(ctrl_x+1, _viy+1, ctrl_x+299, _viy+23, false);
			draw_set_color(c_white);
			draw_text(ctrl_x+10, _viy+12, _ef.values[_vi]);
		}
	}
}

draw_set_font(_old_font);
draw_set_color(_old_col);
draw_set_alpha(_old_alpha);
draw_set_halign(_old_ha);
draw_set_valign(_old_va);
