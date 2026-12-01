
/// @description 单个 BPM 段
/// @param _time     起点（小节）
/// @param _val      BPM 值
/// @param _realtime 起点对应的秒数（含 OFFSET），由 beat_to_realtime() 计算
function BPM(_time,_val,_realtime=0) constructor {
    time=_time;
    val=_val;
    realtime=_realtime;
}

/// @description 单个变速（SpeedChange）段
/// @param _time 起点（小节）
/// @param _val  倍率
/// @param _scr  起点对应的 DSHINDO（毫秒），由 scr_get_scr() 计算
function SC(_time,_val,_scr=0) constructor {
    time=_time;
    val=_val;
    scr=_scr;
}

/// @description 单个 NSC 节点
/// @param _time  离判定还有几拍
/// @param _vtime 显示位置离判定线几拍
function NSC(_time,_vtime) constructor {
    time=_time;
    vtime=_vtime;
}

function bpm_blank(){
    return new BPM(-1,120,0);
}

function sc_blank(){
    return new SC(-1,1,0);
}

function bpm_opt(_list,_idx){
    if(_idx<0 || _idx>=array_length(_list)) return bpm_blank();
    return _list[_idx];
}

function sc_opt(_list,_idx){
    if(_idx<0 || _idx>=array_length(_list)) return sc_blank();
    return _list[_idx];
}

/// @param {string} nsc NSC 字符串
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
        if (array_length(sp_sing_nsc)<2) continue;
        var excat=real(sp_sing_nsc[0])
        var view=real(sp_sing_nsc[1])
        array_push(ans,new NSC(excat,view))
    }

    return ans;
}

/// @param {string} nsc NSC 字符串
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
