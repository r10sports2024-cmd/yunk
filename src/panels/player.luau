return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local runService = env.runService
local tween = env.tween
local userInputService = env.userInputService
	if _G._playerPanel then return end
	local K = _G._nv_popC
	if not K then return end
	local WHITE = Color3.new(1, 1, 1)
	local QUICK = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local pnl = makeFloatingPanel(300, 540, 0.82, 0.5)
	_G._playerPanel = pnl
	pnl.Name = "PlayerPanel"
	local bar = makePanelTitleBar(pnl, "PLAYER", function() pnl.Visible = false end)
	_cs.makePanelDraggable(pnl, bar)
	bar.ZIndex = 155
	for _, d in bar:GetDescendants() do
		if d:IsA("GuiButton") or d:IsA("TextLabel") then d.Visible = false end
	end
	local body, BW = K.body(pnl)
	body.ZIndex = 154
	local function api()
		local a = _G._nv_mp3Api
		return type(a) == "table" and a or nil
	end
	local function spot()
		local a = api()
		return a ~= nil and a.spotify ~= nil and a.spotify() == true and _G._nv_spotify ~= nil
	end
	local function apple()
		local a = api()
		return a ~= nil and a.apple ~= nil and a.apple() == true and _G._nv_appleMusic ~= nil
	end
	local function splitName(name)
		name = tostring(name or "")
		local artist, title = name:match("^%s*(.-)%s+%-%s+(.+)%s*$")
		if artist and artist ~= "" and title ~= "" then return title, artist end
		return name, ""
	end
	local function fmt(s)
		s = math.max(0, math.floor(tonumber(s) or 0))
		return string.format("%d:%02d", s // 60, s % 60)
	end
	local function iconButton(parent, name, size, box, pos, onClick)
		local b = createInstance("TextButton", {
			Parent = parent,
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = pos,
			Size = UDim2.fromOffset(box, box),
			ZIndex = 24,
		})
		createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
		local i = createInstance("ImageLabel", {
			Parent = b,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			ScaleType = Enum.ScaleType.Fit,
			ImageColor3 = WHITE,
			ZIndex = 25,
		})
		_G._nv_setIcon(i, name)
		b.MouseEnter:Connect(function() tween(b, TweenInfo.new(0.15), {BackgroundTransparency = 0.93}) end)
		b.MouseLeave:Connect(function() tween(b, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end)
		K.press(b, 0.88)
		if onClick then b.Activated:Connect(onClick) end
		return b, i
	end
	local function openMusic()
		if _G._nv_setWrapVisible then pcall(_G._nv_setWrapVisible, true) end
		task.delay(0.08, function() if type(_nvL.setActiveTab) == "function" then pcall(_nvL.setActiveTab, 4, true) end end)
	end

	local CH = 236
	local top = (tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34) + 6
	local surf = pnl:FindFirstChild("UtilitySurface")
	local corner = surf and surf:FindFirstChildOfClass("UICorner") or pnl:FindFirstChildOfClass("UICorner")
	local radius = corner and corner.CornerRadius or UDim.new(0, 14)
	local GLASS_FROM = 0.46
	local panelGlow = pnl:FindFirstChild("DarkGlow")
	if panelGlow and panelGlow:IsA("UIShadow") then panelGlow.Enabled = false end
	if surf then surf.BackgroundTransparency = 1 end
	local card = createInstance("Frame", {
		Parent = pnl,
		Name = "Card",
		BackgroundColor3 = Color3.fromRGB(15, 15, 17),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Active = false,
		ZIndex = 150,
	})
	card:SetAttribute("NvNoTone", true)
	createInstance("UICorner", { Parent = card, CornerRadius = radius })
	local cardGrad = createInstance("UIGradient", { Parent = card, Rotation = 90 })
	local cardKeys = {}
	for i = 0, 8 do
		cardKeys[#cardKeys + 1] = {GLASS_FROM * i / 8, 0}
	end
	for i = 1, 8 do
		local u = i / 8
		cardKeys[#cardKeys + 1] = {GLASS_FROM + (0.8 - GLASS_FROM) * u, u * u * (3 - 2 * u)}
	end
	cardKeys[#cardKeys + 1] = {1, 1}
	do
		local kps = {}
		for i, kp in cardKeys do
			local v = 0.7 + 0.3 * kp[1]
			kps[i] = ColorSequenceKeypoint.new(kp[1], Color3.new(v, v, v))
		end
		cardGrad.Color = ColorSequence.new(kps)
	end
	local function paintCard(pop, clear)
		local most = clear and 0.42 or 0.24
		local kps = {}
		for i, kp in cardKeys do
			local f = kp[2]
			kps[i] = NumberSequenceKeypoint.new(kp[1], 1 - (1 - f * most) * (1 - f * (1 - pop)))
		end
		cardGrad.Transparency = NumberSequence.new(kps)
	end
	paintCard(1, _G._nv_glassBlur ~= false)
	local artH = top + CH + 70
	local fadeKeys = {NumberSequenceKeypoint.new(0, 0)}
	for i = 0, 12 do
		local u = i / 12
		fadeKeys[#fadeKeys + 1] = NumberSequenceKeypoint.new(0.35 + 0.65 * u, u * u * (3 - 2 * u))
	end
	local FADE = NumberSequence.new(fadeKeys)
	local FULL_H, MINI_H = 540, 164
	local M = {k = 0, k0 = 0, mini = false, a = 0, acc = 0, full = true, artR = radius}
	local SOLID_ART = NumberSequence.new(0)
	local blur = createInstance("Frame", {
		Parent = pnl,
		Name = "Blur",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 151,
	})
	local blurLayers = {}
	for ring, jitter in {14, 30} do
		for k = 0, 9 do
			local a = k / 10 * math.pi * 2 + ring * 0.3
			local img = createInstance("ImageLabel", {
				Parent = blur,
				Name = "BlurLayer",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Stretch,
				ImageTransparency = 0.82 + ring * 0.04,
				ZIndex = 151,
			})
			createInstance("UICorner", { Parent = img, CornerRadius = radius })
			blurLayers[#blurLayers + 1] = {img = img, base = 0.82 + ring * 0.04, dir = Vector2.new(math.cos(a), math.sin(a)) * jitter, fade = createInstance("UIGradient", { Parent = img, Rotation = 90 })}
		end
	end
	local scrim = createInstance("Frame", {
		Parent = pnl,
		Name = "Scrim",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 153,
	})
	scrim:SetAttribute("NvNoTone", true)
	createInstance("UICorner", { Parent = scrim, CornerRadius = radius })
	local scrimGrad = createInstance("UIGradient", { Parent = scrim, Rotation = 90 })
	local srcEdge = surf and surf:FindFirstChildOfClass("UIStroke")
	if srcEdge then srcEdge.Enabled = false end
	local outline = createInstance("Frame", {
		Parent = pnl,
		Name = "Outline",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 156,
	})
	createInstance("UICorner", { Parent = outline, CornerRadius = radius })
	local edge = createInstance("UIStroke", {
		Parent = outline,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = WHITE,
		Thickness = 1,
	})
	pcall(function() edge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
	createInstance("UIGradient", {
		Parent = edge,
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.84),
			NumberSequenceKeypoint.new(0.5, 0.92),
			NumberSequenceKeypoint.new(1, 0.78),
		}),
	})
	local imgSizes = {}
	local function headerSize(b)
		if type(b) ~= "string" or #b < 24 then return nil end
		if b:sub(1, 8) == "\137PNG\r\n\26\n" then
			return Vector2.new(string.unpack(">I4", b, 17), string.unpack(">I4", b, 21))
		end
		if b:sub(1, 2) ~= "\255\216" then return nil end
		local i = 3
		while i + 8 <= #b do
			if b:byte(i) ~= 0xFF then return nil end
			local marker = b:byte(i + 1)
			local len = string.unpack(">I2", b, i + 2)
			if marker >= 0xC0 and marker <= 0xCF and marker ~= 0xC4 and marker ~= 0xC8 and marker ~= 0xCC then
				return Vector2.new(string.unpack(">I2", b, i + 7), string.unpack(">I2", b, i + 5))
			end
			i += 2 + len
		end
		return nil
	end
	local function artFile(name, sp)
		if apple() then
			local am = _G._nv_appleMusic
			return am.coverPath(am.st.id)
		end
		if sp then
			local key = _G._nv_spotify.st.artKey
			return key and ("Yunk/spotify/art/" .. key:gsub("[^%w_]", "") .. ".jpg") or nil
		end
		for _, ext in {".art.jpg", ".art.png", ".png", ".jpg", ".jpeg"} do
			local path = "Yunk/songs/" .. tostring(name) .. ext
			local ok, yes = pcall(isfile, path)
			if ok and yes then return path end
		end
		return nil
	end
	local function applyBlur(asset, name, sp)
		if not asset then blur.Visible = false return end
		local path = artFile(name, sp)
		local size = path and imgSizes[path]
		if path and not size then
			local ok, bytes = pcall(readfile, path)
			size = ok and headerSize(bytes) or nil
			imgSizes[path] = size or Vector2.new(640, 640)
			size = imgSizes[path]
		end
		size = size or Vector2.new(640, 640)
		local W, H = math.max(1, pnl.Size.X.Offset), math.max(1, FULL_H)
		local cropH = size.Y * 0.9
		local cropW = math.min(size.X * 0.9, cropH * W / H)
		local base = Vector2.new((size.X - cropW) / 2, (size.Y - cropH) / 2)
		local perPx = cropW / W
		for _, l in blurLayers do
			l.img.Image = asset
			l.img.ImageRectOffset = base + l.dir * perPx
			l.img.ImageRectSize = Vector2.new(cropW, cropH)
		end
		blur.Visible = true
	end
	local cover = createInstance("ImageLabel", {
		Parent = pnl,
		Name = "Cover",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, artH),
		ScaleType = Enum.ScaleType.Crop,
		Image = "",
		ZIndex = 152,
	})
	local coverCorner = createInstance("UICorner", { Parent = cover, CornerRadius = radius })
	local coverFade = createInstance("UIGradient", { Parent = cover, Rotation = 90, Transparency = FADE })
	local thumbTile = createInstance("Frame", {
		Parent = cover,
		Name = "Thumb",
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 153,
	})
	thumbTile:SetAttribute("NvNoTone", true)
	local tileCorner = createInstance("UICorner", { Parent = thumbTile, CornerRadius = radius })
	local thumbNote = K.icon(thumbTile, "note", 22, 0, 0, K.SUBTLE)
	thumbNote.AnchorPoint = Vector2.new(0.5, 0.5)
	thumbNote.Position = UDim2.fromScale(0.5, 0.5)
	thumbNote.ImageTransparency = 1
	thumbNote.ZIndex = 154
	local topShade = createInstance("Frame", {
		Parent = pnl,
		Name = "TopShade",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, top + 30),
		ZIndex = 153,
	})
	topShade:SetAttribute("NvNoTone", true)
	createInstance("UICorner", { Parent = topShade, CornerRadius = radius })
	local topGrad = createInstance("UIGradient", { Parent = topShade, Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1)}) })
	topShade.Visible = false
	local dimmer = createInstance("Frame", {
		Parent = pnl,
		Name = "Dim",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, artH),
		ZIndex = 153,
	})
	dimmer:SetAttribute("NvNoTone", true)
	local dimCorner = createInstance("UICorner", { Parent = dimmer, CornerRadius = radius })
	local dimGrad = createInstance("UIGradient", { Parent = dimmer, Rotation = 90, Transparency = FADE })
	local stage = createInstance("Frame", {
		Parent = body,
		Name = "Stage",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, CH),
		ZIndex = 21,
	})
	local note = K.icon(stage, "note", 44, (BW - 44) / 2, (CH - 44) / 2, K.SUBTLE)
	local clip = createInstance("CanvasGroup", {
		Parent = stage,
		Name = "Lyrics",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 4),
		Size = UDim2.new(1, -32, 1, -8),
		Visible = false,
		ZIndex = 23,
	})
	local flow = _G._nv_lyricFlow.new(clip, {
		font = Enum.Font.GothamBold,
		size = 20,
		color = WHITE,
		align = Enum.TextXAlignment.Left,
		pad = 4,
		gap = 14,
		anchor = 0.3,
		fadeTop = 0.3,
		z = 24,
		scale = function() return pnl.AbsoluteSize.X / math.max(1, pnl.Size.X.Offset) end,
		onSeek = function(t)
			local a = api()
			if a then pcall(a.seek, t) end
		end,
	})
	local status = K.label(stage, "", Enum.Font.GothamBold, 20, WHITE, UDim2.fromOffset(16, 0), UDim2.new(1, -32, 1, 0), Enum.TextXAlignment.Center)
	status.ZIndex = 24
	status.TextTransparency = 0.25

	local y = CH + 16
	local title = K.label(body, "Nothing playing", Enum.Font.GothamBold, 18, C.TEXT, UDim2.fromOffset(2, y), UDim2.new(1, -90, 0, 22))
	local artist = K.label(body, "", Enum.Font.GothamMedium, 14, K.SUBTLE, UDim2.fromOffset(2, y + 25), UDim2.new(1, -90, 0, 18))
	local heartBtn, heartIcon = iconButton(body, "heartline", 22, 36, UDim2.new(1, -56, 0, y + 20), function()
		if apple() then _G._nv_appleMusic.toggleLike() return end
		local sp = _G._nv_spotify
		if sp and spot() then sp.toggleLike() end
	end)
	local moreBtn, moreIcon = iconButton(body, "more", 22, 36, UDim2.new(1, -16, 0, y + 20), openMusic)

	y += 58
	local track = createInstance("Frame", {
		Parent = body,
		Name = "Track",
		Position = UDim2.fromOffset(2, y),
		Size = UDim2.new(1, -4, 0, 5),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 22,
	})
	createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
	local fill = createInstance("Frame", {
		Parent = track,
		Name = "Fill",
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0, 1),
		ZIndex = 23,
	})
	createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
	local seek = createInstance("TextButton", {
		Parent = body,
		Name = "Seek",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(-4, y - 12),
		Size = UDim2.new(1, 8, 0, 28),
		ZIndex = 24,
	})
	local elapsed = K.label(body, "0:00", Enum.Font.GothamMedium, 12, K.SUBTLE, UDim2.fromOffset(2, y + 12), UDim2.fromOffset(60, 16))
	local remain = K.label(body, "-0:00", Enum.Font.GothamMedium, 12, K.SUBTLE, UDim2.new(1, -62, 0, y + 12), UDim2.fromOffset(60, 16), Enum.TextXAlignment.Right)

	y += 58
	local rewBtn, rewIcon = iconButton(body, "rewind", 30, 52, UDim2.new(0.5, -78, 0, y), function() if _G._nv_mp3Prev then task.spawn(_G._nv_mp3Prev) end end)
	local playBtn, playIcon = iconButton(body, "play", 40, 60, UDim2.new(0.5, 0, 0, y), function() if _G._nv_mp3Toggle then task.spawn(_G._nv_mp3Toggle) end end)
	local ffBtn, ffIcon = iconButton(body, "fastforward", 30, 52, UDim2.new(0.5, 78, 0, y), function() if _G._nv_mp3Next then task.spawn(_G._nv_mp3Next) end end)

	y += 48
	local volRow = createInstance("Frame", {
		Parent = body,
		Name = "Volume",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, y),
		Size = UDim2.new(1, 0, 0, 24),
		ZIndex = 22,
	})
	K.icon(volRow, "speakerlow", 16, 2, 4, K.SUBTLE)
	K.icon(volRow, "speaker", 18, BW - 20, 3, K.SUBTLE)
	local function volumeNow()
		local a = api()
		if a and not spot() and not apple() and _cs and type(_cs._mp3Vol) == "number" then return _cs._mp3Vol end
		local s = a and a.sound()
		return s and s.Volume or 0.5
	end
	local vol = _G._nv_appleSlider({
		parent = volRow,
		min = 0, max = 100, value = math.floor(volumeNow() * 100 + 0.5),
		width = UDim.new(1, -64),
		position = UDim2.new(0, 32, 0.5, 0),
		z = 23,
		onChange = function(v)
			local a = api()
			local rel = v / 100
			local s = a and a.sound()
			if s then s.Volume = rel end
			if a and not spot() and not apple() then
				if _cs then _cs._mp3Vol = rel end
				if _G._nv_mp3VolSlider then pcall(_G._nv_mp3VolSlider.setValue, v) end
			end
		end,
	})

	y += 40
	local lyricsBtn, lyricsIcon = iconButton(body, "lyrics", 22, 44, UDim2.fromOffset(22, y + 22))
	lyricsBtn.Name = "LyricsToggle"
	local queueBtn, queueIcon = iconButton(body, "list", 22, 44, UDim2.new(1, -22, 0, y + 22))
	queueBtn.Name = "QueueToggle"
	local devBtn = createInstance("Frame", {
		Parent = body,
		Name = "Device",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(54, y),
		Size = UDim2.new(1, -104, 0, 44),
		ZIndex = 23,
	})
	local devIcon = K.icon(devBtn, "laptop", 18, 6, 13, K.SUBTLE)
	local devName = K.label(devBtn, "This game", Enum.Font.GothamBold, 13, K.SUBTLE, UDim2.fromOffset(32, 0), UDim2.new(1, -36, 1, 0))
	pnl.Size = UDim2.fromOffset(300, (tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34) + 6 + y + 44 + 18)
	pnl:SetAttribute("_nvDesignH", pnl.Size.Y.Offset)
	FULL_H = pnl.Size.Y.Offset
	local full = createInstance("CanvasGroup", {
		Parent = body,
		Name = "Full",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 18),
		Visible = false,
		ZIndex = 21,
	})
	local FULL_KIDS = {stage, volRow, lyricsBtn, queueBtn, devBtn}
	local function group(on)
		if M.grouped == on then return end
		M.grouped = on
		for _, o in FULL_KIDS do o.Parent = on and full or body end
	end
	local artHit = createInstance("TextButton", {
		Parent = stage,
		Name = "ArtHit",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 22,
	})
	local function at(x, py) return UDim2.fromOffset(x - 18, py - top) end
	local thumbHit = createInstance("TextButton", {
		Parent = bar,
		Name = "ThumbHit",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(56, 56),
		Visible = false,
		ZIndex = 160,
	})
	local wave = createInstance("Frame", {
		Parent = body,
		Name = "Wave",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = at(284, 35),
		Size = UDim2.fromOffset(23, 16),
		Visible = false,
		ZIndex = 23,
	})
	local bars = {}
	for i = 1, 5 do
		local b = createInstance("Frame", {
			Parent = wave,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset((i - 1) * 5, 8),
			Size = UDim2.fromOffset(3, 3),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 24,
		})
		b:SetAttribute("NvNoTone", true)
		createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
		bars[i] = {f = b, cur = 0, goal = 0, h = 3, w = 0.55 + 0.45 * ((i * 37) % 10) / 10}
	end
	local miniDev = K.icon(body, "laptop", 20, 0, 0, K.SUBTLE)
	miniDev.AnchorPoint = Vector2.new(0.5, 0.5)
	miniDev.Position = at(274, 130)
	miniDev.ImageTransparency = 1
	miniDev.Visible = false
	local LAYOUT = {
		{cover, "Position", UDim2.fromOffset(16, 16)}, {cover, "Size", UDim2.fromOffset(56, 56)},
		{title, "Position", at(84, 25)}, {title, "Size", UDim2.fromOffset(170, 20)}, {title, "TextSize", 16},
		{artist, "Position", at(84, 46)}, {artist, "Size", UDim2.fromOffset(200, 17)}, {artist, "TextSize", 13},
		{elapsed, "Position", at(16, 86)}, {elapsed, "Size", UDim2.fromOffset(38, 16)}, {elapsed, "TextSize", 11},
		{remain, "Position", at(246, 86)}, {remain, "Size", UDim2.fromOffset(38, 16)}, {remain, "TextSize", 11},
		{track, "Position", at(58, 92)}, {track, "Size", UDim2.fromOffset(184, 4)},
		{seek, "Position", at(54, 82)}, {seek, "Size", UDim2.fromOffset(192, 24)},
		{heartBtn, "Position", at(26, 130)}, {heartBtn, "Size", UDim2.fromOffset(34, 34)}, {heartIcon, "Size", UDim2.fromOffset(20, 20)},
		{rewBtn, "Position", at(94, 130)}, {rewBtn, "Size", UDim2.fromOffset(40, 40)}, {rewIcon, "Size", UDim2.fromOffset(24, 24)},
		{playBtn, "Position", at(150, 130)}, {playBtn, "Size", UDim2.fromOffset(46, 46)}, {playIcon, "Size", UDim2.fromOffset(30, 30)},
		{ffBtn, "Position", at(206, 130)}, {ffBtn, "Size", UDim2.fromOffset(40, 40)}, {ffIcon, "Size", UDim2.fromOffset(24, 24)},
	}
	for _, e in LAYOUT do
		e[4] = e[1][e[2]]
		e[5] = e[4]
	end
	local L = {k = 0}
	local moreBase, moreLyr = moreBtn.Position, UDim2.new(1, -16, 0, 46 - top)
	local stageLyrPos, stageLyrSize = UDim2.fromOffset(0, 84 - top), UDim2.new(1, 0, 0, CH - 24 + top)
	local LYR_AT = {
		[cover] = {Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(56, 56)},
		[title] = {Position = at(84, 24), Size = UDim2.new(1, -140, 0, 22)},
		[artist] = {Position = at(84, 48), Size = UDim2.new(1, -140, 0, 18)},
		[heartBtn] = {Position = UDim2.new(1, -56, 0, 46 - top)},
	}
	local function settleBase()
		local k = L.k
		for _, e in LAYOUT do
			local to = LYR_AT[e[1]] and LYR_AT[e[1]][e[2]]
			e[4] = (to and k > 0) and e[5]:Lerp(to, k) or e[5]
		end
		local r = M.styleR or radius
		M.artR = UDim.new(0, r.Offset + (12 - r.Offset) * k)
		moreBtn.Position = moreBase:Lerp(moreLyr, k)
		stage.Position = UDim2.new():Lerp(stageLyrPos, k)
		stage.Size = UDim2.new(1, 0, 0, CH):Lerp(stageLyrSize, k)
		clip.Position = UDim2.fromOffset(math.floor(16 - 14 * k + 0.5), 4)
		clip.Size = UDim2.new(1, math.floor(-32 + 28 * k + 0.5), 1, -8)
	end
	local MORPH = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	M.value = createInstance("NumberValue", { Parent = pnl, Name = "MiniMorph", Value = 0 })
	local pScale = pnl:FindFirstChildOfClass("UIScale")
	local function fadeTo(inst, prop, v)
		if _G._nv_frameFadeRest then pcall(_G._nv_frameFadeRest, pnl, inst, prop, v) else inst[prop] = v end
	end
	local function paintThumb()
		local empty = cover.Image == ""
		local k = math.max(M.k, L.k)
		fadeTo(thumbTile, "BackgroundTransparency", empty and 1 - 0.1 * k or 1)
		fadeTo(thumbNote, "ImageTransparency", empty and 1 - k or 1)
	end
	local function accentNow()
		local c = _G._nv_accent and _G._nv_accent()
		if typeof(c) ~= "Color3" then return WHITE end
		local h, s = c:ToHSV()
		if s < 0.18 then return WHITE end
		return Color3.fromHSV(h, math.min(s, 0.55), 1)
	end
	local function paintSong(dt)
		local goal = accentNow()
		local c = M.col and M.col:Lerp(goal, math.min(1, dt * 5)) or goal
		if math.abs(c.R - goal.R) + math.abs(c.G - goal.G) + math.abs(c.B - goal.B) < 0.003 then c = goal end
		M.col = c
		if fill.BackgroundColor3 ~= c then fill.BackgroundColor3 = c end
		if vol.fill and vol.fill.BackgroundColor3 ~= c then vol.fill.BackgroundColor3 = c end
		if track.BackgroundColor3 ~= WHITE then track.BackgroundColor3 = WHITE end
		if vol.track and vol.track.BackgroundColor3 ~= WHITE then vol.track.BackgroundColor3 = WHITE end
		if lyricsBtn.BackgroundColor3 ~= c then lyricsBtn.BackgroundColor3 = c end
		if queueBtn.BackgroundColor3 ~= c then queueBtn.BackgroundColor3 = c end
		if M.cardCol ~= c then
			M.cardCol = c
			local h, sat = c:ToHSV()
			local k = math.clamp(sat / 0.55, 0, 1)
			M.cardBg = Color3.fromRGB(15, 15, 17):Lerp(Color3.fromHSV(h, 0.4, 0.1), k)
			edge.Color = WHITE:Lerp(c, 0.5)
		end
		if M.cardBg and card.BackgroundColor3 ~= M.cardBg then card.BackgroundColor3 = M.cardBg end
	end
	local scrimKeys, lastOp
	local function applyOpacity()
		local pop = _G._nv_getUiOpacity and _G._nv_getUiOpacity("pop") or 1
		local op = pop * (1 - M.k)
		local clear = _G._nv_glassBlur ~= false
		if lastOp == op and M.clear == clear then return end
		lastOp, M.clear = op, clear
		paintCard(pop, clear)
		for _, l in blurLayers do l.img.ImageTransparency = 1 - (1 - l.base) * op end
		topGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1 - 0.5 * op), NumberSequenceKeypoint.new(1, 1)})
		if scrimKeys then
			local kps = {}
			for i, k in scrimKeys do kps[i] = NumberSequenceKeypoint.new(k[1], 1 - (1 - k[2]) * op) end
			scrimGrad.Transparency = NumberSequence.new(kps)
		end
	end
	do
		local artFrac = math.clamp(artH / pnl.Size.Y.Offset, 0.2, 0.95)
		local blurKeys = {NumberSequenceKeypoint.new(0, 1)}
		for i = 0, 10 do
			local u = i / 10
			blurKeys[#blurKeys + 1] = NumberSequenceKeypoint.new(artFrac * (0.3 + 0.62 * u), 1 - u * u * (3 - 2 * u))
		end
		blurKeys[#blurKeys + 1] = NumberSequenceKeypoint.new(math.min(0.97, artFrac + 0.06), 0.55)
		blurKeys[#blurKeys + 1] = NumberSequenceKeypoint.new(math.min(0.98, artFrac + 0.16), 1)
		blurKeys[#blurKeys + 1] = NumberSequenceKeypoint.new(1, 1)
		local blurFade = NumberSequence.new(blurKeys)
		for _, l in blurLayers do l.fade.Transparency = blurFade end
		scrimKeys = {{0, 0.755}, {artFrac * 0.6, 0.755}, {artFrac, 0.6}, {math.min(0.98, artFrac + 0.16), 0.86}, {1, 0.9}}
		applyOpacity()
	end
	local function morph(k, layoutOnly)
		M.k = k
		for _, e in LAYOUT do
			local from, to = e[4], e[3]
			if type(from) == "number" then
				e[1][e[2]] = math.floor(from + (to - from) * k + 0.5)
			else
				e[1][e[2]] = from:Lerp(to, k)
			end
		end
		local r = UDim.new(M.artR.Scale * (1 - k), M.artR.Offset + (10 - M.artR.Offset) * k)
		coverCorner.CornerRadius = r
		tileCorner.CornerRadius = r
		if not M.full then
			coverFade.Transparency = SOLID_ART
		elseif k <= 0 then
			coverFade.Transparency = FADE
		else
			local kps = {}
			for i, kp in fadeKeys do kps[i] = NumberSequenceKeypoint.new(kp.Time, kp.Value * (1 - k)) end
			coverFade.Transparency = NumberSequence.new(kps)
		end
		local h = math.floor(FULL_H + (MINI_H - FULL_H) * k + 0.5)
		if M.x and not layoutOnly then
			local span = (M.mini and 1 or 0) - M.k0
			local p = span ~= 0 and math.clamp((k - M.k0) / span, 0, 1) or 1
			local sc = pScale and pScale.Scale or 1
			if sc <= 0 then sc = 1 end
			pnl.Size = UDim2.fromOffset(pnl.Size.X.Offset, h)
			pnl.Position = UDim2.fromOffset(M.x, M.top0 + (M.top1 - M.top0) * p + h * pnl.AnchorPoint.Y * sc)
		end
		local out = math.clamp(k * 1.8, 0, 1)
		group(k > 0)
		full.GroupTransparency = out
		full.Visible = k > 0 and out < 0.999
		fadeTo(moreIcon, "ImageTransparency", out)
		moreBtn.Visible = out < 0.999
		local a = k >= 1 and 1 or math.clamp((k - 0.55) / 0.45, 0, 1)
		M.a = a
		wave.Visible = a > 0
		miniDev.Visible = a > 0
		for _, b in bars do fadeTo(b.f, "BackgroundTransparency", 1 - a) end
		fadeTo(miniDev, "ImageTransparency", 1 - a)
		paintThumb()
		applyOpacity()
	end
	M.value.Changed:Connect(function(v) pcall(morph, v) end)
	local function applyStyle()
		local full = _G._nv_playerArtBlur == true
		M.full = full
		M.styleR = full and radius or UDim.new(0, 22)
		local pos = full and UDim2.new() or UDim2.fromOffset(14, 14)
		local size = full and UDim2.new(1, 0, 0, artH) or UDim2.fromOffset(pnl.Size.X.Offset - 28, top + CH - 16)
		for _, e in LAYOUT do
			if e[1] == cover and e[2] == "Position" then e[5] = pos end
			if e[1] == cover and e[2] == "Size" then e[5] = size end
		end
		dimmer.Position, dimmer.Size = pos, size
		dimCorner.CornerRadius = M.styleR
		dimGrad.Transparency = full and FADE or SOLID_ART
		settleBase()
		pcall(morph, M.k, true)
	end
	applyStyle()
	for _, d in pnl:GetDescendants() do
		if d:IsA("GuiObject") then d:SetAttribute("NvNoTone", true) end
	end
	pnl.DescendantAdded:Connect(function(d)
		if d:IsA("GuiObject") then d:SetAttribute("NvNoTone", true) end
	end)
	if _G._nv_micro then
		_G._nv_micro.glass(pnl, {from = GLASS_FROM, radius = radius.Offset, inset = 3, enabled = function() return _G._nv_glassBlur ~= false end})
	end
	local function setMini(on)
		if M.mini == on then return end
		M.mini = on
		thumbHit.Visible = on
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local sc = pScale and pScale.Scale or 1
		if sc <= 0 then sc = 1 end
		local p, goal = pnl.Position, on and MINI_H or FULL_H
		local top0 = p.Y.Scale * vp.Y + p.Y.Offset - pnl.Size.Y.Offset * pnl.AnchorPoint.Y * sc
		M.x = p.X.Scale * vp.X + p.X.Offset
		M.top0 = top0
		M.top1 = math.max(8, math.min(top0, vp.Y - 8 - goal * sc))
		M.k0 = M.k
		pnl:SetAttribute("_nvDesignH", goal)
		pnl:SetAttribute("_nvMinAnim", true)
		M.tok = (M.tok or 0) + 1
		local tok = M.tok
		tween(M.value, MORPH, {Value = on and 1 or 0})
		task.delay(MORPH.Time + 0.05, function()
			if M.tok == tok and pnl.Parent then pnl:SetAttribute("_nvMinAnim", nil) end
		end)
	end
	artHit.Activated:Connect(function() setMini(true) end)
	thumbHit.Activated:Connect(function() setMini(false) end)
	local function stepMini(dt)
		if M.a <= 0 then return end
		M.acc += dt
		local reroll = M.acc >= 0.11
		if reroll then M.acc = 0 end
		local playing = _G._nv_mp3IsPlaying == true
		for _, b in bars do
			if reroll then b.goal = playing and (0.15 + 0.85 * math.random() * b.w) or 0 end
			b.cur += (b.goal - b.cur) * math.min(1, dt * (b.goal > b.cur and 22 or 9))
			local bh = math.floor(3 + 13 * b.cur + 0.5)
			if b.h ~= bh then b.h = bh; b.f.Size = UDim2.fromOffset(3, bh) end
			if b.f.BackgroundColor3 ~= M.col then b.f.BackgroundColor3 = M.col end
		end
	end

	local P = {view = "art", name = nil, art = {}, qSig = nil}
	local function paintToggle(btn, icon, on)
		icon.ImageColor3 = on and WHITE or K.SUBTLE
		tween(btn, QUICK, {BackgroundTransparency = on and 0.88 or 1})
	end
	local function paintViews()
		paintToggle(lyricsBtn, lyricsIcon, P.view == "lyrics")
		paintToggle(queueBtn, queueIcon, P.view == "queue")
	end
	lyricsBtn.Activated:Connect(function()
		P.view = P.view == "lyrics" and "art" or "lyrics"
		paintViews()
	end)
	queueBtn.Activated:Connect(function()
		if P.view == "queue" then
			P.view = P.before or "art"
		else
			P.before = P.view
			P.view = "queue"
		end
		P.qSig = nil
		paintViews()
	end)
	paintViews()
	local qList = createInstance("ScrollingFrame", {
		Parent = stage,
		Name = "Queue",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(1, 0, 1, -12),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 24,
	})
	createInstance("UIListLayout", { Parent = qList, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
	if _G._nv_scrollFade then pcall(_G._nv_scrollFade, qList) end
	local function queueItems(a, sp)
		local out = {}
		if sp then
			for _, t in _G._nv_spotify.queueList or {} do out[#out + 1] = {title = t.title, artist = t.artist} end
			return out
		end
		local q, idx, lib = a.queue(), a.index(), a.library and a.library() or a.tracks()
		local pos
		for k, v in q do if v == idx then pos = k break end end
		local count = pos and #q - 1 or #q
		for k = 1, math.min(count, 30) do
			local qi = pos and q[((pos + k - 1) % #q) + 1] or q[k]
			local t = lib[qi]
			if t then
				local title, artist = splitName(t.name)
				out[#out + 1] = {title = title, artist = artist ~= "" and artist or "SoundCloud", index = qi}
			end
		end
		return out
	end
	local function fillQueue(a, sp)
		local items = queueItems(a, sp)
		local sig = {}
		for _, it in items do sig[#sig + 1] = it.title end
		sig = table.concat(sig, "|")
		if sig == P.qSig then return end
		P.qSig = sig
		for _, c in qList:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end
		if #items == 0 then
			local l = K.label(qList, sp and "Spotify has nothing queued right now." or "Nothing else is queued.", Enum.Font.GothamBold, 14, WHITE, UDim2.new(), UDim2.new(1, 0, 0, 120), Enum.TextXAlignment.Center)
			l.TextTransparency = 0.25
			l.TextWrapped = true
			return
		end
		local cap = K.label(qList, sp and "Up next on Spotify" or "Up next", Enum.Font.GothamBold, 12, WHITE, UDim2.new(), UDim2.new(1, 0, 0, 22))
		cap.TextTransparency = 0.35
		cap.LayoutOrder = 0
		for i, it in items do
			local row = K.row(qList, 0, 44, it.title, it.artist)
			row.LayoutOrder = i
			if it.index then
				row.MouseButton1Click:Connect(function()
					local a2 = api()
					if a2 then task.spawn(a2.play, it.index) end
				end)
			end
		end
	end
	local DEV_ICON = {Computer = "laptop", Smartphone = "phone", Speaker = "devspeaker", TV = "tv", CastVideo = "tv", CastAudio = "devspeaker", AVR = "devspeaker"}
	local function fillLyrics(data)
		flow.set(data)
		P.data = flow.count() > 0 and data or nil
	end

	local dragging, dragRel = false, 0
	local function relAt(x) return math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1) end
	seek.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then dragging = true; dragRel = relAt(input.Position.X) end
	end)
	local moveConn = userInputService.InputChanged:Connect(function(input)
		local t = input.UserInputType
		if dragging and (t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch) then dragRel = relAt(input.Position.X) end
	end)
	local endConn = userInputService.InputEnded:Connect(function(input)
		local t = input.UserInputType
		if dragging and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then
			dragging = false
			local a = api()
			local s = a and a.sound()
			if s and a.index() > 0 and (s.TimeLength or 0) > 0 then pcall(a.seek, dragRel * s.TimeLength) end
		end
	end)

	local slowAt = 0
	local function slow(a, cur, idx, sp)
		local name = cur and cur.name or nil
		if name then
			local t, ar = splitName(name)
			if title.Text ~= t then title.Text = t end
			local sub = ar ~= "" and ar or ((sp and "Spotify") or (apple() and "Apple Music") or "SoundCloud")
			if artist.Text ~= sub then artist.Text = sub end
		else
			title.Text = "Nothing playing"
			artist.Text = (sp and "Play something in Spotify") or (apple() and "Play something in Apple Music") or "Pick a song in the Music tab"
		end
		local asset
		if name and _G._nv_musicTrackArt then
			local ok, out = pcall(_G._nv_musicTrackArt, idx)
			if ok and type(out) == "string" and out ~= "" then asset = out end
			if not asset and not P.art[name] and _G._nv_mp3EnsureArt then
				P.art[name] = true
				pcall(_G._nv_mp3EnsureArt, name, function() end)
			end
		end
		local full = _G._nv_playerArtBlur == true
		if full ~= M.full then applyStyle() end
		local spread = full and asset or nil
		if blur.Visible ~= (spread ~= nil) or (spread and blurLayers[1].img.Image ~= spread) then pcall(applyBlur, spread, name, sp) end
		scrim.Visible = full and asset ~= nil
		topShade.Visible = full and asset ~= nil
		applyOpacity()
		if cover.Image ~= (asset or "") then
			cover.Image = asset or ""
			cover.ImageTransparency = 1
			tween(cover, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {ImageTransparency = 0})
			paintThumb()
		end
		note.Visible = asset == nil and P.view ~= "queue" and P.view ~= "lyrics"
		_G._nv_setIcon(playIcon, _G._nv_mp3IsPlaying == true and "pause" or "play")
		local am = apple()
		heartBtn.Visible = sp or am
		lyricsBtn.Visible = true
		local liker = (sp and _G._nv_spotify) or (am and _G._nv_appleMusic) or nil
		if liker then _G._nv_setIcon(heartIcon, liker.isLiked() and "heart" or "heartline") end
		local dev = (sp and _G._nv_spotify.st.device) or (am and "Music on this Mac") or nil
		local devText = dev or (sp and "No device" or "This game")
		if devName.Text ~= devText or P.devW ~= devBtn.AbsoluteSize.X then
			devName.Text = devText
			P.devW = devBtn.AbsoluteSize.X
			local frameW = devBtn.Size.X.Offset + BW * devBtn.Size.X.Scale
			local w = math.min(game:GetService("TextService"):GetTextSize(devText, 13, Enum.Font.GothamBold, Vector2.new(1000, 44)).X + 2, frameW - 32)
			local x = math.max(0, math.floor((frameW - (24 + w)) / 2))
			devIcon.Position = UDim2.fromOffset(x, 13)
			devName.Position = UDim2.fromOffset(x + 24, 0)
			devName.Size = UDim2.new(0, w, 1, 0)
		end
		local devKind = (sp and (DEV_ICON[_G._nv_spotify.st.deviceKind or ""] or "laptop")) or (am and "laptop") or "game"
		_G._nv_setIcon(devIcon, devKind)
		_G._nv_setIcon(miniDev, devKind)
		if not vol.dragging() then vol.set(math.floor(volumeNow() * 100 + 0.5)) end
		if P.view == "queue" then pcall(fillQueue, a, sp) end
		local want = P.view == "lyrics" and name or nil
		if want ~= P.name then
			P.name = want
			fillLyrics(nil)
			P.loading = want ~= nil
			if want and _G._nv_lyrics then
				local t, ar = splitName(want)
				local s = a.sound()
				_G._nv_lyrics.get(ar, t, s and s.TimeLength or 0, function(data)
					if P.name ~= want then return end
					P.loading = false
					fillLyrics(data)
					P.none = P.data == nil
				end)
			end
		end
	end
	local conn
	conn = runService.RenderStepped:Connect(function(dt)
		if not pnl.Parent then conn:Disconnect() moveConn:Disconnect() endConn:Disconnect() return end
		if not pnl.Visible then return end
		if surf and surf.Visible then surf.Visible = false end
		local glow = pnl:FindFirstChild("AccentGlow")
		if glow and glow.Enabled then glow.Enabled = false end
		local fadeNow = math.clamp(title.TextTransparency, 0, 1)
		if clip.GroupTransparency ~= fadeNow then clip.GroupTransparency = fadeNow end
		local a = api()
		local sp = spot()
		local idx = a and a.index() or 0
		local list = a and a.tracks() or {}
		local cur = idx > 0 and list[idx] or nil
		local now = os.clock()
		if now - slowAt > 0.25 then
			slowAt = now
			pcall(slow, a, cur, idx, sp)
		end
		local s = a and a.sound()
		local pos, len = 0, 0
		if s and cur then len = s.TimeLength or 0; pos = s.TimePosition or 0 end
		local rel = len > 0 and math.clamp(pos / len, 0, 1) or 0
		if dragging then rel = dragRel; pos = rel * len end
		fill.Size = UDim2.fromScale(rel, 1)
		paintSong(dt)
		if M.k > 0 then stepMini(dt) end
		local e, r = fmt(pos), "-" .. fmt(len - pos)
		if elapsed.Text ~= e then elapsed.Text = e end
		if remain.Text ~= r then remain.Text = r end
		local showLyrics = P.view == "lyrics" and P.data ~= nil and flow.count() > 0
		clip.Visible = showLyrics
		local showQueue = P.view == "queue"
		if qList.Visible ~= showQueue then qList.Visible = showQueue end
		local hitOn = not M.mini and not showQueue
		if artHit.Visible ~= hitOn then artHit.Visible = hitOn end
		local statusText = ""
		if P.view == "lyrics" and P.name and P.loading then statusText = "Loading lyrics..."
		elseif P.name and P.none then statusText = "" end
		if status.Text ~= statusText then status.Text = statusText end
		local lyrGoal = (not M.full and not M.mini and (showLyrics or showQueue)) and 1 or 0
		if L.k ~= lyrGoal then
			L.k += (lyrGoal - L.k) * (1 - math.exp(-dt * 9))
			if math.abs(L.k - lyrGoal) < 0.004 then L.k = lyrGoal end
			settleBase()
			pcall(morph, M.k, true)
		end
		local dim = showQueue and 0.45 or ((showLyrics or statusText ~= "") and 0.75 or 1)
		if cover.Image == "" or M.mini or L.k > 0 then dim = 1 end
		dim = 1 - (1 - dim) * (_G._nv_getUiOpacity and _G._nv_getUiOpacity("pop") or 1)
		if P.dim ~= dim then P.dim = dim; tween(dimmer, QUICK, {BackgroundTransparency = dim}) end
		if not showLyrics or M.mini then return end
		flow.step(dt, pos, len)
	end)
	pcall(function() _nvL.applyThemeTo(pnl) end)
end
