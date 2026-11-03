if(mouse_x>x&&mouse_x<x+64&&mouse_y>y&&mouse_y<y+64)
{
    if(mouse_check_button(mb_any))
    {
        image_index=0;
    }
    else
    {
        image_index=1;
    }
    if(mouse_check_button_released(mb_left))
    {
        maker.current_ss+=1;
    }
    if(mouse_check_button_released(mb_right))
    {
        maker.current_ss+=10;
    }
}
else
{
    image_index=0;
}

visible=!maker.play;

