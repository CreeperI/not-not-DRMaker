if (ui_blocked()) exit;

//Ctrl+Z 撤销 / Ctrl+Shift+Z 或 Ctrl+Y 重做（播放中、拖拽中由 undo_back/undo_forward 自己拒绝）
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
    if(show_question("Are you sure to EXIT ?"))
    {
        game_restart();
    }
}

if (ui_key_press(vk_f1))
{
    script_window_open();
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
	        show_message("Saved!");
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
	        //变速预览按 dms 轴建档，先把 dms 桶建好（13k 音符约十几毫秒，只在这一帧）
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
	
	//横向吸附：整个区域 16 轨道（16*25 px）等分成 pos_grid 格。
	//先取整数格号再乘回去，0 与 16 两条边界都能精确落上，也不会有浮点漂移。
	//横向吸附网格：整个 0~16 轨道区域等分成 pos_grid 格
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
}

//event_user(0) 必须是 maker_controller 自己的用户事件，所以留在 with(maker) 外面
if (!maker.edit_mode){
	event_user(0);
}
