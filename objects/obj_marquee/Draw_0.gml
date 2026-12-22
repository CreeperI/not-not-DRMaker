if(!is_undefined(maker.range_from))
{
    var _y0,_y1,_a,_b;
    _y0 = 750 - (maker.range_from - maker.current_sss)*600*maker.viewy;
    _y1 = _y0;
    var _tx = maker.track_x;
    var _tr = _tx + maker.track_w;
    if(mouse_in(_tx,0,_tr,900)) _y1 = 750 - (maker.current_ichi - maker.current_sss)*600*maker.viewy;
    _a = min(_y0,_y1);
    _b = max(_y0,_y1);

    draw_set_color(line_col);
    draw_set_alpha(fill_alpha);
    draw_rectangle(_tx,_a,_tr,_b,false);
    draw_set_alpha(1);
    draw_line_width(_tx,_y0,_tr,_y0,4);
    if(_y1 != _y0) draw_line_width(_tx,_y1,_tr,_y1,4);
}

if(!grab || !dragging) exit;

draw_set_alpha(1);
draw_thick_rect(min(x0,x1),min(y0,y1),max(x0,x1),max(y0,y1),true,line_thick,line_col,fill_col,fill_alpha);
