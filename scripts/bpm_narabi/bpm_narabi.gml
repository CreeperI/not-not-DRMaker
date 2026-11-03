function bpm_narabi() {
	//按 time（小节位置）把 bpm_list 排序
	//⚠️ 内层循环起点写成 j=i 是**原代码就有的缺陷**（正确的冒泡排序内层应从 j=0 开始），
	//   本次只做结构体化、没有改算法 —— 见 PROJECT.md §12 P0 #7。
	//   表未排好序会让 current_ss_to_realtime 的区间判断失配，从而算错全部音符的 ms。
    bpm_list=merge_sort(bpm_list,function(last,this){
        return last.time<this.time;
    })
}
