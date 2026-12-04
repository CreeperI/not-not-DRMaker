# AGENTS.md

## 项目概述
- 这是一个 GameMaker Studio 2（IDE 2026.1.1.34）音游制谱器，代码分散在各个 Object 的事件和 `scripts/` 的全局函数中。
- 谱面样例在 `notes/` 下（已被 gitignore，仅本地存在），文件名带 `(Chart Sample)`。文件前半部分是 `#KEY=VALUE;` 配置，后半部分是 `<nid><kind><ichi><pos><width><up><oya>[<dndir>]` 音符行；读取和保存分别在 `scripts/yomikomi/yomikomi.gml` 和 `scripts/kakidashi/kakidashi.gml`。
- GameMaker 文档在 `D:\Documents\Gamemaker_Docs`。快捷键和版本改动见 `datafiles/README.md`、`datafiles/Update.md`。

## 构建与验证
- 不要在当前环境里尝试构建或运行游戏；由用户打包并测试，改动后告诉用户要测什么、预期结果是什么即可。
- 仓库没有命令行测试或检查工具；`scripts/scr_test_*` 只能在游戏内通过 `scr_test_all` 运行。

## 运行时目录与外部文件
- `rooms/room_init/RoomCreationCode.gml` 里定义了所有外部文件目录。目前 `path_prefix` 写死为 `D:/rg/not not DRMaker v1.1/`（不是 `program_directory`），遇到读不到文件或改了文件没反应时先看这里。
- `datafiles/EXTERNAL TOOLS/core/` 是 Lua 运行时，不要修改里面的文件。
- 修改 `datafiles/` 下的文件后，可以用 `helpers/copyDataFiles.py` 复制到上面的运行目录。
- 新增的 Lua 脚本放在 `datafiles/EXTERNAL TOOLS/scripts/`，文件名（去掉 `.lua`）就是脚本 ID，同时要加进 `not not DRMaker_gms2.yyp` 的 `IncludedFiles`，否则打包时不会带上。

## Lua 脚本 API
- 脚本用法见 `datafiles/EXTERNAL TOOLS/lua_api.md`，编辑器补全声明在 `datafiles/EXTERNAL TOOLS/core/define.lua`（脚本面板会自动跳过这个文件）。文档与代码不一致时，以 `objects/lua_script_core` 里的实现为准。
- 在 GML 侧新增 Lua API：先在 `objects/lua_script_core/Other_10.gml` 的 `lua_apis` 里加上函数，再到 `Other_12.gml`（音符相关）或 `Other_13.gml`（其余）写实现，写法参照 `Other_10.gml` 顶部的注释。
- `lua_script_core` 的 `Other_10..13.gml` 对应 User Event 0..3，在 `Create_0.gml` 中按顺序调用初始化。

## 代码结构
- 主要对象分工：`maker` 存放谱面数据（`note_list`、`bpm_list`、`sc_list`、OFFSET、BEAT、视窗和网格配置）；`maker_controller` 处理键盘鼠标输入，并在每帧末尾调用 `undo_tick()` 推进帧号、用 `undo_commit()` 保存上一步撤销记录；`onpu` 负责单个音符的绘制和鼠标点击；`obj_narabi` 负责保存并重排音符 ID；`lua_script_core` 负责 Lua 脚本运行。修改功能时先找对应的 Object，不要都塞进 script。
- 音符靠 `nid` 区分，数组 `note_list` 的下标不一定等于 `nid`。删除音符只是把它的 `nid` 设为 `-1`、`kind` 设为 `0`，不会从数组里删掉元素，也不会移动其它元素的位置。
- 任何修改谱面数据的操作都要接入撤销系统（`undo_begin`、`undo_touch*`、`undo_tbl_*`），改完调用 `chart_refresh(timing)` 更新缓存，不要自己重算 `ms`、`dms`、小节分段、`up_arr` 或 `oya_ref`。
- 手写 `.yy` 文件的 `eventList` 时注意 `eventType` 编号：`0` 是 Create，`2` 是 Alarm，`3` 是 Step，`6` 是 Mouse，`7` 是 Other；`eventNum` 对应文件名里的数字（比如 `Other_10` 到 `Other_13` 对应 User Event 0 到 3）。
- 新增 Object、Script 或 Sprite 时，除了创建对应的 `.yy` 文件，还要登记到 `not not DRMaker_gms2.yyp` 的 `resources` 列表中。`.resource_order` 由 IDE 自动维护且已被 gitignore，不用手改。

## 代码风格
- 不要把大量功能代码都堆到一个 GlobalScript，记住你可以创建 Object！在 Object 内使用的代码优先选择在这个 Object 的事件 gml 内写。只有需要全局使用的函数才放到 GlobalScript 的 gml 内。
- 保持代码中的注释数量在最低限度。你几乎不应该写注释，除非代码实现方式不常规，函数定义时的参数不自解释，或者类定义及其成员上；此外不要去修改已有的注释。注意不要因为别的代码里用了很多注释就受影响，开始写注释。

## 注意事项
- 每完成一个模块应该进行一次 git 提交。
- 画示意图这类操作必须要经过用户同意才可以继续。
