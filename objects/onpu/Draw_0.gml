

var kind=noteStruct.kind
var dndir=noteStruct.dndir
var nsc=noteStruct.up
flag=outview1(y);

if(!flag)
{
    draw_sprite_ext(mainspr,kind,x,y,image_xscale,1,0,c_white,1);
    
    draw_set_color(c_white);
    var _dndir="";
    var _nsc="";
    if (dndir != ""){
        _dndir=","+dndir;
    }
    if (nsc != "1" && nsc != "0"){
        _nsc=string_copy(nsc,0,15);
        if (string_length(nsc)>15)
            _nsc+="...";
    }
    draw_text_shadow(x,y,string(addr)+_dndir);
    
    if (_nsc != "") 
        draw_text_shadow(x,y+12,"NSC: "+_nsc);
}

if(y>720&&y<780)
{
    if(maker.play)
    {
        draw_sprite_ext(sprite15,global.CHUNITHM,x,y,image_xscale,1,0,c_white,play_alpha(y-750));
    }
}

//父音符：oya 可能指向已删除或从未写入的槽位
var pn;
pn=note_opt(maker.note_list,noteStruct.oya);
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
