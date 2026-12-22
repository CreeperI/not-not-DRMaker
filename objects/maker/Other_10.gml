//框选初始化
sel = {};
clipboard = [];
range_from = undefined;

sel_clear = method(self, function() {
    sel = {};
});

sel_has = method(self, function(_n) {
    if(!is_struct(_n) || _n.nid < 0) return false;
    return sel[$ string(_n.nid)] == true;
});

sel_notes = method(self, function() {
    var _out = [];
    for(var i = 0; i < array_length(note_list); i += 1)
    {
        var _n = note_list[i];
        if(!is_struct(_n) || _n.nid < 0 || _n.kind < 1) continue;
        if(sel[$ string(_n.nid)] == true) array_push(_out, _n);
    }
    return _out;
});

// 单个 onpu 是否与屏幕矩形相交；条身按上下两个端点的梯形处理
sel_onpu_hit = method(self, function(_o, _rx0, _ry0, _rx1, _ry1) {
    var _n = _o.noteStruct;
    if(!is_struct(_n) || _n.nid < 0) return false;

    if(_o.x <= _rx1 && _o.x + _o.sprite_width >= _rx0
    && _o.y - _o.sprite_height*0.5 <= _ry1 && _o.y + _o.sprite_height*0.5 >= _ry0) return true;

    if(!tail(_n.kind)) return false;
    var _p = _n.oya_ref;
    if(!is_struct(_p) || _p.nid < 0 || _p.kind < 1) return false;

    var _y1 = note_screen_y_plain(_n);
    var _y2 = note_screen_y_plain(_p);
    if(_y1 == _y2) return false;

    var _ya = max(min(_y1,_y2), _ry0);
    var _yb = min(max(_y1,_y2), _ry1);
    if(_ya > _yb) return false;

    var _x1 = track_pos_to_x(_n.pos);
    var _x2 = _x1 + track_width_to_px(_n.width);
    var _x3 = track_pos_to_x(_p.pos);
    var _x4 = _x3 + track_width_to_px(_p.width);
    var _ta = (_ya - _y1)/(_y2 - _y1);
    var _tb = (_yb - _y1)/(_y2 - _y1);
    return (min(lerp(_x1,_x3,_ta), lerp(_x1,_x3,_tb)) <= _rx1
         && max(lerp(_x2,_x4,_ta), lerp(_x2,_x4,_tb)) >= _rx0);
});

// 把屏幕矩形内的音符追加进选中集合（只加不减），返回当前选中的音符数
sel_box_set = method(self, function(_x0, _y0, _x1, _y1) {
    var _rx0 = min(_x0,_x1);
    var _rx1 = max(_x0,_x1);
    var _ry0 = min(_y0,_y1);
    var _ry1 = max(_y0,_y1);
    with(onpu)
    {
        if(is_struct(noteStruct) && noteStruct.nid >= 0
        && maker.sel_onpu_hit(id, _rx0, _ry0, _rx1, _ry1))
            maker.sel[$ string(noteStruct.nid)] = true;
    }
    return variable_struct_names_count(sel);
});

// 选中 ichi 落在 [_a, _b) 的音符（端点自动交换），替换当前选择
sel_range_set = method(self, function(_a, _b) {
    var _lo,_hi,_n;
    _lo = min(_a,_b);
    _hi = max(_a,_b);
    sel = {};
    for(var i = 0; i < array_length(note_list); i += 1)
    {
        _n = note_list[i];
        if(!is_struct(_n) || _n.nid < 0 || _n.kind < 1) continue;
        if(_n.ichi < _lo || _n.ichi >= _hi) continue;
        sel[$ string(_n.nid)] = true;
    }
    return variable_struct_names_count(sel);
});

// 删除选中的音符，返回删除数量
sel_delete = method(self, function(_label="") {
    var _list,_len,_i;
    if(!is_string(_label) || _label == "") _label = "Delete notes";
    _list = sel_notes();
    _len = array_length(_list);
    if(_len <= 0) return 0;
    undo_begin(_label);
    for(_i = 0; _i < _len; _i += 1) note_kill(_list[_i]);
    chart_refresh(false);
    return _len;
});

// 把选中的音符存成剪贴板快照，返回复制的数量
sel_copy = method(self, function() {
    var _list,_len,_i,_n;
    _list = sel_notes();
    _len = array_length(_list);
    if(_len <= 0) return 0;
    clipboard = [];
    for(_i = 0; _i < _len; _i += 1)
    {
        _n = _list[_i];
        array_push(clipboard, {
            kind  : _n.kind,
            ichi  : _n.ichi,
            pos   : _n.pos,
            width : _n.width,
            up    : _n.up,
            dndir : _n.dndir,
            oya   : tail(_n.kind) ? _n.oya : 0,
            src   : _n.nid
        });
    }
    return _len;
});

// 剪切选中的音符，返回剪切的数量
sel_cut = method(self, function() {
    var _len;
    _len = sel_copy();
    if(_len <= 0) return 0;
    sel_delete("Cut notes");
    return _len;
});

// 把剪贴板贴到 current_ss（横向不动），粘出的音符成为新的选择
sel_paste = method(self, function() {
    var _len,_i,_it,_n,_p,_min,_delta,_ichi,_ms,_by_src,_fresh;
    _len = array_length(clipboard);
    if(_len <= 0) return 0;

    _min = clipboard[0].ichi;
    for(_i = 1; _i < _len; _i += 1) _min = min(_min, clipboard[_i].ichi);
    _delta = current_ss - _min;

    undo_begin("Paste notes");
    _by_src = {};
    _fresh = [];
    for(_i = 0; _i < _len; _i += 1)
    {
        _it = clipboard[_i];
        _ichi = _it.ichi + _delta;
        _ms = (current_ss_to_realtime(_ichi) - OFFSET) * 1000;
        _n = new note(next_nid, _it.kind, _ichi, _it.pos, _it.width, _it.up, 0, _ms,
            scr_SHINDO_to_DSHINDO(_ms+OFFSET*1000), _it.dndir, 0, nsc_parser(_it.up));
        array_push(note_list, _n);
        note_bin_add(note_bins, _n);
        undo_touch_new(_n);
        _by_src[$ string(_it.src)] = _n;
        array_push(_fresh, _n);
        next_nid += 1;
    }

    // oya 只对长条尾部有效：父音符在剪贴板里就指向新副本，否则挂到还存在的原父音符
    for(_i = 0; _i < _len; _i += 1)
    {
        _it = clipboard[_i];
        _n  = _fresh[_i];
        if(!tail(_n.kind)) continue;
        _p = undefined;
        if(_it.oya > 0)
        {
            _p = _by_src[$ string(_it.oya)];
            if(!is_struct(_p)) _p = note_by_nid(note_list, _it.oya);
        }
        _n.oya = is_struct(_p) ? _p.nid : 0;
        _n.oya_ref = _p;
    }

    sel = {};
    for(_i = 0; _i < _len; _i += 1) sel[$ string(_fresh[_i].nid)] = true;
    return _len;
});



// 按当前网格增减宽度（_dir = +1 / -1），到达上下限时返回 false
width_step = method(self, function(_dir) {
    var _cell,_n,_before;
    _cell = 16/pos_grid;
    _n = round(current_width/_cell);
    _before = _n;
    _n = clamp(_n+_dir, 1, pos_grid);
    current_width = _n*_cell;
    return (_n != _before);
});

// 解析 copy sc 的下标序列，支持 "2,3,4" 或 "start~end[~step]"
sc_seq_parse = method(self, function(_seq) {
    var _out,_parts,_from,_to,_step,_last,_i;
    _out=[];
    _last=array_length(sc_list)-1;

    if(string_pos(",",_seq)>0)
    {
        _parts=string_split(_seq,",");
        for(_i=0;_i<array_length(_parts);_i+=1) array_push(_out,real(_parts[_i]));
        return _out;
    }

    if(string_pos("~",_seq)==0) return _out;

    _parts=string_split(_seq,"~");
    if(array_length(_parts)>3) return _out;

    _from=(_parts[0]=="") ? 0 : real(_parts[0]);
    _to  =(array_length(_parts)<2 || _parts[1]=="") ? _last : real(_parts[1]);
    _step=(array_length(_parts)<3 || _parts[2]=="") ? 1 : real(_parts[2]);
    if(_step==0) _step=1;

    for(_i=_from; (_step>0) ? (_i<=_to) : (_i>=_to); _i+=_step) array_push(_out,_i);
    return _out;
});