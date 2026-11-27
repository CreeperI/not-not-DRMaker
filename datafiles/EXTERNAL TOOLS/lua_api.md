# 谱面脚本 API

面向写 `.lua` 脚本的人。内容覆盖怎么注册动作、动作能拿到什么、怎么读写谱面，以及有哪些限制。

脚本由编辑器主动调用，不会自己运行。面板和编辑器怎么调用脚本，见 `lua_scripting_handover.md`；改 API 实现见文末附录。

## 快速开始

脚本放在 `EXTERNAL TOOLS/scripts/` 下，文件名就是脚本 id（`fill.lua` 的 id 是 `fill`）。

```lua
api.register("fill", "填空拍", "在第 0～4 小节每拍放一个 Tap", {
	lane = { type = "int", default = 0, min = 0, max = 15, label = "轨道" },
}, function(ctx, cfg)
	api.batch.begin("填空拍")
	local n = 0
	for i = 0, 15 do
		api.note.add(i/4, cfg.lane, 1, 1)
		n = n + 1
	end
	api.batch.commit()
	return n .. " 个音符"
end)
```

按 F2 打开脚本面板，选中脚本和动作，点 `Run` 或按 `Ctrl+Enter`。`run` 的返回值显示在状态栏，失败时显示报错信息。

按 F1 打开临时编辑器，可以粘贴一段不带 `api.register` 的代码直接执行，用来试 API：`ctx` 和 `api` 都能用，全局变量在多次执行之间保留，`return` 的值显示在输出区。

## 注册动作：api.register

```lua
api.register(id, label, desc, params, run)
```

| 参数 | 必填 | 说明 |
|---|---|---|
| `id` | 是 | 动作 id，同一脚本内唯一；重复注册会报错 |
| `label` | 否 | 面板上显示的名字，省略时用 `id` |
| `desc` | 否 | 面板上显示的说明 |
| `params` | 否 | 参数表，见下一节 |
| `run` | 是 | 动作本体 `function(ctx, cfg)` |

除 `run` 外的参数可以按顺序省略：

```lua
api.register("x", run)
api.register("x", "标签", run)
api.register("x", "标签", "说明", run)
api.register("x", "标签", "说明", 参数表, run)
```

`api.register` 只能在脚本被加载时调用，也就是写在文件顶层。在 `run` 里调用会报错。

返回值是解析后的参数表，内容和 `run` 收到的 `cfg` 相同。

## 参数表

每个参数写成 `键 = { type = ..., default = ..., label = ... }`。面板按 `type` 生成控件。

可用的字段：`type`（默认 `any`）、`default`、`label`（控件显示名，省略时用键名）、`min` / `max`、`step`、`values`。

| `type` | 控件 | 取值规则 |
|---|---|---|
| `int` | 输入框 | 按 `math.floor` 取整；声明了 `min` / `max` 时钳进区间 |
| `number` | 输入框 | 声明了 `min` / `max` 时钳进区间 |
| `range` | 滑条 | 必须给 `min` 和 `max`；按 `step`（默认 1）吸附到 `min + n × step`，再钳进区间 |
| `bool` | 勾选框 | 只有 `true`、`"true"`、`"1"`、`1` 算真 |
| `enum` | 下拉框 | 必须给 `values` 数组；值不在候选里时退回 `default` |
| `string` / `any` | 文本框 | 其它值按 `tostring` 处理 |

- 不写 `type` 时按 `any` 处理。
- 面板上没有设置过某个参数时使用它的 `default`。
- 面板里参数的排列顺序由 `键` 的字母序决定，与参数表里的书写顺序无关。
- 面板里改完参数点 `Run`，会先重新编译脚本再执行，所以 `cfg` 拿到的是新值。
- `enum` 缺 `values`、`range` 缺 `min` / `max` 或 `step <= 0`、`type` 拼错，都在编译阶段报错，面板会把脚本标红。

## 运行上下文 ctx

`run(ctx, cfg)` 的第一个参数由编辑器在调用时填入。

| 字段 | 类型 | 含义 |
|---|---|---|
| `ctx.cursor` | number | 光标所在小节 |
| `ctx.lane` | number | 光标所在轨道 |
| `ctx.wari` | number | 当前纵向吸附分母 |
| `ctx.offset` | number | 当前 OFFSET，单位：秒 |
| `ctx.playing` | number | 是否正在播放，`0` 或 `1` |
| `ctx.notes` | number | 音符数组长度，包含已删除的墓碑；有效音符数用 `api.q.chart().notes` |
| `ctx.script` | string | 脚本 id |
| `ctx.action` | string | 动作 id |
| `ctx.params` | table | 与 `cfg` 是同一张表 |

## 日志与版本

| 调用 | 说明 |
|---|---|
| `api.log(text)` | 记一行日志，面板底部和调试输出都能看到 |
| `api.warn(text)` | 同上，并把最后一条日志标记为错误 |
| `api.print(...)` | 用空格连接多个值后记一行 |
| `api.version` | API 版本号，字符串 |

沙箱里没有全局 `print`，用 `api.log` 或 `api.print`。

## 编辑模型

`api.note.add(...)` 这类调用当场改谱面，返回值就是真实结果（新建音符的 nid）。没有队列，也没有 flush。

- 出错时脚本立即停止，不会继续执行后面的代码。报错信息带脚本文件名和行号。
- `api.q.*` 读到的永远是当前状态。
- 每个操作默认算一条撤回记录；`api.batch.begin` 与 `api.batch.commit` 之间的操作合成一条。

## 音符

```lua
local id = api.note.add(ichi, pos, width, kind, up, oya, dndir)   -- 返回新音符的 nid
api.note.set(id, "pos", 6)                                       -- 改一个字段
api.note.del(id)
```

| 位置 | 参数 | 必填 | 默认 | 说明 |
|---|---|---|---|---|
| 1 | `ichi` | 是 | — | 位置，单位：小节 |
| 2 | `pos` | 是 | — | 横向起点，单位：轨道（0～16） |
| 3 | `width` | 否 | 1 | 宽度，单位：轨道 |
| 4 | `kind` | 否 | 1 | 音符种类，1～27 |
| 5 | `up` | 否 | `"1"` | NSC 字符串 |
| 6 | `oya` | 否 | 0 | 父音符 nid，0 表示没有父音符 |
| 7 | `dndir` | 否 | `""` | 滚动方向，`"L"` / `"R"` / `"H"` / `"P"` |

上表是 `note.add` 的参数。

`note.set(nid, 键, 值)` 一次只改一个字段。`键` 取 `"ichi"` `"pos"` `"width"` `"kind"` `"up"` `"oya"` `"dndir"` 之一，字段名不认识会报错，值按 `note.add` 的规则校验。

一次调用只改一个字段，也就是一条撤回记录。要把多个字段合成一条，用 `api.batch.begin` / `api.batch.commit` 包起来。

- 新建音符的 nid 可能是 0（空谱面里的第一个音符就是 0），判断调用是否成功要用 `id ~= nil`，不要写成 `if id`。
- `kind = 0` 是墓碑标记，删除请用 `api.note.del`。
- `oya` 指向另一个音符即可建立父子关系，例如长条和滑键的尾巴。父音符先建、子音符后建更简单；需要反过来时先 `add`，再用 `set` 补 `oya`。

## BPM 与变速

```lua
api.bpm.add(time, val)    -- 该 time 已有段就替换值，没有就新建
api.bpm.del(time)
api.sc.add(time, val)
api.sc.del(time)
```

段按 `time`（小节）定位，不用下标。批量增删段时，后续调用不会因为下标变化而指错。

## 谱面参数

```lua
api.chart.offset(0.02)    -- OFFSET，单位：秒
api.chart.beat(1)         -- BEAT，拍每小节，必须大于 0
api.chart.oya(id)         -- 之后的 note.add 默认父音符；0 表示无
```

## 批量撤回

```lua
api.batch.begin("填空拍")
for i = 0, 15 do api.note.add(i/4, i % 16, 1) end
api.batch.commit()        -- 这 16 个音符算一条撤回记录
```

- `api.batch.begin(label)`、`api.batch.commit()`、`api.batch.cancel()`。
- `cancel` 回滚这一批改动，脚本继续执行。
- 批内出错会整批回滚，脚本停止。
- 不能嵌套。忘记 `commit` 时，运行结束会自动提交。

## 一次撤回包含多少操作

```lua
api.mode("run")      -- 整次运行算一条撤回记录，返回实际生效的模式
api.mode("op")       -- 默认：一次调用一条
api.strict(true)     -- 出错时把本次运行已经提交的改动也倒回去
api.rollback()       -- 立刻倒回本次运行的全部改动，脚本继续执行
```

撤销栈深度 200。一次生成几百个音符的脚本建议用 `batch` 或 `mode("run")`。

`run` 模式下 `api.batch.begin` 的语义仍是「从这里切开」：它先把之前的改动提交成一条，再开新的一条。

## 查询

只读，不改谱面，也不进撤回栈。返回值可以直接当表用：`#list`、`list[i]`、`list[i].nid`，数组下标从 1 开始。改动这些表不会影响谱面。

| 调用 | 返回 |
|---|---|
| `api.q.chart()` | `offset` `beat` `bpmn` `scn` `notes` `nextnid` `cursor` `lane` `wari` `playing` `oya` |
| `api.q.note(nid)` | 单个音符，不存在返回 `nil` |
| `api.q.notes(from, to)` | `[from, to)` 内的有效音符数组；省略参数表示全谱 |
| `api.q.bpm()` | `{ { time = ..., val = ... }, ... }` |
| `api.q.sc()` | 同上 |
| `api.q.undo()` | `depth`（可撤销步数）、`redo`（可重做步数）、`label`（栈顶标签） |

音符表的字段：`nid` `ichi` `pos` `width` `kind` `up` `oya` `dndir` `ms` `dms`。

## 限制与错误

- 播放中不能改谱，报 `the chart cannot be edited while playing`；拖拽音符时同样拒绝，报 `the chart cannot be edited while a note is being dragged`。只读查询不受影响。
- 只能在动作运行时改谱。脚本顶层（编译阶段）调用 `api.note.*` 会报错；F1 临时编辑器里执行的代码算一次运行，可以改。
- 每次运行有 200 万条 Lua 指令预算，死循环会报 `script exceeded the instruction budget (infinite loop?)`。
- 每个操作先校验参数再改数据，校验失败时谱面不动。
- 报错格式是 `脚本名.lua:行号: 方法名: 原因`，例如 `fill.lua:12: note.add: kind must be an integer in 1..27`。

沙箱里没有 `os`、`io`、`debug`、`require`、`load`。可用的库是 `string`、`math`、`table`、`utf8`，以及 `assert`、`error`、`ipairs`、`pairs`、`next`、`select`、`tonumber`、`tostring`、`type`、`pcall`、`xpcall`、`rawget`、`rawset`、`rawequal`、`rawlen`、`setmetatable`、`getmetatable`、`unpack`。

## 完整示例

```lua
api.register("fill", "填空拍", "在指定小节区间内按拍放 Tap", {
	from = { type = "number", default = 0, label = "起始小节" },
	to   = { type = "number", default = 4, label = "结束小节" },
	div  = { type = "int", default = 4, min = 1, max = 32, label = "每小节音符数" },
	lane = { type = "int", default = 0, min = 0, max = 15, label = "轨道" },
}, function(ctx, cfg)
	if cfg.to <= cfg.from then
		return "结束小节必须大于起始小节"
	end

	api.batch.begin("填空拍")
	local step = 1/cfg.div
	local t, n = cfg.from, 0
	while t < cfg.to do
		api.note.add(t, cfg.lane, 1, 1)
		t = t + step
		n = n + 1
	end
	api.batch.commit()

	api.log(string.format("填充 %d 个音符，当前共 %d 个", n, api.q.chart().notes))
	return n .. " 个音符"
end)
```

`datafiles/EXTERNAL TOOLS/scripts/chart_tools.lua` 里有 fill（批量）、info（查询）、shift（逐个修改）三个可运行的例子。

## 附录：扩展 API

API 本体在 GML 侧，Lua 侧只做转发和错误包装。新增一个操作需要两步：

1. 在 `objects/lua_script_core/Other_10.gml` 的 `lua_apis` 里加表项，例如 `chart: { trim = method(self, lua_api_chart_trim) }`。
2. 在 `Other_12.gml`（音符）或 `Other_13.gml`（其余）里实现方法。

方法按固定顺序写：先 `lua_api_check_edit()`（只读操作写 `lua_api_check()`）判断会话、播放与拖拽状态，再校验参数；然后 `lua_op_begin_step()`、改数据、`lua_op_end_step()`；最后用 `lua_op_touch(1|2|4)` 声明改动范围（1 = 音符，2 = 时间映射，4 = BPM/SC 表）。成功返回 `true` 或真实值，失败返回 `lua_api_err("错误码", "原因")`。

派生数据（音符桶、`ms` / `dms`、表排序）在运行结束时统一重算，方法内不要自己算。方法路径由 `lua_api_paths()` 自动枚举，Lua 侧不需要登记。
