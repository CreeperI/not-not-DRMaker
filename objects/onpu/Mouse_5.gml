if (ui_blocked()) exit;
if (!is_undefined(maker.range_from)) exit;

var n;
n=noteStruct;
if(is_struct(n))
{
    undo_begin("Delete note");
    maker.current_oya=n.oya;
    maker.current_oya_ref=n.oya_ref;
    note_kill(n);
}
instance_destroy();
