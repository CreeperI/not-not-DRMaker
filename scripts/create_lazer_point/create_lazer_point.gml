/// @description create_lazer_point( x, y );
function create_lazer_point(argument0, argument1) {
	for(var i=0;i<lp_max;i+=1)
	{
	    if(!lp_use[i])
	    {
	        lp_use[i]=1;
	        lp_rtm[i]=SHINDO;
	        lp_x[i]=argument0;
	        lp_y[i]=argument1;
	        lp_a[i]=1;
	        lp_cnt+=1;
	        break;
	    }
	}



}
