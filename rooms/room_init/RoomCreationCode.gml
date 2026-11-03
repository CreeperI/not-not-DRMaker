//本房间负责初始化的全局变量（GMS2 用 global. 前缀，不需要 globalvar 声明）：
//READHARD / HARD / HARDSAVE / LRC / LRCFLAG / FONT / FONT_M / FONT_L / CHUNITHM / DRBREAD
show_debug_message(working_directory)
global.SANDBOX=false
var path_prefix="./"
if (global.SANDBOX) path_prefix=working_directory;
global.SONG_PATH=path_prefix+"SONGS/";
global.BACKUP_PATH=path_prefix+"BACKUP/";

global.READHARD=0;
global.HARD=0;
global.LRC=0;
global.LRCFLAG=1;
global.CHUNITHM=0;
global.DRBREAD=0;
draw_set_font(fnt_ori);

//字体：用 GMS2 原生 font_add 取代已停更的 FoxWriting（fw_*）GM8 DLL 扩展。
//原代码为：fw_add_font_from_file("font.ttf",10,0,0,0) / (…,10,0,0,0) / (…,48,1,1,0)
//字号、字体名与字模范围都在 scripts/font_setup/font_setup.gml 顶部配置。
global.FONT   = fnt_ori;
global.FONT_M = fnt_ori;  //原代码里 FONT 与 FONT_M 参数完全相同，共用一个字体即可
global.FONT_L = fnt_ori;

ini_open("quickstart.ini");
global.HARDSAVE=ini_read_real("HARDSAVE","HARDSAVE",0);
ini_close();

if(file_exists(path_prefix+"background.png"))
{
    background_replace(bg_select,path_prefix+"background.png",0,1);
}

room_goto_next();
gpu_set_tex_filter(false)