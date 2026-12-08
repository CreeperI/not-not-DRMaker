if (ui_blocked()) exit;

if (keyboard_check(vk_control) && ui_key_press(ord("Z")))
{
	if (keyboard_check(vk_shift)) undo_forward();
	else undo_back();
}
else if (keyboard_check(vk_control) && ui_key_press(ord("Y")))
{
	undo_forward();
}

if(keyboard_check_pressed(vk_escape))
{
    question_box_open({
        text: "Are you sure to EXIT ?",
        on_yes: method(self, function() {
            room_goto(room_select);
        })
    });
}

if (ui_key_press(vk_f1))
{
    with (maker)
        script_window_open(last_lua_panel_script,[self,"last_lua_panel_script"]);
}

if (ui_key_press(vk_f2))
{
    script_panel_open();
}

with(maker)
{
	if (keyboard_check(vk_control)){
		if(keyboard_check_pressed(ord("S")))
	    {
	        kakidashi(SONGS_SAVE);
	        obj_log.push("[maker] Chart Saved.")
	    }
	}
	else{
		if(keyboard_check_pressed(ord("W")))
		{
		    if(keyboard_check(vk_shift))
		    {
		        current_wari+=1;
		    }
		    else
		    {
		        if(current_wari mod 4 !=0)
		        {
		            current_wari=current_wari div 4 *4;
		        }
		        if(current_wari>=16)
		        {
		            current_wari+=8;
		        }
		        else
		        {
		            current_wari+=4;
		        }
		    }
		    current_ss=round(current_ss*current_wari)/current_wari;
		}
		if(keyboard_check_pressed(ord("S")))
		{
		    if(keyboard_check(vk_shift))
		    {
		        current_wari-=1;
		    }
		    else
		    {
		        if(current_wari mod 4 !=0)
		        {
		            current_wari=current_wari div 4 *4;
		        }
		        else
		        {
		            if(current_wari>=24)
		            {
		                current_wari-=8;
		            }
		            else
		            {
		                current_wari-=4;
		            }
		        }
		    }
		    current_wari=max(current_wari,1);
		    current_ss=round(current_ss*current_wari)/current_wari;
		}
	}
	
	if (ui_hold(mb_middle) and !keyboard_check(vk_shift))
	{
	    current_ss=round(current_ss)
	}
	
	if(keyboard_check_pressed(ord("P"))){
		alarm[0]=-1
	    play=!play;
	    if(play)
	    {
	        SCMODE=keyboard_check(vk_shift);
	        if(SCMODE) note_dms_bins_build(note_dms_bins,note_list);
        
	        if(keyboard_check(vk_control))
	        {
	            //PLAY FROM START
	            musicID=audio_play_sound(musicAsset, 0, false);
	            audio_sound_pitch(musicID,PLAYSPEED);
	            for(var i=0;i<array_length(note_list);i+=1)
	            {
	                if(note_exists(note_list,i) && note_list[i].kind>=1)
	                {
	                    note_list[i].snd=1;
	                }
	            }
	        }
	        else
	        {
	            //PLAY FROM NOW
	            musicID=audio_play_sound(musicAsset, 0, false);
	            audio_sound_set_track_position(musicID,current_ss_to_realtime(current_ss)-OFFSET);
	            audio_sound_pitch(musicID,PLAYSPEED);
	            for(var i=0;i<array_length(note_list);i+=1)
	            {
	                if(note_exists(note_list,i) && note_list[i].kind>=1 && note_list[i].ichi>=current_ss)
	                {
	                    note_list[i].snd=1;
	                }
	            }
	        }
	    }
	    if(!play)
	    {
	        SCMODE=0;
	        audio_stop_sound(musicID);
	        current_ss=round(current_ss*current_wari)/current_wari;
	        for(var i=0;i<array_length(note_list);i+=1)
	        {
	            if(note_exists(note_list,i) && note_list[i].kind>=1)
	            {
	                note_list[i].snd=0
	            }
	        }
	    }
	}
	
	if(keyboard_check_pressed(ord("Z")) && !keyboard_check(vk_control))
	{
	    pos_grid=max(1,pos_grid-1);
	}
	if(keyboard_check_pressed(ord("C")) && !keyboard_check(vk_control))
	{
	    pos_grid=min(256,pos_grid+1);
	}
	if (keyboard_check_pressed(ord("F"))){
		maker.edit_mode=!maker.edit_mode;
	}
	if (keyboard_check_pressed(ord("T"))){
		debugger.enabled=!debugger.enabled;
	}
    if (ui_key_press(vk_left)){
        button_left.btn_activate()
    }
    if (ui_key_press(vk_right)){
        button_right.btn_activate()
    }
}

if (!maker.edit_mode){
	event_user(0);
}
