//maker init
show_detail=0;

viewy=1;

//音符数据库：一个结构体数组，替代原来的 11 个 obj_* 并行数组
//结构体定义与字段含义见 scripts/note_struct/note_struct.gml
note_list = array_create(NOTE_SLOTS);

current_ss=0;
current_sss=0;
current_wari=4;

current_id=0;
current_pos=0;
current_width=4;
current_kind=1;
current_up="1";
current_oya=0;

kind_max[3]=27
kind_max[2]=22
kind_max[1]=16
kind_max[0]=7
current_kindmax=0;

my=0;
jy=0;


onpu_text[0]="";
onpu_text[1]="Tap ( 1 / 18 )";
onpu_text[2]="ExTap ( 2 / 18 )";
onpu_text[3]="Hold ( Start ) ( 3 / 18 )";
onpu_text[4]="Hold ( End ) ( 4 / 18 )";
onpu_text[5]="Slide ( Start ) ( 5 / 18 )";
onpu_text[6]="Slide ( Center ) ( 6 / 18 )";
onpu_text[7]="Slide ( End ) ( 7 / 18 )";
onpu_text[8]="AirAction ( 8 / 18 )";
onpu_text[9]="Flick ( < - > ) ( 9 / 18 )";
onpu_text[10]="BOOM ( 10 / 18 )";
onpu_text[11]="Hold ( Center ) ( 11 / 18 )";
onpu_text[12]="AirAction ( Center ) ( 12 / 18 )";
onpu_text[13]="Flick ( < - ) ( 13 / 18 )";
onpu_text[14]="Flick ( - > ) ( 14 / 18 )";
onpu_text[15]="Flick ( ^^ ) ( 15 / 18 )";
onpu_text[16]="Flick ( vv ) ( 16 / 18 )";
onpu_text[17]="BOOM ( Center ) ( 17 / 18 )";
onpu_text[18]="BOOM ( End ) ( 18 / 18 )";
onpu_text[19]="HPass ( Center ) ( 19 / 22 )";
onpu_text[20]="HPass ( End ) ( 20 / 22 )";
onpu_text[21]="LPass ( Center ) ( 21 / 22 )";
onpu_text[22]="LPass ( End ) ( 22 / 22 )";
onpu_text[23]="Mover ( Center ) ( 23 / 24 )";
onpu_text[24]="Mover ( End ) ( 24 / 24 )";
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
//onpu_stamp: addr -> 打戳值，用来判断"这个音符本帧是否已经有实例"，避免重复建档
onpu_stamp=array_create(NOTE_SLOTS,-1);
//递增帧号：让上一帧的戳自动失效，不必每帧清空 onpu_stamp
onpu_frame=0;
//Ctrl+拖拽中的音符（存结构体引用当身份；onpu/Mouse_4 设置，Mouse_56 与 Step_0 清除）
drag_note=undefined;

//onpu 建档/回收区间缓存，由 onpu_update_view_range() 维护。
onpu_vmin=0;
onpu_vmax=0;
onpu_update_view_range();


drag_apply = method(self, function(_n) {
    _n.ichi = current_ichi;
    _n.pos  = current_pos;
    var _ms;
    _ms = (current_ss_to_realtime(_n.ichi) - OFFSET) * 1000;
    _n.ms  = _ms;
    _n.dms = scr_SHINDO_to_DSHINDO(_ms + OFFSET*1000);
});

f_s=0;
f_e=0;
t_s=0;
t_e=0;
str_input="1";
sc_id_seq=0;
sc_copy_dest=0;

autosave=0;
AUTOSAVE=0;
SOUND=1;

kind_light=0;
mouse_light=0;

DIF_CNT=0;
ONPU_CNT=0;
alarm[0]=60;

EFFECT_NUM=0;
EFFECT[32]=0;

if(global.readflag)
{
    yomikomi();
}

if(array_length(bpm_list)<=0) array_push(bpm_list,new BPM(0,180,0));
if(array_length(sc_list)<=0) array_push(sc_list,new SC(0,1,0));

beat_to_realtime();

ini_open("quickstart.ini");
//background_hspeed[0]=ini_read_real("b","h",1);
//background_vspeed[0]=ini_read_real("b","v",1);
ini_write_real("HARDSAVE","HARDSAVE",global.HARD);
ini_close();

//other
freeze=false
troom_caption="not not DR-MAKER ver.idk < "+global.projectname+"."+string(global.HARD)+".txt >";
window_set_caption(troom_caption)

//noteinfo
now_info=-1;