//松开左键 = 结束拖拽。
//Global 事件不依赖鼠标位置，任何 onpu 实例都会收到；重复赋 undefined 无害。
//（maker/Step_0 里也有一道 mouse_check_button_released 的兜底，防止一个实例都不存在时漏清。）
maker.drag_note=undefined;
