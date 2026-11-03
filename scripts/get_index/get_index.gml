/// @description /////////////////////
function get_index(argument0) {
	// get_index( text ); //
	// return index;      //
	////////////////////////

	var left,right;
	left=string_pos("[",argument0);
	right=string_pos("]",argument0);
	return real(string_copy(argument0,left+1,right-left-1));



}
