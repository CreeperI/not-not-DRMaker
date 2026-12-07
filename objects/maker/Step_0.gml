matrix_set(matrix_world, matrix_build_identity());
var _cam=view_get_camera(0);
camera_set_view_pos(_cam,-dis_xport,camera_get_view_y(_cam));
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
    note_refresh_cache(note_list);
    if(variable_struct_names_count(note_dms_bins)>0) note_dms_bins_build(note_dms_bins,note_list);
}
my=(600-(mouse_y-150))/(600*viewy);
jy=round(my*current_wari)/current_wari;
current_ichi=current_ss+jy;



if (!keyboard_check(vk_shift)){
	_cell=floor(mouse_x*pos_grid/(16*25));
	current_pos= _cell * 16 / pos_grid;
}
else{
	_cell=floor(mouse_x*256/(16*25));
	current_pos= _cell * 16 / 256
}
if(ui_release(mb_left) || (ui_press(mb_left) && !keyboard_check(vk_control)))
{
    drag_note=undefined;
    drag_origin=undefined;
}


if(ui_press(mb_left)&&mouse_in(1000,600,1050,620))
{
    input_box_open({
        title: "Input from start:",
        value: string(f_s),
        on_confirm: method(self, function(_s) { f_s=real(_s); })
    });
}
if(ui_press(mb_left)&&mouse_in(1100,600,1150,620))
{
    input_box_open({
        title: "Input from end:",
        value: string(f_e),
        on_confirm: method(self, function(_s) { f_e=real(_s); })
    });
}
if(ui_press(mb_left)&&mouse_in(1000,650,1050,670))
{
    input_box_open({
        title: "Input to:",
        value: string(t_s),
        on_confirm: method(self, function(_s) { t_s=real(_s); })
    });
}
if(ui_press(mb_right)&&mouse_in(1000,600,1050,620))
{
    pick_begin(PICK_BEAT,method(self,function(_v){ f_s=_v; }));
}
if(ui_press(mb_right)&&mouse_in(1100,600,1150,620))
{
    pick_begin(PICK_BEAT,method(self,function(_v){ f_e=_v; }));
}
if(ui_press(mb_right)&&mouse_in(1000,650,1050,670))
{
    pick_begin(PICK_NID,method(self,function(_v){ t_s=_v; }));
}
if(ui_press(mb_left)&&mouse_in(1100,650,1150,670))
{
    input_box_open({
        title: "Input change:",
        value: string(t_e),
        on_confirm: method(self, function(_s) { t_e=real(_s); })
    });
}
if(ui_press(mb_left)&&mouse_in(1100,550,1150,570))
{
    input_box_open({
        title: "Input a String:",
        value: str_input,
        on_confirm: method(self, function(_s) { str_input=_s; })
    });
}

current_sss-=(current_sss-current_ss)/4;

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
        var snd_cnt, n, _sbin, _slen, _sb, _sb1;
        snd_cnt=0;
        _sb1=floor(current_sss)+2;
        for(_sb=floor(current_sss)-2;_sb<=_sb1;_sb+=1)
        {
            _sbin=note_bins[$ string(_sb)];
            if(!is_array(_sbin)) continue;
            _slen=array_length(_sbin);
            for(var i=0;i<_slen;i+=1)
            {
                n=_sbin[i];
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
                                    audio_play_sound(snd_onpu,2,false);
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
}
    
if(!play && alarm[0]==-1)
{
    alarm[0]=fps*SAVE_DURATION;
}
//add bpm
var _tbl=timing_table_metrics();
var _tbl_cw=_tbl.col_w;
var _tbl_sx=_tbl.sc_x;
if(ui_release(mb_left) && mouse_in(1200,60,1200+_tbl_cw,80))
{
    question_box_open({
        text: "Input miss will freeze soft. Save now?",
        on_yes: method(self, function() {
            kakidashi(SONGS_SAVE);
            var _bpm_cnt=array_length(bpm_list);
            input_box_open({
                title: "Where is the BPM ?",
                value: string(bpm_list[_bpm_cnt-1].time),
                on_confirm: method(self, function(_s) {
                    b=real(_s);
                    var _bpm_cnt2=array_length(bpm_list);
                    input_box_open({
                        title: "That BPM is ?",
                        value: string(bpm_list[_bpm_cnt2-1].val),
                        on_confirm: method(self, function(_s2) {
                            a=real(_s2);
                            undo_begin("Add BPM");
                            var _bpm_add=new BPM(b,a,0);
                            undo_tbl_add(0,_bpm_add);
                            array_push(bpm_list,_bpm_add);
                            bpm_narabi();
                            bpm_dirty=true;
                        })
                    });
                })
            });
        })
    });
}
//reset bpm
if(ui_release(mb_left) && mouse_in(1200+_tbl_cw,60,1200+_tbl_cw*2,80))
{
    var bpm_cnt=array_length(bpm_list);
    input_box_open({
        title: "Which you want to change ?",
        value: string(bpm_cnt-1),
        on_confirm: method(self, function(_s) {
            a=int64(real(_s));
            var _bpm_n=array_length(bpm_list);
            if(a>=0 && a<_bpm_n)
            {
                input_box_open({
                    title: "Where is the BPM ?",
                    value: string(bpm_list[a].time),
                    on_confirm: method(self, function(_s2) {
                        b=real(_s2);
                        input_box_open({
                            title: "Change to BPM ?",
                            value: string(bpm_list[a].val),
                            on_confirm: method(self, function(_s3) {
                                c=real(_s3);
                                undo_begin("Change BPM");
                                undo_tbl_set(0,bpm_list[a]);
                                bpm_list[a].time=b;
                                bpm_list[a].val=c;
                                bpm_narabi();
                                bpm_dirty=true;
                            })
                        });
                    })
                });
            }
            else
                obj_log.push("[bpm.reset] tan(90)",{ color:c_orange });
        })
    });
}
//delete bpm
if(ui_release(mb_left) && mouse_in(1200+_tbl_cw*2,60,1200+_tbl_cw*3,80) && array_length(bpm_list)>1)
{
    var bpm_cnt=array_length(bpm_list);
    input_box_open({
        title: "Which BPM will you want to delete ?",
        value: string(bpm_cnt-1),
        on_confirm: method(self, function(_s) {
            var _bpm_n=array_length(bpm_list);
            a=clamp(int64(real(_s)),0,_bpm_n-1);
            undo_begin("Delete BPM");
            undo_tbl_del(0,bpm_list[a],a);
            array_delete(bpm_list,a,1);
            if(array_length(bpm_list)>1)
            {
                bpm_narabi();
            }
            bpm_dirty=true;
        })
    });
}
//copy sc
if(ui_release(mb_left) && mouse_in(_tbl_sx,40,_tbl_sx+_tbl_cw,60))
{
    question_box_open({
        text: "Input miss will freeze soft. Save now?",
        on_yes: method(self, function() {
            kakidashi(SONGS_SAVE);
            input_box_open({
                title: "Input the SC ID sequence you want to copy. Use comma(,) to seperate each ID or wave(~) to appoint a continuous sequence.\n        i.e. '2,3,4,5,6' appoints the SCs which id are 2,3,4,5,6; 2~7 are 2,3,4,5,6,7; 2~8~2 are 2,4,6,8; ~8 are 0,1,2...8; 2~ are 2,3,4,5,...,SCN-1",
                value: sc_id_seq,
                on_confirm: method(self, function(_s) {
                    sc_id_seq=_s;
                    input_box_open({
                        title: "Where do you want copy to?",
                        value: string(sc_copy_dest),
                        on_confirm: method(self, function(_s2) {
                            sc_copy_dest=real(_s2);
                            var _ids,_n0,_base,_src,_cnt;
                            _ids=sc_seq_parse(sc_id_seq);
                            _n0=array_length(sc_list);
                            _base=0;
                            _cnt=0;
                            undo_begin("Copy SC");
                            for(var i=0;i<array_length(_ids);i+=1)
                            {
                                if(_ids[i]<0 || _ids[i]>=_n0) continue;
                                _src=sc_opt(sc_list,_ids[i]);
                                if(_cnt==0) _base=_src.time;
                                var _sc_add=new SC(sc_copy_dest+_src.time-_base,_src.val,0);
                                undo_tbl_add(1,_sc_add);
                                array_push(sc_list,_sc_add);
                                _cnt+=1;
                            }
                            if(_cnt==0) obj_log.push("[sc.copy] Invalid Sequence",{ color:c_orange });
                            sc_narabi();
                            sc_dirty=true;
                        })
                    });
                })
            });
        })
    });
}

//add sc
if(ui_release(mb_left) && mouse_in(_tbl_sx,60,_tbl_sx+_tbl_cw,80))
{
    question_box_open({
        text: "Input miss will freeze soft. Save now?",
        on_yes: method(self, function() {
            kakidashi(SONGS_SAVE);
            var _sc_cnt=array_length(sc_list);
            input_box_open({
                title: "Where is the SpeedChange ?",
                value: string(sc_list[_sc_cnt-1].time),
                on_confirm: method(self, function(_s) {
                    b=real(_s);
                    var _sc_cnt2=array_length(sc_list);
                    input_box_open({
                        title: "That SpeedChange is ?",
                        value: string(sc_list[_sc_cnt2-1].val),
                        on_confirm: method(self, function(_s2) {
                            a=real(_s2);
                            undo_begin("Add SC");
                            var _sc_new=new SC(b,a,0);
                            undo_tbl_add(1,_sc_new);
                            array_push(sc_list,_sc_new);
                            sc_narabi();
                            sc_dirty=true;
                        })
                    });
                })
            });
        })
    });
}
//reset sc
if(ui_release(mb_left) && mouse_in(_tbl_sx+_tbl_cw,60,_tbl_sx+_tbl_cw*2,80))
{
    var sc_cnt=array_length(sc_list);
    input_box_open({
        title: "Which you want to change ?",
        value: string(sc_cnt-1),
        on_confirm: method(self, function(_s) {
            a=int64(real(_s));
            var _sc_n=array_length(sc_list);
            if(a>=0 && a<_sc_n)
            {
                input_box_open({
                    title: "Where is the SC ?",
                    value: string(sc_list[a].time),
                    on_confirm: method(self, function(_s2) {
                        b=real(_s2);
                        input_box_open({
                            title: "Change to SC ?",
                            value: string(sc_list[a].val),
                            on_confirm: method(self, function(_s3) {
                                c=real(_s3);
                                undo_begin("Change SC");
                                undo_tbl_set(1,sc_list[a]);
                                sc_list[a].time=b;
                                sc_list[a].val=c;
                                bpm_narabi();
                                sc_dirty=true;
                            })
                        });
                    })
                });
            }
            else
            {
                obj_log.push("[sc.reset] tan(90)",{ color:c_orange });
            }
        })
    });
}
//delete sc
if(ui_release(mb_left) && mouse_in(_tbl_sx+_tbl_cw*2,60,_tbl_sx+_tbl_cw*3,80) && array_length(sc_list)>1)
{
    var sc_cnt=array_length(sc_list);
    input_box_open({
        title: "Which SC will you want to delete ?",
        value: string(sc_cnt-1),
        on_confirm: method(self, function(_s) {
            var _sc_n=array_length(sc_list);
            a=clamp(int64(real(_s)),0,_sc_n-1);
            undo_begin("Delete SC");
            undo_tbl_del(1,sc_list[a],a);
            array_delete(sc_list,a,1);
            if(array_length(sc_list)>1)
            {
                sc_narabi();
            }
            sc_dirty=true;
        })
    });
}
kind_light-=0.02;
mouse_light-=0.02;
