//常驻实例（每个音符一个，由 maker/Begin Step 的同步建档）：
//noteStruct 在建档时直接赋值（结构体是引用），这里只负责"音符失效就自毁"

//音符被删（nid<0 / kind<1）或是野实例 → 自我销毁；
//重新进入可视区间时，maker 的同步会再建一个。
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

if(mouse_check_button_pressed(mb_left)){
	if(keyboard_check(vk_control) && is_struct(noteStruct) && !maker.edit_mode)
	{
	    maker.drag_note = noteStruct;
	}
	maker.current_oya=noteStruct.nid;
	maker.current_oya_ref=noteStruct;
}

if (!maker.edit_mode) exit;
if (mouse_check_button_pressed(mb_left)){
	maker.drag_note = noteStruct;
	maker.drag_mode = mouse_drag_zone();
}