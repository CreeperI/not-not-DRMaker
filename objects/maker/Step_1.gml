
onpu_frame += 1;
with(onpu)
{
    if(is_struct(noteStruct)) noteStruct.stamp = maker.onpu_frame;
}


var cur_ms;
cur_ms = note_cur_ms_calc();

var _arr, _len, _nn, _b, _b1, _bucket, _sets, _s;

if(SCMODE && variable_struct_names_count(note_dms_bins)>0)
{
    // 变速预览下条身按 dms 分组扫描，NSC 条头按小节分组扫描，由 stamp 去重
    _sets = [
        [note_dms_bins, floor(onpu_vmin/DMS_BUCKET_MS), floor(onpu_scan_vmax/DMS_BUCKET_MS)],
        [note_bins, floor(current_sss - 1050/(600*viewy)), floor(current_sss + (1150+ONPU_SCAN_REACH_UP)/(600*viewy))]
    ];
    for(_s=0; _s<array_length(_sets); _s+=1)
    {
        _arr = _sets[_s][0];
        _b1 = _sets[_s][2];
        for(_b=_sets[_s][1]; _b<=_b1; _b+=1)
        {
            _bucket = _arr[$ string(_b)];
            if(!is_array(_bucket)) continue;
            _len = array_length(_bucket);
            for(_nn=0; _nn<_len; _nn+=1) onpu_sync(_bucket[_nn], cur_ms);
        }
    }
}
else if(SCMODE)
{
    _len = array_length(note_list);
    for(_nn=0; _nn<_len; _nn+=1) onpu_sync(note_list[_nn], cur_ms);
}
else
{
    _b1 = floor(onpu_scan_vmax);
    for(_b=floor(onpu_vmin); _b<=_b1; _b+=1)
    {
        _arr = note_bins[$ string(_b)];
        if(!is_array(_arr)) continue;
        _len = array_length(_arr);
        for(_nn=0; _nn<_len; _nn+=1) onpu_sync(_arr[_nn], cur_ms);
    }
}
