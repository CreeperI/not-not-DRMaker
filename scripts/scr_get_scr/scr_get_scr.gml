function scr_get_scr() {
	// 重算每段 SC 起点对应的 DSHINDO 值（.scr）
	var n;
	n = array_length(sc_list);

	for(var i=0;i<n;i+=1)
	{

	    if(i==0)
	    {
	        sc_list[i].scr=current_ss_to_realtime(sc_list[i].time)*1000;
	    }
	    else
	    {
	        sc_list[i].scr=sc_list[i-1].scr+(current_ss_to_realtime(sc_list[i].time)*1000-current_ss_to_realtime(sc_list[i-1].time)*1000)*sc_list[i-1].val;
	    }
	}




}
