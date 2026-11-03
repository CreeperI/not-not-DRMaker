var xlt=x,ylt=y,xrb=x+width,yrb=y+height;
if (mouse_in(xlt,ylt,xrb,yrb)){
    draw_set_colour(c_black);
    draw_set_alpha(0.3);
    draw_rectangle(xlt,ylt,xrb,yrb,false)
    draw_set_alpha(0);
}