function scr_get_scr() {
	//根据 sc_list 重算每一段起点对应的 DSHINDO 值（.scr）
	//原实现开头的 SCR[SCN+1]=0; 是一次越界写，已随本次重构去掉；
	//末尾的 BPMDMS[] 循环是给一个只写不读的数组赋值，也一并删除。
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
