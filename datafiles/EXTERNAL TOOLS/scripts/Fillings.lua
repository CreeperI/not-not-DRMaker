function NoteFill(ctx, params)
    api.mode("run")
    if params.startBeat >= params.endBeat then
        return "起始拍必须小于结束拍"
    end
    local dB = params.endBeat - params.startBeat
    local dP = params.epos - params.spos
    local dW = params.ewidth - params.swidth
    for i = 0, params.step do
        local prog = i / params.step
        local b = params.startBeat + dB * prog
        local p = params.spos + dP * api.ease(params.easing, prog)
        local w = params.swidth + dW * api.ease(params.easing, prog)
        if params.posCenter then
            p = p - w / 2
        end
        api.notes.add(b, p, w, params.nkind)
    end
end

api.register("fillings.non_hold",
    "填充note",
    "按指定缓动填充音符",
    {
        { key = "startBeat", type = "number", default = 0, min = 0, max = 9999999, label = "起始拍" },
        { key = "endBeat", type = "number", default = 0, min = 0, max = 9999999, label = "结束拍" },
        { key = "step", type = "int", default = 0, min = 0, max = 9999999, label = "步长" },
        { key = "easing", type = "enum", values = api.ease_names, label = "缓动类型", default = "linear" },
        { key = "spos", type = "number", default = 0, min = 0, max = 9999999, label = "起始位置" },
        { key = "swidth", type = "number", default = 0, min = 0, max = 9999999, label = "起始宽度" },
        { key = "epos", type = "number", default = 0, min = 0, max = 9999999, label = "结束位置" },
        { key = "ewidth", type = "number", default = 0, min = 0, max = 9999999, label = "结束宽度" },
        { key = "nkind", type = "number", default = 1, min = 1, max = 27, label = "填充note类型" },
        { key = "posCenter", type = "bool", default = false, label = "中心点位于note中点" }
    },
    NoteFill
)
