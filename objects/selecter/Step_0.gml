if (ui_blocked()) exit;

if(keyboard_check_pressed(vk_escape))
{
    question_box_open({
        text: "Are you sure to EXIT ?",
        on_yes: method(self, function() {
            game_end();
        })
    });
    exit;
}

if (keyboard_check_pressed(ord("R"))){
    search();
    obj_log.push("[selecter] Reloaded.");
}

y-=(y-ytgt)*0.2;
if(mouse_wheel_down())
{
    ytgt-=233;
}
if(mouse_wheel_up())
{
    ytgt+=233;
}
ytgt=min(max(ytgt,ymin),ymax);


if(list_num>0)
{
    for(var i=0;i<list_num;i+=1)
    {
        if(mouse_in(x,y+50*i,x+500,y+40+50*i))
        {
            if(mouse_check_button_released(mb_left))
            {
                select=i;
                select2=-1;
                select3=-1;
                keyword=string_replace(list_key[i],".ogg","");
                audio_destroy_stream(bgm);
                bgm=audio_create_stream(global.SONG_PATH+list_key[i]);
                audio_play_sound(bgm,0,true);
                
                global.projectname=keyword;
                
                for(var j=0;j<50;j+=1)
                {
                    file_exist[j]=file_exists(global.SONG_PATH+keyword+"."+string(j)+".txt")||file_exists(global.SONG_PATH+keyword+"."+string(j)+".drb")||file_exists(global.SONG_PATH+keyword+"."+string(j)+".dr2");
                }
                
            }
        }
    }
}

if(select>=0)
{
    for(var i=0;i<50;i+=1)
    {
        if(mouse_in(x+550+50*(i mod 10),y+50*select+50*(i div 10),x+590+50*(i mod 10),y+40+50*select+50*(i div 10)))
        {
            if(mouse_check_button_pressed(mb_left))
            {
                select2=i;
                select3=select2;
            }
            if(mouse_check_button_released(mb_left))
            {
                if(select2!=-1)
                {
                    select3=i;
                    if(file_exist[select3]||!file_exist[select2])
                    {
                        select3=select2;
                    }
                }
            }
        }
    }
}

if(select2!=-1)
{
            //Select One Number
            if(select2==select3)
            {
                if(file_exist[select2])
                {
                    if(mouse_check_button_released(mb_left))
                    {
                        if(mouse_in(x+1100,y+50+50*select,x+1400,y+90+50*select))
                        {
                            global.READHARD=select2;
                            global.HARD=select3;
                            global.readflag=1;
                            audio_stop_sound(bgm);
                            room_goto(room1);
                        }
                        if(mouse_in(x+1100,y+100+50*select,x+1400,y+140+50*select))
                        {
                            //
                        }
                        if(mouse_in(x+1100,y+150+50*select,x+1400,y+190+50*select))
                        {
                            select2=-1;
                            select3=-1;
                        }
                    
                    }
                }
                else
                {
                    //NEW CANCEL
                    if(mouse_check_button_released(mb_left))
                    {
                        if(mouse_in(x+1100,y+50+50*select,x+1400,y+90+50*select))
                        {
                            global.READHARD=select2;
                            global.HARD=select3;
                            global.readflag=0;
                            audio_stop_sound(bgm);
                            room_goto(room1);
                        }
                        if(mouse_in(x+1100,y+100+50*select,x+1400,y+140+50*select))
                        {
                            select2=-1;
                            select3=-1;
                        }
                    }
                }
            }
            else
            {
                //Open Select2 Write Select3
                    if(mouse_check_button_released(mb_left))
                    {
                        if(mouse_in(x+1100,y+50+50*select,x+1400,y+90+50*select))
                        {
                            global.READHARD=select2;
                            global.HARD=select3;
                            global.readflag=1;
                            audio_stop_sound(bgm);
                            room_goto(room1);
                        }
                        if(mouse_in(x+1100,y+100+50*select,x+1400,y+140+50*select))
                        {
                            select2=-1;
                            select3=-1;
                        }
                    }
            }
}

