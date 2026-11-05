
function yomikomi() {
	 //Chart Load
	 var fp=undefined;
    
	//路径前缀统一由 global.SONG_PATH 提供（沙箱调试时是 working_directory，导出时是 "./"），
	//所以这里只需要一条探测链；原来并行写两条 if 会把同一个文件打开两次、泄漏一个句柄
    
	if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.READHARD)+".txt"))
	{
	    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.READHARD)+".txt");
	    global.DRBREAD=0;
	}
	else if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.READHARD)+".drb"))
	{
	    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.READHARD)+".drb");
	    global.DRBREAD=1;
	}
	else if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.READHARD)+".dr2"))
	{
	    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.READHARD)+".dr2");
	    global.DRBREAD=0;
	}
    show_debug_message(global.SONG_PATH)
	//BPM / SC 表是**动态数组**：读谱面时按文件顺序用 array_push 逐段入表。
	//文件里 `#BPM [i]=` 与 `#BPMS[i]=` 是**两行**，靠"下标是否变化"判断该不该 push 一个新段，
	//因此这两行谁先谁后都成立。
	var last_bpm_idx=-1;
	var last_sc_idx=-1;
	//音符 ID -> 音符结构体。只在读谱期间用：判重复 ID、读完后一次性解析 oya
	var by_nid={};
	while(!file_text_eof(fp))
	{
	    var t=file_text_read_string(fp);
	    if(string_char_at(t,1)=="#")
	    {
	        //头部行 #KEY=VALUE;
	        //注1：这里刻意不用 switch —— GML 的 switch 是**贯穿**的（case 末尾不加 break 会继续往下执行）
	        //注2：key 要去掉开头的 '#' 与结尾的 '='，所以长度是 posEqual-2（原来写成 posEqual-1，会把 '=' 也带上，导致任何 case 都匹配不到）
	        t=string_replace_all(t," ","");
	        var posEqual=string_pos("=",t);
	        var key=string_copy(t,2,posEqual-2);
	        var val=string_copy(t,posEqual+1,string_length(t)-posEqual);
	        if(key=="NDNAME")
	        {
	            variable_instance_set(self,"NDNAME",val);
	        }
	        else if(key=="OFFSET")
	        {
	            OFFSET=real(val);
	        }
	        else if(key=="BEAT")
	        {
	            BEAT=real(val);
	        }
	        else if(key=="BPM_NUMBER" || key=="SCN")
	        {
	            //段数现在由 array_length(bpm_list) / array_length(sc_list) 决定，
	            //文件里这两个键只为兼容而保留，值本身忽略即可
	        }
	        else if(string_copy(key,1,4)=="BPM[")
	        {
	            var bpm_idx=real(string_copy(key,5,string_length(key)-5));
	            if(bpm_idx!=last_bpm_idx)
	            {
	                array_push(bpm_list,bpm_blank());
	                last_bpm_idx=bpm_idx;
	            }
	            var bpm_elem=bpm_list[array_length(bpm_list)-1];
	            bpm_elem.val=real(val);
	        }
	        else if(string_copy(key,1,5)=="BPMS[")
	        {
	            var bpms_idx=real(string_copy(key,6,string_length(key)-6));
	            if(bpms_idx!=last_bpm_idx)
	            {
	                array_push(bpm_list,bpm_blank());
	                last_bpm_idx=bpms_idx;
	            }
	            var bpms_elem=bpm_list[array_length(bpm_list)-1];
	            bpms_elem.time=real(val);
	        }
	        else if(string_copy(key,1,3)=="SC[")
	        {
	            var sc_idx=real(string_copy(key,4,string_length(key)-4));
	            if(sc_idx!=last_sc_idx)
	            {
	                array_push(sc_list,sc_blank());
	                last_sc_idx=sc_idx;
	            }
	            var sc_elem=sc_list[array_length(sc_list)-1];
	            sc_elem.val=real(val);
	        }
	        else if(string_copy(key,1,4)=="SCI[")
	        {
	            var sci_idx=real(string_copy(key,5,string_length(key)-5));
	            if(sci_idx!=last_sc_idx)
	            {
	                array_push(sc_list,sc_blank());
	                last_sc_idx=sci_idx;
	            }
	            var sci_elem=sc_list[array_length(sc_list)-1];
	            sci_elem.time=real(val);
	        }
	    }
	    else
	    {
	        //音符行：<id><kind><ichi><pos><width><up><oya>[<dndir>]
            var zahyo1=[]; 
            var zahyo2=[];
            try
            {
				
				for(var i=1;i<=string_length(t);i+=1)
				{
				var cur_char=string_char_at(t,i);
				if (cur_char=="<"){
						array_push(zahyo1,i);
				}
				else if(cur_char==">"){
						array_push(zahyo2,i);
				}
				}
				var addr,n_kind,n_ichi,n_pos,n_width,n_up,n_oya,n_dndir,n_up_arr;
				addr=real(string_copy(t,zahyo1[0]+1,zahyo2[0]-zahyo1[0]-1));
				
				if(addr>=0)
				{
					next_nid=max(addr+1,next_nid);
					n_kind =real(string_copy(t,zahyo1[1]+1,zahyo2[1]-zahyo1[1]-1));
					n_ichi =real(string_copy(t,zahyo1[2]+1,zahyo2[2]-zahyo1[2]-1));
					n_pos  =real(string_copy(t,zahyo1[3]+1,zahyo2[3]-zahyo1[3]-1));
					n_width=real(string_copy(t,zahyo1[4]+1,zahyo2[4]-zahyo1[4]-1));
					n_up   =string_copy(t,zahyo1[5]+1,zahyo2[5]-zahyo1[5]-1);
					n_oya  =real(string_copy(t,zahyo1[6]+1,zahyo2[6]-zahyo1[6]-1));
					n_dndir="";
					if (zahyo2[6] != string_length(t)){
					n_dndir = string_copy(t,zahyo1[7]+1,zahyo2[7]-zahyo1[7]-1);
					}
					//DRB
				
					if(global.DRBREAD)
					{
						if(n_kind==8)n_kind=13;
						if(n_kind==9)n_kind=14;
					}
				
					//本行音符入库（ms/dms 由下面的循环统一预计算）
					//ID 重复时按"后写覆盖"处理，与原"按 ID 存槽位"的行为一致
					var dup=by_nid[$ string(addr)];
					if(is_struct(dup))
					{
						dup.kind=n_kind;
						dup.ichi=n_ichi;
						dup.pos=n_pos;
						dup.width=n_width;
						dup.up=n_up;
						dup.oya=n_oya;
						dup.dndir=n_dndir;
					}
					else
					{
						var newn=new note(addr,n_kind,n_ichi,n_pos,n_width,n_up,n_oya,0,0,n_dndir);
						array_push(note_list,newn);
						by_nid[$ string(addr)]=newn;
					}
				
					//实例不再在这里手建：maker/Begin Step 的常驻实例同步会为可视区间内的音符建档
				}
	        }
			catch (err){
				throw string("Parse Error at line: {0} \n\nParsed Result: \nzahyo1:{1} \nzahyo2:{2}\nShortMsg:{3}",string(t),string(zahyo1),string(zahyo2),err.message);
			}
	    }
	    file_text_readln(fp);
	}

	file_text_close(fp);

	//文件里的 oya 是 ID，读完一次性解析成引用（也把悬空 oya 变成 undefined）
	note_link_parents(note_list);
	//每帧建档只扫视窗，需要小节桶
	note_bins_build(note_bins,note_list);

	if(file_exists(global.SONG_PATH+global.projectname+".txt") && global.LRCFLAG)
	{
	    global.LRC=true;
	    lrc_yomikomi();
	}



	//nagaoshi back test
	var c, nn, pn;
	c=0;
	for(var i=0;i<array_length(note_list);i+=1)
	{
	    nn=note_list[i];
	    if(!is_struct(nn)) continue;
	    if(nn.kind==4 || nn.kind==6 || nn.kind==7)
	    {
	        pn=nn.oya_ref;
	        if(is_struct(pn) && pn.ichi>nn.ichi)
	        {
	            c+=1;
	        }
	    }
	}

	if(c)
	{
	    show_message("There are "+string(c)+" long note will back...")
	}
	beat_to_realtime();
	scr_get_scr();
	note_refresh_cache(note_list);
	for(var i=0;i<array_length(note_list);i+=1)
	{
	    nn=note_list[i];
	    if(is_struct(nn) && nn.nid>=0 && nn.kind>=1)
	    {
            nn.up_arr=nsc_parser(nn.up)
	    }
	}
}
