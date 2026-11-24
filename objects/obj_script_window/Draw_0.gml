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
draw_set_color(c_white);
draw_text(panel_x+20, panel_y+14, title);
draw_set_halign(fa_right);
draw_set_color(c_gray);
draw_text(panel_x+panel_w-20, panel_y+14, "F1/Esc close    Ctrl+Enter run    Ctrl+A/C/V    Shift+arrows");

draw_set_halign(fa_left);
draw_set_color(c_black);
draw_set_alpha(0.65);
draw_rectangle(edit_x, edit_y, edit_x+edit_w, edit_y+edit_h, false);
draw_set_alpha(1);
draw_set_color($2a2a2a);
draw_rectangle(edit_x, edit_y, edit_x+gutter_w, edit_y+edit_h, false);

var _scroll_px = edit.scroll_px();
var _scroll_row = edit.scroll_y;

if (edit.sel_on()) {
	draw_set_color(make_color_rgb(90, 140, 220));
	draw_set_alpha(0.4);
	var _s0 = edit.sel_from();
	var _s1 = edit.sel_to();
	var _srow0 = max(_s0[0], _scroll_row);
	var _srow1 = min(_s1[0], _scroll_row+visible_lines-1);
	for (var _si = _srow0; _si <= _srow1; _si += 1) {
		var _sc0 = (_si == _s0[0]) ? _s0[1] : 0;
		var _sc1 = (_si == _s1[0]) ? _s1[1] : string_length(edit.lines[_si]);
		var _sx = max(text_x+edit.col_x(_si, _sc0)-_scroll_px, text_x);
		var _ex = min(text_x+edit.col_x(_si, _sc1)-_scroll_px, edit_x+edit_w-6);
		if (_ex > _sx) {
			var _sy = edit_y+5+(_si-_scroll_row)*line_h;
			draw_rectangle(_sx, _sy, _ex, _sy+line_h-2, false);
		}
	}
	draw_set_alpha(1);
}

draw_set_font(fnt_consolas);
var _last = min(edit.line_count()-1, _scroll_row+visible_lines-1);
for (var _li = _scroll_row; _li <= _last; _li += 1) {
	var _ly = edit_y+5+(_li-_scroll_row)*line_h;
	draw_set_halign(fa_right);
	draw_set_color(c_gray);
	draw_text(edit_x+gutter_w-8, _ly, string(_li+1));
	draw_set_halign(fa_left);
	draw_set_color($d0d0d0);
	draw_text(text_x, _ly, string_copy(edit.lines[_li], edit.scroll_x+1, max_cols));
}

if (((current_time div 450) mod 2) == 0 && edit.caret_line >= _scroll_row && edit.caret_line <= _last) {
	var _cx = text_x+edit.col_x(edit.caret_line, edit.caret_col)-_scroll_px;
	if (_cx >= text_x-1 && _cx <= edit_x+edit_w-4) {
		var _cy = edit_y+5+(edit.caret_line-_scroll_row)*line_h;
		draw_set_color(c_white);
		draw_rectangle(_cx, _cy, _cx+2, _cy+line_h-2, false);
	}
}

draw_set_font(global.FONT);
draw_set_valign(fa_top);
draw_set_halign(fa_left);
for (var _oi = 0; _oi < array_length(output_lines); _oi += 1) {
	var _ol = output_lines[_oi];
	if (string_length(_ol) > 150) _ol = string_copy(_ol, 1, 147) + "...";
	draw_set_color(output_ok ? c_green : c_red);
	draw_text(output_x, output_y+_oi*20, _ol);
}

draw_set_color(c_gray);
var _ctx_now = script_ui_ctx();
draw_text(panel_x+20, btn_y+12, "Ln "+string(edit.caret_line+1)+", Col "+string(edit.caret_col+1)
	+ "    ctx: cursor="+string(_ctx_now.cursor)+" lane="+string(_ctx_now.lane)+" notes="+string(_ctx_now.notes));

draw_set_valign(fa_middle);
draw_set_halign(fa_center);
for (var _di = 0; _di < array_length(buttons); _di += 1) {
	var _db = buttons[_di];
	draw_set_alpha(1);
	draw_set_color(_db.hover ? $FF9922 : $3a3a3a);
	draw_rectangle(_db.x, _db.y, _db.x+_db.w, _db.y+btn_h, false);
	draw_set_color(c_white);
	draw_text(_db.x+_db.w*0.5, _db.y+btn_h*0.5, _db.label);
}

draw_set_font(_old_font);
draw_set_color(_old_col);
draw_set_alpha(_old_alpha);
draw_set_halign(_old_ha);
draw_set_valign(_old_va);
