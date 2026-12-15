return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makeKeybind = env.makeKeybind
local makePanelTitleBar = env.makePanelTitleBar
local players = env.players
local runService = env.runService
local screen = env.screen
local tween = env.tween
local userInputService = env.userInputService
	local ab = {
		aimEnabled = false,
		aimSmooth = 0.99,
		aimTeamCheck = true,
		aimWallCheck = true,
		aimHead = true,
		aimPredict = true,
		aimPredictMult = 1,
		aimKey = "None",
		aimMode = "crosshair",
		aimTargets = "",
		aimTargetSet = nil,
		targetHud = true,
		fovEnabled = true,
		fovSize = 160,
		trigger = false,
		triggerDelay = 60,
		espEnabled = false,
		showBox = true,
		showTracer = true,
		showSkeleton = true,
		showName = true,
		showHealth = true,
		espTeamCheck = true,
		maxDist = 2000,
		lineThick = 1,
		boxColor = C.ACCENT,
		tracerColor = C.ACCENT,
		skelColor = C.ACCENT,
		nameColor = Color3.fromRGB(255, 255, 255),
		healthHigh = Color3.fromRGB(60, 220, 100),
		healthLow = Color3.fromRGB(230, 30, 30),
	}
	_G._nv_featureBrief = _G._nv_featureBrief or {}
	_G._nv_featureBrief.aimbot = function()
		local key = ab.aimKey
		local hold = (key == "None" or key == "MouseButton2") and "Hold right click"
			or key == "MouseButton1" and "Hold left click"
			or key == "MouseButton3" and "Hold middle click"
			or ("Hold " .. tostring(key))
		local parts = {hold .. " to lock on", ab.aimHead and "head" or "body"}
		parts[#parts + 1] = ab.fovEnabled and (tostring(math.floor(ab.fovSize)) .. " FOV") or "no FOV limit"
		if ab.aimWallCheck then parts[#parts + 1] = "visible only" end
		return table.concat(parts, ", ")
	end

	local Camera = workspace.CurrentCamera

	local function abOwnHRP()
		local c = _nvL.lp.Character  return c and c:FindFirstChild("HumanoidRootPart")
	end
	local function abOwnHead()
		local c = _nvL.lp.Character  return c and c:FindFirstChild("Head")
	end
	local function abAimPart(char)
		if not char then return nil end
		if ab.aimHead then
			return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		else
			return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
		end
	end
	local function abAlive(p)
		local char = p.Character
		if not (char and char.Parent) then return false end
		local h = char:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 then return false end
		local ok, state = pcall(function() return h:GetState() end)
		if ok and state == Enum.HumanoidStateType.Dead then return false end
		return char:FindFirstChild("HumanoidRootPart") ~= nil
	end
	local function abSameTeam(p)
		return _nvL.lp.Team and p.Team and p.Team == _nvL.lp.Team
	end
	local function abTargetMatch(p)
		local set = ab.aimTargetSet
		if not set then return true end
		local nm = p.Name:lower()
		local dn = (p.DisplayName or ""):lower()
		for entry in set do
			if nm:find(entry, 1, true) or dn:find(entry, 1, true) then return true end
		end
		return false
	end
	local function abEligAim(p)
		if p == _nvL.lp or not abAlive(p) then return false end
		if ab.aimTeamCheck and abSameTeam(p) then return false end
		if not abTargetMatch(p) then return false end
		return true
	end
	local function abLOS(targetPart)
		if not ab.aimWallCheck then return true end
		local head = abOwnHead()
		if not head or not targetPart then return false end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local excl = {_nvL.lp.Character}
		if targetPart.Parent then table.insert(excl, targetPart.Parent) end
		rp.FilterDescendantsInstances = excl
		rp.IgnoreWater = true
		return workspace:Raycast(head.Position, targetPart.Position - head.Position, rp) == nil
	end
	local function abFovRadius()
		return ab.fovEnabled and ab.fovSize or math.huge
	end

	local function abScreenDist(part)
		local s2, onScreen = Camera:WorldToViewportPoint(part.Position)
		if not onScreen or s2.Z <= 0 then return nil end
		local vp = Camera.ViewportSize
		local dx, dy = s2.X - vp.X / 2, s2.Y - vp.Y / 2
		return math.sqrt(dx * dx + dy * dy)
	end

	local function abValid(part)
		if not (part and part.Parent) then return false end
		local p = players:GetPlayerFromCharacter(part.Parent)
		if not (p and abEligAim(p)) then return false end
		local d = abScreenDist(part)
		if not d or d > abFovRadius() then return false end
		return abLOS(part)
	end

	local function abClosest()
		local hrp = abOwnHRP()  if not hrp then return nil end
		local pick, best = nil, math.huge
		for _, p in players:GetPlayers() do
			if abEligAim(p) then
				local part = abAimPart(p.Character)
				if part and abValid(part) then
					local d = (part.Position - hrp.Position).Magnitude
					if d < best then best = d  pick = part end
				end
			end
		end
		return pick
	end

	local function abCrosshairTarget()
		local pick, best = nil, math.huge
		for _, p in players:GetPlayers() do
			if abEligAim(p) then
				local part = abAimPart(p.Character)
				if part and abValid(part) then
					local d = abScreenDist(part)
					if d and d < best then best = d  pick = part end
				end
			end
		end
		return pick
	end

	local abLockedTarget = nil

	local function abSetTargets(txt)
		ab.aimTargets = txt or ""
		local set, any = {}, false
		for chunk in tostring(ab.aimTargets):gmatch("[^,]+") do
			local n = chunk:match("^%s*(.-)%s*$"):lower()
			if n ~= "" then set[n] = true ; any = true end
		end
		ab.aimTargetSet = any and set or nil
		abLockedTarget = nil
		if any then
			local n = 0 for _ in set do n += 1 end
			_nvL.notify("Aimbot", "Locking to " .. n .. " target" .. (n == 1 and "" or "s"))
		else
			_nvL.notify("Aimbot", "Targeting anyone")
		end
	end

	local function abGetTarget()
		if ab.aimMode == "nearest" then
			return abClosest()
		end
		if abLockedTarget and abValid(abLockedTarget) then
			local char = abLockedTarget.Parent
			local want = abAimPart(char)
			if want and want ~= abLockedTarget and abValid(want) then abLockedTarget = want end
			return abLockedTarget
		end
		abLockedTarget = abCrosshairTarget()
		return abLockedTarget
	end

	local function abPredictPos(part)
		if not part then return nil end
		if not ab.aimPredict then return part.Position end

		local vel = Vector3.zero
		pcall(function()
			vel = part.AssemblyLinearVelocity
		end)

		if vel.Magnitude < 0.05 then
			local char = part.Parent
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if hum then
				vel = hum.MoveDirection * (hum.WalkSpeed or 16)
			end
			if root then
				pcall(function()
					local rootVel = root.AssemblyLinearVelocity
					if rootVel.Magnitude > vel.Magnitude then
						vel = rootVel
					end
				end)
			end
		end

		if vel.Magnitude > 80 then
			vel = vel.Unit * 80
		elseif vel.Magnitude < 0.05 then
			return part.Position
		end

		local pingSec = 0
		pcall(function()
			pingSec = _nvL.lp:GetNetworkPing()
		end)
		local lead = math.clamp(pingSec * 1.5 + (1 / 60), 0, 0.28)
		lead = lead * math.clamp(tonumber(ab.aimPredictMult) or 1, 0, 2)
		return part.Position + vel * lead
	end

	local abHolding = false
	local function abInputMatches(input)
		local key = ab.aimKey
		local t = input.UserInputType
		if key == "None" or key == "MouseButton2" then
			return t == Enum.UserInputType.MouseButton2
		elseif key == "MouseButton1" then
			return t == Enum.UserInputType.MouseButton1
		elseif key == "MouseButton3" then
			return t == Enum.UserInputType.MouseButton3
		else
			return t == Enum.UserInputType.Keyboard and input.KeyCode.Name == key
		end
	end
	userInputService.InputBegan:Connect(function(input, proc)
		if proc or not ab.aimEnabled then return end
		if abInputMatches(input) then abHolding = true end
	end)
	userInputService.InputEnded:Connect(function(input)
		if abInputMatches(input) then abHolding = false ; abLockedTarget = nil end
	end)

	local fovRing, abUpdateFov, abTrigger
	function abUpdateFov()
		local show = ab.aimEnabled and ab.fovEnabled and not _G._nv_menuShown and screen ~= nil
		if not fovRing and show then
			fovRing = createInstance("Frame", {
				Parent = screen,
				Name = "YunkFov",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				Active = false,
				ZIndex = 30,
			})
			createInstance("UICorner", { Parent = fovRing, CornerRadius = UDim.new(1, 0) })
			createInstance("UIStroke", { Parent = fovRing, Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.45 })
		end
		if not fovRing then return end
		fovRing.Visible = show
		if show then
			local sc = fovRing.AbsoluteSize.X > 0 and fovRing.Size.X.Offset > 0 and fovRing.AbsoluteSize.X / fovRing.Size.X.Offset or 1
			local d = ab.fovSize * 2 / sc
			fovRing.Size = UDim2.fromOffset(d, d)
			local stroke = fovRing:FindFirstChildOfClass("UIStroke")
			if stroke then stroke.Color = typeof(_G._nv_themeColor) == "Color3" and _G._nv_themeColor or Color3.new(1, 1, 1) end
		end
	end

	local trigNext, trigSeen = 0, nil
	function abTrigger()
		if not ab.trigger or _G._nv_menuShown or userInputService:GetFocusedTextBox() then trigSeen = nil return end
		local hit = _nvL.lp:GetMouse().Target
		local char = hit and hit:FindFirstAncestorOfClass("Model")
		local p = char and players:GetPlayerFromCharacter(char)
		if not (p and abEligAim(p)) then trigSeen = nil return end
		local now = os.clock()
		if trigSeen ~= p then trigSeen = p trigNext = now + ab.triggerDelay / 1000 return end
		if now < trigNext then return end
		trigNext = now + 0.09
		if type(mouse1click) == "function" then
			pcall(mouse1click)
		else
			pcall(function()
				local vim = game:GetService("VirtualInputManager")
				local m = userInputService:GetMouseLocation()
				vim:SendMouseButtonEvent(m.X, m.Y, 0, true, game, 0)
				vim:SendMouseButtonEvent(m.X, m.Y, 0, false, game, 0)
			end)
		end
	end

	runService.RenderStepped:Connect(function()
		Camera = workspace.CurrentCamera

		local hudPlayer = nil
		_G._nv_aimLock, _G._nv_aimHud = nil, ab.targetHud
		if abHolding and ab.aimEnabled then
			local target = abGetTarget()
			local lockPlayer = target and players:GetPlayerFromCharacter(target.Parent) or nil
			_G._nv_aimLock = lockPlayer
			if ab.targetHud then hudPlayer = lockPlayer end
			if target then
				local aimPos = abPredictPos(target) or target.Position
				local goal = CFrame.new(Camera.CFrame.Position, aimPos)
				if ab.aimSmooth >= 0.99 then
					Camera.CFrame = goal
				else
					Camera.CFrame = Camera.CFrame:Lerp(goal, ab.aimSmooth)
				end
			end
		end

		if _G._nv_targetHud then pcall(_G._nv_targetHud, hudPlayer) end

		abUpdateFov()
		abTrigger()
	end)




	local function _setup()
		local PANEL_W, PANEL_H = 322, 520

		_G._aimbotPanel = makeFloatingPanel(PANEL_W, PANEL_H, 0.84, 0.5)
		_G._aimbotPanel.Name = "AimbotPanel"
		_G._aimbotPanel.BackgroundTransparency = 0
		_G._aimbotPanel.ClipsDescendants = true

		local abBar = makePanelTitleBar(_G._aimbotPanel, "Aimbot", function()
			_G._aimbotPanel.Visible = false
		end)
		_cs.makePanelDraggable(_G._aimbotPanel, abBar)

		local abTop = tonumber(_G._aimbotPanel:GetAttribute("UtilityTitleHeight")) or 34
		local scroll = createInstance("ScrollingFrame", {
			Parent = _G._aimbotPanel,
			Name = "AimbotScroll",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, abTop),
			Size = UDim2.new(1, 0, 1, -abTop),
			CanvasSize = UDim2.new(0, 0, 0, 0),
		})
		pcall(function() scroll.AutomaticCanvasSize = Enum.AutomaticSize.None end)
		scroll.ScrollBarThickness = 0
		scroll.ScrollBarImageColor3 = C.ACCENT
		scroll.ScrollBarImageTransparency = 1
		scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		scroll.ElasticBehavior = Enum.ElasticBehavior.Never
		scroll.ZIndex = 155
		scroll.ClipsDescendants = true
		if _G._nv_scrollFade then pcall(_G._nv_scrollFade, scroll) end

		do
			local scrollFadeToken = 0
			local function wakeScrollbar()
				scrollFadeToken = scrollFadeToken + 1
				local myToken = scrollFadeToken
				tween(scroll, TweenInfo.new(0.2), {ScrollBarImageTransparency = 0})
				task.delay(1.5, function()
					if scrollFadeToken == myToken then
						tween(scroll, TweenInfo.new(0.5), {ScrollBarImageTransparency = 1})
					end
				end)
			end
			scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(wakeScrollbar)
			scroll.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseWheel then
					wakeScrollbar()
				end
			end)
		end

		do
			local K = _G._nv_popKit
			local W = PANEL_W - 36
			local Y = 8

			local TW = math.floor((W - 10) / 2)
			local setAimEnable = K.featureTile(scroll, 18, Y, TW, 84, {
				tint = "red", icon = "target", label = "Aimbot", default = ab.aimEnabled,
				callback = function(v)
					ab.aimEnabled = v
					_nvL.notify("Aimbot", v and "Enabled" or "Disabled")
					if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("aimbot", v) end
				end,
			})
			_G._nvAimbotSetEnable = function(on, fire)
				if setAimEnable then setAimEnable(on, fire ~= false) end
			end
			K.featureTile(scroll, 18 + TW + 10, Y, TW, 84, {
				tint = "orange", icon = "flash", label = "Triggerbot", default = ab.trigger,
				callback = function(v)
					ab.trigger = v
					_nvL.notify("Triggerbot", v and "Enabled" or "Disabled")
				end,
			})
			Y = Y + 84 + 14

			K.caption(scroll, "Targeting", 18, Y, W)  Y = Y + 20
			local aim = K.group(scroll, 18, Y, W, 176)
			K.toggleRow(aim, 0, W, "Aim at head", nil, true, function(v)
				ab.aimHead = v
				_nvL.notify("Aimbot", v and "Targeting head" or "Targeting torso")
			end, true)
			K.toggleRow(aim, 44, W, "Wall check", nil, ab.aimWallCheck, function(v) ab.aimWallCheck = v end, true)
			K.toggleRow(aim, 88, W, "Ignore teammates", nil, ab.aimTeamCheck, function(v) ab.aimTeamCheck = v end, true)
			K.toggleRow(aim, 132, W, "Target HUD", "Show who you lock on to", ab.targetHud, function(v)
				ab.targetHud = v
				if not v and _G._nv_targetHud then pcall(_G._nv_targetHud, nil) end
			end)
			Y = Y + 176 + 14

			K.caption(scroll, "FOV", 18, Y, W)  Y = Y + 20
			local fov = K.group(scroll, 18, Y, W, 96)
			K.toggleRow(fov, 0, W, "FOV circle", "Only aim inside the circle", ab.fovEnabled, function(v)
				ab.fovEnabled = v
				abLockedTarget = nil
			end, true)
			K.slider(fov, 0, 44, W, "Size", 40, 500, ab.fovSize, function(v)
				ab.fovSize = v
			end, function(v) return v .. " px" end)
			Y = Y + 96 + 14

			K.caption(scroll, "Feel", 18, Y, W)  Y = Y + 20
			local feel = K.group(scroll, 18, Y, W, 140)
			K.toggleRow(feel, 0, W, "Low smooth", "Drag onto the target", ab.aimSmooth < 0.99, function(v)
				ab.aimSmooth = v and 0.18 or 0.99
			end, true)
			K.toggleRow(feel, 44, W, "Prediction", "Lead moving targets", ab.aimPredict, function(v)
				ab.aimPredict = v
				_nvL.notify("Aimbot", v and "Prediction on" or "Prediction off")
			end, true)
			local predDefault = math.clamp(math.round((ab.aimPredictMult or 1) * 10), 0, 20)
			K.slider(feel, 0, 88, W, "Strength", 0, 20, predDefault, function(v)
				ab.aimPredictMult = v * 0.1
			end, function(v) return string.format("%.1fx", v * 0.1) end)
			Y = Y + 140 + 14

			K.caption(scroll, "Triggerbot", 18, Y, W)  Y = Y + 20
			local trg = K.group(scroll, 18, Y, W, 52)
			K.slider(trg, 0, 0, W, "Delay", 0, 300, ab.triggerDelay, function(v)
				ab.triggerDelay = v
			end, function(v) return v .. " ms" end)
			Y = Y + 52 + 14

			K.caption(scroll, "Control", 18, Y, W)  Y = Y + 20
			local ctl = K.group(scroll, 18, Y, W, 88)
			K.keybindRow(makeKeybind(ctl, 0, "Hold key", "None", function(kName)
				ab.aimKey = kName
			end, true, true))
			K.line(ctl, 14, 44, W - 14)
			local modeRow = createInstance("Frame", { Parent = ctl, Name = "Mode", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 44), Size = UDim2.fromOffset(W, 44), ZIndex = 19 })
			K.rowText(modeRow, "Target", nil, W - 190)
			K.chips(modeRow, W - 14 - 176, 8, 176, {"Crosshair", "Nearest"}, 1, function(_, v)
				ab.aimMode = v == "Nearest" and "nearest" or "crosshair"
				abLockedTarget = nil
			end)
			Y = Y + 88 + 14

			K.caption(scroll, "ESP", 18, Y, W)  Y = Y + 20
			local espG = K.group(scroll, 18, Y, W, 132)
			local espRow = createInstance("Frame", { Parent = espG, Name = "EspMode", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(W, 44), ZIndex = 19 })
			K.rowText(espRow, "Show", nil, W - 220)
			local espModes = {"off", "esp", "chams"}
			local curMode = _G._visGetMode and _G._visGetMode() or "off"
			K.chips(espRow, W - 14 - 200, 8, 200, {"Off", "ESP", "Chams"}, curMode == "esp" and 2 or curMode == "chams" and 3 or 1, function(i)
				local m = espModes[i]
				if _G._visSetMode then _G._visSetMode(m) end
				if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("esp", m == "esp") end
				if _G._nvEspPanelSync then pcall(_G._nvEspPanelSync, m) end
				_nvL.notify("ESP", m == "off" and "Disabled" or (m == "esp" and "ESP on" or "Chams on"))
			end)
			K.line(espG, 14, 44, W - 14)
			K.toggleRow(espG, 44, W, "Team colors", nil, _G._nvEspTeam and _G._nvEspTeam.useTeamColor, function(v)
				if _G._nvEspTeam then _G._nvEspTeam.useTeamColor = v and true or false end
				if _G._nvEspTeamPing then _G._nvEspTeamPing() end
			end, true)
			K.toggleRow(espG, 88, W, "Tracers", "Lines to every player", _G._visGetTracers and _G._visGetTracers() or false, function(v)
				if _G._visSetTracers then _G._visSetTracers(v) end
			end)
			Y = Y + 132 + 14

			K.caption(scroll, "Lock to players", 18, Y, W)  Y = Y + 20
			local targetsBox = K.field(scroll, 18, Y, W, "Names, comma-separated (blank = anyone)", ab.aimTargets)
			targetsBox.FocusLost:Connect(function()
				abSetTargets(targetsBox.Text)
			end)
			Y = Y + 36 + 18

			scroll.CanvasSize = UDim2.new(0, 0, 0, Y)
		end

	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._aimbotPanel) end)
end
