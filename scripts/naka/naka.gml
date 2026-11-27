function naka() {
	//Mouse Position Detection
	if(mouse_y>0&&mouse_y<900)
	{
	    if(mouse_x>=0&&mouse_x<=(17-current_width)*25)
	    {
	        return 1;
	    }
	    else if(maker.cur_xport!=0 && keyboard_check(vk_shift) && mouse_x>-400&&mouse_x<(33-current_width)*25)
	    {
	        return 1;
	    }
	}
	return 0;



}
