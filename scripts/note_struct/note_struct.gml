/// @description 单个音符
/// @param _nid    音符 ID（谱面文件中的原始 ID，maker 与 obj_narabi 一致；不等于数组下标）；-1 = 已删除/无效
/// @param _kind   音符种类 0..27（0 = 空；文字表见 maker/Create_0.gml 的 onpu_text）
/// @param _ichi   时间位置，单位：小节（1 小节 = 60/BPM*4*BEAT 秒）
/// @param _pos    横向起点，单位：轨道（1 轨道 = 25 px，全场 16 轨道）
/// @param _width  宽度，单位：轨道
/// @param _up     NSC 字符串
/// @param _oya    父音符的 ID（就是谱面文件里那一列；解析后的引用见 oya_ref）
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
    //oya 是文件里的 ID；oya_ref 是解析后的父音符引用（载入、建音符、改父时更新）
    oya_ref = undefined;
    //实例建档用的帧号戳，由 maker/Begin Step 维护
    stamp   = 0;
    //所在的小节桶号（floor(ichi)），-1 = 未入桶。见 note_bin_add()
    bin     = -1;
    //撤销事务序号戳：同一个事务里这个音符只记一次旧值，见 undo_touch()
    utouch  = 0;
}

/// @description 空音符（无效音符）。相当于原来"未写入槽位读出来是 0"的情形。
///              返回的是同一个共享实例（只读用），避免逐帧 new 造成的垃圾回收压力。
function note_blank() {
    static _blank = undefined;
    if (!is_struct(_blank)) _blank = new note(-1, 0, 0, 0, 0, 0, 0, 0, 0, "");
    return _blank;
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

/// @description 按音符 ID 取音符结构体。数组下标不再等于 nid，所以按 ID 取要走这里。
///              线性扫描：只用于用户点选/输入 ID 这类每次操作一次的场景，
///              逐帧路径请直接用 note.oya_ref 或实例持有的 noteStruct。
/// @param _list 音符数组（maker.note_list）
/// @param _nid  音符 ID
/// @returns {struct} 音符结构体或 undefined
function note_by_nid(_list, _nid) {
    if (_nid < 0) return undefined;
    for (var i = 0; i < array_length(_list); i += 1) {
        var _n = _list[i];
        if (is_struct(_n) && _n.nid == _nid) return _n;
    }
    return undefined;
}

/// @description 把整个数组里每个音符的 oya（文件里的 ID）解析成 oya_ref。
///              读谱/整理谱面之后调用一次即可；内部临时建 nid -> 音符 的表，用完就丢。
/// @param _list 音符数组（maker.note_list / obj_narabi.note_list）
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

/// @description 删除一个音符：只打墓碑标记，不移动、不压缩数组
///              （实例与拖拽都直接持有引用，动数组会让它们指错音符）。
///              两个标记一起置：note_exists/kakidashi 看 nid，绘制与建档看 kind。
/// @param _n 音符结构体
function note_kill(_n) {
    if (!is_struct(_n)) return;
    undo_touch(_n);
    _n.nid = -1;
    _n.kind = 0;
}

// ===== 小节桶 =====
// 这里按 floor(ichi) 把音符分到桶里：扫描时只碰视窗覆盖的那几小节，增删改都只动一个桶。
// 桶：struct，键是 floor(ichi) 转成的字符串（GML 的 struct 是哈希表，空桶直接不存在）。
// 注意：桶里的顺序不是时间顺序，同一个桶内仍然要逐个判断（桶内音符数 = 一小节的音符数）。

/// @description 把一个音符放进它所在的小节桶
/// @param _bins 桶表（maker.note_bins）
/// @param _n    音符结构体
function note_bin_add(_bins, _n) {
    var _b = floor(_n.ichi);
    var _arr = _bins[$ string(_b)];
    if (is_array(_arr)) array_push(_arr, _n);
    else _bins[$ string(_b)] = [_n];
    _n.bin = _b;
}

/// @description 把音符从它所在的小节桶里摘掉
/// @param _bins 桶表
/// @param _n    音符结构体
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

/// @description 音符的 ichi 变了以后（拖拽）把它挪到新的桶；同一个桶内什么也不做
/// @param _bins 桶表
/// @param _n    音符结构体
function note_bin_move(_bins, _n) {
    var _b = floor(_n.ichi);
    if (_b == _n.bin) return;
    note_bin_remove(_bins, _n);
    note_bin_add(_bins, _n);
}

/// @description 重建整张桶表（批量改动 ichi 之后、或需要顺手清掉墓碑时用）
/// @param _bins 桶表
/// @param _list 音符数组（maker.note_list）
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

// ===== dms 桶（变速预览专用） =====
//SC 变速预览的建档窗口是拿 dms 和 [onpu_vmin, onpu_vmax] 比的，而 dms 的顺序不一定等于
//ichi 的顺序（SC 为负时是反向滚动），所以不能复用按 ichi 分的桶。
//但按 dms 分桶本身是平凡的：每个音符都缓存着自己的 dms，直接 floor(dms/桶宽) 归类即可，
//不需要"从 ichi 窗口反推 dms 窗口"，也不需要每帧重算 dms（重算 dms 才需要整张 SC 表，
//那是载入/编辑时一次性完成、结果存在 note.dms 上的）。
#macro DMS_BUCKET_MS 1000

/// @description 按 dms（变速后时间轴毫秒）重建桶表，供 SCMODE 下每帧建档使用
/// @param _bins 桶表（maker.note_dms_bins）
/// @param _list 音符数组（maker.note_list）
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

/// @description 重算所有音符的时间缓存（ms / dms）。
///              BPM 表或 SC 表一变，这两个缓存就和表不自洽了（变速预览的窗口、打击音判定、
///              NSC 定位都依赖它们），所以改完表必须整表重算一次。
///              调用方需要是 maker 作用域：current_ss_to_realtime / scr_SHINDO_to_DSHINDO
///              读的是调用者的 bpm_list / sc_list / OFFSET。
/// @param _list 音符数组（maker.note_list）
function note_refresh_cache(_list) {
    for (var i = 0; i < array_length(_list); i += 1) {
        var _n = _list[i];
        if (!is_struct(_n) || _n.nid < 0 || _n.kind < 1) continue;
        _n.ms  = (current_ss_to_realtime(_n.ichi) - OFFSET) * 1000;
        _n.dms = scr_SHINDO_to_DSHINDO(_n.ms + OFFSET*1000);
    }
}
