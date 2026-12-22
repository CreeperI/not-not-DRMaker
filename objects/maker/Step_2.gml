// 在 End Step 更新 onpu 位置，保证下一帧鼠标点击命中时坐标已是最新值
var cur_ms;
cur_ms = note_cur_ms_calc();

onpu_update_view_range();

with(onpu)
{
    if(is_struct(maker.drag_note) && maker.drag_note == noteStruct && ui_hold(mb_left))
    {
        maker.drag_apply(noteStruct);
    }
    
    onpu_refresh_self(cur_ms);
}

if(track_drag!=0 && (!mouse_check_button(mb_left) || play)) track_drag=0;
