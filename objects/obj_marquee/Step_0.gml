if(maker.play || !maker.edit_mode || ui_blocked())
{
    grab=false;
    dragging=false;
    exit;
}

if(ui_key_press(vk_delete) && !is_struct(maker.drag_note) && !grab) maker.sel_delete();

if(ui_press(mb_left) && !note_under_mouse())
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
