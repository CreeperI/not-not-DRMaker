visible = btn_visible();
if (!visible) exit;
image_index = btn_index();
if (btn_hovered() && btn_trigger() && !obj_marquee.dragging && maker.track_drag == 0) btn_activate();
