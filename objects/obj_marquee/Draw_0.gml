if(!is_undefined(maker.range_from))
{
    var _y0,_y1,_a,_b;
    _y0 = 750 - (maker.range_from - maker.current_sss)*600*maker.viewy;
    _y1 = _y0;
    if(mouse_in(0,0,400,900)) _y1 = 750 - (maker.current_ichi - maker.current_sss)*600*maker.viewy;
    _a = min(_y0,_y1);
    _b = max(_y0,_y1);

    draw_set_color(line_col);
    draw_set_alpha(fill_alpha);
    draw_rectangle(0,_a,400,_b,false);
    draw_set_alpha(1);
    draw_line_width(0,_y0,400,_y0,4);
    if(_y1 != _y0) draw_line_width(0,_y1,400,_y1,4);
}

if(!grab || !dragging) exit;

draw_set_alpha(1);
draw_thick_rect(min(x0,x1),min(y0,y1),max(x0,x1),max(y0,y1),true,line_thick,line_col,fill_col,fill_alpha);
