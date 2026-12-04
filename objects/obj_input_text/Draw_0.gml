event_inherited();

var _old_font = draw_get_font();
var _old_col = draw_get_color();
var _old_alpha = draw_get_alpha();
var _old_ha = draw_get_halign();
var _old_va = draw_get_valign();

draw_set_font(global.FONT);
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
draw_set_alpha(1);

draw_set_color(c_white);
draw_text(panel_x+24, panel_y+30, title);

draw_set_color($1a1a1a);
draw_rectangle(field_x, field_y, field_x+field_w, field_y+field_h, false);
draw_set_color($666666);
draw_rectangle(field_x, field_y, field_x+field_w, field_y+field_h, true);

var _line = edit.lines[0];
var _len = string_length(_line);
var _start = 0;
while (_start < _len && edit.col_x(0, _start+1) <= view_px) _start += 1;
var _end = _start;
while (_end < _len && edit.col_x(0, _end+1)-view_px <= field_text_w) _end += 1;

if (edit.sel_on()) {
	var _a = edit.sel_from();
	var _b = edit.sel_to();
	var _sx = clamp(text_x+edit.col_x(0, _a[1])-view_px, field_x+2, field_x+field_w-2);
	var _ex = clamp(text_x+edit.col_x(0, _b[1])-view_px, field_x+2, field_x+field_w-2);
	if (_ex > _sx) {
		draw_set_color(make_color_rgb(90, 140, 220));
		draw_set_alpha(0.35);
		draw_rectangle(_sx, field_y+6, _ex, field_y+field_h-6, false);
		draw_set_alpha(1);
	}
}

draw_set_color($e8e8e8);
draw_text(text_x+edit.col_x(0, _start)-view_px, field_y+field_h*0.5, string_copy(_line, _start+1, _end-_start));

var _cx = clamp(text_x+edit.col_x(0, edit.caret_col)-view_px, field_x+2, field_x+field_w-3);
draw_set_color(c_white);
draw_line(_cx, field_y+9, _cx, field_y+field_h-9);

draw_set_color(c_gray);
draw_text(panel_x+24, btn_ok.y+btn_h*0.5, "Enter confirm    Esc cancel");

var _btns = [{b:btn_ok, label:"OK"}, {b:btn_cancel, label:"Cancel"}];
for (var _i = 0; _i < array_length(_btns); _i += 1) {
	var _b = _btns[_i].b;
	var _hover = point_in_rectangle(mouse_x, mouse_y, _b.x, _b.y, _b.x+_b.w, _b.y+_b.h);
	draw_set_color(_hover ? $FF9922 : $3a3a3a);
	draw_rectangle(_b.x, _b.y, _b.x+_b.w, _b.y+_b.h, false);
	draw_set_color(c_white);
	draw_set_halign(fa_center);
	draw_text(_b.x+_b.w*0.5, _b.y+_b.h*0.5, _btns[_i].label);
	draw_set_halign(fa_left);
}

draw_set_font(_old_font);
draw_set_color(_old_col);
draw_set_alpha(_old_alpha);
draw_set_halign(_old_ha);
draw_set_valign(_old_va);
