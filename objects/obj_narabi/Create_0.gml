alarm[0]=2;

OFFSET=0;
BEAT=1;
bpm_list=[];
sc_list=[];
PLAYSPEED=1;

maxid=0;

DIFTEST=0;
onpu_cnt=0;
idx=0;

// 读取刚保存的谱面，按时间排序并重排音符 ID 为 0..n-1，写回文件后重启游戏
note_list = [];

