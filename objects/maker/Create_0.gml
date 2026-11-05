//maker init
global.on_other_operate=false;
show_detail=0;

viewy=1;

specialcolor=$FF9922;
specialcolor2=$993300;
specialcolor3=$331100;

//音符数据库：一个结构体数组，替代原来的 11 个 obj_* 并行数组
//结构体定义与字段含义见 scripts/note_struct/note_struct.gml
note_list = [];

current_ss=0;
current_sss=0;
current_wari=4;
//横向吸附网格：整个 0~16 轨道区域等分成几格（Z 键减、C 键加）。16 = 每轨一格
pos_grid=16;

next_nid=0;
current_pos=0;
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

// ===== 常驻 onpu 实例的同步状态 =====
//（建档见 maker/Step_1.gml；位置刷新、拖拽落盘与回收见 maker/Step_2.gml）
//递增帧号：打在音符自身的 stamp 上，让上一帧的戳自动失效，不必每帧清空
onpu_frame=0;
drag_note=undefined;
drag_mode=0;
drag_origin=undefined;

//onpu 建档/回收区间缓存，由 onpu_update_view_range() 维护。
onpu_vmin=0;
onpu_vmax=0;
onpu_scan_vmax=0;
onpu_update_view_range();


note_bins={};
note_dms_bins={};

//给一个音符补上本帧的常驻实例。由 Begin Step 对视窗内的音符逐个调用。
onpu_sync = method(self, function(_n, _cur_ms) {
    if(!is_struct(_n) || _n.nid < 0 || _n.kind < 1 || _n.stamp == onpu_frame) return;
    var _visible;
    if(SCMODE && nsc_usable(_n))
    {
        //条头按 NSC 轴判活；条身走 SC 轴，可能还跨在可视带上，两边判据都要算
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
    _i = instance_create(0, 0, onpu);
    with(_i)
    {
        noteStruct = _n;
        onpu_refresh_self(_cur_ms);
    }
    _n.stamp = onpu_frame;
});

//记录拖拽起点：音符当时的位置/宽度 + 光标当时的（未吸附）位置 + 抓的是哪一块（drag_mode）。
//纵向用 current_sss 而不是 current_ss —— note_screen_y 就是按 current_sss 定位的，
//这样按下时光标与音符的相对关系不带缓动残差。
//边缘调 pos / 宽度只在编辑模式生效，非编辑模式的 Ctrl+拖永远当整条移动。
drag_begin = method(self, function(_n) {
    var _mode;
    _mode = edit_mode ? drag_mode : 0;
    drag_origin = {
        ref      : _n,
        mode     : _mode,
        ichi     : _n.ichi,
        pos      : _n.pos,
        width    : _n.width,
        grab_ichi: current_sss + my,
        grab_x   : mouse_x
    };
});

//拖拽落盘：把光标相对起点的位移按吸附网格取整后加回起点。
//取整的是位移而不是最终位置，所以按下瞬间不会跳，音符原有的对齐关系也不会被改掉。
//drag_origin.mode 决定拖的是整条音符（中间）、左边缘还是右边缘（另一端固定）。
drag_apply = method(self, function(_n) {
    if(!is_struct(drag_origin) || drag_origin.ref != _n) drag_begin(_n);

    var _o,_cell,_d,_ms;
    _o = drag_origin;

    //横向吸附网格：整区 16 轨道等分成 pos_grid 格，按住 Shift 走 1/16 轨道的细网格
    _cell = keyboard_check(vk_shift) ? 16/256 : 16/pos_grid;
    _d    = round((mouse_x - _o.grab_x)/(25*_cell))*_cell;

    if(_o.mode < 0)
    {
        //左边缘：右边缘固定，pos 与 width 反向变；宽度不为负（左边界不越过右边界）
        _d = min(_d, _o.width);
        _n.pos   = _o.pos + _d;
        _n.width = _o.width - _d;
    }
    else if(_o.mode > 0)
    {
        //右边缘：左边缘固定，只改宽度；宽度不为负（右边界不越过左边界）
        _n.width = max(_o.width + _d, 0);
    }
    else
    {
        //整条移动：纵向像素位移 ÷ 一拍的高度，按 1/current_wari 吸附
        var _ci;
        _ci = 1/current_wari;
        _n.ichi = _o.ichi + round(((current_sss + my) - _o.grab_ichi)/_ci)*_ci;
        _n.pos  = _o.pos + _d;
    }

    _ms = (current_ss_to_realtime(_n.ichi) - OFFSET) * 1000;
    _n.ms  = _ms;
    _n.dms = scr_SHINDO_to_DSHINDO(_ms + OFFSET*1000);
    note_bin_move(note_bins, _n);
});

//按当前吸附网格把宽度走一格：先吸附到最接近当前宽度的格点，再走一格。
//这样 pos_grid 变了以后，宽度也不会带着旧网格的偏差一直累加下去。
//_dir = +1 变宽 / -1 变窄；到达上下限时返回 false（给按钮做提示用）。
width_step = method(self, function(_dir) {
    var _cell,_n,_before;
    _cell = 16/pos_grid;
    _n = round(current_width/_cell);
    _before = _n;
    _n = clamp(_n+_dir, 1, pos_grid);
    current_width = _n*_cell;
    return (_n != _before);
});

//把 copy sc 输入框里的序列解析成"要复制的 SC 下标"数组，格式不合法时返回空数组：
//  "2,3,4,5"   逐个指定
//  "2~7"       start~end
//  "2~8~2"     start~end~step（step 为负表示倒着取）
//  "~8" / "2~" 缺的一端补成 0 / 最后一个
//  "2~8~"      空 step 按 1 处理（旧实现这里会 step=0 死循环）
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

AUTOSAVE=0;
SOUND=1;

kind_light=0;
mouse_light=0;

DIF_CNT=0;
ONPU_CNT=0;
//难度 / 音符数统计（见 Alarm_2）：进编辑器后先算一次，之后由它自己续期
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
freeze=false
troom_caption="not not DR-MAKER ver.1.1 < "+global.projectname+"."+string(global.HARD)+".txt >";
window_set_caption(troom_caption)

//noteinfo
now_info=-1;

//chartIO：路径只在这里算一次，写盘实现在 scripts/kakidashi
SAVE_DURATION=10
SONGS_SAVE=global.SONG_PATH+global.projectname+"."+string(global.HARD)+".txt";
BACKUP_SAVE=global.BACKUP_PATH+global.projectname+"."+string(global.HARD)+".txt";
edit_mode=false;


//draw copy move delete change
//help,height:50,distance_between_block:x->100; y->50
var _row1=[950,585,1150,635];
var _num3=[950,635,1050,685];
var _row2=[950,635,1150,685];
var _str=[1050,535,1150,585];

//hover 时把按钮用到的输入格涂亮，_b.hl 里存着要画的矩形
btn_draw_hl=function(_b)
{
    if(is_array(_b.hl))
    {
        draw_set_color(specialcolor);
        draw_set_alpha(0.3);
        var _i,_r;
        for(_i=0;_i<array_length(_b.hl);_i+=1)
        {
            _r=_b.hl[_i];
            draw_rectangle(_r[0],_r[1],_r[2],_r[3],false);
        }
        draw_set_alpha(1);
    }
}

btn_click_copy=function()
{
    onpu_copy(f_s,f_e,t_s);
}
btn_click_move=function()
{
    onpu_move(f_s,f_e,t_s);
}
btn_click_delete=function()
{
    onpu_delete(f_s,f_e);
}
btn_click_mirror=function()
{
    onpu_mirror(f_s,f_e);
}
btn_click_x=function()
{
    onpu_x(f_s,f_e,t_s);
}
//t_s 是用户输入的 ID，用 note_by_nid 查找（下标不再等于 ID）
btn_click_width=function()
{
    var cn;
    cn=note_by_nid(note_list,t_s);
    if(is_struct(cn)) cn.width=t_e;
    show_message("Change "+string(t_s)+" width to "+string(t_e)+" .");
}
btn_click_pos=function()
{
    var cn;
    cn=note_by_nid(note_list,t_s);
    if(is_struct(cn)) cn.pos=t_e;
    show_message("Change "+string(t_s)+" pos to "+string(t_e)+" .");
}
btn_click_kind=function()
{
    var cn;
    cn=note_by_nid(note_list,t_s);
    if(is_struct(cn)) cn.kind=t_e;
    show_message("Change "+string(t_s)+" kind to "+string(t_e)+" .");
}
btn_click_cdel=function()
{
    var cn;
    cn=note_by_nid(note_list,t_s);
    if(is_struct(cn)) note_kill(cn);
    show_message("Delete "+string(t_s)+" .");
}
btn_click_par=function()
{
    var cn;
    cn=note_by_nid(note_list,t_s);
    if(is_struct(cn))
    {
        cn.oya=t_e;
        cn.oya_ref=note_by_nid(note_list,t_e);
    }
    show_message("Change "+string(t_s)+" parent to "+string(t_e)+" .");
}
btn_click_nsc=function()
{
    var cn;
    cn=note_by_nid(note_list,t_s);
    if(is_struct(cn))
    {
        cn.up=str_input;
        //up_arr 是 nsc_parser 出来的派生缓存（音符定位要用），改了 up 字符串就必须同步重算，
        //否则在编辑器里改完 NSC 要重新载入谱面才看得到效果
        cn.up_arr=nsc_parser(cn.up);
    }
    show_message("Change "+string(t_s)+" NSC to: "+@"
    "+str_input);
}
btn_click_dndir=function()
{
    var cn;
    cn=note_by_nid(note_list,t_s);
    if(is_struct(cn)) cn.dndir=str_input;
    show_message("Change "+string(t_s)+" Scroll Direction to: "+@"
    "+str_input);
}

//x, y, 宽, 文本, hover 高亮的输入格, 点击回调
var _btns=[
    [1000,700,50,"copy",   [_row1,_num3], btn_click_copy],
    [1100,700,50,"move",   [_row1,_num3], btn_click_move],
    [1200,700,50,"delete", [_row1],       btn_click_delete],
    [1200,600,50,"mirror", [_row1],       btn_click_mirror],
    [1200,650,50,"X",      [_row1,_num3], btn_click_x],
    [1300,600,50,"c_width",[_row2],       btn_click_width],
    [1300,650,50,"c_pos",  [_row2],       btn_click_pos],
    [1300,700,50,"c_kind", [_row2],       btn_click_kind],
    [1300,750,50,"c_del",  [_num3],       btn_click_cdel],
    [1200,750,50,"c_par",  [_row2],       btn_click_par],
    [1100,750,50,"c_nsc",  [_num3,_str],  btn_click_nsc],
    [1000,750,50,"c_dndir",[_num3,_str],  btn_click_dndir],
];
var _btn_depth=depth-1;
var _hl_cb=btn_draw_hl;
var _col=specialcolor;
for(var _i=0;_i<array_length(_btns);_i+=1)
{
    var _d=_btns[_i];
    var _b=instance_create_depth(_d[0],_d[1],_btn_depth,easy_button);
    with(_b)
    {
        w=_d[2];
        text=_d[3];
        hl=_d[4];
        margin=0;
        col=_col;
        on_hover=_hl_cb;
        on_click=_d[5];
    }
}

