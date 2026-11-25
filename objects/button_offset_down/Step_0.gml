if(mouse_x>x&&mouse_x<x+32&&mouse_y>y&&mouse_y<y+32)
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
        undo_begin("Change OFFSET");
        maker.OFFSET-=0.01;
    }
    if(ui_release(mb_right))
    {
        undo_begin("Change OFFSET");
        maker.OFFSET-=0.1;
    }
}
else
{
    image_index=0;
}


