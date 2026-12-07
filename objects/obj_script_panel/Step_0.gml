var _ctrl = keyboard_check(vk_control);

if (picking) {
	if (!pick_active()) {
		visible = true;
		picking = false;
	}
	exit;
}

if (keyboard_check_pressed(vk_escape)) {
	if (open_enum >= 0) {
		open_enum = -1;
		exit;
	}
	flush_fields();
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
	if (is_struct(_fld.te)) {
		_fld.te.handle_input(_typed);
        apply_field(_fld);
	}
}

var _press = !mouse_guard && mouse_check_button_pressed(mb_left);
var _held = mouse_check_button(mb_left);
var _was_enum = open_enum;

if (_press) {
	if (_was_enum >= 0) {
		var _box = enum_box();
		if (!is_undefined(_box)) {
			for (var _ri = 0; _ri < _box.rows; _ri++) {
				var _vi = _box.first+_ri;
				if (_vi >= _box.count) break;
				var _iy = _box.y+2+_ri*_box.row;
				if (point_in_rectangle(ui_mouse_x(), mouse_y, _box.x, _iy, _box.x+_box.w, _iy+_box.row)) {
					fields[_was_enum].sel = _vi;
					apply_field(fields[_was_enum]);
					open_enum = -1;
					exit;
				}
			}
		}
		open_enum = -1;
	}

	if (rect_hit(btn_run)) {
		do_run();
		exit;
	}
	if (rect_hit(btn_refresh)) {
		scan();
		exit;
	}
	if (rect_hit(btn_close)) {
		flush_fields();
		close();
		exit;
	}

	for (var _ai = 0; _ai < array_length(action_rects); _ai++) {
		var _ar = action_rects[_ai];
		if (rect_hit(_ar)) {
			if (_ar.index != cur_action) select_action(_ar.index);
			exit;
		}
	}

	if (point_in_rectangle(ui_mouse_x(), mouse_y, list_x, list_y, list_x+list_w, list_y+list_h)) {
		var _row = list_scroll+floor((mouse_y-list_y)/row_h);
		if (_row >= 0 && _row < array_length(scripts)) {
			if (_row != cur_script) select_script(_row);
			exit;
		}
	}

	for (var _fi = 0; _fi < array_length(fields); _fi++) {
		var _fy = field_y(_fi);
		if (_fy < param_y || _fy+param_row_h > param_y+param_h) continue;
		var _fd = fields[_fi];
		switch (_fd.kind) {
			case "int":
			case "number":
			case "string":
			case "any":
				if (point_in_rectangle(ui_mouse_x(), mouse_y, ctrl_x, _fy+12, ctrl_x+340, _fy+44)) {
					focus = _fi;
					_fd.te.set_caret(0, string_length(_fd.te.get_text()));
					exit;
				}
				break;
			case "beat":
			case "nid":
				if (point_in_rectangle(ui_mouse_x(), mouse_y, ctrl_x+310, _fy+12, ctrl_x+340, _fy+44)) {
					pick_field(_fi);
					exit;
				}
				if (point_in_rectangle(ui_mouse_x(), mouse_y, ctrl_x, _fy+12, ctrl_x+340, _fy+44)) {
					focus = _fi;
					_fd.te.set_caret(0, string_length(_fd.te.get_text()));
					exit;
				}
				break;
			case "range":
				if (point_in_rectangle(ui_mouse_x(), mouse_y, ctrl_x, _fy+12, ctrl_x+460, _fy+44)) {
					dragging = _fi;
					drop_focus();
					slide_to(_fd, ui_mouse_x());
					apply_field(_fd);
					exit;
				}
				break;
			case "bool":
				if (point_in_rectangle(ui_mouse_x(), mouse_y, ctrl_x, _fy+12, ctrl_x+30, _fy+42)) {
					_fd.on = !_fd.on;
					apply_field(_fd);
					drop_focus();
					exit;
				}
				break;
			case "enum":
				if (point_in_rectangle(ui_mouse_x(), mouse_y, ctrl_x, _fy+12, ctrl_x+340, _fy+44)) {
					open_enum = (_was_enum == _fi) ? -1 : _fi;
					enum_first = 0;
					if (open_enum == _fi) {
						var _ob = enum_box();
						if (!is_undefined(_ob)) {
							enum_first = clamp(_fd.sel-floor(_ob.rows*0.5), 0, max(0, _ob.count-_ob.rows));
						}
					}
					drop_focus();
					exit;
				}
				break;
		}
	}

	drop_focus();
}

if (dragging >= 0) {
	if (_held && dragging < array_length(fields)) {
		slide_to(fields[dragging], ui_mouse_x());
		apply_field(fields[dragging]);
	} else {
		if (dragging < array_length(fields)) apply_field(fields[dragging]);
		dragging = -1;
	}
}

var _wheel = 0;
if (mouse_wheel_up()) _wheel = -1;
else if (mouse_wheel_down()) _wheel = 1;
if (_wheel != 0) {
	var _wb = enum_box();
	if (!is_undefined(_wb)) {
		if (point_in_rectangle(ui_mouse_x(), mouse_y, _wb.x, _wb.y, _wb.x+_wb.w, _wb.y+_wb.h)) {
			enum_first = clamp(enum_first+_wheel, 0, max(0, _wb.count-_wb.rows));
		}
	} else if (point_in_rectangle(ui_mouse_x(), mouse_y, list_x, list_y, list_x+list_w, list_y+list_h)) {
		list_scroll += _wheel*2;
	} else if (point_in_rectangle(ui_mouse_x(), mouse_y, main_x, param_y, main_x+main_w, param_y+param_h)) {
		param_scroll += _wheel;
	}
}

if (open_enum >= 0 && is_undefined(enum_box())) open_enum = -1;

list_scroll = clamp(list_scroll, 0, max(0, array_length(scripts)-floor(list_h/row_h)));
param_scroll = clamp(param_scroll, 0, max(0, array_length(fields)-visible_rows));
