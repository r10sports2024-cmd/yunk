return function(env)
local C = env.C
local _isMobile = env._isMobile
local _nvL = env._nvL
local _nvN = env._nvN
local createInstance = env.createInstance
local players = env.players
local screen = env.screen
local sfx = env.sfx
local tween = env.tween
local NotifyContainer = createInstance("Frame", { Parent = screen })
NotifyContainer.Name = "NotifyContainer"
NotifyContainer.Size = UDim2.new(0, 300, 1, -16)
NotifyContainer.Position = UDim2.new(1, -16, 0, 16)
NotifyContainer.AnchorPoint = Vector2.new(1, 0)
NotifyContainer.BackgroundTransparency = 1
NotifyContainer.ZIndex = 200
if _isMobile then createInstance("UIScale", { Parent = NotifyContainer, Scale = 0.78 }) end

local NotifyLayout = createInstance("UIListLayout", {
  Parent = NotifyContainer,
  SortOrder = Enum.SortOrder.LayoutOrder,
  VerticalAlignment = Enum.VerticalAlignment.Top,
  Padding = UDim.new(0, 8),
})

local _nvNotifSeq = 0
NotifyContainer.ChildAdded:Connect(function(ch)
	if not ch:IsA("GuiObject") then return end
	local skipX = false
	pcall(function()
		if ch:GetAttribute("_nvXNotify") == true then skipX = true end
	end)
	if skipX then return end
	if (tonumber(ch.LayoutOrder) or 0) < 10000 then
		_nvNotifSeq = _nvN(_nvNotifSeq) + 1
		ch.LayoutOrder = 10000 + _nvNotifSeq
	end
end)

local _nvToast = {list = {}, GAP = 10, MAX = 4, MIN_W = 260, MAX_W = 420, TEXT_X = 58, PAD_R = 18, MS = _isMobile and 0.78 or 1}
do
	local T = _nvToast
	local SUBTLE = Color3.fromRGB(150, 150, 156)
	T.SUBTLE = SUBTLE
	T.ts = game:GetService("TextService")
	T.tints = {
		blue = {Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
		purple = {Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
		teal = {Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
		orange = {Color3.fromRGB(62, 36, 16), Color3.fromRGB(255, 150, 50)},
		red = {Color3.fromRGB(62, 20, 24), Color3.fromRGB(255, 96, 96)},
		yellow = {Color3.fromRGB(56, 46, 12), Color3.fromRGB(245, 197, 66)},
		gray = {Color3.fromRGB(44, 44, 48), Color3.fromRGB(235, 235, 238)},
	}
	T.cats = {
		{"red", "prohibited", {"error", "fail", "invalid", "not found", "couldn", "cannot", "can't", "unable", "denied", "missing", "kicked", "blocked"}},
		{"purple", "note", {"music", "song", "playlist", "audio", "volume", "sound"}},
		{"teal", "discord", {"discord"}},
		{"blue", "people", {"friend", "player", "joined", "whisper", "chat", "profile", "group"}},
		{"purple", "code", {"script", "execute", "autoexec", "autoexecute", "loadstring"}},
		{"blue", "goto", {"waypoint", "teleport", "goto", "pathfind", "rejoin", "server", "hop", "coords"}},
		{"blue", "eye", {"esp", "spectate", "view", "x-ray", "xray", "camera", "freecam"}},
		{"orange", "flash", {"fly", "speed", "walk", "jump", "fling", "noclip", "spin", "gravity", "reach", "aimbot", "superfly", "airwalk"}},
		{"yellow", "sparkle", {"tutorial", "reminder", "tip", "hint", "notice", "welcome", "updated"}},
		{"gray", "settings", {"setting", "settings", "theme", "bind", "binds", "keybind", "prefix", "config", "interface", "layout"}},
		{"teal", "check", {"copied", "enabled", "success", "loaded", "saved", "added", "done", "on"}},
		{"gray", "toggle", {"disabled", "stopped", "removed", "off", "cleared"}},
	}
	function T.match(s, kw)
		local p = kw:gsub("%p", "%%%0")
		if #kw <= 3 then return s:find("%f[%w]" .. p .. "%f[%W]") ~= nil end
		return s:find("%f[%w]" .. p) ~= nil
	end
	function T.pick(title, text)
		local t, b = string.lower(title), string.lower(text)
		local both = t .. " " .. b
		for _, kw in T.cats[1][3] do
			if T.match(both, kw) then return T.cats[1][1], T.cats[1][2] end
		end
		for _, src in {t, b} do
			for n = 2, #T.cats do
				for _, kw in T.cats[n][3] do
					if T.match(src, kw) then return T.cats[n][1], T.cats[n][2] end
				end
			end
		end
		return "gray", "sparkle"
	end
	function T.icon(iconId)
		if type(iconId) == "string" and iconId ~= "" then
			if iconId:find("://") or iconId:sub(1, 3) == "rbx" then return iconId, nil end
			return nil, iconId
		elseif tonumber(iconId) then
			return "rbxassetid://" .. tostring(iconId), nil
		end
		return nil, nil
	end
	function T.gui()
		if T.holder and T.holder.Parent and T.sg and T.sg.Parent then return T.holder end
		local s = createInstance("ScreenGui", {
			Name = "NV_Toasts",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 58,
		})
		if _G._nv_stealthParent then
			_G._nv_stealthParent(s)
		else
			pcall(function() s.Parent = game:GetService("CoreGui") end)
		end
		local h = createInstance("Frame", {
			Parent = s,
			Name = "Stack",
			Size = UDim2.fromScale(1 / T.MS, 1 / T.MS),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
		})
		if T.MS ~= 1 then createInstance("UIScale", { Parent = h, Scale = T.MS }) end
		T.sg, T.holder = s, h
		return h
	end
	function T.base()
		local s = 1
		pcall(function() s = tonumber(_G._getScale and _G._getScale()) or 1 end)
		return math.floor(24 + 52 * s + 14 + 0.5) / T.MS
	end
	function T.accent()
		local c = _G._nv_themeColor
		if typeof(c) ~= "Color3" then return Color3.fromRGB(242, 242, 244), T.tints.gray[1] end
		local h, s, v = c:ToHSV()
		return Color3.fromHSV(h, math.min(s, 0.72), math.max(v, 0.9)), Color3.fromHSV(h, math.min(s, 0.75), 0.24)
	end
	function T.width(s, size, font)
		if s == "" then return 0 end
		local ok, v = pcall(function() return T.ts:GetTextSize(s, size, font, Vector2.new(4000, 400)).X end)
		return ok and v or #s * size * 0.55
	end
	function T.build(spec)
		local holder = T.gui()
		local o = {hovered = false, gone = false}
		local title = tostring(spec.title or "Yunk")
		local text = tostring(spec.text or "")
		local plain = (title:gsub("<[^>]+>", ""))
		local actions = type(spec.actions) == "table" and spec.actions or nil
		local side = T.TEXT_X + T.PAD_R + (spec.closable and 30 or 0) + (actions and #actions * 36 or 0)
		local widest = math.max(T.width(plain, 13, Enum.Font.GothamBold), T.width(text, 12, Enum.Font.GothamMedium),
			spec.footer and T.width(spec.footer, 11, Enum.Font.GothamBold) or 0,
			spec.reserve and T.width(spec.reserve, 12, Enum.Font.GothamMedium) or 0)
		local textW = math.clamp(math.ceil(widest) + 4, T.MIN_W - side, T.MAX_W - side)
		local lh, lines = 14, 0
		if text ~= "" then
			lines = 1
			pcall(function()
				lh = math.max(T.ts:GetTextSize("Ag", 12, Enum.Font.GothamMedium, Vector2.new(400, 200)).Y, 12)
				local h = T.ts:GetTextSize(text, 12, Enum.Font.GothamMedium, Vector2.new(textW, 4000)).Y
				lines = math.clamp(math.floor(h / lh + 0.5), 1, 2)
			end)
		end
		local footH = (spec.footer and 18 or 0) + (spec.bar and 11 or 0)
		local contentH = 16 + (lines > 0 and (3 + lines * lh) or 0) + footH
		local W, H = side + textW, math.max(58, contentH + 24)
		local top = math.floor((H - contentH) / 2)
		o.W, o.H = W, H

		local f = createInstance("CanvasGroup", {
			Name = "Toast",
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			ZIndex = 10,
			Size = UDim2.fromOffset(math.min(W, 132), 30),
			Position = UDim2.new(0.5, 0, 1, -(T.base() - 46)),
			Parent = holder,
		})
		_G._nv_glass(f, 15)
		if _G._nv_fx then pcall(_G._nv_fx.attach, f, 15, { waves = false, line = false, strength = 0.9 }) end
		if _G._nv_themeToast then pcall(_G._nv_themeToast, f) end
		o.frame = f
		o.corners = {}
		for _, d in f:GetDescendants() do
			if d:IsA("UICorner") then table.insert(o.corners, d) end
		end

		local b = createInstance("CanvasGroup", {
			Parent = f,
			Name = "Content",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 5,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(W, H),
			GroupTransparency = 1,
		})
		o.body = b

		local tint = T.tints[spec.tint or "gray"] or T.tints.gray
		local tile = createInstance("Frame", {
			Parent = b,
			Name = "Tile",
			Size = UDim2.fromOffset(34, 34),
			Position = UDim2.fromOffset(12, math.floor((H - 34) / 2)),
			BackgroundColor3 = tint[1],
			BorderSizePixel = 0,
			ZIndex = 6,
		})
		createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(1, 0) })
		local rim = createInstance("UIStroke", {
			Parent = tile,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.new(1, 1, 1),
			Transparency = 0.9,
			Thickness = 1,
		})
		local img = createInstance("ImageLabel", {
			Parent = tile,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 7,
		})
		if spec.spinner then
			local SWEEP = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.14, 0.28),
				NumberSequenceKeypoint.new(0.32, 0.86),
				NumberSequenceKeypoint.new(1, 0.86),
			})
			rim.Transparency = 1
			local ring = createInstance("Frame", {
				Parent = tile,
				Name = "Ring",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(20, 20),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 8,
			})
			createInstance("UICorner", { Parent = ring, CornerRadius = UDim.new(1, 0) })
			o.ring = createInstance("UIStroke", {
				Parent = ring,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.new(1, 1, 1),
				Thickness = 2,
			})
			pcall(function() o.ring.BorderStrokePosition = Enum.BorderStrokePosition.Center end)
			o.sweep = createInstance("UIGradient", { Parent = o.ring, Rotation = 90, Transparency = SWEEP })
			o.sweepSeq = SWEEP
			o.dot = createInstance("Frame", {
				Parent = tile,
				Name = "Dot",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 7,
			})
			createInstance("UICorner", { Parent = o.dot, CornerRadius = UDim.new(1, 0) })
			o.dotScale = createInstance("UIScale", { Parent = o.dot, Scale = 0 })
			o.tileScale = createInstance("UIScale", { Parent = tile, Scale = 1 })
			o.glyphScale = createInstance("UIScale", { Parent = img, Scale = 0.5 })
			o.glyphGrad = createInstance("UIGradient", {
				Parent = img,
				Offset = Vector2.new(-0.6, 0),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.42, 0),
					NumberSequenceKeypoint.new(0.58, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			pcall(function()
				o.tileGlow = createInstance("UIShadow", {
					Parent = tile,
					Name = "Glow",
					Color = Color3.new(1, 1, 1),
					BlurRadius = UDim.new(0, 10),
					Transparency = 0.86,
					ZIndex = -1,
				})
			end)
			img.Size = UDim2.fromOffset(20, 20)
			img.ImageTransparency = 1
			img.ZIndex = 9
			_G._nv_lazyFluent(img, "check")
			o.tile, o.glyph = tile, img
		elseif spec.image then
			if (tonumber(spec.iconPx) or 0) >= 30 then
				img.Size = UDim2.fromScale(1, 1); img.ScaleType = Enum.ScaleType.Crop
				createInstance("UICorner", { Parent = img, CornerRadius = UDim.new(1, 0) })
			else
				img.Size = UDim2.fromOffset(20, 20)
			end
			img.ImageColor3 = Color3.new(1, 1, 1); img.Image = spec.image
		else
			img.Size = UDim2.fromOffset(18, 18); img.ImageColor3 = tint[2]
			_G._nv_lazyFluent(img, spec.fluent or "sparkle")
		end

		local function label(value, font, size, color, y, h)
			local l = createInstance("TextLabel", {
				Parent = b,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Font = font,
				TextSize = size,
				TextColor3 = color,
				Text = value,
				Position = UDim2.fromOffset(T.TEXT_X, y),
				Size = UDim2.fromOffset(textW, h),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 8,
			})
			return l
		end
		o.title = label(title, Enum.Font.GothamBold, 13, C.TEXT, top, 16)
		o.title.RichText = true
		if lines > 0 then
			o.desc = label(text, Enum.Font.GothamMedium, 12, SUBTLE, top + 19, lines * lh + 2)
			o.desc.TextWrapped = true
		end

		local hit = createInstance("TextButton", {
			Parent = b,
			Name = "Hit",
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10,
		})
		o.hit = hit
		hit.MouseEnter:Connect(function()
			o.hovered = true
			tween(hit, TweenInfo.new(0.18), {BackgroundTransparency = 0.97})
		end)
		hit.MouseLeave:Connect(function()
			o.hovered = false
			tween(hit, TweenInfo.new(0.22), {BackgroundTransparency = 1})
		end)
		hit.Activated:Connect(function()
			if o.gone then return end
			if o.onClick then o.onClick() else T.dismiss(o) end
		end)

		if spec.footer then
			local fb = createInstance("TextButton", {
				Parent = b,
				Name = "Footer",
				Text = spec.footer,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = SUBTLE,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.fromOffset(T.TEXT_X, top + contentH - 14),
				Size = UDim2.fromOffset(textW, 14),
				ZIndex = 12,
			})
			o.footer = fb
		end
		if spec.bar then
			local track = createInstance("Frame", {
				Parent = b,
				Name = "Track",
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.91,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(T.TEXT_X, top + contentH - 3),
				Size = UDim2.fromOffset(textW, 3),
				ZIndex = 8,
			})
			createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
			local fill = createInstance("Frame", {
				Parent = track,
				Name = "Fill",
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 9,
			})
			createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
			local grad = createInstance("UIGradient", { Parent = fill })
			pcall(function()
				o.fillGlow = createInstance("UIShadow", {
					Parent = fill,
					Name = "Glow",
					Color = Color3.new(1, 1, 1),
					BlurRadius = UDim.new(0, 6),
					Transparency = 0.8,
					ZIndex = -1,
				})
			end)
			o.track, o.fill, o.fillGrad = track, fill, grad
		end
		if spec.closable then
			local cb = createInstance("TextButton", {
				Parent = b,
				Name = "Close",
				Text = "",
				AutoButtonColor = false,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(24, 24),
				Position = UDim2.fromOffset(W - 14 - 24, math.floor((H - 24) / 2)),
				ZIndex = 12,
			})
			local ci = createInstance("ImageLabel", {
				Parent = cb,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(13, 13),
				ImageColor3 = SUBTLE,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 13,
			})
			_G._nv_lazyFluent(ci, "clear")
			cb.MouseEnter:Connect(function()
				tween(ci, TweenInfo.new(0.15), {ImageColor3 = C.TEXT})
			end)
			cb.MouseLeave:Connect(function()
				tween(ci, TweenInfo.new(0.2), {ImageColor3 = SUBTLE})
			end)
			cb.Activated:Connect(function() T.dismiss(o) end)
			o.close = cb
		end
		if actions then
			for i, act in actions do
				local x = W - 14 - 30 - (#actions - i) * 36
				local btn = createInstance("TextButton", {
					Parent = b,
					Name = "Action" .. i,
					Text = "",
					AutoButtonColor = false,
					Size = UDim2.fromOffset(30, 30),
					Position = UDim2.fromOffset(x, math.floor((H - 30) / 2)),
					ZIndex = 12,
				})
				_G._nv_glass(btn, 15, true)
				if _G._nv_fx then pcall(_G._nv_fx.attach, btn, 15, { waves = false, line = false, strength = 0.9 }) end
				local icon = createInstance("ImageLabel", {
					Parent = btn,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(14, 14),
					ImageColor3 = SUBTLE,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 13,
				})
				_G._nv_lazyFluent(icon, act.icon)
				btn.MouseEnter:Connect(function() tween(icon, TweenInfo.new(0.15), {ImageColor3 = C.TEXT}) end)
				btn.MouseLeave:Connect(function() tween(icon, TweenInfo.new(0.2), {ImageColor3 = SUBTLE}) end)
				if _G._nv_pressable then pcall(_G._nv_pressable, btn, 0.9) end
				btn.Activated:Connect(function()
					if o.gone then return end
					if type(act.onClick) == "function" then task.spawn(pcall, act.onClick) end
					T.dismiss(o)
				end)
			end
		end
		if false and spec.timed then
			local track = createInstance("Frame", {
				Parent = b,
				Name = "Progress",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(22, H - 4),
				Size = UDim2.fromOffset(W - 44, 2),
				ZIndex = 9,
			})
			local fill = createInstance("Frame", {
				Parent = track,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.8,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 9,
			})
			createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
			o.bar = fill
		end
		return o
	end
	function T.layout()
		local y = T.base()
		for i, o in T.list do
			o.slot = y
			tween(o.frame, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, 0, 1, -y),
				GroupTransparency = i >= T.MAX and 0.45 or 0,
			})
			y = y + o.H + T.GAP
		end
	end
	function T.push(o)
		local at = 1
		if not o.pinned then
			while T.list[at] and T.list[at].pinned do at += 1 end
		end
		table.insert(T.list, at, o)
		while #T.list > T.MAX do T.dismiss(T.list[#T.list]) end
		T.layout()
		tween(o.frame, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(o.W, o.H)})
		for _, c in o.corners do
			tween(c, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {CornerRadius = UDim.new(0, 20)})
		end
		task.delay(0.12, function()
			if o.gone then return end
			tween(o.body, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {GroupTransparency = 0})
		end)
	end
	function T.dismiss(o)
		if not o or o.gone then return end
		o.gone = true
		for i = #T.list, 1, -1 do
			if T.list[i] == o then table.remove(T.list, i) end
		end
		if o.hit then pcall(function() o.hit.Active = false; o.hit.Visible = false end) end
		if o.frame then pcall(function() o.frame.ZIndex = 1 end) end
		T.layout()
		local f = o.frame
		if not (f and f.Parent) then return end
		local y = (o.slot or T.base()) - 18
		tween(o.body, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {GroupTransparency = 1})
		tween(f, TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(math.min(o.W, 120), 28),
			Position = UDim2.new(0.5, 0, 1, -y),
		})
		tween(f, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.08), {GroupTransparency = 1})
		for _, c in o.corners do
			tween(c, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {CornerRadius = UDim.new(0, 14)})
		end
		task.delay(0.42, function()
			_nvL.discard(f)
		end)
	end
	function T.run(o, duration)
		task.spawn(function()
			local left = duration
			while left > 0 and not o.gone do
				local dt = task.wait()
				if not o.hovered then left = left - dt end
				if o.bar and o.bar.Parent then
					o.bar.Size = UDim2.fromScale(math.clamp(left / duration, 0, 1), 1)
				end
			end
			T.dismiss(o)
		end)
	end
end
_G._nv_toast = _nvToast

do
	local function wrapCopy(fn)
		if type(fn) ~= "function" then return fn end
		return function(value, ...)
			local results = table.pack(fn(value, ...))
			local started = os.clock()
			task.delay(0.12, function()
				if (_G._nv_lastCopyToast or 0) >= started then return end
				local shown = tostring(value or ""):gsub("%s+", " ")
				if #shown > 46 then shown = shown:sub(1, 44) .. "..." end
				pcall(_nvL.notify, "Copied", shown ~= "" and shown or "To your clipboard", {force = true, duration = 2.5, icon = "copy", skipSfx = true})
			end)
			return table.unpack(results, 1, results.n)
		end
	end
	if type(setclipboard) == "function" then setclipboard = wrapCopy(setclipboard) end
	if type(toclipboard) == "function" then toclipboard = wrapCopy(toclipboard) end
end
_nvL.notify = function(title, text, duration, soundId, iconId)
	local forced = type(duration) == "table" and duration.force == true
	if not _nvL.notifEnabled and not forced then return end
	if _G._nvQuietNotify and not forced then return end
	if type(title) == "string" and (tostring(title) .. " " .. tostring(text)):lower():find("copied", 1, true) then _G._nv_lastCopyToast = os.clock() end
	_G._nv_notifySeq = (_G._nv_notifySeq or 0) + 1
	local panelAction = _G._nv_notifyAction
	local brief = panelAction and _G._nv_notifyBrief or nil
	if brief then
		local said = string.lower(tostring(text or ""))
		if said == "" or said:match("^enabled") or said:match("^turned on") or said == "on" then text = brief end
	end
	local opts = {}
	if type(duration) == "table" then
		opts = duration
		duration = opts.duration
		soundId = opts.sound or opts.soundId
		iconId = opts.icon or opts.iconId
	elseif type(duration) == "number" and duration > 60 and soundId == nil and iconId == nil then
		iconId = duration
		duration = nil
	end
	if not opts.skipSfx then
		sfx.notify()
		if _G._nv_haptic then _G._nv_haptic("notify") end
	end
	local requestedDuration = tonumber(duration)
	local customSound = (type(soundId) == "string" and soundId ~= "") and soundId or nil
	local numericSound = tonumber(soundId)
	local iconPx = tonumber(opts.iconSize)
	task.spawn(function()
		task.spawn(function()
			local sid = customSound
			if not sid then
				if opts.skipSfx then return end
				sid = "rbxassetid://" .. tostring(numericSound or 255881176)
			end
			local snd = createInstance("Sound", {
				Name = "YunkNotify",
				SoundId = sid,
				Volume = customSound and 1 or 0.6,
				RollOffMaxDistance = 0,
			})
			pcall(function() snd.Parent = game:GetService("SoundService") end)
			pcall(function() snd:Play() end)
			game:GetService("Debris"):AddItem(snd, customSound and 16 or 4)
		end)
		local T = _nvToast
		local rawTitle = tostring(title or "Yunk")
		local body = text ~= nil and tostring(text) or ""
		local image, fluent = T.icon(iconId)
		local tint, cat = T.pick((rawTitle:gsub("<[^>]+>", "")), body)
		local o = T.build({
			title = rawTitle, text = body, image = image, fluent = fluent or cat, tint = tint,
			iconPx = iconPx, timed = true, actions = panelAction and {panelAction} or nil,
		})
		T.push(o)
		local waitDuration = math.min(math.max((#body * 0.1) + 2.5, 3), 10)
		T.run(o, requestedDuration or waitDuration)
	end)
end

_nvL.xnotify = function(title, text, opts)
	if _G._nvQuietNotify then return end
	opts = type(opts) == "table" and opts or {}
	local persistKey = type(opts.persistKey) == "string" and opts.persistKey ~= "" and opts.persistKey or nil
	local persistFile = persistKey and ("Yunk/xnotify_" .. persistKey .. ".txt") or nil
	local showMute = persistFile ~= nil or opts.dontShowAgain == true
	if persistFile then
		local hidden = false
		pcall(function()
			if isfile and isfile(persistFile) then hidden = true end
		end)
		if hidden then return end
		for _, other in _nvToast.list do
			if other.persistKey == persistKey then return end
		end
	end
	if not _nvL.notifEnabled then return end
	if _G._nv_haptic then _G._nv_haptic("notify") end
	sfx.notify()
	task.spawn(function()
		task.spawn(function()
			local snd = createInstance("Sound", { SoundId = "rbxassetid://255881176", Volume = 0.6, RollOffMaxDistance = 0 })
			pcall(function() snd.Parent = game:GetService("SoundService") end)
			pcall(function() snd:Play() end)
			game:GetService("Debris"):AddItem(snd, 4)
		end)
		local T = _nvToast
		local rawTitle = tostring(title or "Notice")
		local body = text ~= nil and tostring(text) or ""
		local tint, cat = T.pick((rawTitle:gsub("<[^>]+>", "")), body)
		local o = T.build({
			title = rawTitle, text = body, fluent = cat, tint = tint,
			closable = opts.actions == nil, actions = opts.actions,
			footer = showMute and "Don't show this again" or nil,
		})
		if opts.actions then o.onClick = function() end end
		o.persistKey = persistKey
		if type(opts.onClick) == "function" then
			o.onClick = function()
				if o.clicked then return end
				o.clicked = true
				pcall(opts.onClick)
				if type(opts.clickedText) == "string" and opts.clickedText ~= "" then
					local target = o.desc or o.title
					target.Text = opts.clickedText
				end
				task.delay(2.2, function() T.dismiss(o) end)
			end
		end
		if o.footer then
			local fb, muting = o.footer, false
			fb.MouseEnter:Connect(function()
				if o.gone or muting then return end
				tween(fb, TweenInfo.new(0.18), {TextColor3 = C.TEXT})
			end)
			fb.MouseLeave:Connect(function()
				if o.gone or muting then return end
				tween(fb, TweenInfo.new(0.22), {TextColor3 = T.SUBTLE})
			end)
			fb.Activated:Connect(function()
				if o.gone or muting then return end
				muting = true
				if persistFile then
					pcall(function()
						if makefolder and isfolder and not isfolder("Yunk") then makefolder("Yunk") end
						if writefile then writefile(persistFile, "1") end
					end)
				end
				fb.Text = "Won't show this again"
				tween(fb, TweenInfo.new(0.28, Enum.EasingStyle.Quint), {TextColor3 = C.TEXT})
				task.delay(1.85, function() T.dismiss(o) end)
			end)
		end
		T.push(o)
	end)
end
_G.xnotify = _nvL.xnotify

_nvL.progressNotify = function(title, text, opts)
	opts = type(opts) == "table" and opts or {}
	local h = {set = function() end, finish = function() end}
	if not _nvL.notifEnabled or _G._nvQuietNotify then return h end
	if not opts.skipSfx then
		sfx.notify()
		if _G._nv_haptic then _G._nv_haptic("notify") end
	end
	local T = _nvToast
	local o = T.build({
		title = tostring(title or "Yunk"), text = tostring(text or ""),
		spinner = true, bar = true, reserve = opts.reserve,
	})
	o.pinned = true
	o.onClick = function() end
	o.frame.ZIndex = 11
	o.title.RichText = false
	local INDET = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 1),
		NumberSequenceKeypoint.new(0.5, 0.15),
		NumberSequenceKeypoint.new(0.7, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	local SOLID = NumberSequence.new(0)
	local reduce = _G._nv_micro and _G._nv_micro.reduced() or false
	local W, Z = 2 * math.pi / 0.45, reduce and 1 or 0.72
	local function spring(s, goal, dt)
		for _ = 1, 2 do
			s.v += (-W * W * (s.x - goal) - 2 * Z * W * s.v) * dt / 2
			s.x += s.v * dt / 2
		end
		return s.x
	end
	local function outCubic(t)
		t = math.clamp(t, 0, 1)
		return 1 - (1 - t) ^ 3
	end
	local st = {
		spin = 90, wave = 0, shown = 0, frac = nil, mode = nil, done = false,
		tile = {x = 1, v = 0}, dot = {x = 0, v = 0}, glyph = {x = 0.5, v = 0},
	}
	local lastCol
	local conn
	conn = game:GetService("RunService").RenderStepped:Connect(function(dt)
		if not o.frame.Parent then
			conn:Disconnect()
			return
		end
		dt = math.min(dt, 1 / 20)
		local col, base = T.accent()
		if col ~= lastCol then
			lastCol = col
			o.ring.Color = col
			o.dot.BackgroundColor3 = col
			if o.tileGlow then o.tileGlow.Color = col end
			o.tile.BackgroundColor3 = base
			o.glyph.ImageColor3 = base
			o.fill.BackgroundColor3 = col
			if o.fillGlow then o.fillGlow.Color = col end
		end
		local e = st.at and os.clock() - st.at
		if not e then
			st.spin = (st.spin + dt * 225) % 360
			o.sweep.Rotation = st.spin
		elseif not st.settled then
			local close = outCubic(e / 0.34)
			st.spin = (st.spin + dt * 225 * (1 - close)) % 360
			o.sweep.Rotation = st.spin
			if close < 1 then
				local kps = {}
				for i, kp in o.sweepSeq.Keypoints do
					kps[i] = NumberSequenceKeypoint.new(kp.Time, kp.Value * (1 - close))
				end
				o.sweep.Transparency = NumberSequence.new(kps)
			else
				o.sweep.Transparency = SOLID
			end
			o.tileScale.Scale = spring(st.tile, 1, dt)
			o.dotScale.Scale = math.max(0, spring(st.dot, e >= 0.16 and 1 or 0, dt))
			o.ring.Transparency = math.clamp((e - 0.22) / 0.14, 0, 1)
			o.glyphScale.Scale = spring(st.glyph, e >= 0.3 and 1 or 0.5, dt)
			o.glyphGrad.Offset = Vector2.new(-0.6 + 1.2 * outCubic((e - 0.3) / 0.3), 0)
			if e > 1.4 then st.settled = true end
		end
		local mode = st.frac and "fill" or "wave"
		if mode ~= st.mode then
			st.mode = mode
			o.fillGrad.Transparency = mode == "fill" and SOLID or INDET
			o.fillGrad.Offset = Vector2.zero
			if o.fillGlow then o.fillGlow.Enabled = mode == "fill" end
		end
		if mode == "fill" then
			st.shown += (st.frac - st.shown) * (1 - math.exp(-dt * 9))
			o.fill.Size = UDim2.fromScale(st.shown, 1)
		else
			st.wave = (st.wave + dt / 1.6) % 1
			o.fillGrad.Offset = Vector2.new(st.wave * 2 - 1, 0)
			o.fill.Size = UDim2.fromScale(1, 1)
		end
	end)
	function h.set(newText, frac)
		if o.gone or st.done then return end
		if type(newText) == "string" and o.desc then o.desc.Text = newText end
		st.frac = type(frac) == "number" and math.clamp(frac, 0, 1) or nil
	end
	function h.finish(ok, newText)
		if o.gone or st.done then return end
		st.done = true
		if not ok then
			o.pinned = false
			T.dismiss(o)
			return
		end
		st.frac = 1
		st.at = os.clock()
		st.tile.v = reduce and 0 or 0.9
		o.glyph.ImageTransparency = 0
		if _G._nv_haptic then _G._nv_haptic("success") end
		local d = o.desc
		if type(newText) == "string" and d then
			tween(d, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextTransparency = 1})
			task.delay(0.12, function()
				if not d.Parent then return end
				d.Text = newText
				tween(d, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {TextTransparency = 0})
			end)
		end
		local glow = o.tileGlow
		if glow then
			pcall(tween, glow, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Transparency = 0.74})
			task.delay(0.35, function()
				if glow.Parent then pcall(tween, glow, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.82}) end
			end)
		end
		task.delay(1.9, function()
			o.pinned = false
			T.dismiss(o)
		end)
	end
	T.push(o)
	return h
end

local _nvBootEv = createInstance("BindableEvent")
_G._nvBoot = { welcomeDone = false, firstRun = false, discordGate = _G._nvDiscordHoldUi == true }
local function _nvMarkWelcomeDone()
	if _G._nvBoot.welcomeDone then return end
	_G._nvBoot.welcomeDone = true
	pcall(function() _nvBootEv:Fire() end)
end
_G._nvMarkWelcomeDone = _nvMarkWelcomeDone
local function _nvAfterBoot(delayAfter, fn)
	if type(delayAfter) == "function" then
		fn = delayAfter
		delayAfter = 0
	end
	task.spawn(function()
		if not _G._nvBoot.welcomeDone then
			pcall(function() _nvBootEv.Event:Wait() end)
		end
		if type(delayAfter) == "number" and delayAfter > 0 then
			task.wait(delayAfter)
		end
		if type(fn) == "function" then pcall(fn) end
	end)
end
_G._nvAfterBoot = _nvAfterBoot

_nvAfterBoot(6, function()
	local W = _G._nv_windows
	if not (W and _G._nv_saveWindows) then return end
	W.load()
	if #W.pending == 0 then return end
	local names = {}
	for _, e in W.pending do names[#names + 1] = e.title end
	_nvL.xnotify("Restore tabs from previous session?", table.concat(names, ", "), {
		actions = {
			{icon = "check", onClick = function() W.restoreAll() end},
			{icon = "clear", onClick = function()
				W.pending = {}
				W.save()
			end},
		},
	})
end)
task.delay(40, _nvMarkWelcomeDone)

_nvAfterBoot(4.8, function()
	if _G._nvBoot.firstRun then return end
	if type(_nvL.xnotify) ~= "function" then return end
	if _isMobile then
		_nvL.xnotify("Tutorial", "Click the red triangle located on the right of your screen to toggle/hide the menu.", {
			persistKey = "sidebar_toggle_hint",
		})
	else
		_nvL.xnotify("Tutorial", "Click [" .. tostring(_nvL.sidebarKeybind) .. "] to hide/toggle the menu.", {
			persistKey = "sidebar_toggle_hint",
		})
	end
end)

_nvAfterBoot(72, function()
	pcall(function()
		local mobile = false
		pcall(function() mobile = _isMobile == true end)
		if mobile then return end
		if type(_nvL.xnotify) ~= "function" then return end
		local COUNT_FILE = "Yunk/cmdbar_reminder.txt"
		local shown = 0
		pcall(function()
			if type(isfile) == "function" and isfile(COUNT_FILE) and type(readfile) == "function" then
				shown = tonumber(readfile(COUNT_FILE)) or 0
			end
		end)
		if shown >= 2 then return end
		pcall(function()
			if type(makefolder) == "function" then
				if type(isfolder) ~= "function" or not isfolder("Yunk") then
					makefolder("Yunk")
				end
			end
			if type(writefile) == "function" then
				writefile(COUNT_FILE, tostring(shown + 1))
			end
		end)
		local _bind = "F6"
		pcall(function()
			if type(_nvL.cmdBarKeybind) == "string" and _nvL.cmdBarKeybind ~= "" then
				_bind = _nvL.cmdBarKeybind
			end
		end)
	end)
end)


players.PlayerAdded:Connect(function(p)
	if p == _nvL.lp then return end
	task.spawn(function()
		local ok, isFriend = pcall(function()
			return _nvL.lp:IsFriendsWith(p.UserId)
		end)
		if ok and isFriend then
			if _G._nv_islandFriend and _G._nv_islandFriend(p) then return end
			_nvL.notify("Friend Joined", "Your friend " .. p.DisplayName .. " has joined your server.", {
				duration = 5,
				icon = "personheart",
			})
		end
	end)
end)
end
