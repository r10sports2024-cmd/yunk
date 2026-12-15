return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local players = env.players
local runService = env.runService
_cs.bangModes = _cs.bangModes or {}
_cs.targetPanel = function(o)
	local pnl = makeFloatingPanel(280, 340, 0.5, o.y or 0.4)
	pnl.Name = o.name
	pnl:SetAttribute("_nvIcon", "laugh")
	local bar = makePanelTitleBar(pnl, o.title, function() pnl.Visible = false end)
	_cs.makePanelDraggable(pnl, bar)

	local UI = {pick = nil, quiet = false}
	local K = _G._nv_popC
	local body, BW = K.body(pnl)
	local top = (tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34) + 6
	local gTarget = K.group(body, 0, 80)
	K.label(gTarget, "Target", Enum.Font.GothamBold, 13, C.TEXT, UDim2.fromOffset(14, 12), UDim2.new(0.5, -14, 0, 16))
	local who = K.label(gTarget, "Nearest player", Enum.Font.GothamMedium, 11, K.SUBTLE, UDim2.new(0.5, 0, 0, 13), UDim2.new(0.5, -14, 0, 14), Enum.TextXAlignment.Right)
	local field = K.field(gTarget, UDim2.fromOffset(14, 34), UDim2.new(1, -28, 0, 32), "Type a username", "", "person")
	field.ClearTextOnFocus = false
	local list = createInstance("Frame", {
	  Parent = gTarget,
	  Name = "Matches",
	  BackgroundTransparency = 1,
	  Position = UDim2.fromOffset(0, 72),
	  Size = UDim2.new(1, 0, 0, 0),
	  ZIndex = 21,
	})
	local gSliders = K.group(body, 90, 154)
	for i, s in o.sliders do
		local y = (i - 1) * 53
		if i > 1 then K.line(gSliders, y - 5) end
		K.slider(gSliders, y, s[1], s[2], s[3], s[4], s[5], s[6])
	end
	local startBtn = K.button(body, 0, 254, BW, 40, "Start")
	local stopBtn = K.button(body, 0, 254, BW, 40, "Stop", nil, "red")
	stopBtn.Visible = false

	local function layout(n)
		local listH = n > 0 and n * 42 + 6 or 0
		list.Size = UDim2.new(1, 0, 0, listH)
		local gh = 80 + listH
		gTarget.Size = UDim2.new(1, 0, 0, gh)
		gSliders.Position = UDim2.fromOffset(0, gh + 10)
		local by = gh + 10 + 154 + 12
		startBtn.Position = UDim2.fromOffset(0, by)
		stopBtn.Position = UDim2.fromOffset(0, by)
		pnl.Size = UDim2.fromOffset(280, top + by + 40 + 18)
		pnl:SetAttribute("_nvDesignH", top + by + 40 + 18)
	end

	local function matches(q)
		q = tostring(q or ""):lower():gsub("^%s*@?", ""):gsub("%s+$", "")
		local out = {}
		if q == "" then return out end
		for _, p in players:GetPlayers() do
			if p ~= _nvL.lp then
				local n, d = p.Name:lower(), p.DisplayName:lower()
				local score
				if n == q or d == q then score = 0
				elseif n:sub(1, #q) == q or d:sub(1, #q) == q then score = 1
				elseif n:find(q, 1, true) or d:find(q, 1, true) then score = 2 end
				if score then out[#out + 1] = {p = p, s = score} end
			end
		end
		table.sort(out, function(a, b)
			if a.s ~= b.s then return a.s < b.s end
			return a.p.Name < b.p.Name
		end)
		return out
	end

	local function paintWho()
		who.Text = UI.pick and UI.pick.DisplayName or "Nearest player"
	end

	local api = {panel = pnl}
	function api.paint(on)
		startBtn.Visible = not on
		stopBtn.Visible = on
	end
	function api.stop(quiet)
		o.halt()
		api.paint(false)
		if not quiet then _nvL.notify(o.label, "Stopped") end
	end
	function api.start()
		local p = UI.pick
		local part
		if p then
			if p.Parent ~= players then _nvL.notify(o.label, p.DisplayName .. " left the game") api.choose(nil) return end
			part = o.part(p)
			if not part then _nvL.notify(o.label, p.DisplayName .. " has no character right now") return end
		end
		for key, m in _cs.bangModes do
			if key ~= o.key and m.active() then pcall(m.stop, true) end
		end
		if not p then part = o.nearest() end
		if not part then _nvL.notify(o.label, "No players nearby") return end
		o.run(part, p)
		api.paint(true)
		local t = o.target()
		_nvL.notify(o.label, "On " .. (t and t.DisplayName or "nearest player"))
	end

	function api.choose(p)
		UI.pick = p
		UI.quiet = true
		field.Text = p and p.Name or ""
		UI.quiet = false
		for _, c in list:GetChildren() do c:Destroy() end
		layout(0)
		paintWho()
		if p and o.active() then
			api.stop(true)
			api.start()
		end
	end

	local function showMatches()
		for _, c in list:GetChildren() do c:Destroy() end
		local found = UI.pick and {} or matches(field.Text)
		local n = math.min(#found, 3)
		for i = 1, n do
			local p = found[i].p
			local row = K.row(list, (i - 1) * 42 + 2, 40, p.DisplayName, "@" .. p.Name, "person")
			local tile = row:FindFirstChild("Tile")
			local img = tile and tile:FindFirstChildWhichIsA("ImageLabel")
			if img then
				img.Position = UDim2.new()
				img.Size = UDim2.fromScale(1, 1)
				img.ImageColor3 = Color3.new(1, 1, 1)
				createInstance("UICorner", { Parent = img, CornerRadius = UDim.new(0, 9) })
				_G._nv_setIcon(img, "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=48&h=48")
			end
			row.MouseButton1Click:Connect(function() api.choose(p) end)
		end
		layout(n)
	end

	field:GetPropertyChangedSignal("Text"):Connect(function()
		if UI.quiet then return end
		if UI.pick and field.Text ~= UI.pick.Name then UI.pick = nil end
		paintWho()
		showMatches()
	end)
	field.FocusLost:Connect(function(enter)
		if not enter or UI.pick then return end
		local found = matches(field.Text)
		if found[1] then api.choose(found[1].p) end
	end)

	startBtn.Activated:Connect(api.start)
	stopBtn.Activated:Connect(function() api.stop() end)
	layout(0)
	api.paint(o.active())
	_cs.bangModes[o.key] = {active = o.active, stop = api.stop}
	task.spawn(function()
		while pnl.Parent do
			local prof = _G._nv_profileRuntime
			if prof and prof.track then
				local on = o.active() == true
				prof:track(o.key, on)
				if on ~= stopBtn.Visible then api.paint(on) end
			end
			task.wait(0.2)
		end
	end)
	pcall(function() _nvL.applyThemeTo(pnl) end)
	return api
end

local function tenths(v) return string.format("%.1f", v * 0.1) end
_cs.tenths = tenths

_cs.fbBuild = function()
	if _cs.fbPanel then return _cs.fbPanel end
	local beats = 0
	local api = _cs.targetPanel({
		key = "facebang", name = "FacebangPanel", title = "FACEBANG", label = "Facebang", y = 0.4,
		sliders = {
			{"Speed", math.round(_cs.FB_SPEED / 0.01), 0, 50, function(v) _cs.FB_SPEED = v * 0.01 end},
			{"Distance", math.round(_cs.FB_DIST / 0.1), 1, 70, function(v) _cs.FB_DIST = v * 0.1 end, tenths},
			{"Height", math.round(_cs.FB_HEIGHT / 0.1), -20, 30, function(v) _cs.FB_HEIGHT = v * 0.1 end, tenths},
		},
		active = function() return _cs.fbActive == true end,
		target = function() return _cs.fbTarget end,
		part = function(p) return p.Character and p.Character:FindFirstChild("Head") end,
		nearest = _cs.fbFindNearest,
		run = function(head, p)
			if p then _cs.fbTarget = p end
			_cs.fbActive = true
			if _cs.fbHeartConn then _cs.fbHeartConn:Disconnect() end
			_cs.fbHeartConn = runService.Heartbeat:Connect(function()
				beats += 1
				if beats % 6 ~= 0 then return end
				pcall(_cs.fbStopAnims)
			end)
			task.spawn(function() _cs.fbLoop(head) end)
		end,
		halt = function()
			_cs.fbActive = false ; _cs.fbTarget = nil
			if _cs.fbHeartConn then _cs.fbHeartConn:Disconnect() ; _cs.fbHeartConn = nil end
			_cs.fbEnableAnims(_nvL.lp.Character)
		end,
	})
	_cs.fbPanel = api.panel
	_cs.fbPaint = api.paint
	_cs.fbStopNow = api.stop
	return _cs.fbPanel
end


local function styleSliderLikeReanim(handle)
	if not handle or not handle.card then return end
	local card = handle.card
	local function apply()
		card.BackgroundColor3 = C.PANEL
		card.BackgroundTransparency = 0
		local cr = card:FindFirstChildOfClass("UICorner")
		if cr then cr.CornerRadius = UDim.new(0, 14) end
		if handle.stroke then
			handle.stroke.Enabled = true
			handle.stroke.Color = C.STROKE
			handle.stroke.Thickness = 1
			handle.stroke.Transparency = 0.45
			handle.stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		end
		local ov = card:FindFirstChild("PanelOverlay")
		if not ov then
			ov = createInstance("Frame", {
				Name = "PanelOverlay",
				BackgroundColor3 = C.OVERLAY,
				BackgroundTransparency = 0.55,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = math.max(1, card.ZIndex),
			})
			createInstance("UICorner", { Parent = ov, CornerRadius = UDim.new(0, 14) })
			ov.Parent = card
		else
			ov.BackgroundColor3 = C.OVERLAY
			ov.BackgroundTransparency = 0.55
		end
		if not card:FindFirstChild("BlueCornerGlow") and _G._nv_addBlueCornerGlow then
			_G._nv_addBlueCornerGlow(card, 14, card.ZIndex)
		end
	end
	apply()
	task.defer(apply)
	task.delay(0.5, apply)
end
_cs.styleSliderLikeReanim = styleSliderLikeReanim

local function fitSliderInCard(handle, yOffset)
	if not handle or not handle.card then return end
	local card = handle.card
	local track = handle.track
	local thumb = handle.thumb
	local titleLbl = handle.titleLbl
	local info = handle.info
	local progress = handle.progress
	local y = tonumber(yOffset)
	if not y then
		y = card.Position and card.Position.Y.Offset or 0
	end
	card.Position = UDim2.new(0, 12, 0, y)
	card.Size = UDim2.new(1, -24, 0, 56)
	card.ZIndex = 152
	card.ClipsDescendants = false
	pcall(function()
		for _, d in card:GetDescendants() do
			if d:IsA("GuiObject") then
				d.ZIndex = math.max(d.ZIndex, 153)
			end
		end
	end)
	local labelBox = titleLbl and titleLbl.Parent
	if labelBox then
		labelBox.Position = UDim2.new(0, 16, 0.5, 0)
		labelBox.Size = UDim2.new(0, 64, 0, 33)
	end
	if titleLbl then
		titleLbl.TextColor3 = C.TEXT
		titleLbl.TextTransparency = 0
		titleLbl.TextSize = 15
	end
	if info then
		info.TextColor3 = C.SUB
		info.TextTransparency = 0
		info.TextSize = 14
	end
	if track then
		track.AnchorPoint = Vector2.new(1, 0.5)
		track.Position = UDim2.new(1, -16, 0.5, 0)
		track.Size = UDim2.new(1, -108, 0, 14)
		track.ZIndex = 154
		track.ClipsDescendants = false
	end
	if progress then
		progress.ZIndex = 155
	end
	if thumb and track then
		if thumb.Parent ~= track then
			thumb.Parent = track
		end
		if not handle._nvContained then
			thumb.Size = UDim2.fromOffset(35, 20)
		end
		thumb.AnchorPoint = Vector2.new(0, 0.5)
		thumb.ZIndex = 156
	end
	local function layoutThumb()
		if not (track and thumb and progress) then return end
		local tw = track.AbsoluteSize.X
		local th = thumb.AbsoluteSize.X
		if tw <= 1 then return end
		if th <= 1 then th = 35 end
		local pct = tonumber(progress.Size.X.Scale) or 0
		if pct < 0 then pct = 0 elseif pct > 1 then pct = 1 end
		thumb.Position = UDim2.new(0, pct * math.max(0, tw - th), 0.5, 0)
	end
	pcall(layoutThumb)
	task.defer(layoutThumb)
	if not handle._nvContained then
		handle._nvContained = true
		pcall(function()
			if progress then
				progress:GetPropertyChangedSignal("Size"):Connect(layoutThumb)
				progress:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutThumb)
			end
			if thumb then
				thumb:GetPropertyChangedSignal("Size"):Connect(layoutThumb)
			end
			if track then
				track:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutThumb)
			end
		end)
	end
end
_cs.fitSliderInCard = fitSliderInCard
end
