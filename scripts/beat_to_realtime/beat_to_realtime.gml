function beat_to_realtime() {
	//根据 bpm_list 重算每一段起点对应的真实秒（.realtime）
	//注意：**不再往表尾追加哨兵项**（原实现会写 BPM[BPM_NUMBER]=120; BPMS[BPM_NUMBER]=500）。
	//      表外的取值改由 current_ss_to_realtime / realtime_to_current_ss 自己按最后一段外推。
	var n;
	n = array_length(bpm_list);
	for(var i=0;i<n;i+=1)
	{
	    if(i==0)
	    {
	        //原式 0*(60/BPM[0]*4*BEAT)+OFFSET，恒等于 OFFSET；保持原样以免改动行为
	        bpm_list[i].realtime=0*(60/bpm_list[i].val*4*BEAT)+OFFSET;
	    }
	    else
	    {
	        bpm_list[i].realtime=(bpm_list[i].time-bpm_list[i-1].time)*(60/bpm_list[i-1].val*4*BEAT)+bpm_list[i-1].realtime;
	    }
    
	}




}
