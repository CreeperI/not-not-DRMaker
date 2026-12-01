# AGENTS.md

## 项目概述
- GameMaker Studio 2（IDE 2026.1.1.34）音游制谱器；逻辑主要写在 Object 事件和 `scripts/` 的全局函数里，没有传统应用入口。
- 谱面样例在 `notes/`（已被 gitignore，仅本地存在），文件名是 `(Chart Sample)*.txt`。格式为 `#KEY=VALUE;` 头部加 `<nid><kind><ichi><pos><width><up><oya>[<dndir>]` 音符行；读写在 `scripts/yomikomi/yomikomi.gml`、`scripts/kakidashi/kakidashi.gml`。
- GameMaker 文档在 `D:\Documents\Gamemaker_Docs`。项目背景、快捷键和更新记录见 `datafiles/README.md`、`datafiles/Update.md`。

## 构建与验证
- 不在此环境构建或运行；由用户打包后测试。改动后只需说明要测的操作、预期结果和涉及文件，不要声称已经过构建或测试。
- 仓库没有 CI、lint、typecheck 或可用的单测命令；`scripts/scr_test_*` 依赖游戏内运行（`scr_test_all`），不能当作命令行验证。

## 运行时数据
- `rooms/room_init/RoomCreationCode.gml` 定义所有运行时路径。当前 `path_prefix` 硬编码为 `D:/rg/not not DRMaker v1.1/`，不是 `program_directory`；排查文件找不到或改了不生效时先看这里。
- `datafiles/EXTERNAL TOOLS/core/` 是外部 Lua 运行时，里面的文件明确标注不要改。本地 `helpers/copyDataFiles.py` 会把 `datafiles/` 同步到上述运行时目录（默认目标同硬编码路径）；改 `scripts/*.lua` 后测试前要同步或重新打包。
- 新增 Lua 脚本放 `datafiles/EXTERNAL TOOLS/scripts/`，文件名（去掉 `.lua`）就是脚本 id；同时要在 IDE 里登记为 Included File（`.yyp` 的 `IncludedFiles`），否则导出时不会带上。

## Lua 脚本 API
- 脚本作者文档是 `datafiles/EXTERNAL TOOLS/lua_api.md`；补全类型声明是 `datafiles/EXTERNAL TOOLS/core/define.lua`（面板扫描会跳过它）。文档可能滞后，冲突时以 `objects/lua_script_core` 的 `lua_apis` 和实际实现为准。
- 新增 GML 侧 API：在 `objects/lua_script_core/Other_10.gml` 的 `lua_apis` 表登记，方法实现在 `Other_12.gml`（音符）或 `Other_13.gml`（其它）；按文件顶部注释的顺序写（check → 校验 → begin_step/end_step → touch）。
- `Other_10..13.gml` 对应 User Event 0..3；`Create_0` 末尾通过 `event_user(0..3)` 建立 API。

## 代码结构
- `maker` 持有谱面权威状态（`note_list`、`bpm_list`/`sc_list`、OFFSET/BEAT、视窗与吸附）；`maker_controller` 处理输入并每帧收口撤销；`onpu` 只负责显示和命中；`obj_narabi` 是 NSC 预览；`lua_script_core` 是常驻 Lua 桥。先找对应对象，不要把所有逻辑塞进一个 script。
- 音符以 `nid` 标识，数组不压缩、元素不换位；删除是墓碑（`nid=-1`、`kind=0`）。不要用数组下标当 nid。
- 改谱面必须走撤销事务（`undo_begin` / `undo_touch*` / `undo_tbl_*`），改完用 `chart_refresh(timing)` 重算派生数据；不要手算 `ms`/`dms`/小节桶/`up_arr`/`oya_ref`。
- 手动改 `.yy` 的 `eventList` 时注意 eventType：0=Create，2=Alarm，3=Step，6=Mouse，7=Other；eventNum 是文件后缀（例如 `Alarm_1.gml`、`Other_10..13` = User Event 0..3）。
- 新增 object/script/sprite 不能只放文件：要有对应 `.yy` 并登记到 `not not DRMaker_gms2.yyp` 的 `resources`。`.resource_order` 由 IDE 生成且已被 gitignore，通常不要手改。

## 代码风格
- 不要把大量功能代码堆到一个 GlobalScript；在 Object 内使用的代码优先写在该 Object 的事件 gml 里，只有需要全局使用的函数才放到 script 的 gml 内。
- 保持注释在最低限度。几乎不应该写注释，除非实现方式不常规、函数参数不自解释，或类定义及其成员上；不要修改已有注释，也不要因为别的代码注释多就开始写注释。

## 注意事项
- 每完成一个模块做一次 git 提交；提交信息用中文，一条提交聚焦一个改动。
- 画示意图这类操作必须先征得用户同意。
