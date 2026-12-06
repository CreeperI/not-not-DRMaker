draw_center();
if(global.LRCFLAG)
{
    ui_text(x,y,string_hash_to_newline("LRC ON"));
}
else
{
    ui_text(x,y,string_hash_to_newline("LRC OFF"));
}
draw_leftup();

