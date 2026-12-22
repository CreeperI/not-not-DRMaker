if(!pick_active()) exit;

var _nid;
_nid = -1;
if(global.pick.mode == PICK_NID)
{
    with(onpu)
    {
        if(is_struct(noteStruct) && mouse_in_self()) _nid = noteStruct.nid;
    }
}

draw_set_alpha(1);

if(global.pick.mode == PICK_BEAT)
{
    var _y;
    _y = 750 - (maker.current_ichi - maker.current_sss)*600*maker.viewy;
    draw_set_color(c_orange);
    draw_line_width(maker.track_x,_y,maker.track_x+maker.track_w,_y,4);
}
else if(global.pick.mode == PICK_NID && _nid >= 0)
{
    with(onpu)
    {
        if(is_struct(noteStruct) && noteStruct.nid == _nid)
            draw_thick_rect(x,y-0.5*sprite_height,x+sprite_width,y+0.5*sprite_height,false,2,c_yellow);
    }
}

draw_set_color(c_white);
draw_line(mouse_x-9,mouse_y,mouse_x-3,mouse_y);
draw_line(mouse_x+3,mouse_y,mouse_x+9,mouse_y);
draw_line(mouse_x,mouse_y-9,mouse_x,mouse_y-3);
draw_line(mouse_x,mouse_y+3,mouse_x,mouse_y+9);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
if(global.pick.mode == PICK_BEAT)
{
    draw_text_shadow(mouse_x+16,mouse_y+14,"beat "+string_format(maker.current_ichi,-1,3));
}
else if(global.pick.mode == PICK_NID)
{
    draw_text_shadow(mouse_x+16,mouse_y+14,(_nid >= 0) ? "nid "+string(_nid) : "点击一个 note");
}
