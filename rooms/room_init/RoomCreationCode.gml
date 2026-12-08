global.MAKER_VERSION="1.2.1"
global.text_base_ao = 6;
global.text_y_shift = 0;
instance_create_depth(0, 0, -100000, obj_log);
var _init = lua_init();
if (!_init) {
    show_debug_message("Apollo init failed: " + string(lua_init_error));
}
keyboard_virtual_hide()
var path_prefix=(GM_build_type == "exe")? program_directory : working_directory;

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
global.ui_cancel = {};
instance_create_depth(0,0,0,lua_script_core);
draw_set_font(fnt_noto);

global.FONT   = fnt_noto;
global.FONT_M = global.FONT;
var _fi = font_get_info(global.FONT);
if (is_struct(_fi) && variable_struct_exists(_fi, "ascenderOffset")) {
    global.text_y_shift = _fi.ascenderOffset - global.text_base_ao;
}

ini_open(global.QUICK_START_PATH);
global.HARDSAVE=ini_read_real("HARDSAVE","HARDSAVE",0);
ini_close();

if(file_exists(path_prefix+"background.png"))
{
	sprite_replace(bg_select, path_prefix+"background.png", 1, 0, 1, 0, 0);
}

room_goto_next();
gpu_set_tex_filter(false)