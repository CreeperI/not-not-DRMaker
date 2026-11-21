if(mouse_x>x&&mouse_x<x+40&&mouse_y>y&&mouse_y<y+40)
{
    if(mouse_check_button(mb_any))
    {
        image_index=0;
    }
    else
    {
        image_index=1;
    }
    if(mouse_check_button_released(mb_any))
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

