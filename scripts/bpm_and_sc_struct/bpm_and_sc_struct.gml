
/// @description 单个 BPM 段
/// @param _time     该段起点，单位：小节
/// @param _val      该段的 BPM 值
/// @param _realtime 该段起点对应的真实秒（含 OFFSET）；由 beat_to_realtime() 计算
function BPM(_time,_val,_realtime=0) constructor {
    time=_time;
    val=_val;
    realtime=_realtime;
}

/// @description 单个变速（SpeedChange）段
/// @param _time 该段起点，单位：小节
/// @param _val  该段的倍率
/// @param _scr  该段起点对应的 DSHINDO 值（毫秒）；由 scr_get_scr() 计算
function SC(_time,_val,_scr=0) constructor {
    time=_time;
    val=_val;
    scr=_scr;
}

/// @description 单个NSC节点。两个数都是**拍**，而且都是相对距离
///              （"离判定还有几拍" / "离判定线几拍"）。
///              拍→毫秒的换算由 notePosYFromNSC() 按**音符所在位置**现算，这里不缓存 ——
///              音符被拖到别的时间后缓存就会失效（ms/dms 那两个派生缓存就踩过这个坑）。
/// @param _time  该节点的时间："离判定还有几拍"
/// @param _vtime 该节点时 note 的显示位置："离判定线几拍"
function NSC(_time,_vtime) constructor {
    time=_time;
    vtime=_vtime;
}

/// @description 空 BPM 段（time=-1，保证不会命中任何区间判断）
function bpm_blank(){
    return new BPM(-1,120,0);
}

/// @description 空 SC 段
function sc_blank(){
    return new SC(-1,1,0);
}

/// @description 安全取 BPM 段（只读，越界返回空段，**不会修改列表**）。
/// @param _list bpm_list
/// @param _idx  段下标
function bpm_opt(_list,_idx){
    if(_idx<0 || _idx>=array_length(_list)) return bpm_blank();
    return _list[_idx];
}

/// @description 安全取 SC 段（只读，越界返回空段，**不会修改列表**）。用途同 bpm_opt()
/// @param _list sc_list
/// @param _idx  段下标
function sc_opt(_list,_idx){
    if(_idx<0 || _idx>=array_length(_list)) return sc_blank();
    return _list[_idx];
}

/// @description 将nsc字符串转为实例化的nsc列表
/// @param {string} nsc nsc字符串
function nsc_parser(nsc){
    if (string_digits(nsc)==nsc){
        return real(nsc)
    }
    if (string_pos(":",nsc)<=0){
        return real(nsc)
    }
    var ans=[]
    var spli_nsc=string_split(nsc,";");
    for (var i=0; i<array_length(spli_nsc); i+=1){
        var sing_nsc=spli_nsc[i];
        var sp_sing_nsc=string_split(sing_nsc,":");
        if (array_length(sp_sing_nsc)<2) continue;   //半个节点，跳过（容错）
        var excat=real(sp_sing_nsc[0])
        var view=real(sp_sing_nsc[1])
        array_push(ans,new NSC(excat,view))
    }

    return ans;
}

/// @param {string} nsc nsc字符串
function nsc_formatter(nsc){
    var slashn_cnt=4;
    var formatted=""
    var last_pos=1
    var len=string_length(nsc)
    for (var i=1,cnt=0; i<=len; i++){
        if (string_char_at(nsc,i)==";"){
            cnt++;
        }
        if (cnt==slashn_cnt){
            formatted+=string_copy(nsc,last_pos,i-last_pos+1)
            formatted+="\n";
            last_pos=i+1;
            cnt=0;
        }
    }
    formatted+=string_copy(nsc,last_pos,len-last_pos+1);
    return formatted
}
