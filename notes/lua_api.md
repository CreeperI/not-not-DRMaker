# Lua 谱面编辑 API

面向写脚本的人。运行时实现：`datafiles/EXTERNAL TOOLS/core/lua_runtime.lua`；GML 侧执行器：`objects/lua_script_core/Other_11~13.gml`。

## 0. 一句话模型

`api.note.*` 这类调用**不立即改谱面**，只往队列里塞一行；脚本跑完（或你显式 `api.flush()`）时整队交给 GML 一次执行完。所以：

- 脚本中途报错 → 队列丢弃，谱面一点没动。
- 读谱面（`api.q.*`）会先冲刷队列，读到的永远是"已经执行过的"状态。
- 每个操作默认 = 一条撤回记录；`api.batch.begin/commit` 包起来的算一条。

## 1. 音符

```lua
local a = api.note.add{ ichi = 0.25, pos = 4, width = 1, kind = 1 }
api.note.set(a, { pos = 6, width = 2 })
api.note.del(a)
```

`add` 的字段：

| 字段 | 必填 | 默认 | 说明 |
|---|---|---|---|
| `ichi` | ✔ | — | 位置，单位：小节 |
| `pos` | ✔ | — | 横向起点，单位：轨道（0..16） |
| `width` | | 1 | 宽度，单位：轨道 |
| `kind` | | 1 | 1..27（0 是墓碑，删除请用 `note.del`） |
| `up` | | `"1"` | NSC 字符串 |
| `oya` | | 0 | 父音符：nid 数字或另一条 `add` 的返回值 |
| `dndir` | | `""` | `"L"` / `"R"` / `"H"` / `"P"` |

`add` 返回一个**音符引用**，可以当 id 用（`set` / `del` / `oya` / `q.note` 都收）。真实 nid 要等下一次冲刷后才有：

```lua
local r = api.note.add{ ichi = 0, pos = 0 }
local nid = r:id()            -- 顺手冲刷，返回真实 nid
```

`set` 只改你写了的字段，一次调用 = 一条撤回记录（改多个字段也只算一条）。

## 2. BPM / 变速

```lua
api.bpm.add(0, 180)          -- 0 小节处有段了就替换值，没有就新建
api.bpm.del(0)
api.sc.add(4, 1.5)
api.sc.del(4)
```

段按 **time（小节）定位**，不是下标 —— 批量里增删段不会让后面的调用指错。

## 3. 谱面参数

```lua
api.chart.offset(0.02)       -- OFFSET，秒
api.chart.beat(1)            -- BEAT，拍/小节（必须 > 0）
api.chart.oya(nil 或 0)      -- 之后 note.add 的默认父音符
```

## 4. 批量撤回

```lua
api.batch.begin("Fill beats")
for i = 0, 15 do api.note.add{ ichi = i/4, pos = i % 16, width = 1 } end
api.batch.commit()           -- 这 16 个音符算一条撤回记录
```

- `api.batch.begin(label)` / `api.batch.commit()` / `api.batch.cancel()`
- `commit` 提交整批；`cancel` 把这批改动作废（回到 begin 之前）。
- 批内出错 → 整批回滚，脚本报错停止。
- `begin` 不能嵌套，`end` 忘了写的话运行结束时自动收口。

## 5. 查询（不改谱面）

```lua
local c = api.q.chart()
-- c.offset c.beat c.bpmn c.scn c.notes c.nextnid c.cursor c.lane c.wari c.playing c.oya

local list = api.q.notes(0, 4)     -- [from, to) 区间内的有效音符
for i = 1, #list do
	local n = list[i]
	-- n.nid n.ichi n.pos n.width n.kind n.up n.oya n.dndir n.ms n.dms n.idx
end

local one = api.q.note(37)          -- 没有返回 nil
local bpms = api.q.bpm()            -- { {index=, time=, val=}, ... }
local scs = api.q.sc()
local u = api.q.undo()              -- u.depth u.redo u.label
```

查询内部会先冲刷队列，所以

```lua
api.note.add{ ichi = 0, pos = 0 }
local c = api.q.chart()             -- c.notes 已经 +1
```

## 6. 冲刷与错误

```lua
api.flush()        -- 立即执行队列；出错会在这一行抛错
```

错误信息带文件名和行号，直接指向脚本里出错的那次调用：

```
chart_tools.lua:14: note.add: kind must be an integer in 1..27
```

脚本已经执行过、已经提交的操作**不会**被撤销（每条都是独立的撤回记录）；未执行的部分直接丢弃。

## 7. 粒度开关

```lua
api.mode = "run"    -- 整次运行算一条撤回记录（大脚本推荐，避免顶掉历史）
api.strict = true   -- 出错时把本次运行已经提交的操作也倒回去（默认 false）
api.lines = false   -- 关掉逐操作行号采集（追求极速时用，报错就没有行号了）
```

默认 `api.mode = "op"`：一次调用一条撤回记录。撤销栈深度 200，一次生成几百个音符的脚本建议用 `batch` 或 `mode = "run"`。

## 8. 限制

- **播放中不能改谱**（会报 `the chart cannot be edited while playing`），拖拽音符时同理。
- 只能在动作里改谱：`compile` 阶段的顶层代码调 `api.note.*` 会直接报错。F1 的 scratch `eval` 算一次运行，可以改。
- 每次运行 200 万条 Lua 指令预算；一次冲刷最多 10 万个操作。
- 每个操作在 GML 侧先校验再执行；失败只影响当前这次运行。

## 9. 完整例子

```lua
api.register("fill", "Fill beats", "Put taps on one lane", {
	from = { type = "number", default = 0 },
	to   = { type = "number", default = 4 },
	div  = { type = "int", default = 4, min = 1, max = 32 },
	lane = { type = "int", default = 0, min = 0, max = 15 },
}, function(ctx, cfg)
	local step = 1/cfg.div
	api.batch.begin("Fill beats")
	for t = cfg.from, cfg.to - step/2, step do
		api.note.add{ ichi = t, pos = cfg.lane, width = 1, kind = 1 }
	end
	api.batch.commit()
	return "filled " .. string.format("%.2f..%.2f", cfg.from, cfg.to)
end)
```

见 `datafiles/EXTERNAL TOOLS/scripts/chart_tools.lua`（fill / info / shift 三个动作）。
