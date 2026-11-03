if(bpm_dirty)
{
    beat_to_realtime();
    bpm_dirty=false;
    sc_dirty=true;
}
if(sc_dirty)
{
    scr_get_scr();
    sc_dirty=false;
}
my=(600-(mouse_y-150))/(600*viewy);
jy=round(my*current_wari)/current_wari;
current_ichi=current_ss+jy;
if(keyboard_check(vk_shift))
{
    current_pos=(mouse_x div 13)*0.05;
}
else
{
    current_pos=(mouse_x div 13)*0.5;
}

if(keyboard_check(vk_control))
{
    if(keyboard_check_pressed(ord("S")))
    {
        /*
        if(keyboard_check(vk_alt))
        {
            global.projectname=get_string("Enter the new name of project :",global.projectname)
        }
        */
        kakidashi();
        show_message("Saved!");
    }
}
else
{
    if(keyboard_check_pressed(ord("K")))
    {
        current_kindmax+=1;
        if(current_kindmax>3)
        {
            current_kindmax=0;
        }
        current_kind=1;
        show_message("KindMax change to 1~" + string(kind_max[current_kindmax]));
    }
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
    if(keyboard_check_pressed(ord("A")))
    {
        current_kind-=1;
        if(current_kind<=0)
        {
            current_kind=kind_max[current_kindmax];
        }
        kind_light=2;
    }
    if(keyboard_check_pressed(ord("D")))
    {
        current_kind+=1;
        if(current_kind>kind_max[current_kindmax])
        {
            current_kind=1;
        }
        kind_light=2;
    }
    
    if(keyboard_check_pressed(ord("Q")))
    {
        if (keyboard_check(vk_shift))
        {
            if(current_width>0.1)
            {
                current_width-=0.1;
            }
            else
            {
                mouse_light=1;
            }
        }
        else
        {
            if(current_width>0.5)
                {
                    current_width-=0.5;
                }
                else
                {
                    mouse_light=1;
                }
        }
    } 
    if(keyboard_check_pressed(ord("E")))
    {
        if (keyboard_check(vk_shift))
        {
            if(1)
            {
                current_width+=0.1;
            }
            //else
            //{
            //    mouse_light=1;
            //}
        }
        else
        {
            if(current_width<=16)
                {
                    current_width+=0.5;
                }
                else
                {
                    mouse_light=1;
                }
        }
    }
}
    
if(keyboard_check_pressed(ord("B")))
{
    current_kind=10;
}

//CURRENT_SS RESET
if (mouse_check_button(mb_middle) and !keyboard_check(vk_shift))
{
    current_ss=round(current_ss)
}


if(mouse_check_button_released(mb_left)) drag_note=undefined;
if(mouse_check_button_pressed(mb_left) && !keyboard_check(vk_control)) drag_note=undefined;

//MAKE ONPU
if(mouse_check_button_pressed(mb_left) && naka() && !keyboard_check(vk_control)&& !play)
{
    var n_ms;
    n_ms=(current_ss_to_realtime(current_ichi)-OFFSET)*1000;
    note_list[current_id]=new note(current_id,current_kind,current_ichi,current_pos,current_width,current_up,current_oya,n_ms,scr_SHINDO_to_DSHINDO(n_ms+OFFSET*1000),"");
    //up_arr 与 up 保持同步（当前 current_up 只有 0..6，两边等价；将来 current_up 若是 NSC 字符串，
    //这里也不会漏掉缓存）
    note_list[current_id].up_arr=nsc_parser(note_list[current_id].up);
    
    current_oya=current_id;
    current_id+=1;
    //onpu 实例不再在这里手建：maker/Begin Step 的常驻实例同步会为它建档
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1000,600,1050,620))
{
    f_s=real(get_string("Input from start:",string(f_s)));
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1100,600,1150,620))
{
    f_e=real(get_string("Input from end:",string(f_e)));
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1000,650,1050,670))
{
    t_s=real(get_string("Input to:",string(t_s)));
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1100,650,1150,670))
{
    t_e=real(get_string("Input change:",string(t_e)));
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1100,550,1150,570))
{
    str_input=get_string("Input a String:",str_input);
}

if(mouse_check_button_pressed(mb_left)&&mouse_in(1000,700,1050,720))
{
    onpu_copy(f_s,f_e,t_s);
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1100,700,1150,720))
{
    onpu_move(f_s,f_e,t_s);
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1200,700,1250,720))
{
    onpu_delete(f_s,f_e);
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1200,600,1250,620))
{
    onpu_mirror(f_s,f_e);
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1200,650,1250,670))
{
    onpu_x(f_s,f_e,t_s);
}
//t_s 来自 get_string，可能越界或指向空槽位，统一用 note_opt 做安全检查
if(mouse_check_button_pressed(mb_left)&&mouse_in(1300,600,1350,620))
{
    var cn;
    cn=note_opt(note_list,t_s);
    if(is_struct(cn)) cn.width=t_e;
    show_message("Change "+string(t_s)+" width to "+string(t_e)+" .");
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1300,650,1350,670))
{
    var cn;
    cn=note_opt(note_list,t_s);
    if(is_struct(cn)) cn.pos=t_e;
    show_message("Change "+string(t_s)+" pos to "+string(t_e)+" .");
}
if(mouse_check_button_pressed(mb_left)&&mouse_in(1300,700,1350,720))
{
    var cn;
    cn=note_opt(note_list,t_s);
    if(is_struct(cn)) cn.kind=t_e;
    show_message("Change "+string(t_s)+" kind to "+string(t_e)+" .");
}
//delete
if(mouse_check_button_pressed(mb_left)&&mouse_in(1300,750,1350,770))
{
    var cn;
    cn=note_opt(note_list,t_s);
    if(is_struct(cn)) cn.nid=-1;
    show_message("Delete "+string(t_s)+" .");
}
//c_parent
if(mouse_check_button_pressed(mb_left)&&mouse_in(1200,750,1250,770))
{
    var cn;
    cn=note_opt(note_list,t_s);
    if(is_struct(cn)) cn.oya=t_e;
    show_message("Change "+string(t_s)+" parent to "+string(t_e)+" .");
}
//c_nsc
if(mouse_check_button_pressed(mb_left)&&mouse_in(1100,750,1150,770))
{
    var cn;
    cn=note_opt(note_list,t_s);
    if(is_struct(cn))
    {
        cn.up=str_input;
        //up_arr 是 nsc_parser 出来的派生缓存（音符定位要用），改了 up 字符串就必须同步重算，
        //否则在编辑器里改完 NSC 要重新载入谱面才看得到效果
        cn.up_arr=nsc_parser(cn.up);
    }
    show_message("Change "+string(t_s)+" NSC to: "+@"
    "+str_input);
}
//c_dndir
if(mouse_check_button_pressed(mb_left)&&mouse_in(1000,750,1050,770))
{
    var cn;
    cn=note_opt(note_list,t_s);
    if(is_struct(cn)) cn.dndir=str_input;
    show_message("Change "+string(t_s)+" Scroll Direction to: "+@"
    "+str_input);
}


current_sss-=(current_sss-current_ss)/4;
if(keyboard_check_pressed(ord("P")))
{
    play=!play;
    if(play)
    {
        SCMODE=keyboard_check(vk_shift);
        
        if(keyboard_check(vk_control))
        {
            //PLAY FROM START
            musicID=audio_play_sound(musicAsset, 0, false);
            audio_sound_pitch(musicID,PLAYSPEED);
            for(var i=0;i<current_id;i+=1)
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
            for(var i=0;i<current_id;i+=1)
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
        for(var i=0;i<current_id;i+=1)
        {
            if(note_exists(note_list,i) && note_list[i].kind>=1)
            {
                note_list[i].snd=0
            }
        }
    }
}


//play mode
if(play)
{
    SHINDO=audio_sound_get_track_position(musicID)*1000;
    if(sc_dirty)
    {
        scr_get_scr();
        sc_dirty=false;
    }
    DSHINDO=scr_SHINDO_to_DSHINDO(SHINDO+OFFSET*1000);
    //show_message("p");
    current_ss=realtime_to_current_ss(SHINDO)//(SHINDO-OFFSET*1000)/(60/bpm_list[0].val*4*BEAT*1000);
    current_sss=current_ss;
    
//SOUND
if(SOUND)
    {
        var snd_cnt, n;
        snd_cnt=0;
        for(var i=0;i<current_id;i+=1)
        {
            n=note_list[i];
            if(is_struct(n) && n.nid>=0 && n.kind>=1 && !center(n.kind))
            {
                if(!outview1(750-(n.ichi-current_sss)*100*viewy))
                {
                    if(n.ms-SHINDO<20*PLAYSPEED)
                    {
                        if(n.snd==1)
                        {
                            if(snd_cnt<4)
                            {
                                sound_play(snd_onpu);
                            }
                            snd_cnt+=1;
                            n.snd=0;
                        }
                    }
                }
            }
            
        }
    }
}
    //EFFECT
    if(EFFECT_NUM>0)
    {
        EFFECT_ADD=0;
        for(var i=0;i<EFFECT_NUM;i+=1)
        {
            EFFECT_ADD+=EFFECT[i];
        }
        EFFECT_ADD/=EFFECT_NUM;
        
        //mm_effect_set_equalizer(effectID,EFFECT_ADD*6400,5,15);
        
        EFFECT_NUM=0;
    }
    else
    {
        //text
        //mm_effect_set_equalizer(effectID,6400,5,0);
    }
    
//(AUTOSAVE)
//{
//    autosave+=1;
//}
//else
//{
//    autosave=0;
//}
//if(autosave>=600)
//{
//    kakidashi_auto();
//    autosave=0;
//}
//if(play)
//{
//    autosave=0;
//}

if(keyboard_check_pressed(vk_escape))
{
    if(show_question("Are you sure to EXIT ?"))
    {
        kakidashi_auto();
        game_restart();
    }
}

//add bpm
if(mouse_check_button_released(mb_left) && mouse_in(1200,60,1250,80))
{
    if(show_question("Input miss will freeze soft. Save now?"))
    {
        kakidashi();
        var bpm_cnt=array_length(bpm_list);
        b=real(get_string("Where is the BPM ?",string(bpm_list[bpm_cnt-1].time)));
        a=real(get_string("That BPM is ?"     ,string(bpm_list[bpm_cnt-1].val)));
        array_push(bpm_list,new BPM(b,a,0));
        bpm_narabi();
        bpm_dirty=true;
    }
}
//reset bpm
if(mouse_check_button_released(mb_left) && mouse_in(1250,60,1300,80))
{
    var bpm_cnt=array_length(bpm_list);
    a=get_integer("Which you want to change ?",string(bpm_cnt-1));
    if(a<bpm_cnt)
    {
        b=real(get_string("Where is the BPM ?",string(bpm_list[a].time)));
        c=real(get_string("Change to BPM ?"   ,string(bpm_list[a].val)));
        bpm_list[a]=new BPM(b,c,0);
        bpm_narabi();
        bpm_dirty=true;
    }
    else
    {
        show_message("tan(90)");
    }
}
//delete bpm
if(mouse_check_button_released(mb_left) && mouse_in(1300,60,1350,80) && array_length(bpm_list)>1)
{
    var bpm_cnt=array_length(bpm_list);
    a=get_integer("Which BPM will you want to delete ?",bpm_cnt-1);
    bpm_cnt-=1;                                  //新的长度（原来是对 BPM_NUMBER 减 1）
    if(a!=bpm_cnt)
    {
        bpm_list[a]=bpm_list[bpm_cnt];           //末项搬到被删位置，与原代码一致
        if(bpm_cnt>1)
        {
            bpm_narabi();
        }
        bpm_dirty=true;
    }
    array_delete(bpm_list,bpm_cnt,1);            //长度减一
}
//copy sc
if(mouse_check_button_released(mb_left) && mouse_in(1400,40,1450,60))
{
    if(show_question("Input miss will freeze soft. Save now?"))
    {   
        kakidashi();
        sc_id_seq=get_string(@"Input the SC ID sequence you want to copy. Use comma(,) to seperate each ID or tilde(~) to appoint a continuous sequence.
        i.e. '2,3,4,5,6' appointed the SCs which id are 2,3,4,5,6; 2~7 are 2,3,4,5,6,7; 2~8~2 are 2,4,6,8; ~8 are 0,1,2...8; 2~ are 2,4,6,...,SCN-1",sc_id_seq);
        sc_copy_dest=real(get_string("Where do you want copy to?",string(sc_copy_dest)));
        show_debug_message(string_pos(",",sc_id_seq));
        if string_pos(",",sc_id_seq)!=0
        {
            id_list=str_seperate(sc_id_seq,",");
            //Normally, the first SC in list have smallest SCI
            //下标来自用户输入，用 sc_opt 取（越界返回空段而不是报错）
            var _src;
            _src=sc_opt(sc_list,real(ds_list_find_value(id_list,0)));
            sci_start=_src.time;
            for (var i=0;i<ds_list_size(id_list);i+=1)
            {
                cur_scid=real(ds_list_find_value(id_list,i));
                _src=sc_opt(sc_list,cur_scid);
                array_push(sc_list,new SC(sc_copy_dest+_src.time-sci_start,_src.val,0));
            }
            ds_list_destroy(id_list);
        }
        /*Usages:start~end~(step)  SPECIAL SITUATIONS: _~end -> 0~end; start~_ -> start~last SC; start~end(~) -> start~end~1*/
        else if string_pos("~",sc_id_seq)!=0
        {
            id_list=str_seperate(sc_id_seq,"~");
            
            if (ds_list_size(id_list)<=3)
            {
            
                if(ds_list_find_value(id_list,0)=="")
                    {scid_start=0;}
                else
                    {scid_start=real(ds_list_find_value(id_list,0));}
                
                if(ds_list_find_value(id_list,1)=="") 
                    {scid_end=array_length(sc_list)-1;}
                else 
                    {scid_end=real(ds_list_find_value(id_list,1));}
                    
                if (ds_list_size(id_list)!=3)
                    {scid_step=1;}
                else
                    {scid_step=real(ds_list_find_value(id_list,2));}
                    
                show_message("st;ed;step: "+string(scid_start)+"; "+string(scid_end)+"; "+string(scid_step))
                var _src2=sc_opt(sc_list,scid_start);
                sci_start=_src2.time;
                for (var i=scid_start;i<=scid_end;i+=scid_step)
                {
                    cur_scid=i;
                    _src2=sc_opt(sc_list,cur_scid);
                    array_push(sc_list,new SC(sc_copy_dest+_src2.time-sci_start,_src2.val,0));
                }
                ds_list_destroy(id_list);
            }
            else
            {
                ds_list_destroy(id_list);
                show_message("Invalid Sequence"); 
            }
        }
        else
        {
            show_message("Invalid Sequence"); 
        }
        sc_narabi();
        sc_dirty=true;
    }
}

//add sc
if(mouse_check_button_released(mb_left) && mouse_in(1400,60,1450,80))
{
    if(show_question("Input miss will freeze soft. Save now?"))
    {
        kakidashi();
        var sc_cnt=array_length(sc_list);
        b=real(get_string("Where is the SpeedChange ?"   ,string(sc_list[sc_cnt-1].time)));
        a=real(get_string("That SpeedChange is ?",string(sc_list[sc_cnt-1].val)));
        array_push(sc_list,new SC(b,a,0));
        sc_narabi();
        sc_dirty=true;
    }
}
//reset sc
if(mouse_check_button_released(mb_left) && mouse_in(1450,60,1500,80))
{
    var sc_cnt=array_length(sc_list);
    a=get_integer("Which you want to change ?",string(sc_cnt-1));
    if(a<sc_cnt)
    {
        b=real(get_string("Where is the SC ?",string(sc_list[a].time)));
        c=real(get_string("Change to SC ?"   ,string(sc_list[a].val)));
        sc_list[a]=new SC(b,c,0);
        //注：原代码这里调的就是 bpm_narabi()（应为 sc_narabi()），
        //    属于复制粘贴笔误，见 PROJECT.md §12 #8；本次只做结构体化，保持原样。
        bpm_narabi();
        sc_dirty=true;
    }
    else
    {
        show_message("tan(90)");
    }
}
//delete sc
if(mouse_check_button_released(mb_left) && mouse_in(1500,60,1550,80) && array_length(sc_list)>1)
{
    var sc_cnt=array_length(sc_list);
    a=get_integer("Which SC will you want to delete ?",sc_cnt-1);
    sc_cnt-=1;                                   //新的长度（原来是对 SCN 减 1）
    if(a!=sc_cnt)
    {
        sc_list[a]=sc_list[sc_cnt];              //末项搬到被删位置，与原代码一致
        if(sc_cnt>1)
        {
            sc_narabi();
        }
        sc_dirty=true;
    }
    array_delete(sc_list,sc_cnt,1);        //长度减一
}
kind_light-=0.02;
mouse_light-=0.02;
