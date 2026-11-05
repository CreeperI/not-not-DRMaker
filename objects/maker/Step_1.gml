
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
    //变速预览的窗口是在 dms 轴上比较的，而 dms 的顺序不一定等于 ichi 的顺序
    //（SC 为负时是反向滚动），所以走按 dms 分的另一套桶。
    //桶在进入变速预览时建好，见 note_dms_bins_build。
    //NSC 条头走的是原始毫秒轴（≈ichi 轴），和 dms 轴差 SC 倍，所以 ichi 窗口也要扫一遍；
    //同一个音符被两套桶各扫到一次，由 stamp 去重。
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
    //dms 桶没建（理论上只有"进入变速预览的那一帧之前"会走到）→ 退回整表扫描，
    //宁可慢一帧也不能漏音符
    _len = array_length(note_list);
    for(_nn=0; _nn<_len; _nn+=1) onpu_sync(note_list[_nn], cur_ms);
}
else
{
    //只扫视窗覆盖的那几小节，再往上多留 ONPU_SCAN_REACH_UP 那一截：跨越屏幕的长条四边形，
    //它的音符本体可能已经在视窗上方
    _b1 = floor(onpu_scan_vmax);
    for(_b=floor(onpu_vmin); _b<=_b1; _b+=1)
    {
        _arr = note_bins[$ string(_b)];
        if(!is_array(_arr)) continue;
        _len = array_length(_arr);
        for(_nn=0; _nn<_len; _nn+=1) onpu_sync(_arr[_nn], cur_ms);
    }
}
