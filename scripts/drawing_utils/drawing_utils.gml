function draw_center() {
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
}

function draw_leftup() {
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
}

function draw_text_shadow(x, y, text){
	var c,a;
	c=draw_get_color();
	a=draw_get_alpha();
	draw_set_alpha(0.5);
	draw_set_color(c_black);
	draw_text(x+1,y+1,string_hash_to_newline(text));
	draw_set_alpha(a);
	draw_set_color(c);
	draw_text(x,y,string_hash_to_newline(text));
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

function draw_texture(texid, x1, y1, x2, y2, x3, y3, x4, y4) {
	draw_primitive_begin_texture(pr_trianglestrip,texid);
	draw_vertex_texture_color(x1,y1,0,0,c_white,1);
	draw_vertex_texture_color(x2,y2,1,0,c_white,1);
	draw_vertex_texture_color(x3,y3,0,1,c_white,1);
	draw_vertex_texture_color(x4,y4,1,1,c_white,1);
	draw_primitive_end();
}

function col_to_rgb(col)
{
    return make_colour_rgb(colour_get_blue(col),colour_get_green(col),colour_get_red(col))
}