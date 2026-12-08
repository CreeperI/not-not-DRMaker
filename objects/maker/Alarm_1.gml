var s,k,cntmax,c,n,p,ni,np,nw,current_oya,current_oya_ref;
undo_begin("Insert center notes");
c=array_length(note_list);
for(var i=0;i<c;i+=1)
{
    n=note_list[i];
    if(is_struct(n) && n.nid>=0 && n.kind>=1)
    {
        if(tail(n.kind))
        {
            s=0;
            if(n.kind==4)s=11;
            if(n.kind==6)s=6;
            if(n.kind==7)s=6;
            if(n.kind==8)s=12;
            if(n.kind==11)s=11;
            if(n.kind==12)s=12;
            if(n.kind==17)s=17;
            if(n.kind==18)s=17;
            if(n.kind==19)s=19;
            if(n.kind==20)s=19;
            if(n.kind==21)s=21;
            if(n.kind==22)s=21;
            if(n.kind==23)s=23;
            if(n.kind==24)s=23;
            if(s==0) continue;
            p=n.oya_ref;
            if(!is_struct(p) || p.nid<0 || p.kind<1) continue;
            k=n.ichi-p.ichi;
            if(k>0.125)
            {
                cntmax = ceil(k * 8 - 0.000001) - 1;
                if(cntmax>0)
                {
                    current_oya=p.nid;
                    current_oya_ref=p;
                    for(var j=1;j<=cntmax;j+=1)
                    {
                        ni=p.ichi+0.125*j;
                        np=(n.pos-p.pos)/k*0.125*j+p.pos;
                        nw=(n.width-p.width)/k*0.125*j+p.width;
                        var _ms;
                        _ms=(current_ss_to_realtime(ni)-OFFSET)*1000;
                        var _c=new note(next_nid,s,ni,np,nw,0,current_oya,_ms,scr_SHINDO_to_DSHINDO(_ms+OFFSET*1000),"");
                        _c.oya_ref=current_oya_ref;
                        array_push(note_list,_c);
                        note_bin_add(note_bins,_c);
                        undo_touch_new(_c);
                        next_nid+=1;
                        
                        current_oya=_c.nid;
                        current_oya_ref=_c;
                    }
                    undo_touch(n);
                    n.oya=current_oya;
                    n.oya_ref=current_oya_ref;
                }
            }
        }
        
    }
}
