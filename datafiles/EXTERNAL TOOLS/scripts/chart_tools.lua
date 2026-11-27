api.register("fill", "Fill beats", "Put taps on one lane between two bars", {
	from = { type = "number", default = 0, label = "from (bar)" },
	to = { type = "number", default = 4, label = "to (bar)" },
	div = { type = "int", default = 4, min = 1, max = 32, label = "notes per bar" },
	lane = { type = "int", default = 0, min = 0, max = 15, label = "lane" },
	kind = { type = "int", default = 1, min = 1, max = 27, label = "kind" },
}, function(ctx, cfg)
	if cfg.to <= cfg.from then return "to must be greater than from" end
	local step = 1/cfg.div
	api.batch.start("Fill beats")
	local added = 0
	local t = cfg.from
	while t < cfg.to do
		api.notes.add(t, cfg.lane, 1, cfg.kind)
		added = added + 1
		t = t + step
	end
	api.batch.finish()
	return added .. " notes"
end)

api.register("info", "Chart info", "Read the chart state back and log it", nil, function(ctx)
	local c = api.query.chart()
	local u = api.query.undo()
	api.log(string.format("notes=%d bpm=%d sc=%d offset=%.3f beat=%.3f undo=%d",
		c.notes, c.bpmn, c.scn, c.offset, c.beat, u.depth))
	local near = api.query.notes(ctx.cursor, ctx.cursor + 1)
	local lines = {}
	for i = 1, math.min(#near, 5) do
		local n = near[i]
		lines[i] = string.format("#%d bar=%.2f lane=%.2f kind=%d", n.nid, n.ichi, n.pos, n.kind)
	end
	return table.concat(lines, " | ")
end)

api.register("shift", "Shift range", "Move every note in a bar range sideways, one undo step per note", {
	from = { type = "number", default = 0, label = "from (bar)" },
	to = { type = "number", default = 4, label = "to (bar)" },
	dx = { type = "number", default = 1, label = "lanes to move" },
}, function(ctx, cfg)
	local list = api.query.notes(cfg.from, cfg.to)
	local moved = 0
	for i = 1, #list do
		local n = list[i]
		if n.pos + cfg.dx >= 0 and n.pos + cfg.dx + n.width <= 16 then
			api.notes.set(n.nid, "pos", n.pos + cfg.dx)
			moved = moved + 1
		end
	end
	return moved .. " of " .. #list .. " notes moved"
end)

api.register("jump", "Jump", "Move the cursor to a bar", {
	bar = { type = "number", default = 0, label = "bar" },
}, function(ctx, cfg)
	api.chart.set_cursor(cfg.bar)
	return "cursor -> " .. cfg.bar
end)
