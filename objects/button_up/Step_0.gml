if(mouse_x>x&&mouse_x<x+64&&mouse_y>y&&mouse_y<y+64)
{
    if(ui_hold(mb_any))
    {
        image_index=0;
    }
    else
    {
        image_index=1;
    }
    if(ui_release(mb_left))
    {
        maker.current_ss+=1;
    }
    if(ui_release(mb_right))
    {
        maker.current_ss+=10;
    }
}
else
{
    image_index=0;
}

visible=!maker.play;

