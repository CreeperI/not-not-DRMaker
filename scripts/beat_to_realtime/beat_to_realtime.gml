function beat_to_realtime() {
	// 重算每段 BPM 起点对应的秒数（.realtime）
	var n;
	n = array_length(bpm_list);
	for(var i=0;i<n;i+=1)
	{
	    if(i==0)
	    {
	        bpm_list[i].realtime=0*(60/bpm_list[i].val*4*BEAT)+OFFSET;
	    }
	    else
	    {
	        bpm_list[i].realtime=(bpm_list[i].time-bpm_list[i-1].time)*(60/bpm_list[i-1].val*4*BEAT)+bpm_list[i-1].realtime;
	    }
    
	}




}
