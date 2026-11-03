// ===== 常驻 onpu 实例：拖拽落盘 + 位置刷新 + 越界回收（End Step）=====
// 放在 End Step 的两个理由：
//   1) current_sss / DSHINDO / current_ichi / current_pos 在本帧的 Step 里已经算完，
//      实例位置与谱面其余部分用同一帧的数据，不再受"同一事件里实例执行顺序不保证"影响；
//   2) 下一帧鼠标事件派发时，实例位置已经是最终值 —— 实例级鼠标事件（Ctrl+拖拽、右键删除）
//      就是靠位置命中的。这正是它们原先失效的根因：实例在 Begin Step 里刚被重建，
//      x/y 还在 (0,0)、noteStruct 还是空壳，鼠标事件就已经派发过去了。
//本帧"当前位置(ms)"，NSC 音符定位要用。必须在 maker 作用域里算（见 note_cur_ms_calc 的说明），
//此时 current_sss 已经是本帧 Step 算完的值
var cur_ms;
cur_ms = note_cur_ms_calc();

onpu_update_view_range();

with(onpu)
{
    //Ctrl+左键拖拽中：音符跟着光标走。
    //身份用结构体引用本身（排序换下标也不会认错音符）；drag_apply 是 maker 用
    //method(self,...) 绑定的方法，所以在这里（onpu 作用域）调用也是安全的。
    if(is_struct(maker.drag_note) && maker.drag_note == noteStruct && mouse_check_button(mb_left))
    {
        maker.drag_apply(noteStruct);
    }
    
    onpu_refresh_self(cur_ms);
}
