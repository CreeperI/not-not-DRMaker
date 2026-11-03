//MOUSE WHEEL UP
if(mouse_wheel_up())
{
    var changingWidth;
    changingWidth=false
    if ((keyboard_check(ord("E")) || keyboard_check(ord("Q"))) ){
        current_width+=0.05;
        changingWidth=true
        
    }
    if(mouse_x<1200 && !changingWidth)
    {
        if(keyboard_check(vk_control))
        {
            if(keyboard_check(vk_shift))
            {
                viewy+=0.01;
            }
            else
            {
                viewy+=0.1;
            }
            viewy=min(viewy,4);
        }
        else
        {
            if (keyboard_check(vk_shift))
            {
                current_ss+=1;
                current_ss=round(current_ss);
            }
            else
            {
                current_ss+=1/current_wari;
            }
        }
    }
    else if(mouse_x<1400)
    {
        dBPM-=1;
        dBPM=max(dBPM,0);
    }
    else
    {
        dSC-=1;
        dSC=max(dSC,0);
    }
    
}