function NotePosY(dist){
    return 750-dist*600*maker.viewy;
}

function NotePosY_SC(dist){
    return 750-dist*0.6*maker.viewy;
}

function NotePosX_SC(dist,dir){
    dir=750*dist*0.6*maker.viewy;
}
/// @description 把"N 拍"换算成**时长（毫秒）**，以 _at_ichi 处的速度为基准
function beat_span_ms(_beats,_at_ichi){
    var _a,_b;
    with(maker)
    {
        _a=current_ss_to_realtime(_at_ichi);
        _b=current_ss_to_realtime(_at_ichi-_beats);
    }
    return (_a-_b)*1000;
}

/// @description NSC 的距离换算要不要跟着 SC（变速）走。

#macro NSC_AXIS_IGNORE_SC 1

/// @description 音符"离判定还有 _beats 拍"那一刻，在所选轴上离判定线还有多少毫秒。
/// @param _n      音符结构体（要它的 ms / dms / ichi 当锚点）
/// @param _beats  "离判定还有几拍"
function nsc_dist_of(_n,_beats){
    if (NSC_AXIS_IGNORE_SC) return beat_span_ms(_beats,_n.ichi);
    var _raw,_dsh;
    with(maker)
    {
        _raw=_n.ms-beat_span_ms(_beats,_n.ichi);        //那一刻的原始毫秒
        _dsh=scr_SHINDO_to_DSHINDO(_raw+OFFSET*1000);   //换算到 DSHINDO 轴（与 note.dms 同坐标系）
    }
    return _n.dms-_dsh;                                  //还剩多少 DSHINDO 毫秒
}

/// @description 音符当前在所选轴上的剩余距离（与 nsc_dist_of 同一条轴）。
///              默认 = `_n.ms - maker.SHINDO`（原始音频毫秒，不受 SC 影响）。
function nsc_cur_dist(_n){
    if (NSC_AXIS_IGNORE_SC) return _n.ms - maker.SHINDO;
    return _n.dms - maker.DSHINDO;
}

/// @description 音符的 NSC 节点。"P" 滚动方向固定用 global.P_NSC_ARR。
/// @param _n 音符结构体
function nsc_nodes(_n){
    return (_n.dndir=="P")?global.P_NSC_ARR:_n.up_arr;
}

/// @description NSC 位置插值；超出定义范围返回 -9999（哨兵，表示"不显示"）。
/// @param _n    音符结构体
/// @param dist  当前剩余距离（nsc_cur_dist(_n) 的结果）
function notePosYFromNSC(_n,dist){
    var nsc;
    nsc=nsc_nodes(_n);
    if (is_real(nsc))
        return 750-dist*0.6*maker.viewy*nsc
    
    var size_nsc,_d0,_d1,_y0,_y1;
    size_nsc=array_length(nsc)
    //还没进 NSC 范围（比最远那个节点还远）→ 不显示
    _d0=nsc_dist_of(_n,nsc[0].time);
    if (dist>_d0){
        return -9999;
    }
    //比最近的那个节点还近（含所有已经过线的音符）：停在**最近节点的显示位置 vtime** 上。
    //单节点 NSC 就靠这一支成立："到该节点的距离时出现，然后停在它的 viewy 直到被判定"。
    _d1=nsc_dist_of(_n,nsc[size_nsc-1].time);
    if(dist<=_d1){
        return 750-nsc_dist_of(_n,nsc[size_nsc-1].vtime)*0.6*maker.viewy
    }
    for(var i=0;i<size_nsc-1;i++){
        _d0=nsc_dist_of(_n,nsc[i].time);              
        _d1=nsc_dist_of(_n,nsc[i+1].time);            
        if (dist >= _d1){
            if(_d0-_d1<=0) continue;                  
            var prog=abs(_d0-dist)/(_d0-_d1);         
            //两个节点的显示距离各自换成屏幕 y，再按毫秒进度直线插值。
            //原来的写法是先把 prog 混成"拍"再换成毫秒，窗口跨 BPM 段时速度会被放大/缩小 BPM 倍
            _y0=750-nsc_dist_of(_n,nsc[i].vtime)*0.6*maker.viewy;
            _y1=750-nsc_dist_of(_n,nsc[i+1].vtime)*0.6*maker.viewy;
            return lerp(_y0,_y1,prog);
        }
    }
    return -9999;   //保险：正常情况下上面已经覆盖全部分支
}

/// @description 本帧"当前播放 / 编辑位置"的原始音频毫秒（与 note.ms、SHINDO 同一坐标系）。

function note_cur_ms_calc() {
    if(maker.play) return maker.SHINDO;
    return (current_ss_to_realtime(maker.current_sss) - maker.OFFSET) * 1000;
}

/// @description 该音符是否走 NSC 预览（与 notePosYFromNSC 配对）。
function note_has_nsc(_n) {
    if(!maker.SCMODE) return false;
    if(center(_n.kind)) return false;
    if(is_array(_n.up_arr)) return array_length(_n.up_arr) >= 1;
    return (_n.up_arr != 1 && _n.up_arr != 0);
}

/// @description NSC 窗口短到只剩几帧（极高 BPM 段）时预览没有意义，退回普通位置，
///              避免音符只在判定前一帧闪一下
#macro NSC_MIN_WINDOW_MS 50

/// @description 该音符的 NSC 预览是否可用：走 NSC，且窗口长度够（"P" 的固定曲线直接可用）
/// @param _n 音符结构体
function nsc_usable(_n) {
    if(!note_has_nsc(_n)) return false;
    var _nsc=nsc_nodes(_n);
    if(is_real(_nsc)) return true;
    return nsc_dist_of(_n,_nsc[0].time) >= NSC_MIN_WINDOW_MS;
}

/// @description 音符当前的屏幕 y
/// @param _n 音符结构体
function note_screen_y(_n) {
    if(nsc_usable(_n))
        return notePosYFromNSC(_n, nsc_cur_dist(_n));
    return note_screen_y_plain(_n);
}

/// @description 音符在"不带 NSC"的普通轴上的屏幕 y。条身（四边形）两端都用它：
///              NSC 只改条头的位置，四边形不该被它拉长/压扁
/// @param _n 音符结构体
function note_screen_y_plain(_n) {
    return (maker.SCMODE) ? NotePosY_SC(_n.dms-maker.DSHINDO) : NotePosY(_n.ichi-maker.current_sss);
}

/// @description 音符与父音符之间那条四边形是否值得画（判据见 quad_visible）。
///              两端与条身用同一套位置函数（note_screen_y_plain）；只有长条音符才有四边形，
///              父音符无效（kind<1）时也没有。
/// @param _n 音符结构体
function note_quad_in_band(_n) {
    if(!tail(_n.kind)) return false;
    var _p=_n.oya_ref;
    if(!is_struct(_p) || _p.kind<1) return false;
    return quad_visible(note_screen_y_plain(_n), note_screen_y_plain(_p));
}
