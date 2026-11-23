if(mouse_x>x&&mouse_x<x+128&&mouse_y>y&&mouse_y<y+64)
{
    if(ui_press(mb_any))
    {
        image_index=0;
        //
        
        maker.alarm[1]=1;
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

