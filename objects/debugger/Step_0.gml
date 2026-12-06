posX=mouse_x
posY=mouse_y

if (keyboard_check_pressed(vk_f8)){
    gm_debug_ui=!gm_debug_ui;
    show_debug_log(gm_debug_ui)
}
