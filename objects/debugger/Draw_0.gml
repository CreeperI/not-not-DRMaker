if (!enabled){
    exit;
}
draw_set_color(c_white)
draw_set_halign(fa_left)
draw_text_shadow(590,800,"Current_Width: "+string(maker.current_width));
draw_text_shadow(590,820,"Current_Pos: "+string(maker.current_pos));
draw_text_shadow(590,840,"Current_SS: "+string(maker.current_ss))



//note info
draw_text_shadow(infox,infoy,"Current PARENT Info:");
var curNoteID;
curNoteID=maker.current_oya;
//current_oya_ref 是 current_oya 解析好的引用；取不到则显示空音符的值
var cn;
cn=maker.current_oya_ref;
if(!is_struct(cn)) cn=note_blank();
draw_text_shadow(infox,infoy+dis_btw_info,"Nid: "+string(curNoteID));
draw_text_shadow(infox,infoy+dis_btw_info*2,"Kind: "+string(cn.kind));
draw_text_shadow(infox,infoy+dis_btw_info*3,"Time: "+string(cn.ichi));
draw_text_shadow(infox,infoy+dis_btw_info*4,"Pos: "+string(cn.pos));
draw_text_shadow(infox,infoy+dis_btw_info*5,"Width: "+string(cn.width));
draw_text_shadow(infox,infoy+dis_btw_info*6,"Parent: "+string(cn.oya));
draw_text_shadow(infox,infoy+dis_btw_info*7,"NSC:");
draw_text_shadow(infox,infoy+dis_btw_info*8,string(cn.up));
draw_text_shadow(infox,infoy+dis_btw_info*9,"Dndir: "+string(cn.dndir));

