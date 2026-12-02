if(!pick_active()) exit;

if(!global.pick.armed)
{
    // 等触发拾取的那次点击松开，避免同一帧把这次点击当成取值
    if(!mouse_check_button(mb_left) && !mouse_check_button(mb_right)) global.pick.armed = true;
    exit;
}

if(keyboard_check_pressed(vk_escape))
{
    pick_cancel();
    keyboard_clear(vk_escape);
    exit;
}

// 取拍时允许滚动谱面，方便点到视窗外的时间
if(global.pick.mode == PICK_BEAT)
{
    var _up,_down;
    _up = mouse_wheel_up();
    _down = mouse_wheel_down();
    if(_up || _down)
    {
        if(keyboard_check(vk_control))
            maker.viewy = clamp(maker.viewy + (_up ? 1 : -1)*(keyboard_check(vk_shift) ? 0.01 : 0.1), 0.1, 4);
        else
            maker.current_ss += (_up ? 1 : -1)*(keyboard_check(vk_shift) ? 1 : 1/maker.current_wari);
    }
}

if(!mouse_check_button_pressed(mb_left)) exit;

var _v,_nid,_cb;
if(global.pick.mode == PICK_BEAT)
{
    if(!mouse_in(0,0,400,900)) exit;
    _v = maker.current_ichi;
    _cb = global.pick.cb;
    pick_cancel();
    mouse_clear(mb_left);
    _cb(_v);
}
else if(global.pick.mode == PICK_NID)
{
    _nid = -1;
    with(onpu)
    {
        if(is_struct(noteStruct) && mouse_in_self()) _nid = noteStruct.nid;
    }
    if(_nid < 0) exit;
    _cb = global.pick.cb;
    pick_cancel();
    mouse_clear(mb_left);
    _cb(_nid);
}
