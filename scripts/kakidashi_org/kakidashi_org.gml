/// @description 按当前数组顺序把音符重新编号为 0..n-1 并保存（由 obj_narabi 排序后调用）
/// @param chart_path 目标文件路径
function kakidashi_org(chart_path) {
	var fp=file_text_open_write(chart_path);
	chart_write_header(fp);

	var n;
	var new_id={};
	for(var i=0;i<array_length(note_list);i+=1)
	{
		n=note_list[i];
		if(is_struct(n) && n.kind>0 && n.nid>=0) new_id[$ string(n.nid)]=i;
	}
	for(var i=0;i<array_length(note_list);i+=1)
	{
		n=note_list[i];
		if(is_struct(n) && n.kind>0 && n.nid>=0)
		{
		    var _oya=0;
		    if(tail(n.kind) && is_struct(n.oya_ref))
		    {
		        var _v=new_id[$ string(n.oya_ref.nid)];
		        if(is_real(_v)) _oya=_v;
		    }
		    t="<"+string(i)+"><"+string(n.kind)+"><"+string_format(n.ichi,-1,5)+"><"+num_out(n.pos)+"><"+num_out(n.width)+"><"+string(n.up)+"><"+string(_oya)+">";
		    if is_string(n.dndir)
		    {
		        show_debug_message("true in "+string(i))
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
