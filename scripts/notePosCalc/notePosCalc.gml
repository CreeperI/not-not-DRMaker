#macro TRACK_MIN_W 100
#macro TRACK_EDGE_HIT 6

function track_pos_to_x(_pos) {
    return maker.track_x + _pos*maker.track_unit;
}

function track_width_to_px(_width) {
    return _width*maker.track_unit;
}

function track_x_to_pos(_x) {
    return (_x - maker.track_x)/maker.track_unit;
}

function track_edge_at(_mx) {
    if (!instance_exists(maker)) return 0;
    var _l = maker.track_x;
    var _r = _l + maker.track_w;
    if (_mx >= _r - TRACK_EDGE_HIT && _mx <= _r + TRACK_EDGE_HIT) return 1;
    if (_mx >= _l - TRACK_EDGE_HIT && _mx <= _l + TRACK_EDGE_HIT) return -1;
    return 0;
}

function NotePosY(dist){
    return 750-dist*600*maker.viewy;
}

function NotePosY_SC(dist){
    return 750-dist*0.6*maker.viewy;
}

function NotePosX_SC(dist,dir){
    dir=750*dist*0.6*maker.viewy;
}
/// @description 按 _at_ichi 处的速度把 _beats 拍换算成毫秒时长
function beat_span_ms(_beats,_at_ichi){
    var _a,_b;
    with(maker)
    {
        _a=current_ss_to_realtime(_at_ichi);
        _b=current_ss_to_realtime(_at_ichi-_beats);
    }
    return (_a-_b)*1000;
}

#macro NSC_AXIS_IGNORE_SC 1

/// @description 音符离判定还有 _beats 拍时，距离判定线的毫秒数
function nsc_dist_of(_n,_beats){
    if (NSC_AXIS_IGNORE_SC) return beat_span_ms(_beats,_n.ichi);
    var _raw,_dsh;
    with(maker)
    {
        _raw=_n.ms-beat_span_ms(_beats,_n.ichi);
        _dsh=scr_SHINDO_to_DSHINDO(_raw+OFFSET*1000);
    }
    return _n.dms-_dsh;
}

function nsc_cur_dist(_n){
    if (NSC_AXIS_IGNORE_SC) return _n.ms - maker.SHINDO;
    return _n.dms - maker.DSHINDO;
}

function nsc_nodes(_n){
    return (_n.dndir=="P")?global.P_NSC_ARR:_n.up_arr;
}

/// @description 按 NSC 插值计算屏幕 y；超出范围不显示时返回 -9999
function notePosYFromNSC(_n,dist){
    var nsc;
    nsc=nsc_nodes(_n);
    if (is_real(nsc))
        return 750-dist*0.6*maker.viewy*nsc
    
    var size_nsc,_d0,_d1,_y0,_y1;
    size_nsc=array_length(nsc)
    _d0=nsc_dist_of(_n,nsc[0].time);
    if (dist>_d0){
        return -9999;
    }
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
            _y0=750-nsc_dist_of(_n,nsc[i].vtime)*0.6*maker.viewy;
            _y1=750-nsc_dist_of(_n,nsc[i+1].vtime)*0.6*maker.viewy;
            return lerp(_y0,_y1,prog);
        }
    }
    return -9999;
}

function note_cur_ms_calc() {
    if(maker.play) return maker.SHINDO;
    return (current_ss_to_realtime(maker.current_sss) - maker.OFFSET) * 1000;
}

function note_has_nsc(_n) {
    if(!maker.SCMODE) return false;
    if(center(_n.kind)) return false;
    if(is_array(_n.up_arr)) return array_length(_n.up_arr) >= 1;
    return (_n.up_arr != 1 && _n.up_arr != 0);
}

#macro NSC_MIN_WINDOW_MS 50

function nsc_usable(_n) {
    if(!note_has_nsc(_n)) return false;
    var _nsc=nsc_nodes(_n);
    if(is_real(_nsc)) return true;
    return nsc_dist_of(_n,_nsc[0].time) >= NSC_MIN_WINDOW_MS;
}

function note_screen_y(_n) {
    if(nsc_usable(_n))
        return notePosYFromNSC(_n, nsc_cur_dist(_n));
    return note_screen_y_plain(_n);
}

function note_screen_y_plain(_n) {
    return (maker.SCMODE) ? NotePosY_SC(_n.dms-maker.DSHINDO) : NotePosY(_n.ichi-maker.current_sss);
}

function note_quad_in_band(_n) {
    if(!tail(_n.kind)) return false;
    var _p=_n.oya_ref;
    if(!is_struct(_p) || _p.kind<1) return false;
    return quad_visible(note_screen_y_plain(_n), note_screen_y_plain(_p));
}
