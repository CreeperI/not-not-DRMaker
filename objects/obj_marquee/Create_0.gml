x0=0;
y0=0;
x1=0;
y1=0;
fill_col=c_orange;
line_col=c_orange;
fill_alpha=0.3;
line_thick=2;
grab=false;
dragging=false;
last_click=-1000;
last_x=0;
last_y=0;

note_under_mouse=function(){
    var _hit=false;
    with(onpu){
        if(is_struct(noteStruct) && mouse_in_self()) _hit=true;
    }
    return _hit;
};
