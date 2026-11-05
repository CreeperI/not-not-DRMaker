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
	draw_text(x+1,y+1,t);
	draw_set_alpha(a);
	draw_set_color(c);
	draw_text(x,y,t);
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

/// @description 画一条上边 (x1,y1)-(x2,y1)、下边 (x3,y2)-(x4,y2) 的带纹理四边形，V 从上边的 0 到下边的 1。
///              竖直方向先裁剪到 [_ytop,_ybot] 再按比例插值 V：可见部分显示的是正确的渐变切片，
///              顶点坐标也不会离屏幕太远（高流速下长条两端能相距几十万像素）。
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

function col_to_rgb(col)
{
    return make_colour_rgb(colour_get_blue(col),colour_get_green(col),colour_get_red(col))
}