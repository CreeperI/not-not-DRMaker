---@meta

---@class Note
---@field nid integer
---@field ichi number
---@field pos number
---@field width number
---@field kind integer
---@field up string
---@field oya integer
---@field dndir string
---@field ms number
---@field dms number

---@class ChartInfo
---@field offset number
---@field beat number
---@field bpmn integer
---@field scn integer
---@field notes integer
---@field nextnid integer
---@field cursor number
---@field lane number
---@field wari number
---@field playing integer
---@field oya integer

---@class TablePoint
---@field time number
---@field val number

---@class UndoInfo
---@field depth integer
---@field redo integer
---@field label string

---@class Ctx
---@field cursor number
---@field lane number
---@field wari number
---@field offset number
---@field playing integer
---@field notes integer
---@field script string
---@field action string
---@field params table

---@alias ParamType "int"|"number"|"range"|"bool"|"string"|"enum"|"any"

---@class ParamDef
---@field type? ParamType
---@field default? number|string|boolean
---@field label? string
---@field min? number
---@field max? number
---@field step? number
---@field values? string[]

---@class ParamEntry: ParamDef
---@field key string
---@field name? string

---@type Ctx
ctx = {}

api = {}

api.version = ""

---@param text string
function api.log(text) end

---@param text string
function api.warn(text) end

---@param ... any
function api.print(...) end

---@param mode "op"|"run"
---@return "op"|"run"
function api.mode(mode) end

---@param on? boolean
---@return boolean
function api.strict(on) end

---@return boolean
function api.rollback() end

---@param message string
function api.error(message) end

---@param name string
---@param t number
---@return number
function api.ease(name, t) end

---@type string[]
api.ease_names = {}

---@overload fun(id: string, run: fun(ctx: Ctx, cfg: table)): table
---@overload fun(id: string, label: string, run: fun(ctx: Ctx, cfg: table)): table
---@overload fun(id: string, label: string, desc: string, run: fun(ctx: Ctx, cfg: table)): table
---@param id string
---@param label? string
---@param desc? string
---@param params? table<string, ParamDef>|ParamEntry[]
---@param run fun(ctx: Ctx, cfg: table)
---@return table
function api.register(id, label, desc, params, run) end

api.notes = {}

---@param ichi number
---@param pos number
---@param width? number
---@param kind? integer
---@param up? string
---@param oya? integer
---@param dndir? string
---@return integer
function api.notes.add(ichi, pos, width, kind, up, oya, dndir) end

---@param nid integer
---@param key "ichi"|"pos"|"width"|"kind"|"up"|"oya"|"dndir"
---@param value number|string
---@return boolean
function api.notes.set(nid, key, value) end

---@param nid integer
---@return boolean
function api.notes.del(nid) end

api.bpm = {}

---@param time number
---@param val number
---@return boolean
function api.bpm.add(time, val) end

---@param time number
---@return boolean
function api.bpm.del(time) end

api.sc = {}

---@param time number
---@param val number
---@return boolean
function api.sc.add(time, val) end

---@param time number
---@return boolean
function api.sc.del(time) end

api.chart = {}

---@param val number
---@return boolean
function api.chart.offset(val) end

---@param val number
---@return boolean
function api.chart.beat(val) end

---@param nid integer
---@return boolean
function api.chart.oya(nid) end

---@param bar number
---@return boolean
function api.chart.set_cursor(bar) end

api.batch = {}

---@param label? string
---@return boolean
function api.batch.start(label) end

---@return boolean
function api.batch.finish() end

---@return boolean
function api.batch.cancel() end

api.query = {}

---@return ChartInfo
function api.query.chart() end

---@param nid integer
---@return Note|nil
function api.query.single_note(nid) end

---@param from? number
---@param to? number
---@return Note[]
function api.query.notes(from, to) end

---@return TablePoint[]
function api.query.bpm() end

---@return TablePoint[]
function api.query.sc() end

---@return UndoInfo
function api.query.undo() end

api.selection = {}

---@return Note[]
function api.selection.get() end

---@param nids integer[]
---@return boolean
function api.selection.set(nids) end

---@param nids integer[]
---@return boolean
function api.selection.add(nids) end

---@param nids integer[]
---@return boolean
function api.selection.remove(nids) end

---@return boolean
function api.selection.clear() end
