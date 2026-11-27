# Lua 谱面编辑 API

面向写脚本的人。API 本体在 GML 侧：`objects/lua_script_core/Other_10.gml`（`lua_apis` 表）+ `Other_12/13.gml`（各方法实现）；Lua 侧只负责把表挂出来并做错误包装（`datafiles/EXTERNAL TOOLS/core/lua_runtime.lua`）。

## 0. 一句话模型

`api.note.add(...)` 这类调用**当场改谱面**，返回值也是真的（新建音符的 nid）。没有队列、没有 flush：

- 出错就在那一行 `error()`，行号指向你自己的脚本。
- 读谱面（`api.q.*`）永远是当前状态。
- 每个操作默认是**一条撤回记录**；`api.batch.begin/commit` 包住的算一条。

## 1. 音符

```lua
local id = api.note.add(ichi, pos, width, kind, up, oya, dndir)   -- 返回新音符 nid
api.note.set(id, ichi, pos, width, kind, up, oya, dndir)         -- 只改非 nil 的字段
api.note.del(id)
```

| 方法 | 参数（按顺序） |
|---|---|
| `note.add` | `ichi`（必填，小节）、`pos`（必填，轨道 0..16）、`width`（默认 1）、`kind`（默认 1，1..27）、`up`（默认 `"1"`）、`oya`（默认 0 = 无父音符）、`dndir`（默认 `""`，`"L"/"R"/"H"/"P"`） |
| `note.set` | `nid`（必填）+ 同样顺序的 7 个字段，**只改你传了非 nil 的那些** |
| `note.del` | `nid` |

要点：

- **`nid` 默认是 0 起始**，所以 `if api.note.add(...)` 会被判成 false —— 判断用 `~= nil`。
- 想只改 `pos`：`api.note.set(id, nil, 6)`（中间跳过的字段传 `nil`）。
- `oya` 传别的音符的 nid 即可建父子关系（比如长条 / 滑键的尾巴）。父音符先建、子音符后建最省事；反过来就先 `add` 再用 `set` 补。
- `kind = 0` 是墓碑，删除请用 `note.del`。

## 2. BPM / 变速

```lua
api.bpm.add(time, val)    -- 该 time 有段了就替换值，没有就新建
api.bpm.del(time)
api.sc.add(time, val)
api.sc.del(time)
```

段按 **time（小节）定位**，不是下标 —— 批次里增删段不会让后面的调用指错。

## 3. 谱面参数

```lua
api.chart.offset(0.02)    -- OFFSET，秒
api.chart.beat(1)         -- BEAT，拍/小节（必须 > 0）
api.chart.oya(id)         -- 之后的 note.add 默认父音符；0 = 无
```

## 4. 批量撤回

```lua
api.batch.begin("Fill beats")
for i = 0, 15 do api.note.add(i/4, i % 16, 1) end
api.batch.commit()        -- 这 16 个音符算一条撤回记录
```

- `api.batch.begin(label)` / `api.batch.commit()` / `api.batch.cancel()`
- 批内出错 → 整批回滚，脚本报错停止。
- 不能嵌套；忘了 `commit` 的话运行结束时自动收口。

## 5. 查询（只读，不改谱面）

```lua
local c = api.q.chart()
-- c.offset c.beat c.bpmn c.scn c.notes c.nextnid c.cursor c.lane c.wari c.playing c.oya

local list = api.q.notes(from, to)   -- [from, to)，省略参数就是全谱
for i = 1, #list do
	local n = list[i]
	-- n.nid n.ichi n.pos n.width n.kind n.up n.oya n.dndir n.ms n.dms
end

api.q.note(nid)     -- 单个音符，没有返回 nil
api.q.bpm()         -- { { time = ..., val = ... }, ... }
api.q.sc()
api.q.undo()        -- { depth = ..., redo = ..., label = ... }
```

返回的是 GML 结构体/数组的引用：`#list`、`list[i]`、`list[i].nid` 都直接能用（数组下标从 1 开始）。

## 6. 粒度与回滚开关

```lua
api.mode("run")      -- 整次运行算一条撤回记录（大脚本推荐）
api.mode("op")       -- 默认：一次调用一条
api.strict(true)     -- 出错时把本次运行已经改过的也全部倒回去
api.rollback()       -- 立刻把本次运行改过的全部倒回去，脚本继续跑
```

撤销栈深度 200。一次生成几百个音符的脚本请用 `batch` 或 `mode("run")`。

## 7. 限制

- **播放中不能改谱**（报 `the chart cannot be edited while playing`），拖拽音符时同理；只读查询不受影响。
- 只能在动作里改谱：`compile` 阶段的顶层代码调 `api.note.*` 会直接报错。F1 的 scratch `eval` 算一次运行，可以改。
- 每次运行 200 万条 Lua 指令预算。
- 每个操作先校验再动手，校验失败时谱面完全没动。

## 8. 完整例子

```lua
api.register("fill", "Fill beats", "Put taps on one lane", {
	from = { type = "number", default = 0 },
	to   = { type = "number", default = 4 },
	div  = { type = "int", default = 4, min = 1, max = 32 },
	lane = { type = "int", default = 0, min = 0, max = 15 },
}, function(ctx, cfg)
	api.batch.begin("Fill beats")
	local step = 1/cfg.div
	local t, n = cfg.from, 0
	while t < cfg.to do
		api.note.add(t, cfg.lane, 1, 1)
		t = t + step
		n = n + 1
	end
	api.batch.commit()
	return n .. " notes"
end)
```

见 `datafiles/EXTERNAL TOOLS/scripts/chart_tools.lua`（fill / info / shift 三个动作）。
