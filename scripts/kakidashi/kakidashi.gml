function kakidashi() {
	//Chart Save
	sc_narabi()
	bpm_narabi()
	fp=file_text_open_write(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt");

	//file_text_write_string(fp,"#NDNAME='"+NDNAME+"';");
	//file_text_writeln(fp);
	file_text_write_string(fp,"#OFFSET="+string(OFFSET)+";");
	file_text_writeln(fp);
	file_text_write_string(fp,"#BEAT="+string(BEAT)+";");
	file_text_writeln(fp);
	//文件格式保持不变：仍然写 #BPM_NUMBER= 与 #SCN=，只是值改为表长
	var _bpm_cnt,_sc_cnt;
	_bpm_cnt=array_length(bpm_list);
	_sc_cnt=array_length(sc_list);
	file_text_write_string(fp,"#BPM_NUMBER="+string(_bpm_cnt)+";");
	file_text_writeln(fp);
	for(var i=0;i<_bpm_cnt;i+=1)
	{
	    file_text_write_string(fp,"#BPM ["+string(i)+"]="+string(bpm_list[i].val)+";");
	    file_text_writeln(fp);
	    file_text_write_string(fp,"#BPMS["+string(i)+"]="+string(bpm_list[i].time)+";");
	    file_text_writeln(fp);
	}
	file_text_write_string(fp,"#SCN="+string(_sc_cnt)+";");
	file_text_writeln(fp);
	for(var i=0;i<_sc_cnt;i+=1)
	{
	    file_text_write_string(fp,"#SC ["+string(i)+"]="+string(sc_list[i].val)+";");
	    file_text_writeln(fp);
	    file_text_write_string(fp,"#SCI["+string(i)+"]="+string_format(sc_list[i].time,-1,3)+";");
	    file_text_writeln(fp);
	}

	var n;
	for(var i=0;i<current_id;i+=1)
	{
	    n=note_list[i];
	    if(is_struct(n) && n.kind>0 && n.nid>=0)
	    {
	        t="<"+string(n.nid)+"><"+string(n.kind)+"><"+string_format(n.ichi,-1,5)+"><"+string(n.pos)+"><"+string(n.width)+"><"+string(n.up)+"><"+string(n.oya)+">";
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
	}

	file_text_close(fp);



}
