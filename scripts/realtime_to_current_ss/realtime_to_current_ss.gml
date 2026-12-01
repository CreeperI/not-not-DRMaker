function realtime_to_current_ss(argument0) {
	// realtime_to_current_ss( realtime );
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

	if(t < bpm_list[0].realtime) i = 0; else i = n-1;
	return (t-bpm_list[i].realtime)/(60/bpm_list[i].val*4*BEAT)+bpm_list[i].time;



}
