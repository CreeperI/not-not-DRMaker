# Lua 脚本系统 交接文档

面向做 UI 的人（或另一个会话）：这里只讲**怎么调**，不讲内部实现。

---

## 0. 一句话模型

`lua_script_core` 对象持有全项目唯一的 Lua 虚拟机。一次脚本执行是四步：

```
读文件源码 → compile（跑顶层，注册动作/参数）→ params() 拿参数 schema → run() 执行指定动作
```

脚本**不会自己跑**，全部由 GML 主动调用。

## 1. 组件与位置

| 角色 | 位置 |
|---|---|
| 核心对象 | `objects/lua_script_core/`：`Create_0.gml`（引擎接口）、`Other_10.gml`（User Event 0，`event_user(0)` 触发，里面是 `lua_apis` API 表定义） |
| Lua 运行时源码 | `datafiles/EXTERNAL TOOLS/core/lua_runtime.lua`（**外部文件**，启动时读进 Lua，可热改不用重编译） |
| 运行时读取路径 | `global.EXTERNAL_TOOLS_PATH + "core/lua_runtime.lua"`（`global.EXTERNAL_TOOLS_PATH` 在 `room_init/RoomCreationCode.gml` 里赋值） |
| 全局句柄 | `global.lua_scripts` = 核心实例（`room_init` 里 `instance_create_depth` 创建，persistent） |
| 现有消费者 | `obj_script_panel`（F2：脚本列表 / 动作 / 参数面板）与 `obj_script_window`（F1：纯文本 scratch 编辑器） |

## 2. 就绪判断

```gml
var _core = global.lua_scripts;
var _ready = instance_exists(_core)
	&& variable_instance_exists(_core, "compile")
	&& _core.lua_ready;
```

`lua_ready == false` 时所有方法返回 `{ ok: false, err: "lua runtime is not ready" }`（不会崩）。

启动时输出面板会有且只有一条：

```
[lua] core ready
```

失败时是 `[lua] init failed, scripting unavailable` 或 `[lua] runtime file missing: ...`。

如果核心实例丢失（`global.lua_scripts` 无效），可以重建：

```gml
if (!instance_exists(_core) || !variable_instance_exists(_core, "compile")) {
	_core = instance_create_depth(0, 0, 0, lua_script_core);
	global.lua_scripts = _core;
}
```

## 3. 公开 API

全部挂在 `global.lua_scripts` 上。

| 方法 | 返回 | 说明 |
|---|---|---|
| `compile(script, source)` | `{ ok, err }` | 编译并执行脚本顶层。清空旧动作表；失败时 `err` 带 `文件名.lua:行号` |
| `run(script, action, ctx)` | `{ ok, result, err }` | 执行某个动作。`result` 是**字符串**（脚本返回值 `tostring` 后） |
| `eval(source, ctx)` | `{ ok, result, err }` | 直接执行一段代码，**不需要 `api.register`**：代码里 `ctx` 直接可用，`api.*` 也能用，`return` 的值回到 `result`；全局变量在多次 `eval` 之间保留。F1 编辑器用它 |
| `actions(script)` | `[{ aid, label, desc }]` | 动作列表，按 `aid` 排序；`desc` 是脚本注册时给的说明 |
| `params(script, action)` | `[{ key, kind, def, lo, hi, label, values }]` | 参数 schema，见第 5 节 |
| `get_param(script, action, key)` | 值 或 `undefined` | 当前存档值（没设过就是 `undefined`） |
| `set_param(script, action, key, value)` | — | 写内存里的存档值，**不立即生效** |
| `unload(script)` | — | 卸载脚本（动作表 + Lua 侧副本一起清） |
| `api_set(name, value)` | — | 往 API 表加一条（一般改 `Other_10.gml` 更合适） |

可读的实例状态（UI 用得上）：

| 变量 | 类型 | 说明 |
|---|---|---|
| `lua_ready` | bool | 运行时是否就绪 |
| `lua_log` | array of string | 日志，最多保留 200 条 |
| `lua_log_error` | bool | 最后一条是否为错误 |
| `lua_apis` | struct | 暴露给脚本的 API 表（`api.xxx` 的来源） |
| `lua_saved` | struct | 参数存档：`lua_saved[script][action][key]` |
| `lua_meta` | struct | 动作/参数元数据（`params()`、`actions()` 的数据源） |

## 4. 执行一个本地文件脚本

```gml
/// 按字节读一个 UTF-8 文本文件（不依赖换行符，见第 8 节第 10 条）
function lua_read_text(_path) {
	if (!file_exists(_path)) return "";
	var _bin = file_bin_open(_path, 0);
	if (_bin < 0) return "";
	var _size = file_bin_size(_bin);        // 注意：参数是文件 id，不是路径
	if (_size <= 0) {
		file_bin_close(_bin);
		return "";
	}
	var _buf = buffer_create(_size+1, buffer_grow, 1);
	for (var _i = 0; _i < _size; _i++) {
		var _byte = file_bin_read_byte(_bin);
		if (_byte < 0) break;
		buffer_write(_buf, buffer_u8, _byte);
	}
	file_bin_close(_bin);
	buffer_write(_buf, buffer_u8, 0);
	buffer_seek(_buf, buffer_seek_start, 0);
	var _src = buffer_read(_buf, buffer_text);
	buffer_delete(_buf);
	return _src;
}
```

```gml
var _core = global.lua_scripts;
var _id = "beat_filler";                                    // 稳定 id，参数存档按它存
var _path = global.EXTERNAL_TOOLS_PATH + "scripts/" + _id + ".lua";
var _src = lua_read_text(_path);
if (_src == "") {
	show_debug_message("script not found: " + _path);
	exit;
}

var _compiled = _core.compile(_id, _src);
if (!_compiled.ok) {
	show_debug_message(_compiled.err);                       // "syntax error: beat_filler.lua:3: ..."
	exit;
}

var _actions = _core.actions(_id);                           // 脚本里可能注册了多个动作
if (array_length(_actions) == 0) { exit; }

var _action = _actions[0].aid;
var _result = _core.run(_id, _action, { cursor: 12.5, lane: 3 });
if (_result.ok) show_debug_message("result: " + _result.result);
else show_debug_message("error: " + _result.err);
```

`run` 的 `ctx` 规则：

- 只放**标量**（数字 / 字符串 / 布尔）。`struct`、`array`、`method` 会被**静默丢弃**。
- 数字进 Lua 是 `number`（字符串 `"12.5"` 这种会自动转成数字，仅限纯数字文本）。
- 脚本里能额外拿到 `ctx.script`、`ctx.action`、`ctx.params`（= 解析后的参数表）。

## 5. 拿 schema（参数面板的数据源）

```gml
var _schema = _core.params(_id, _action);       // 数组，可能为空
```

| 字段 | 类型 | 含义 |
|---|---|---|
| `key` | string | 参数名（脚本里的键） |
| `kind` | string | `int` / `number` / `range` / `bool` / `string` / `enum` / `any` |
| `def` | string | 脚本声明的默认值，**字符串**（`"4"`、`"true"`、`"linear"`） |
| `lo` / `hi` | string | `range` 的上下界；`int`/`number` 若声明了则仅作数值校验。可能为 `""` |
| `step` | string | `range` 的步长；没有则为 `""`（实现里默认按 1 处理） |
| `label` | string | 显示名，没写时等于 `key` |
| `values` | string | `enum` 的候选值，逗号分隔（`"linear,sine"`），非 `enum` 为 `""` |

### 按 kind 选控件

| kind | 控件 | 说明 |
|---|---|---|
| `int` / `number` | **数字输入框** | 不是滑条。`lo`/`hi` 若存在只用来校验范围，不要拿它画滑条 |
| `range` | **滑条** | 必须声明 `min` 和 `max`；`step` 省略时按 1。取值会被吸附到 `min + n*step` 并 clamp 到 `min..max` |
| `bool` | 勾选框 | 值统一按 `"true"` / `"false"` 处理 |
| `enum` | 下拉框 | 选项来自 `values` 的逗号分隔列表 |
| `string` / `any` | 文本框 | |

要点：

1. **全是字符串**，UI 侧自己转：`real(_p.def)`、`_p.lo == "" ? undefined : real(_p.lo)`、`_p.kind == "bool" ? _p.def == "true" : ...`。
2. **必须先 `compile` 才能拿到 schema**。`compile` 开头会清空该脚本的元数据，失败时 `actions()` / `params()` 都是空数组。
3. 当前生效值用 `get_param(id, action, key)`；返回 `undefined` 表示用户没改过，应回退到 `def`。注意它返回的是**原始存档值**，未经 step 吸附/范围裁剪；脚本里 `cfg` 拿到的是处理后的值。`range` 类型的控件最好在 UI 侧先按 `min/step` 吸附再存，避免"面板显示 0.3、脚本收到 0.25"。
4. 参数值是在 **compile 时**合并成脚本的 `cfg` 的，所以：

   > 用户改完参数 → `set_param(...)` → **必须重新 `compile`** 才生效。

   重新 compile 需要源码，所以 UI 侧要么缓存上次读到的源码字符串，要么重读文件。

   示例：

```gml
_core.set_param(_id, _action, "density", 8);
_core.compile(_id, _src);                                  // _src 是之前读到的源码
var _result = _core.run(_id, _action, ctx);
```

5. `set_param` 只写内存（`lua_saved`），**落盘还没做**（见第 7 节）。

按 `kind` 生成控件的骨架：

```gml
var _p = _schema[_i];
var _value = _core.get_param(_id, _action, _p.key);
if (_value == undefined) _value = _p.def;

switch (_p.kind) {
	case "int": {
		var _v = real(_value);                              // 输入框，取整
		break;
	}
	case "number": {
		var _v = real(_value);                              // 输入框，浮点
		break;
	}
	case "range": {
		var _v = real(_value);
		var _lo = real(_p.lo);
		var _hi = real(_p.hi);
		var _step = (_p.step == "") ? 1 : real(_p.step);
		// 滑条：_lo.._hi，步长 _step
		break;
	}
	case "bool": {
		var _on = (_value == "true" || _value == true);
		break;
	}
	case "enum": {
		var _options = string_split(_p.values, ",");
		// 下拉框，选中项 == _value
		break;
	}
	default: {
		// string / any：文本框
		break;
	}
}
```

## 6. 脚本侧契约（写测试脚本时用）

```lua
api.register(id, label, desc, params, run)
```

- 只有 `id` 和 `run` 必需；`label` / `desc` / `params` 可省（用 `nil` 占位）。
- 简写（函数放在 label/desc/params 槽位时自动认作 run）：
  - `api.register("x", run)`
  - `api.register("x", "label", run)`
  - `api.register("x", "label", "desc", run)`
- `params` 表格式：

```lua
params = {
	density = { type = "int",    default = 4,        label = "每拍音符数" },      -- 输入框
	amount  = { type = "range",  default = 0.5, min = 0, max = 1, step = 0.1,
	            label = "强度" },                                                  -- 滑条
	mode    = { type = "enum",   default = "linear", values = { "linear", "sine" } },
	enabled = { type = "bool",   default = true },
	tag     = { type = "string", default = "hi" },
}
```

各类型规则：

| type | 说明 |
|---|---|
| `int` | 输入型整数；`min`/`max` 可选，仅作校验 |
| `number` | 输入型浮点；`min`/`max` 可选，仅作校验 |
| `range` | 滑条；**必须给 `min` 和 `max`**，`step` 可选（默认 1，必须 > 0）。取值为 `min + n*step`，并且 clamp 到 `min..max` |
| `bool` | 布尔 |
| `enum` | 必须给 `values` 数组 |
| `string` / `any` | 文本 |

- `run(ctx, cfg)`：`ctx` 是调用现场，`cfg` 是解析好的参数（已按 `type` 转换：`int` 是整数、`range`/`number` 是数字且已按 step 吸附并 clamp、`bool` 是布尔、`enum` 落在候选值里）。
- 沙箱：脚本里**没有** `os` / `io` / `debug` / `require`；有 `string` / `math` / `table` / `utf8` / `pairs` / `pcall` / `setmetatable` 等。
- 每次调用有 **200 万条指令**预算，超了报 `script exceeded the instruction budget (infinite loop?)`。
- 返回值会被 `tostring` 回传给 GML（`run().result`）。
- 顶层代码在 `compile` 时执行 —— 约定**顶层只做 `api.register`**，不要改数据。

最小验证脚本：

```lua
api.register("hello", "Hello", "Prints a greeting", {
	times = { type = "int", default = 2, min = 1, max = 5 },
}, function(ctx, cfg)
	local parts = {}
	for i = 1, cfg.times do parts[i] = "hi" .. i end
	api.log("script=" .. tostring(ctx.script))
	return table.concat(parts, ",")
end)
```

期望 `run("hello", "hello", {})` → `{ ok: true, result: "hi1,hi2" }`，同时日志里出现 `[lua] script=hello`。

## 7. 待办与已完成

已完成（`obj_script_panel`，F2 或编辑器里的 `script` 按钮打开）：

- **参数面板**（第 5 节的骨架）：按 `kind` 生成控件，`int`/`number`/`string` 文本框、`range` 滑条（拖动时按 `step` 吸附）、`bool` 勾选、`enum` 下拉。
- **脚本列表 / 目录扫描 / 刷新**：扫描 `global.EXTERNAL_TOOLS_PATH + "scripts/*.lua"`，逐个 `compile`，失败的标红；Refresh 重新读盘并重编译（可当手动热重载），选中项按脚本 id 保持。
- **错误展示**：`err` 文本进状态栏，`lua_log` 尾部显示在面板下方。

`obj_script_window`（F1）的纯文本编辑器有两种执行方式，按代码内容自动选：

- 代码里**出现 `api.register`** → 走 `compile()` + `actions()` + `run()`，每个动作依次跑（和脚本文件一样）。
- **没有 `api.register`** → 走 `eval()`：当成裸代码块直接执行，`ctx`、`api` 都可以直接用，`return` 的值显示在输出区，全局变量在多次执行之间保留（相当于一个带编辑器上下文的 REPL）。窗口底部会实时显示当前 `ctx: cursor/lane/notes`。

两个窗口的文本编辑统一走 `scripts/text_edit/text_edit.gml` 里的 `TextEdit` 构造体（`new TextEdit(true/false)`）：缓冲、光标、选区、剪贴板、以及全部编辑快捷键都在那里，单行/多行只差一个 `multiline` 开关。加新的文本控件时直接用这个，不要再各写一套。

仍没做：

1. **参数落盘**：**不做**（已确认参数不需要跨运行保留）。`lua_saved` 只活在本次运行内，重启回到脚本声明的 `default`；`lua_saved_text()` 保留原职 —— `compile()` 时把存档序列化后作为第三个参数喂给 `__load`。
2. **脚本改谱**：已做，见 `notes/lua_api.md`。API 表现在直接放在 `lua_script_core/Other_10.gml` 的 `lua_apis` 里（struct of methods，和 `api.log` 同一个机制），方法**当场执行并返回真实值**；Lua 侧只按 GML 给的路径表把每个方法包一层"返回值以 `!` 开头就 `error()`"的包装，所以加 API 只写 GML。撤回粒度默认一操作一条，`api.batch.begin/commit` 可合并。
3. **自动热重载**：监听源文件变化后自动重新 `compile`；目前靠面板的 Refresh 手动触发。

## 8. 踩过的坑

1. `ctx` 里的 `struct`/`array`/`method` 会被静默丢弃（只有标量能过去）。
2. `run().result` 是**字符串**，数字要 `real()`。
3. `compile` 失败会清空该脚本的动作表 → `actions()` 返回空，UI 要按"编译失败"处理而不是"没有动作"。
4. 改参数后不重新 `compile` 不生效。
5. GML 侧结构体成员名不能撞关键字/内置名（`default`、`min`、`max`、`id`、`type`、`error` 都已在实现里避开，新加字段时注意）。
6. `lua_runtime.lua` 是外部文件，打包后必须落在 `EXTERNAL TOOLS/core/` 下，否则脚本功能整体不可用（日志会明说）。
7. **IDE 开着时不要在外部改这些文件**：IDE 保存会用它的旧缓冲覆盖磁盘改动（已经踩过一次，丢了一轮修改）。
8. `range` 少了 `min`/`max` 或 `step <= 0` 会在 `compile` 时报错（`range param needs numeric min and max` / `needs a positive step`），这是**编译错误**，不是参数面板的问题。
9. 参数的输出顺序是 **按 `key` 字母序**（不是脚本里写的顺序），UI 若要固定顺序得自己排序或额外给 `order` 字段（目前没有）。
10. **不要用 `file_text_*` 读脚本/运行时源码**：文件是 LF-only 换行（VS Code、Git、本仓库里的 `.lua` 都是）时，`file_text_read_string` 只返回第一行，之后一直返回 `""`，而 `file_text_eof` **永远不返回 true** → 死循环，表现为游戏卡在 `About to startroom`。用第 4 节的字节读法（`file_bin_*` + buffer + 末尾补 `0` + `buffer_read(buffer_text)`），它对 CRLF/LF/CR 一视同仁，UTF-8 字节也原样保留。
11. 排查启动卡死时，`show_debug_message` 的输出在 **IDE 的 Output 窗口**，不在 Igor 的编译日志里。
12. **Lua 回调 GML 是可行的，但必须用 `method(self, ...)` 绑定**：`__gml_action` / `__gml_param` / `lua_apis.log/warn/print` 都是绑定到 core 的方法。Apollo 调用 GML 函数时传的 self 不是 core 实例，不绑定的话函数体里碰 `lua_meta` / `lua_log` 就会失败；绑定后 self 才是 core。验证方法：在回调里临时 `show_debug_message`，并在 `compile()` 里打印 `variable_struct_names_count(lua_meta[script])`（应为动作数）。
13. **`array_sort` 的返回值是 N/A**（只就地排序）。`var _ids = array_sort(...)` 会得到 `undefined` → `array_length(undefined)` 是 0 → 循环一次都不跑。`actions()` 和 `lua_saved_text()` 里都踩过，表现是"`compile` 成功、但动作表为空、且没有任何错误日志"。正确写法是先取名字、再就地排序。
14. **别用局部 `var` 在闭包里接收 Apollo 的错误**：`global.g_lua_error_handler = function(...) { _error = ... }` 里的 `_error` 拿不到值（闭包捕获不可靠），失败会被静默吞掉。改成写 `global.` 变量（现在是 `global.lua_install_error`）。
15. `compile()` 现在额外做了一道保险：`__load` 没报错但 `actions()` 为空时，直接返回 `no action was registered (the lua->gml callback did not arrive)`，免得再出现"没动作也没错误"的哑失败。

