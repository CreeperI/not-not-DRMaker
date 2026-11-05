var _h=get_height();
var _c=draw_get_color();
var _a=draw_get_alpha();
var _ha=draw_get_halign();
var _va=draw_get_valign();

if(hovered && is_callable(on_hover)) on_hover(self);

draw_set_color(col);
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_rectangle(x,y,x+w,y+_h,true);
draw_text_shadow(x+w*0.5,y+_h*0.5,text);

draw_set_color(_c);
draw_set_alpha(_a);
draw_set_halign(_ha);
draw_set_valign(_va);
