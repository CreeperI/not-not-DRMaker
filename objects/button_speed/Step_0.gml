if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(mouse_check_button_pressed(mb_any))
    {
        image_index=0;
        maker.PLAYSPEED=real(get_string("Change the OFFSET to :",string(maker.PLAYSPEED)));
        if(maker.PLAYSPEED<0.1)
        {
            maker.PLAYSPEED=0.1;
            show_message("Min 0.1 !");
        }
        if(maker.play)
        {
            audio_sound_pitch(maker.musicID,maker.PLAYSPEED);
        }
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

