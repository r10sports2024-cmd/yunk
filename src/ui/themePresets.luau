return function(env)
local C = env.C
local createInstance = env.createInstance
local tween = env.tween
local userInputService = env.userInputService
	local theme = {
		presets = {
			{name = "Default"},
			{name = "Pina", color = Color3.fromRGB(56, 116, 222)},
			{name = "Sigma", opacity = 0.35},
			{name = "Vice City", color = Color3.fromRGB(214, 62, 186), look = {
				hue = 0.66, sat = 0.74, lift = 0.1, glow = 1, edge = 3,
				sweep = ColorSequence.new(Color3.fromRGB(58, 63, 224), Color3.fromRGB(255, 58, 134)),
				rim = ColorSequence.new(Color3.fromRGB(122, 140, 255), Color3.fromRGB(255, 96, 190)),
				ink = ColorSequence.new(Color3.fromRGB(255, 216, 128), Color3.fromRGB(255, 92, 170)),
			}, scene = {
				sky = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 63, 224)),
					ColorSequenceKeypoint.new(0.3, Color3.fromRGB(106, 63, 224)),
					ColorSequenceKeypoint.new(0.58, Color3.fromRGB(164, 63, 214)),
					ColorSequenceKeypoint.new(0.82, Color3.fromRGB(240, 56, 158)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 58, 134)),
				}),
				glow = ColorSequence.new(Color3.fromRGB(255, 122, 208), Color3.fromRGB(255, 58, 134)),
				island = ColorSequence.new(Color3.fromRGB(13, 13, 44), Color3.fromRGB(56, 16, 50)),
				fronds = {leaf = Color3.fromRGB(28, 18, 112), shade = Color3.fromRGB(86, 18, 114), rim = Color3.fromRGB(255, 122, 208)},
				stars = true,
				art = {},
			}},
		},
	}
	function theme.hex(c)
		if typeof(c) ~= "Color3" then return "" end
		return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end
	function theme.parse(s)
		if type(s) ~= "string" then return nil end
		local h = (s:gsub("[%s#]", ""))
		if #h == 3 then h = (h:gsub(".", "%0%0")) end
		if not h:match("^%x%x%x%x%x%x$") then return nil end
		return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
	end
	_G._nv_hexOf, _G._nv_fromHex = theme.hex, theme.parse
	function theme.find(name)
		for _, p in theme.presets do
			if p.name == name then return p end
		end
		return nil
	end
	function theme.retint(duration)
		local preset = theme.find(_G._nv_themeName or "")
		_G._nv_themeLook = preset and preset.look or nil
		_G._nv_themeActive = preset
		if _G._nv_themeScene then pcall(_G._nv_themeScene) end
		if _G._nv_kit and _G._nv_kit.paintInk then pcall(_G._nv_kit.paintInk) end
		local dock = _G._nv_tabDock
		if dock and dock.list[1] then task.delay(0.7, dock.retint) end
		local music = type(_G._nv_accent) == "function" and _G._nv_accent() or nil
		if _G._nv_setTint then pcall(_G._nv_setTint, music, duration) end
	end
	function theme.seed()
		return _G._nv_themeCustom or _G._nv_themeColor or theme.presets[2].color
	end
	_G._nv_themeNames = function()
		local names = {}
		for _, p in theme.presets do names[#names + 1] = p.name end
		return names
	end
	_G._nv_themeSet = function(name, color, preview)
		local p = theme.find(name)
		local was = theme.find(_G._nv_themeName or "")
		if p then
			color = p.color
		elseif typeof(color) == "Color3" then
			name = "Custom"
		else
			name, color = "Default", nil
		end
		if _G._nv_setUiOpacity and _G._nv_getUiOpacity then
			if p and p.opacity then
				if not (was and was.opacity) then
					theme.glassFrom = {main = _G._nv_getUiOpacity("main"), pop = _G._nv_getUiOpacity("pop")}
				end
				_G._nv_setUiOpacity("main", p.opacity, true)
				_G._nv_setUiOpacity("pop", p.opacity, preview)
			elseif was and was.opacity then
				local back = theme.glassFrom or {main = 0.92, pop = 0.92}
				_G._nv_setUiOpacity("main", back.main, true)
				_G._nv_setUiOpacity("pop", back.pop, preview)
				if not preview then theme.glassFrom = nil end
			end
		end
		if name == "Custom" then _G._nv_themeCustom = color end
		_G._nv_themeName, _G._nv_themeColor = name, color
		theme.retint(preview and 0.25 or nil)
		if not preview and _G._nv_saveSettings then pcall(_G._nv_saveSettings) end
	end
	_G._nv_themeLoad = function()
		local saved = _G._nv_themeSaved
		if type(saved) ~= "table" then return end
		_G._nv_themeCustom = theme.parse(saved.custom) or _G._nv_themeCustom
		local p = theme.find(saved.name)
		local color = p and p.color or theme.parse(saved.hex)
		_G._nv_themeName = p and p.name or (color and "Custom" or "Default")
		_G._nv_themeColor = color
		theme.retint(0.6)
	end
	function theme.inline(parent, o)
		o = o or {}
		local kit = _G._nv_kit
		local w, z = o.w or 244, o.z or 22
		local rowH = o.rowH or 30
		local textSize = o.textSize or 12
		local labelW = o.labelW or 70
		local LINE = o.line or 30
		local SUBTLE = Color3.fromRGB(150, 150, 156)
		local WHITE, OFF = Color3.fromRGB(242, 242, 244), Color3.fromRGB(58, 58, 62)
		local state = {at = 0, dirty = false}
		state.h, state.s, state.v = theme.seed():ToHSV()
		if state.v < 0.5 then state.v = 0.9 end

		local holder = createInstance("Frame", {
			Name = "ColorPicker",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = z,
			Size = UDim2.fromOffset(w, LINE * 2 + 8 + rowH),
			Position = o.position or UDim2.fromOffset(o.x or 0, o.y or 0),
			AnchorPoint = o.anchor or Vector2.new(0, 0),
			Parent = parent,
		})

		local function slider(y, label)
			local text = kit.text(holder, label, Enum.Font.GothamBold, textSize, C.TEXT, 0, y, labelW, LINE)
			text.ZIndex = z
			local trackW = w - labelW
			local track = createInstance("Frame", {
				Parent = holder,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(labelW, y + LINE / 2),
				Size = UDim2.fromOffset(trackW, _G._nv_glassSliderSize and _G._nv_glassSliderSize.track or 4),
				BorderSizePixel = 0,
				ZIndex = z,
				BackgroundColor3 = OFF,
			})
			createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
			local fill = createInstance("Frame", { Parent = track, BorderSizePixel = 0, ZIndex = z + 1, BackgroundColor3 = WHITE, Size = UDim2.fromScale(0, 1) })
			createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
			local knob = createInstance("Frame", { Parent = track, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BorderSizePixel = 0, ZIndex = z + 2, BackgroundColor3 = WHITE })
			createInstance("UICorner", { Parent = knob, CornerRadius = UDim.new(1, 0) })
			local hit = createInstance("TextButton", {
				Parent = holder,
				Text = "",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(labelW - 10, y),
				Size = UDim2.fromOffset(trackW + 20, LINE),
				ZIndex = z + 3,
			})
			hit:SetAttribute("NoPress", true)
			hit.MouseEnter:Connect(function()
				if kit.cursor then kit.cursor(nil) end
			end)
			local setHeld = _G._nv_glassKnob and _G._nv_glassKnob(knob)
			return {track = track, fill = fill, knob = knob, hit = hit, setHeld = setHeld}
		end
		local hue = slider(0, "Hue")
		local strength = slider(LINE, "Strength")
		hue.track.BackgroundColor3 = Color3.new(1, 1, 1)
		hue.track.Size = UDim2.fromOffset(w - labelW, _G._nv_glassSliderSize and _G._nv_glassSliderSize.track or 6)
		hue.fill.Visible = false
		local keys = {}
		for i = 0, 6 do keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 0.7, 1)) end
		createInstance("UIGradient", { Parent = hue.track, Color = ColorSequence.new(keys) })
		for _, part in {hue.track, hue.fill, hue.knob, strength.track, strength.fill, strength.knob} do
			part:SetAttribute("NvNoTone", true)
		end

		local field = createInstance("Frame", {
			Parent = holder,
			Position = UDim2.fromOffset(0, LINE * 2 + 8),
			Size = UDim2.fromOffset(w, rowH),
			BorderSizePixel = 0,
			ZIndex = z,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.94,
		})
		createInstance("UICorner", { Parent = field, CornerRadius = UDim.new(0, 10) })
		local fieldRim = createInstance("UIStroke", { Parent = field, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Transparency = 0.92 })
		local dotSize = rowH - 14
		local dot = createInstance("Frame", {
			Parent = field,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(dotSize, dotSize),
			BorderSizePixel = 0,
			ZIndex = z + 1,
		})
		dot:SetAttribute("NvNoTone", true)
		createInstance("UICorner", { Parent = dot, CornerRadius = UDim.new(1, 0) })
		local tag = kit.text(field, "HEX", Enum.Font.GothamBold, textSize - 2, SUBTLE, dotSize + 20, 0, 34, rowH)
		tag.ZIndex = z + 1
		local hexBox = createInstance("TextBox", {
			Parent = field,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = z + 1,
			Position = UDim2.fromOffset(dotSize + 56, 0),
			Size = UDim2.new(1, -(dotSize + 66), 1, 0),
			Font = Enum.Font.GothamBold,
			TextSize = textSize,
			TextColor3 = C.TEXT,
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			PlaceholderText = "#3874DE",
			Text = "",
		})
		hexBox.Focused:Connect(function() tween(fieldRim, TweenInfo.new(0.15), {Transparency = 0.7}) end)

		local function color()
			return Color3.fromHSV(state.h, state.s, state.v)
		end
		local function paint(keepHex)
			local c = color()
			local hs, ho = _G._nv_glassInset(state.h, hue.knob.Size.X.Offset)
			hue.knob.Position = UDim2.new(hs, ho, 0.5, 0)
			hue.knob.BackgroundColor3 = Color3.fromHSV(state.h, 0.7, 1)
			local ss, so = _G._nv_glassInset(state.s, strength.knob.Size.X.Offset)
			strength.fill.Size = UDim2.new(ss, so, 1, 0)
			strength.knob.Position = UDim2.new(ss, so, 0.5, 0)
			dot.BackgroundColor3 = c
			if not keepHex then hexBox.Text = theme.hex(c) end
		end
		local function push(save)
			local now = os.clock()
			if not save and now - state.at < 0.06 then state.dirty = true return end
			state.at, state.dirty = now, false
			_G._nv_themeSet("Custom", color(), not save)
			if o.onChange then pcall(o.onChange) end
		end

		local drag
		local function update()
			local target = drag == "hue" and hue or drag == "strength" and strength or nil
			if not target then return end
			local x = userInputService:GetMouseLocation().X
			local p, s = target.track.AbsolutePosition.X, target.track.AbsoluteSize.X
			local hw = target.knob.AbsoluteSize.X
			local ratio = math.clamp((x - p - hw / 2) / math.max(s - hw, 1), 0, 1)
			if drag == "hue" then state.h = math.min(ratio, 0.999) else state.s = ratio end
			paint()
			push(false)
		end
		local function grab(kind)
			return function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					drag = kind
					local part = kind == "hue" and hue or strength
					if part.setHeld then part.setHeld(true) end
					update()
				end
			end
		end
		hue.hit.InputBegan:Connect(grab("hue"))
		strength.hit.InputBegan:Connect(grab("strength"))
		local moved = userInputService.InputChanged:Connect(function(input)
			if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				update()
			end
		end)
		local released = userInputService.InputEnded:Connect(function(input)
			if drag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				local part = drag == "hue" and hue or strength
				if part.setHeld then part.setHeld(false) end
				drag = nil
				push(true)
			end
		end)
		holder.Destroying:Connect(function()
			moved:Disconnect()
			released:Disconnect()
		end)
		hexBox.FocusLost:Connect(function()
			tween(fieldRim, TweenInfo.new(0.15), {Transparency = 0.92})
			local c = theme.parse(hexBox.Text)
			if c then
				state.h, state.s, state.v = c:ToHSV()
				paint()
				push(true)
			else
				paint()
			end
		end)

		local function sync()
			if drag then return end
			local c = theme.seed()
			if theme.hex(c) ~= theme.hex(color()) then
				state.h, state.s, state.v = c:ToHSV()
				if state.v < 0.5 then state.v = 0.9 end
			end
			paint(userInputService:GetFocusedTextBox() == hexBox)
		end
		sync()
		return holder, sync, LINE * 2 + 8 + rowH
	end
	_G._nv_themePicker = theme.inline
	function theme.swatches(parent, o)
		o = o or {}
		local kit = _G._nv_kit
		local textService = game:GetService("TextService")
		local WHITE, INK = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20)
		local h, gap, z = o.size or 30, o.gap or 6, o.z or 22
		local fs = o.labelSize or 11
		local dotS = math.floor(h * 0.36 + 0.5)
		local names = {}
		for _, p in theme.presets do names[#names + 1] = p.name end
		names[#names + 1] = "Custom"
		local widths, total, widest = {}, 0, 0
		for n, name in names do
			local tw = textService:GetTextSize(name, fs, Enum.Font.GothamBold, Vector2.new(400, 100)).X
			widths[n] = o.vertical and (o.width or 200) or (tw + dotS + 36)
			widest = math.max(widest, widths[n])
			total = total + (o.vertical and h or widths[n]) + (n > 1 and gap or 0)
		end
		local cols, cellW = nil, nil
		if not o.vertical and o.maxWidth and total > o.maxWidth then
			local rows = math.ceil(total / o.maxWidth)
			cols = math.max(1, math.ceil(#names / rows))
			while cols > 1 and (o.maxWidth - gap * (cols - 1)) / cols < widest do cols -= 1 end
			rows = math.ceil(#names / cols)
			cellW = math.floor((o.maxWidth - gap * (cols - 1)) / cols)
			for n in names do widths[n] = cellW end
			total = rows * h + (rows - 1) * gap
		end
		local holder = createInstance("Frame", {
			Name = "ThemeChips",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = z,
			Size = cols and UDim2.fromOffset(o.maxWidth, total) or (o.vertical and UDim2.fromOffset(o.width or 200, total) or UDim2.fromOffset(total, h)),
			AnchorPoint = o.anchor or Vector2.new(0, 0),
			Position = o.position or UDim2.fromOffset(o.x or 0, o.y or 0),
			Parent = parent,
		})
		local rainbow = {}
		for i = 0, 6 do rainbow[#rainbow + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 0.7, 1)) end
		local paints = {}
		local function refresh()
			local current = _G._nv_themeName or "Default"
			for _, fn in paints do pcall(fn, current) end
		end
		local at = 0
		for n, name in names do
			local preset = theme.find(name)
			local sweep = preset and preset.look and preset.look.sweep
			local w = widths[n]
			local bx, by = o.vertical and 0 or at, o.vertical and at or 0
			if cols then
				bx = ((n - 1) % cols) * (cellW + gap)
				by = math.floor((n - 1) / cols) * (h + gap)
			end
			local b = kit.softButton(holder, bx, by, w, h, nil, nil, math.floor(h / 2))
			b.Name = name b.ZIndex = z
			local g = b:FindFirstChildOfClass("UIGradient")
			local dot = createInstance("Frame", { Parent = b, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.fromOffset(dotS, dotS), BorderSizePixel = 0, ZIndex = z + 2 })
			dot:SetAttribute("NvNoTone", true)
			createInstance("UICorner", { Parent = dot, CornerRadius = UDim.new(1, 0) })
			local dotRim = createInstance("UIStroke", { Parent = dot, Color = Color3.new(1, 1, 1), Transparency = 0.75 })
			local dotGrad = createInstance("UIGradient", { Parent = dot, Rotation = 45, Color = sweep or ColorSequence.new(rainbow), Enabled = false })
			local label = kit.text(b, name, Enum.Font.GothamBold, fs, C.TEXT, 11 + dotS + 7, 0, w - (11 + dotS + 7) - 8, h)
			label.ZIndex = z + 2
			paints[#paints + 1] = function(current)
				local on = current == name
				b.BackgroundColor3 = on and WHITE or Color3.new(1, 1, 1)
				if g then g.Enabled = not on end
				label.TextColor3 = on and INK or C.TEXT
				dotRim.Color = on and INK or Color3.new(1, 1, 1)
				if preset then
					dot.BackgroundColor3 = (preset.opacity or sweep) and Color3.new(1, 1, 1) or preset.color or Color3.fromRGB(44, 44, 48)
					dot.BackgroundTransparency = preset.opacity and 0.65 or 0
					dotGrad.Enabled = sweep ~= nil
				elseif typeof(_G._nv_themeCustom) == "Color3" then
					dot.BackgroundColor3 = _G._nv_themeCustom
					dotGrad.Enabled = false
				else
					dot.BackgroundColor3 = Color3.new(1, 1, 1)
					dotGrad.Enabled = true
				end
			end
			b.Activated:Connect(function()
				if name == "Custom" then
					_G._nv_themeSet("Custom", theme.seed())
				else
					_G._nv_themeSet(name)
				end
				refresh()
				if o.onPick then pcall(o.onPick, name) end
			end)
			at = at + (o.vertical and h or w) + gap
		end
		refresh()
		return holder, refresh
	end
	_G._nv_themeSwatches = theme.swatches
	local toner = {roots = {}, seen = setmetatable({}, {__mode = "k"})}
	toner.skip = {ImageLabel = true, ImageButton = true, ViewportFrame = true, VideoFrame = true}
	function toner.neutral(c)
		local _, sat, val = c:ToHSV()
		return sat < 0.14, val
	end
	function toner.bgFade(d)
		local r = _G._nv_fadeRestOf and _G._nv_fadeRestOf(d)
		return r and r.BackgroundTransparency or d.BackgroundTransparency
	end
	function toner.check(d)
		if toner.seen[d] or not d.Parent then return end
		local parts = _G._nv_glassParts
		if d:IsA("UIGradient") then
			if parts[d] ~= nil or d:GetAttribute("NvTintTone") ~= nil then return end
			local host = d.Parent
			if not host:IsA("GuiObject") or host:IsA("CanvasGroup") or toner.skip[host.ClassName] or host:GetAttribute("NvNoTone") then return end
			for _, k in d.Color.Keypoints do
				local gray, val = toner.neutral(k.Value)
				if not gray or val > 0.5 then return end
			end
			toner.seen[d] = true
			_G._nv_tone(d, host:FindFirstChildOfClass("UIStroke"))
			return
		end
		if not d:IsA("GuiObject") or d:IsA("CanvasGroup") or d:GetAttribute("NvNoTone") then return end
		if toner.skip[d.ClassName] then
			if d:IsA("ImageLabel") or d:IsA("ImageButton") then
				local named = d.Name
				if named ~= "Wallpaper" and named ~= "NavBg" and named ~= "HomeBg" and named ~= "GlobalTabBg" then
					local iconName = d:GetAttribute("NvIcon")
					if type(iconName) == "string" and iconName ~= "" then
						local g = d:FindFirstChild("NvGlyph")
						if d.Image == "" and not (g and g.Visible) and _G._nv_setIcon then _G._nv_setIcon(d, iconName) end
					end
				end
				if toner.bgFade(d) < 0.35 then
					local gray, val = toner.neutral(d.BackgroundColor3)
					if gray and val > 0.05 and val < 0.34 then
						toner.seen[d] = true
						_G._nv_toneBg(d, 0.4)
					end
				end
			end
			return
		end
		if d:FindFirstChildOfClass("UIGradient") then return end
		local labelled = (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Text ~= ""
		local gray, val = toner.neutral(d.BackgroundColor3)
		if not gray then return end
		local fade = toner.bgFade(d)
		local amount
		if fade < 0.35 and val > 0.05 and val < 0.34 then
			amount = 0.4
		elseif labelled then
			return
		elseif fade < 0.35 and val > 0.9 and not d:IsA("TextBox") then
			amount = 0.4
		elseif fade >= 0.8 and val > 0.9 then
			amount = 0.45
		else
			return
		end
		toner.seen[d] = true
		_G._nv_toneBg(d, amount)
	end
	_G._nv_toneFill = function(d, amount)
		if d then
			toner.seen[d] = true
			pcall(_G._nv_toneBg, d, amount)
		end
	end
	function toner.watch(root)
		if not root or toner.roots[root] then return end
		toner.roots[root] = true
		for _, d in root:GetDescendants() do pcall(toner.check, d) end
		root.DescendantAdded:Connect(function(d)
			task.defer(function()
				if d.Parent then pcall(toner.check, d) end
			end)
		end)
		root.Destroying:Connect(function() toner.roots[root] = nil end)
	end
	_G._nv_toneNow = function(root)
		if typeof(root) ~= "Instance" then return end
		pcall(toner.check, root)
		for _, d in root:GetDescendants() do
			pcall(toner.check, d)
		end
	end
	_G._nv_toneWatch = function(body)
		if typeof(body) ~= "Instance" then return end
		local root = body:FindFirstAncestorWhichIsA("LayerCollector")
		if root then toner.watch(root) end
	end
	for body in _G._nv_glassParts do pcall(_G._nv_toneWatch, body) end
	local packs = {dir = "Yunk/themes", base = {}, value = {}}
	packs.tabs = {home = 1, commands = 2, players = 3, music = 4, scripts = 5, settings = 6, plus = 7}
	packs.digits = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	for i = 1, 64 do packs.value[string.byte(packs.digits, i)] = i - 1 end
	for _, p in theme.presets do packs.base[p.name] = {color = p.color, look = p.look, scene = p.scene} end
	function packs.encode(s)
		local out = table.create(math.ceil(#s / 3))
		for i = 1, #s, 3 do
			local a, b, c = string.byte(s, i, i + 2)
			local n = a * 65536 + (b or 0) * 256 + (c or 0)
			local text = ""
			for shift = 18, 0, -6 do
				local at = bit32.extract(n, shift, 6) + 1
				text ..= string.sub(packs.digits, at, at)
			end
			out[#out + 1] = c and text or (b and string.sub(text, 1, 3) .. "=" or string.sub(text, 1, 2) .. "==")
		end
		return table.concat(out)
	end
	function packs.decode(s)
		local out, n, got = {}, 0, 0
		for i = 1, #s do
			local v = packs.value[string.byte(s, i)]
			if v then
				n = n * 64 + v
				got += 1
				if got == 4 then
					out[#out + 1] = string.char(bit32.extract(n, 16, 8), bit32.extract(n, 8, 8), bit32.extract(n, 0, 8))
					n, got = 0, 0
				end
			end
		end
		if got == 3 then
			n *= 64
			out[#out + 1] = string.char(bit32.extract(n, 16, 8), bit32.extract(n, 8, 8))
		elseif got == 2 then
			n *= 4096
			out[#out + 1] = string.char(bit32.extract(n, 16, 8))
		end
		return table.concat(out)
	end
	function packs.clean(s)
		return type(s) == "string" and #s <= 40 and string.match(s, "^%w[%w _%-]*$") ~= nil
	end
	function packs.num(v, lo, hi, default)
		return type(v) == "number" and v == v and math.clamp(v, lo, hi) or default
	end
	function packs.colors(list)
		if type(list) ~= "table" or #list < 2 or #list > 12 then return nil end
		local keys = {}
		for i, hex in list do
			local c = theme.parse(hex)
			if not c then return nil end
			keys[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)
		end
		return ColorSequence.new(keys)
	end
	function packs.image(dir, key)
		if not packs.clean(key) then return nil end
		local file = dir .. "/" .. key .. ".png"
		return isfile(file) and file or nil
	end
	function packs.json(text)
		local raw = game:GetService("HttpService"):JSONDecode(text)
		return type(raw) == "table" and raw or nil
	end
	function packs.read(dir)
		local raw = packs.json(readfile(dir .. "/theme.json"))
		if not raw or not packs.clean(raw.name) or raw.name == "Custom" then return nil end
		local p = {name = raw.name, color = theme.parse(raw.color), pack = dir}
		local L = raw.look
		if type(L) == "table" and p.color then
			local top = theme.parse(L.top) or p.color
			p.look = {
				hue = (top:ToHSV()),
				sat = packs.num(L.sat, 0, 1, 0.7),
				lift = packs.num(L.lift, 0, 0.3, 0.08),
				glow = packs.num(L.glow, 0, 1, 0.6),
				edge = packs.num(L.edge, 1, 5, 2),
				sweep = packs.colors(L.sweep) or ColorSequence.new(top, p.color),
				rim = packs.colors(L.rim) or ColorSequence.new(top, p.color),
				ink = packs.colors(L.ink),
			}
		end
		local S = raw.scene
		if type(S) ~= "table" then return p end
		local scene = {sky = packs.colors(S.sky), glow = packs.colors(S.glow), island = packs.colors(S.island), art = {}}
		if type(S.stars) == "boolean" then scene.stars = S.stars end
		if type(S.fronds) == "table" then
			scene.fronds = {leaf = theme.parse(S.fronds.leaf), shade = theme.parse(S.fronds.shade), rim = theme.parse(S.fronds.rim)}
		end
		if type(S.flyby) == "table" then
			local image = packs.image(dir, S.flyby.image)
			if image then
				scene.flyby = {image = image, tall = packs.num(S.flyby.height, 0.03, 0.3, 0.1), wide = packs.num(S.flyby.ratio, 0.2, 6, 2), seconds = packs.num(S.flyby.seconds, 8, 600, 46)}
			end
		end
		if type(S.toast) == "table" then
			local image = packs.image(dir, S.toast.image)
			if image then scene.toast = {image = image, every = math.floor(packs.num(S.toast.every, 1, 100, 4))} end
		end
		if type(S.art) == "table" then
			for n = 1, math.min(#S.art, 24) do
				local a = S.art[n]
				local image = type(a) == "table" and packs.image(dir, a.image)
				local deck = image and packs.tabs[a.tab]
				if deck and packs.clean(a.card) and type(a.size) == "table" then
					local at = type(a.anchor) == "table" and a.anchor or {}
					local by = type(a.offset) == "table" and a.offset or {}
					scene.art[#scene.art + 1] = {
						image = image, deck = deck, card = a.card,
						ax = packs.num(at[1], 0, 1, 1), ay = packs.num(at[2], 0, 1, 1),
						x = packs.num(by[1], -400, 400, 0), y = packs.num(by[2], -400, 400, 0),
						w = packs.num(a.size[1], 8, 600, 100), h = packs.num(a.size[2], 8, 600, 100),
						move = a.move, fade = packs.num(a.fade, 0, 0.95, 0.06),
					}
				end
			end
		end
		p.scene = scene
		return p
	end
	function packs.add(p)
		local old = theme.find(p.name)
		if not old then
			theme.presets[#theme.presets + 1] = p
			return
		end
		old.color, old.look = p.color or old.color, p.look or old.look
		if p.scene then
			local scene = table.clone(old.scene or {})
			for k, v in p.scene do
				if k ~= "art" or #v > 0 then scene[k] = v end
			end
			old.scene = scene
		end
	end
	function packs.unpack(path)
		local body = readfile(path)
		local raw = packs.json(body)
		if not raw or type(raw.theme) ~= "table" or not packs.clean(raw.theme.name) then return end
		local dir = packs.dir .. "/" .. raw.theme.name
		local stamp = tostring(#body)
		if isfolder(dir) and isfile(dir .. "/packed.txt") and readfile(dir .. "/packed.txt") == stamp then return end
		if not isfolder(dir) then makefolder(dir) end
		local count = 0
		for key, data in type(raw.images) == "table" and raw.images or {} do
			if count < 32 and packs.clean(key) and type(data) == "string" and #data <= 4000000 then
				local bytes = packs.decode(data)
				if string.sub(bytes, 1, 8) == "\137PNG\r\n\26\n" then
					writefile(dir .. "/" .. key .. ".png", bytes)
					count += 1
				end
			end
		end
		writefile(dir .. "/theme.json", game:GetService("HttpService"):JSONEncode(raw.theme))
		writefile(dir .. "/packed.txt", stamp)
	end
	function packs.walk(dir, deep, found)
		for _, path in listfiles(dir) do
			if string.match(path, "%.nvtheme$") then
				pcall(packs.unpack, path)
			elseif isfolder(path) then
				if isfile(path .. "/theme.json") then
					found[#found + 1] = path
				elseif deep then
					packs.walk(path, false, found)
				end
			end
		end
	end
	function packs.scan()
		for n = #theme.presets, 1, -1 do
			local p = theme.presets[n]
			local base = packs.base[p.name]
			if base then
				p.color, p.look, p.scene = base.color, base.look, base.scene
			else
				table.remove(theme.presets, n)
			end
		end
		if type(listfiles) ~= "function" or type(isfolder) ~= "function" then return 0 end
		if not isfolder("Yunk") then makefolder("Yunk") end
		if not isfolder(packs.dir) then makefolder(packs.dir) end
		packs.walk(packs.dir, true, {})
		local found, count = {}, 0
		packs.walk(packs.dir, true, found)
		for _, path in found do
			local ok, p = pcall(packs.read, path)
			if ok and p then
				packs.add(p)
				count += 1
			end
		end
		return count
	end
	_G._nv_themePack = function(name)
		if not packs.clean(name) then return false, "Give the name of a folder in Yunk/themes" end
		local dir = packs.dir .. "/" .. name
		if not (isfolder(dir) and isfile(dir .. "/theme.json")) then return false, "No theme.json in " .. dir end
		local ok, raw = pcall(packs.json, readfile(dir .. "/theme.json"))
		if not ok or not raw or raw.name ~= name then return false, "theme.json needs a name that matches the folder" end
		local images = {}
		for _, path in listfiles(dir) do
			local key = string.match(path, "([^/\\]+)%.png$")
			if key and packs.clean(key) then images[key] = packs.encode(readfile(path)) end
		end
		writefile(packs.dir .. "/" .. name .. ".nvtheme", game:GetService("HttpService"):JSONEncode({format = 1, theme = raw, images = images}))
		return true, "Saved " .. name .. ".nvtheme in Yunk/themes"
	end
	_G._nv_themeScan = function()
		local ok, count = pcall(packs.scan)
		local name = _G._nv_themeName
		local p = theme.find(name or "")
		if p then
			_G._nv_themeColor = p.color
		elseif name ~= "Custom" then
			_G._nv_themeName, _G._nv_themeColor = "Default", nil
		end
		theme.retint(0.4)
		if _G._nv_settingsRefresh then pcall(_G._nv_settingsRefresh) end
		return ok and count or 0
	end
	pcall(packs.scan)
	_G._nv_themeLoad()
end
