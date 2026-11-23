if(mouse_x>x&&mouse_x<x+40&&mouse_y>y&&mouse_y<y+40)
{
    if(ui_hold(mb_any))
    {
        image_index=0;
    }
    else
    {
        image_index=1;
    }
    if(ui_release(mb_any))
    {
		maker.cur_xport+=400;		
		maker.update_view()
    }
}
else
{
    image_index=0;
}

visible=!maker.play;

