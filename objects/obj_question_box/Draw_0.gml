event_inherited();

var _old_font = draw_get_font();
var _old_col = draw_get_color();
var _old_alpha = draw_get_alpha();
var _old_ha = draw_get_halign();
var _old_va = draw_get_valign();

draw_set_font(global.FONT);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);

draw_set_color($e8e8e8);
draw_set_halign(fa_center);
for (var _i = 0; _i < array_length(lines); _i += 1) {
	ui_text(panel_x+panel_w*0.5, panel_y+30+_i*line_h, lines[_i]);
}
draw_set_halign(fa_left);

var _btns = [btn_yes, btn_no];
for (var _j = 0; _j < array_length(_btns); _j += 1) {
	var _b = _btns[_j];
	var _hover = point_in_rectangle(ui_mouse_x(), mouse_y, _b.x, _b.y, _b.x+_b.w, _b.y+_b.h);
	draw_set_color(_hover ? $FF9922 : $3a3a3a);
	draw_rectangle(_b.x, _b.y, _b.x+_b.w, _b.y+_b.h, false);
	draw_set_color(c_white);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	ui_text(_b.x+_b.w*0.5, _b.y+_b.h*0.5, _b.label);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
}

draw_set_font(_old_font);
draw_set_color(_old_col);
draw_set_alpha(_old_alpha);
draw_set_halign(_old_ha);
draw_set_valign(_old_va);
