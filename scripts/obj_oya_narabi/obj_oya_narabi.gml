/// @description ////////////////////
function obj_oya_narabi() {
	// obj_oya_narabi(); //
	///////////////////////

	for(var i=0;i<onpu_cnt;i+=1)
	{
	    if(tail(note_list[i].kind))
	    {
	        note_list[i].oya=obj_id_to_onpu_idx(note_list[i].oya);
	    }
	    else
	    {
	        note_list[i].oya=0;
	    }
	}



}
