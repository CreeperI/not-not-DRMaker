global.TAIL_AVAILABLE=[4,6,7,8,11,12,17,18,19,20,21,22,23,24]
global.CENTER_KIND=[6,11,12,17,19,21]
global.P_NSC_ARR=nsc_parser("1:0;0.9:0.31;0.8:0.59;0.7:0.81;0.6:0.95;0.5:1;0.4:0.95;0.3:0.81;0.2:0.59;0.1:0.31;0:0");
function onpu_copy(argument0, argument1, argument2) {
	//onpu_copy(from start,from end,to);

	var cid,fs,fe,to,mi,cnt,n,n_ichi,n_oya,n_ms;
	cid=current_id;

	fs=argument0;
	fe=argument1;
	to=argument2;

	mi=30000;
	cnt=0;
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        mi=min(mi,i);
	    }
	}
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        if(n.nid!=-1)
	        {
	            current_id=cid+n.nid-mi;
            
	            n_ichi=n.ichi+to-fs;
	            n_oya=cid+n.oya-mi;
	            n_ms=(current_ss_to_realtime(n_ichi)-OFFSET)*1000;
	            
	            //最后一个参数是 up_arr（nsc_parser 的派生缓存）：复制音符时一并带上，
	            //否则复制出来的音符会丢掉 NSC 预览
	            note_list[current_id]=new note(
                    cid+n.nid-mi,
                    n.kind,
                    n_ichi,
                    n.pos,
                    n.width,
                    n.up,
                    n_oya,
                    n_ms,
                    scr_SHINDO_to_DSHINDO(n_ms+OFFSET*1000),
                    n.dndir,
                    0,
                    nsc_parser(n.up)
                );
	            current_oya=cid+n.nid;
	            current_id=cid+n.nid+1-mi;
	            cnt+=1;
	            }
	    }
	}
	if(cnt>0)
	{
	    show_message("Complite to copy "+string(cnt)+" notes.");
	}
	else
	{
	    show_message("There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}

}

function onpu_delete(argument0, argument1) {
	//onpu_delete(fs,fe);

	var fs,fe,cnt,n;


	fs=argument0;
	fe=argument1;
	cnt=0;
	for(var i=0;i<current_id;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        cnt+=1;
	    }
	}
	if(cnt>0)
	{
	    if(show_question("It will delete "+string(cnt)+" notes, are you sure?"))
	    {
	        for(var i=0;i<current_id;i+=1)
	        {
	            n=note_list[i];
	            if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	            {
	                n.nid=-1;
	            }
	        }
	    }
	}
	else
	{
	    show_message("There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}



}

/// @description 交换两个音符槽位（按 ms 排序用）
function onpu_koukan(argument0, argument1) {

	var _tmp;
	_tmp=note_list[argument0];
	note_list[argument0]=note_list[argument1];
	note_list[argument1]=_tmp;
	with(onpu)
	{
	    if(addr==argument0) addr=argument1;
	    else if(addr==argument1) addr=argument0;
	}

}

function onpu_last() {
	var big;
	big=0;
	for(i=0;i<onpu_cnt;i+=1)
	{
	    if(note_list[i].ichi>big)
	    {
	        big=note_list[i].ichi;
	    }
	}
	return floor(big);
}

function onpu_mirror(argument0, argument1) {
	//onpu_mirror(from start,from end);

	var fs,fe,to,cnt,n;
	cid=current_id;

	fs=argument0;
	fe=argument1;

	cnt=0;
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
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
	    show_message("Complite to mirror "+string(cnt)+" notes.");
	}
	else
	{
	    show_message("There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}
}

function onpu_move(argument0, argument1, argument2) {
	//onpu_move(from start,from end,to);

	var fs,fe,to,cnt,n;
	cid=current_id;

	fs=argument0;
	fe=argument1;
	to=argument2;

	cnt=0;
	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        n.ichi=n.ichi+to-fs;
	        cnt+=1;
	    }
	}
	//recalculate ms and dms for moved notes
	for(var i=0;i<current_id;i+=1)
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

	//Change BPM
	var _nb;
	_nb=array_length(bpm_list);
	for(var i=0;i<_nb;i+=1)
	{
	    if(bpm_list[i].time>=fs && bpm_list[i].time<fe)
	    {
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
	        sc_list[i].time=sc_list[i].time+to-fs;
	    }
	}
	sc_dirty=true;

	if(cnt>0)
	{
	    show_message("Complite to move "+string(cnt)+" notes.");
	}
	else
	{
	    show_message("There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}
}

/// @description //////////////////////
function onpu_narabi(argument0) {
	// onpu_narabi( cnt ); //
	/////////////////////////
	var cnt;
	cnt=argument0;
	while(1)
	{
	    if(cnt>0)
	    {
	        if(note_list[cnt].ms<note_list[cnt-1].ms)
	        {
	            onpu_koukan(cnt-1,cnt);
	            cnt-=1;
	        }
	        else
	        {
	            break;
	        }
	    }
	    else
	    {
	        break;
	    }
	}

}

function onpu_x(argument0, argument1, argument2) {
	//onpu_x(from start,from end,x);

	var fs,fe,to,cnt,n;
	cid=current_id;

	fs=argument0;
	fe=argument1;
	to=argument2;

	cnt=0;

	for(var i=0;i<cid;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.ichi>=fs && n.ichi<fe)
	    {
	        n.ichi=(n.ichi-fs)*to+fs;
	        cnt+=1;
	    }
	}
	//recalculate ms and dms for stretched notes
	for(var i=0;i<current_id;i+=1)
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

	//Change BPM
	var _nb;
	_nb=array_length(bpm_list);
	for(var i=0;i<_nb;i+=1)
	{
	    if(bpm_list[i].time>=fs && bpm_list[i].time<fe)
	    {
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
	        sc_list[i].time=(sc_list[i].time-fs)*to+fs;
	    }
	}
	sc_dirty=true;

	if(cnt>0)
	{
	    show_message("Complite to x "+string(cnt)+" notes.");
	}
	else
	{
	    show_message("There is no notes in "+string(fs)+" to "+string(fe)+" .");
	}



}


function tail(ntype) {
	return array_contains(global.TAIL_AVAILABLE,ntype)
}

function center(ntype){
    return array_contains(global.CENTER_KIND,ntype)
}

/// @description 重算 maker 上缓存的 onpu 建档 / 回收区间。

function onpu_update_view_range() {
    if(!maker.SCMODE)
    {
        maker.onpu_vmin = maker.current_sss - 1050/(600*maker.viewy);
        maker.onpu_vmax = maker.current_sss + 1150/(600*maker.viewy);
    }
    else
    {
        maker.onpu_vmin = maker.DSHINDO - 1050/(0.6*maker.viewy);
        maker.onpu_vmax = maker.DSHINDO + 1150/(0.6*maker.viewy);
    }
}

/// @description 常驻 onpu 实例的"是否在可见带内"判据，建档（maker/Step_1）与回收
///              （onpu_refresh_self）共用。outview1() 的阈值是 -50 / 950，这里留 100px 余量：
///              两边用同一个判据，才不会出现"刚建好又被回收"的每帧抖动。
/// @param _y note_screen_y() 的结果
function onpu_y_in_band(_y) {
    return (_y >= -150 && _y <= 1050);
}

/// @description NSC 音符允许落后判定线多少毫秒（超过就不再保留实例）。
#macro NSC_ALIVE_BEHIND_MS 300

/// @description NSC 音符的"该不该有实例"判据：位置在可见带内，且没有落后判定线太远。
/// @param _n       音符结构体
/// @param _cur_ms  note_cur_ms_calc() 的结果
/// @param _y       note_screen_y(_n) 的结果
function onpu_nsc_alive(_n, _cur_ms, _y) {
    return ((_n.ms - _cur_ms) > -1*NSC_ALIVE_BEHIND_MS) && onpu_y_in_band(_y);
}

/// @description 常驻 onpu 实例的每帧刷新：位置、横向缩放、越界回收。
///              必须在实例作用域里调用（maker/End Step 的 with(onpu) 循环，或刚建档后的 with(npu)）。
/// @param _cur_ms note_cur_ms_calc() 的结果，由调用方在 maker 作用域算好传进来（NSC 音符要用）
function onpu_refresh_self(_cur_ms) {
    if(!is_struct(noteStruct) || noteStruct.nid < 0 || noteStruct.kind < 1)
    {
        instance_destroy();
        exit;
    }
    x = noteStruct.pos*25
    image_yscale=1;
    image_xscale = noteStruct.width*0.25;
    y = note_screen_y(noteStruct);
    if (maker.SCMODE && !center(noteStruct.kind)){ 
            if (noteStruct.dndir == "L")
                x-=200*(750-y)/750;
            else if (noteStruct.dndir == "R")
                x+=200*(750-y)/750;
            else if (noteStruct.dndir == "H"){
                var ow=sprite_width;
                var oh=sprite_height;
                image_xscale+=clamp(0.7*(750-y)/750,0,999);
                image_yscale+=clamp(0.7*(750-y)/750,0,999);
                var nw=sprite_width;
                var nh=sprite_height;
                x-=(nw-ow)/2;
                y-=(nh-oh)/2;
            }
        }
    if(note_has_nsc(noteStruct))
    {
        if(!onpu_nsc_alive(noteStruct, _cur_ms, y)) instance_destroy();
    }
    else
    {
        var chk;
        chk = (maker.SCMODE) ? noteStruct.dms : noteStruct.ichi;
        if(chk < maker.onpu_vmin || chk > maker.onpu_vmax) instance_destroy();
    }
}

