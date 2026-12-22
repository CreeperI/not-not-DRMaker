if(maker.play || !maker.edit_mode || ui_blocked())
{
    grab=false;
    dragging=false;
    maker.range_from=undefined;
    exit;
}

if(!is_undefined(maker.range_from) && mouse_check_button_released(mb_right))
{
    maker.range_from=undefined;
    exit;
}

if(keyboard_check(vk_alt))
{
    if(ui_press(mb_left) && mouse_in(maker.track_x,0,maker.track_x+maker.track_w,900)
    && !track_edge_at(mouse_x) && maker.track_drag == 0)
    {
        if(is_undefined(maker.range_from)) maker.range_from=maker.current_ichi;
        else
        {
            maker.sel_range_set(maker.range_from,maker.current_ichi);
            maker.range_from=undefined;
        }
    }
    exit;
}

if(!is_struct(maker.drag_note) && !grab)
{
    if(ui_key_press(vk_delete)) maker.sel_delete();
    if(keyboard_check(vk_control))
    {
        if(ui_key_press(ord("C"))) maker.sel_copy();
        else if(ui_key_press(ord("X"))) maker.sel_cut();
        else if(ui_key_press(ord("V"))) maker.sel_paste();
    }
}

if(ui_press(mb_left) && !note_under_mouse()
&& !track_edge_at(mouse_x) && maker.track_drag == 0)
{
    // 空白处双击取消选择，位置相近且间隔 250ms 内算双击
    if(current_time - last_click <= 250 && abs(mouse_x - last_x) <= 20 && abs(mouse_y - last_y) <= 20)
    {
        maker.sel_clear();
        last_click=-1000;
        grab=false;
        dragging=false;
        exit;
    }
    last_x=mouse_x;
    last_y=mouse_y;
    grab=true;
    dragging=false;
    x0=mouse_x;
    y0=mouse_y;
    x1=mouse_x;
    y1=mouse_y;
}

if(!grab) exit;

if(ui_hold(mb_left))
{
    x1=mouse_x;
    y1=mouse_y;
    if(!dragging && (abs(x1-x0)>3 || abs(y1-y0)>3)) dragging=true;
    exit;
}

if(dragging) maker.sel_box_set(x0,y0,x1,y1);
last_click = dragging ? -1000 : current_time;
grab=false;
dragging=false;
