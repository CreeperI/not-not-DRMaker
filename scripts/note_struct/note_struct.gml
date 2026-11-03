/// @description 与原 obj_*[30000] 一致的槽位总数（最高合法下标 30000）
#macro NOTE_SLOTS 30001

/// @description 单个音符
/// @param _nid    音符 ID（maker 内等于数组下标；obj_narabi 内为谱面文件中的原始 ID）；-1 = 已删除/无效
/// @param _kind   音符种类 0..27（0 = 空；文字表见 maker/Create_0.gml 的 onpu_text）
/// @param _ichi   时间位置，单位：小节（1 小节 = 60/BPM*4*BEAT 秒）
/// @param _pos    横向起点，单位：轨道（1 轨道 = 25 px，全场 16 轨道）
/// @param _width  宽度，单位：轨道
/// @param _up     NSC 字符串
/// @param _oya    父音符引用：obj_oya_narabi() 之前是音符 ID，之后是数组下标
/// @param _ms     原始音频时间轴毫秒（派生缓存）
/// @param _dms    变速后时间轴毫秒（派生缓存，由 SC 表变换而来）
/// @param _dndir  滚动方向 "L"/"R"/"H"/"P"；无则为 ""
/// @param _snd    1 = 本次播放仍需发声
/// @param _up_arr 实例化的NSC列表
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
}

/// @description 空音符（无效音符）。相当于原来"未写入槽位读出来是 0"的情形
function note_blank() {
    return new note(-1, 0, 0, 0, 0, 0, 0, 0, 0, "");
}

/// @description 该下标是否存放着有效音符（在范围内、已写入、未删除）
/// @param _list 音符数组（maker.note_list / obj_narabi.note_list）
/// @param _idx  下标
function note_exists(_list, _idx) {
    if (_idx < 0 || _idx >= array_length(_list)) return false;
    return is_struct(_list[_idx]) && _list[_idx].nid >= 0;
}

/// @description 取音符结构体；下标越界或槽位从未写入时返回 undefined。
///              读取方（尤其是 Draw 事件）用它代替裸下标访问，
///              既不会在读取时改动音符数组，也不会因越界而报错。
/// @param _list 音符数组（maker.note_list / obj_narabi.note_list）
/// @param _idx  下标
/// @returns {struct} 音符结构体或 undefined
function note_opt(_list, _idx) {
    if (_idx < 0 || _idx >= array_length(_list)) return undefined;
    if (!is_struct(_list[_idx])) return undefined;
    return _list[_idx];
}
