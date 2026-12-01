function current_ss_to_realtime(argument0) {
	// current_ss_to_realtime( current_ss );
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

	if(argument0 < bpm_list[0].time) i = 0; else i = n-1;
	return (argument0-bpm_list[i].time)*(60/bpm_list[i].val*4*BEAT)+OFFSET+bpm_list[i].realtime;



}
