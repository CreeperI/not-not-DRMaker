api.register("summary", "Chart summary", "Logs the editor state and returns it as a line", {
	tag = { type = "string", default = "cur", label = "prefix" },
}, function(ctx, cfg)
	local line = string.format("%s cursor=%s lane=%s notes=%s",
		cfg.tag, tostring(ctx.cursor), tostring(ctx.lane), tostring(ctx.notes))
	api.log(line)
	return line
end)

api.register("fill", "Fill beats", "Demo of every param kind", {
	density = { type = "int", default = 4, min = 1, max = 32, label = "notes per beat" },
	amount = { type = "range", default = 0.5, min = 0, max = 1, step = 0.1, label = "amount" },
	mode = { type = "enum", default = "linear", values = { "linear", "sine", "ease" }, label = "curve" },
	enabled = { type = "bool", default = true, label = "enabled" },
	tag = { type = "string", default = "hi", label = "tag" },
}, function(ctx, cfg)
	local parts = {}
	for i = 1, math.min(cfg.density, 8) do
		parts[i] = cfg.tag .. i
	end
	api.log(string.format("mode=%s amount=%.2f enabled=%s", cfg.mode, cfg.amount, tostring(cfg.enabled)))
	return table.concat(parts, ",")
end)
