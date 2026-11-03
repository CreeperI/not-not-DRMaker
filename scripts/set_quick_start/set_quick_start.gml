/// @description //////////////////////////////////
function set_quick_start(argument0) {
	// set_quick_start( projectname ); //
	/////////////////////////////////////
	var qs;

	ini_open("quickstart.ini");

	for(var i=8;i>=0;i-=1)
	{
	    qs=ini_read_string("q",string(i),"");
	    ini_write_string("q",string(i+1),qs);
	}
	ini_write_string("q","0",argument0);

	ini_close();



}
