function oyaa(argument0) {
	var _p, _i;
	if(!is_struct(note_opt(note_list,argument0))) return argument0;
	_i=note_list[argument0].oya;
	_p=note_opt(note_list,_i);
	if(!is_struct(_p)) _p=note_blank();
	if(_p.kind==4 || _p.kind==6 || _p.kind==7)
	{
	    return oyaa(_i);
	}
	else
	{
	    return _i;
	}
}
