function numFormatter(argument0, argument1) {
	//numFormatter(num,pos)->string
	var num,pos,out;
	out=""
	num = argument0;
	pos=argument1;
	out+=string(floor(num))+"."
	out+=string(round(frac(num)*power(10,pos)))
	return out;
}

/// @description 写谱面文件用的数字：整数原样输出，小数给足 5 位并去掉末尾多余的 0。
///              不能用 string()，因为它只保留两位小数（1/3 会被写成 "0.33"）。
/// @param _v 数值
function num_out(_v) {
	var _s;
	_s = string_format(_v, -1, 5);
	while (string_copy(_s, string_length(_s), 1) == "0") _s = string_copy(_s, 1, string_length(_s)-1);
	if (string_copy(_s, string_length(_s), 1) == ".") _s = string_copy(_s, 1, string_length(_s)-1);
	return _s;
}
