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
