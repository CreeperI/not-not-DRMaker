/// @description 单个音符
/// @param _nid    音符 ID（不等于数组下标，-1 表示已删除）
/// @param _kind   音符种类 0..27（0 表示空）
/// @param _ichi   时间位置（小节，1 小节 = 60/BPM*4*BEAT 秒）
/// @param _pos    横向起点（轨道，1 轨道 = 25 px，共 16 轨道）
/// @param _width  宽度（轨道）
/// @param _up     NSC 字符串
/// @param _oya    父音符 ID（对应的结构体引用见 oya_ref）
/// @param _ms     原始音频时间（毫秒）
/// @param _dms    变速后时间（毫秒）
/// @param _dndir  滚动方向 "L"/"R"/"H"/"P"，无则为 ""
/// @param _snd    1 表示本次播放仍需发声
/// @param _up_arr 解析后的 NSC 节点数组
function note(_nid, _kind, _ichi, _pos, _width, _up, _oya, _ms, _dms, _dndir = "", _snd = 0, _up_arr=[]) constructor {
    nid     = _nid;
    kind    = _kind;
    ichi    = _ichi;
    pos     = _pos;
    width   = _width;
    up      = _up;
    up_arr  = _up_arr;
    oya     = _oya;
    ms      = _ms;
    dms     = _dms;
    dndir   = _dndir;
    snd     = _snd;
    oya_ref = undefined;
    stamp   = 0;
    bin     = -1;
    utouch  = 0;
}

function note_blank() {
    static _blank = undefined;
    if (!is_struct(_blank)) _blank = new note(-1, 0, 0, 0, 0, 0, 0, 0, 0, "");
    return _blank;
}

function note_exists(_list, _idx) {
    if (_idx < 0 || _idx >= array_length(_list)) return false;
    return is_struct(_list[_idx]) && _list[_idx].nid >= 0;
}

function note_opt(_list, _idx) {
    if (_idx < 0 || _idx >= array_length(_list)) return undefined;
    if (!is_struct(_list[_idx])) return undefined;
    return _list[_idx];
}

function note_by_nid(_list, _nid) {
    if (_nid < 0) return undefined;
    for (var i = 0; i < array_length(_list); i += 1) {
        var _n = _list[i];
        if (is_struct(_n) && _n.nid == _nid) return _n;
    }
    return undefined;
}

/// @description 把数组里每个音符的 oya（ID）解析为 oya_ref（结构体引用）
function note_link_parents(_list) {
    var _by_nid = {};
    for (var i = 0; i < array_length(_list); i += 1) {
        var _n = _list[i];
        if (is_struct(_n) && _n.nid >= 0) _by_nid[$ string(_n.nid)] = _n;
    }
    for (var i = 0; i < array_length(_list); i += 1) {
        var _m = _list[i];
        if (!is_struct(_m)) continue;
        _m.oya_ref = _by_nid[$ string(_m.oya)];
    }
}

/// @description 标记音符为已删除（不从数组中移除元素，以免已有引用失效）
function note_kill(_n) {
    if (!is_struct(_n)) return;
    undo_touch(_n);
    _n.nid = -1;
    _n.kind = 0;
}

function note_bin_add(_bins, _n) {
    var _b = floor(_n.ichi);
    var _arr = _bins[$ string(_b)];
    if (is_array(_arr)) array_push(_arr, _n);
    else _bins[$ string(_b)] = [_n];
    _n.bin = _b;
}

function note_bin_remove(_bins, _n) {
    if (!is_real(_n.bin)) return;
    var _key = string(_n.bin);
    var _arr = _bins[$ _key];
    if (is_array(_arr)) {
        for (var i = 0; i < array_length(_arr); i += 1) {
            if (_arr[i] == _n) {
                array_delete(_arr, i, 1);
                break;
            }
        }
        if (array_length(_arr) == 0) variable_struct_remove(_bins, _key);
    }
    _n.bin = -1;
}

function note_bin_move(_bins, _n) {
    var _b = floor(_n.ichi);
    if (_b == _n.bin) return;
    note_bin_remove(_bins, _n);
    note_bin_add(_bins, _n);
}

function note_bins_build(_bins, _list) {
    var _names = variable_struct_get_names(_bins);
    for (var i = 0; i < array_length(_names); i += 1) variable_struct_remove(_bins, _names[i]);
    for (var i = 0; i < array_length(_list); i += 1) {
        var _n = _list[i];
        if (!is_struct(_n)) continue;
        _n.bin = -1;
        if (_n.nid >= 0 && _n.kind >= 1) note_bin_add(_bins, _n);
    }
}

#macro DMS_BUCKET_MS 1000

/// @description 按 dms 重建分组表，供 SCMODE 变速预览使用
function note_dms_bins_build(_bins, _list) {
    var _names = variable_struct_get_names(_bins);
    for (var i = 0; i < array_length(_names); i += 1) variable_struct_remove(_bins, _names[i]);
    for (var i = 0; i < array_length(_list); i += 1) {
        var _n = _list[i];
        if (!is_struct(_n) || _n.nid < 0 || _n.kind < 1) continue;
        var _key = string(floor(_n.dms/DMS_BUCKET_MS));
        var _arr = _bins[$ _key];
        if (is_array(_arr)) array_push(_arr, _n);
        else _bins[$ _key] = [_n];
    }
}

/// @description 重算所有音符的 ms 和 dms（需在 maker 作用域下调用）
function note_refresh_cache(_list) {
    for (var i = 0; i < array_length(_list); i += 1) {
        var _n = _list[i];
        if (!is_struct(_n) || _n.nid < 0 || _n.kind < 1) continue;
        _n.ms  = (current_ss_to_realtime(_n.ichi) - OFFSET) * 1000;
        _n.dms = scr_SHINDO_to_DSHINDO(_n.ms + OFFSET*1000);
    }
}
