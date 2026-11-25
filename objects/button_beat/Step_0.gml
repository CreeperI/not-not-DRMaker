if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(ui_press(mb_any))
    {
        image_index=0;
        undo_begin("Change BEAT");
        maker.BEAT=real(get_string("Change the global BEAT to :",string(maker.BEAT)));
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

