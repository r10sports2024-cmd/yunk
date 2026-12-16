return function(env)
local createInstance = env.createInstance
local pill = env.pill
local runService = env.runService
local wrapSg = env.wrapSg
	if not (wrapSg and pill and createInstance and runService) then return end
	local tweenService = game:GetService("TweenService")

	local VIOLET = Color3.fromRGB(154, 112, 255)
	local CYAN = Color3.fromRGB(84, 198, 255)
	local PINK = Color3.fromRGB(255, 108, 190)
	local PALETTE = { VIOLET, CYAN, PINK }

	local canvas = createInstance("CanvasGroup", {
		Parent = wrapSg,
		Name = "YunkWavesFx",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 4,
	})
	pcall(function() canvas.Interactable = false end)

	-- soft aurora ribbons behind everything
	local ribbons = {}
	local function ribbon(colorA, colorB, colorC, yFrac, height, rotation, speed, phase, transparency)
		local f = createInstance("Frame", {
			Parent = canvas,
			Name = "Aurora",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, yFrac, 0),
			Size = UDim2.new(1.45, 0, 0, height),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = transparency,
			BorderSizePixel = 0,
			Rotation = rotation,
			ZIndex = 1,
		})
		createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(1, 0) })
		local g = createInstance("UIGradient", {
			Parent = f,
			Rotation = 0,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, colorA),
				ColorSequenceKeypoint.new(0.5, colorB),
				ColorSequenceKeypoint.new(1, colorC),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.22, 0.72),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(0.78, 0.72),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
		ribbons[#ribbons + 1] = { f = f, g = g, yFrac = yFrac, rotation = rotation, speed = speed, phase = phase }
	end
	ribbon(VIOLET, CYAN, PINK, 0.80, 190, -10, 0.34, 0.0, 0.34)
	ribbon(CYAN, VIOLET, PINK, 0.70, 150, 8, 0.26, 2.1, 0.42)
	ribbon(PINK, VIOLET, CYAN, 0.92, 170, -4, 0.42, 4.0, 0.40)

	-- flowing wave lines near the bottom edge
	local WAVE_COLS = 28
	local waves = {}
	local function makeWave(color, baseFrac, ampFrac, cycles, speed, phase, thickness, transparency)
		local cols = {}
		for i = 0, WAVE_COLS - 1 do
			local x = i / (WAVE_COLS - 1)
			local c = createInstance("Frame", {
				Parent = canvas,
				Name = "Wave",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(x, 0, 1, 0),
				Size = UDim2.new(1 / WAVE_COLS, 2, 0, thickness),
				BackgroundColor3 = color,
				BackgroundTransparency = transparency,
				BorderSizePixel = 0,
				ZIndex = 3,
			})
			cols[#cols + 1] = { f = c, x = x }
		end
		waves[#waves + 1] = { cols = cols, baseFrac = baseFrac, ampFrac = ampFrac, cycles = cycles, speed = speed, phase = phase, transparency = transparency }
	end
	makeWave(VIOLET, 0.085, 0.045, 1.15, 1.15, 0.0, 2, 0.42)
	makeWave(CYAN, 0.065, 0.032, 1.65, 0.85, 1.7, 1.6, 0.52)
	makeWave(PINK, 0.115, 0.024, 2.25, 1.45, 3.4, 1.4, 0.64)

	-- drifting glow particles
	local dots = {}
	for i = 1, 18 do
		local size = 2 + math.random() * 3.5
		local color = PALETTE[math.random(1, #PALETTE)]
		local f = createInstance("Frame", {
			Parent = canvas,
			Name = "Dust",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(math.random(), math.random()),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.3 + math.random() * 0.5,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(1, 0) })
		dots[#dots + 1] = {
			f = f,
			x = math.random(),
			y = math.random(),
			speed = 0.014 + math.random() * 0.032,
			sway = 0.008 + math.random() * 0.02,
			phase = math.random() * 6.28,
			base = 0.3 + math.random() * 0.45,
		}
	end

	-- little wave pulse when the interface opens
	local function burst()
		for k = 1, 2 do
			local ring = createInstance("Frame", {
				Parent = canvas,
				Name = "OpenRing",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.52),
				Size = UDim2.fromOffset(80, 80),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 6,
			})
			createInstance("UICorner", { Parent = ring, CornerRadius = UDim.new(1, 0) })
			local stroke = createInstance("UIStroke", {
				Parent = ring,
				Color = k == 1 and VIOLET or CYAN,
				Thickness = k == 1 and 2 or 1.5,
				Transparency = 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			})
			task.delay((k - 1) * 0.11, function()
				if not ring.Parent then return end
				pcall(function()
					tweenService:Create(ring, TweenInfo.new(0.95, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						Size = UDim2.fromOffset(620, 620),
					}):Play()
					tweenService:Create(stroke, TweenInfo.new(0.95, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						Transparency = 1,
						Thickness = 0,
					}):Play()
				end)
				task.delay(1.0, function() pcall(function() ring:Destroy() end) end)
			end)
		end
		for _ = 1, 22 do
			local size = 3 + math.random() * 4
			local dot = createInstance("Frame", {
				Parent = canvas,
				Name = "OpenSpark",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.52),
				Size = UDim2.fromOffset(size, size),
				BackgroundColor3 = PALETTE[math.random(1, #PALETTE)],
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				ZIndex = 7,
			})
			createInstance("UICorner", { Parent = dot, CornerRadius = UDim.new(1, 0) })
			local ang = math.random() * math.pi * 2
			local dist = 110 + math.random() * 300
			local dx = math.cos(ang) * dist
			local dy = math.sin(ang) * dist * 0.62 + 30
			local dur = 0.65 + math.random() * 0.55
			pcall(function()
				tweenService:Create(dot, TweenInfo.new(dur, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Position = UDim2.new(0.5, dx, 0.52, dy),
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(1, 1),
				}):Play()
			end)
			task.delay(dur + 0.06, function() pcall(function() dot:Destroy() end) end)
		end
	end

	local alpha = 0
	local wasOpen = false
	local clock = 0
	local acc = 0
	local burstArmed = false

	local conn
	conn = runService.RenderStepped:Connect(function(dt)
		if canvas.Parent == nil then
			if conn then conn:Disconnect(); conn = nil end
			return
		end
		local open = pill.expanded == true
		if open and not wasOpen then
			burstArmed = true
		end
		wasOpen = open

		local target = open and 1 or 0
		alpha += (target - alpha) * (1 - math.exp(-dt * (open and 7 or 9)))
		if math.abs(alpha - target) < 0.005 then alpha = target end
		canvas.Visible = alpha > 0.01
		if not canvas.Visible then return end
		canvas.GroupTransparency = 1 - alpha
		if burstArmed and alpha > 0.35 then
			burstArmed = false
			burst()
		end

		acc += dt
		if acc < 1 / 30 then return end
		local step = acc
		clock += step
		acc = 0
		local t = clock

		for _, rb in ribbons do
			local s = math.sin(t * rb.speed + rb.phase)
			local c = math.cos(t * rb.speed * 0.7 + rb.phase)
			rb.f.Rotation = rb.rotation + s * 7
			rb.f.Position = UDim2.new(0.5 + c * 0.05, 0, rb.yFrac + s * 0.035, 0)
			pcall(function() rb.g.Offset = Vector2.new(s * 0.22, 0) end)
		end

		local size = canvas.AbsoluteSize
		local vh = math.max(size.Y, 1)
		for _, w in waves do
			for _, col in w.cols do
				local y = (w.baseFrac + math.sin(col.x * w.cycles * math.pi * 2 + t * w.speed + w.phase) * w.ampFrac
					+ math.sin(col.x * w.cycles * 3.1 + t * w.speed * 0.6 + w.phase) * w.ampFrac * 0.28) * vh
				col.f.Position = UDim2.new(col.x, 0, 1, -y)
			end
		end

		for _, d in dots do
			d.y -= d.speed * step
			if d.y < -0.04 then
				d.y = 1.04
				d.x = math.random()
			end
			local x = d.x + math.sin(t * 0.5 + d.phase) * d.sway
			d.f.Position = UDim2.fromScale(x, d.y)
			d.f.BackgroundTransparency = math.clamp(d.base + math.sin(t * 1.8 + d.phase) * 0.25, 0.05, 0.95)
		end
	end)

	_G._nv_wavesFx = {
		burst = burst,
		canvas = canvas,
	}
end
