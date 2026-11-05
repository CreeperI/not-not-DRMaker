if (mouse_in(x,y,x+sprite_width,y+sprite_height)){
	image_index=1;
	if (mouse_check_button_released(mb_left)){
		maker.edit_mode=!maker.edit_mode;
	}
}
else{
	image_index=maker.edit_mode;
}