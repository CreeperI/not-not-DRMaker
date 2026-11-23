//api_init
lua_apis={}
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
	log: lua_api_log,
	warn: lua_api_warn,
	print: lua_api_print,
};
