if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    image_index=!maker.AUTOSAVE;
    if(mouse_check_button_released(mb_left))
    {
        maker.AUTOSAVE=!maker.AUTOSAVE;
    }
}
else
{
    image_index=maker.AUTOSAVE;
}

