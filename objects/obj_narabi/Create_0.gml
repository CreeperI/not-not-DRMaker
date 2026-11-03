alarm[0]=2;

OFFSET=0;
BEAT=1;
//BPM / SC 表是**动态数组**：段数 = array_length(...)，不再有 BPM_NUMBER / SCN。
//这里先留空，由 Alarm_0 读谱面时用 array_push 逐段填入（读不到时会补一个默认段）。
bpm_list=[];
sc_list=[];
PLAYSPEED=1;

maxid=0;

DIFTEST=0;
onpu_cnt=0;
idx=0;

//整理音符 ID 用的**一次性工作区**：本对象把 maker 刚存好的谱面读回来，
//按时间排序、把 ID 压紧成连续下标，再写回文件后 game_restart()。
//它不承担编辑职责，也不是和 maker 并存的第二份权威数据 —— 只是要重跑一遍
//同样的数组结构才能做整理，所以这里也建一份。
note_list = array_create(NOTE_SLOTS);

