//常驻实例（每个音符一个，由 maker/Begin Step 的同步建档）：
noteStruct=note_opt(maker.note_list,addr);

//音符被删（nid<0 / kind<1）、addr 越界、或是野实例 → 自我销毁；
//重新进入可视区间时，maker 的同步会再建一个。
if(!is_struct(noteStruct) || noteStruct.nid < 0 || noteStruct.kind < 1)
{
    instance_destroy();
}


