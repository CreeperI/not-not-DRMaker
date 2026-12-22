

var kind=noteStruct.kind
var dndir=noteStruct.dndir
var nsc=noteStruct.up
flag=outview1(y);

if(!flag)
{
    draw_sprite_ext(mainspr,kind,x,y,image_xscale,image_yscale,0,c_white,1);
    
    draw_set_color(c_white);
    var _dndir="";
    if (dndir != ""){
        _dndir=","+dndir;
    }
    draw_text_shadow(x,y,string(noteStruct.nid)+_dndir);
    
    if (nsc != "1" && nsc != "0"){
        var _nsc=string_copy(nsc,0,15);
        if (string_length(nsc)>15)
            _nsc+="...";
        draw_text_shadow(x,y+12,"NSC: "+_nsc);
    }
}

if(maker.play && hitLightAlp>0) {
    draw_sprite_ext(sprite15,global.CHUNITHM,x,y,image_xscale*hitLightSize,hitLightSize,0,c_white,hitLightAlp);
}


var pn;
pn=noteStruct.oya_ref;
if(!is_struct(pn)) pn=note_blank();

//Tail Miss
if(pn.kind==0 && tail(kind))
{
    draw_sprite_ext(mainspr,kind,x,y,image_xscale,1,0,c_red,1);
    draw_sprite_ext(sprite46,0,x+image_xscale*100,y,1,1,0,c_white,current_time mod 500 <250);
}
//Tail Back
if(pn.ichi>noteStruct.ichi && tail(kind))
{
    draw_sprite_ext(mainspr,kind,x,y,image_xscale,1,0,c_aqua,1);
    draw_sprite_ext(sprite46,1,x+image_xscale*100,y,1,1,0,c_white,current_time mod 500 <250);
}

if (!maker.edit_mode) exit;
if (maker.sel_has(noteStruct)){
	draw_thick_rect(x,y-0.5*sprite_height,
					x+sprite_width,y+0.5*sprite_height,
					false,
					2,
					c_yellow
	);
}
if (mouse_in_self() && maker.track_drag == 0 && track_edge_at(mouse_x) == 0){
	var _hw;
	_hw=drag_edge_w();
	draw_thick_rect(x,y-0.5*sprite_height,
					x+sprite_width,y+0.5*sprite_height,
					false,
					2,
					c_white
	);
	draw_thick_rect(x,y-0.5*sprite_height,
					x+_hw,y+0.5*sprite_height,
					false,
					2,
					c_white
	);
	draw_thick_rect(x+sprite_width-_hw,y-0.5*sprite_height,
					x+sprite_width,y+0.5*sprite_height,
					false,
					2,
					c_white
	);
}