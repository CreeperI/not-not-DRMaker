p_yellow=sprite_get_texture(sprite6,global.CHUNITHM);
p_blue  =sprite_get_texture(sprite7,global.CHUNITHM);
p_green =sprite_get_texture(sprite8,0);
p_red   =sprite_get_texture(sprite51,0);

p_high =sprite_get_texture(sprite58,0);
p_low  =sprite_get_texture(sprite57,0);
p_mover=sprite_get_texture(sprite59,0);

p_up=sprite_get_texture(sprite26,0);
p_down=sprite_get_texture(sprite26,1);

mainspr=sprite0;
if(global.CHUNITHM)mainspr=sprite19;

noteStruct=undefined;
showinfo=0;
dy=y;
isStack=0;

//notetips
_info_box=undefined
notetips_vis=false
alarm_wait=false;
last_mx=mouse_x;
last_my=mouse_y;
mouse_in_self=function(){
    return mouse_in(x,y-0.5*sprite_height,x+sprite_width,y+0.5*sprite_height);
}
drag_edge_w=function(){
    return min(20,sprite_width/3);
}
// -1 左边缘，1 右边缘，0 中间（编辑模式拖拽用）
mouse_drag_zone=function(){
    if(mouse_x<x+drag_edge_w()) return -1;
    if(mouse_x>x+sprite_width-drag_edge_w()) return 1;
    return 0;
}
hitLightAlp=0;
hitLightSize=1;
finishedHit=false;
