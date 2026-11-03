/// @description 把原始音频毫秒（SHINDO）换算成变速后的显示毫秒（DSHINDO）
function scr_SHINDO_to_DSHINDO(SHINDO) {
	var r;
	r = SHINDO;
	var i, n;
	n = array_length(sc_list);
	for(i=n-1;i>=0;i-=1)
	{
	    if(SHINDO>=current_ss_to_realtime(sc_list[i].time)*1000)
	    {
	        r=(SHINDO-current_ss_to_realtime(sc_list[i].time)*1000)*sc_list[i].val+sc_list[i].scr;
	        break;
	    }
	}

	return r;



}
