return function(env)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local getRootPart = env.getRootPart
local players = env.players
local runService = env.runService
local tween = env.tween
local userInputService = env.userInputService
forceHideChar = function(char, savedVols)
	if not char then return end
	pcall(function()
		for _, v in char:GetDescendants() do
			if v:IsA("BasePart") then
				v.LocalTransparencyModifier = 1
			elseif v:IsA("Sound") then
				if savedVols[v] == nil then savedVols[v] = v.Volume end
				v.Volume = 0
			elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
				v.Enabled = false
			end
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			hum.NameDisplayDistance = 0
			hum.HealthDisplayDistance = 0
		end
	end)
end

restoreHideChar = function(char, savedVols)
	if not char then return end
	pcall(function()
		for _, v in char:GetDescendants() do
			if v:IsA("BasePart") then
				v.LocalTransparencyModifier = 0
			elseif v:IsA("Sound") then
				if savedVols[v] ~= nil then v.Volume = savedVols[v] end
			elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
				v.Enabled = true
			end
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
			hum.NameDisplayDistance = 100
			hum.HealthDisplayDistance = 100
		end
	end)
end

local SPOT_WHITE, SPOT_INK = Color3.new(1, 1, 1), Color3.fromRGB(18, 18, 18)
local SPOT_SETTLE = TweenInfo.new(.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local SPOT_SPRING = TweenInfo.new(.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function spotAccountAge(p)
	local days = tonumber(p.AccountAge) or 0
	if days >= 365 then return math.floor(days / 365) .. " yr account" end
	if days >= 30 then return math.floor(days / 30) .. " mo account" end
	if days < 1 then return "New account" end
	return days .. (days == 1 and " day account" or " days account")
end

local function spotActions(p)
	local st = {hidden = false, muted = false, esp = false}
	function st.goto()
		local myRoot = getRootPart(_nvL.lp.Character)
		local tRoot = getRootPart(p.Character)
		if myRoot and tRoot then
			pcall(function()
				local h = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
				if h and h.SeatPart then h.Sit = false; task.wait(0.1) end
			end)
			myRoot.CFrame = tRoot.CFrame + Vector3.new(3, 1, 0)
		end
	end
	function st.toggleHide()
		st.hidden = not st.hidden
		if st.hidden then
			pcall(function() game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, true) end)
			local entry = {savedVols = {}}
			st.hideEntry = entry
			entry.hbConn = runService.Heartbeat:Connect(function()
				if not st.hidden or not p.Character then return end
				forceHideChar(p.Character, entry.savedVols)
			end)
			entry.charConn = p.CharacterAdded:Connect(function()
				entry.savedVols = {}
				pcall(function() game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, true) end)
			end)
		else
			local entry = st.hideEntry
			if entry then
				pcall(function() entry.hbConn:Disconnect() end)
				pcall(function() entry.charConn:Disconnect() end)
				restoreHideChar(p.Character, entry.savedVols)
				st.hideEntry = nil
			end
			pcall(function() game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, st.muted) end)
		end
	end
	function st.toggleMute()
		st.muted = not st.muted
		pcall(function() game:GetService("VoiceChatInternal"):SubscribePause(p.UserId, st.muted or st.hidden) end)
	end
	local function applyHL(char)
		if st.espHL then pcall(function() st.espHL:Destroy() end) end
		local hl = createInstance("Highlight", {
			Name = "NV_PLEsp_" .. p.UserId,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillColor = C.ACCENT,
			OutlineColor = Color3.fromRGB(255, 255, 255),
			FillTransparency = 0.82,
			OutlineTransparency = 0.1,
			Adornee = char,
			Parent = _nvL.coreGui,
		})
		st.espHL = hl
	end
	function st.toggleEsp()
		st.esp = not st.esp
		if st.esp then
			if p.Character then applyHL(p.Character) end
			st.espConn = st.espConn or p.CharacterAdded:Connect(function(char)
				if st.esp then applyHL(char) end
			end)
		elseif st.espHL then
			pcall(function() st.espHL:Destroy() end)
			st.espHL = nil
		end
	end
	function st.cleanup()
		if st.hidden then st.toggleHide() end
		if st.esp then st.toggleEsp() end
		if st.espConn then st.espConn:Disconnect(); st.espConn = nil end
	end
	return st
end

local spotStates = {}
_G._nv_spot = {states = spotStates, actions = spotActions, age = spotAccountAge}
players.PlayerRemoving:Connect(function(p)
	local st = spotStates[p]
	if st then spotStates[p] = nil; pcall(st.cleanup) end
end)

return function(panel)
	panel:SetAttribute("ContentRevision", "Player wheel 1")
	local fluent = _G._nv_fluentIcon or function() return "" end
	local header = _G._nv_mountArtwork(panel, "Players", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 128), 12)
	local function text(parent, name, value, size, color, font_)
		local t = createInstance("TextLabel", {
			Parent = parent,
			Name = name,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Font = font_ or Enum.Font.GothamMedium,
			TextSize = size,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = value,
			ZIndex = 16,
		})
		return t
	end
	local title = text(header, "Title", "Players", 23, C.TEXT, Enum.Font.GothamBold)
	title.Position = UDim2.fromOffset(14, 9); title.Size = UDim2.new(1, -220, 0, 28)
	local countLabel = text(header, "PlayerResultCount", "", 12, C.SUB)
	countLabel.Position = UDim2.fromOffset(14, 39); countLabel.Size = UDim2.new(1, -220, 0, 18)

	local searchCard = createInstance("Frame", {
		Parent = panel,
		Name = "PlayerSearch",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, 16),
		Size = UDim2.fromOffset(170, 30),
		BackgroundColor3 = SPOT_WHITE,
		BorderSizePixel = 0,
		ZIndex = 20,
	})
	createInstance("UICorner", { Parent = searchCard, CornerRadius = UDim.new(1, 0) })
	local searchBox = createInstance("TextBox", {
		Parent = searchCard,
		Name = "PlayerSearchInput",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(32, 4),
		Size = UDim2.new(1, -42, 0, 22),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = C.TEXT,
		PlaceholderColor3 = C.DIM,
		PlaceholderText = "Search players",
		Text = "",
		ClearTextOnFocus = false,
		MultiLine = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 21,
	})
	_G._nv_pageSearch(searchCard, searchBox)
	searchCard:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	do
		local img = fluent("search")
		if img ~= "" then
			local glass = createInstance("ImageLabel", {
				Parent = searchCard,
				Name = "SearchIcon",
				BackgroundTransparency = 1,
				ImageColor3 = C.DIM,
				AnchorPoint = Vector2.new(0, .5),
				Position = UDim2.new(0, 12, .5, 0),
				Size = UDim2.fromOffset(14, 14),
				ZIndex = 21,
			})
			_G._nv_setIcon(glass, "search")
		else
			searchBox.Position = UDim2.fromOffset(14, 4); searchBox.Size = UDim2.new(1, -24, 0, 22)
		end
	end

	local avatar = createInstance("ImageLabel", {
		Parent = panel,
		Name = "FullAvatar",
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(.5, .5),
		Position = UDim2.new(1, -112, 0, 148),
		Size = UDim2.fromOffset(180, 180),
		ZIndex = 14,
	})
	local avatarScale = createInstance("UIScale", { Parent = avatar })

	local info = createInstance("Frame", {
		Parent = panel,
		Name = "Spotlight",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 70),
		Size = UDim2.new(1, -250, 0, 190),
		ZIndex = 16,
	})
	local nameLbl = text(info, "DisplayName", "", 40, C.TEXT, Enum.Font.GothamBlack)
	nameLbl.Position = UDim2.fromOffset(0, 0); nameLbl.Size = UDim2.new(1, 0, 0, 48)
	nameLbl.TextScaled = false; nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	_G._nvFitText(nameLbl, 40, 22)
	local userLbl = text(info, "Username", "", 14, C.SUB)
	userLbl.Position = UDim2.fromOffset(2, 50); userLbl.Size = UDim2.new(1, -2, 0, 18)
	local tags = createInstance("Frame", {
		Parent = info,
		Name = "Tags",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 76),
		Size = UDim2.new(1, 0, 0, 22),
		ZIndex = 16,
		ClipsDescendants = true,
	})
	local tagFlow = createInstance("UIListLayout", {
		Parent = tags,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
	})
	local actions = createInstance("Frame", {
		Parent = info,
		Name = "PlayerActions",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 108),
		Size = UDim2.new(1, 0, 0, 38),
		ZIndex = 16,
	})
	local actFlow = createInstance("UIListLayout", {
		Parent = actions,
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	})
	local stats = createInstance("Frame", {
		Parent = info,
		Name = "SelfStats",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 0, 44),
		ZIndex = 16,
	})
	local statFlow = createInstance("UIListLayout", {
		Parent = stats,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 22),
	})

	local function roundButton(name, iconName, order, wide, label)
		local b = createInstance("TextButton", {
			Parent = actions,
			Name = name,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			LayoutOrder = order,
			Size = UDim2.fromOffset(wide and 0 or 36, 36),
			AutomaticSize = wide and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
			BackgroundColor3 = SPOT_WHITE,
			BackgroundTransparency = wide and 0 or .9,
			ZIndex = 17,
		})
		createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
		local flow = createInstance("UIListLayout", {
			Parent = b,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		})
		if wide then
			local pad = createInstance("UIPadding", { Parent = b, PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 18) })
		end
		local img = fluent(iconName)
		local icon = createInstance("ImageLabel", {
			Parent = b,
			Name = "Icon",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(16, 16),
			ImageColor3 = wide and SPOT_INK or SPOT_WHITE,
			LayoutOrder = 1,
			ZIndex = 18,
			Visible = img ~= "",
		})
		_G._nv_setIcon(icon, img)
		local t
		if wide or img == "" then
			t = text(b, "Label", label, 12, wide and SPOT_INK or C.TEXT, Enum.Font.GothamBold)
			t.Size = UDim2.new(0, 0, 1, 0); t.AutomaticSize = Enum.AutomaticSize.X; t.TextTruncate = Enum.TextTruncate.None; t.LayoutOrder = 2; t.ZIndex = 18
			if not wide then b.AutomaticSize = Enum.AutomaticSize.X; local pad = createInstance("UIPadding", { Parent = b, PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }) end
		end
		if _G._nv_pressable then _G._nv_pressable(b, .9) end
		return b, icon, t
	end
	local gotoBtn = roundButton("Goto", "goto", 1, true, "Goto")
	local hideBtn, hideIcon, hideText = roundButton("Hide", "eyeoff", 2, false, "Hide")
	local muteBtn, muteIcon, muteText = roundButton("Mute", "mute", 3, false, "Mute")
	local espBtn, espIcon, espText = roundButton("ESP", "esp", 4, false, "ESP")
	local toggles = {
		{btn = hideBtn, icon = hideIcon, text = hideText, key = "hidden"},
		{btn = muteBtn, icon = muteIcon, text = muteText, key = "muted"},
		{btn = espBtn, icon = espIcon, text = espText, key = "esp"},
	}

	local WHEEL_H, CREST_Y, RADIUS, STEP = 118, 34, 470, .17
	local wheel = createInstance("Frame", {
		Parent = panel,
		Name = "PlayerWheel",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, WHEEL_H),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 18,
	})
	local wheelName = text(wheel, "SelectedName", "", 11, C.TEXT, Enum.Font.GothamBold)
	wheelName.AnchorPoint = Vector2.new(.5, 0); wheelName.Position = UDim2.new(.5, 0, 0, CREST_Y + 30)
	wheelName.Size = UDim2.fromOffset(150, 14); wheelName.TextXAlignment = Enum.TextXAlignment.Center; wheelName.ZIndex = 40
	local function arrow(dir)
		local b = createInstance("ImageButton", {
			Parent = wheel,
			Name = dir < 0 and "Previous" or "Next",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(.5, .5),
			Size = UDim2.fromOffset(18, 18),
			ZIndex = 41,
			Position = UDim2.new(.5, dir * 40, 0, CREST_Y + 37),
			ImageColor3 = C.SUB,
			Rotation = dir < 0 and 0 or 180,
			ImageTransparency = .2,
		})
		_G._nv_setIcon(b, "back")
		if _G._nv_pressable then _G._nv_pressable(b, .88) end
		b.MouseEnter:Connect(function() tween(b, SPOT_SETTLE, {ImageColor3 = C.TEXT}) end)
		b.MouseLeave:Connect(function() tween(b, SPOT_SETTLE, {ImageColor3 = C.SUB}) end)
		return b
	end
	local prevBtn, nextBtn = arrow(-1), arrow(1)

	do
		local function layer(name, alpha)
			local g = createInstance("CanvasGroup", {
				Parent = wheel,
				Name = name,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 19,
				GroupTransparency = alpha,
			})
			return g
		end
		local bandLayer, lineLayer = layer("ArcBand", .955), layer("ArcLine", .82)
		for _, g in {bandLayer, lineLayer} do
			local fade = createInstance("UIGradient", {
				Parent = g,
				Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.2, 0),
				NumberSequenceKeypoint.new(.8, 0), NumberSequenceKeypoint.new(1, 1),
			}),
			})
		end
		local SPAN, SEGMENTS = 3.8 * STEP, 72
		local function point(a) return 270 + RADIUS * math.sin(a), CREST_Y + RADIUS * (1 - math.cos(a)) end
		for k = 0, SEGMENTS - 1 do
			local a0 = -SPAN + (2 * SPAN) * k / SEGMENTS
			local a1 = -SPAN + (2 * SPAN) * (k + 1) / SEGMENTS
			local x0, y0 = point(a0)
			local x1, y1 = point(a1)
			local mid = (a0 + a1) / 2
			local len = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) + .6
			local band = createInstance("Frame", {
				Parent = bandLayer,
				Name = "Band",
				AnchorPoint = Vector2.new(.5, .5),
				BorderSizePixel = 0,
				Position = UDim2.fromOffset((x0 + x1) / 2, (y0 + y1) / 2),
				Size = UDim2.fromOffset(len, 44),
				Rotation = math.deg(mid),
				BackgroundColor3 = SPOT_WHITE,
				ZIndex = 19,
			})
			local line = createInstance("Frame", {
				Parent = lineLayer,
				Name = "Line",
				AnchorPoint = Vector2.new(.5, .5),
				BorderSizePixel = 0,
				Position = band.Position,
				Size = UDim2.fromOffset(len, 1.5),
				Rotation = band.Rotation,
				BackgroundColor3 = SPOT_WHITE,
				ZIndex = 19,
			})
		end
	end

	local emptyLabel = text(panel, "EmptyPlayers", "No matching players", 13, C.SUB)
	emptyLabel.Position = UDim2.fromOffset(18, 60); emptyLabel.Size = UDim2.new(1, -36, 0, 20); emptyLabel.Visible = false

	local entries = {}
	local order = {}
	local selected
	local hovered
	local pos, target = 1, 1
	local dragging = false
	local dragMoved = false
	local dragStartX, dragStartTarget = 0, 1

	local function looping() return #order >= 4 end
	local function distance(i)
		local n = #order
		local d = i - pos
		if looping() then d = ((d + n / 2) % n) - n / 2 end
		return d
	end
	local function indexAt(value)
		local n = #order
		if n == 0 then return nil end
		local i = math.floor(value + .5)
		if looping() then return ((i - 1) % n) + 1 end
		return math.clamp(i, 1, n)
	end

	local function paintToggles(animate)
		local st = selected and spotStates[selected]
		for _, t in toggles do
			local on = st and st[t.key] or false
			local info_ = animate and SPOT_SETTLE or TweenInfo.new(0)
			tween(t.btn, info_, {BackgroundTransparency = on and 0 or .9})
			tween(t.icon, info_, {ImageColor3 = on and SPOT_INK or SPOT_WHITE})
			if t.text then tween(t.text, info_, {TextColor3 = on and SPOT_INK or C.TEXT}) end
		end
	end

	local lastNearest
	local function layoutWheel(dt)
		local cx = 270
		for i, p in order do
			local e = entries[p]
			local d = distance(i)
			local ad = math.abs(d)
			if ad > 3.5 then
				e.item.Visible = false
			else
				e.item.Visible = true
				local a = d * STEP
				local liftGoal = (p == hovered and ad > .3) and 1 or 0
				e.lift += (liftGoal - e.lift) * math.min(1, (dt or 1) * 14)
				local size = 28 + 24 * math.exp(-ad * 1.1) + e.lift * 4
				e.item.Position = UDim2.fromOffset(cx + RADIUS * math.sin(a), CREST_Y + RADIUS * (1 - math.cos(a)) - e.lift * 5)
				e.item.Size = UDim2.fromOffset(size, size)
				local z = 20 + math.floor(12 - math.min(11, ad * 3))
				e.item.ZIndex = z; e.img.ZIndex = z
				local edge = math.clamp((ad - 2.7) / .8, 0, 1)
				e.img.ImageTransparency = math.clamp((ad - .5) * .2, 0, .5) * (1 - edge) + edge
				e.item.BackgroundTransparency = edge
				e.ring.Transparency = math.clamp(ad * 3, 0, 1)
			end
		end
		local nearest = indexAt(pos)
		if nearest ~= lastNearest then
			lastNearest = nearest
			wheelName.Text = nearest and order[nearest] and order[nearest].DisplayName or ""
			local half = math.min(wheelName.TextBounds.X, 150) / 2
			prevBtn.Position = UDim2.new(.5, -(half + 14), 0, CREST_Y + 37)
			nextBtn.Position = UDim2.new(.5, half + 14, 0, CREST_Y + 37)
		end
	end

	local function stat(value, label, order_)
		local holder = createInstance("Frame", {
			Parent = stats,
			Name = "Stat",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = order_,
			ZIndex = 16,
		})
		local v = text(holder, "Value", value, 20, C.TEXT, Enum.Font.GothamBold)
		v.Size = UDim2.new(0, 0, 0, 24); v.AutomaticSize = Enum.AutomaticSize.X; v.TextTruncate = Enum.TextTruncate.None
		local l = text(holder, "Label", label, 11, C.DIM)
		l.Position = UDim2.fromOffset(0, 26); l.Size = UDim2.new(0, 0, 0, 14); l.AutomaticSize = Enum.AutomaticSize.X; l.TextTruncate = Enum.TextTruncate.None
		return v, l
	end
	local function tag(textValue, order_)
		local chip = text(tags, "Tag", textValue, 11, C.TEXT)
		chip.BackgroundColor3 = SPOT_WHITE; chip.BackgroundTransparency = .9
		chip.Size = UDim2.fromOffset(0, 22); chip.AutomaticSize = Enum.AutomaticSize.X
		chip.TextXAlignment = Enum.TextXAlignment.Center; chip.TextTruncate = Enum.TextTruncate.None; chip.LayoutOrder = order_
		createInstance("UICorner", { Parent = chip, CornerRadius = UDim.new(0, 8) })
		local pad = createInstance("UIPadding", { Parent = chip, PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
		return chip
	end

	local selectSerial = 0
	local function select(p, animate)
		if not p or not entries[p] then return end
		local changed = selected ~= p
		selected = p
		if not changed then return end
		selectSerial += 1
		local mine = selectSerial
		for q, e in entries do e.ring.Enabled = q == p end
		nameLbl.Text = p.DisplayName
		userLbl.Text = "@" .. p.Name
		_G._nv_setThumb(avatar, p.UserId, "Avatar", 420)
		for _, child in tags:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		for _, child in stats:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		local isSelf = p == _nvL.lp
		if isSelf then tag("You", 1) end
		if p.Team then tag(p.Team.Name, 2) end
		tag(spotAccountAge(p), 3)
		if not isSelf then
			task.spawn(function()
				local ok, friend = pcall(function() return _nvL.lp:IsFriendsWith(p.UserId) end)
				if ok and friend and mine == selectSerial then tag("Friend", 0) end
			end)
		else
			local total = #players:GetPlayers()
			stat(total .. " of " .. players.MaxPlayers, "In this server", 1)
			local friendValue, friendLabel = stat("0", "Friends here", 2)
			task.spawn(function()
				local friends = 0
				for _, q in players:GetPlayers() do
					if mine ~= selectSerial then return end
					if q ~= _nvL.lp then
						local ok, f = pcall(function() return _nvL.lp:IsFriendsWith(q.UserId) end)
						if ok and f then
							friends += 1
							if friendValue.Parent then
								friendValue.Text = tostring(friends)
								friendLabel.Text = friends == 1 and "Friend here" or "Friends here"
							end
						end
					end
				end
			end)
		end
		actions.Visible = not isSelf
		stats.Visible = isSelf
		paintToggles(false)
		if animate then
			avatarScale.Scale = .92
			tween(avatarScale, SPOT_SPRING, {Scale = 1})
			if _G._nv_reveal then
				_G._nv_reveal(avatar, 0, 8)
				_G._nv_reveal(nameLbl, 0, 10)
				_G._nv_reveal(userLbl, .04, 6)
				_G._nv_reveal(tags, .07, 6)
				_G._nv_reveal(isSelf and stats or actions, .1, 6)
			end
		end
	end
	local function turnTo(value)
		if #order == 0 then return end
		if not looping() then value = math.clamp(value, 1, #order) end
		target = value
		local i = indexAt(value)
		if i and order[i] then select(order[i], true) end
	end
	local function step(dir)
		turnTo(math.floor(target + .5) + dir)
	end
	local function turnToPlayer(p)
		local i = table.find(order, p)
		if not i then return end
		local base = math.floor(target + .5)
		local current = indexAt(base) or i
		local delta = i - current
		if looping() then
			local n = #order
			delta = ((delta + n / 2) % n) - n / 2
		end
		turnTo(base + delta)
	end

	gotoBtn.Activated:Connect(function() local st = selected and spotStates[selected]; if st then st.goto() end end)
	hideBtn.Activated:Connect(function() local st = selected and spotStates[selected]; if st then st.toggleHide(); paintToggles(true) end end)
	muteBtn.Activated:Connect(function() local st = selected and spotStates[selected]; if st then st.toggleMute(); paintToggles(true) end end)
	espBtn.Activated:Connect(function() local st = selected and spotStates[selected]; if st then st.toggleEsp(); paintToggles(true) end end)
	prevBtn.Activated:Connect(function() step(-1) end)
	nextBtn.Activated:Connect(function() step(1) end)

	local function beginDrag(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging, dragMoved = true, false
		dragStartX, dragStartTarget = input.Position.X, target
	end
	local function onWheel(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then step(input.Position.Z > 0 and -1 or 1) end
	end
	wheel.InputBegan:Connect(beginDrag)
	wheel.InputChanged:Connect(onWheel)
	local moveConn = userInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local dx = input.Position.X - dragStartX
		if math.abs(dx) > 5 then dragMoved = true end
		if dragMoved then
			local value = dragStartTarget - dx / 64
			if not looping() then value = math.clamp(value, .6, #order + .4) end
			target = value
		end
	end)
	local endConn = userInputService.InputEnded:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging = false
		if dragMoved then turnTo(math.floor(target + .5)) end
	end)

	local stepConn = runService.RenderStepped:Connect(function(dt)
		if not panel.Visible or #order == 0 then return end
		local gap = target - pos
		local hovering = false
		for _, e in entries do if e.lift > .01 or hovered then hovering = true; break end end
		if math.abs(gap) < .0005 and not hovering then
			if pos ~= target then pos = target; layoutWheel(dt) end
			return
		end
		pos += gap * (1 - math.exp(-dt * (dragging and 22 or 11)))
		layoutWheel(dt)
	end)

	local function rebuild()
		local q = searchBox.Text:lower():match("^%s*(.-)%s*$"):gsub("^@", "")
		local list = players:GetPlayers()
		table.sort(list, function(a, b)
			if a == _nvL.lp then return b ~= _nvL.lp end
			if b == _nvL.lp then return false end
			local an, bn = a.DisplayName:lower(), b.DisplayName:lower()
			if an == bn then return a.Name:lower() < b.Name:lower() end
			return an < bn
		end)
		table.clear(order)
		for _, p in list do
			local e = entries[p]
			if e then
				local match = q == "" or p.Name:lower():find(q, 1, true) ~= nil or p.DisplayName:lower():find(q, 1, true) ~= nil
				if match then order[#order + 1] = p else e.item.Visible = false end
			end
		end
		local total = #players:GetPlayers()
		countLabel.Text = q ~= "" and (#order .. " found") or (total .. (total == 1 and " player online" or " players online"))
		emptyLabel.Visible = #order == 0
		info.Visible = #order > 0; avatar.Visible = #order > 0; wheelName.Visible = #order > 0
		prevBtn.Visible = #order > 1; nextBtn.Visible = #order > 1
		local i = selected and table.find(order, selected)
		if i then
			pos, target = i, i
		elseif order[1] then
			pos, target = 1, 1
			selected = nil
			select(order[1], true)
		end
		lastNearest = nil
		layoutWheel(1)
	end

	local function addPlayer(p)
		if entries[p] then return end
		local item = createInstance("ImageButton", {
			Parent = wheel,
			Name = "Player_" .. p.UserId,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(.5, .5),
			Image = "",
			Visible = false,
			BackgroundColor3 = Color3.fromRGB(40, 40, 44),
			Size = UDim2.fromOffset(28, 28),
			ZIndex = 20,
		})
		createInstance("UICorner", { Parent = item, CornerRadius = UDim.new(1, 0) })
		local ring = createInstance("UIStroke", {
			Parent = item,
			Color = SPOT_WHITE,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Enabled = false,
		})
		local img = createInstance("ImageLabel", {
			Parent = item,
			Name = "Avatar",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 21,
		})
		_G._nv_setThumb(img, p.UserId, "AvatarHeadShot", 150)
		createInstance("UICorner", { Parent = img, CornerRadius = UDim.new(1, 0) })
		spotStates[p] = spotStates[p] or spotActions(p)
		entries[p] = {item = item, img = img, ring = ring, lift = 0}
		item.InputBegan:Connect(beginDrag)
		item.InputChanged:Connect(onWheel)
		item.Activated:Connect(function() if not dragMoved then turnToPlayer(p) end end)
		item.MouseEnter:Connect(function() hovered = p end)
		item.MouseLeave:Connect(function() if hovered == p then hovered = nil end end)
		rebuild()
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(rebuild)
	local alive = true
	local added = players.PlayerAdded:Connect(function(p) if alive then addPlayer(p) end end)
	local removed = players.PlayerRemoving:Connect(function(p)
		local e = entries[p]
		if not e then return end
		entries[p] = nil
		e.item:Destroy()
		if hovered == p then hovered = nil end
		if selected == p then selected = nil end
		rebuild()
	end)
	task.spawn(function()
		for i, p in players:GetPlayers() do
			if not alive then return end
			if p.Parent then addPlayer(p) end
			if i % 8 == 0 then task.wait() end
		end
		turnToPlayer(_nvL.lp)
		pos = target
		layoutWheel(1)
	end)
	panel.Destroying:Connect(function()
		alive = false
		added:Disconnect()
		removed:Disconnect()
		moveConn:Disconnect()
		endConn:Disconnect()
		stepConn:Disconnect()
	end)
end
end
