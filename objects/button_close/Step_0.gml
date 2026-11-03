if(mouse_x>x&&mouse_x<x+64&&mouse_y>y&&mouse_y<y+64)
{
    if(mouse_check_button(mb_any))
    {
        image_index=0;
    }
    else
    {
        image_index=1;
    }
    if(mouse_check_button_released(mb_left))
    {
        if(show_question("Are you sure to EXIT ?"))
        {
            game_end();
        }
    }
}
else
{
    image_index=0;
}
if(keyboard_check_pressed(vk_escape))
{
    if(show_question("Are you sure to EXIT ?"))
    {
        game_end();
    }
}

