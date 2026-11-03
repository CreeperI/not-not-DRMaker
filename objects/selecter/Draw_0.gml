__background_set( e__BG.Alpha, 0, cos(degtorad(current_time mod 7200 / 20))*0.25+0.4 );

if(list_num>0)
{
    draw_set_valign(fa_middle);
    draw_set_halign(fa_left);
    draw_set_font(global.FONT_M);
    
    for(var i=0;i<list_num;i+=1)
    {
        draw_set_color(c_black);
        draw_roundrect(x+1,y+50*i+1,x+501,y+41+50*i,true);
        draw_set_color(c_white);
        
        draw_set_alpha(0.5);
        if(mouse_in(x,y+50*i,x+500,y+40+50*i))
        {
            draw_roundrect(x,y+50*i,x+500,y+40+50*i,false);
        }
        if(i==select)
        {
            draw_roundrect(x,y+50*i,x+500,y+40+50*i,false);
        }
        draw_set_alpha(1);
        
        draw_roundrect(x,y+50*i,x+500,y+40+50*i,true);
        draw_set_color(c_black);
        draw_text(x+21,y+21+50*i,list_key[i]);
        draw_set_color(c_white);
        draw_text(x+20,y+20+50*i,list_key[i]);
    }
    draw_set_valign(fa_middle);
    draw_set_halign(fa_center);
    if(select>=0)
    {
        //draw center line No.01
        draw_set_color(c_black);
        draw_line(x+526,26,x+526,room_height-26);
        draw_set_color(c_white);
        draw_line(x+525,25,x+525,room_height-25);

        for(var i=0;i<50;i+=1)
        {
            draw_set_color(c_black);
            draw_roundrect(x+551+50*(i mod 10),y+1+50*select+50*(i div 10),x+591+50*(i mod 10),y+41+50*select+50*(i div 10),true);
            draw_set_color(c_blue);
            draw_set_alpha(0.5);
            if(file_exist[i])
            {
                draw_roundrect(x+550+50*(i mod 10),y+50*select+50*(i div 10),x+590+50*(i mod 10),y+40+50*select+50*(i div 10),false);
            }
            draw_set_color(c_orange);
            if(i==select2)
            {
                draw_roundrect(x+550+50*(i mod 10),y+50*select+50*(i div 10),x+590+50*(i mod 10),y+40+50*select+50*(i div 10),false);
                draw_sprite(spr_select_hard,current_time mod 1000 / 100,x+570+50*(i mod 10),y+20+50*select+50*(i div 10));
            }
            draw_set_color(c_green);
            if(i==select3 && select3!=select2)
            {
                draw_roundrect(x+550+50*(i mod 10),y+50*select+50*(i div 10),x+590+50*(i mod 10),y+40+50*select+50*(i div 10),false);
                draw_sprite(spr_select_hard,current_time mod 1000 / 100,x+570+50*(i mod 10),y+20+50*select+50*(i div 10));
            }
            draw_set_color(c_white);
            if(mouse_in(x+550+50*(i mod 10),y+50*select+50*(i div 10),x+590+50*(i mod 10),y+40+50*select+50*(i div 10)))
            {
                draw_roundrect(x+550+50*(i mod 10),y+50*select+50*(i div 10),x+590+50*(i mod 10),y+40+50*select+50*(i div 10),false);
            }
            
            draw_set_alpha(1);
            draw_roundrect(x+550+50*(i mod 10),y+50*select+50*(i div 10),x+590+50*(i mod 10),y+40+50*select+50*(i div 10),true);
            draw_set_color(c_black);
            draw_text(x+571+50*(i mod 10),y+21+50*select+50*(i div 10),string(i));
            draw_set_color(c_white);
            draw_text(x+570+50*(i mod 10),y+20+50*select+50*(i div 10),string(i));
        }
        if(select2!=-1)
        {
            //draw center line No.02
            draw_set_color(c_black);
            draw_line(x+1076,26,x+1076,room_height-26);
            draw_set_color(c_white);
            draw_line(x+1075,25,x+1075,room_height-25);
            //DEVELOPER OPTION
            draw_set_color(c_black);
            draw_text(x+1251,y- 9+50*select,"- DEVELOPER OPTION -");
            draw_set_color(c_white);
            draw_text(x+1250,y-10+50*select,"- DEVELOPER OPTION -");
            
            //Select One Number
            if(select2==select3)
            {
                if(file_exist[select2])
                {
                    //OPEN DELETE CANCEL
                    draw_set_color(c_white);
                    draw_roundrect(x+1100,y+50+50*select,x+1400,y+90+50*select,true);
                    draw_roundrect(x+1100,y+100+50*select,x+1400,y+140+50*select,true);
                    draw_roundrect(x+1100,y+150+50*select,x+1400,y+190+50*select,true);
                    
                    draw_set_alpha(0.5);
                    if(mouse_in(x+1100,y+50+50*select,x+1400,y+90+50*select))
                    {
                        draw_set_color(c_blue);
                        draw_roundrect(x+1100,y+50+50*select,x+1400,y+90+50*select,false);
                        draw_set_color(c_white);
                    }
                    if(mouse_in(x+1100,y+100+50*select,x+1400,y+140+50*select))
                    {
                        draw_set_color(c_red);
                        draw_roundrect(x+1100,y+100+50*select,x+1400,y+140+50*select,false);
                        draw_set_color(c_white);
                    }
                    if(mouse_in(x+1100,y+150+50*select,x+1400,y+190+50*select))
                    {
                        draw_roundrect(x+1100,y+150+50*select,x+1400,y+190+50*select,false);
                    }
                    draw_set_alpha(1);
                    
                    draw_text(x+1250,y+70+50*select,"OPEN <"+keyword+"."+string(select2)+">");
                    draw_text(x+1250,y+120+50*select,"DELETE FILE");
                    draw_text(x+1250,y+170+50*select,"BACK");
                }
                else
                {
                    //NEW CANCEL
                    draw_set_color(c_white);
                    draw_roundrect(x+1100,y+50+50*select,x+1400,y+90+50*select,true);
                    draw_roundrect(x+1100,y+100+50*select,x+1400,y+140+50*select,true);
                    
                    draw_set_alpha(0.5);
                    if(mouse_in(x+1100,y+50+50*select,x+1400,y+90+50*select))
                    {
                        draw_set_color(c_blue);
                        draw_roundrect(x+1100,y+50+50*select,x+1400,y+90+50*select,false);
                        draw_set_color(c_white);
                    }
                    if(mouse_in(x+1100,y+100+50*select,x+1400,y+140+50*select))
                    {
                        draw_roundrect(x+1100,y+100+50*select,x+1400,y+140+50*select,false);
                    }
                    draw_set_alpha(1);
                    
                    draw_text(x+1250,y+70+50*select,"NEW PROJECT");
                    draw_text(x+1250,y+120+50*select,"CANCEL");
                    
                }
            }
            else
            {
                //Open Select2 Write Select3
                    draw_set_color(c_white);
                    draw_roundrect(x+1100,y+50+50*select,x+1400,y+90+50*select,true);
                    draw_roundrect(x+1100,y+100+50*select,x+1400,y+140+50*select,true);
                    
                    draw_set_alpha(0.5);
                    if(mouse_in(x+1100,y+50+50*select,x+1400,y+90+50*select))
                    {
                        draw_set_color(c_green);
                        draw_roundrect(x+1100,y+50+50*select,x+1400,y+90+50*select,false);
                        draw_set_color(c_white);
                    }
                    if(mouse_in(x+1100,y+100+50*select,x+1400,y+140+50*select))
                    {
                        draw_roundrect(x+1100,y+100+50*select,x+1400,y+140+50*select,false);
                    }
                    draw_set_alpha(1);
                    
                    draw_text(x+1250,y+70+50*select,"COPY FILE "+string(select2)+" to "+string(select3));
                    draw_text(x+1250,y+120+50*select,"CANCEL");
            }
        }
    }
}

