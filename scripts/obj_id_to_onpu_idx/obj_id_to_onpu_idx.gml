/// @description ////////////////////////////////
function obj_id_to_onpu_idx(argument0) {
	// obj_id_to_onpu_idx( obj_id ); //
	///////////////////////////////////

	var r;
	r=-1;
	for(var i=0;i<onpu_cnt;i+=1)
	{
	    if(note_list[i].nid==argument0)
	    {
	        r=i;
	        break;
	    }
	}
	return r;



}
