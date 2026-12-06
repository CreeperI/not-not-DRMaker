draw_center();
if(global.DRBREAD)
{
    ui_text(x,y,string_hash_to_newline("READ DRB ON"));
}
else
{
    ui_text(x,y,string_hash_to_newline("READ DRB OFF"));
}
draw_leftup();

