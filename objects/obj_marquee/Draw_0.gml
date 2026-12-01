if(!grab || !dragging) exit;

draw_set_alpha(1);
draw_thick_rect(min(x0,x1),min(y0,y1),max(x0,x1),max(y0,y1),true,line_thick,line_col,fill_col,fill_alpha);
