event_inherited();

panel_w = 1320;
panel_h = 780;
panel_x = (room_width-panel_w)*0.5;
panel_y = (room_height-panel_h)*0.5;
title = "Scripts";

list_x = panel_x+18;
list_y = panel_y+50;
list_w = 300;
list_h = 590;
row_h = 34;

main_x = list_x+list_w+22;
main_w = panel_x+panel_w-20-main_x;
ctrl_x = main_x+230;
ctrl_w = main_w-240;

act_y = list_y;
act_h = 32;
desc_y = list_y+80;

param_y = list_y+106;
param_h = 420;
param_row_h = 58;
visible_rows = max(1, floor(param_h/param_row_h));

status_y = param_y+param_h+8;
log_y = status_y+26;
log_lines = 5;

btn_h = 32;
btn_y = panel_y+panel_h-50;
btn_run = {x:panel_x+panel_w-410, y:btn_y, w:140, h:btn_h};
btn_refresh = {x:panel_x+panel_w-260, y:btn_y, w:120, h:btn_h};
btn_close = {x:panel_x+panel_w-130, y:btn_y, w:110, h:btn_h};

scripts = [];
cur_script = -1;
cur_action = -1;
fields = [];
action_rects = [];
status = "";
status_ok = true;
list_scroll = 0;
param_scroll = 0;
focus = -1;
dragging = -1;
open_enum = -1;
enum_first = 0;
picking = false;
pick_fi = -1;
mouse_guard = mouse_check_button(mb_left);
keyboard_string = "";

core = undefined;
if (variable_global_exists("lua_scripts")) core = global.lua_scripts;

core_ready = function() {
	if (is_undefined(core)) return false;
	if (!instance_exists(core)) return false;
	if (!variable_instance_exists(core, "compile")) return false;
	return core.lua_ready == true;
}

read_source = function(_path) {
	if (!file_exists(_path)) return "";
	var _bin = file_bin_open(_path, 0);
	if (_bin < 0) return "";
	var _size = file_bin_size(_bin);
	if (_size <= 0) {
		file_bin_close(_bin);
		return "";
	}
	var _buf = buffer_create(_size+1, buffer_grow, 1);
	for (var _i = 0; _i < _size; _i++) {
		var _byte = file_bin_read_byte(_bin);
		if (_byte < 0) break;
		buffer_write(_buf, buffer_u8, _byte);
	}
	file_bin_close(_bin);
	buffer_write(_buf, buffer_u8, 0);
	buffer_seek(_buf, buffer_seek_start, 0);
	var _src = buffer_read(_buf, buffer_text);
	buffer_delete(_buf);
	return _src;
}

set_status = function(_text, _ok) {
	status = string(_text);
	status_ok = _ok;
}

num_text = function(_v) {
	if (_v == floor(_v)) return string(floor(_v));
	var _t = string_format(_v, 0, 6);
	while (string_length(_t) > 0 && string_char_at(_t, string_length(_t)) == "0") {
		_t = string_copy(_t, 1, string_length(_t)-1);
	}
	if (string_length(_t) > 0 && string_char_at(_t, string_length(_t)) == ".") {
		_t = string_copy(_t, 1, string_length(_t)-1);
	}
	return _t;
}

range_snap = function(_f, _v) {
	var _lo = (_f.lo == "") ? 0 : real(_f.lo);
	var _hi = (_f.hi == "") ? _lo : real(_f.hi);
	var _st = (_f.step == "") ? 1 : real(_f.step);
	if (_st <= 0) _st = 1;
	var _n = floor((_v-_lo)/_st+0.5);
	return clamp(_lo+_n*_st, _lo, _hi);
}

text_is_number = function(_text) {
	_text = string_trim(_text);
	if (_text == "") return false;
	var _dot = false;
	var _digit = false;
	var _len = string_length(_text);
	for (var _i = 1; _i <= _len; _i++) {
		var _ch = string_char_at(_text, _i);
		if ((_ch == "+" || _ch == "-") && _i == 1) continue;
		if (_ch == "." && !_dot) {
			_dot = true;
			continue;
		}
		var _ord = ord(_ch);
		if (_ord < 48 || _ord > 57) return false;
		_digit = true;
	}
	return _digit && string_char_at(_text, _len) != ".";
}

text_to_num = function(_text, _fallback) {
	if (is_numeric(_text)) return _text;
	if (text_is_number(string(_text))) return real(string_trim(string(_text)));
	return _fallback;
}

field_y = function(_i) {
	return param_y+(_i-param_scroll)*param_row_h;
}

enum_box = function() {
	if (open_enum < 0 || open_enum >= array_length(fields)) return undefined;
	var _f = fields[open_enum];
	var _n = array_length(_f.values);
	if (_n == 0) return undefined;
	var _anchor = field_y(open_enum);
	if (_anchor+12 > param_y+param_h || _anchor+44 < param_y) return undefined;
	var _row = 24;
	var _top = panel_y+38;
	var _bottom = panel_y+panel_h-10;
	var _h = min(_n*_row+4, 320);
	var _y = _anchor+44;
	if (_y+_h > _bottom) {
		var _above = (_anchor+12)-_top;
		if (_above > _bottom-_y) _y = (_anchor+12)-min(_h, _above);
		else _y = _bottom-_h;
	}
	_y = max(_y, _top);
	var _rows = floor((min(_h, _bottom-_y)-4)/_row);
	if (_rows < 1) return undefined;
	enum_first = clamp(enum_first, 0, max(0, _n-_rows));
	return {x:ctrl_x, y:_y, w:300, h:_rows*_row+4, row:_row, rows:_rows, first:enum_first, count:_n};
}

rect_hit = function(_r) {
	return point_in_rectangle(ui_mouse_x(), mouse_y, _r.x, _r.y, _r.x+_r.w, _r.y+_r.h);
}

fit_text = function(_s, _w) {
	if (string_width(_s) <= _w) return _s;
	var _len = string_length(_s);
	while (_len > 1 && string_width(string_copy(_s, 1, _len)) > _w-14) _len -= 1;
	if (_len <= 1) return _s;
	return string_copy(_s, 1, _len)+"...";
}

slide_to = function(_f, _mx) {
	var _lo = (_f.lo == "") ? 0 : real(_f.lo);
	var _hi = (_f.hi == "") ? _lo : real(_f.hi);
	var _t = clamp((_mx-ctrl_x)/460, 0, 1);
	_f.num = range_snap(_f, _lo+_t*(_hi-_lo));
}

field_make = function(_p) {
	var _f = {
		key: _p.key,
		kind: _p.kind,
		label: _p.label,
		lo: _p.lo,
		hi: _p.hi,
		step: _p.step,
		te: undefined,
		on: false,
		num: 0,
		sel: 0,
		values: []
	};
	if (_f.kind == "enum") _f.values = string_split(_p.values, ",");
	var _s = scripts[cur_script];
	var _raw = core.get_param(_s.id, _s.actions[cur_action].aid, _p.key);
	if (_raw == undefined) _raw = _p.def;
	switch (_f.kind) {
		case "int":
		case "nid":
		case "number":
		case "beat":
			_f.te = new TextEdit(false);
			_f.te.set_text(string(_raw));
			break;
		case "range":
			_f.num = range_snap(_f, text_to_num(_raw, 0));
			break;
		case "bool":
			_f.on = (_raw == true || string(_raw) == "true" || string(_raw) == "1");
			break;
		case "enum":
			_f.sel = 0;
			for (var _i = 0; _i < array_length(_f.values); _i++) {
				if (_f.values[_i] == string(_raw)) {
					_f.sel = _i;
					break;
				}
			}
			break;
		default:
			_f.te = new TextEdit(false);
			_f.te.set_text(string(_raw));
	}
	return _f;
}

layout_actions = function() {
	action_rects = [];
	if (cur_script < 0) return;
	var _acts = scripts[cur_script].actions;
	var _old = draw_get_font();
	draw_set_font(global.FONT);
	var _x = main_x;
	var _y = act_y;
	for (var _i = 0; _i < array_length(_acts); _i++) {
		var _label = _acts[_i].label;
		if (_label == "") _label = _acts[_i].aid;
		var _w = string_width(_label)+26;
		if (_x > main_x && _x+_w > main_x+main_w) {
			_x = main_x;
			_y += act_h+6;
		}
		array_push(action_rects, {x:_x, y:_y, w:_w, h:act_h, index:_i});
		_x += _w+8;
	}
	draw_set_font(_old);
}

apply_field = function(_f) {
	if (cur_script < 0 || cur_script >= array_length(scripts)) return;
	if (cur_action < 0) return;
	var _s = scripts[cur_script];
	if (cur_action >= array_length(_s.actions)) return;
	var _aid = _s.actions[cur_action].aid;
	switch (_f.kind) {
		case "int":
		case "nid":
		case "number":
		case "beat":
			core.set_param(_s.id, _aid, _f.key, _f.te.get_text());
			break;
		case "range":
			core.set_param(_s.id, _aid, _f.key, _f.num);
			break;
		case "bool":
			core.set_param(_s.id, _aid, _f.key, _f.on);
			break;
		case "enum":
			core.set_param(_s.id, _aid, _f.key, _f.values[_f.sel]);
			break;
		default:
			core.set_param(_s.id, _aid, _f.key, _f.te.get_text());
	}
}

apply_fields = function() {
	for (var _i = 0; _i < array_length(fields); _i++) apply_field(fields[_i]);
}

drop_focus = function() {
	if (focus >= 0 && focus < array_length(fields)) apply_field(fields[focus]);
	focus = -1;
}

flush_fields = function() {
	if (cur_script < 0 || cur_script >= array_length(scripts)) return;
	if (cur_action < 0) return;
	if (!scripts[cur_script].ok) return;
	apply_fields();
}

// 拾取时先把面板藏起来，点完（或取消）再显回来
pick_field = function(_fi) {
	if (_fi < 0 || _fi >= array_length(fields)) return;
	var _f = fields[_fi];
	if (_f.kind != "beat" && _f.kind != "nid") return;
	drop_focus();
	picking = true;
	pick_fi = _fi;
	visible = false;
	pick_begin((_f.kind == "nid") ? PICK_NID : PICK_BEAT, method(self, function(_v) {
		var _g = fields[pick_fi];
		if (is_struct(_g) && is_struct(_g.te)) {
			_g.te.set_text(num_text(_v));
			apply_field(_g);
		}
		pick_fi = -1;
		visible = true;
		picking = false;
	}));
}

ctx_build = function() {
	return script_ui_ctx();
}

do_run = function() {
	if (!core_ready()) {
		set_status("lua runtime is not ready", false);
		return;
	}
	if (cur_script < 0) {
		set_status("select a script first", false);
		return;
	}
	var _s = scripts[cur_script];
	if (!_s.ok) {
		set_status("compile failed: "+_s.err, false);
		return;
	}
	if (cur_action < 0) {
		set_status("this script has no action to run", false);
		return;
	}
	var _aid = _s.actions[cur_action].aid;
	apply_fields();
	var _compiled = core.compile(_s.id, _s.source);
	if (!_compiled.ok) {
		_s.ok = false;
		_s.err = _compiled.err;
		set_status("compile failed: "+_compiled.err, false);
		return;
	}
	var _out = core.run(_s.id, _aid, ctx_build());
	if (_out.ok) set_status("ok: "+string(_out.result), true);
	else set_status("error: "+string(_out.err), false);
}

select_action = function(_j) {
	var _s = scripts[cur_script];
	if (_j < 0 || _j >= array_length(_s.actions)) return;
	flush_fields();
	cur_action = _j;
	fields = [];
	focus = -1;
	open_enum = -1;
	enum_first = 0;
	dragging = -1;
	param_scroll = 0;
	var _p = core.params(_s.id, _s.actions[_j].aid);
	for (var _i = 0; _i < array_length(_p); _i++) array_push(fields, field_make(_p[_i]));
	layout_actions();
	set_status("Idle", true);
}

select_script = function(_i) {
	flush_fields();
	cur_script = _i;
	cur_action = -1;
	fields = [];
	action_rects = [];
	focus = -1;
	open_enum = -1;
	enum_first = 0;
	dragging = -1;
	param_scroll = 0;
	if (_i < 0 || _i >= array_length(scripts)) return;
	var _s = scripts[_i];
	if (!_s.ok) {
		set_status(_s.err, false);
		return;
	}
	if (array_length(_s.actions) == 0) {
		set_status("this script registered no action", false);
		return;
	}
	select_action(0);
}

scan = function() {
	var _keep = "";
	if (cur_script >= 0 && cur_script < array_length(scripts)) _keep = scripts[cur_script].id;
	flush_fields();
	scripts = [];
	cur_script = -1;
	cur_action = -1;
	fields = [];
	action_rects = [];
	focus = -1;
	open_enum = -1;
	enum_first = 0;
	dragging = -1;
	list_scroll = 0;
	param_scroll = 0;
	var _dir = global.EXTERNAL_TOOLS_PATH+"scripts/";
	if (!directory_exists(_dir)) {
		set_status("script folder not found: "+_dir, false);
		return;
	}
	var _names = [];
	var _name = file_find_first(_dir+"*.lua", fa_none);
	while (_name != "") {
		if (_name != "define.lua") array_push(_names, _name);
		_name = file_find_next();
	}
	file_find_close();
	array_sort(_names, true);

	var _ready = core_ready();
	for (var _i = 0; _i < array_length(_names); _i++) {
		var _file = _names[_i];
		var _id = string_delete(_file, string_length(_file)-3, 4);
		var _entry = {id:_id, path:_dir+_file, source:"", ok:false, err:"", actions:[]};
		_entry.source = read_source(_entry.path);
		if (_entry.source == "") {
			_entry.err = "cannot read "+_file;
		} else if (!_ready) {
			_entry.err = "lua runtime is not ready";
		} else {
			var _compiled = core.compile(_id, _entry.source);
			_entry.ok = _compiled.ok;
			_entry.err = _compiled.err;
			if (_compiled.ok) _entry.actions = core.actions(_id);
		}
		array_push(scripts, _entry);
	}

	var _pick = -1;
	for (var _j = 0; _j < array_length(scripts); _j++) {
		if (scripts[_j].id == _keep) {
			_pick = _j;
			break;
		}
	}
	if (_pick < 0) {
		for (var _k = 0; _k < array_length(scripts); _k++) {
			if (scripts[_k].ok) {
				_pick = _k;
				break;
			}
		}
	}
	if (_pick >= 0) {
		select_script(_pick);
	} else if (array_length(scripts) == 0) {
		set_status("no .lua in "+_dir, false);
	} else {
		set_status("no script could be compiled", false);
	}
}

if (core_ready()) scan();
else set_status("lua runtime is not ready", false);
