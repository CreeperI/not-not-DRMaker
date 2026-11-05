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

//noteStruct: 该音符的结构体本身。结构体是引用类型，写它就是写数据，
//            所以实例不再持有 kind/ichi/pos/width/... 这些"每帧重建的副本字段"。
//建档时由 maker 的同步赋值（见 objects/maker/Step_1.gml）；这里给无效初值，
//万一有实例没被正确建档，它的 Step 会立刻自我销毁，而不是去读别人的音符。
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
//左右两侧可拖动调整 pos / 宽度的区域宽度（px）。太窄的音符按三等分，保证中间还留得下移动区
drag_edge_w=function(){
    return min(20,sprite_width/3);
}
//光标落在音符的哪一块：-1 左边缘 / 1 右边缘 / 0 中间（移动整条）。只在编辑模式的拖拽里用
mouse_drag_zone=function(){
    if(mouse_x<x+drag_edge_w()) return -1;
    if(mouse_x>x+sprite_width-drag_edge_w()) return 1;
    return 0;
}
hitLightAlp=0;
hitLightSize=1;
finishedHit=false;
