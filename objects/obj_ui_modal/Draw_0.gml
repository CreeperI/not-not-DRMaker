ui_offset_begin();

draw_set_alpha(0.55);
draw_set_color(c_black);
draw_rectangle(0, 0, room_width, room_height, false);

draw_set_alpha(0.9);
draw_rectangle(panel_x, panel_y, panel_x+panel_w, panel_y+panel_h, false);
draw_set_alpha(1);

draw_thick_rect(panel_x, panel_y, panel_x+panel_w, panel_y+panel_h, false, 2, c_white, c_black, 0);
