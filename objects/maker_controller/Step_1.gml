// 提交上一帧的撤销记录；拖拽期间不提交，以便把按下到松手合并成一步
if (instance_exists(maker) && !is_struct(maker.drag_note)) undo_commit();
