event_inherited();

panel_w = 1200;
panel_h = 720;
panel_x = (room_width-panel_w)*0.5;
panel_y = (room_height-panel_h)*0.5;
title = "Lua Script";

var _old_font = draw_get_font();
draw_set_font(fnt_consolas);
char_w = string_width("MMMMMMMMMM")/10;
line_h = string_height("Ag");
draw_set_font(_old_font);

gutter_w = 46;
edit_x = panel_x+20;
edit_y = panel_y+50;
edit_w = panel_w-40;
edit_h = 520;
text_x = edit_x+gutter_w+6;
max_cols = max(8, floor((edit_x+edit_w-10-text_x)/char_w));
visible_lines = max(1, floor((edit_h-10)/line_h));
output_x = edit_x;
output_y = edit_y+edit_h+14;
output_max = 4;

btn_h = 34;
btn_y = panel_y+panel_h-46;
buttons = [
	{label:"Run",   action:"run",   x:panel_x+panel_w-352, y:btn_y, w:104, hover:false},
	{label:"Clear", action:"clear", x:panel_x+panel_w-236, y:btn_y, w:104, hover:false},
	{label:"Close", action:"close", x:panel_x+panel_w-120, y:btn_y, w:104, hover:false},
];

output_lines = [];
output_ok = true;
mouse_guard = mouse_check_button(mb_left);
keyboard_string = "";

edit = new TextEdit(true);
edit.char_w = char_w;

save_addr=undefined;

set_save_addr= function (addr=undefined){
    save_addr=addr;
}

set_text = function(_t) {
	edit.set_text(_t);
}

clear_all = function() {
	edit.clear();
	output_lines = [];
	output_ok = true;
}

save_script = function(){
    var ref=save_addr[0];
    var refIdx=save_addr[1];
    if (is_array(ref)){
        ref[refIdx]=edit.get_text();
    }
    if(is_struct(ref)){
        struct_set(ref,refIdx,edit.get_text());
    }
    if(instance_exists(ref)){
        variable_instance_set(ref,refIdx,edit.get_text());
    }
}

save_and_close=function(){
    save_script();
    close();
}


output_add = function(_line, _ok) {
	array_push(output_lines, _line);
	while (array_length(output_lines) > output_max) array_delete(output_lines, 0, 1);
	output_ok = _ok;
}

run_script = function() {
	var _code = edit.get_text();
	output_lines = [];
	if (string_length(_code) == 0) {
		output_add("nothing to run", false);
		return;
	}
	var _core = variable_global_exists("lua_scripts") ? global.lua_scripts : noone;
	if (!instance_exists(_core) || !variable_instance_exists(_core, "compile")) {
		show_debug_message("[lua] core missing or not initialized (id " + string(_core) + "), recreating");
		_core = instance_create_depth(0, 0, 0, lua_script_core);
		global.lua_scripts = _core;
		if (!variable_instance_exists(_core, "compile")) {
			output_add("core init failed, see console", false);
			return;
		}
	}
	var _name = "scratch";
	if (string_pos("api.register", _code) > 0) {
		var _compiled = _core.compile(_name, _code);
		if (!_compiled.ok) {
			var _err = string_split(_compiled.err, "\n");
			for (var _i = 0; _i < min(output_max, array_length(_err)); _i += 1) output_add(_err[_i], false);
			return;
		}
		var _actions = _core.actions(_name);
		if (array_length(_actions) == 0) {
			output_add("no actions registered", false);
			return;
		}
		for (var _j = 0; _j < array_length(_actions); _j += 1) {
			var _action = _actions[_j];
			var _result = _core.run(_name, _action.aid, script_ui_ctx());
			if (_result.ok) {
				output_add("[" + _action.aid + "] " + _result.result, true);
			} else {
				output_add("[" + _action.aid + "] " + _result.err, false);
			}
		}
		return;
	}
	var _scratch = _core.eval(_code, script_ui_ctx());
	if (_scratch.ok) {
		output_add("ok: " + string(_scratch.result), true);
	} else {
		var _lines = string_split(_scratch.err, "\n");
		for (var _k = 0; _k < min(output_max, array_length(_lines)); _k += 1) output_add(_lines[_k], false);
	}
}
