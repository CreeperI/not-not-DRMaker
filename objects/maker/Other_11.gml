
// 记录拖拽起点。纵向用 current_sss 以对齐当前屏幕位置；非编辑模式下只允许整条移动。
// 编辑模式下按住 Ctrl 才整组平移，按下的音符不在框选内时只平移它自己
drag_note=undefined;
drag_mode=0;
drag_origin=undefined;


drag_begin = method(self, function(_n) {
    var _group,_list,_items,_i,_m;
    _group = edit_mode && keyboard_check(vk_control);

    undo_begin(_group ? "Move notes" : "Drag note");
    _items = [];

    if(_group)
    {
        if(sel_has(_n)) _list = sel_notes();
        else _list = [_n];
        for(_i = 0; _i < array_length(_list); _i += 1)
        {
            _m = _list[_i];
            if(!is_struct(_m) || _m.nid < 0) continue;
            undo_touch(_m);
            array_push(_items, {ref : _m, ichi : _m.ichi, pos : _m.pos});
        }
    }
    else
    {
        undo_touch(_n);
    }

    drag_origin = {
        ref      : _n,
        mode     : _group ? 0 : (edit_mode ? drag_mode : 0),
        group    : _group,
        items    : _items,
        ichi     : _n.ichi,
        pos      : _n.pos,
        width    : _n.width,
        grab_ichi: current_sss + my,
        grab_x   : mouse_x
    };
});

// 按光标相对起点的位移做网格吸附并写回音符（mode: <0 左边缘，>0 右边缘，0 整体移动）
drag_apply = method(self, function(_n) {
    if(!is_struct(drag_origin) || drag_origin.ref != _n) drag_begin(_n);

    var _o,_cell,_d,_ms,_i,_m,_it,_ci,_di;
    _o = drag_origin;

    _cell = keyboard_check(vk_shift) ? 16/256 : 16/pos_grid;
    _d    = round((mouse_x - _o.grab_x)/(track_unit*_cell))*_cell;

    if(_o.group)
    {
        _ci = 1/current_wari;
        _di = round(((current_sss + my) - _o.grab_ichi)/_ci)*_ci;
        for(_i = 0; _i < array_length(_o.items); _i += 1)
        {
            _it = _o.items[_i];
            _m  = _it.ref;
            if(!is_struct(_m) || _m.nid < 0) continue;
            _m.ichi = _it.ichi + _di;
            _m.pos  = _it.pos + _d;
            _ms = (current_ss_to_realtime(_m.ichi) - OFFSET) * 1000;
            _m.ms  = _ms;
            _m.dms = scr_SHINDO_to_DSHINDO(_ms + OFFSET*1000);
            note_bin_move(note_bins, _m);
        }
        return;
    }

    if(_o.mode < 0)
    {
        _d = min(_d, _o.width);
        _n.pos   = _o.pos + _d;
        _n.width = _o.width - _d;
    }
    else if(_o.mode > 0)
    {
        _n.width = max(_o.width + _d, 0);
    }
    else
    {
        _ci = 1/current_wari;
        _n.ichi = _o.ichi + round(((current_sss + my) - _o.grab_ichi)/_ci)*_ci;
        _n.pos  = _o.pos + _d;
    }

    _ms = (current_ss_to_realtime(_n.ichi) - OFFSET) * 1000;
    _n.ms  = _ms;
    _n.dms = scr_SHINDO_to_DSHINDO(_ms + OFFSET*1000);
    note_bin_move(note_bins, _n);
});