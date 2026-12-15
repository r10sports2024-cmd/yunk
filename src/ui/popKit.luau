return function(env)
local C = env.C
local createInstance = env.createInstance
local tween = env.tween
	local P = {}
	local WHITE = Color3.new(1, 1, 1)
	local SUBTLE = Color3.fromRGB(150, 150, 156)
	local INK = Color3.fromRGB(18, 18, 20)
	local ON_TRACK = Color3.fromRGB(242, 242, 244)
	local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
	local quick = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	P.SUBTLE, P.INK = SUBTLE, INK
	P.TINTS = {
		blue = {Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
		purple = {Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
		teal = {Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
		orange = {Color3.fromRGB(62, 36, 16), Color3.fromRGB(255, 150, 50)},
		red = {Color3.fromRGB(62, 20, 24), Color3.fromRGB(255, 96, 96)},
		yellow = {Color3.fromRGB(56, 46, 12), Color3.fromRGB(245, 197, 66)},
	}
	local function press(b)
		if _G._nv_pressable then pcall(_G._nv_pressable, b) end
	end
	function P.body(pnl)
		local top = tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34
		local b = createInstance("Frame", {
			Parent = pnl,
			Name = "Body",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, top),
			Size = UDim2.new(1, 0, 1, -top),
			ZIndex = 155,
		})
		return b, top
	end
	function P.group(parent, x, y, w, h)
		local g = createInstance("Frame", {
			Parent = parent,
			Name = "Group",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.955,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, h),
			ZIndex = 10,
		})
		createInstance("UICorner", { Parent = g, CornerRadius = UDim.new(0, 14) })
		return g
	end
	function P.line(parent, x, y, w)
		local l = createInstance("Frame", {
			Parent = parent,
			Name = "Line",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.94,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, 1),
			ZIndex = 20,
		})
		return l
	end
	function P.caption(parent, text, x, y, w)
		return _G._nv_kit.text(parent, text, MEDIUM, 11, SUBTLE, x + 14, y, (w or 200) - 14, 14)
	end
	function P.rowText(row, label, note, w, h)
		local kit = _G._nv_kit
		h = h or 44
		if note then
			local a = kit.text(row, label, BOLD, 13, C.TEXT, 14, math.floor(h / 2) - 16, w, 16)
			local b = kit.text(row, note, MEDIUM, 11, SUBTLE, 14, math.floor(h / 2) + 1, w, 14)
			return a, b
		end
		return kit.text(row, label, BOLD, 13, C.TEXT, 14, 0, w, h)
	end
	function P.switch(parent, on)
		local set, track = _G._nv_switch(parent, on, {z = 21})
		return function(v, animate) set(v, animate ~= false) end, track
	end
	function P.toggleRow(group, y, w, label, note, default, callback, line)
		local cfg = _G._nv_cfg
		local cfgKey = cfg and cfg.key(group, label)
		local original = default and true or false
		if cfgKey then default = cfg.read(cfgKey, original) end
		local row = createInstance("TextButton", {
			Parent = group,
			Name = label,
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, y),
			Size = UDim2.fromOffset(w, 44),
			ZIndex = 19,
		})
		P.rowText(row, label, note, w - 82)
		local setSwitch = P.switch(row, default)
		if line then P.line(row, 14, 43, w - 14) end
		local active = default and true or false
		local function setActive(v, fire)
			active = v and true or false
			setSwitch(active, true)
			if fire and callback then callback(active) end
			if fire and cfgKey then cfg.write(cfgKey, active) end
		end
		row.MouseButton1Click:Connect(function() setActive(not active, true) end)
		row:SetAttribute("NoPress", true)
		if cfgKey then
			cfg.bind(cfgKey, function(v) setActive(v, true) end)
			if active ~= original and callback then cfg.quiet(callback, active) end
		end
		return setActive, row
	end
	function P.featureTile(parent, x, y, w, h, opts)
		local kit = _G._nv_kit
		local tint = P.TINTS[opts.tint] or P.TINTS.blue
		local b = kit.softButton(parent, x, y, w, h, nil, tint[1], 18, true)
		b.Name = opts.label or "Tile"
		kit.icon(b, opts.icon or "flash", 20, 14, 14, tint[2]).ZIndex = 22
		kit.text(b, opts.label or "", BOLD, 13, C.TEXT, 14, h - 14 - 31, w - 28, 16).ZIndex = 22
		local onText, offText = opts.onText or "On", opts.offText or "Off"
		local active = opts.default and true or false
		local note = kit.text(b, opts.note or (active and onText or offText), MEDIUM, 11, SUBTLE, 14, h - 14 - 13, w - 28, 13)
		note.ZIndex = 22
		local setSwitch, track = P.switch(b, active)
		track.Position = UDim2.new(1, -14, 0, 24); track.ZIndex = 22
		local function setActive(v, fire)
			active = v and true or false
			setSwitch(active, true)
			if not opts.note then
				note.Text = active and onText or offText
				note.TextColor3 = active and C.TEXT or SUBTLE
			end
			if fire and opts.callback then opts.callback(active) end
		end
		b.MouseButton1Click:Connect(function() setActive(not active, true) end)
		return setActive, b, note
	end
	function P.chips(parent, x, y, w, labels, default, onPick)
		local kit = _G._nv_kit
		local gap, n = 6, #labels
		local cw = math.floor((w - gap * (n - 1)) / n)
		local cfg = _G._nv_cfg
		local cfgKey = cfg and cfg.key(parent, parent.Name)
		local original = default or 1
		if cfgKey then
			default = cfg.read(cfgKey, original)
			if type(default) ~= "number" or not labels[default] then default = original end
		end
		local chips, picked = {}, default or 1
		local function paint()
			for i, c in chips do
				local on = i == picked
				c.button.BackgroundColor3 = on and ON_TRACK or WHITE
				local g = c.button:FindFirstChildOfClass("UIGradient"); if g then g.Enabled = not on end
				c.label.TextColor3 = on and INK or C.TEXT
			end
		end
		for i, text in labels do
			local b = kit.softButton(parent, x + (i - 1) * (cw + gap), y, cw, 28, nil, nil, 14)
			b.Name = text
			local l = kit.text(b, text, BOLD, 12, C.TEXT, 0, 0, cw, 28, Enum.TextXAlignment.Center); l.ZIndex = 22
			chips[i] = {button = b, label = l}
			b.MouseButton1Click:Connect(function()
				picked = i
				paint()
				if onPick then onPick(i, text) end
				if cfgKey then cfg.write(cfgKey, i) end
			end)
		end
		paint()
		if cfgKey then
			cfg.bind(cfgKey, function(i)
				if not labels[i] then return end
				picked = i
				paint()
				if onPick then onPick(i, labels[i]) end
				cfg.write(cfgKey, i)
			end)
			if picked ~= original and onPick then cfg.quiet(onPick, picked, labels[picked]) end
		end
		return chips
	end
	function P.field(parent, x, y, w, placeholder, text)
		local f = createInstance("Frame", {
			Parent = parent,
			Name = "Field",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.93,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, 36),
			ZIndex = 19,
		})
		createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, 18) })
		local box = createInstance("TextBox", {
			Parent = f,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Font = MEDIUM,
			TextSize = 13,
			TextColor3 = C.TEXT,
			PlaceholderColor3 = Color3.fromRGB(118, 118, 124),
			PlaceholderText = placeholder or "",
			Text = text or "",
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(16, 0),
			Size = UDim2.fromOffset(w - 32, 36),
			ZIndex = 20,
		})
		box.Focused:Connect(function() tween(f, quick, {BackgroundTransparency = 0.89}) end)
		box.FocusLost:Connect(function() tween(f, quick, {BackgroundTransparency = 0.93}) end)
		return box, f
	end
	function P.keyChip(parent, w)
		local b = createInstance("TextButton", {
			Parent = parent,
			Name = "Key",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 0,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(w or 72, 28),
			Font = BOLD,
			TextSize = 12,
			TextColor3 = C.TEXT,
			Text = "",
			ZIndex = 21,
		})
		createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(0, 14) })
		press(b)
		return b
	end
	function P.keybindRow(badgeLbl)
		local badge = badgeLbl and badgeLbl.Parent
		local row = badge and badge.Parent
		if not row then return end
		row.Size = UDim2.new(1, 0, 0, 44)
		for _, d in row:GetChildren() do
			if d:IsA("TextLabel") then d.Font = BOLD; d.TextSize = 13; d.TextColor3 = C.TEXT; d.Position = UDim2.new(0, 14, 0.5, 0) end
		end
		badge.Size = UDim2.fromOffset(72, 28); badge.BackgroundTransparency = 0
		local round = badge:FindFirstChildOfClass("UICorner"); if round then round.CornerRadius = UDim.new(0, 14) end
		local rim = badge:FindFirstChildOfClass("UIStroke"); if rim then rim.Enabled = false end
		badgeLbl.Font = BOLD; badgeLbl.TextSize = 12
	end
	function P.slider(parent, x, y, w, label, minimum, maximum, initial, onChange, formatValue)
		local kit = _G._nv_kit
		local cfg = _G._nv_cfg
		local cfgKey = cfg and cfg.key(parent, label)
		local original = math.clamp(math.round(tonumber(initial) or minimum), minimum, maximum)
		if cfgKey then initial = cfg.read(cfgKey, original) end
		local value = math.clamp(math.round(tonumber(initial) or minimum), minimum, maximum)
		local row = createInstance("Frame", {
			Parent = parent,
			Name = label,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, 52),
			ZIndex = 19,
		})
		kit.text(row, label, BOLD, 13, C.TEXT, 14, 9, w - 120, 16)
		local info = kit.text(row, "", BOLD, 12, C.TEXT, w - 14 - 90, 9, 90, 16, Enum.TextXAlignment.Right)
		local function render()
			info.Text = formatValue and formatValue(value) or tostring(value)
		end
		local engine = _G._nv_glassSlider({
			parent = row, position = UDim2.fromOffset(14, 37), width = UDim.new(0, w - 28), z = 20,
			min = minimum, max = maximum, value = value,
			onChange = function(v)
				value = v
				render()
				if onChange then onChange(value) end
				if cfgKey then cfg.write(cfgKey, value) end
			end,
		})
		render()
		local function setValue(v, silent)
			value = math.clamp(math.round(tonumber(v) or minimum), minimum, maximum)
			engine.set(value, not silent)
			render()
		end
		if cfgKey then
			cfg.bind(cfgKey, function(v)
				setValue(v)
				if onChange then onChange(value) end
				cfg.write(cfgKey, value)
			end)
			if value ~= original and onChange then cfg.quiet(onChange, value) end
		end
		return {
			card = row, track = engine.track, progress = engine.fill, thumb = engine.thumb, info = info,
			setValue = setValue,
			isDragging = engine.dragging,
		}
	end
	return P
end
