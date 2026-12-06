function draw_center() {
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
}

function draw_leftup() {
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
}

function draw_text_shadow(x, y, text){
	var c,a,t;
	c=draw_get_color();
	a=draw_get_alpha();
	t=string_hash_to_newline(text);
	draw_set_alpha(0.5);
	draw_set_color(c_black);
	draw_text(x+1,y+1+global.text_y_shift,t);
	draw_set_alpha(a);
	draw_set_color(c);
	draw_text(x,y+global.text_y_shift,t);
}

/// @description 按 UI 字体基准的垂直位置绘制文字
function ui_text(x, y, s) {
	draw_text(x, y + global.text_y_shift, s);
}

/// @description 按 UI 字体基准的垂直位置绘制变换文字
function ui_text_transformed(x, y, s, xs, ys, ang) {
	draw_text_transformed(x, y + global.text_y_shift, s, xs, ys, ang);
}

function draw_thick_rect(ltx,lty,rbx,rby,filled,ln_thick=1,color_ln=c_white,color_fil=c_black,alp_fil=0.5){
    var oCol=draw_get_colour()
    var oAlp=draw_get_alpha()
    if (filled){
        draw_set_alpha(oAlp*alp_fil)
        draw_set_colour(color_fil)
        draw_rectangle(ltx,lty,rbx,rby,false)
    }
    draw_set_alpha(oAlp)
    draw_set_colour(color_ln)
    for (var i=0;i<ln_thick;i++){
        draw_rectangle(ltx+i,lty+i,rbx-i,rby+i,true)  
    }
    draw_set_colour(oCol)
}

/// @description 绘制上边 (x1,y1)-(x2,y1)、下边 (x3,y2)-(x4,y2) 的带纹理四边形，竖直方向先裁剪到 [_ytop,_ybot] 再插值 UV
function draw_texture(texid, x1, x2, x3, x4, y1, y2, _ytop=VIEW_BAND_TOP, _ybot=VIEW_BAND_BOTTOM) {
	var _d,_ya,_yb,_ta,_tb;
	_d=y2-y1;
	if(_d==0) return;
	_ya=max(min(y1,y2),_ytop);
	_yb=min(max(y1,y2),_ybot);
	if(_ya>=_yb) return;
	_ta=(_ya-y1)/_d;
	_tb=(_yb-y1)/_d;
	draw_primitive_begin_texture(pr_trianglestrip,texid);
	draw_vertex_texture_color(lerp(x1,x3,_ta),_ya,0,_ta,c_white,1);
	draw_vertex_texture_color(lerp(x2,x4,_ta),_ya,1,_ta,c_white,1);
	draw_vertex_texture_color(lerp(x1,x3,_tb),_yb,0,_tb,c_white,1);
	draw_vertex_texture_color(lerp(x2,x4,_tb),_yb,1,_tb,c_white,1);
	draw_primitive_end();
}

/// @description 按当前字体计算右上角 BPM/SC 表格的列宽、行高与位置
function timing_table_metrics() {
	if (variable_global_exists("timing_table_cache") && global.timing_table_cache.font == global.FONT) {
		return global.timing_table_cache;
	}
	var _old_font = draw_get_font();
	draw_set_font(global.FONT);
	var _info = font_get_info(global.FONT);
	var _text_h = is_struct(_info) ? max(1, round(_info.size)) : 9;
	var _text_off = 0;
	if (is_struct(_info)) {
		var _base_ao = variable_global_exists("text_base_ao") ? global.text_base_ao : 4;
		_text_off = round(_info.ascender - _base_ao - _text_h);
	}
	var _cw = string_width("000000") + 4;
	draw_set_font(_old_font);
	global.timing_table_cache = {
		font: global.FONT,
		col_w: _cw,
		row_h: _text_h + 8,
		text_off: _text_off,
		bpm_x: 1200,
		bpm_y: 80,
		sc_x: max(1400, 1200 + _cw * 3 + 50),
		sc_y: 80
	};
	return global.timing_table_cache;
}

/// @description 绘制表格网格，相邻单元格共用同一条边
function draw_table_grid(_x, _y, _cw, _ch, _cols, _rows) {
	for (var _i = 0; _i <= _cols; _i += 1) {
		draw_line(_x + _i * _cw, _y, _x + _i * _cw, _y + _rows * _ch);
	}
	for (var _j = 0; _j <= _rows; _j += 1) {
		draw_line(_x, _y + _j * _ch, _x + _cols * _cw, _y + _j * _ch);
	}
}

function col_to_rgb(col)
{
    return make_colour_rgb(colour_get_blue(col),colour_get_green(col),colour_get_red(col))
}

/// @description 按像素宽度换行，保留原有换行；超长单词按字符拆
function wrap_text(_s, _w) {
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