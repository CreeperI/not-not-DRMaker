//本房间负责初始化的全局变量（GMS2 用 global. 前缀，不需要 globalvar 声明）：
//READHARD / HARD / HARDSAVE / LRC / LRCFLAG / FONT / FONT_M / FONT_L / CHUNITHM / DRBREAD
var _init = lua_init();
if (!_init) {
    show_debug_message("Apollo init failed: " + string(lua_init_error));
}
keyboard_virtual_hide()
var path_prefix=program_directory
if (1) { path_prefix = "D:/rg/not not DRMaker v1.1/"}
global.AUTOSAVE_PATH=path_prefix+"AUTOSAVE/";
global.SONG_PATH=path_prefix+"SONGS/";
global.BACKUP_PATH=path_prefix+"BACKUP/";
global.QUICK_START_PATH=path_prefix+"quick_start.ini";
global.EXTERNAL_TOOLS_PATH=path_prefix+"EXTERNAL TOOLS/";
if (!directory_exists(global.BACKUP_PATH)){
    directory_create(global.BACKUP_PATH)
}
if (!directory_exists(global.SONG_PATH)){
    directory_create(global.SONG_PATH)
}
if (!directory_exists(global.AUTOSAVE_PATH)){
    directory_create(global.AUTOSAVE_PATH)
}


global.READHARD=0;
global.HARD=0;
global.LRC=0;
global.LRCFLAG=1;
global.CHUNITHM=0;
global.DRBREAD=0;
global.ui_modal=undefined;
instance_create_depth(0,0,0,lua_script_core);
draw_set_font(fnt_ori);

//字体：用 GMS2 原生 font_add 取代已停更的 FoxWriting（fw_*）GM8 DLL 扩展。
//原代码为：fw_add_font_from_file("font.ttf",10,0,0,0) / (…,10,0,0,0) / (…,48,1,1,0)
//字号、字体名与字模范围都在 scripts/font_setup/font_setup.gml 顶部配置。
global.FONT   = fnt_ori;
global.FONT_M = fnt_ori;  //原代码里 FONT 与 FONT_M 参数完全相同，共用一个字体即可
global.FONT_L = fnt_ori;

ini_open(global.QUICK_START_PATH);
global.HARDSAVE=ini_read_real("HARDSAVE","HARDSAVE",0);
ini_close();

if(file_exists(path_prefix+"background.png"))
{
	sprite_replace(bg_select, path_prefix+"background.png", 1, 0, 1, 0, 0);
}

room_goto_next();
gpu_set_tex_filter(false)