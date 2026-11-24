/// @description 可复用的文本编辑缓冲：多行/单行、光标、选区、剪贴板与通用快捷键
/// @param _multiline true = 多行（Enter 换行、上下键、Tab 缩进），false = 单行
function TextEdit(_multiline = false) constructor {
	multiline = _multiline;
	lines = [""];
	caret_line = 0;
	caret_col = 0;
	sel_line = -1;
	sel_col = -1;
	scroll_x = 0;
	scroll_y = 0;
	char_w = 0;

	line_count = function() {
		return array_length(lines);
	}

	line_text = function(_l) {
		if (_l < 0 || _l >= array_length(lines)) return "";
		return lines[_l];
	}

	col_x = function(_l, _c) {
		if (char_w > 0) return _c*char_w;
		return string_width(string_copy(line_text(_l), 1, _c));
	}

	scroll_px = function() {
		if (char_w > 0) return scroll_x*char_w;
		return 0;
	}

	set_text = function(_t) {
		_t = string_replace_all(string_replace_all(string(_t), "\r\n", "\n"), "\r", "\n");
		_t = string_replace_all(_t, "\t", "    ");
		lines = string_split(_t, "\n");
		if (array_length(lines) == 0) lines = [""];
		caret_line = 0;
		caret_col = 0;
		sel_line = -1;
		sel_col = -1;
		scroll_x = 0;
		scroll_y = 0;
	}

	get_text = function() {
		var _s = lines[0];
		for (var _i = 1; _i < array_length(lines); _i += 1) _s += "\n" + lines[_i];
		return _s;
	}

	clear = function() {
		set_text("");
	}

	sel_on = function() {
		return sel_line >= 0 && (sel_line != caret_line || sel_col != caret_col);
	}

	sel_from = function() {
		if (sel_line < caret_line || (sel_line == caret_line && sel_col < caret_col)) return [sel_line, sel_col];
		return [caret_line, caret_col];
	}

	sel_to = function() {
		if (sel_line < caret_line || (sel_line == caret_line && sel_col < caret_col)) return [caret_line, caret_col];
		return [sel_line, sel_col];
	}

	sel_text = function() {
		if (!sel_on()) return "";
		var _a = sel_from();
		var _b = sel_to();
		if (_a[0] == _b[0]) return string_copy(lines[_a[0]], _a[1]+1, _b[1]-_a[1]);
		var _s = string_copy(lines[_a[0]], _a[1]+1, string_length(lines[_a[0]])-_a[1]);
		for (var _i = _a[0]+1; _i < _b[0]; _i += 1) _s += "\n" + lines[_i];
		return _s + "\n" + string_copy(lines[_b[0]], 1, _b[1]);
	}

	set_caret = function(_l, _c, _extend = false) {
		_l = clamp(_l, 0, array_length(lines)-1);
		_c = clamp(_c, 0, string_length(lines[_l]));
		if (_extend) {
			if (sel_line < 0) {
				sel_line = caret_line;
				sel_col = caret_col;
			}
		} else {
			sel_line = -1;
			sel_col = -1;
		}
		caret_line = _l;
		caret_col = _c;
	}

	delete_sel = function() {
		if (!sel_on()) return false;
		var _a = sel_from();
		var _b = sel_to();
		lines[_a[0]] = string_copy(lines[_a[0]], 1, _a[1]) + string_copy(lines[_b[0]], _b[1]+1, string_length(lines[_b[0]])-_b[1]);
		if (_b[0] > _a[0]) array_delete(lines, _a[0]+1, _b[0]-_a[0]);
		caret_line = _a[0];
		caret_col = _a[1];
		sel_line = -1;
		sel_col = -1;
		return true;
	}

	select_all = function() {
		sel_line = 0;
		sel_col = 0;
		set_caret(array_length(lines)-1, string_length(lines[array_length(lines)-1]), true);
	}

	insert_text = function(_s) {
		if (_s == "") return;
		if (!multiline) {
			_s = string_replace_all(_s, "\r", " ");
			_s = string_replace_all(_s, "\n", " ");
		}
		_s = string_replace_all(_s, "\t", "    ");
		delete_sel();
		var _p = string_split(_s, "\n");
		var _cur = lines[caret_line];
		var _head = string_copy(_cur, 1, caret_col);
		var _tail = string_copy(_cur, caret_col+1, string_length(_cur)-caret_col);
		var _n = array_length(_p);
		lines[caret_line] = _head + _p[0];
		if (_n > 1) {
			for (var _i = 1; _i < _n; _i += 1) array_insert(lines, caret_line+_i, _p[_i]);
			lines[caret_line+_n-1] = _p[_n-1] + _tail;
			caret_line = caret_line+_n-1;
			caret_col = string_length(_p[_n-1]);
		} else {
			lines[caret_line] += _tail;
			caret_col += string_length(_s);
		}
	}

	backspace = function() {
		if (delete_sel()) return;
		if (caret_col > 0) {
			lines[caret_line] = string_delete(lines[caret_line], caret_col, 1);
			caret_col -= 1;
		} else if (caret_line > 0) {
			var _prev = lines[caret_line-1];
			caret_col = string_length(_prev);
			lines[caret_line-1] = _prev + lines[caret_line];
			array_delete(lines, caret_line, 1);
			caret_line -= 1;
		}
	}

	del_forward = function() {
		if (delete_sel()) return;
		if (caret_col < string_length(lines[caret_line])) {
			lines[caret_line] = string_delete(lines[caret_line], caret_col+1, 1);
		} else if (caret_line < array_length(lines)-1) {
			lines[caret_line] += lines[caret_line+1];
			array_delete(lines, caret_line+1, 1);
		}
	}

	word_left = function(_extend = false) {
		if (caret_col == 0) {
			if (caret_line > 0) set_caret(caret_line-1, string_length(lines[caret_line-1]), _extend);
			return;
		}
		var _l = lines[caret_line];
		var _c = caret_col;
		while (_c > 0 && string_char_at(_l, _c) == " ") _c -= 1;
		while (_c > 0 && string_char_at(_l, _c) != " ") _c -= 1;
		set_caret(caret_line, _c, _extend);
	}

	word_right = function(_extend = false) {
		var _len = string_length(lines[caret_line]);
		if (caret_col >= _len) {
			if (caret_line < array_length(lines)-1) set_caret(caret_line+1, 0, _extend);
			return;
		}
		var _l = lines[caret_line];
		var _c = caret_col;
		while (_c < _len && string_char_at(_l, _c+1) != " ") _c += 1;
		while (_c < _len && string_char_at(_l, _c+1) == " ") _c += 1;
		set_caret(caret_line, _c, _extend);
	}

	copy_sel = function() {
		clipboard_set_text(sel_on() ? sel_text() : get_text());
	}

	cut_sel = function() {
		if (sel_on()) {
			clipboard_set_text(sel_text());
			delete_sel();
		} else {
			clipboard_set_text(get_text());
			clear();
		}
	}

	paste = function() {
		if (!clipboard_has_text()) return;
		insert_text(clipboard_get_text());
	}

	handle_input = function(_typed = "") {
		var _ctrl = keyboard_check(vk_control);
		var _shift = keyboard_check(vk_shift);
		var _used = false;

		if (_ctrl) {
			if (keyboard_check_pressed(ord("A"))) {
				select_all();
				_used = true;
			}
			if (keyboard_check_pressed(ord("C"))) {
				copy_sel();
				_used = true;
			}
			if (keyboard_check_pressed(ord("X"))) {
				cut_sel();
				_used = true;
			}
			if (keyboard_check_pressed(ord("V"))) {
				paste();
				_used = true;
			}
		}

		if (_typed != "") {
			var _clean = "";
			for (var _i = 1; _i <= string_length(_typed); _i += 1) {
				var _ch = string_char_at(_typed, _i);
				var _oc = ord(_ch);
				if (_oc >= 32 && _oc != 127) _clean += _ch;
			}
			if (_clean != "") {
				insert_text(_clean);
				_used = true;
			}
		}

		if (keyboard_check_pressed(vk_backspace)) {
			backspace();
			_used = true;
		}
		if (keyboard_check_pressed(vk_delete)) {
			del_forward();
			_used = true;
		}
		if (keyboard_check_pressed(vk_left)) {
			if (!_shift && sel_on()) {
				var _a = sel_from();
				set_caret(_a[0], _a[1]);
			} else if (_ctrl) {
				word_left(_shift);
			} else if (caret_col > 0) {
				set_caret(caret_line, caret_col-1, _shift);
			} else if (caret_line > 0) {
				set_caret(caret_line-1, string_length(lines[caret_line-1]), _shift);
			}
			_used = true;
		}
		if (keyboard_check_pressed(vk_right)) {
			if (!_shift && sel_on()) {
				var _b = sel_to();
				set_caret(_b[0], _b[1]);
			} else if (_ctrl) {
				word_right(_shift);
			} else if (caret_col < string_length(lines[caret_line])) {
				set_caret(caret_line, caret_col+1, _shift);
			} else if (caret_line < array_length(lines)-1) {
				set_caret(caret_line+1, 0, _shift);
			}
			_used = true;
		}
		if (multiline) {
			if (keyboard_check_pressed(vk_up) && caret_line > 0) {
				set_caret(caret_line-1, min(caret_col, string_length(lines[caret_line-1])), _shift);
				_used = true;
			}
			if (keyboard_check_pressed(vk_down) && caret_line < array_length(lines)-1) {
				set_caret(caret_line+1, min(caret_col, string_length(lines[caret_line+1])), _shift);
				_used = true;
			}
			if (keyboard_check_pressed(vk_pageup)) {
				set_caret(max(0, caret_line-10), caret_col, _shift);
				_used = true;
			}
			if (keyboard_check_pressed(vk_pagedown)) {
				set_caret(min(array_length(lines)-1, caret_line+10), caret_col, _shift);
				_used = true;
			}
		}
		if (keyboard_check_pressed(vk_home)) {
			if (_ctrl) set_caret(0, 0, _shift);
			else set_caret(caret_line, 0, _shift);
			_used = true;
		}
		if (keyboard_check_pressed(vk_end)) {
			if (_ctrl) set_caret(array_length(lines)-1, string_length(lines[array_length(lines)-1]), _shift);
			else set_caret(caret_line, string_length(lines[caret_line]), _shift);
			_used = true;
		}
		if (multiline && keyboard_check_pressed(vk_tab)) {
			insert_text("    ");
			_used = true;
		}
		if (multiline && keyboard_check_pressed(vk_enter) && !_ctrl) {
			var _line = lines[caret_line];
			var _indent = "";
			for (var _j = 1; _j <= string_length(_line); _j += 1) {
				if (string_char_at(_line, _j) != " ") break;
				_indent += " ";
			}
			insert_text("\n" + _indent);
			_used = true;
		}
		return _used;
	}

	ensure_visible = function(_rows, _cols) {
		scroll_y = clamp(scroll_y, 0, max(0, array_length(lines)-_rows));
		if (caret_line < scroll_y) scroll_y = caret_line;
		if (caret_line >= scroll_y+_rows) scroll_y = caret_line-_rows+1;
		scroll_y = clamp(scroll_y, 0, max(0, array_length(lines)-_rows));
		if (_cols > 0) {
			if (caret_col < scroll_x) scroll_x = caret_col;
			if (caret_col > scroll_x+_cols-1) scroll_x = caret_col-_cols+1;
			scroll_x = max(0, scroll_x);
		}
	}
}
