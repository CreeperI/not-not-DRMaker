/// @description //////////////////////////////////////
function str_seperate(argument0, argument1) {
	//str_seperate(text,delimiter)->ds_list//
	/////////////////////////////////////////
	var text;
	var delimiter;
	var element_list;
	var idx;
	var leng_d;
	text=argument0;
	delimiter=argument1;
	element_list=ds_list_create();
	idx=1;
	leng_d=string_length(delimiter);



	    while(idx!=0)
	    {
	        idx=string_pos(delimiter,text);
	        if (idx==0)
	        {
	            ds_list_add(element_list,text);
	        }
	        else
	        {
	            ds_list_add(element_list,string_copy(text,1,idx-1));
	            text=string_delete(text,1,idx+leng_d-1);
	        }
	    }
	return element_list;



}
