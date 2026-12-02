local CENTER_BY_TAIL = {
    [4] = 11,
    [6] = 6,
    [7] = 6,
    [8] = 12,
    [11] = 11,
    [12] = 12,
    [17] = 17,
    [18] = 17,
    [19] = 19,
    [20] = 19,
    [21] = 21,
    [22] = 21,
    [23] = 23,
    [24] = 23,
}

local ANCHORS = { "左边缘", "中心" }

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function left_edge(x, width, anchor)
    if anchor == "中心" then
        return x - width / 2
    end
    return x
end

local function note_at(div, i, cfg, b0, b1, p0, p1, w0, w1, kind, oya)
    local t = i / div
    local e = api.ease(cfg.easing, t)
    local p = lerp(p0, p1, e)
    local w = lerp(w0, w1, e)
    return api.notes.add(lerp(b0, b1, t), left_edge(p, w, cfg.anchor), w, kind, "1", oya or 0)
end

local function note_by_edges(div, i, cfg, b0, b1, l0, l1, r0, r1, kind, oya)
    local t = i / div
    local l = lerp(l0, l1, api.ease(cfg.leftEasing, t))
    local r = lerp(r0, r1, api.ease(cfg.rightEasing, t))
    return api.notes.add(lerp(b0, b1, t), math.min(l, r), math.abs(r - l), kind, "1", oya or 0)
end

local function note_by_nid(nid, role)
    local n = api.notes.get(nid)
    if n == nil then
        api.error(role .. "note 不存在:nid=" .. tostring(nid))
    end
    return n
end

local function nid_is_tail(nid)
    local n = api.notes.get(nid)
    return n ~= nil and n.is_tail
end

local function endpoints(cfg)
    local head = note_by_nid(cfg.startNID, "头部")
    local tail = note_by_nid(cfg.endNID, "尾部")
    if head.nid == tail.nid then
        api.error("头部和尾部不能是同一个 note")
    end
    if head.ichi >= tail.ichi then
        api.error("头部 note 必须早于尾部 note")
    end
    return head, tail
end

local function fill_note_manual(ctx, cfg)
    if cfg.endBeat <= cfg.startBeat then
        api.error("结束拍必须大于起始拍")
    end
    api.batch.start("填充 note")
    for i = 0, cfg.div do
        note_at(cfg.div, i, cfg, cfg.startBeat, cfg.endBeat,
            cfg.spos, cfg.epos, cfg.swidth, cfg.ewidth, cfg.kind)
    end
    api.batch.finish()
    return string.format("填充 %d 个 note", cfg.div + 1)
end

local function fill_note_from_notes(ctx, cfg)
    local head, tail = endpoints(cfg)
    api.batch.start("按头尾填充 note")
    local l0, l1 = head.pos, tail.pos
    local r0, r1 = head.pos + head.width, tail.pos + tail.width
    local count = 0
    for i = 1, cfg.div - 1 do
        note_by_edges(cfg.div, i, cfg, head.ichi, tail.ichi, l0, l1, r0, r1, cfg.kind)
        count = count + 1
    end
    api.batch.finish()
    return string.format("填充 %d 个 note", count)
end

local function fill_hold_manual(ctx, cfg)
    if cfg.endBeat <= cfg.startBeat then
        api.error("结束拍必须大于起始拍")
    end
    api.batch.start("填充长条")
    local prev = api.notes.add(cfg.startBeat,
        left_edge(cfg.spos, cfg.swidth, cfg.anchor), cfg.swidth, cfg.headKind)
    local first_center = nil
    for i = 1, cfg.div - 1 do
        local nid = note_at(cfg.div, i, cfg, cfg.startBeat, cfg.endBeat,
            cfg.spos, cfg.epos, cfg.swidth, cfg.ewidth, cfg.centerKind, prev)
        if first_center == nil then first_center = nid end
        prev = nid
    end
    local tail_nid = api.notes.add(cfg.endBeat,
        left_edge(cfg.epos, cfg.ewidth, cfg.anchor), cfg.ewidth, cfg.tailKind, "1", prev)
    if first_center ~= nil and not nid_is_tail(first_center) then
        api.error("中间类型必须是长条类型")
    end
    if not nid_is_tail(tail_nid) then
        api.error("尾部类型必须是长条类型")
    end
    api.batch.finish()
    return string.format("填充 %d 个中间点", cfg.div - 1)
end

local function fill_hold_from_notes(ctx, cfg)
    local head, tail = endpoints(cfg)
    if not tail.is_tail then
        api.error("尾部 note 不是长条类型")
    end
    local center_kind = cfg.centerKind
    if center_kind == 0 then
        center_kind = CENTER_BY_TAIL[tail.kind]
        if center_kind == nil then
            api.error("无法从尾部类型 " .. tostring(tail.kind) .. " 推导中间类型")
        end
    end
    api.batch.start("按头尾填充长条")
    local l0, l1 = head.pos, tail.pos
    local r0, r1 = head.pos + head.width, tail.pos + tail.width
    local prev = head.nid
    local first_center = nil
    for i = 1, cfg.div - 1 do
        local nid = note_by_edges(cfg.div, i, cfg, head.ichi, tail.ichi,
            l0, l1, r0, r1, center_kind, prev)
        if first_center == nil then first_center = nid end
        prev = nid
    end
    if first_center ~= nil and not nid_is_tail(first_center) then
        api.error("中间类型必须是长条类型")
    end
    api.notes.set(tail.nid, "oya", prev)
    api.batch.finish()
    return string.format("填充 %d 个中间点, 尾部已连到 %d", cfg.div - 1, prev)
end

api.register("note.manual",
    "填充 note (手动参数) ",
    "按起始/结束拍和横坐标,宽度填充 note,位置按缓动插值",
    {
        { key = "startBeat", type = "number", default = 0, min = 0, max = 9999999, label = "起始拍" },
        { key = "endBeat", type = "number", default = 4, min = 0, max = 9999999, label = "结束拍" },
        { key = "spos", type = "number", default = 0, min = 0, max = 16, label = "起始横坐标" },
        { key = "epos", type = "number", default = 0, min = 0, max = 16, label = "结束横坐标" },
        { key = "swidth", type = "number", default = 1, min = 0, max = 16, label = "起始宽度" },
        { key = "ewidth", type = "number", default = 1, min = 0, max = 16, label = "结束宽度" },
        { key = "div", type = "int", default = 16, min = 1, max = 4096, label = "分段数" },
        { key = "kind", type = "int", default = 1, min = 1, max = 27, label = "note 类型" },
        { key = "easing", type = "enum", values = api.ease_names, default = "linear", label = "缓动" },
        { key = "anchor", type = "enum", values = ANCHORS, default = "左边缘", label = "横坐标基准" },
    },
    fill_note_manual
)

api.register("note.from_notes",
    "填充 note (按头尾 note) ",
    "读取头尾 note 的位置和宽度,在两者之间填充 note",
    {
        { key = "startNID", type = "int", default = 0, min = 0, max = 9999999, label = "头部 nid" },
        { key = "endNID", type = "int", default = 0, min = 0, max = 9999999, label = "尾部 nid" },
        { key = "div", type = "int", default = 8, min = 1, max = 4096, label = "分段数" },
        { key = "kind", type = "int", default = 1, min = 1, max = 27, label = "note 类型" },
        { key = "leftEasing", type = "enum", values = api.ease_names, default = "linear", label = "左侧缓动" },
        { key = "rightEasing", type = "enum", values = api.ease_names, default = "linear", label = "右侧缓动" },
    },
    fill_note_from_notes
)

api.register("hold.manual",
    "填充长条 (手动参数) ",
    "按起始/结束拍和横坐标,宽度创建头,中,尾相连的长条",
    {
        { key = "startBeat", type = "number", default = 0, min = 0, max = 9999999, label = "起始拍" },
        { key = "endBeat", type = "number", default = 4, min = 0, max = 9999999, label = "结束拍" },
        { key = "spos", type = "number", default = 0, min = 0, max = 16, label = "起始横坐标" },
        { key = "epos", type = "number", default = 0, min = 0, max = 16, label = "结束横坐标" },
        { key = "swidth", type = "number", default = 1, min = 0, max = 16, label = "起始宽度" },
        { key = "ewidth", type = "number", default = 1, min = 0, max = 16, label = "结束宽度" },
        { key = "headKind", type = "int", default = 3, min = 1, max = 27, label = "头部类型" },
        { key = "centerKind", type = "int", default = 11, min = 1, max = 27, label = "中间类型" },
        { key = "tailKind", type = "int", default = 4, min = 1, max = 27, label = "尾部类型" },
        { key = "div", type = "int", default = 4, min = 1, max = 4096, label = "分段数" },
        { key = "easing", type = "enum", values = api.ease_names, default = "linear", label = "缓动" },
        { key = "anchor", type = "enum", values = ANCHORS, default = "左边缘", label = "横坐标基准" },
    },
    fill_hold_manual
)

api.register("hold.from_notes",
    "填充长条 (按头尾 note) ",
    "读取头尾 note, 插入中间点并把尾部连到最后插入的 note",
    {
        { key = "startNID", type = "int", default = 0, min = 0, max = 9999999, label = "头部 nid" },
        { key = "endNID", type = "int", default = 0, min = 0, max = 9999999, label = "尾部 nid" },
        { key = "centerKind", type = "int", default = 0, min = 0, max = 27, label = "中间类型 (0=自动)" },
        { key = "div", type = "int", default = 4, min = 1, max = 4096, label = "分段数" },
        { key = "leftEasing", type = "enum", values = api.ease_names, default = "linear", label = "左侧缓动" },
        { key = "rightEasing", type = "enum", values = api.ease_names, default = "linear", label = "右侧缓动" },
    },
    fill_hold_from_notes
)
