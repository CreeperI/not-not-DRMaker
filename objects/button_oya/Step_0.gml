if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(mouse_check_button_pressed(mb_any))
    {
        image_index=0;
        maker.current_oya=get_integer("Change the PARENT to :",maker.current_oya);
        maker.current_oya_ref=note_by_nid(maker.note_list,maker.current_oya);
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

