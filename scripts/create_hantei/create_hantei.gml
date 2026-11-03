/// @description ///////////////////////////
function create_hantei(argument0, argument1) {
	// create_hantei( x, idx ); //
	//////////////////////////////

	for(var i=0;i<ht_max;i+=1)
	{
	    if(!ht_use[i])
	    {
	        ht_use[i]=1;
	        ht_idx[i]=argument1;
	        ht_rtm[i]=SHINDO;
	        ht_x[i]=argument0;
	        ht_y[i]=0;
	        ht_a[i]=2;
	        ht_cnt+=1;
	        break;
	    }
	}



}
