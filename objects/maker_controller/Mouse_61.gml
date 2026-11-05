if (global.on_other_operate) exit;
//MOUSE WHEEL DOWN
with(maker)
{
    if(mouse_wheel_down())
    {
        var changingWidth;
        changingWidth=false
        if ((keyboard_check(ord("E")) ||keyboard_check(ord("Q"))) && current_width>0.05){
            width_step(-1);
            changingWidth=true
        }
        if(mouse_x<1200 && !changingWidth)
        {
            if(keyboard_check(vk_control))
            {
                if(keyboard_check(vk_shift))
                {
                    viewy-=0.01;
                }
                else
                {
                    viewy-=0.1;
                }
                viewy=max(viewy,0.1);
            }
            else
            {
                if (keyboard_check(vk_shift))
                {
                    current_ss-=1;
                    current_ss=round(current_ss);
                }
                else
                {
                    current_ss-=1/current_wari;
                }
            }
        }
        else if(mouse_x<1400)
        {
            dBPM+=1;
            dBPM=min(dBPM,array_length(bpm_list)-1);
        }
        else
        {
            dSC+=1;
            dSC=min(dSC,array_length(sc_list)-1);
        }
    }
}
