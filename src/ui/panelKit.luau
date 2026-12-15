return function(env)
local C = env.C
local createInstance = env.createInstance
local tween = env.tween
	local pk = {}
	local WHITE = Color3.new(1, 1, 1)
	local SUBTLE = Color3.fromRGB(150, 150, 156)
	local PILL, INK = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20)
	local OFF = Color3.fromRGB(58, 58, 62)
	local QUICK = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
	pk.SUBTLE, pk.PILL, pk.INK, pk.WHITE = SUBTLE, PILL, INK, WHITE
	pk.TINTS = {
		blue = {Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
		purple = {Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
		teal = {Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
		orange = {Color3.fromRGB(62, 36, 16), Color3.fromRGB(255, 150, 50)},
		red = {Color3.fromRGB(62, 20, 24), Color3.fromRGB(255, 96, 96)},
		yellow = {Color3.fromRGB(56, 46, 12), Color3.fromRGB(245, 197, 66)},
	}
	function pk.press(b, amount)
		if _G._nv_pressable then pcall(_G._nv_pressable, b, amount) end
	end
	function pk.label(parent, value, font, size, color, pos, dim, align)
		local l = createInstance("TextLabel", {
			Parent = parent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Font = font,
			TextSize = size,
			TextColor3 = color,
			Text = value or "",
			Position = pos,
			Size = dim,
			ZIndex = 22,
			TextXAlignment = align or Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		return l
	end
	function pk.icon(parent, name, size, x, y, color)
		local i = createInstance("ImageLabel", {
			Parent = parent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(size, size),
			Position = UDim2.fromOffset(x, y),
			ImageColor3 = color or SUBTLE,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 23,
		})
		_G._nv_lazyFluent(i, name)
		return i
	end
	function pk.body(pnl)
		local top = (tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34) + 6
		local b = createInstance("Frame", {
			Parent = pnl,
			Name = "PopBody",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(18, top),
			Size = UDim2.new(1, -36, 1, -(top + 18)),
			ZIndex = 152,
		})
		return b, pnl.Size.X.Offset - 36
	end
	function pk.group(parent, y, h)
		local g = createInstance("Frame", {
			Parent = parent,
			Name = "Group",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.955,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, y),
			Size = UDim2.new(1, 0, 0, h),
			ZIndex = 20,
		})
		createInstance("UICorner", { Parent = g, CornerRadius = UDim.new(0, 14) })
		return g
	end
	function pk.line(parent, y, x)
		x = x or 14
		local l = createInstance("Frame", {
			Parent = parent,
			Name = "Line",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.94,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.new(1, -(x + 14), 0, 1),
			ZIndex = 21,
		})
		return l
	end
	function pk.caption(parent, y, value)
		return pk.label(parent, value, BOLD, 12, SUBTLE, UDim2.fromOffset(4, y), UDim2.new(1, -8, 0, 16))
	end
	function pk.switch(parent, on)
		local set, track = _G._nv_switch(parent, on, {z = 23})
		return function(v, animate) set(v, animate) end, track
	end
	function pk.row(parent, y, h, label, sub, icon, rightPad)
		local row = createInstance("TextButton", {
			Parent = parent,
			Name = "Row",
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, y),
			Size = UDim2.new(1, 0, 0, h),
			ZIndex = 21,
		})
		local x = 14
		if icon then
			local tile = createInstance("Frame", {
				Parent = row,
				Name = "Tile",
				BackgroundColor3 = Color3.fromRGB(46, 46, 50),
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(12, math.floor((h - 28) / 2)),
				Size = UDim2.fromOffset(28, 28),
				ZIndex = 22,
			})
			createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(0, 9) })
			pk.icon(tile, icon, 14, 7, 7, C.TEXT)
			x = 50
		end
		local right = x + (rightPad or 68)
		local main, second
		if sub then
			main = pk.label(row, label, BOLD, 13, C.TEXT, UDim2.fromOffset(x, math.floor(h / 2) - 16), UDim2.new(1, -right, 0, 16))
			second = pk.label(row, sub, MEDIUM, 11, SUBTLE, UDim2.fromOffset(x, math.floor(h / 2) + 1), UDim2.new(1, -right, 0, 14))
		else
			main = pk.label(row, label, BOLD, 13, C.TEXT, UDim2.fromOffset(x, 0), UDim2.new(1, -right, 0, h))
		end
		pk.press(row, 0.985)
		return row, main, second
	end
	function pk.toggleRow(parent, y, label, sub, icon, default, callback)
		local cfg = _G._nv_cfg
		local cfgKey = cfg and cfg.key(parent, label)
		local original = default and true or false
		if cfgKey then default = cfg.read(cfgKey, original) end
		local row, main, second = pk.row(parent, y, 48, label, sub, icon)
		local paint = pk.switch(row, default)
		local active = default
		local function setActive(v, fire)
			active = v and true or false
			paint(active, true)
			if fire and callback then callback(active) end
			if fire and cfgKey then cfg.write(cfgKey, active) end
		end
		row.MouseButton1Click:Connect(function()
			setActive(not active, true)
		end)
		if cfgKey then
			cfg.bind(cfgKey, function(v) setActive(v, true) end)
			if (active and true or false) ~= original and callback then cfg.quiet(callback, active) end
		end
		return setActive, row, main, second
	end
	function pk.field(parent, pos, dim, placeholder, value, icon)
		local box = createInstance("TextBox", {
			Parent = parent,
			Name = "Field",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.93,
			BorderSizePixel = 0,
			Position = pos,
			Size = dim,
			ZIndex = 22,
			Font = MEDIUM,
			TextSize = 13,
			TextColor3 = C.TEXT,
			PlaceholderColor3 = Color3.fromRGB(118, 118, 124),
			PlaceholderText = placeholder or "",
			Text = value or "",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		createInstance("UICorner", { Parent = box, CornerRadius = UDim.new(0, 18) })
		local pad = createInstance("UIPadding", { Parent = box, PaddingLeft = UDim.new(0, icon and 38 or 14), PaddingRight = UDim.new(0, 14) })
		if icon then pk.icon(box, icon, 16, -24, 10, SUBTLE) end
		box.Focused:Connect(function() tween(box, TweenInfo.new(0.15), {BackgroundTransparency = 0.89}) end)
		box.FocusLost:Connect(function() tween(box, TweenInfo.new(0.2), {BackgroundTransparency = 0.93}) end)
		return box
	end
	function pk.button(parent, x, y, w, h, label, icon, tint)
		local t = tint and pk.TINTS[tint]
		local b = _G._nv_kit.softButton(parent, x, y, w, h, nil, t and t[1], math.floor(h / 2))
		local tx = 0
		if icon then
			pk.icon(b, icon, 16, 14, math.floor((h - 16) / 2), t and t[2] or C.TEXT)
			tx = 38
		end
		local l = pk.label(b, label, BOLD, 13, C.TEXT, UDim2.fromOffset(tx, 0), UDim2.new(1, -(tx + (icon and 12 or 0)), 1, 0),
			icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center)
		return b, l
	end
	function pk.pill(parent, x, y, w, h, label)
		local b = _G._nv_kit.softButton(parent, x, y, w, h, nil, nil, math.floor(h / 2))
		local l = pk.label(b, label, BOLD, 13, C.TEXT, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), Enum.TextXAlignment.Center)
		return b, l
	end
	function pk.tile(parent, x, y, w, h, label, icon, tint)
		local t = pk.TINTS[tint] or pk.TINTS.blue
		local b = _G._nv_kit.softButton(parent, x, y, w, h, nil, t[1], 16, true)
		local i = pk.icon(b, icon, 20, 14, 14, t[2])
		local l = pk.label(b, label, BOLD, 13, C.TEXT, UDim2.fromOffset(14, h - 30), UDim2.new(1, -20, 0, 16))
		return b, l, i
	end
	function pk.chip(parent, x, y, w, label)
		local b = _G._nv_kit.softButton(parent, x, y, w, 28, nil, nil, 14)
		local l = pk.label(b, label, BOLD, 12, C.TEXT, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), Enum.TextXAlignment.Center)
		return {button = b, label = l}
	end
	function pk.paintChip(c, on)
		c.button.BackgroundColor3 = WHITE
		local g = c.button:FindFirstChildOfClass("UIGradient")
		if g then g.Enabled = true end
		c.button.BackgroundTransparency = on and 0 or 1
		c.label.TextColor3 = on and C.TEXT or SUBTLE
		local rim = c.button:FindFirstChildOfClass("UIStroke")
		if rim then rim.Transparency = on and 0 or 1 end
	end
	function pk.slider(parent, y, label, initial, minimum, maximum, onChange, formatValue)
		local s = _G._nv_utilitySlider(parent, label, initial, minimum, maximum, onChange, formatValue)
		s.card.Position = UDim2.fromOffset(14, y); s.card.Size = UDim2.new(1, -28, 0, 44); s.card.ZIndex = 21
		local t, v = s.titleLbl, s.info
		t.Position = UDim2.fromOffset(0, 6); t.Size = UDim2.new(1, -90, 0, 16)
		t.Font = BOLD; t.TextSize = 13; t.TextColor3 = C.TEXT
		v.AnchorPoint = Vector2.new(1, 0); v.Position = UDim2.new(1, 0, 0, 6); v.Size = UDim2.fromOffset(90, 16)
		v.Font = BOLD; v.TextSize = 12; v.TextColor3 = C.TEXT; v.TextXAlignment = Enum.TextXAlignment.Right
		s.track.AnchorPoint = Vector2.new(0, 0.5); s.track.Position = UDim2.new(0, 0, 0, 34); s.track.Size = UDim2.new(1, 0, 0, s.track.Size.Y.Offset)
		return s
	end
	return pk
end
