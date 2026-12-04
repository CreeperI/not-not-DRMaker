local function lerp(a, b, t)
    return a + (b - a) * t
end

local function sorted_bpm()
    local list = api.bpm.get()
    table.sort(list, function(a, b) return a.time < b.time end)
    return list
end

local function segment_seconds(list, offset, beat)
    local seconds = {}
    for i = 1, #list do
        if i == 1 then
            seconds[i] = offset
        else
            seconds[i] = seconds[i - 1] + (list[i].time - list[i - 1].time) * (60 / list[i - 1].val) * 4 * beat
        end
    end
    return seconds
end

local function ms_to_bar(ms, list, seconds, beat)
    if #list <= 0 then return 0 end
    local t = ms / 1000
    local i = #list
    if t < seconds[1] then
        i = 1
    else
        for j = 1, #list - 1 do
            if t < seconds[j + 1] then
                i = j
                break
            end
        end
    end
    return list[i].time + (t - seconds[i]) / ((60 / list[i].val) * 4 * beat)
end

local function positions_ms(ctx, first, last, div)
    if last <= first then
        api.error("结束毫秒必须大于起始毫秒")
    end
    local list = sorted_bpm()
    local seconds = segment_seconds(list, ctx.offset, ctx.beat)
    local out = {}
    for i = 0, div do
        local ms = lerp(first, last, i / div)
        local bar = ms_to_bar(ms, list, seconds, ctx.beat)
        if bar < 0 then
            api.error(string.format("毫秒 %g 在当前 BPM 下位于第 0 小节之前", ms))
        end
        out[i + 1] = bar
    end
    return out
end

local function positions_beat(first, last, div)
    if last <= first then
        api.error("结束拍必须大于起始拍")
    end
    local out = {}
    for i = 0, div do
        out[i + 1] = lerp(first, last, i / div)
    end
    return out
end

local function commit(cfg, bars, add, name)
    api.batch.start("填充 " .. name)
    for i = 0, cfg.div do
        local val = lerp(cfg.fromVal, cfg.toVal, api.ease(cfg.easing, i / cfg.div))
        if val <= 0 then val = 0.001 end
        add(bars[i + 1], val)
    end
    api.batch.finish()
    return string.format("填充 %d 段 %s", cfg.div + 1, name)
end

local function bpm_ms(ctx, cfg)
    return commit(cfg, positions_ms(ctx, cfg.startMs, cfg.endMs, cfg.div), api.bpm.add, "BPM")
end

local function bpm_beat(ctx, cfg)
    return commit(cfg, positions_beat(cfg.startBeat, cfg.endBeat, cfg.div), api.bpm.add, "BPM")
end

local function sc_ms(ctx, cfg)
    return commit(cfg, positions_ms(ctx, cfg.startMs, cfg.endMs, cfg.div), api.sc.add, "SC")
end

local function sc_beat(ctx, cfg)
    return commit(cfg, positions_beat(cfg.startBeat, cfg.endBeat, cfg.div), api.sc.add, "SC")
end

api.register("bpm.ms",
    "填充 BPM (毫秒)",
    "在毫秒区间内等分插入 BPM 段,值按缓动插值,位置按当前 BPM 换算成小节",
    {
        { key = "startMs", type = "number", default = 0, min = 0, max = 99999999, label = "起始毫秒" },
        { key = "endMs", type = "number", default = 4000, min = 0, max = 99999999, label = "结束毫秒" },
        { key = "fromVal", type = "number", default = 180, min = 1, max = 9999, label = "起始 BPM" },
        { key = "toVal", type = "number", default = 180, min = 1, max = 9999, label = "结束 BPM" },
        { key = "div", type = "int", default = 4, min = 1, max = 4096, label = "分段数" },
        { key = "easing", type = "enum", values = api.ease_names, default = "linear", label = "值的缓动" },
    },
    bpm_ms
)

api.register("bpm.beat",
    "填充 BPM (按拍)",
    "在拍区间内等分插入 BPM 段,值按缓动插值",
    {
        { key = "startBeat", type = "beat", default = 0, min = 0, max = 9999999, label = "起始拍" },
        { key = "endBeat", type = "beat", default = 4, min = 0, max = 9999999, label = "结束拍" },
        { key = "fromVal", type = "number", default = 180, min = 1, max = 9999, label = "起始 BPM" },
        { key = "toVal", type = "number", default = 180, min = 1, max = 9999, label = "结束 BPM" },
        { key = "div", type = "int", default = 4, min = 1, max = 4096, label = "分段数" },
        { key = "easing", type = "enum", values = api.ease_names, default = "linear", label = "值的缓动" },
    },
    bpm_beat
)

api.register("sc.ms",
    "填充 SC (毫秒)",
    "在毫秒区间内等分插入变速段,值按缓动插值,位置按当前 BPM 换算成小节",
    {
        { key = "startMs", type = "number", default = 0, min = 0, max = 99999999, label = "起始毫秒" },
        { key = "endMs", type = "number", default = 4000, min = 0, max = 99999999, label = "结束毫秒" },
        { key = "fromVal", type = "number", default = 1, min = 0.001, max = 999, label = "起始 SC" },
        { key = "toVal", type = "number", default = 1, min = 0.001, max = 999, label = "结束 SC" },
        { key = "div", type = "int", default = 4, min = 1, max = 4096, label = "分段数" },
        { key = "easing", type = "enum", values = api.ease_names, default = "linear", label = "值的缓动" },
    },
    sc_ms
)

api.register("sc.beat",
    "填充 SC (按拍)",
    "在拍区间内等分插入变速段,值按缓动插值",
    {
        { key = "startBeat", type = "beat", default = 0, min = 0, max = 9999999, label = "起始拍" },
        { key = "endBeat", type = "beat", default = 4, min = 0, max = 9999999, label = "结束拍" },
        { key = "fromVal", type = "number", default = 1, min = 0.001, max = 999, label = "起始 SC" },
        { key = "toVal", type = "number", default = 1, min = 0.001, max = 999, label = "结束 SC" },
        { key = "div", type = "int", default = 4, min = 1, max = 4096, label = "分段数" },
        { key = "easing", type = "enum", values = api.ease_names, default = "linear", label = "值的缓动" },
    },
    sc_beat
)
