return function(env)
	local createInstance = env.createInstance
	local _nvL = env._nvL or {}
	local tweenService = game:GetService("TweenService")

	local PRESETS = {
		aurora = { Color3.fromRGB(154, 112, 255), Color3.fromRGB(84, 198, 255), Color3.fromRGB(255, 108, 190) },
		ocean = { Color3.fromRGB(34, 211, 238), Color3.fromRGB(59, 130, 246), Color3.fromRGB(45, 212, 191) },
		fire = { Color3.fromRGB(255, 138, 61), Color3.fromRGB(255, 61, 110), Color3.fromRGB(255, 209, 102) },
		neon = { Color3.fromRGB(57, 255, 20), Color3.fromRGB(0, 229, 255), Color3.fromRGB(255, 0, 229) },
		candy = { Color3.fromRGB(255, 122, 217), Color3.fromRGB(167, 139, 250), Color3.fromRGB(255, 224, 102) },
	}
	local PRESET_ORDER = { "aurora", "ocean", "fire", "neon", "candy" }

	local function parseHex(hex)
		if typeof(hex) == "Color3" then return hex end
		if type(hex) ~= "string" then return nil end
		local h = hex:gsub("[%s#]", "")
		if #h == 3 then h = h:gsub(".", "%0%0") end
		if not h:match("^%x%x%x%x%x%x$") then return nil end
		return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
	end
	local function toHex(c)
		if typeof(c) ~= "Color3" then return "#FFFFFF" end
		return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end

	local state = {
		enabled = _nvL.fxEnabled ~= false,
		intensity = math.clamp(tonumber(_nvL.fxIntensity) or 100, 0, 100) / 100,
		colors = {
			parseHex(_nvL.fxColorA) or PRESETS.aurora[1],
			parseHex(_nvL.fxColorB) or PRESETS.aurora[2],
			parseHex(_nvL.fxColorC) or PRESETS.aurora[3],
		},
	}
	local records = {}
	local API = {}

	local function clamp01(v) return math.clamp(v, 0, 1) end
	local function fade(base, mul, strength)
		local k = clamp01((state.enabled and state.intensity or 0) * strength)
		return clamp01(1 - (1 - base) * k)
	end

	local function paintRecord(r)
		local C = state.colors
		local s = r.strength or 1
		local function colorSeq(list)
			if #list == 4 then
				return ColorSequence.new({
					ColorSequenceKeypoint.new(0, list[1]),
					ColorSequenceKeypoint.new(0.33, list[2]),
					ColorSequenceKeypoint.new(0.66, list[3]),
					ColorSequenceKeypoint.new(1, list[4]),
				})
			elseif #list == 3 then
				return ColorSequence.new({
					ColorSequenceKeypoint.new(0, list[1]),
					ColorSequenceKeypoint.new(0.5, list[2]),
					ColorSequenceKeypoint.new(1, list[3]),
				})
			end
			return ColorSequence.new(list[1], list[2] or list[1])
		end
		local function transSeq(list)
			local keys = {}
			for i, p in list do
				keys[i] = NumberSequenceKeypoint.new(p[1], fade(p[2], 1, s))
			end
			return NumberSequence.new(keys)
		end
		local visible = state.enabled and state.intensity > 0.01
		for _, obj in r.elements do
			if obj and obj.Parent then
				pcall(function() obj.Visible = visible end)
			end
		end
		if not visible then return end
		if r.auraGrad then
			pcall(function()
				r.auraGrad.Color = colorSeq({ C[r.auraColors[1]], C[r.auraColors[2]] })
				r.auraGrad.Transparency = transSeq({ { 0, 0.86 }, { 0.42, 0.96 }, { 1, 1 } })
			end)
		end
		if r.sheenGrad then
			pcall(function()
				r.sheenGrad.Transparency = transSeq({ { 0, 1 }, { 0.36, 1 }, { 0.47, 0.91 }, { 0.53, 0.91 }, { 0.64, 1 }, { 1, 1 } })
			end)
		end
		if r.edgeGrad then
			pcall(function()
				local ids = r.edgeColors
				r.edgeGrad.Color = colorSeq({ C[ids[1]], C[ids[2]], C[ids[3]], C[ids[1]] })
				r.edgeGrad.Transparency = transSeq({ { 0, 0.42 }, { 0.5, 0.14 }, { 1, 0.42 } })
			end)
		end
		if r.lineGrad then
			pcall(function()
				local ids = r.lineColors
				r.lineGrad.Color = colorSeq({ C[ids[1]], C[ids[2]] })
				r.lineGrad.Transparency = transSeq({ { 0, 1 }, { 0.5, 0.22 }, { 1, 1 } })
			end)
		end
		for _, w in r.waves or {} do
			local ids = w.colors
			pcall(function()
				w.grad.Color = colorSeq({ C[ids[1]], C[ids[2]], C[ids[3]] })
				w.grad.Transparency = transSeq({
					{ 0, 1 }, { 0.2, 0.82 }, { 0.5, w.peak }, { 0.8, 0.82 }, { 1, 1 },
				})
			end)
		end
	end

	local function applyAll()
		for i = #records, 1, -1 do
			local r = records[i]
			if not r.target or r.target.Parent == nil then
				table.remove(records, i)
			else
				paintRecord(r)
			end
		end
	end

	function API.attach(target, radius, opts)
		if typeof(target) ~= "Instance" then return end
		opts = type(opts) == "table" and opts or {}
		local existing = target:GetAttribute("NvFxAttached")
		if existing then return end
		target:SetAttribute("NvFxAttached", true)
		radius = tonumber(radius) or 28
		local height = tonumber(target.Size and target.Size.Y.Offset) or 0
		local wantWaves = opts.waves
		if wantWaves == nil then wantWaves = height >= 80 end
		local wantLine = opts.line
		if wantLine == nil then wantLine = height >= 80 end
		local strength = tonumber(opts.strength) or 1
		local baseZ = tonumber(opts.z) or 3
		local tweens = {}
		local elements = {}
		local r = { target = target, strength = strength, elements = elements, waves = {} }

		local function reg(obj)
			elements[#elements + 1] = obj
			return obj
		end
		local function addTween(obj, info, goal)
			local tw = tweenService:Create(obj, info, goal)
			pcall(function() tw:Play() end)
			tweens[#tweens + 1] = tw
		end

		if opts.aura ~= false then
			local aura = reg(createInstance("Frame", {
				Parent = target, Name = "FxAura", Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0,
				BorderSizePixel = 0, ZIndex = baseZ, Active = false,
			}))
			createInstance("UICorner", { Parent = aura, CornerRadius = UDim.new(0, radius) })
			r.auraGrad = createInstance("UIGradient", { Parent = aura, Rotation = 90 })
			r.auraColors = { 1, 2 }
		end

		if wantWaves then
			local waveMask = reg(createInstance("Frame", {
				Parent = target, Name = "FxWaves", Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
				ZIndex = baseZ, Active = false,
			}))
			createInstance("UICorner", { Parent = waveMask, CornerRadius = UDim.new(0, radius) })
			local function band(colorIds, yFrac, heightScale, rotation, duration, peak)
				local frame = createInstance("Frame", {
					Parent = waveMask, Name = "FxWave", AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, yFrac), Size = UDim2.new(1.55, 0, heightScale, 0),
					BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0,
					BorderSizePixel = 0, Rotation = rotation, ZIndex = baseZ, Active = false,
				})
				local grad = createInstance("UIGradient", { Parent = frame, Rotation = 0, Offset = Vector2.new(-0.3, 0) })
				r.waves[#r.waves + 1] = { grad = grad, colors = colorIds, peak = peak }
				addTween(grad, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Offset = Vector2.new(0.3, 0) })
				addTween(frame, TweenInfo.new(duration * 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = rotation + 9, Position = UDim2.fromScale(0.5, yFrac - 0.06) })
			end
			local seed = #records + 1
			band({ 1, 2, 3 }, 0.9, 0.62, -10, 8.5 + (seed % 3), 0.62)
			band({ 2, 3, 1 }, 1.04, 0.42, 9, 10 + (seed % 4), 0.72)
		end

		if opts.sheen ~= false then
			local sheen = reg(createInstance("Frame", {
				Parent = target, Name = "FxSheen", Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0,
				BorderSizePixel = 0, ZIndex = baseZ, Active = false,
			}))
			createInstance("UICorner", { Parent = sheen, CornerRadius = UDim.new(0, radius) })
			r.sheenGrad = createInstance("UIGradient", {
				Parent = sheen, Rotation = 35, Offset = Vector2.new(-0.75, 0),
				Color = ColorSequence.new(Color3.new(1, 1, 1)),
			})
			addTween(r.sheenGrad, TweenInfo.new(5 + (#tostring(target.Name) % 4) * 0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Offset = Vector2.new(0.75, 0) })
		end

		if opts.edge ~= false then
			local edge = reg(createInstance("Frame", {
				Parent = target, Name = "FxEdge", Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = baseZ, Active = false,
			}))
			createInstance("UICorner", { Parent = edge, CornerRadius = UDim.new(0, radius) })
			local stroke = createInstance("UIStroke", {
				Parent = edge, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Thickness = 1.35, Color = Color3.new(1, 1, 1), Transparency = 0,
			})
			pcall(function() stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
			r.edgeGrad = createInstance("UIGradient", { Parent = stroke, Rotation = 0 })
			r.edgeColors = { 1, 2, 3 }
			addTween(r.edgeGrad, TweenInfo.new(9 + (#tostring(target.Name) % 3) * 1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false), { Rotation = 360 })
		end

		if wantLine then
			local line = reg(createInstance("Frame", {
				Parent = target, Name = "FxTopLine", AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, 0, 0, 1),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0,
				BorderSizePixel = 0, ZIndex = baseZ + 1, Active = false,
			}))
			r.lineGrad = createInstance("UIGradient", { Parent = line, Rotation = 0 })
			r.lineColors = { 2, 3 }
		end

		records[#records + 1] = r
		pcall(target.Destroying.Connect, target.Destroying, function()
			for _, tw in tweens do pcall(function() tw:Cancel() end) end
			local idx = table.find(records, r)
			if idx then table.remove(records, idx) end
		end)
		paintRecord(r)
	end

	function API.sync(silent)
		if _nvL then
			_nvL.fxEnabled = state.enabled
			_nvL.fxIntensity = math.floor(state.intensity * 100 + 0.5)
			_nvL.fxColorA = toHex(state.colors[1])
			_nvL.fxColorB = toHex(state.colors[2])
			_nvL.fxColorC = toHex(state.colors[3])
		end
		applyAll()
		if not silent and type(_G._nv_saveSettings) == "function" then pcall(_G._nv_saveSettings) end
	end

	function API.setEnabled(on, silent)
		state.enabled = on and true or false
		API.sync(silent)
	end
	function API.setIntensity(v, silent)
		state.intensity = clamp01((tonumber(v) or 100) / 100)
		API.sync(silent)
	end
	function API.setColors(a, b, c, silent)
		local ca, cb, cc = parseHex(a), parseHex(b), parseHex(c)
		if not ca or not cb or not cc then return false end
		state.colors = { ca, cb, cc }
		API.sync(silent)
		return true
	end
	function API.applyPalette(name, silent)
		local p = PRESETS[name]
		if not p then return false end
		state.colors = { p[1], p[2], p[3] }
		API.sync(silent)
		return true
	end
	function API.presetNames() return PRESET_ORDER end
	function API.preset(name) return PRESETS[name] end
	function API.get()
		return {
			enabled = state.enabled,
			intensity = state.intensity,
			colors = { state.colors[1], state.colors[2], state.colors[3] },
			hex = { toHex(state.colors[1]), toHex(state.colors[2]), toHex(state.colors[3]) },
		}
	end
	function API.paletteName()
		local hex = { toHex(state.colors[1]), toHex(state.colors[2]), toHex(state.colors[3]) }
		for _, name in PRESET_ORDER do
			local p = PRESETS[name]
			if toHex(p[1]) == hex[1] and toHex(p[2]) == hex[2] and toHex(p[3]) == hex[3] then return name end
		end
		return "custom"
	end
	function API.readSettings()
		state.enabled = _nvL.fxEnabled ~= false
		state.intensity = clamp01((tonumber(_nvL.fxIntensity) or 100) / 100)
		state.colors = {
			parseHex(_nvL.fxColorA) or PRESETS.aurora[1],
			parseHex(_nvL.fxColorB) or PRESETS.aurora[2],
			parseHex(_nvL.fxColorC) or PRESETS.aurora[3],
		}
		applyAll()
	end

	_G._nv_fx = API
	return API
end
