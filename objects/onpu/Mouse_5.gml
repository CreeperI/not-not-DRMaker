
var n;
n=noteStruct;
if(is_struct(n))
{
    maker.current_oya=n.oya;
    n.nid=-1;   //与 onpu_delete 一致的删除标记（note_exists / kakidashi 都只看 nid）
    n.kind=0;
}
instance_destroy();
