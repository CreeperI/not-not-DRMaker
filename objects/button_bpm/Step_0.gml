if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(ui_press(mb_any))
    {
        image_index=0;
        undo_begin("Change BPM");
        undo_tbl_set(0,maker.bpm_list[0]);
        maker.bpm_list[0].val=real(get_string("Change the global BPM to :",string(maker.bpm_list[0].val)));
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
