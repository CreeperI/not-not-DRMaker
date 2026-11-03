function realtime_to_current_ss(argument0) {
	//
	// realtime_to_current_ss( realtime );
	//
	//说明：哨兵已取消，落在所有段之外的取值按最近一端的斜率外推
	//      （见 current_ss_to_realtime 的说明）
	var i, n, t;
	n = array_length(bpm_list);
	if(n<=0) return 0;
	t = argument0/1000;

	for(i=0;i<n-1;i+=1)
	{
	    if(t >= bpm_list[i].realtime && t < bpm_list[i+1].realtime)
	    {
	        return (t-bpm_list[i].realtime)/(bpm_list[i+1].realtime-bpm_list[i].realtime)
	              *(bpm_list[i+1].time-bpm_list[i].time)+bpm_list[i].time;
	    }
	}

	//外推：每拍占 60/BPM*4*BEAT 秒，反过来 拍 = 秒 / 该值
	if(t < bpm_list[0].realtime) i = 0; else i = n-1;
	return (t-bpm_list[i].realtime)/(60/bpm_list[i].val*4*BEAT)+bpm_list[i].time;



}
