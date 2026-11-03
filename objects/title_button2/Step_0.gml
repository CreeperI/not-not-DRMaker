image_index=2+mouse_in(x,y,x+186,y+53);
if(mouse_in(x,y,x+186,y+53) && mouse_check_button(mb_any))
{
    //*
    global.projectname=get_string("Enter the name of Project :","");
    
    if(string_copy(global.projectname,string_length(global.projectname)-1,1)==".")
    {
        global.HARDSAVE=real(string_copy(global.projectname,string_length(global.projectname),1));
        global.projectname=string_copy(global.projectname,1,string_length(global.projectname)-2);
    }
    
    if(!file_exists("./BGM/"+global.projectname+".ogg"))
    {
        show_message("BGM file is not be existed !");
    }
    else
    {
        h=get_integer("Enter the Difficulty of Bitmap:#0~9:For Normal Difficulty#10~50:For Crazy Difficulty",global.HARDSAVE);
        
        
        global.HARD=h;
        
        if((file_exists("./FILE/"+global.projectname+"."+string(global.HARD)+".dr2") && !global.DRBREAD)
            ||(file_exists("./FILE/"+global.projectname+"."+string(global.HARD)+".drb") && global.DRBREAD))
        {
            show_message("Opended !");
            global.readflag=1;
            set_quick_start(global.projectname);
            room_goto(room1);
        
        }
        else
        {
            show_message("DR2 file not be existed !");
        }
    }
    //*/
    /*
    wd_open_dialog_set_folder("FILE");
    wd_open_dialog_set_filter("Dance Rail BitmapFiles(.drb)|*.drb");
    wd_open_dialog_set_option(wd_fo_filemustexist,true);
    flag=wd_open_dialog_show();
    if(flag)
    {
        fn=string(wd_open_dialog_get_file());
        show_message(fn);
        pos=0;
        for(var i=string_length(fn);i>0;i-=1)
        {
            if(string_copy(fn,i,1)=="\")
            {
                pos=i;
                break;
            }
        }
        fn=string_copy(fn,pos+1,string_length(fn)-pos);
        show_message(fn);
        
        global.projectname=string_copy(fn,1,string_pos(".",fn)-1);
        HARD=real(string_copy(fn,string_pos(".",fn)+1,1));
        
        show_message(".\BGM\"+global.projectname+".ogg");
        show_message("./FILE/"+global.projectname+"."+string(HARD)+".drb");
        clipboard_set_text(global.projectname);
        
        if(file_exists(".\BGM\"+global.projectname+".ogg"))
        {
            global.readflag=1;
            room_goto(room1);
        }
        else
        {
            show_message("BGM file is not be existed !");
        }
    }
    //*/
}

/* */
/*  */
