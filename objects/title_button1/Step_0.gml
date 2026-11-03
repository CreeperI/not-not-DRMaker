image_index=mouse_in(x,y,x+186,y+53);
if(mouse_in(x,y,x+186,y+53) && mouse_check_button(mb_any))
{
    
    global.projectname=get_string("Enter the name of Project :","NewProject");
    if(file_exists("./BGM/"+global.projectname+".ogg"))
    {
        global.readflag=0;
        h=get_integer("Enter the Difficulty of Bitmap:#0~9:For Normal Difficulty#10~50:For Crazy Difficulty",global.HARDSAVE);
        
        global.HARD=h;
        
        set_quick_start(global.projectname);
        
        room_goto(room1);
    }
    else
    {
        show_message("BGM file is not be existed.");
    }
}

