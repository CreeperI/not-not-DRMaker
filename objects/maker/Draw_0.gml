var ichi_exact_display;

__background_set( e__BG.Alpha, 0, cos(degtorad(current_time mod 7200 / 20))*0.25+0.4 );
specialcolor=$FF9922;
specialcolor2=$993300;
specialcolor3=$331100;

draw_set_color(specialcolor);
//draw_pad
draw_sprite_ext(sprite2,0,0,0,400,900,0,c_white,0.5);



draw_set_valign(fa_top);


draw_sprite(sprite3,0,0,750);



//draw long
draw_set_blend_mode(bm_add);
with(onpu)
{
    //常驻实例只持有 noteStruct（真音符的引用），不再有 kind/ichi/pos/width 这些副本字段
    if(is_struct(noteStruct) && tail(noteStruct.kind))
    {
        //父音符。oya 来自谱面文件，可能指向已删除或从未写入的槽位，
        //用 note_opt 取不到时退回空音符，读出的值与原定长数组的 0/"" 一致
        var pn;
        pn=note_opt(maker.note_list,noteStruct.oya);
        if(!is_struct(pn)) pn=note_blank();
        //长条两端必须和音符本体用同一个位置函数（本体走 note_screen_y / notePosYFromNSC），
        //否则带 NSC 的长音符会出现"身子在 NSC 位置、连线还在线性位置"的分家
        y1=note_screen_y(noteStruct);
        y2=y1;
        y3=note_screen_y(pn);
        y4=y3;
        if(!outview1(y1))
        {
            if(!outview1(y3))
            {
                //dy=750-(maker.note_list[addr].dms-maker.DSHINDO)*0.6*maker.viewy;
            
                    x1=noteStruct.pos*25;
                    x2=noteStruct.pos*25+noteStruct.width*25;
                    x3=pn.pos*25;
                    x4=pn.pos*25+pn.width*25;
                    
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
                    draw_texture(p,x1,y1,x2,y2,x3,y3,x4,y4);
                
            }
        }
    }
    
    
}
draw_set_blend_mode(bm_normal);
//draw help
/*
if(keyboard_check(vk_shift))
{
    if(keyboard_check(vk_alt))
    {
        draw_sprite(sprite12,2,1200,700);
    }
    else
    {
        draw_sprite(sprite12,1,1200,700);
    }
}
else
{
    draw_sprite(sprite12,0,1200,700);
}
if(keyboard_check(vk_control))
{
    draw_sprite(sprite12,3,1200,500);
}
*/

//draw wari
draw_text_shadow(600,450,"Current SNAP : 1 / "+string(current_wari));
draw_text_shadow(600,475,"Current VIEW : "+string_format(viewy,-1,2)+"x");

//draw kind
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


//draw air up
if(global.CHUNITHM)
{
    draw_text_shadow(900,450,"Current AIR : "+string(current_up));
    draw_sprite(sprite26,current_up,900,600)
}

//draw oya
draw_text_shadow(600,600,"Current PARENT : "+string(current_oya));

//draw OFFSET
draw_text_shadow(600,300,"OFFSET : "+string(OFFSET));
//draw BPM
draw_text_shadow(800,300,"BPM : "+string(bpm_list[0].val));
//draw BEAT
//draw_text_shadow(1000,300,"BEAT : "+string(BEAT));
//draw SPEED
draw_text_shadow(800,600,"SPEED : "+string(PLAYSPEED));

//draw AUTOSAVE
if(AUTOSAVE)
{
    draw_set_color(c_black);
    draw_rectangle(592,256,719,272,false);
    draw_set_color(c_white);
    draw_rectangle(593,257,593+(718-593)*(autosave/600),271,false);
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

//draw copy move delete change
//help,height:50,distance_between_block:x->100; y->50
draw_set_alpha(0.3);
if(mouse_in(1000,700,1050,720)){draw_rectangle(950,585,1150,635,0);draw_rectangle(950,635,1050,685,0);}//copy
if(mouse_in(1100,700,1150,720)){draw_rectangle(950,585,1150,635,0);draw_rectangle(950,635,1050,685,0);}//move
if(mouse_in(1200,700,1250,720)){draw_rectangle(950,585,1150,635,0);}//delete
if(mouse_in(1200,600,1250,620)){draw_rectangle(950,585,1150,635,0);}//mirror
if(mouse_in(1200,650,1250,670)){draw_rectangle(950,585,1150,635,0);draw_rectangle(950,635,1050,685,0);}//X

if(mouse_in(1300,600,1350,620)){draw_rectangle(950,635,1150,685,0);}//c_width
if(mouse_in(1300,650,1350,670)){draw_rectangle(950,635,1150,685,0);}//c_pos
if(mouse_in(1300,700,1350,720)){draw_rectangle(950,635,1150,685,0);}//c_kind
if(mouse_in(1300,750,1350,770)){draw_rectangle(950,635,1050,685,0);}//c_del
if(mouse_in(1200,750,1250,770)){draw_rectangle(950,635,1150,685,0);}//c_par
if(mouse_in(1100,750,1150,770)){draw_rectangle(950,635,1050,685,0);draw_rectangle(1050,535,1150,585,0);}//c_nsc
if(mouse_in(1000,750,1050,770)){draw_rectangle(950,635,1050,685,0);draw_rectangle(1050,535,1150,585,0);}//c_dndir


draw_set_alpha(1);
//box
draw_rectangle(1000,600,1050,620,true);//num1
draw_rectangle(1100,600,1150,620,true);//num2
draw_rectangle(1000,650,1050,670,true);//num3
draw_rectangle(1100,650,1150,670,true);//num4
draw_rectangle(1100,550,1150,570,true);//str

draw_rectangle(1000,700,1050,720,true);//copy
draw_rectangle(1100,700,1150,720,true);//move
draw_rectangle(1200,700,1250,720,true);//delete
draw_rectangle(1200,600,1250,620,true);//mirror
draw_rectangle(1200,650,1250,670,true);//X

draw_rectangle(1300,600,1350,620,true);//c_width
draw_rectangle(1300,650,1350,670,true);//c_pos
draw_rectangle(1300,700,1350,720,true);//c_kind
draw_rectangle(1300,750,1350,770,true);//c_del
draw_rectangle(1200,750,1250,770,true);//c_par
draw_rectangle(1100,750,1150,770,true);//c_nsc
draw_rectangle(1000,750,1050,770,true);//c_dndir

draw_set_valign(fa_middle);
draw_set_halign(fa_center);
draw_text_shadow( 975,610,"num1");
draw_text_shadow(1025,610,f_s);
draw_text_shadow(1075,610,"num2");
draw_text_shadow(1125,610,f_e);
draw_text_shadow( 975,660,"num3");
draw_text_shadow(1025,660,t_s);
draw_text_shadow(1075,660,"num4");
draw_text_shadow(1125,660,t_e);
draw_text_shadow(1075,560,"str");
draw_text_shadow(1125,560,"...");
if(mouse_in(1100,550,1150,570)){draw_text_shadow(1065,530,str_input);}//c_nsc text display

draw_text_shadow(1025,710,"copy");
draw_text_shadow(1125,710,"move");
draw_text_shadow(1225,710,"delete");
draw_text_shadow(1225,610,"mirror");
draw_text_shadow(1225,660,"X");

draw_text_shadow(1325,610,"c_width");
draw_text_shadow(1325,660,"c_pos");
draw_text_shadow(1325,710,"c_kind");
draw_text_shadow(1325,760,"c_del");
draw_text_shadow(1225,760,"c_par");
draw_text_shadow(1125,760,"c_nsc");
draw_text_shadow(1025,760,"c_dndir");


draw_set_valign(fa_top);

//draw bpm
draw_set_valign(fa_middle);
draw_set_halign(fa_center);
//draw bpm
draw_text_shadow(1225,70,"add");
draw_text_shadow(1275,70,"reset");
draw_text_shadow(1325,70,"del");
draw_rectangle(1200,80,1250,100,true);
draw_text_shadow(1225,90,"ID");
draw_rectangle(1250,80,1300,100,true);
draw_text_shadow(1275,90,"SS");
draw_rectangle(1300,80,1350,100,true);
draw_text_shadow(1325,90,"BPM");
for(var i=dBPM;i<min(dBPM+maxDisplay,array_length(bpm_list));i+=1)
{
    draw_rectangle(1200,100+(i-dBPM)*20,1250,120+(i-dBPM)*20,true);
    draw_text_shadow(1225,110+(i-dBPM)*20,i);
    draw_rectangle(1250,100+(i-dBPM)*20,1300,120+(i-dBPM)*20,true);
    draw_text_shadow(1275,110+(i-dBPM)*20,bpm_list[i].time);
    draw_rectangle(1300,100+(i-dBPM)*20,1350,120+(i-dBPM)*20,true);
    draw_text_shadow(1325,110+(i-dBPM)*20,bpm_list[i].val);
}
//draw speed change
draw_text_shadow(1425,50,"copy");//new
draw_text_shadow(1425,70,"add");
draw_text_shadow(1475,70,"reset");
draw_text_shadow(1525,70,"del");
draw_rectangle(1400,80,1450,100,true);
draw_text_shadow(1425,90,"ID");
draw_rectangle(1450,80,1500,100,true);
draw_text_shadow(1475,90,"SCI");
draw_rectangle(1500,80,1550,100,true);
draw_text_shadow(1525,90,"SC");
for(var i=dSC;i<min(dSC+maxDisplay,array_length(sc_list));i+=1)
{
    draw_rectangle(1400,100+(i-dSC)*20,1450,120+(i-dSC)*20,true);
    draw_text_shadow(1425,110+(i-dSC)*20,i);
    draw_rectangle(1450,100+(i-dSC)*20,1500,120+(i-dSC)*20,true);
    draw_text_shadow(1475,110+(i-dSC)*20,string_format(sc_list[i].time,-1,3));
    draw_rectangle(1500,100+(i-dSC)*20,1550,120+(i-dSC)*20,true);
    draw_text_shadow(1525,110+(i-dSC)*20,sc_list[i].val);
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
        draw_rectangle(402,750-(realtime_to_current_ss(lrc_ed[i]*1000)-current_sss)*600*viewy,416,750-(realtime_to_current_ss(lrc_st[i]*1000)-current_sss)*600*viewy,0);
        draw_set_alpha(1);
        draw_text(402,725-(realtime_to_current_ss(lrc_st[i]*1000)-current_sss)*600*viewy,lrc_tx[i]);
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
                draw_text_transformed(room_width/2+2,room_height-64+2,lrc_tx[i],1/h,1,0);
                draw_set_color(c_red);
                draw_text_transformed(room_width/2,room_height-64,lrc_tx[i],1/h,1,0);
            }
        }
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }
}

//draw fps
draw_set_halign(fa_right);
t="FPS : "+string_format(fps_real,3,0);

if(play)
{
    t+="#Current time : "+string(SHINDO/1000);
    t+="#Current dtime : "+string(DSHINDO/1000);
    t+="#Current audio pos : "+string(audio_sound_get_track_position(musicID));
}
else
{
    t+="#Current time : "+string(current_ss_to_realtime(current_ss)-OFFSET);
}

t+="#DIF : "+string(DIF_CNT);
t+="#NUM : "+string(ONPU_CNT);
draw_text_shadow(1500,0,t);
draw_set_halign(fa_left);

//draw_mouse==draw_set_blend_mode(bm_add);
if(naka())
{
    draw_sprite_ext(sprite5,0,current_pos*25,750-jy*600*viewy,current_width/100*25,1,0,c_white,1);
    draw_sprite_ext(sprite5,1,current_pos*25,750-jy*600*viewy,current_width/100*25,1,0,c_white,mouse_light);
}
draw_set_blend_mode(bm_normal);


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
for(var i=0;i<=16;i+=1)
{
    draw_set_alpha(0.5)
    if(i mod 2 == 0)
    {
        draw_set_color(c_gray);
    }
    else
    {
        draw_set_color(c_white);
    }
    if (i/16==0.5) { draw_set_alpha(1); draw_line_width(i*25,0,i*25,900,3)}
    draw_line(i*25,0,i*25,900)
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
        distanceToJudge=" (d: "+numFormatter((750-ssLineY)/(600*viewy),4)+")"
        draw_line(0,ssLineY,400,ssLineY);
        if ( exactFracInt!=0 ){
            draw_text_shadow(420,ssLineY,"."+string(ceil(frac(i/current_wari)*10000))+distanceToJudge);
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
            draw_line_width_color(0,line_y,400,line_y,4,colWhite,colWhite);
            if (i==0){
                ichi_display=string(floor(current_sss));
                ichi_exact_display=string(current_sss);
            }
            draw_set_color(colWhite)
            draw_text_shadow(420,750-600*i*viewy+frac(current_sss)*600*viewy,ichi_display+distanceToJudge);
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
            draw_line_color(401,ln_y_bpm,500,ln_y_bpm,$9999FF,$9999FF);
            draw_text_color(450,ln_y_bpm,string_hash_to_newline("BPM->"+string(bpm_list[i].val)),$9999FF,$9999FF,$9999FF,$9999FF,1);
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
            draw_line_color(401,ln_y_bpm,500,ln_y_bpm,$9999FF,$9999FF);
            draw_text_color(450,ln_y_bpm,string_hash_to_newline("BPM->"+string(bpm_list[i].val)),$9999FF,$9999FF,$9999FF,$9999FF,1);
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
            draw_line_color(401,ln_y_sc,500,ln_y_sc-2,$449944,$449944);
            draw_text_color(450,ln_y_sc,string_hash_to_newline("SC->"+string(sc_list[i].val)),$449944,$449944,$449944,$449944,1);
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
            draw_line_color(401,ln_y_sc,500,ln_y_sc-2,$449944,$449944);
            draw_text_color(450,ln_y_sc,string_hash_to_newline("SC->"+string(sc_list[i].val)),$449944,$449944,$449944,$449944,1);
        }
    }
}

/* */
/*  */
