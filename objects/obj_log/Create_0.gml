if (variable_global_exists("log_box") && instance_exists(global.log_box) && global.log_box != id) {
	instance_destroy();
	exit;
}

persistent = true;
depth = -100000;
global.log_box = self;

max_lines = 8;
max_history = 200;
max_w = 620;
line_h = 0;
open = false;
scroll = 0;
history_dirty = false;
history_flat = [];
active = [];
history = [];

def_color = c_white;
def_fade_in = 0.15;
def_hold = 4;
def_fade_out = 0.6;

push = function(_text, _opts = undefined) {
	var _m = {
		text: string(_text),
		color: def_color,
		fade_in: def_fade_in,
		hold: def_hold,
		fade_out: def_fade_out,
		keep: false,
		born: current_time,
		lines: undefined,
		wrap_w: 0,
		wrap_font: -1,
	};
	if (is_struct(_opts)) {
		if (variable_struct_exists(_opts, "color") && !is_undefined(_opts.color)) _m.color = _opts.color;
		if (variable_struct_exists(_opts, "fade_in") && !is_undefined(_opts.fade_in)) _m.fade_in = max(0, _opts.fade_in);
		if (variable_struct_exists(_opts, "hold") && !is_undefined(_opts.hold)) _m.hold = _opts.hold;
		if (variable_struct_exists(_opts, "fade_out") && !is_undefined(_opts.fade_out)) _m.fade_out = max(0, _opts.fade_out);
		if (variable_struct_exists(_opts, "keep") && !is_undefined(_opts.keep)) _m.keep = _opts.keep;
	}
	array_push(active, _m);
	while (array_length(active) > max_history) array_delete(active, 0, 1);
	if (_m.keep) {
		array_push(history, _m);
		while (array_length(history) > max_history) array_delete(history, 0, 1);
		history_dirty = true;
	}
};

clear = function() {
	active = [];
	history = [];
	history_flat = [];
	history_dirty = true;
	scroll = 0;
};

alpha_of = function(_m) {
	var _age = (current_time - _m.born) / 1000;
	if (_m.fade_in > 0 && _age < _m.fade_in) return _age / _m.fade_in;
	if (_m.hold < 0) return 1;
	var _t = _age - _m.fade_in - _m.hold;
	if (_t < 0) return 1;
	if (_m.fade_out <= 0) return -1;
	var _a = 1 - _t / _m.fade_out;
	return (_a <= 0) ? -1 : _a;
};

lines_of = function(_m) {
	if (!is_array(_m.lines) || _m.wrap_w != max_w || _m.wrap_font != global.FONT) {
		_m.lines = wrap_text(_m.text, max_w);
		_m.wrap_w = max_w;
		_m.wrap_font = global.FONT;
	}
	return _m.lines;
};
