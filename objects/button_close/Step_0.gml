if(mouse_x>x&&mouse_x<x+64&&mouse_y>y&&mouse_y<y+64)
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
if(ui_key_press(vk_escape))
{
    if(show_question("Are you sure to EXIT ?"))
    {
        game_end();
    }
}

