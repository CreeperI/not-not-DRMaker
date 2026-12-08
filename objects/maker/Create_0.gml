//maker init
show_detail=0;

undo_init();
chart_dirty=false;

viewy=1;

specialcolor=$FF9922;
specialcolor2=$993300;
specialcolor3=$331100;

note_list = [];

current_ss=0;
current_sss=0;
current_wari=4;
// 横向网格细分：0~16 轨道等分成 pos_grid 格（Z 减、C 加）
pos_grid=16;

next_nid=0;
current_pos=0;
current_ichi=0
current_width=4;
current_kind=1;
current_up="1";
current_oya=0;
current_oya_ref=undefined;

kind_max[3]=27
kind_max[2]=22
kind_max[1]=16
kind_max[0]=7
current_kindmax=0;

my=0;
jy=0;


onpu_text[0]="";
onpu_text[1]="Tap";
onpu_text[2]="ExTap";
onpu_text[3]="Hold ( Start )";
onpu_text[4]="Hold ( End )";
onpu_text[5]="Slide ( Start )";
onpu_text[6]="Slide ( Center )";
onpu_text[7]="Slide ( End )";
onpu_text[8]="Fake";
onpu_text[9]="Flick ( < - > )";
onpu_text[10]="BOOM";
onpu_text[11]="Hold ( Center )";
onpu_text[12]="Fake ( Center )";
onpu_text[13]="Flick ( < - )";
onpu_text[14]="Flick ( - > )";
onpu_text[15]="Flick ( ^^ )";
onpu_text[16]="Flick ( vv )";
onpu_text[17]="BOOM ( Center )";
onpu_text[18]="BOOM ( End )";
onpu_text[19]="HPass ( Center )";
onpu_text[20]="HPass ( End )";
onpu_text[21]="LPass ( Center )";
onpu_text[22]="LPass ( End )";
onpu_text[23]="Mover ( Center )";
onpu_text[24]="Mover ( End )";
onpu_text[25]="2 Note";
onpu_text[26]="3 Note";
onpu_text[27]="4 Note";

OFFSET=0;
bpm_list=[]; 
sc_list=[];
BEAT=1;
PLAYSPEED=1;

bpm_dirty=true;
sc_dirty=true;

dBPM=0;
dSC=0;
maxDisplay=25

musicAsset=audio_create_stream(global.SONG_PATH+global.projectname+".ogg");
musicID=undefined;
play=0;
SHINDO=0;
DSHINDO=0;
SCMODE=0;

onpu_frame=0;
drag_note=undefined;
drag_mode=0;
drag_origin=undefined;

onpu_vmin=0;
onpu_vmax=0;
onpu_scan_vmax=0;
onpu_update_view_range();


note_bins={};
note_dms_bins={};

// 为进入视窗的音符创建 onpu 实例
onpu_sync = method(self, function(_n, _cur_ms) {
    if(!is_struct(_n) || _n.nid < 0 || _n.kind < 1 || _n.stamp == onpu_frame) return;
    var _visible;
    if(SCMODE && nsc_usable(_n))
    {
        _visible = onpu_nsc_alive(_n, _cur_ms, note_screen_y(_n)) || note_quad_in_band(_n);
    }
    else
    {
        var _chk;
        if(!SCMODE) _chk = _n.ichi; else _chk = _n.dms;
        _visible = (_chk >= onpu_vmin && _chk <= onpu_vmax);
        if(!_visible && _chk <= onpu_scan_vmax) _visible = note_quad_in_band(_n);
    }
    if(!_visible) return;
    var _i;
    _i = instance_create_depth(0, 0,-1,onpu);
    with(_i)
    {
        noteStruct = _n;
        onpu_refresh_self(_cur_ms);
    }
    _n.stamp = onpu_frame;
});

// 框选：sel 以 nid 为键记录选中的音符，属于编辑器状态，不写回 note 数据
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

    var _x1 = _n.pos*25;
    var _x2 = _x1 + _n.width*25;
    var _x3 = _p.pos*25;
    var _x4 = _x3 + _p.width*25;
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

// 记录拖拽起点。纵向用 current_sss 以对齐当前屏幕位置；非编辑模式下只允许整条移动。
// 编辑模式下按住 Ctrl 才整组平移，按下的音符不在框选内时只平移它自己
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
    _d    = round((mouse_x - _o.grab_x)/(25*_cell))*_cell;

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

f_s=0;
f_e=0;
t_s=0;
t_e=0;
str_input="1";
sc_id_seq=0;
sc_copy_dest=0;
last_lua_panel_script="";

AUTOSAVE=0;
SOUND=1;

kind_light=0;
mouse_light=0;

DIF_CNT=0;
ONPU_CNT=0;
alarm[0]=1;
alarm[2]=1;

EFFECT_NUM=0;
EFFECT[32]=0;

if(global.readflag)
{
    yomikomi();
}

if(array_length(bpm_list)<=0) array_push(bpm_list,new BPM(0,180,0));
if(array_length(sc_list)<=0) array_push(sc_list,new SC(0,1,0));

beat_to_realtime();

ini_open(global.QUICK_START_PATH);
ini_write_real("HARDSAVE","HARDSAVE",global.HARD);
ini_close();

//other
BG=layer_background_get_id("Compatibility_Background_0_bg_select");
defaultvmat=[]
array_copy(defaultvmat,0,camera_get_view_mat(view_camera[0]),0,16)
cur_xport=0;
dis_xport=0;
tween_xport=undefined;
view_updated=true;
update_view = function(){
	if (tween_xport != undefined)
		easyTween.stopTween(tween_xport);
	tween_xport=easyTween.createTween(self,"dis_xport",dis_xport,cur_xport,0.3,easeOutExpo);
}

freeze=false
troom_caption=$"not not DRmaker v{global.MAKER_VERSION} < {global.projectname}.{global.HARD} >";
window_set_caption(troom_caption)

//noteinfo
now_info=-1;

SAVE_DURATION=10
SONGS_SAVE=global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt";
BACKUP_SAVE=global.BACKUP_PATH+global.projectname+"."+string(global.HARD)+".txt";
edit_mode=false;

instance_create_depth(0,0,depth,funcBtnsMenu)
instance_create_depth(0,0,-2,obj_marquee)
instance_create_depth(0,0,-3,obj_picker)