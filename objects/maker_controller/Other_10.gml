with(maker)
{
//note放置模式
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
    if(!width_step(-1)) mouse_light=1;
} 
if(keyboard_check_pressed(ord("E")))
{
    if(!width_step(1)) mouse_light=1;
}


if(keyboard_check_pressed(ord("B")))
{
    current_kind=10;
}

//MAKE ONPU
if(mouse_check_button_pressed(mb_left) && naka() && !keyboard_check(vk_control)&& !play)
{
    undo_begin("Add note");
    var n_ms;
    n_ms=(current_ss_to_realtime(current_ichi)-OFFSET)*1000;
    var _n=new note(
		next_nid,
		current_kind,
		current_ichi,
		current_pos,
		current_width,
		current_up,
		current_oya,
		n_ms,
		scr_SHINDO_to_DSHINDO(n_ms+OFFSET*1000),
		""
	);
    //up_arr 与 up 保持同步（当前 current_up 只有 0..6，两边等价；将来 current_up 若是 NSC 字符串，
    //这里也不会漏掉缓存）
    _n.up_arr=nsc_parser(_n.up);
    _n.oya_ref=current_oya_ref;
    array_push(note_list,_n);
    note_bin_add(note_bins,_n);
    undo_touch_new(_n);
    next_nid+=1;
    
    current_oya=_n.nid;
    current_oya_ref=_n;
    //onpu 实例不再在这里手建：maker/Begin Step 的常驻实例同步会为它建档
}
}
