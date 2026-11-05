if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(mouse_check_button_pressed(mb_any))
    {
        image_index=0;
    }
    else
    {
        image_index=1;
    }
    if(mouse_check_button_released(mb_any))
    {
        if(show_question("This is a very dangerous option . I will save the data at BACKUP folder and do it . Are you sure ?"))
        {
            with(maker){ kakidashi(BACKUP_SAVE); kakidashi(SONGS_SAVE); }
            show_message("Saved!");
            room_goto(room2);
        }
    }
}
else
{
    image_index=0;
}

