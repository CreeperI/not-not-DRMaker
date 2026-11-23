panel_w = 1100;
panel_h = 680;
title = "Window";
panel_x = (room_width-panel_w)*0.5;
panel_y = (room_height-panel_h)*0.5;

ui_open(self);

close = function() {
	instance_destroy();
}
