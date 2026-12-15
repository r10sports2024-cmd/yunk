return function(env)
local createInstance = env.createInstance
	local F = {}
	local OMEGA, STAGGER, LEAD = 11.5, 0.042, 0.2
	local RING, RADIUS, GHOST = 8, 3, 0.14
	local WHEEL = 46
	local function approach(cur, goal, rate, dt)
		local v = cur + (goal - cur) * (1 - math.exp(-rate * dt))
		if math.abs(goal - v) < 0.002 then return goal end
		return v
	end
	local function looks(d, browse)
		if d == 0 then return 1, 0 end
		if browse then return 0.5, 0 end
		if d > 0 then return math.max(0.24, 0.42 - 0.06 * (d - 1)), math.min(1, 0.3 + 0.24 * (d - 1)) end
		return 0.22, 1
	end
	function F.new(host, o)
		local fl = {lines = {}, cur = -1, manual = 0, followAt = 0, snap = true, last = 0}
		pcall(function() host.ClipsDescendants = true end)
		local size = o.size or 19
		local function toneOf(parent)
			if not o.tint then return nil end
			return createInstance("UIGradient", { Parent = parent, Name = "Tone", Color = fl.seq or o.tint() or ColorSequence.new(o.color) })
		end
		local function ghostsOf(l)
			if l.ghosts then return l.ghosts end
			local g = {}
			for k = 1, RING do
				g[k] = createInstance("TextLabel", {
					Parent = l.btn,
					Name = "Blur",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Font = o.font,
					TextSize = size,
					TextColor3 = o.color,
					TextTransparency = 1,
					TextWrapped = true,
					TextXAlignment = o.align,
					TextYAlignment = Enum.TextYAlignment.Top,
					Text = l.src,
					Size = UDim2.fromScale(1, 1),
					ZIndex = o.z,
				})
				toneOf(g[k])
			end
			l.ghosts = g
			return g
		end
		local function escape(text)
			return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
		end
		local function wordsOf(text)
			local out = {}
			for lead, word in text:gmatch("(%s*)(%S+)") do out[#out + 1] = {lead, escape(word)} end
			return out
		end
		local function markup(words, values)
			local parts = table.create(#words)
			for i, w in words do
				parts[i] = w[1] .. '<font transparency="' .. values[i] .. '">' .. w[2] .. "</font>"
			end
			return table.concat(parts)
		end
		local function plain(l)
			l.rv, l.mk, l.gk, l.gr, l.gOn = nil, nil, nil, nil, false
			l.btn.RichText = false
			l.btn.Text = l.src
			for _, lab in l.ghosts or {} do
				lab.RichText = false
				lab.Text = l.src
				lab.TextTransparency = 1
				lab.Visible = false
			end
		end
		local function begin(l, k)
			l.words = l.words or wordsOf(l.src)
			local n = #l.words
			if n == 0 then return end
			local nextLine = fl.lines[k + 1]
			local span = (nextLine and nextLine.t and l.t) and (nextLine.t - l.t) or 4
			l.rs = n > 1 and math.clamp((span * 0.6 - 0.7) / (n - 1), 0.03, 0.2) or 0
			l.ra, l.rb = math.clamp(l.a, 0, 1), math.max(l.b, 0.4)
			l.rv = os.clock()
		end
		local function reveal(l, now, eg)
			local words = l.words
			local n = #words
			local main, soft = table.create(n), table.create(n)
			local finished = true
			for i = 1, n do
				local p = math.clamp((now - l.rv - (i - 1) * l.rs) / 0.7, 0, 1)
				if p < 1 then finished = false end
				local a = l.ra + (1 - l.ra) * p
				local b = l.rb * (1 - p)
				main[i] = string.format("%.2f", 1 - eg * a * (1 - 0.92 * b))
				soft[i] = string.format("%.2f", 1 - eg * a * b * GHOST)
			end
			if finished then
				l.a, l.b = 1, 0
				plain(l)
				return
			end
			if l.btn.TextTransparency ~= 0 then l.btn.TextTransparency = 0 end
			if not l.btn.RichText then l.btn.RichText = true end
			local mk = markup(words, main)
			if mk ~= l.mk then
				l.mk = mk
				l.btn.Text = mk
			end
			local r = math.floor(RADIUS * (size / 19) * 4 + 0.5) / 4
			local gk = markup(words, soft)
			if gk ~= l.gk or l.gr ~= r then
				l.gk, l.gr, l.gOn = gk, r, true
				for k, lab in ghostsOf(l) do
					local ang = (k - 1) / RING * math.pi * 2
					lab.Position = UDim2.fromOffset(math.cos(ang) * r, math.sin(ang) * r)
					lab.RichText = true
					lab.TextTransparency = 0
					lab.Text = gk
					if not lab.Visible then lab.Visible = true end
				end
			end
		end
		local function retone(seq)
			fl.seq = seq
			for _, l in fl.lines do
				if l.grad then l.grad.Color = seq end
				for _, lab in l.ghosts or {} do
					local t = lab:FindFirstChild("Tone")
					if t then t.Color = seq end
				end
			end
		end
		local function scale()
			local sc = o.scale and o.scale() or 1
			return (sc and sc > 0) and sc or 1
		end
		function fl.nudge(dy)
			fl.manual += dy
			fl.followAt = os.clock() + 3
		end
		local lastWheel
		local function onWheel(input)
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseWheel then
				if input == lastWheel then return end
				lastWheel = input
				fl.nudge(input.Position.Z * WHEEL)
			elseif t == Enum.UserInputType.Touch and fl.touch == input then
				fl.nudge(input.Delta.Y / scale())
			end
		end
		local function onBegan(input)
			if input.UserInputType == Enum.UserInputType.Touch then fl.touch = input end
		end
		local function onEnded(input)
			if input == fl.touch then fl.touch = nil end
		end
		local scrolls = o.scroll ~= false
		if scrolls then
			host.InputChanged:Connect(onWheel)
			host.InputBegan:Connect(onBegan)
			host.InputEnded:Connect(onEnded)
		end
		function fl.count() return #fl.lines end
		function fl.set(data)
			for _, l in fl.lines do l.btn:Destroy() end
			fl.lines, fl.data, fl.cur, fl.snap, fl.manual, fl.followAt, fl.off = {}, nil, -1, true, 0, 0, 0
			if not (data and #data.lines > 0) then return end
			fl.data, fl.plain = data, data.synced ~= true
			fl.chars = 0
			local brk = false
			for _, line in data.lines do
				if fl.plain and line.text == "" then
					brk = #fl.lines > 0
					continue
				end
				local btn = createInstance(o.labels and "TextLabel" or "TextButton", {
					Parent = host,
					Name = "Line",
					Text = line.text ~= "" and line.text or "...",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Font = o.font,
					TextSize = size,
					TextColor3 = o.color,
					TextTransparency = 1,
					TextWrapped = true,
					TextXAlignment = o.align,
					TextYAlignment = Enum.TextYAlignment.Top,
					Position = UDim2.new(0, o.pad or 0, o.anchor, 0),
					Size = UDim2.new(1, -2 * (o.pad or 0), 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = o.z,
				})
				if not o.labels then
					btn.AutoButtonColor = false
					btn.Activated:Connect(function()
						if not line.t then return end
						fl.manual, fl.followAt = 0, 0
						if o.onSeek then o.onSeek(line.t) end
					end)
				end
				if scrolls then
					btn.InputChanged:Connect(onWheel)
					btn.InputBegan:Connect(onBegan)
					btn.InputEnded:Connect(onEnded)
				end
				fl.lines[#fl.lines + 1] = {btn = btn, src = btn.Text, grad = toneOf(btn), t = line.t, brk = brk, c0 = fl.chars, x = 0, v = 0, gi = 0, a = 0, b = 0, h = 0, y = 0, shown = true}
				fl.chars += #line.text + 8
				brk = false
			end
		end
		local function edge(y, h, hostH)
			local c, zone = y + h / 2, math.max(1, hostH * 0.16)
			local high = math.max(1, hostH * (o.fadeTop or 0.16))
			local e = math.clamp(math.min(c / high, (hostH - c) / zone), 0, 1)
			return o.fadeTop and e * e * (3 - 2 * e) or e
		end
		local function plainStep(dt, pos, len, total, sc, snapping)
			local hostH = host.AbsoluteSize.Y / sc
			local top = hostH * 0.12
			local room = math.max(0, total + top * 2 - hostH)
			local goal
			if scrolls then
				fl.manual = math.clamp(fl.manual, -room, 0)
				goal = fl.manual
			else
				local k = (len and len > 0) and math.clamp((pos or 0) / len, 0, 1) or 0
				local want, est = k * (fl.chars or 0), fl.lines[1]
				for _, l in fl.lines do
					if (l.c0 or 0) <= want then est = l else break end
				end
				goal = est and math.clamp(hostH * 0.3 - top - est.y, -room, 0) or 0
			end
			fl.off = snapping and goal or approach(fl.off, goal, 6, dt)
			for _, l in fl.lines do
				local p = top + l.y + fl.off
				local vis = p + l.h > 0 and p < hostH
				if vis ~= l.shown then
					l.shown = vis
					l.btn.Visible = vis
				end
				if vis then
					p = math.floor(p * 2 + 0.5) / 2
					if l.top ~= p then
						l.top = p
						l.btn.Position = UDim2.new(0, o.pad or 0, 0, p)
					end
					l.a = snapping and 0.88 or approach(l.a, 0.88, 16, dt)
					local t = 1 - l.a * edge(p, l.h, hostH)
					if l.btn.TextTransparency ~= t then l.btn.TextTransparency = t end
				end
			end
		end
		function fl.step(dt, pos, len)
			local lines = fl.lines
			if #lines == 0 then return end
			if o.tint then
				local seq = o.tint()
				if seq and seq ~= fl.seq then retone(seq) end
			end
			local sc = scale()
			local y = 0
			local lw = o.measure and math.floor(host.AbsoluteSize.X / sc + 0.5) - 2 * (o.pad or 0) or 0
			for _, l in lines do
				local h
				if lw > 0 then
					if l.mw ~= lw or l.mt ~= l.src then
						local ok, v = pcall(function()
							return game:GetService("TextService"):GetTextSize(l.src, size, o.font, Vector2.new(lw, 100000))
						end)
						l.mw, l.mt, l.mh = lw, l.src, (ok and v and v.Y > 0) and math.ceil(v.Y) or nil
					end
					h = l.mh or l.btn.AbsoluteSize.Y / sc
				else
					h = l.btn.AbsoluteSize.Y / sc
				end
				if h > 0 then l.h = h end
				if l.h <= 0 then return end
				if l.brk then y += o.gap or 12 end
				l.y = y
				y += l.h + (o.gap or 12)
			end
			local now = os.clock()
			if now - fl.last > 0.5 then fl.snap = true end
			fl.last = now
			if fl.plain then
				local snapping = fl.snap
				fl.snap = false
				plainStep(dt, pos, len, y - (o.gap or 12), sc, snapping)
				return
			end
			local lyr = _G._nv_lyrics
			local at = lyr and lyr.index(fl.data.lines, (pos or 0) + LEAD) or 0
			local function targetOf(k)
				if k >= 1 then return lines[k].y end
				return -(lines[1].h + (o.gap or 12))
			end
			if at ~= fl.cur or fl.snap then
				local prev = lines[fl.cur]
				if prev and prev.rv then
					prev.a, prev.b = 1, 0
					plain(prev)
				end
				fl.cur = at
				for i, l in lines do
					if fl.snap then
						l.gi, l.pi = at, nil
						l.x, l.v = targetOf(at), 0
					else
						l.pi, l.pAt = at, now + math.clamp(i - at + 1, 0, 8) * STAGGER
					end
				end
				if o.reveal ~= false and not fl.snap and lines[at] then begin(lines[at], at) end
			end
			local snapping = fl.snap
			fl.snap = false
			local browse = now < fl.followAt
			if not browse and fl.manual ~= 0 then
				fl.manual = approach(fl.manual, 0, 7, dt)
				if math.abs(fl.manual) < 0.5 then fl.manual = 0 end
			end
			local T = targetOf(at)
			fl.manual = math.clamp(fl.manual, T - lines[#lines].y, T - targetOf(0))
			local hostH = host.AbsoluteSize.Y / sc
			local anchorY = hostH * o.anchor
			local ex = math.exp(-OMEGA * dt)
			for i, l in lines do
				if l.pi and now >= l.pAt then l.gi, l.pi = l.pi, nil end
				local e = l.x - targetOf(l.gi)
				local tmp = (l.v + OMEGA * e) * dt
				l.x = targetOf(l.gi) + (e + tmp) * ex
				l.v = (l.v - OMEGA * tmp) * ex
				if math.abs(l.x - targetOf(l.gi)) < 0.05 and math.abs(l.v) < 0.05 then l.x, l.v = targetOf(l.gi), 0 end
				local A, B = looks(i - at, browse or fl.manual ~= 0)
				l.b = snapping and B or approach(l.b, B, 16, dt)
				l.a = approach(l.a, A, A > l.a and 22 or 16, dt)
				local top = l.y - l.x + fl.manual
				local vis = anchorY + top + l.h > 0 and anchorY + top < hostH
				if vis ~= l.shown then
					l.shown = vis
					l.btn.Visible = vis
				end
				if vis then
					local p = math.floor(top * 2 + 0.5) / 2
					if l.top ~= p then
						l.top = p
						l.btn.Position = UDim2.new(0, o.pad or 0, o.anchor, p)
					end
					if l.rv and (browse or fl.manual ~= 0) then plain(l) end
					local eg = edge(anchorY + top, l.h, hostH)
					local ea = l.a * eg
					if l.rv then
						reveal(l, now, eg)
					else
						local mainT = 1 - ea * (1 - 0.92 * l.b)
						if l.btn.TextTransparency ~= mainT then l.btn.TextTransparency = mainT end
					end
					if l.grad and o.sweep then
						local sw = i == at and math.floor(math.sin(now * 0.9 + i) * 40 + 0.5) / 200 or 0
						if l.sw ~= sw then
							l.sw = sw
							l.grad.Offset = Vector2.new(sw, 0)
						end
					end
					local blur = l.b > 0.02 and ea > 0.01
					if l.rv then
						l.gt = nil
					elseif blur then
						local g = ghostsOf(l)
						local r = math.floor(RADIUS * (size / 19) * l.b * 4 + 0.5) / 4
						local gt = 1 - ea * l.b * GHOST
						if l.gr ~= r or l.gt ~= gt or not l.gOn then
							l.gr, l.gt, l.gOn = r, gt, true
							for k, lab in g do
								local ang = (k - 1) / RING * math.pi * 2
								lab.Position = UDim2.fromOffset(math.cos(ang) * r, math.sin(ang) * r)
								lab.TextTransparency = gt
								if not lab.Visible then lab.Visible = true end
							end
						end
					elseif l.gOn then
						l.gOn = false
						for _, lab in l.ghosts do lab.Visible = false end
					end
				end
			end
		end
		function fl.destroy()
			fl.set(nil)
		end
		return fl
	end
	_G._nv_lyricFlow = F
end
