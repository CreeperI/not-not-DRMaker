if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(mouse_check_button_pressed(mb_any))
    {
        image_index=0;
        maker.OFFSET=real(get_string("Change the OFFSET to :",string(maker.OFFSET)));
    }
    else
    {
        image_index=1;
    }
}
else
{
    image_index=0;
}


