
list_key[0]="";
list_num=0;
file_exist[20]=0;

search = function(){
    list_key[0]="";
    list_num=0;
    file_exist[20]=0;
    list_key[list_num]=file_find_first(global.SONG_PATH+"*.ogg",0);
    if(list_key[list_num]!="")
    {
        list_num+=1;
        while(1)
        {
            list_key[list_num]=file_find_next();
            if(list_key[list_num]=="") break;
             else  list_num+=1; 
        }
    }
    file_find_close();
}
search()

ymax=0.5*room_height;
ymin=0.5*room_height-list_num*50;
ytgt=0.5*room_height;

keyword="";
select=-1;
bgm=0;
select2=-1;
select3=-1;

troom_caption=$"not not DR-MAKER v{global.MAKER_VERSION}";
BG=layer_background_get_id("Compatibility_Background_0_bg_select")
window_set_caption(troom_caption)
