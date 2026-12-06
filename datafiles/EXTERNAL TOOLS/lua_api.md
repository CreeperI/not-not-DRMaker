# 谱面脚本 API
> 最后修订：2026-11-27

脚本由编辑器调用，不会自己运行。脚本在加载时用 `api.register` 注册动作，用户从面板运行动作，动作通过 `api.notes`、`api.bpm`、`api.sc`、`api.chart` 改谱面，用同类的 `get` 方法读谱面，通过 `api.selection` 读写框选，需要曲线插值时用 `api.ease`。

## 脚本模板

```lua
api.register("fill", "填空拍", "在第 0～4 小节每拍放一个 Tap", {
	lane = { type = "int", default = 0, min = 0, max = 15, label = "轨道" },
}, function(ctx, cfg)
	api.batch.start("填空拍")
	local n = 0
	for i = 0, 15 do
		api.notes.add(i/4, cfg.lane, 1, 1)
		n = n + 1
	end
	api.batch.finish()
	return n .. " 个音符"
end)
```

文件放在 `EXTERNAL TOOLS/scripts/` 下，文件名即脚本 id，例如 `fill.lua` 的 id 是 `fill`。

- F2 打开脚本面板：选中脚本和动作，点 `Run` 或按 `Ctrl+Enter`。`run` 的返回值显示在状态栏，失败时显示报错信息。
- F1 打开临时编辑器：粘贴不带 `api.register` 的代码直接执行，用来试接口。`ctx` 和 `api` 可用，全局变量在多次执行之间保留，`return` 的值显示在输出区。

## 数据说明

### 音符

音符用 `nid` 标识，int，全局唯一但不保证连续。空谱面里第一个音符的 `nid` 是 0，判断创建是否成功要用 `~= nil`。

`api.notes.get`、`api.notes.get_range` 和 `api.selection.get` 返回下列结构：

| 字段 | 类型 | 定义 |
|---|---|---|
| `nid` | int | 音符 id |
| `ichi` | number | 位置，单位：小节 |
| `pos` | number | 横向起点，单位：轨道 |
| `width` | number | 宽度，单位：轨道 |
| `kind` | int | 音符种类，见枚举 |
| `up` | string | NSC 字符串 |
| `oya` | int | 父音符 id，0 表示无 |
| `dndir` | string | 滚动方向，见枚举 |
| `ms` | number | 原始音频时间轴毫秒，派生值 |
| `dms` | number | 变速后时间轴毫秒，派生值 |
| `is_tail` | bool | 该种类能否作为长条尾部，派生值 |

### NSC（up）

每个节点写成 `离判定拍数:距判定线拍数`，节点之间用分号分隔，例如 `1:0;0.9:0.31;0.8:0.59`。

### 枚举：音符种类（kind）

0 是墓碑标记，只在删除后出现，不能用来创建音符。

| 值 | 名称 | 值 | 名称 | 值 | 名称 |
|---|---|---|---|---|---|
| 1 | Tap | 10 | BOOM | 19 | HPass (Center) |
| 2 | ExTap | 11 | Hold (Center) | 20 | HPass (End) |
| 3 | Hold (Start) | 12 | Fake (Center) | 21 | LPass (Center) |
| 4 | Hold (End) | 13 | Flick (<-) | 22 | LPass (End) |
| 5 | Slide (Start) | 14 | Flick (->) | 23 | Mover (Center) |
| 6 | Slide (Center) | 15 | Flick (^^) | 24 | Mover (End) |
| 7 | Slide (End) | 16 | Flick (vv) | 25 | 2 Note |
| 8 | Fake | 17 | BOOM (Center) | 26 | 3 Note |
| 9 | Flick (<->) | 18 | BOOM (End) | 27 | 4 Note |

### 枚举：滚动方向（dndir）

| 值 | 定义 |
|---|---|
| `""` | 无 |
| `"L"` / `"R"` | 变速预览下条身向左 / 向右偏移 |
| `"H"` | 变速预览下抬起并拉伸 |
| `"P"` | 位置计算改用内置预设曲线 |

## 注册动作

### api.register(id, label, desc, params, run):table

| 参数 | 必填 | 定义 |
|---|---|---|
| `id` | 是 | 动作 id，同一脚本内唯一，重复注册会报错 |
| `label` | 否 | 面板上显示的名字，省略时用 `id` |
| `desc` | 否 | 面板上显示的说明 |
| `params` | 否 | 参数表，见下 |
| `run` | 是 | 动作本体 `function(ctx, cfg)` |

除 `run` 外的参数可以按顺序省略：

```lua
api.register("x", run)
api.register("x", "标签", run)
api.register("x", "标签", "说明", run)
api.register("x", "标签", "说明", 参数表, run)
```

`api.register` 只能在脚本加载时调用，也就是写在文件顶层；在 `run` 里调用会报错。返回值是解析后的参数表，与 `run` 收到的 `cfg` 相同。

### 参数定义（params）

参数表有两种写法，按控件生成顺序不同：

```lua
-- 映射：顺序按 key 的字母序
api.register("fill", "填空拍", "说明", {
	density = { type = "int", default = 4, label = "每拍个数" },
	mode    = { type = "enum", values = { "sine", "square" }, default = "sine" },
}, run)

-- 数组：顺序按书写顺序，每个元素用 key 指定参数名
api.register("fill", "填空拍", "说明", {
	{ key = "mode",    type = "enum", values = { "sine", "square" }, default = "sine" },
	{ key = "density", type = "int", default = 4, label = "每拍个数" },
}, run)
```

Lua 的键值表不保存书写顺序，所以想固定面板里的排列就用数组写法；映射写法按字母序排。

可用的字段：`type`（默认 `any`）、`default`、`label`（控件显示名，省略时用键名）、`min` / `max`、`step`、`values`。

| `type` | 控件 | 取值规则 |
|---|---|---|
| `int` | 输入框 | 按 `math.floor` 取整；声明了 `min` / `max` 时钳进区间 |
| `number` | 输入框 | 声明了 `min` / `max` 时钳进区间 |
| `beat` | 输入框 + `+` | 数值规则同 `number`；点 `+` 后到轨道区点一下，取该处的拍位置 |
| `nid` | 输入框 + `+` | 按 `math.floor` 取整；点 `+` 后点一个 note，取它的 nid |
| `range` | 滑条 | 必须给 `min` 和 `max`；按 `step`（默认 1）吸附到 `min + n × step`，再钳进区间 |
| `bool` | 勾选框 | 只有 `true`、`"true"`、`"1"`、`1` 算真 |
| `enum` | 下拉框 | 必须给 `values` 数组；值不在候选里时退回 `default` |
| `string` / `any` | 文本框 | 其它值按 `tostring` 处理 |

- 面板上没有设置过某个参数时使用它的 `default`。
- 数组写法里漏写 `key`、同一个参数名重复，都在编译阶段报错。
- 面板里改了参数会立刻存下来：输入框失焦、切换动作或脚本、关闭面板时也会存一次。输入框原样保存文本，`Run` 时才转成数字；无法转换时动作报 `parameter "..." is not a number`，不会改谱面。空白输入按 `default` 处理。
- 参数只存在内存里，重启游戏回到 `default`。
- 点 `Run` 会先重新编译再执行，所以 `cfg` 拿到的是最新值。
- `enum` 缺 `values`、`range` 缺 `min` / `max` 或 `step <= 0`、`type` 拼错，都在编译阶段报错，面板会把脚本标红。

### 运行上下文（ctx）

| 字段 | 类型 | 定义 |
|---|---|---|
| `ctx.cursor` | number | 光标所在小节 |
| `ctx.lane` | number | 光标所在轨道 |
| `ctx.wari` | number | 当前纵向吸附分母 |
| `ctx.offset` | number | 当前 OFFSET，单位：秒 |
| `ctx.beat` | number | 当前 BEAT |
| `ctx.bpmn` | number | BPM 段数 |
| `ctx.scn` | number | 变速段数 |
| `ctx.nextnid` | int | 下一个可用音符 id |
| `ctx.oya` | int | 当前默认父音符 id，0 表示无 |
| `ctx.playing` | number | 是否正在播放，`0` 或 `1` |
| `ctx.notes` | number | 音符数组长度，包含已删除的墓碑；有效音符数用 `#api.notes.get_range()` |
| `ctx.script` | string | 脚本 id |
| `ctx.action` | string | 动作 id |
| `ctx.params` | table | 与 `cfg` 是同一张表 |

### 日志与中止

| lua 函数 | 定义 | 备注 |
|---|---|---|
| `api.log(text)` | 记一行日志 | 存进日志框，`/` 可以回看 |
| `api.warn(text)` | 记一行警告 | 存进日志框并标红 |
| `api.print(...)` | 用空格连接多个值后记一行 | 只短暂显示，不进日志框 |
| `api.message(text, opts)` | 发送一条可自定义的消息 | 颜色、淡入淡出、是否保存都能调 |
| `api.error(message)` | 立即中止动作并报错 | 消息落成 `脚本名.lua:行号: 消息` |
| `api.version` | API 版本号 | 字符串 |

日志框在左下角，消息会淡出；存下来的消息按 `/` 打开回看，滚轮翻页，`/` 或 `Esc` 关闭。

`api.message` 的 `opts` 可以省略，字段如下：

| 字段 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `color` | string | `"#FFFFFF"` | 十六进制颜色，`#` 可省略 |
| `fade_in` | number | `0.15` | 淡入秒数 |
| `hold` | number | `4` | 停留秒数，`-1` 表示不淡出 |
| `fade_out` | number | `0.6` | 淡出秒数 |
| `keep` | boolean | `false` | 是否存进日志框，`/` 可回看 |

```lua
api.message("处理完成", { color = "#FFCC66", keep = true })
```

沙箱里没有全局 `print`，用 `api.log` 或 `api.print`。

`api.error` 抛错后动作不会继续执行。已经改动的部分按运行方式处理：

- `api.mode("run")` 或 `api.batch` 包住的改动会一起回滚；
- 默认的 `"op"` 模式下，之前已经提交的操作各自是独立撤回记录，会保留；想连它们一起倒回，先 `api.strict(true)`。

只报错、不回滚的「软失败」是直接 `return "消息"`：面板会显示成 `ok: 消息`，不影响已经写入的改动。

## 查询接口

`get` 方法与同类写接口挂在一起。只读，不改谱面，也不进撤销栈。返回值可以直接当表用：`#array`、`array[i]`、`table.field`，数组下标从 1 开始；改动这些表不会影响谱面。

| lua 函数 | 定义 | 备注 |
|---|---|---|
| `api.notes.get(nid):table` | 取单个音符 | 不存在返回 `nil` |
| `api.notes.get_range(from, to):array` | 取区间内的有效音符 | `[from, to)`，省略参数表示全谱 |
| `api.bpm.get():array` | 取 BPM 段 | 元素为 `{ time, val }` |
| `api.sc.get():array` | 取变速段 | 元素为 `{ time, val }` |
| `api.undo.get():table` | 取撤销栈状态 | `depth` 可撤销步数、`redo` 可重做步数、`label` 栈顶标签 |

谱面概况（OFFSET、BEAT、BPM/变速段数、光标位置、默认父音符等）从动作入口的 `ctx` 取，字段见「运行上下文」。

## 选择接口

> 使用 `api.selection` 访问

只改编辑器里框选中的音符，不改谱面，也不进撤销栈。选择只在编辑模式（F 键）下显示；修改后下一次绘制就会更新高亮。

| lua 函数 | 定义 | 备注 |
|---|---|---|
| `api.selection.get():array` | 取当前选中的音符 | 结构见前文，按谱面顺序 |
| `api.selection.set(nids)` | 用 `nids` 替换当前选择 | 传空表等于取消选择 |
| `api.selection.add(nids)` | 把 `nids` 加进选择 | 已选中的不会重复 |
| `api.selection.remove(nids)` | 把 `nids` 移出选择 | 未选中的忽略 |
| `api.selection.clear()` | 取消全部选择 |  |

`nids` 是音符 id 的数组，nid 不存在时会报错，整个调用不生效。

## 缓动接口

| lua 函数 | 定义 | 备注 |
|---|---|---|
| `api.ease(name, t):number` | 按指定缓动曲线求值 | `t` 一般取 0～1。                         |
| `api.ease_names:array` | 缓动名数组 | 字母序；可直接用作 `enum` 参数的 `values` |



可用缓动表：

| 名字 | 名字 | 名字 |
|---|---|---|
| `linear` | `inSine` | `outSine` |
| `inOutSine` | `inQuad` | `outQuad` |
| `inOutQuad` | `inCubic` | `outCubic` |
| `inOutCubic` | `inQuart` | `outQuart` |
| `inOutQuart` | `inQuint` | `outQuint` |
| `inOutQuint` | `inExpo` | `outExpo` |
| `inOutExpo` | `inCirc` | `outCirc` |
| `inOutCirc` | `inBack` | `outBack` |
| `inOutBack` | `inElastic` | `outElastic` |
| `inOutElastic` | `inBounce` | `outBounce` |
| `inOutBounce` | | |

```lua
-- 参数里做缓动下拉框
ease = { type = "enum", default = "inOutSine", values = api.ease_names },

-- 按缓动插值：第 i 个音符落在 0～16 轨道之间
local k = api.ease(cfg.ease, i / (n - 1))
local lane = 16 * k
```

## 操作接口

> 使用 `api.notes`、`api.bpm`、`api.sc`、`api.chart` 访问

以下接口都支持撤销，每次调用算一条记录，值没变时不留下记录。编辑器撤销步数上限 200，批量改动建议用 `api.batch` 合并成一条。

| lua 函数 | 定义 | 备注 |
|---|---|---|
| `api.notes.add(ichi, pos, width, kind, up, oya, dndir):nid` | 创建一个音符 | 参数见下 |
| `api.notes.set(nid, key, value)` | 改一个字段 | `key` 取值见下 |
| `api.notes.del(nid)` | 删除音符 | |
| `api.bpm.add(time, val)` | 添加或替换 BPM 段 | 该 `time` 已有段时改值，否则新建 |
| `api.bpm.del(time)` | 删除 BPM 段 | |
| `api.sc.add(time, val)` | 添加或替换变速段 | |
| `api.sc.del(time)` | 删除变速段 | |
| `api.chart.offset(val)` | 设置 OFFSET | 单位：秒 |
| `api.chart.beat(val)` | 设置 BEAT | 必须大于 0 |
| `api.chart.oya(nid)` | 设置默认父音符 | 0 表示无 |
| `api.chart.set_cursor(bar)` | 把光标移到指定小节 | 不进撤销栈；播放中、拖拽时调用会报错 |

`api.bpm.*` 和 `api.sc.*` 的段按 `time`（小节）定位，不用下标，批量增删段时后续调用不会因为下标变化而指错。

### api.notes.add 的参数

| 位置 | 参数 | 类型 | 必填 | 默认 | 定义 |
|---|---|---|---|---|---|
| 1 | `ichi` | number | 是 | — | 位置，单位：小节 |
| 2 | `pos` | number | 是 | — | 横向起点，单位：轨道（0～16） |
| 3 | `width` | number | 否 | 1 | 宽度，单位：轨道 |
| 4 | `kind` | int | 否 | 1 | 音符种类，1～27 |
| 5 | `up` | string | 否 | `"1"` | NSC 字符串 |
| 6 | `oya` | int | 否 | 0 | 父音符 id，0 表示无 |
| 7 | `dndir` | string | 否 | `""` | 滚动方向 |

`oya` 指向另一个音符即可建立父子关系，例如长条和滑键的尾巴。父音符先建、子音符后建更简单；需要反过来时先 `add`，再用 `set` 补 `oya`。

### api.notes.set 的字段

一次只改一个字段，字段值按 `api.notes.add` 的规则校验，字段名不认识会报错。

| `key` | 类型 | 定义 |
|---|---|---|
| `"ichi"` | number | 位置；改它会重算时间缓存 |
| `"pos"` | number | 横向起点 |
| `"width"` | number | 宽度，不小于 0 |
| `"kind"` | int | 音符种类，1～27 |
| `"up"` | string | NSC 字符串，同时重算预览缓存；传数字会转成字符串 |
| `"oya"` | int | 父音符 id，0 表示无 |
| `"dndir"` | string | 滚动方向，取值同枚举 |

## 批量与撤销

| lua 函数 | 定义 | 备注 |
|---|---|---|
| `api.batch.start(label)` | 开始一个操作组合 | 组合内的改动算一条撤销记录 |
| `api.batch.finish()` | 关闭组合并提交 | |
| `api.batch.cancel()` | 放弃组合 | 回滚这批改动，脚本继续执行 |
| `api.mode(mode):string` | 设置整次运行的撤回方式 | `"op"` 默认，一次调用一条；`"run"` 整次运行一条 |
| `api.strict(on):bool` | 出错时把本次运行已提交的改动也倒回 | 默认关闭 |
| `api.rollback()` | 立刻倒回本次运行的全部改动 | 脚本继续执行 |

- `api.batch` 不能嵌套；忘记 `finish` 时，运行结束会自动提交。
- 批内出错会整批回滚，脚本停止。
- `"run"` 模式下 `api.batch.start` 仍会把之前的改动先提交成一条，再开新的一条。

## 限制与错误

- 播放中不能改谱，报 `the chart cannot be edited while playing`；拖拽音符时同样拒绝，报 `the chart cannot be edited while a note is being dragged`。只读查询不受影响。
- 只能在动作运行时改谱。脚本顶层（编译阶段）调用 `api.notes.*` 会报错；F1 临时编辑器里执行的代码算一次运行，可以改。
- 每次运行有 200 万条 Lua 指令预算，死循环会报 `script exceeded the instruction budget (infinite loop?)`。
- 每个操作先校验参数再改数据，校验失败时谱面不动。
- 报错格式是 `脚本名.lua:行号: 方法名: 原因`，例如 `fill.lua:12: notes.add: kind must be an integer in 1..27`。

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

	api.batch.start("填空拍")
	local step = 1/cfg.div
	local t, n = cfg.from, 0
	while t < cfg.to do
		api.notes.add(t, cfg.lane, 1, 1)
		t = t + step
		n = n + 1
	end
	api.batch.finish()

	api.log(string.format("填充 %d 个音符，当前共 %d 个", n, #api.notes.get_range()))
	return n .. " 个音符"
end)
```

把上面的模板存成 `EXTERNAL TOOLS/scripts/` 下的 `.lua` 文件，在 F2 面板点 Refresh 就能看到。
