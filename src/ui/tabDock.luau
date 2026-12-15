return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
local tween = env.tween
local uis = env.userInputService
	local D = {list = {}, by = setmetatable({}, {__mode = "k"}), back = setmetatable({}, {__mode = "k"})}
	_G._nv_tabDock = D
	local textService = game:GetService("TextService")
	local TAB_H, GAP, LIP, CHIP = 40, 8, 24, 30
	local CORNERS = {br = {x = 1, y = 1}, bl = {x = 0, y = 1}, tr = {x = 1, y = 0}, tl = {x = 0, y = 0}}
	local LIFT, DRAG_W, DRAG_Z, UNTEAR = 7, 28, 0.8, 170
	local REST_ORDER, DRAG_ORDER = 50, 70
	local guiService = game:GetService("GuiService")
	local runService = game:GetService("RunService")
	local ICONS = {
		superfly = "speed", esp = "esp", gamepass = "verified", spotify = "note", raknet = "server",
		invisible = "eyeoff", ["ass-eat"] = "personheart", ["ass-eat 2"] = "personheart", zip = "flash",
		fakelag = "clock", timestop = "snowflake", player = "person", serverhop = "hop", rewind = "rewind",
		["ugc emotes"] = "laugh", friends = "people", aimbot = "target", radar = "compass", reanimation = "walk", reanimate = "walk",
		["animation bundles"] = "library", ["vc bypasser"] = "mic", ["touch fling"] = "move", automate = "rotate",
		infjump = "arrowup", stationarywalk = "walk", chatedit = "edit", infbaseplate = "leaf", shaders = "brush",
		["friend groups"] = "people", vcbooster = "speaker", plugins = "puzzle",
	}
	local BODY = Color3.fromRGB(7, 7, 9)
	local CAPSULE = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35))
	local RIM = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.4, 0.96), NumberSequenceKeypoint.new(1, 0.97)})
	local GLASS = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.62, 0.95), NumberSequenceKeypoint.new(0.74, 0.88), NumberSequenceKeypoint.new(0.86, 0.85), NumberSequenceKeypoint.new(1, 0.84)})
	local DARK = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.14, 1), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(0.42, 0.6), NumberSequenceKeypoint.new(0.54, 0.66), NumberSequenceKeypoint.new(0.68, 0.86), NumberSequenceKeypoint.new(0.8, 1), NumberSequenceKeypoint.new(1, 1)})
	local BACK = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.48, 0), NumberSequenceKeypoint.new(0.56, 0.08), NumberSequenceKeypoint.new(0.64, 0.22), NumberSequenceKeypoint.new(0.72, 0.36), NumberSequenceKeypoint.new(0.8, 0.42), NumberSequenceKeypoint.new(1, 0.42)})
	local EDGE = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.55, 0.86), NumberSequenceKeypoint.new(0.82, 0.66), NumberSequenceKeypoint.new(1, 0.6)})
	local QUICK = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local SLIDE = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local MORPH = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local GROW = TweenInfo.new(0.44, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local FADE = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local SURFACE = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28))
	local ghosts = setmetatable({}, {__mode = "k"})
	local SNAP = TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local gui, loose, zoom
	local stacks, zooms = {}, {}
	local grab
	D.spots = setmetatable({}, {__mode = "k"})

	local function viewport()
		if gui then
			local size = gui.AbsoluteSize
			if size.X >= 1 and size.Y >= 1 then return size end
		end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize
		if not vp or vp.X < 1 or vp.Y < 1 then return Vector2.new(1280, 720) end
		return vp
	end
	local function bottom()
		return (uis.TouchEnabled and not uis.KeyboardEnabled) and 190 or 24
	end
	local function hs()
		local s = tonumber(_G._getScale and _G._getScale()) or 1
		return s > 0 and s or 1
	end
	local function inset()
		local ok, v = pcall(function() return guiService:GetGuiInset() end)
		return (ok and typeof(v) == "Vector2") and v or Vector2.zero
	end
	local function top()
		return inset().Y + 8
	end
	local function stackPos(c)
		local d = CORNERS[c]
		return UDim2.new(d.x, 0, d.y, d.y == 1 and -bottom() or top())
	end

	local function build()
		if gui then
			zoom.Scale = hs()
			for c, z in zooms do
				z.Scale = hs()
				stacks[c].Position = stackPos(c)
			end
			return
		end
		gui = createInstance("ScreenGui", { Name = "NV_TabDock", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = REST_ORDER })
		if _G._nv_stealthParent then _G._nv_stealthParent(gui) end
		for c, d in CORNERS do
			stacks[c] = createInstance("Frame", { Parent = gui, Name = "Stack_" .. c, BackgroundTransparency = 1, AnchorPoint = Vector2.new(d.x, d.y), Position = stackPos(c), Size = UDim2.fromOffset(0, 0) })
			zooms[c] = createInstance("UIScale", { Parent = stacks[c], Scale = hs() })
		end
		loose = createInstance("Frame", { Parent = gui, Name = "Loose", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), ZIndex = 5 })
		zoom = createInstance("UIScale", { Parent = loose, Scale = hs() })
	end

	local function teardown()
		if #D.list > 0 or next(ghosts) or not gui or grab then return end
		gui:Destroy()
		gui, loose, zoom = nil, nil, nil
		table.clear(stacks)
		table.clear(zooms)
	end

	local function slotOf(t)
		local n = 0
		for _, v in D.list do
			if v.corner == t.corner and not v.dragging then
				n += 1
				if v == t then return n end
			end
		end
		return nil
	end
	local function slotY(t, i)
		local d = (i - 1) * (TAB_H + GAP)
		return CORNERS[t.corner].y == 1 and -d or d
	end
	local function indexOf(t)
		for i, v in D.list do
			if v == t then return i end
		end
		return nil
	end
	local function tabRect(t, i)
		local vp, s, d = viewport(), zoom and zoom.Scale or 1, CORNERS[t.corner]
		local w, h = (t.width + LIP) * s, TAB_H * s
		local reach = ((i or slotOf(t) or 1) - 1) * (TAB_H + GAP) * s
		local x = d.x == 1 and vp.X + LIP * s - w / 2 or w / 2 - LIP * s
		local y = d.y == 1 and vp.Y - bottom() - reach - h / 2 or top() + reach + h / 2
		return x, y, w, h
	end
	local function dress(t, left, lip, info, torn)
		t.left = left
		local wide = t.width + lip + (torn and 18 or 0)
		local chipX = left and wide - 5 - CHIP or 5
		local textX = left and wide - 5 - CHIP - 11 - t.textW - 4 or 5 + CHIP + 11
		for _, g in t.grads do g.Rotation = left and 180 - t.slant or t.slant end
		local size, chip, text = UDim2.fromOffset(wide, TAB_H + (torn and 4 or 0)), UDim2.new(0, chipX, 0.5, 0), UDim2.fromOffset(textX, 0)
		if info then
			tween(t.btn, info, { Size = size })
			tween(t.chip, info, { Position = chip })
			tween(t.label, info, { Position = text })
		else
			t.btn.Size, t.chip.Position, t.label.Position = size, chip, text
		end
	end
	local function goalOf(t, out)
		local i = slotOf(t)
		if not i then return nil end
		return UDim2.fromOffset((CORNERS[t.corner].x == 1 and 1 or -1) * (LIP - (out or 0)), slotY(t, i))
	end
	local function place(t, out, info)
		if t.dragging or t.swipe then return end
		local goal = goalOf(t, out)
		if not goal then return end
		if info then tween(t.btn, info, { Position = goal }) else t.btn.Position = goal end
	end
	local function restack(skip)
		for _, t in D.list do
			if t ~= skip and not t.leaving and not t.dragging then place(t, t.hover and 6 or 0, SLIDE) end
		end
	end

	local function panelRect(pnl)
		local us = pnl:FindFirstChildOfClass("UIScale")
		local sc = us and us.Scale or 1
		if sc <= 0 then sc = 1 end
		local vp = viewport()
		local p, a = pnl.Position, pnl.AnchorPoint
		local w, h = pnl.Size.X.Offset * sc, pnl.Size.Y.Offset * sc
		local x = p.X.Offset + p.X.Scale * vp.X + (0.5 - a.X) * w
		local y = p.Y.Offset + p.Y.Scale * vp.Y + (0.5 - a.Y) * h
		local c = pnl:FindFirstChildOfClass("UICorner")
		return x, y, w, h, (c and c.CornerRadius.Offset or 20) * sc
	end

	local function slab(x, y, w, h, r)
		build()
		local f = createInstance("Frame", {
			Parent = gui,
			Name = "Morph",
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, h),
			ZIndex = 10,
		})
		f:SetAttribute("NvNoTone", true)
		createInstance("UIGradient", { Parent = f, Rotation = 90, Color = SURFACE })
		local corner = createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, r) })
		local edge = createInstance("UIStroke", { Parent = f, Color = Color3.new(1, 1, 1), Transparency = 0.88, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		return { f = f, corner = corner, edge = edge }
	end

	local function vanish(g, pnl)
		tween(g.f, FADE, { BackgroundTransparency = 1 })
		tween(g.edge, FADE, { Transparency = 1 })
		task.delay(0.2, function()
			if g.f.Parent then g.f:Destroy() end
			if ghosts[pnl] == g then ghosts[pnl] = nil end
			teardown()
		end)
	end

	local function accent(v)
		local ok, c = pcall(function() return _G._nv_switchAccent() end)
		if not (ok and typeof(c) == "Color3") then return nil end
		local h, s = c:ToHSV()
		if s < 0.12 then return nil end
		return Color3.fromHSV(h, math.min(s, 0.8), v)
	end
	local function tint(t)
		local c = accent(0.7)
		t.tint.BackgroundColor3 = c or BODY
		t.tint.BackgroundTransparency = c and 0 or 1
	end
	local function paint(t, lit)
		tint(t)
		tween(t.chip, QUICK, { BackgroundTransparency = lit and 0 or 0.45 })
		tween(t.rim, QUICK, { Transparency = lit and 0 or 1 })
		tween(t.glass, QUICK, { BackgroundTransparency = lit and 0 or 0.25 })
	end

	local function unhook(t)
		for _, c in t.conns do pcall(function() c:Disconnect() end) end
		table.clear(t.conns)
	end

	local function leave(t)
		t.leaving = true
		unhook(t)
		local i = indexOf(t)
		if i then table.remove(D.list, i) end
		if D.by[t.pnl] == t then D.by[t.pnl] = nil end
		local away = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if grab and grab.t == t then D.dropGrab(true) end
		if loose and t.btn.Parent == loose then
			local half = t.width / 2 + 24
			local x = t.left and -half or viewport().X / zoom.Scale + half
			tween(t.btn, away, { Position = UDim2.fromOffset(x, t.btn.Position.Y.Offset), Rotation = 0 })
		else
			local side = CORNERS[t.corner].x == 1 and 1 or -1
			tween(t.btn, away, { Position = UDim2.fromOffset(side * (LIP + t.width + 24), t.btn.Position.Y.Offset) })
		end
		restack(t)
		task.delay(0.32, function()
			if t.btn.Parent then t.btn:Destroy() end
			teardown()
		end)
	end

	local function settle(pnl)
		local g = ghosts[pnl]
		D.back[pnl] = nil
		if not g then return end
		ghosts[pnl] = nil
		if g.f.Parent then g.f:Destroy() end
		if pnl.Visible and _G._nv_frameFade then _G._nv_frameFade(pnl, 0) end
	end

	local function cornerFor(name)
		local saved = type(_nvL.tabDockCorners) == "table" and _nvL.tabDockCorners[string.lower(name)]
		return CORNERS[saved] and saved or "br"
	end
	local function rememberCorner(t)
		if type(_nvL.tabDockCorners) ~= "table" then _nvL.tabDockCorners = {} end
		_nvL.tabDockCorners[string.lower(t.name)] = t.corner
		if _G._nv_saveSettings then pcall(_G._nv_saveSettings) end
	end

	local function makeTab(pnl, title)
		local name = tostring(title or pnl.Name)
		local textW = textService:GetTextSize(name, 14, Enum.Font.GothamBold, Vector2.new(400, TAB_H)).X
		local width = 5 + CHIP + 11 + textW + 20
		local corner = cornerFor(name)
		local spot = CORNERS[corner]
		local btn = createInstance("TextButton", {
			Parent = stacks[corner],
			Name = name,
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = BODY,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(spot.x, spot.y),
			Size = UDim2.fromOffset(width + LIP, TAB_H),
			Position = UDim2.fromOffset((spot.x == 1 and 1 or -1) * (LIP + width + 24), 0),
			ZIndex = 2,
		})
		createInstance("UICorner", { Parent = btn, CornerRadius = UDim.new(0, TAB_H / 2) })
		local slant = math.deg(math.atan(math.tan(math.rad(32)) * TAB_H / (width + LIP)))
		local grads = {createInstance("UIGradient", { Parent = btn, Rotation = slant, Transparency = BACK })}
		local stroke = createInstance("UIStroke", { Parent = btn, Color = Color3.new(1, 1, 1), Transparency = 0, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		grads[2] = createInstance("UIGradient", { Parent = stroke, Rotation = slant, Transparency = EDGE })
		pcall(function()
			createInstance("UIShadow", { Parent = btn, Name = "Shade", Color = Color3.new(0, 0, 0), BlurRadius = UDim.new(0, 14), Offset = UDim2.fromOffset(0, 3), Transparency = 0.55, ZIndex = -1 })
		end)
		local layers = {}
		for i, spec in { { "Tint", BODY, 1, DARK }, { "Glass", Color3.new(1, 1, 1), 0.25, GLASS } } do
			local f = createInstance("Frame", {
				Parent = btn,
				Name = spec[1],
				BackgroundColor3 = spec[2],
				BackgroundTransparency = spec[3],
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1 + i,
			})
			f:SetAttribute("NvNoTone", true)
			createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, TAB_H / 2) })
			grads[#grads + 1] = createInstance("UIGradient", { Parent = f, Rotation = slant, Transparency = spec[4] })
			layers[i] = f
		end
		local chip = createInstance("Frame", {
			Parent = btn,
			Name = "Chip",
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 5, 0.5, 0),
			Size = UDim2.fromOffset(CHIP, CHIP),
			ZIndex = 4,
		})
		createInstance("UICorner", { Parent = chip, CornerRadius = UDim.new(1, 0) })
		local shade = createInstance("UIGradient", { Parent = chip, Rotation = 90, Color = CAPSULE })
		local rim = createInstance("UIStroke", { Parent = chip, Color = Color3.new(1, 1, 1), Transparency = 1, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
		createInstance("UIGradient", { Parent = rim, Rotation = 90, Transparency = RIM })
		if _G._nv_tone then _G._nv_tone(shade, rim) end
		local glyph = createInstance("ImageLabel", {
			Parent = chip,
			Name = "Glyph",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(16, 16),
			ImageColor3 = Color3.new(1, 1, 1),
			ZIndex = 5,
		})
		local icon = pnl:GetAttribute("_nvIcon")
		if type(icon) ~= "string" then icon = ICONS[name:lower()] or "apps" end
		if _G._nv_lazyFluent then _G._nv_lazyFluent(glyph, icon) end
		local label = createInstance("TextLabel", {
			Parent = btn,
			Name = "Label",
			BackgroundTransparency = 1,
			Text = name,
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(5 + CHIP + 11, 0),
			Size = UDim2.new(0, textW + 4, 1, 0),
			ZIndex = 4,
		})
		local t = { pnl = pnl, name = name, corner = corner, btn = btn, chip = chip, glyph = glyph, label = label, rim = rim, tint = layers[1], glass = layers[2], width = width, textW = textW, slant = slant, grads = grads, shade = btn:FindFirstChild("Shade"), conns = {} }
		tint(t)
		dress(t, spot.x == 0, LIP)
		return t
	end

	function D.spotRect(pnl, at, scale)
		local us = pnl:FindFirstChildOfClass("UIScale")
		local s = tonumber(scale) or (us and us.Scale) or 1
		if s <= 0 then s = 1 end
		local vp = viewport()
		local w, h = pnl.Size.X.Offset * s, pnl.Size.Y.Offset * s
		local pad = (tonumber(pnl:GetAttribute("_nvDragPadBottom")) or 0) * s
		local minX, maxX = w / 2 + 8, vp.X - w / 2 - 8
		local minY, maxY = math.max(8, inset().Y) + h / 2, vp.Y - 8 - pad - h / 2
		local cx = minX > maxX and vp.X / 2 or math.clamp(at.X, minX, maxX)
		local cy = minY > maxY and minY or math.clamp(at.Y, minY, maxY)
		return cx, cy, w, h
	end
	function D.applySpot(pnl, scale)
		local at = D.spots[pnl]
		if not at then return end
		local cx, cy, w, h = D.spotRect(pnl, at, scale)
		local a = pnl.AnchorPoint
		pnl.Position = UDim2.fromOffset(math.floor(cx + (a.X - 0.5) * w + 0.5), math.floor(cy + (a.Y - 0.5) * h + 0.5))
	end
	local function pointerOf(g)
		local originX = gui and gui.AbsolutePosition.X or 0
		if g.touch then
			local i = inset()
			return Vector2.new(g.touch.Position.X + i.X - originX, g.touch.Position.Y + i.Y)
		end
		local m = uis:GetMouseLocation()
		return Vector2.new(m.X - originX, m.Y)
	end
	local function nearestCorner(p)
		local vp = viewport()
		return (p.Y < vp.Y / 2 and "t" or "b") .. (p.X < vp.X / 2 and "l" or "r")
	end
	local function hint(z)
		local f = createInstance("Frame", {
			Parent = gui,
			Name = "DropHint",
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Visible = false,
			ZIndex = z,
		})
		f:SetAttribute("NvNoTone", true)
		local corner = createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, TAB_H / 2) })
		local rim = createInstance("UIStroke", { Parent = f, Color = Color3.new(1, 1, 1), Transparency = 1, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		return { f = f, corner = corner, rim = rim, a = 0 }
	end
	local function hintStep(h, want, dt)
		h.a += ((want and 1 or 0) - h.a) * (1 - math.exp(-dt * 16))
		local on = h.a > 0.01
		if h.f.Visible ~= on then h.f.Visible = on end
		if on then
			h.f.BackgroundTransparency = 1 - 0.07 * h.a
			h.rim.Transparency = 1 - 0.34 * h.a
		end
	end
	local function lift(g)
		local t = g.t
		local x, y, w, h = tabRect(t)
		local s = zoom.Scale
		local side = CORNERS[t.corner].x == 1 and 1 or -1
		g.live, t.dragging, t.hover = true, true, false
		g.x, g.y, g.vx, g.vy = x - side * LIP * s / 2, y, 0, 0
		g.off = Vector2.new(g.x, g.y) - g.start
		g.w, g.h = (w - LIP * s), h
		t.btn.Parent = loose
		t.btn.AnchorPoint = Vector2.new(0.5, 0.5)
		t.btn.Position = UDim2.fromOffset(g.x / s, g.y / s)
		dress(t, t.left, 0, QUICK)
		paint(t, true)
		gui.DisplayOrder = DRAG_ORDER
		g.slot, g.frame = hint(1), hint(1)
		if t.shade then
			pcall(function()
				t.shade.Transparency = 0.32
				t.shade.Offset = UDim2.fromOffset(0, LIFT)
			end)
		end
		if _G._nv_haptic then _G._nv_haptic("tick") end
		restack(t)
	end
	local function tear(g, on)
		if g.torn == on then return end
		g.torn = on
		local t = g.t
		dress(t, t.left, 0, QUICK, on)
		if _G._nv_haptic then _G._nv_haptic(on and "success" or "tap") end
	end
	local function closeGrab(g)
		if g.stepConn then g.stepConn:Disconnect() end
		if g.endConn then g.endConn:Disconnect() end
		if g.focusConn then g.focusConn:Disconnect() end
		for _, h in { g.slot, g.frame } do
			if h and h.f.Parent then h.f:Destroy() end
		end
		grab = nil
	end
	local function settleCorner(g, c)
		local t = g.t
		local d = CORNERS[c]
		local s = zooms[c].Scale
		local vp = viewport()
		local ax = g.x + (d.x - 0.5) * g.w
		local ay = g.y + (d.y - 0.5) * g.h
		local sx, sy = d.x == 1 and vp.X or 0, d.y == 1 and vp.Y - bottom() or top()
		t.corner = c
		t.dragging = false
		t.btn.Parent = stacks[c]
		t.btn.AnchorPoint = Vector2.new(d.x, d.y)
		t.btn.Position = UDim2.fromOffset((ax - sx) / s, (ay - sy) / s)
		tween(t.btn, SNAP, { Rotation = 0 })
		local i = indexOf(t)
		if i then
			table.remove(D.list, i)
			table.insert(D.list, 1, t)
		end
		dress(t, d.x == 0, LIP, SNAP)
		place(t, 0, SNAP)
		restack(t)
		paint(t, false)
		if t.shade then
			pcall(function()
				t.shade.Transparency = 0.55
				t.shade.Offset = UDim2.fromOffset(0, 3)
			end)
		end
		rememberCorner(t)
	end
	local function swipeStart(g, p)
		local t = g.t
		local vp, d = viewport(), CORNERS[t.corner]
		local dx, dy = p.X - g.start.X, p.Y - g.start.Y
		local toX = d.x == 1 and vp.X - g.start.X or g.start.X
		local toY = d.y == 1 and vp.Y - g.start.Y or g.start.Y
		local outX = d.x == 1 and dx or -dx
		local outY = d.y == 1 and dy or -dy
		local axis, reach
		if toX > 2 and outX >= math.min(8, toX * 0.5) and outX >= math.abs(dy) * 1.1 then
			axis, reach = "x", toX
		elseif slotOf(t) == 1 and toY > 2 and outY >= math.min(8, toY * 0.5) and outY >= math.abs(dx) * 1.1 then
			axis, reach = "y", toY
		end
		if not axis then return false end
		g.axis, g.need, g.swipeK = axis, math.max(6, reach * 0.85), 0
		t.swipe, t.hover = true, false
		g.base = goalOf(t, 0) or t.btn.Position
		return true
	end
	local function swipeEnd(g)
		local t = g.t
		t.swipe = nil
		if not t.leaving then
			t.tint.BackgroundTransparency = 1
			tint(t)
		end
	end
	local function swipeStep(g, p, dt)
		local t = g.t
		local d = CORNERS[t.corner]
		local dx, dy = p.X - g.start.X, p.Y - g.start.Y
		local out = g.axis == "x" and (d.x == 1 and dx or -dx) or (d.y == 1 and dy or -dy)
		local side = g.axis == "x" and dy or dx
		if out < -8 or math.abs(side) > 64 then
			swipeEnd(g)
			g.axis, g.armed = nil, false
			lift(g)
			return false
		end
		local k = math.max(0, out) / g.need
		local armed = k >= 1
		if armed ~= (g.armed or false) then
			g.armed = armed
			if _G._nv_haptic then _G._nv_haptic(armed and "success" or "tap") end
			if armed then
				t.tint.BackgroundColor3 = Color3.fromRGB(150, 44, 52)
				t.tint.BackgroundTransparency = 0
			else
				tint(t)
			end
		end
		g.swipeK += (math.min(k, 1) - g.swipeK) * (1 - math.exp(-dt * 26))
		local s = zooms[t.corner].Scale
		local far
		if g.axis == "x" then
			far = (d.x == 1 and 1 or -1) * (t.width + 10)
			t.btn.Position = g.base + UDim2.fromOffset(far * g.swipeK * 0.86, 0)
		else
			far = (d.y == 1 and 1 or -1) * ((d.y == 1 and bottom() or top()) / s + TAB_H + 8)
			t.btn.Position = g.base + UDim2.fromOffset(0, far * g.swipeK * 0.86)
		end
		return true
	end
	function D.dropGrab(cancel)
		local g = grab
		if not g then return end
		local t = g.t
		local p = pointerOf(g)
		closeGrab(g)
		if g.axis then
			t.skipClick = true
			task.delay(0.1, function() t.skipClick = false end)
			local armed = g.armed and not cancel
			swipeEnd(g)
			if armed then
				D.dismiss(t.pnl)
			elseif not t.leaving then
				place(t, 0, SNAP)
				paint(t, false)
			end
			return
		end
		if not g.live then return end
		t.skipClick = true
		task.delay(0.1, function() t.skipClick = false end)
		if gui then gui.DisplayOrder = REST_ORDER end
		if t.leaving then
			t.dragging = false
			return
		end
		if g.torn and not cancel then
			t.dragging = false
			D.release(t.pnl, p, g)
			return
		end
		settleCorner(g, cancel and t.corner or nearestCorner(p))
	end
	local function grabStep(dt)
		local g = grab
		if not g then return end
		local t = g.t
		local p = pointerOf(g)
		if g.axis then
			if swipeStep(g, p, dt) then return end
		elseif not g.live then
			if swipeStart(g, p) then
				swipeStep(g, p, dt)
				return
			end
			if (p - g.start).Magnitude >= 8 then lift(g) else return end
		end
		local now = os.clock()
		local list = g.samples
		list[#list + 1] = {at = now, p = p}
		while #list > 2 and now - list[1].at > 0.09 do table.remove(list, 1) end
		local span = now - list[1].at
		local speed = span > 0 and (p - list[1].p).Magnitude / span or 0
		local vp = viewport()
		local s = zoom.Scale
		if not g.torn and speed >= math.max(1300, vp.X * 0.8) and (p - g.start).Magnitude >= 36 then tear(g, true) end
		local c = nearestCorner(p)
		local d = CORNERS[c]
		if g.torn then
			local sx, sy = tabRect({ corner = c, width = t.width }, 1)
			local dist = math.min((p - Vector2.new(d.x * vp.X, d.y * vp.Y)).Magnitude, (p - Vector2.new(sx, sy)).Magnitude)
			if speed < 280 and dist < UNTEAR * s then
				g.calm = (g.calm or 0) + dt
				if g.calm > 0.22 then tear(g, false) end
			else
				g.calm = 0
			end
		end
		g.off *= math.exp(-dt * 10)
		local gx = math.clamp(p.X + g.off.X, g.w / 2, math.max(g.w / 2, vp.X - g.w / 2))
		local gy = math.clamp(p.Y + g.off.Y, g.h / 2, math.max(g.h / 2, vp.Y - g.h / 2))
		local n = math.clamp(math.ceil(dt * 240), 1, 16)
		local h = math.min(dt, 0.1) / n
		for _ = 1, n do
			g.vx += (-DRAG_W * DRAG_W * (g.x - gx) - 2 * DRAG_Z * DRAG_W * g.vx) * h
			g.vy += (-DRAG_W * DRAG_W * (g.y - gy) - 2 * DRAG_Z * DRAG_W * g.vy) * h
			g.x += g.vx * h
			g.y += g.vy * h
		end
		t.btn.Position = UDim2.fromOffset(g.x / s, g.y / s)
		t.btn.Rotation = math.clamp(g.vx * 0.0035, -6, 6)
		local left = p.X < vp.X / 2
		if left ~= t.left then dress(t, left, 0, QUICK, g.torn) end
		local showSlot = not g.torn
		if showSlot then
			local pretend = { corner = c, width = t.width }
			local x, y, w, th = tabRect(pretend, 1)
			g.slot.f.Size = UDim2.fromOffset(w - LIP * s, th)
			g.slot.f.Position = UDim2.fromOffset(x - (d.x == 1 and 1 or -1) * LIP * s / 2 + (d.x == 1 and -1 or 1) * 10 * s, y)
		end
		hintStep(g.slot, showSlot, dt)
		if g.torn then
			local cx, cy, w, ph = D.spotRect(t.pnl, p)
			g.frame.f.Size = UDim2.fromOffset(w, ph)
			g.frame.f.Position = UDim2.fromOffset(cx, cy)
			local pc = t.pnl:FindFirstChildOfClass("UICorner")
			g.frame.corner.CornerRadius = UDim.new(0, pc and pc.CornerRadius.Offset or 20)
		end
		hintStep(g.frame, g.torn == true, dt)
	end
	local function press(t, input)
		if grab or not t.ready or t.leaving then return end
		local kind = input.UserInputType
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
		local g = { t = t, touch = kind == Enum.UserInputType.Touch and input or nil, samples = {} }
		g.start = pointerOf(g)
		grab = g
		t.skipClick = false
		g.stepConn = runService.RenderStepped:Connect(function(dt)
			local ok, err = pcall(grabStep, dt)
			if not ok then
				warn("Yunk dock: " .. tostring(err))
				D.dropGrab(true)
			end
		end)
		g.endConn = uis.InputEnded:Connect(function(ended)
			if ended == g.touch or (not g.touch and ended.UserInputType == Enum.UserInputType.MouseButton1) then D.dropGrab() end
		end)
		g.focusConn = uis.WindowFocusReleased:Connect(function() D.dropGrab(true) end)
	end

	local function wire(t)
		local btn = t.btn
		t.conns[#t.conns + 1] = btn.MouseEnter:Connect(function()
			if t.leaving or t.dragging or t.swipe then return end
			t.hover = true
			place(t, 6, QUICK)
			paint(t, true)
		end)
		t.conns[#t.conns + 1] = btn.MouseLeave:Connect(function()
			if t.leaving or t.dragging or t.swipe then return end
			t.hover = false
			place(t, 0, QUICK)
			paint(t, false)
		end)
		t.conns[#t.conns + 1] = btn.InputBegan:Connect(function(input)
			press(t, input)
		end)
		t.conns[#t.conns + 1] = btn.Activated:Connect(function()
			if t.skipClick or t.dragging or t.swipe then return end
			D.release(t.pnl)
		end)
		t.conns[#t.conns + 1] = btn.MouseButton2Click:Connect(function()
			D.dismiss(t.pnl)
		end)
	end

	local function watch(t)
		local pnl = t.pnl
		t.conns[#t.conns + 1] = pnl:GetPropertyChangedSignal("Visible"):Connect(function()
			if pnl.Visible and D.by[pnl] == t and not t.returning then
				D.back[pnl] = nil
				leave(t)
			end
		end)
		t.conns[#t.conns + 1] = pnl.AncestryChanged:Connect(function(_, parent)
			if not parent and D.by[pnl] == t then leave(t) end
		end)
	end

	function D.enabled()
		return _nvL.tabDocking ~= false
	end

	function D.park(pnl, onClose)
		if not D.enabled() or not (pnl and pnl.Parent and pnl.Visible) then return false end
		if pnl:GetAttribute("_nvNoDock") then return false end
		if D.by[pnl] then return true end
		settle(pnl)
		build()
		local title = (_G._nv_windows and _G._nv_windows.titleOf(pnl)) or pnl.Name
		local t = makeTab(pnl, title)
		t.onClose = onClose
		table.insert(D.list, 1, t)
		D.by[pnl] = t
		for _, o in D.list do tint(o) end
		t.btn.Visible = false
		place(t, 0)
		restack(t)

		local x, y, w, h, r = panelRect(pnl)
		local g = slab(x, y, w, h, r)
		ghosts[pnl] = g
		local tx, ty, tw, th = tabRect(t, 1)
		tween(g.f, MORPH, { Position = UDim2.fromOffset(tx, ty), Size = UDim2.fromOffset(tw, th) })
		tween(g.corner, MORPH, { CornerRadius = UDim.new(0, th / 2) })
		local tok = (tonumber(pnl:GetAttribute("_nvCloseTok")) or 0) + 1
		pnl:SetAttribute("_nvCloseTok", tok)
		pnl:SetAttribute("_nvClosing", true)
		pnl:SetAttribute("NvFade", true)
		tween(pnl, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 1 })
		watch(t)
		task.delay(0.14, function()
			pnl:SetAttribute("_nvClosing", nil)
			if D.by[pnl] == t and pnl:GetAttribute("_nvCloseTok") == tok then pnl.Visible = false end
		end)
		task.delay(0.5, function()
			if ghosts[pnl] ~= g then return end
			if D.by[pnl] ~= t or t.leaving then
				vanish(g, pnl)
				return
			end
			t.btn.Visible = true
			vanish(g, pnl)
			t.ready = true
			wire(t)
		end)
		return true
	end

	function D.parkQuiet(pnl)
		if not D.enabled() or not (pnl and pnl.Parent) or pnl:GetAttribute("_nvNoDock") then return false end
		if D.by[pnl] then
			pnl.Visible = false
			return true
		end
		settle(pnl)
		build()
		local title = (_G._nv_windows and _G._nv_windows.titleOf(pnl)) or pnl.Name
		local t = makeTab(pnl, title)
		t.onClose = _G._nv_panelOnClose and _G._nv_panelOnClose[pnl]
		table.insert(D.list, 1, t)
		D.by[pnl] = t
		for _, o in D.list do tint(o) end
		pnl.Visible = false
		place(t, 0)
		restack(t)
		t.ready = true
		wire(t)
		watch(t)
		return true
	end

	function D.release(pnl, at, g)
		local t = D.by[pnl]
		if not (t and t.ready) or t.leaving then return end
		local x, y, w, h = tabRect(t)
		if g then x, y, w, h = g.x, g.y, g.w, g.h end
		t.returning, t.leaving = true, true
		unhook(t)
		local i = indexOf(t)
		if i then table.remove(D.list, i) end
		D.by[pnl] = nil
		local ghost = slab(x, y, w, h, h / 2)
		ghosts[pnl] = ghost
		t.btn:Destroy()
		restack()
		D.back[pnl] = ghost
		D.spots[pnl] = at
		if at then D.applySpot(pnl) end
		pnl:SetAttribute("_nvDockBack", true)
		pnl.Visible = true
		task.delay(0, function() D.spots[pnl] = nil end)
		task.delay(1.2, function()
			if ghosts[pnl] == ghost then
				D.back[pnl] = nil
				vanish(ghost, pnl)
			end
		end)
	end

	function D.arrive(pnl)
		local g = D.back[pnl]
		D.back[pnl] = nil
		if type(g) ~= "table" or not g.f.Parent then return false end
		pnl:SetAttribute("NvFade", true)
		if _G._nv_frameFade then _G._nv_frameFade(pnl, 1) end
		local x, y, w, h, r = panelRect(pnl)
		tween(g.f, GROW, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) })
		tween(g.corner, GROW, { CornerRadius = UDim.new(0, r) })
		local tok = pnl:GetAttribute("_nvCloseTok")
		task.delay(0.26, function()
			if pnl:GetAttribute("_nvCloseTok") == tok and pnl.Visible then
				tween(pnl, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 })
			end
		end)
		task.delay(0.46, function()
			if ghosts[pnl] == g then vanish(g, pnl) end
		end)
		return true
	end

	function D.dismiss(pnl)
		local t = D.by[pnl]
		if not t or t.leaving then return end
		leave(t)
		if t.onClose then pcall(t.onClose) end
		if pnl.Parent and not pnl.Visible and _G._nv_frameFade then _G._nv_frameFade(pnl, 0) end
	end

	function D.closeNow(pnl)
		local t = D.by[pnl]
		if not t or t.leaving then return end
		pnl:SetAttribute("_nvClosing", nil)
		pnl:SetAttribute("_nvCloseTok", (tonumber(pnl:GetAttribute("_nvCloseTok")) or 0) + 1)
		pnl.Visible = false
		if ghosts[pnl] then vanish(ghosts[pnl], pnl) end
		D.dismiss(pnl)
	end

	function D.armClose(pnl)
		local at = uis:GetMouseLocation()
		local conn
		conn = uis.InputBegan:Connect(function(input)
			local kind = input.UserInputType
			if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
			conn:Disconnect()
			if (uis:GetMouseLocation() - at).Magnitude <= 32 then D.closeNow(pnl) end
		end)
		task.delay(0.45, function()
			if conn.Connected then conn:Disconnect() end
		end)
	end

	function D.clear()
		for i = #D.list, 1, -1 do
			local t = D.list[i]
			if t then D.dismiss(t.pnl) end
		end
	end

	function D.docked(pnl)
		return D.by[pnl] ~= nil
	end

	D.settle = settle
	function D.retint()
		for _, t in D.list do tint(t) end
	end
end
