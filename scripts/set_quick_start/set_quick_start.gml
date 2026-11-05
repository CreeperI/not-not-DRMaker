function set_quick_start(argument0) {

	var qs;

	ini_open(global.QUICK_START_PATH);

	for(var i=8;i>=0;i-=1)
	{
	    qs=ini_read_string("q",string(i),"");
	    ini_write_string("q",string(i+1),qs);
	}
	ini_write_string("q","0",argument0);

	ini_close();



}
