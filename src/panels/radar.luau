return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local players = env.players
local runService = env.runService
local screen = env.screen
	local cfg = {range = 100, team = true, rotate = true, size = 170}
	local HALF = (cfg.size - 20) / 2 - 4
	local hud, field, conn = nil, nil, nil
	local dots = {}

	local function dotColor(p)
		if cfg.team and p.Team then
			local ok, col = pcall(function() return p.TeamColor.Color end)
			if ok and typeof(col) == "Color3" then return col end
		end
		return C.ACCENT
	end

	local function makeDot(size, color, z)
		local d = createInstance("Frame", {
			Parent = field,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = z,
		})
		createInstance("UICorner", { Parent = d, CornerRadius = UDim.new(1, 0) })
		return d
	end

	local function buildHud()
		hud = createInstance("Frame", {
			Parent = screen,
			Name = "YunkRadar",
			Size = UDim2.fromOffset(cfg.size, cfg.size),
			Position = UDim2.fromOffset(24, 300),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = true,
			Visible = false,
			ZIndex = 40,
		})
		_G._nv_utilitySurface(hud)
		for _, horizontal in {true, false} do
			createInstance("Frame", {
				Parent = hud,
				Name = "Axis",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = horizontal and UDim2.new(1, -2, 0, 1) or UDim2.new(0, 1, 1, -2),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.85,
				BorderSizePixel = 0,
				ZIndex = 41,
			})
		end
		field = createInstance("Frame", {
			Parent = hud,
			Name = "Field",
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.new(1, -20, 1, -20),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 42,
		})
		makeDot(8, Color3.new(1, 1, 1), 43)
		_cs.makePanelDraggable(hud, hud)
		pcall(_nvL.applyThemeTo, hud)
	end

	local function clearDots()
		for _, d in dots do pcall(function() d:Destroy() end) end
		table.clear(dots)
	end

	local function step()
		local cam = workspace.CurrentCamera
		local myRoot = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
		if not (cam and myRoot) then return end
		local look = cam.CFrame.LookVector
		local fwd = Vector3.new(look.X, 0, look.Z)
		fwd = fwd.Magnitude > 0.01 and fwd.Unit or Vector3.new(0, 0, -1)
		local right = Vector3.new(-fwd.Z, 0, fwd.X)
		local seen = {}
		for _, p in players:GetPlayers() do
			local root = p ~= _nvL.lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then
				seen[p] = true
				local d = dots[p] or makeDot(8, C.ACCENT, 44)
				dots[p] = d
				local rel = root.Position - myRoot.Position
				local x, y
				if cfg.rotate then
					x, y = rel:Dot(right), -rel:Dot(fwd)
				else
					x, y = rel.X, rel.Z
				end
				x, y = x / cfg.range, y / cfg.range
				local m = math.max(math.abs(x), math.abs(y))
				if m > 1 then x, y = x / m, y / m end
				d.Position = UDim2.new(0.5, x * HALF, 0.5, y * HALF)
				d.BackgroundColor3 = dotColor(p)
				d.BackgroundTransparency = m > 1 and 0.6 or 0
			end
		end
		for p, d in dots do
			if not seen[p] then
				pcall(function() d:Destroy() end)
				dots[p] = nil
			end
		end
	end

	local function setOn(on)
		if on and not hud then buildHud() end
		if conn then conn:Disconnect() conn = nil end
		if hud then hud.Visible = on end
		if on then
			conn = runService.RenderStepped:Connect(function() pcall(step) end)
		else
			clearDots()
		end
	end

	_G._radarPanel = makeFloatingPanel(260, 318, 0.5, 0.45)
	_G._radarPanel.Name = "RadarPanel"
	local bar = makePanelTitleBar(_G._radarPanel, "RADAR", function() _G._radarPanel.Visible = false end)
	_cs.makePanelDraggable(_G._radarPanel, bar)

	local K = _G._nv_popC
	local card = K.group(K.body(_G._radarPanel), 0, 260)
	local setRadar = K.toggleRow(card, 0, "Radar", "Players nearby", "compass", false, function(v)
		setOn(v)
		_nvL.notify("Radar", v and "Enabled" or "Disabled")
		if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("radar", v) end
	end)
	_G._nvRadarSetEnable = function(on, fire)
		if setRadar then setRadar(on, fire ~= false) end
	end
	K.line(card, 48)
	K.slider(card, 53, "Range", cfg.range, 25, 1000, function(v)
		cfg.range = v
	end, function(v) return v .. " studs" end)
	K.line(card, 101)
	K.toggleRow(card, 106, "Team colors", "Color players by team", "people", cfg.team, function(v)
		cfg.team = v
	end)
	K.line(card, 154)
	K.toggleRow(card, 159, "Rotate", "Up is where you look", "rotate", cfg.rotate, function(v)
		cfg.rotate = v
	end)
	K.line(card, 207)
	K.slider(card, 212, "Size", cfg.size, 120, 320, function(v)
		cfg.size = v
		HALF = (v - 20) / 2 - 4
		if hud then hud.Size = UDim2.fromOffset(v, v) end
	end, function(v) return v .. " px" end)
	pcall(function() _nvL.applyThemeTo(_G._radarPanel) end)
end
