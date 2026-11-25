var s,k,cntmax,c,n,p,ni,np,nw;
undo_begin("Insert center notes");
c=array_length(note_list);
for(var i=0;i<c;i+=1)
{
    n=note_list[i];
    if(is_struct(n) && n.nid>=0 && n.kind>=1)
    {
        if(tail(n.kind))
        {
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
            p=n.oya_ref;
            if(!is_struct(p)) p=note_blank();
            k=n.ichi-p.ichi;
            if(k>0.125)
            {
                cntmax=k div 0.125 - (k mod 0.125 == 0);
                current_oya=p.nid;
                current_oya_ref=p;
                for(var j=1;j<=cntmax;j+=1)
                {
                    ni=p.ichi+0.125*j;
                    np=(n.pos-p.pos)/k*0.125*j+p.pos;
                    nw=(n.width-p.width)/k*0.125*j+p.width;
                    //原代码不初始化 obj_ms/obj_dms（传 0），这些中继音符在变速预览（SCMODE）里
                    //就会按 dms=0 定位到屏幕外，这里按 ichi 补算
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
                //实例改由 maker/Begin Step 的同步建档；原来这里手建实例并把
                //kind/ichi/pos/... 塞进去、再用 with(onpu) 回读 oya，都是往
                //"每帧重建的副本"里写值，常驻实例直接读 noteStruct 就够了
            }
        }
        
    }
}
