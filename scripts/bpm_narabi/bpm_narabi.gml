function bpm_narabi() {
    bpm_list=merge_sort(bpm_list,function(last,this){
        return last.time<this.time;
    })
}
