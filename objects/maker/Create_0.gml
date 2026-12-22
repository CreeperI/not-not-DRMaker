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
track_x=0;
track_w=400;
track_unit=25;
track_drag=0;
track_grab=0;
track_hover=0;
track_set=function(_x,_w){
    track_x=_x;
    track_w=max(_w,TRACK_MIN_W);
    track_unit=track_w/16;
}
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
event_user(0)

//note拖动初始化
event_user(1)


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

in_track=function(){
    return mouse_x>=track_x && mouse_x<=track_x+track_w;
}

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