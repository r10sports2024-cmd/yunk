return function(env)
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local screen = env.screen
local tween = env.tween
	local HUD_FONT = "rbxasset://fonts/families/Montserrat.json"
	local th = {player = nil, shown = false, hideAt = 0, hp = 1}
	local function healthColor(hp)
		if hp > 0.6 then return Color3.fromRGB(78, 229, 154) end
		if hp > 0.3 then return Color3.fromRGB(255, 170, 64) end
		return Color3.fromRGB(255, 92, 92)
	end
	local function build()
		local f = createInstance("Frame", {
			Parent = screen,
			Name = "YunkTargetHud",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.64, 0),
			Size = UDim2.fromOffset(250, 72),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = true,
			Visible = false,
			ZIndex = 40,
		})
		_G._nv_utilitySurface(f)
		local surface = f:FindFirstChild("UtilitySurface")
		for _, c in {f:FindFirstChildOfClass("UICorner"), surface and surface:FindFirstChildOfClass("UICorner")} do
			if c then c.CornerRadius = UDim.new(0, 18) end
		end
		local scale = createInstance("UIScale", { Parent = f })
		local avatar = createInstance("ImageLabel", {
			Parent = f,
			Name = "Avatar",
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(48, 48),
			BackgroundColor3 = Color3.fromRGB(40, 40, 44),
			BorderSizePixel = 0,
			ZIndex = 42,
		})
		createInstance("UICorner", { Parent = avatar, CornerRadius = UDim.new(0, 12) })
		local name = createInstance("TextLabel", {
			Parent = f,
			Name = "Name",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(72, 11),
			Size = UDim2.new(1, -86, 0, 18),
			FontFace = Font.new(HUD_FONT, Enum.FontWeight.Bold),
			TextSize = 15,
			TextColor3 = Color3.fromRGB(242, 242, 244),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 42,
		})
		local track = createInstance("Frame", {
			Parent = f,
			Name = "Health",
			Position = UDim2.fromOffset(72, 34),
			Size = UDim2.new(1, -86, 0, 6),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			ZIndex = 42,
		})
		createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
		local fill = createInstance("Frame", {
			Parent = track,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = healthColor(1),
			BorderSizePixel = 0,
			ZIndex = 43,
		})
		createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
		local sub = createInstance("TextLabel", {
			Parent = f,
			Name = "Sub",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(72, 45),
			Size = UDim2.new(1, -86, 0, 15),
			FontFace = Font.new(HUD_FONT, Enum.FontWeight.Medium),
			TextSize = 12,
			TextColor3 = Color3.fromRGB(154, 154, 162),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 42,
		})
		_cs.makePanelDraggable(f, f)
		th.frame, th.scale, th.avatar, th.name, th.fill, th.sub = f, scale, avatar, name, fill, sub
	end
	local OPEN = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local CLOSE = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local function show(on)
		if on == th.shown then return end
		th.shown = on
		th.token = (th.token or 0) + 1
		local token = th.token
		local f = th.frame
		if on then
			if not f.Visible then
				if _G._nv_frameFade then _G._nv_frameFade(f, 1) end
				th.scale.Scale = 0.92
			end
			f.Visible = true
			if _G._nv_frameFade then _G._nv_frameFade(f, 0, OPEN) end
			tween(th.scale, OPEN, {Scale = 1})
		else
			if _G._nv_frameFade then _G._nv_frameFade(f, 1, CLOSE) end
			tween(th.scale, CLOSE, {Scale = 0.94})
			task.delay(CLOSE.Time, function()
				if th.token == token and not th.shown and th.frame then th.frame.Visible = false end
			end)
		end
	end
	_G._nv_targetHud = function(player)
		if not screen then return end
		if not th.frame then build() end
		local now = os.clock()
		local char = player and player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (player and hum and hum.Health > 0) then
			if th.shown and now >= th.hideAt then show(false) end
			return
		end
		th.hideAt = now + 0.45
		if th.player ~= player then
			th.player = player
			th.avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(player.UserId) .. "&w=60&h=60"
			th.name.Text = player.DisplayName
			th.hp = hum.MaxHealth > 0 and hum.Health / hum.MaxHealth or 1
		end
		local hp = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 1
		th.hp = th.hp + (hp - th.hp) * 0.25
		th.fill.Size = UDim2.fromScale(th.hp, 1)
		th.fill.BackgroundColor3 = healthColor(hp)
		local myRoot = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
		local root = char:FindFirstChild("HumanoidRootPart")
		local dist = (myRoot and root) and math.floor((myRoot.Position - root.Position).Magnitude + 0.5) or 0
		th.sub.Text = math.floor(hp * 100 + 0.5) .. "% - " .. dist .. " studs"
		if _G._nv_menuShown then
			show(false)
			return
		end
		show(true)
	end
end
