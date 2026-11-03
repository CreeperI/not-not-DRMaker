
onpu_frame += 1;
with(onpu)
{
    if(addr >= 0 && addr < array_length(maker.onpu_stamp)) maker.onpu_stamp[addr] = maker.onpu_frame;
}


var cur_ms;
cur_ms = note_cur_ms_calc();

var n, chk, _visible;
for(var nn=0; nn<current_id; nn+=1)
{
    n = note_list[nn];
    if(is_struct(n) && n.nid >= 0 && n.kind >= 1)
    {
        if(note_has_nsc(n))
        {
            var _y;
            _y = note_screen_y(n);
            _visible = onpu_nsc_alive(n, cur_ms, _y);
        }
        else
        {
            if(!SCMODE)
                chk = n.ichi;
            else
                chk = n.dms;
            _visible = (chk >= onpu_vmin && chk <= onpu_vmax);
        }
        
        if(_visible && onpu_stamp[nn] != onpu_frame)
        {
            var npu;
            npu = instance_create(0, 0, onpu);
            with(npu)
            {
                addr = nn;
                noteStruct = n;
                onpu_refresh_self(cur_ms);
            }
            onpu_stamp[nn] = onpu_frame;
        }
    }
}
