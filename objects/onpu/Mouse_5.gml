if (ui_blocked()) exit;

var n;
n=noteStruct;
if(is_struct(n))
{
    maker.current_oya=n.oya;
    maker.current_oya_ref=n.oya_ref;
    note_kill(n);
}
instance_destroy();
