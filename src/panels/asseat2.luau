return function(env)
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local getRootPart = env.getRootPart
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local players = env.players
local runService = env.runService
local userInputService = env.userInputService
	local ASSEAT_ANIM = "93126583360867"
	local SEAT_OFFSET = CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 2.35, 0.1)
	local setPicking
	local st = {
		enabled = false,
		target = nil,
		pickConn = nil,
		followConn = nil,
		physConn = nil,
		diedConn = nil,
		track = nil,
		parts = {},
		statusLbl = nil,
		setToggle = nil,
	}
	_G._nvAsseat2 = st

	local function clearPhysRoot()
		pcall(function()
			if typeof(sethiddenproperty) ~= "function" then return end
			local r = getRootPart(_nvL.lp.Character)
			if r and r.Parent then
				_G._nv_setRepRoot(r, nil)
			end
		end)
	end

	local function clearParts()
		for _, part in st.parts do
			pcall(function() part:Destroy() end)
		end
		st.parts = {}
	end

	local function stopAnim()
		if st.track then
			pcall(function() st.track:Stop(0) end)
			st.track = nil
		end
	end

	local function stopFollow()
		if st.followConn then st.followConn:Disconnect()  st.followConn = nil end
		if st.renderConn then st.renderConn:Disconnect()  st.renderConn = nil end
		if st.physConn then st.physConn:Disconnect()  st.physConn = nil end
		if st.diedConn then st.diedConn:Disconnect()  st.diedConn = nil end
		if st.collideSave then
			for _, it in st.collideSave do
				local part, wasCol, wasQuery, wasTouch = it[1], it[2], it[3], it[4]
				if part and part.Parent then
					pcall(function()
						part.CanCollide = wasCol
						if wasQuery ~= nil then part.CanQuery = wasQuery end
						if wasTouch ~= nil then part.CanTouch = wasTouch end
					end)
				end
			end
			st.collideSave = nil
		end
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam and st.savedCamSubject ~= nil then
				cam.CameraSubject = st.savedCamSubject
			end
		end)
		st.savedCamSubject = nil
		pcall(function()
			local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.PlatformStand = false
				hum.AutoRotate = true
				if st.savedCamOffset then hum.CameraOffset = st.savedCamOffset end
			end
		end)
		st.savedCamOffset = nil
		clearParts()
		clearPhysRoot()
		st.target = nil
	end

	local function stopAll()
		stopFollow()
		stopAnim()
		if st.statusLbl then st.statusLbl.Text = "Click a target" end
	end

	local function playAnim()
		stopAnim()
		local char = _nvL.lp.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = createInstance("Animator", { Parent = hum })
		end

		local anim = nil
		local okObjs, objs = pcall(function()
			return game:GetObjects("rbxassetid://" .. ASSEAT_ANIM)
		end)
		if okObjs and objs and #objs > 0 then
			local item = objs[1]
			if item:IsA("Animation") then
				anim = item
			else
				anim = item:FindFirstChildWhichIsA("Animation", true)
			end
		end
		if not anim then
			anim = createInstance("Animation", { AnimationId = "rbxassetid://" .. ASSEAT_ANIM })
		end

		local okTrack, track = pcall(function()
			return animator:LoadAnimation(anim)
		end)
		if okTrack and track then
			pcall(function()
				track.Priority = Enum.AnimationPriority.Action4
				track.Looped = true
				track:Play()
			end)
			st.track = track
		end
	end

	local function startFollow(plr)
		stopFollow()
		st.target = plr
		local char = _nvL.lp.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local myRoot = getRootPart(char)
		if not myRoot then return end

		st.diedConn = hum.Died:Connect(function()
			stopAll()
			st.enabled = false
			setPicking(false)
			if st.setToggle then st.setToggle(false, false) end
			_nvL.notify("Asseat2", "Disabled")
		end)

		st.collideSave = {}
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") then
				st.collideSave[#st.collideSave + 1] = {d, d.CanCollide, d.CanQuery, d.CanTouch}
				pcall(function()
					d.CanCollide = false
					d.CanQuery = false
					d.CanTouch = false
				end)
			end
		end
		pcall(function()
			hum.PlatformStand = true
			hum.AutoRotate = false
			st.savedCamOffset = hum.CameraOffset
			hum.CameraOffset = Vector3.zero
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		end)

		st.physConn = runService.Heartbeat:Connect(function()
			local target = st.target
			local plrChar = target and target.Character
			local root = getRootPart(_nvL.lp.Character)
			if not (plrChar and root and root.Parent) then return end
			local tp = getRootPart(plrChar) or plrChar:FindFirstChild("Head")
			if not tp then return end
			pcall(function()
				if typeof(sethiddenproperty) == "function" then
					_G._nv_setRepRoot(root, tp)
				end
			end)
		end)

		local function applySeat()
			local target = st.target
			local plrChar = target and target.Character
			local myChar = _nvL.lp.Character
			if not (target and players:FindFirstChild(target.Name) and plrChar and myChar) then
				return false
			end
			local head = plrChar:FindFirstChild("Head")
			local charRoot = getRootPart(myChar)
			if not (head and charRoot) then
				return false
			end
			pcall(function()
				charRoot.CFrame = head.CFrame * SEAT_OFFSET
				charRoot.AssemblyLinearVelocity = Vector3.zero
				charRoot.AssemblyAngularVelocity = Vector3.zero
			end)
			return true
		end

		st.followConn = runService.PreSimulation:Connect(function()
			if not applySeat() then
				stopFollow()
				stopAnim()
				if st.statusLbl then st.statusLbl.Text = "Click a target" end
			end
		end)
		st.renderConn = runService.RenderStepped:Connect(function()
			applySeat()
		end)

		playAnim()
		if st.statusLbl then
			st.statusLbl.Text = "Seated: " .. tostring(plr.DisplayName or plr.Name)
		end
	end

	local function resolvePlayerFromPart(part)
		if not part then return nil end
		local model = part:FindFirstAncestorOfClass("Model")
		if not model then return nil end
		local plr = players:GetPlayerFromCharacter(model)
		if plr and plr ~= _nvL.lp then return plr end
		return nil
	end

	local function isOverAsseat2Panel(screenPos)
		local panel = _G._asseat2Panel
		if not panel or not panel.Parent then return false end
		local inset = game:GetService("GuiService"):GetGuiInset()
		local function shown(obj)
			if not obj.Visible then return false end
			local root = obj:FindFirstAncestorWhichIsA("LayerCollector")
			if not root or (root:IsA("ScreenGui") and not root.Enabled) then return false end
			local point = (root:IsA("ScreenGui") and root.IgnoreGuiInset) and screenPos or (screenPos - inset)
			local up = obj.Parent
			while up and up ~= root do
				if up:IsA("GuiObject") then
					if not up.Visible then return false end
					if up.ClipsDescendants or up:IsA("ScrollingFrame") or up:IsA("CanvasGroup") then
						local at, size = up.AbsolutePosition, up.AbsoluteSize
						if point.X < at.X or point.Y < at.Y or point.X > at.X + size.X or point.Y > at.Y + size.Y then return false end
					end
				end
				up = up.Parent
			end
			return true
		end
		local function blocks(obj)
			return obj == panel or obj:IsDescendantOf(panel) or obj:IsA("GuiButton") or obj:IsA("TextBox") or obj.BackgroundTransparency < 0.95
		end
		local host = panel:FindFirstAncestorOfClass("ScreenGui")
		if host and host.Enabled then
			local point = host.IgnoreGuiInset and screenPos or (screenPos - inset)
			for _, obj in host:GetDescendants() do
				if obj:IsA("GuiObject") and obj.Visible and blocks(obj) then
					local at, size = obj.AbsolutePosition, obj.AbsoluteSize
					if point.X >= at.X and point.Y >= at.Y and point.X <= at.X + size.X and point.Y <= at.Y + size.Y and shown(obj) then
						return true
					end
				end
			end
		end
		local playerGui = _nvL.lp:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			local ok, objs = pcall(function() return playerGui:GetGuiObjectsAtPosition(screenPos.X - inset.X, screenPos.Y - inset.Y) end)
			if ok and type(objs) == "table" then
				for _, obj in objs do
					if blocks(obj) and shown(obj) then return true end
				end
			end
		end
		return false
	end

	local function tryPickAt(screenPos)
		if isOverAsseat2Panel(screenPos) then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local ray = cam:ViewportPointToRay(screenPos.X, screenPos.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local exclude = {}
		if _nvL.lp.Character then exclude[1] = _nvL.lp.Character end
		params.FilterDescendantsInstances = exclude
		local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
		if not result or not result.Instance then return end
		local plr = resolvePlayerFromPart(result.Instance)
		if not plr then return end
		startFollow(plr)
		_nvL.notify("Asseat2", "Seated on " .. tostring(plr.DisplayName or plr.Name))
	end

	function setPicking(on)
		if st.pickConn then
			st.pickConn:Disconnect()
			st.pickConn = nil
		end
		if not on then return end
		st.pickConn = userInputService.InputBegan:Connect(function(input, gp)
			if gp or not st.enabled then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				tryPickAt(userInputService:GetMouseLocation())
			elseif input.UserInputType == Enum.UserInputType.Touch then
				local inset = game:GetService("GuiService"):GetGuiInset()
				tryPickAt(Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y))
			end
		end)
	end

	local function setEnabled(v, silent)
		st.enabled = v and true or false
		if not st.enabled then
			setPicking(false)
			stopAll()
			if not silent then _nvL.notify("Asseat2", "Disabled") end
		else
			setPicking(true)
			if st.statusLbl then st.statusLbl.Text = "Click a target" end
			if not silent then _nvL.notify("Asseat2", "Enabled ,  Click a target") end
		end
	end

	task.spawn(function()
		repeat
			local prof = _G._nv_profileRuntime
			if prof and prof.track then prof:track("asseat2", st.enabled == true) end
			task.wait(0.2)
		until _G._asseat2Panel and not _G._asseat2Panel.Parent
	end)

	_G._nvAsseat2Stop = function()
		setPicking(false)
		stopAll()
		st.enabled = false
		if st.setToggle then st.setToggle(false, false) end
	end

	local function _setup()
		_G._asseat2Panel = makeFloatingPanel(260, 144, 0.5, 0.5)
		_G._asseat2Panel.Name = "Asseat2Panel"
		_G._asseat2Panel.BackgroundTransparency = 0

		local bar = makePanelTitleBar(_G._asseat2Panel, "Ass-eat 2", function()
			_G._asseat2Panel.Visible = false
		end)
		_cs.makePanelDraggable(_G._asseat2Panel, bar)

		local K = _G._nv_popKit
		local body = K.body(_G._asseat2Panel)
		local setToggle, _, status = K.featureTile(body, 18, 8, 224, 84, {
			tint = "teal", icon = "people", label = "Ass-eat 2", note = "Click a target",
			callback = function(v)
				setEnabled(v, false)
				if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("asseat2", v) end
			end,
		})
		st.statusLbl = status
		st.setToggle = setToggle
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._asseat2Panel) end)
	_G._nvPanelEnable = _G._nvPanelEnable or {}
	_G._nvPanelEnable.asseat2 = {
		ensure = function()
			_G._nvEnsurePanel("_asseat2Panel", _G._initAsseat2Panel or _initAsseat2Panel)
			if _G._asseat2Panel then _G._asseat2Panel.Visible = true end
		end,
		setOn = function(on, fire)
			local st = _G._nvAsseat2
			if st and st.setToggle then st.setToggle(on, fire ~= false) end
		end,
	}
end
