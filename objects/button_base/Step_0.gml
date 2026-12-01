visible = btn_visible();
if (!visible) exit;
image_index = btn_index();
if (btn_hovered() && btn_trigger() && !obj_marquee.dragging) btn_activate();
