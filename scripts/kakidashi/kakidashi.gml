/// @description 写谱面头：#OFFSET、#BEAT、BPM 表、SC 表。
///              正常保存与整理保存共用这一段，文件格式要改只改这里。
/// @param _fp 已打开待写的文件句柄
function chart_write_header(_fp) {
	file_text_write_string(_fp,"#OFFSET="+string(OFFSET)+";");
	file_text_writeln(_fp);
	file_text_write_string(_fp,"#BEAT="+string(BEAT)+";");
	file_text_writeln(_fp);
	//文件格式保持不变：仍然写 #BPM_NUMBER= 与 #SCN=，只是值改为表长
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

/// @description 保存谱面。所有写回谱面的入口都走这里，目标路径由调用方给出。
/// @param chart_file 目标文件路径（maker.SONGS_SAVE / maker.BACKUP_SAVE 等）
function kakidashi(chart_file) {
	sc_narabi()
	bpm_narabi()
	var fp=file_text_open_write(chart_file);

	//file_text_write_string(fp,"#NDNAME='"+NDNAME+"';");
	//file_text_writeln(fp);
	chart_write_header(fp);

	var n;
	//按 nid 升序写，保证同一份谱面反复保存时文件行序稳定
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
	//只有写正式谱面才算"已保存"（自动保存、BACKUP 都写到别的路径）
	if (chart_file == SONGS_SAVE) undo_mark_saved();
}
