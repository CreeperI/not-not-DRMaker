if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(ui_press(mb_any))
    {
        image_index=0;
        undo_begin("Change OFFSET");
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


