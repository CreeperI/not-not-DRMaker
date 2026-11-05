//难度 / 音符数统计。整表扫一遍，默认 5 秒重算一次（播放中顺延），数字显示在右上角 FPS 行。
//移植自旧版：obj_*[i] 并行数组 → note 结构体；obj_oya[i] 当下标 → 用 oya_ref 取父音符；
//mm_get_length()（GM8 扩展，已不存在）→ audio_sound_length()。

//播放中不重算，避免边播边算掉帧
if(play)
{
    alarm[2]=fps;
    exit;
}

var _n,_pn,_len,_w,_h,_r,_i;
DIF_CNT=0;
ONPU_CNT=0;

for(_i=0;_i<array_length(note_list);_i+=1)
{
    _n=note_list[_i];
    if(!is_struct(_n) || _n.nid<0 || _n.kind<1) continue;

    ONPU_CNT+=1;
    DIF_CNT+=1;
    if(_n.pos+_n.width/2<4 || _n.pos+_n.width/2>12) DIF_CNT+=0.1;
    if(_n.width<=3) DIF_CNT+=0.05;
    if(_n.width<=2) DIF_CNT+=0.05;
    if(_n.width<=1) DIF_CNT+=0.2;
    if(_n.kind==2) DIF_CNT+=0.1;
    if(_n.kind==9) DIF_CNT+=0.2;
    if(_n.kind==13 || _n.kind==14) DIF_CNT+=0.4;
    if(_n.kind==15 || _n.kind==16) DIF_CNT+=0.5;

    if(tail(_n.kind))
    {
        DIF_CNT+=0.01;
        _pn=_n.oya_ref;
        if(is_struct(_pn))
        {
            _w=9/((_n.width+_pn.width)/2+2);
            _h=current_ss_to_realtime(_n.ichi+0.1)-current_ss_to_realtime(_pn.ichi);
            _r=1+0.1*abs((_n.pos+_n.width/2)-(_pn.pos+_pn.width/2));
            DIF_CNT-=1;
            DIF_CNT+=_w*_h*_r;
        }
    }
}

_len=0;
if(musicAsset>=0) _len=audio_sound_length(musicAsset);
if(_len>0) DIF_CNT/=_len;

alarm[2]=fps*5;
