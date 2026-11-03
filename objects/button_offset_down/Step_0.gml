if(mouse_x>x&&mouse_x<x+32&&mouse_y>y&&mouse_y<y+32)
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
        maker.OFFSET-=0.01;
    }
    if(mouse_check_button_released(mb_right))
    {
        maker.OFFSET-=0.1;
    }
}
else
{
    image_index=0;
}


