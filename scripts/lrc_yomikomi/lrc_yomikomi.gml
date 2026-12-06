function lrc_yomikomi() {
	var f,cnt,moji,moji2,zahyo1,zahyo2,st,ed;
	f=file_text_open_read(global.SONG_PATH+global.projectname+".txt");

	lrc_cnt=0;

	while(!file_text_eof(f))
	{
	    t=file_text_read_string(f);
	    //show_message(t);
	    if(string_count("[",t)<2)
	    {
	        ///SKIP
	        //show_message("okSKIP");
	    }
	    else
	    {
	        cnt=0;moji="";moji2="";j=0;
	        for(var i=1;i<string_length(t);i+=1)
	        {
	            moji=string_copy(t,i,1);
	            moji2="";
	            if(moji=="[")
	            {
	                j=i;
	                while(moji2!="]")
	                {
	                    j+=1;
	                    moji2=string_copy(t,j,1);
	                }
	                zahyo1[cnt]=i;
	                zahyo2[cnt]=j;
                
	                cnt+=1;
	                //show_message("ok2");
	            }
	            if(cnt>=2)
	            {
	                break;
	            }
	        }
	        //show_message("ok1");
	        st[lrc_cnt]=string_copy(t,zahyo1[0]+1,zahyo2[0]-zahyo1[0]-1);
	        ed[lrc_cnt]=string_copy(t,zahyo1[1]+1,zahyo2[1]-zahyo1[1]-1);
	        st[lrc_cnt]=string_replace_all(st[lrc_cnt]," ","");
	        ed[lrc_cnt]=string_replace_all(ed[lrc_cnt]," ","");
	        //show_message("["+st[lrc_cnt]+"]["+ed[lrc_cnt]+"]");
        
	        lrc_st[lrc_cnt]=real(st[lrc_cnt]);
	        lrc_ed[lrc_cnt]=real(ed[lrc_cnt]);
        
	        lrc_tx[lrc_cnt]=string_copy(t,zahyo2[1]+1,string_length(t)-zahyo2[1]);
	        lrc_tx[lrc_cnt]=string_replace_all(lrc_tx[lrc_cnt],"#",chr(10));
        
	        lrc_cnt+=1;
	    }
    
	    file_text_readln(f);
	}
	file_text_close(f);
	obj_log.push("[maker] Lyric Ready!");



}
