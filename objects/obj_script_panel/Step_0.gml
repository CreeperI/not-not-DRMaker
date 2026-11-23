var _ctrl = keyboard_check(vk_control);

if (keyboard_check_pressed(vk_escape)) {
	close();
	exit;
}

if (_ctrl && keyboard_check_pressed(vk_enter)) {
	do_run();
	exit;
}

if (mouse_guard && !mouse_check_button(mb_left)) mouse_guard = false;

var _typed = keyboard_string;
keyboard_string = "";
if (focus >= 0 && focus < array_length(fields)) {
	var _fld = fields[focus];
	if (_typed != "") edit_insert(_fld, _typed);
	if (keyboard_check_pressed(vk_backspace)) edit_backspace(_fld);
	if (keyboard_check_pressed(vk_delete)) edit_delete(_fld);
	if (keyboard_check_pressed(vk_left)) _fld.caret = max(0, _fld.caret-1);
	if (keyboard_check_pressed(vk_right)) _fld.caret = min(string_length(_fld.text), _fld.caret+1);
	if (keyboard_check_pressed(vk_home)) _fld.caret = 0;
	if (keyboard_check_pressed(vk_end)) _fld.caret = string_length(_fld.text);
	if (_ctrl && keyboard_check_pressed(ord("V")) && clipboard_has_text()) edit_insert(_fld, clipboard_get_text());
}

var _press = !mouse_guard && mouse_check_button_pressed(mb_left);
var _held = mouse_check_button(mb_left);

if (_press) {
	if (rect_hit(btn_run)) {
		do_run();
		exit;
	}
	if (rect_hit(btn_refresh)) {
		scan();
		exit;
	}
	if (rect_hit(btn_close)) {
		close();
		exit;
	}

	if (open_enum >= 0 && open_enum < array_length(fields)) {
		var _ef = fields[open_enum];
		var _edy = field_y(open_enum)+44;
		for (var _vi = 0; _vi < array_length(_ef.values); _vi++) {
			var _iy = _edy+_vi*24;
			if (point_in_rectangle(mouse_x, mouse_y, ctrl_x, _iy, ctrl_x+300, _iy+22)) {
				_ef.sel = _vi;
				open_enum = -1;
				exit;
			}
		}
		open_enum = -1;
	}

	for (var _ai = 0; _ai < array_length(action_rects); _ai++) {
		var _ar = action_rects[_ai];
		if (rect_hit(_ar)) {
			if (_ar.index != cur_action) select_action(_ar.index);
			exit;
		}
	}

	if (point_in_rectangle(mouse_x, mouse_y, list_x, list_y, list_x+list_w, list_y+list_h)) {
		var _row = list_scroll+floor((mouse_y-list_y)/row_h);
		if (_row >= 0 && _row < array_length(scripts)) {
			if (_row != cur_script) select_script(_row);
			exit;
		}
	}

	for (var _fi = 0; _fi < array_length(fields); _fi++) {
		var _fy = field_y(_fi);
		if (_fy+param_row_h <= param_y || _fy >= param_y+param_h) continue;
		var _fd = fields[_fi];
		switch (_fd.kind) {
			case "int":
			case "number":
			case "string":
			case "any":
				if (point_in_rectangle(mouse_x, mouse_y, ctrl_x, _fy+12, ctrl_x+340, _fy+44)) {
					focus = _fi;
					_fd.caret = string_length(_fd.text);
					exit;
				}
				break;
			case "range":
				if (point_in_rectangle(mouse_x, mouse_y, ctrl_x, _fy+12, ctrl_x+460, _fy+44)) {
					dragging = _fi;
					focus = -1;
					slide_to(_fd, mouse_x);
					exit;
				}
				break;
			case "bool":
				if (point_in_rectangle(mouse_x, mouse_y, ctrl_x, _fy+12, ctrl_x+30, _fy+42)) {
					_fd.on = !_fd.on;
					focus = -1;
					exit;
				}
				break;
			case "enum":
				if (point_in_rectangle(mouse_x, mouse_y, ctrl_x, _fy+12, ctrl_x+340, _fy+44)) {
					open_enum = _fi;
					focus = -1;
					exit;
				}
				break;
		}
	}

	focus = -1;
}

if (dragging >= 0) {
	if (_held && dragging < array_length(fields)) slide_to(fields[dragging], mouse_x);
	else dragging = -1;
}

var _wheel = 0;
if (mouse_wheel_up()) _wheel = -1;
else if (mouse_wheel_down()) _wheel = 1;
if (_wheel != 0) {
	if (point_in_rectangle(mouse_x, mouse_y, list_x, list_y, list_x+list_w, list_y+list_h)) {
		list_scroll += _wheel*2;
	} else if (point_in_rectangle(mouse_x, mouse_y, main_x, param_y, main_x+main_w, param_y+param_h)) {
		param_scroll += _wheel;
	}
}

list_scroll = clamp(list_scroll, 0, max(0, array_length(scripts)-floor(list_h/row_h)));
param_scroll = clamp(param_scroll, 0, max(0, array_length(fields)-visible_rows));
