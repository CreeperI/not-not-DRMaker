//
if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt"))
{
    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt");
}
else if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".drb"))
{
    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".drb");
}
else if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".dr2"))
{
    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".dr2");
}

// `#BPM [i]=` 与 `#BPMS[i]=` 分两行，在下标变化时新增一段
var last_bpm_idx=-1;
var last_sc_idx=-1;
while(!file_text_eof(fp))
{
    t=file_text_read_string(fp);
    if(string_copy(t,1,1)=="#")
    {
        t=string_replace(t,"#","");
        t=string_replace_all(t,";","");
        t=string_replace_all(t," ","");
        if(string_copy(t,1,6)=="OFFSET")
        {
            OFFSET=real(string_replace(t,"OFFSET=",""));
        }
        else if(string_copy(t,1,4)=="BEAT")
        {
            BEAT=real(string_replace(t,"BEAT=",""));
        }
        else if(string_copy(t,1,10)=="BPM_NUMBER")
        {
        }
        else if(string_copy(t,1,3)=="SCN")
        {
        }
        else if(string_copy(t,1,4)=="BPM[")
        {
            idx=get_index(t);
            if(idx!=last_bpm_idx)
            {
                array_push(bpm_list,bpm_blank());
                last_bpm_idx=idx;
            }
            var _bpm_elem=bpm_list[array_length(bpm_list)-1];
            _bpm_elem.val=real(string_copy(t,string_pos("=",t)+1,string_length(t)-string_pos("=",t)));
        }
        else if(string_copy(t,1,4)=="BPMS")
        {
            idx=get_index(t);
            if(idx!=last_bpm_idx)
            {
                array_push(bpm_list,bpm_blank());
                last_bpm_idx=idx;
            }
            var _bpms_elem=bpm_list[array_length(bpm_list)-1];
            _bpms_elem.time=real(string_copy(t,string_pos("=",t)+1,string_length(t)-string_pos("=",t)));
        }
        else if(string_copy(t,1,3)=="SC[")
        {
            idx=get_index(t);
            if(idx!=last_sc_idx)
            {
                array_push(sc_list,sc_blank());
                last_sc_idx=idx;
            }
            var _sc_elem=sc_list[array_length(sc_list)-1];
            _sc_elem.val=real(string_copy(t,string_pos("=",t)+1,string_length(t)-string_pos("=",t)));
        }
        else if(string_copy(t,1,3)=="SCI")
        {
            idx=get_index(t);
            if(idx!=last_sc_idx)
            {
                array_push(sc_list,sc_blank());
                last_sc_idx=idx;
            }
            var _sci_elem=sc_list[array_length(sc_list)-1];
            _sci_elem.time=real(string_copy(t,string_pos("=",t)+1,string_length(t)-string_pos("=",t)));
        }
    }
    file_text_readln(fp);
}
file_text_close(fp);

if(array_length(bpm_list)<=0) array_push(bpm_list,new BPM(0,180,0));
if(array_length(sc_list)<=0) array_push(sc_list,new SC(0,1,0));

beat_to_realtime();

//
if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt"))
{
    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt");
}
else if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".drb"))
{
    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".drb");
}
else if(file_exists(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".dr2"))
{
    fp=file_text_open_read(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".dr2");
}

while(!file_text_eof(fp))
{
    t=file_text_read_string(fp);
    if(string_copy(t,1,1)!="#")
    {
        cnt=0;
        for(var i=1;i<string_length(t);i+=1)
        {
            moji=string_copy(t,i,1);
            moji2="";
            if(moji=="<")
            {
                j=i;
                while(moji2!=">")
                {
                    j+=1;
                    moji2=string_copy(t,j,1);
                }
                zahyo1[cnt]=i;
                zahyo2[cnt]=j;
                
                cnt+=1;
            }
        }
        
        addr=real(string_copy(t,zahyo1[0]+1,zahyo2[0]-zahyo1[0]-1));
        
        maxid=max(addr,maxid);
        
        var n_kind, n_ichi, n_pos, n_width, n_up, n_oya, n_ms, n_dndir;
        n_kind =real(string_copy(t,zahyo1[1]+1,zahyo2[1]-zahyo1[1]-1));
        n_ichi =real(string_copy(t,zahyo1[2]+1,zahyo2[2]-zahyo1[2]-1));
        n_pos  =real(string_copy(t,zahyo1[3]+1,zahyo2[3]-zahyo1[3]-1));
        n_width=real(string_copy(t,zahyo1[4]+1,zahyo2[4]-zahyo1[4]-1));
        n_up   =string_copy(t,zahyo1[5]+1,zahyo2[5]-zahyo1[5]-1);
        n_oya  =real(string_copy(t,zahyo1[6]+1,zahyo2[6]-zahyo1[6]-1));
        n_ms   =current_ss_to_realtime(n_ichi)*1000;
        n_dndir="";
        if zahyo2[6] != string_length(t){n_dndir = string_copy(t,zahyo1[7]+1,zahyo2[7]-zahyo1[7]-1);}
        
        var narabi_note=new note(addr,n_kind,n_ichi,n_pos,n_width,n_up,n_oya,n_ms,0,n_dndir,(n_kind!=6));
        if(narabi_note.kind!=0)
        {
            array_push(note_list,narabi_note);
            DIFTEST+=1;
            
            onpu_cnt+=1;
        }
    }
    file_text_readln(fp);
}

file_text_close(fp);

array_sort(note_list,function(a,b){ return a.ms-b.ms; });
note_link_parents(note_list);

ONPU_CNT=onpu_cnt;
onpu_last_ss=onpu_last();
for(var i=0;i<onpu_last_ss;i+=1)
{
    onpu_ss[i]=current_ss_to_realtime( i )*1000;
}

kakidashi_org(global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt");
obj_log.push("[maker] Success!!");
room_goto(room_select);

/* */
/*  */
