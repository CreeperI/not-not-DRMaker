global.TAIL_AVAILABLE=[4,6,7,8,11,12,17,18,19,20,21,22,23,24]
global.CENTER_KIND=[6,11,12,17,19,21]
global.P_NSC_ARR=nsc_parser("1:0;0.9:0.31;0.8:0.59;0.7:0.81;0.6:0.95;0.5:1;0.4:0.95;0.3:0.81;0.2:0.59;0.1:0.31;0:0");
function onpu_copy(argument0, argument1, argument2) {
	//onpu_copy(from start,from end,to);

	var fs,fe,to,cnt,src,n,c;
	fs=argument0;
	fe=argument1;
	to=argument2;
	undo_begin("Copy notes");

	src=[];
	for(var i=0;i<array_length(note_list);i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.nid>=0 && n.ichi>=fs && n.ichi<fe)
	    {
	        array_push(src,n);
	    }
	}

	cnt=0;
	var by_old={};
	for(var i=0;i<array_length(src);i+=1)
	{
	    n=src[i];
	    var n_ichi,n_ms;
	    n_ichi=n.ichi+to-fs;
	    n_ms=(current_ss_to_realtime(n_ichi)-OFFSET)*1000;
	    
	    c=new note(
	            next_nid,
	            n.kind,
	            n_ichi,
	            n.pos,
	            n.width,
	            n.up,
	            0,
	            n_ms,
	            scr_SHINDO_to_DSHINDO(n_ms+OFFSET*1000),
	            n.dndir,
	            0,
	            nsc_parser(n.up)
	        );
	    array_push(note_list,c);
	    note_bin_add(note_bins,c);
	    undo_touch_new(c);
	    by_old[$ string(n.nid)]=c;
	    next_nid+=1;
	    cnt+=1;
	}

	// 父音符也在复制区间内时指向对应的新音符，否则保留原父音符
	for(var i=0;i<array_length(src);i+=1)
	{
	    n=src[i];
	    c=by_old[$ string(n.nid)];
	    if(!is_struct(c)) continue;
	    var _p=undefined;
	    if(is_struct(n.oya_ref)) _p=by_old[$ string(n.oya_ref.nid)];
	    if(!is_struct(_p)) _p=n.oya_ref;
	    c.oya_ref=_p;
	    c.oya=is_struct(_p) ? _p.nid : 0;
	}

	if(cnt>0)
	{
	    obj_log.push("[tools] Complete to copy "+string(cnt)+" notes.");
	}
	else
	{
	    obj_log.push("[tools] There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}

}

function onpu_delete(argument0, argument1) {
	var fs,fe,cnt,n;
	fs=argument0;
	fe=argument1;
	cnt=0;
	for(var i=0;i<array_length(note_list);i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.nid>=0 && n.ichi>=fs && n.ichi<fe)
	    {
	        cnt+=1;
	    }
	}
	if(cnt>0)
	{
	    var _ctx={fs:fs, fe:fe};
	    question_box_open({
	        text: "It will delete "+string(cnt)+" notes, are you sure?"
	    })
	    .Then(method(_ctx, function() {
	        var _fs=self.fs;
	        var _fe=self.fe;
	        with (maker)
	        {
	            undo_begin("Delete range");
	            for(var i=0;i<array_length(note_list);i+=1)
	            {
	                var _n=note_list[i];
	                if(is_struct(_n) && _n.nid>=0 && _n.ichi>=_fs && _n.ichi<_fe)
	                {
	                    note_kill(_n);
	                }
	            }
	            note_bins_build(note_bins,note_list);
	        }
	    }));
	}
	else
	{
	    obj_log.push("[tools] There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}



}

function onpu_last() {
	var big;
	big=0;
	for(i=0;i<onpu_cnt;i+=1)
	{
	    if(is_struct(note_list[i]) && note_list[i].ichi>big)
	    {
	        big=note_list[i].ichi;
	    }
	}
	return floor(big);
}

function onpu_mirror(argument0, argument1) {
	//onpu_mirror(from start,from end);

	var fs,fe,to,cnt,n;
	cid=array_length(note_list);

	fs=argument0;
	fe=argument1;

	cnt=0;
	undo_begin("Mirror notes");
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        undo_touch(n);
	        n.pos=16-n.pos-n.width;
        
	        if(n.kind==13)
	        {
	            n.kind=14;
	        }
	        else if(n.kind==14)
	        {
	            n.kind=13;
	        }
	        if(n.kind==19)
	        {
	            n.kind=21;
	        }
	        else if(n.kind==21)
	        {
	            n.kind=19;
	        }
	        if(n.kind==20)
	        {
	            n.kind=22;
	        }
	        else if(n.kind==22)
	        {
	            n.kind=20;
            }
	        cnt+=1;
	    }
	}
	if(cnt>0)
	{
	    obj_log.push("[tools] Complete to mirror "+string(cnt)+" notes.");
	}
	else
	{
	    obj_log.push("[tools] There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}
}

function onpu_move(argument0, argument1, argument2) {
	//onpu_move(from start,from end,to);

	var fs,fe,to,cnt,n;
	cid=array_length(note_list);

	fs=argument0;
	fe=argument1;
	to=argument2;

	cnt=0;
	undo_begin("Move notes");
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        undo_touch(n);
	        n.ichi=n.ichi+to-fs;
	        cnt+=1;
	    }
	}
	//recalculate ms and dms for moved notes
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        if(n.nid>=0 && n.kind>=1)
	        {
	            n.ms=(current_ss_to_realtime(n.ichi)-OFFSET)*1000;
	            n.dms=scr_SHINDO_to_DSHINDO(n.ms+OFFSET*1000);
	        }
	    }
	}
	note_bins_build(note_bins,note_list);

	//Change BPM
	var _nb;
	_nb=array_length(bpm_list);
	for(var i=0;i<_nb;i+=1)
	{
	    if(bpm_list[i].time>=fs && bpm_list[i].time<fe)
	    {
	        undo_tbl_set(0,bpm_list[i]);
	        bpm_list[i].time=bpm_list[i].time+to-fs;
	    }
	}
	bpm_dirty=true;
	//change SC
	var _ns;
	_ns=array_length(sc_list);
	for(var i=0;i<_ns;i+=1)
	{
	    if(sc_list[i].time>=fs && sc_list[i].time<fe)
	    {
	        undo_tbl_set(1,sc_list[i]);
	        sc_list[i].time=sc_list[i].time+to-fs;
	    }
	}
	sc_dirty=true;

	if(cnt>0)
	{
	    obj_log.push("[tools] Complite to move "+string(cnt)+" notes.");
	}
	else
	{
	    obj_log.push("[tools] There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}
}

function onpu_x(argument0, argument1, argument2) {
	//onpu_x(from start,from end,x);

	var fs,fe,to,cnt,n;
	cid=array_length(note_list);

	fs=argument0;
	fe=argument1;
	to=argument2;

	cnt=0;
	undo_begin("Stretch notes");

	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        undo_touch(n);
	        n.ichi=(n.ichi-fs)*to+fs;
	        cnt+=1;
	    }
	}
	//recalculate ms and dms for stretched notes
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        if(n.nid>=0 && n.kind>=1)
	        {
	            n.ms=(current_ss_to_realtime(n.ichi)-OFFSET)*1000;
	            n.dms=scr_SHINDO_to_DSHINDO(n.ms+OFFSET*1000);
	        }
	    }
	}
	note_bins_build(note_bins,note_list);

	//Change BPM
	var _nb;
	_nb=array_length(bpm_list);
	for(var i=0;i<_nb;i+=1)
	{
	    if(bpm_list[i].time>=fs && bpm_list[i].time<fe)
	    {
	        undo_tbl_set(0,bpm_list[i]);
	        bpm_list[i].time=(bpm_list[i].time-fs)*to+fs;
	    }
	}
	bpm_dirty=true;
	//change SC
	var _ns;
	_ns=array_length(sc_list);
	for(var i=0;i<_ns;i+=1)
	{
	    if(sc_list[i].time>=fs && sc_list[i].time<fe)
	    {
	        undo_tbl_set(1,sc_list[i]);
	        sc_list[i].time=(sc_list[i].time-fs)*to+fs;
	    }
	}
	sc_dirty=true;

	if(cnt>0)
	{
	    obj_log.push("[tools] Complete to x "+string(cnt)+" notes.");
	}
	else
	{
	    obj_log.push("[tools] There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}



}


function tail(ntype) {
	return array_contains(global.TAIL_AVAILABLE,ntype)
}

function center(ntype){
    return array_contains(global.CENTER_KIND,ntype)
}

#macro ONPU_SCAN_REACH_UP 2400

function onpu_update_view_range() {
    if(!maker.SCMODE)
    {
        maker.onpu_vmin = maker.current_sss - 1050/(600*maker.viewy);
        maker.onpu_vmax = maker.current_sss + 1150/(600*maker.viewy);
        maker.onpu_scan_vmax = maker.current_sss + (1150+ONPU_SCAN_REACH_UP)/(600*maker.viewy);
    }
    else
    {
        maker.onpu_vmin = maker.DSHINDO - 1050/(0.6*maker.viewy);
        maker.onpu_vmax = maker.DSHINDO + 1150/(0.6*maker.viewy);
        maker.onpu_scan_vmax = maker.DSHINDO + (1150+ONPU_SCAN_REACH_UP)/(0.6*maker.viewy);
    }
}

function onpu_y_in_band(_y) {
    return (_y >= -150 && _y <= 1050);
}

#macro NSC_ALIVE_BEHIND_MS 300

function onpu_nsc_alive(_n, _cur_ms, _y) {
    return ((_n.ms - _cur_ms) > -1*NSC_ALIVE_BEHIND_MS) && onpu_y_in_band(_y);
}


#macro DNDIR_D_FULL 750
#macro DNDIR_LR_SLOPE 0.3
#macro DNDIR_H_LIFT 0.2
#macro DNDIR_H_STRETCH 0.002

/// @description 更新 onpu 实例的位置与缩放，越界时销毁（需在 onpu 实例作用域下调用）
function onpu_refresh_self(_cur_ms) {
    if(!is_struct(noteStruct) || noteStruct.nid < 0 || noteStruct.kind < 1)
    {
        instance_destroy();
        exit;
    }
    x = track_pos_to_x(noteStruct.pos)
    image_yscale=1;
    image_xscale = track_width_to_px(noteStruct.width)/100;
    var _y;
    _y = note_screen_y(noteStruct);
    y = _y;
    if (maker.SCMODE && !center(noteStruct.kind)){
            var _d,_xs;
            _d = clamp(DNDIR_D_FULL - _y, 0, DNDIR_D_FULL);
            _xs = maker.track_unit/25;
            if (noteStruct.dndir == "L")
                x -= DNDIR_LR_SLOPE*_d*_xs;
            else if (noteStruct.dndir == "R")
                x += DNDIR_LR_SLOPE*_d*_xs;
            else if (noteStruct.dndir == "H"){
                if (!center(noteStruct.kind)) y -= DNDIR_H_LIFT*_d;
                image_yscale += DNDIR_H_STRETCH*_d;
            }
        }
    if(nsc_usable(noteStruct))
    {
        if(!onpu_nsc_alive(noteStruct, _cur_ms, _y) && !note_quad_in_band(noteStruct)) instance_destroy();
    }
    else
    {
        var chk;
        chk = (maker.SCMODE) ? noteStruct.dms : noteStruct.ichi;
        if((chk < maker.onpu_vmin || chk > maker.onpu_vmax) && !note_quad_in_band(noteStruct)) instance_destroy();
    }
}

