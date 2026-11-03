/*
设计目标：
 * 显示列表
 * 能够随时展开/收起列表
 * 能够通过点中间的部分来直接修改

*/
source=[];              //数据源
shown=true;             //当前是否展开
updater=undefined;      //修改完表后自动运行这个函数
colname=["None"];       //每一列的表头
coldata=[""];           //每一列对应的键
maxrow=20;
height=200;             //表格高度
width=200;              //表格宽度
linecol=$FF9922;
