var _h=get_height();
hovered=point_in_rectangle(mouse_x,mouse_y,x,y,x+w,y+_h);
if(hovered && mouse_check_button_pressed(mb_left) && is_callable(on_click))
{
    on_click(self);
}
