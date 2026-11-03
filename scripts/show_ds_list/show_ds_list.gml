/// @description //////////////////////////////
function show_ds_list(argument0) {
	//show_ds_list(ds_list)-> noone//
	/////////////////////////////////
	var dsl,size,final;

	dsl=argument0;
	size=ds_list_size(dsl);
	final="[";
	for (var i=0;i<size;i+=1)
	{
	    if (i!=(size-1))
	    {
	        final=final+ds_list_find_value(dsl,i)+",";
	    }
	    else
	    {
	        final=final+ds_list_find_value(dsl,i)+"]"
	    }
	}
	show_message(final)



}
