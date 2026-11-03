var s,k,cntmax,c,n,p,ni,np,nw;
c=current_id;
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
            p=note_opt(note_list,n.oya);
            if(!is_struct(p)) p=note_blank();
            k=n.ichi-p.ichi;
            if(k>0.125)
            {
                cntmax=k div 0.125 - (k mod 0.125 == 0);
                current_oya=p.nid;
                for(var j=1;j<=cntmax;j+=1)
                {
                    ni=p.ichi+0.125*j;
                    np=(n.pos-p.pos)/k*0.125*j+p.pos;
                    nw=(n.width-p.width)/k*0.125*j+p.width;
                    //current_id
                    //原代码不初始化 obj_ms/obj_dms，这里保持原样传 0
                    note_list[current_id]=new note(current_id,s,ni,np,nw,0,current_oya,0,0,"");
                    
                    current_oya=current_id;
                    current_id+=1;
                }
                n.oya=current_id-1;
                //实例改由 maker/Begin Step 的同步建档；原来这里手建实例并把
                //kind/ichi/pos/... 塞进去、再用 with(onpu) 回读 oya，都是往
                //"每帧重建的副本"里写值，常驻实例直接读 noteStruct 就够了
            }
        }
        
    }
}
