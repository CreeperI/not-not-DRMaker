//api_init
lua_api_version = "1";

lua_api_log = function(_text = "") {
	lua_push_log(string(_text), false);
};

lua_api_warn = function(_text = "") {
	lua_push_log(string(_text), true);
};

lua_api_print = function() {
	var _text = "";
	for (var _i = 0; _i < argument_count; _i++) {
		if (_i > 0) _text += " ";
		_text += string(argument[_i]);
	}
	lua_push_log(_text, false);
};

lua_apis={
	version: lua_api_version,
	log: method(self, lua_api_log),
	warn: method(self, lua_api_warn),
	print: method(self, lua_api_print),
};
