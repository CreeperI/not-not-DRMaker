var _row1=[950,585,1150,635];
var _num3=[950,635,1050,685];
var _row2=[950,635,1150,685];
var _str=[1050,535,1150,585];
with (maker)
{//hover 时把按钮用到的输入格涂亮，_b.hl 里存着要画的矩形
	btn_apr_fool=function(){
		view_updated=false;
		var sid=audio_play_sound(snd_bbb,10,false);
		audio_sound_pitch(sid,random_range(0.5,2))
		instance_create_depth(0,0,-100,image_spread,{image:bbb})
	}
    btn_draw_hl=function(_b)
    {
        if(is_array(_b.hl))
        {
            draw_set_color(specialcolor);
            draw_set_alpha(0.3);
            var _i,_r;
            for(_i=0;_i<array_length(_b.hl);_i+=1)
            {
                _r=_b.hl[_i];
                draw_rectangle(_r[0],_r[1],_r[2],_r[3],false);
            }
            draw_set_alpha(1);
        }
    }

    btn_click_copy=function()
    {
        onpu_copy(f_s,f_e,t_s);
    }
    btn_click_move=function()
    {
        onpu_move(f_s,f_e,t_s);
    }
    btn_click_delete=function()
    {
        onpu_delete(f_s,f_e);
    }
    btn_click_mirror=function()
    {
        onpu_mirror(f_s,f_e);
    }
    btn_click_x=function()
    {
        onpu_x(f_s,f_e,t_s);
    }
    //t_s 是用户输入的 ID，用 note_by_nid 查找（下标不再等于 ID）
    btn_click_width=function()
    {
        var cn;
        cn=note_by_nid(note_list,t_s);
        if(is_struct(cn))
        {
            undo_begin("Change width");
            undo_touch(cn);
            cn.width=t_e;
        }
        show_message("Change "+string(t_s)+" width to "+string(t_e)+" .");
    }
    btn_click_pos=function()
    {
        var cn;
        cn=note_by_nid(note_list,t_s);
        if(is_struct(cn))
        {
            undo_begin("Change pos");
            undo_touch(cn);
            cn.pos=t_e;
        }
        show_message("Change "+string(t_s)+" pos to "+string(t_e)+" .");
    }
    btn_click_kind=function()
    {
        var cn;
        cn=note_by_nid(note_list,t_s);
        if(is_struct(cn))
        {
            undo_begin("Change kind");
            undo_touch(cn);
            cn.kind=t_e;
        }
        show_message("Change "+string(t_s)+" kind to "+string(t_e)+" .");
    }
    btn_click_cdel=function()
    {
        var cn;
        cn=note_by_nid(note_list,t_s);
        if(is_struct(cn))
        {
            undo_begin("Delete note");
            note_kill(cn);
        }
        show_message("Delete "+string(t_s)+" .");
    }
    btn_click_par=function()
    {
        var cn;
        cn=note_by_nid(note_list,t_s);
        if(is_struct(cn))
        {
            undo_begin("Change parent");
            undo_touch(cn);
            cn.oya=t_e;
            cn.oya_ref=note_by_nid(note_list,t_e);
        }
        show_message("Change "+string(t_s)+" parent to "+string(t_e)+" .");
    }
    btn_click_nsc=function()
    {
        var cn;
        cn=note_by_nid(note_list,t_s);
        if(is_struct(cn))
        {
            undo_begin("Change NSC");
            undo_touch(cn);
            cn.up=str_input;
            //up_arr 是 nsc_parser 出来的派生缓存（音符定位要用），改了 up 字符串就必须同步重算，
            //否则在编辑器里改完 NSC 要重新载入谱面才看得到效果
            cn.up_arr=nsc_parser(cn.up);
        }
        show_message("Change "+string(t_s)+" NSC to: "+@"
        "+str_input);
    }
    btn_click_dndir=function()
    {
        var cn;
        cn=note_by_nid(note_list,t_s);
        if(is_struct(cn))
        {
            undo_begin("Change scroll direction");
            undo_touch(cn);
            cn.dndir=str_input;
        }
        show_message("Change "+string(t_s)+" Scroll Direction to: "+@"
        "+str_input);
    }
	//x, y, 宽, 文本, hover 高亮的输入格, 点击回调
	var _btns=[
	    [1000,700,50,"copy",   [_row1,_num3], btn_click_copy],
	    [1100,700,50,"move",   [_row1,_num3], btn_click_move],
	    [1200,700,50,"delete", [_row1],       btn_click_delete],
	    [1200,600,50,"mirror", [_row1],       btn_click_mirror],
	    [1200,650,50,"X",      [_row1,_num3], btn_click_x],
	    [1300,600,50,"c_width",[_row2],       btn_click_width],
	    [1300,650,50,"c_pos",  [_row2],       btn_click_pos],
	    [1300,700,50,"c_kind", [_row2],       btn_click_kind],
	    [1300,750,50,"c_del",  [_num3],       btn_click_cdel],
	    [1200,750,50,"c_par",  [_row2],       btn_click_par],
	    [1100,750,50,"c_nsc",  [_num3,_str],  btn_click_nsc],
	    [1000,750,50,"c_dndir",[_num3,_str],  btn_click_dndir],
	];
	if (current_day==1 && current_month==4)
		array_push(_btns,[900,750,50,"???",[],  btn_apr_fool])
	var _btn_depth=depth-1;
	var _hl_cb=btn_draw_hl;
	var _col=specialcolor;
	for(var _i=0;_i<array_length(_btns);_i+=1)
	{
	    var _d=_btns[_i];
	    var _b=instance_create_depth(_d[0],_d[1],_btn_depth,easy_button);
	    with(_b)
	    {
	        w=_d[2];
	        text=_d[3];
	        hl=_d[4];
	        margin=0;
	        col=_col;
	        on_hover=_hl_cb;
	        on_click=_d[5];
	    }
	}

}

