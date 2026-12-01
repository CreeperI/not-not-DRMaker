function chart_write_header(_fp) {
	file_text_write_string(_fp,"#OFFSET="+string(OFFSET)+";");
	file_text_writeln(_fp);
	file_text_write_string(_fp,"#BEAT="+string(BEAT)+";");
	file_text_writeln(_fp);
	var _bpm_cnt,_sc_cnt;
	_bpm_cnt=array_length(bpm_list);
	_sc_cnt=array_length(sc_list);
	file_text_write_string(_fp,"#BPM_NUMBER="+string(_bpm_cnt)+";");
	file_text_writeln(_fp);
	for(var i=0;i<_bpm_cnt;i+=1)
	{
		file_text_write_string(_fp,"#BPM ["+string(i)+"]="+string(bpm_list[i].val)+";");
		file_text_writeln(_fp);
		file_text_write_string(_fp,"#BPMS["+string(i)+"]="+string(bpm_list[i].time)+";");
		file_text_writeln(_fp);
	}
	file_text_write_string(_fp,"#SCN="+string(_sc_cnt)+";");
	file_text_writeln(_fp);
	for(var i=0;i<_sc_cnt;i+=1)
	{
		file_text_write_string(_fp,"#SC ["+string(i)+"]="+string(sc_list[i].val)+";");
		file_text_writeln(_fp);
		file_text_write_string(_fp,"#SCI["+string(i)+"]="+string_format(sc_list[i].time,-1,3)+";");
		file_text_writeln(_fp);
	}
}

/// @param chart_file 目标文件路径（maker.SONGS_SAVE / maker.BACKUP_SAVE 等）
function kakidashi(chart_file) {
	sc_narabi()
	bpm_narabi()
	var fp=file_text_open_write(chart_file);

	//file_text_write_string(fp,"#NDNAME='"+NDNAME+"';");
	//file_text_writeln(fp);
	chart_write_header(fp);

	var n;
	var out=[];
	for(var i=0;i<array_length(note_list);i+=1)
	{
		n=note_list[i];
		if(is_struct(n) && n.kind>0 && n.nid>=0) array_push(out,n);
	}
	array_sort(out,function(a,b){ return a.nid-b.nid; });
	for (var i=0;i<array_length(out);i+=1)
	{
		n=out[i];
		t="<"+string(n.nid)+"><"+string(n.kind)+"><"+string_format(n.ichi,-1,5)+"><"+num_out(n.pos)+"><"+num_out(n.width)+"><"+string(n.up)+"><"+string(n.oya)+">";
		if is_string(n.dndir)
		{
		    if (n.dndir=="L" || n.dndir=="R" || n.dndir=="H" || n.dndir=="P")
		    {
		        t+="<"+n.dndir+">"
		    }
		}
		file_text_write_string(fp,t);
		file_text_writeln(fp);
	}
	file_text_close(fp);
	if (chart_file == SONGS_SAVE) undo_mark_saved();
}
