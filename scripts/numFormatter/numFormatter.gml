function numFormatter(num, pos) {
	//numFormatter(num,pos)->string
	var out="";
	var int=(num>0)?floor(num):ceil(num);
	out+=string(int)+".";
	out+=string(round(frac(num)*power(10,pos)));
	return out;
}

/// @description 格式化写谱面用的数字：最多保留 5 位小数并去掉末尾多余的 0（不用默认保留两位小数的 string()）
function num_out(_v) {
	var _s;
	_s = string_format(_v, -1, 5);
	while (string_copy(_s, string_length(_s), 1) == "0") _s = string_copy(_s, 1, string_length(_s)-1);
	if (string_copy(_s, string_length(_s), 1) == ".") _s = string_copy(_s, 1, string_length(_s)-1);
	return _s;
}

/// @description 格式化表格里显示的数字：最多 6 个字符（含小数点），优先保留更多小数
function num_table(_v) {
	for (var _dec = 5; _dec >= 0; _dec -= 1) {
		var _s = string_format(_v, -1, _dec);
		if (_dec > 0) {
			while (string_copy(_s, string_length(_s), 1) == "0") _s = string_copy(_s, 1, string_length(_s)-1);
			if (string_copy(_s, string_length(_s), 1) == ".") _s = string_copy(_s, 1, string_length(_s)-1);
		}
		if (string_length(_s) <= 6) return _s;
	}
	return string_copy(string_format(_v, -1, 0), 1, 6);
}
