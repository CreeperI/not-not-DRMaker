function __global_object_depths() {
	// Initialise the global array that allows the lookup of the depth of a given object
	// GM2.0 does not have a depth on objects so on import from 1.x a global array is created
	// NOTE: MacroExpansion is used to insert the array initialisation at import time
	gml_pragma( "global", "__global_object_depths()");

	// insert the generated arrays here
	global.__objectDepths[0] = 1; // maker
	global.__objectDepths[1] = 0; // onpu
	global.__objectDepths[2] = 0; // button_up
	global.__objectDepths[3] = 0; // button_down
	global.__objectDepths[4] = 0; // button_oya
	global.__objectDepths[5] = 0; // button_air
	global.__objectDepths[6] = 0; // title_title
	global.__objectDepths[7] = 0; // title_button1
	global.__objectDepths[8] = 0; // title_button2
	global.__objectDepths[9] = 0; // button_bpm
	global.__objectDepths[10] = 0; // button_beat
	global.__objectDepths[11] = 0; // button_offset
	global.__objectDepths[12] = 0; // button_speed
	global.__objectDepths[13] = 0; // button_close
	global.__objectDepths[14] = 2; // button_autosave
	global.__objectDepths[15] = 0; // quickstart
	global.__objectDepths[16] = 0; // button_sound
	global.__objectDepths[17] = 0; // lrc_switch
	global.__objectDepths[18] = 0; // obj_narabi
	global.__objectDepths[19] = 0; // button_org
	global.__objectDepths[20] = 0; // chuni_switch
	global.__objectDepths[21] = 0; // obj_game
	global.__objectDepths[22] = 0; // button_offset_up
	global.__objectDepths[23] = 0; // button_offset_down
	global.__objectDepths[24] = 0; // button_centeradd
	global.__objectDepths[25] = 0; // drb_switch
	global.__objectDepths[26] = 0; // selecter
	global.__objectDepths[27] = 0; // button_left
	global.__objectDepths[28] = 0; // button_right
	global.__objectDepths[29] = 0; // debugger
	global.__objectDepths[30] = 0; // SCButton


	global.__objectNames[0] = "maker";
	global.__objectNames[1] = "onpu";
	global.__objectNames[2] = "button_up";
	global.__objectNames[3] = "button_down";
	global.__objectNames[4] = "button_oya";
	global.__objectNames[5] = "button_air";
	global.__objectNames[6] = "title_title";
	global.__objectNames[7] = "title_button1";
	global.__objectNames[8] = "title_button2";
	global.__objectNames[9] = "button_bpm";
	global.__objectNames[10] = "button_beat";
	global.__objectNames[11] = "button_offset";
	global.__objectNames[12] = "button_speed";
	global.__objectNames[13] = "button_close";
	global.__objectNames[14] = "button_autosave";
	global.__objectNames[15] = "quickstart";
	global.__objectNames[16] = "button_sound";
	global.__objectNames[17] = "lrc_switch";
	global.__objectNames[18] = "obj_narabi";
	global.__objectNames[19] = "button_org";
	global.__objectNames[20] = "chuni_switch";
	global.__objectNames[21] = "obj_game";
	global.__objectNames[22] = "button_offset_up";
	global.__objectNames[23] = "button_offset_down";
	global.__objectNames[24] = "button_centeradd";
	global.__objectNames[25] = "drb_switch";
	global.__objectNames[26] = "selecter";
	global.__objectNames[27] = "button_left";
	global.__objectNames[28] = "button_right";
	global.__objectNames[29] = "debugger";
	global.__objectNames[30] = "SCButton";


	// create another array that has the correct entries
	var len = array_length_1d(global.__objectDepths);
	global.__objectID2Depth = [];
	for( var i=0; i<len; ++i ) {
		var objID = asset_get_index( global.__objectNames[i] );
		if (objID >= 0) {
			global.__objectID2Depth[ objID ] = global.__objectDepths[i];
		} // end if
	} // end for


}
