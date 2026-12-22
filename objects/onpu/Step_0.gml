if(!is_struct(noteStruct) || noteStruct.nid < 0 || noteStruct.kind < 1)
{
    instance_destroy();
}

if (maker.play && (noteStruct.ms - maker.SHINDO) < 20*maker.PLAYSPEED && !finishedHit){
	finishedHit=true;
	easyTween.createTween(self,"hitLightAlp",1,0,0.5,easeOutCubic);
}

if (!maker.play && finishedHit){
	finishedHit=false;
}

if(!mouse_in_self() || maker.play) exit;
if(maker.track_drag != 0 || track_edge_at(mouse_x)) exit;

if(ui_press(mb_left) && !keyboard_check(vk_alt)){
	if(keyboard_check(vk_control) && is_struct(noteStruct) && !maker.edit_mode)
	{
	    maker.drag_note = noteStruct;
	}
    if (maker.edit_mode){
        maker.current_oya=noteStruct.nid;
	    maker.current_oya_ref=noteStruct;
    }
	
}

if (!maker.edit_mode) exit;
if (ui_press(mb_left) && !keyboard_check(vk_alt)){
	if (!keyboard_check(vk_control)) maker.sel_clear();
	maker.drag_origin = undefined;
	maker.drag_note = noteStruct;
	maker.drag_mode = mouse_drag_zone();
}