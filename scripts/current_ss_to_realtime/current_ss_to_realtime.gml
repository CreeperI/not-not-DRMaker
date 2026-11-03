function current_ss_to_realtime(argument0) {
	//
	// current_ss_to_realtime( current_ss );
	//
	//说明：原来的实现靠"表尾哨兵"保证 BPMS[i+1] / BPM_REALTIME[i+1] 不越界；
	//      哨兵已取消，这里对"落在所有段之外"的情况按最近一端的斜率外推。
	var i,n;
	n = array_length(bpm_list);
	if(n<=0) return OFFSET;

	for(i=0;i<n-1;i+=1)
	{
	    if(argument0 >= bpm_list[i].time && argument0 < bpm_list[i+1].time)
	    {
	        return (argument0-bpm_list[i].time)/(bpm_list[i+1].time-bpm_list[i].time)
	              *(bpm_list[i+1].realtime-bpm_list[i].realtime)+OFFSET+bpm_list[i].realtime;
	    }
	}

	//落在最后一段之后 → 用最后一段的斜率外推；早于第 0 段 → 用第 0 段的斜率反推
	if(argument0 < bpm_list[0].time) i = 0; else i = n-1;
	return (argument0-bpm_list[i].time)*(60/bpm_list[i].val*4*BEAT)+OFFSET+bpm_list[i].realtime;



}
