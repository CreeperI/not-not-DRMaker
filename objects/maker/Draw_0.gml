if (!view_updated){
	view_updated=true;
	var M=[];
	array_copy(M,0,defaultvmat,0,16)
	for (var i=0;i<4;i++){
		var mx=round(random_range(0,1));
		var my=round(random_range(0,1));
		M[mx+4*my]+=random_range(0.1,-0.1);
	}
	camera_set_view_mat(view_camera[0],M);
}

var ichi_exact_display;
var _track_r = track_x + track_w;

layer_background_alpha(BG,cos(degtorad(current_time mod 7200 / 20))*0.25+0.4)
draw_set_color(specialcolor);
//draw_pad
draw_sprite_ext(sprite2,0,track_x,0,track_w,900,0,c_white,0.5);



draw_set_valign(fa_top);


draw_sprite_ext(sprite3,0,track_x,750,track_w/400,1,0,c_white,1);



//draw long
gpu_set_blendmode(bm_add);
with(onpu)
{
    if(is_struct(noteStruct) && tail(noteStruct.kind))
    {
        var pn;
        pn=noteStruct.oya_ref;
        if(!is_struct(pn)) pn=note_blank();
        // 条身两端按不带 NSC 的位置计算，NSC 只改变条头位置
        y1=note_screen_y_plain(noteStruct);
        y3=note_screen_y_plain(pn);
        if(pn.kind>=1 && quad_visible(y1,y3))
        {
                //dy=750-(maker.note_list[addr].dms-maker.DSHINDO)*0.6*maker.viewy;
            
                    x1=track_pos_to_x(noteStruct.pos);
                    x2=x1+track_width_to_px(noteStruct.width);
                    x3=track_pos_to_x(pn.pos);
                    x4=x3+track_width_to_px(pn.width);
                    
                    if(noteStruct.kind==4||noteStruct.kind==11)
                    {
                        p=p_yellow;
                    }
                    else if(noteStruct.kind==6||noteStruct.kind==7)
                    {
                        p=p_blue;
                    }
                    else if(noteStruct.kind==17||noteStruct.kind==18)
                    {
                        p=p_red;
                    }
                    else if(noteStruct.kind==19||noteStruct.kind==20)
                    {
                        p=p_high;
                    }
                    else if(noteStruct.kind==21||noteStruct.kind==22)
                    {
                        p=p_low;
                    }
                    else if(noteStruct.kind==23||noteStruct.kind==24)
                    {
                        p=p_mover;
                    }
                    else 
                    {
                        p=p_green;
                    }
                    draw_texture(p,x1,x2,x3,x4,y1,y3);
        }
    }
}
gpu_set_blendmode(bm_normal);


//draw wari
draw_text_shadow(600,425,"Current POS_DIV : "+string(pos_grid));
draw_text_shadow(600,450,"Current SNAP : 1 / "+string(current_wari));
draw_text_shadow(600,475,"Current VIEW : "+string_format(viewy,-1,2)+"x");

//draw kind
if (!edit_mode)
{
	draw_text_shadow(600,500,"Current NOTE : "+onpu_text[current_kind]+" ( "+string(current_kind)+" / "+string(kind_max[current_kindmax])+" )");
	if(global.HARD>=3)
	{
	    cpre=current_kind-1-1;if(cpre<0){cpre+=9;}
	    cnxt=current_kind-1+1;if(cnxt>8){cnxt-=9;}
	}
	else
	{
	    cpre=current_kind-1-1;if(cpre<0){cpre+=7;}
	    cnxt=current_kind-1+1;if(cnxt>7){cnxt-=8;}
	}


	cpre=current_kind-1-1;if(cpre<0){cpre+=kind_max[current_kindmax];}
	cnxt=current_kind-1+1;if(cnxt>=kind_max[current_kindmax]){cnxt=0;}

	draw_sprite_ext(sprite23,cpre,550,550,0.8,0.8,0,c_white,kind_light);
	draw_sprite(sprite23,current_kind-1,650,550);
	draw_sprite_ext(sprite23,cnxt,750,550,0.8,0.8,0,c_white,kind_light);
	if(in_track() && drag_note==undefined && track_drag==0)
	{
    draw_sprite_ext(sprite5,0,track_pos_to_x(current_pos),750-jy*600*viewy,track_width_to_px(current_width)/100,1,0,c_white,1);
    draw_sprite_ext(sprite5,1,track_pos_to_x(current_pos),750-jy*600*viewy,track_width_to_px(current_width)/100,1,0,c_white,mouse_light);
	}
}

//draw oya
draw_text_shadow(600,600,"Current PARENT : "+string(current_oya));

//draw OFFSET
draw_text_shadow(600,300,"OFFSET : "+string(OFFSET));
//draw BPM
draw_text_shadow(800,300,"BPM : "+string(bpm_list[0].val));
//draw BEAT
draw_text_shadow(1000,300,"BEAT : "+string(BEAT));
//draw SPEED
draw_text_shadow(800,600,"SPEED : "+string(PLAYSPEED));

//draw AUTOSAVE
if(AUTOSAVE)
{
    var _prog;
    _prog=0;
    if(alarm[0]>=0) _prog=1-alarm[0]/(fps*SAVE_DURATION);
    _prog=clamp(_prog,0,1);
    draw_set_color(c_black);
    draw_rectangle(592,256,719,272,false);
    draw_set_color(c_white);
    draw_rectangle(593,257,593+(718-593)*_prog,271,false);
}
draw_set_color(specialcolor);
//draw SND switch
if(SOUND)
{
    draw_text_shadow(800,172,"SOUND ON");
}
else
{
    draw_text_shadow(800,172,"SOUND OFF");
}

draw_set_alpha(1);
//box
draw_rectangle(1000,600,1050,620,true);//num1
draw_rectangle(1100,600,1150,620,true);//num2
draw_rectangle(1000,650,1050,670,true);//num3
draw_rectangle(1100,650,1150,670,true);//num4
draw_rectangle(1100,550,1150,570,true);//str

draw_set_valign(fa_middle);
draw_set_halign(fa_center);
draw_text_shadow( 975,610,"b_from");
draw_text_shadow(1025,610,f_s);
draw_text_shadow(1075,610,"b_to");
draw_text_shadow(1125,610,f_e);
draw_text_shadow( 975,660,"val1");
draw_text_shadow(1025,660,t_s);
draw_text_shadow(1075,660,"val2");
draw_text_shadow(1125,660,t_e);
draw_text_shadow(1075,560,"str");
draw_text_shadow(1125,560,"...");
if(mouse_in(1100,550,1150,570)){draw_text_shadow(1065,530,str_input);}//c_nsc text display


draw_set_valign(fa_top);

//draw bpm
draw_set_valign(fa_middle);
draw_set_halign(fa_center);
draw_set_font(global.FONT);
var _tbl=timing_table_metrics();
var _tbl_cw=_tbl.col_w;
var _tbl_ch=_tbl.row_h;
var _tbl_sx=_tbl.sc_x;

//draw bpm
draw_text_shadow(1200+_tbl_cw*0.5,70,"add");
draw_text_shadow(1200+_tbl_cw*1.5,70,"reset");
draw_text_shadow(1200+_tbl_cw*2.5,70,"del");
//draw speed change
draw_text_shadow(_tbl_sx+_tbl_cw*0.5,50,"copy");//new
draw_text_shadow(_tbl_sx+_tbl_cw*0.5,70,"add");
draw_text_shadow(_tbl_sx+_tbl_cw*1.5,70,"reset");
draw_text_shadow(_tbl_sx+_tbl_cw*2.5,70,"del");

draw_set_valign(fa_top);
var _bpm_last=min(dBPM+maxDisplay,array_length(bpm_list));
draw_table_grid(1200,80,_tbl_cw,_tbl_ch,3,1+max(_bpm_last-dBPM,0));
draw_text_shadow(1200+_tbl_cw*0.5,83-_tbl.text_off,"ID");
draw_text_shadow(1200+_tbl_cw*1.5,83-_tbl.text_off,"SS");
draw_text_shadow(1200+_tbl_cw*2.5,83-_tbl.text_off,"BPM");
for(var i=dBPM;i<_bpm_last;i+=1)
{
    var _ty=80+_tbl_ch*(i-dBPM+1)+4-_tbl.text_off;
    draw_text_shadow(1200+_tbl_cw*0.5,_ty,num_table(i));
    draw_text_shadow(1200+_tbl_cw*1.5,_ty,num_table(bpm_list[i].time));
    draw_text_shadow(1200+_tbl_cw*2.5,_ty,num_table(bpm_list[i].val));
}
var _sc_last=min(dSC+maxDisplay,array_length(sc_list));
draw_table_grid(_tbl_sx,80,_tbl_cw,_tbl_ch,3,1+max(_sc_last-dSC,0));
draw_text_shadow(_tbl_sx+_tbl_cw*0.5,83-_tbl.text_off,"ID");
draw_text_shadow(_tbl_sx+_tbl_cw*1.5,83-_tbl.text_off,"SCI");
draw_text_shadow(_tbl_sx+_tbl_cw*2.5,83-_tbl.text_off,"SC");
for(var i=dSC;i<_sc_last;i+=1)
{
    var _ty=80+_tbl_ch*(i-dSC+1)+4-_tbl.text_off;
    draw_text_shadow(_tbl_sx+_tbl_cw*0.5,_ty,num_table(i));
    draw_text_shadow(_tbl_sx+_tbl_cw*1.5,_ty,num_table(sc_list[i].time));
    draw_text_shadow(_tbl_sx+_tbl_cw*2.5,_ty,num_table(sc_list[i].val));
}
draw_set_valign(fa_top);
//

if(global.LRC)
{
    draw_set_color(c_red);
    
    draw_set_font(global.FONT);
    for(var i=0;i<lrc_cnt;i+=1)
    {
        draw_set_alpha(0.2);
        draw_rectangle(_track_r+2,750-(realtime_to_current_ss(lrc_ed[i]*1000)-current_sss)*600*viewy,_track_r+16,750-(realtime_to_current_ss(lrc_st[i]*1000)-current_sss)*600*viewy,0);
        draw_set_alpha(1);
        ui_text(_track_r+2,725-(realtime_to_current_ss(lrc_st[i]*1000)-current_sss)*600*viewy,lrc_tx[i]);
    }
    
    draw_set_color(specialcolor);

    if(play)
    {
        draw_set_font(global.FONT_L);
        draw_set_halign(fa_center);
        draw_set_valign(fa_bottom);
        for(var i=0;i<lrc_cnt;i+=1)
        {
            if(SHINDO/1000>lrc_st[i] && SHINDO/1000<lrc_ed[i])
            {
                h=max((string_width(lrc_tx[i])/1600),1);
                draw_set_color(c_black);
                ui_text_transformed(room_width/2+2,room_height-64+2,lrc_tx[i],1/h,1,0);
                draw_set_color(c_red);
                ui_text_transformed(room_width/2,room_height-64,lrc_tx[i],1/h,1,0);
            }
        }
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }
}

//draw fps
draw_set_halign(fa_right);
draw_set_valign(fa_bottom);
t="FPS : "+string_format(fps,3,0);

if(play)
{
    t+="#Current time : "+string(SHINDO/1000);
    t+="#Current dtime : "+string(DSHINDO/1000);
}
else
{
    t+="#Current time : "+string(current_ss_to_realtime(current_ss)-OFFSET);
}

t+="#DIF : "+string(DIF_CNT);
t+="#NUM : "+string(ONPU_CNT);
draw_text_shadow(1550,850,t);
draw_set_valign(fa_top);
draw_set_halign(fa_left);

gpu_set_blendmode(bm_normal);


/* */
//draw_ssline
var colWhite,colDefaultBeat,colPurple,colBlue,colGreen;
colWhite=make_color_rgb(230,230,230);
colDefaultBeat=make_color_rgb(100,100,100);
colPurple=make_color_rgb(146,0,199);
colBlue=make_color_rgb(0,130,190);
colGreen=make_color_rgb(0,166,36)
draw_set_valign(fa_center);

//draw_GridLine
for(var i=0;i<=pos_grid;i+=1)
{	
	var posx=track_x+i*(track_w/pos_grid)
    draw_set_alpha(0.5)
	
    if(i mod 2 == 0)
    {
        draw_set_color(c_gray);
    }
    else
    {
        draw_set_color(c_white);
    }
    if ( abs(posx - (track_x+track_w/2)) < 0.001 ) {
		draw_set_color(c_white);
		draw_set_alpha(1);
		draw_line_width(posx,0,posx,900,3)
		continue;
	}
    draw_line(posx,0,posx,900)
}

draw_set_alpha(1)

//draw SSLine
if(!SCMODE)
{
    var ssLineY;
    ssLineY=0
    for(var i=0;ssLineY>=0;i+=1)
    {   
        var multipliedFracInt,exactFracInt,distanceToJudge;
        multipliedFracInt=ceil(frac(4*i/current_wari)*10000);
        exactFracInt=ceil(frac(i/current_wari)*10000);
        switch (multipliedFracInt){
            case 0:
                draw_set_color(colWhite)
                break;
            case 1667:
            case 8334:
            case 3334:
            case 6667:
                draw_set_color(colGreen)
                break;
            case 2500:
            case 7500:
                draw_set_color(colPurple)
                break;
            case 5000:
                draw_set_color(colBlue)
                break;
            default:
                draw_set_color(colDefaultBeat)
                break;
        }
        ssLineY=750-(600*viewy/current_wari)*i+frac(current_sss)*600*viewy;
        distanceToJudge=" (d: "+string_format((750-ssLineY)/(600*viewy),0,4)+")"
        draw_line(track_x,ssLineY,_track_r,ssLineY);
        if ( exactFracInt!=0 ){
            draw_text_shadow(_track_r+20,ssLineY,"."+string(ceil(frac(i/current_wari)*10000))+distanceToJudge);
        }
    }
}

if(!SCMODE)
{
        var line_y,distanceToJudge;
        line_y=0;
        for(var i=0;line_y>=0;i+=1)
            
        {  
            ichi_display=string(floor(current_sss)+i);
            ichi_exact_display=string(current_sss+i);
            line_y=750-600*i*viewy+frac(current_sss)*600*viewy
            distanceToJudge=" (d: "+numFormatter((750-line_y)/(600*viewy),4)+")"
            draw_line_width_color(track_x,line_y,_track_r,line_y,4,colWhite,colWhite);
            if (i==0){
                ichi_display=string(floor(current_sss));
                ichi_exact_display=string(current_sss);
            }
            draw_set_color(colWhite)
            draw_text_shadow(_track_r+20,750-600*i*viewy+frac(current_sss)*600*viewy,ichi_display+distanceToJudge);
        }
}

//draw change bpm
var ln_y_sc,ln_y_bpm;
ln_y_sc=0;
ln_y_bpm=0;
if(!SCMODE)
{
    for(var i=0;i<array_length(bpm_list);i+=1)
    {
        ln_y_bpm=750-(bpm_list[i].time-current_sss)*600*viewy
        if(ln_y_bpm<0) break;
        if(ln_y_bpm<=900)
        {
            draw_line_color(_track_r+1,ln_y_bpm,_track_r+100,ln_y_bpm,$9999FF,$9999FF);
            draw_text_color(_track_r+50,ln_y_bpm,string_hash_to_newline("BPM->"+string(bpm_list[i].val)),$9999FF,$9999FF,$9999FF,$9999FF,1);
        }
    }
}
else
{
    for(var i=0;i<array_length(bpm_list);i+=1)
    {
        ln_y_bpm=750-(scr_SHINDO_to_DSHINDO(bpm_list[i].realtime*1000)-DSHINDO)*0.6*viewy
        if(ln_y_bpm<0) break;
        if(ln_y_bpm<=900)
        {
            draw_line_color(_track_r+1,ln_y_bpm,_track_r+100,ln_y_bpm,$9999FF,$9999FF);
            draw_text_color(_track_r+50,ln_y_bpm,string_hash_to_newline("BPM->"+string(bpm_list[i].val)),$9999FF,$9999FF,$9999FF,$9999FF,1);
        }
    }
}
//draw speed change
draw_set_valign(fa_bottom);
if(!SCMODE)
{
    for(var i=0;i<array_length(sc_list);i+=1)
    {
        ln_y_sc=750-(sc_list[i].time-current_sss)*600*viewy-2;
        if(ln_y_sc<0) break;
        if(ln_y_sc<=900)
        {
            draw_line_color(_track_r+1,ln_y_sc,_track_r+100,ln_y_sc-2,$449944,$449944);
            draw_text_color(_track_r+50,ln_y_sc,string_hash_to_newline("SC->"+string(sc_list[i].val)),$449944,$449944,$449944,$449944,1);
        }
    }
}
else
{
    for(var i=0;i<array_length(sc_list);i+=1)
    {
        ln_y_sc=750-(sc_list[i].scr-DSHINDO)*0.6*viewy-2;
        if(ln_y_sc<0) break;
        if(ln_y_sc<=900)
        {
            draw_line_color(_track_r+1,ln_y_sc,_track_r+100,ln_y_sc-2,$449944,$449944);
            draw_text_color(_track_r+50,ln_y_sc,string_hash_to_newline("SC->"+string(sc_list[i].val)),$449944,$449944,$449944,$449944,1);
        }
    }
}

if(track_hover!=0)
{
    var _hx=(track_hover<0) ? track_x : _track_r;
    draw_set_color(track_drag!=0 ? c_aqua : c_white);
    draw_set_alpha(0.9);
    draw_line_width(_hx,0,_hx,900,3);
    draw_set_alpha(1);
}

/* */
/*  */
