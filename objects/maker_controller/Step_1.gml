//上一帧的编辑到这里收口：上一帧的鼠标 / 键盘事件都已跑完，本帧还没有任何输入。
//拖拽期间不收口 —— 一个手势（按下到松手）要合成一步撤销。
if (instance_exists(maker) && !is_struct(maker.drag_note)) undo_commit();
