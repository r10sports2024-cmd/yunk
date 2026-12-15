return function(env)
local _isMobile = env._isMobile
local _mv = env._mv
local _nvL = env._nvL
local createInstance = env.createInstance
local getRootPart = env.getRootPart
local runService = env.runService
local userInputService = env.userInputService
local function restoreFlyHumanoid(h, root)
	if h then
		pcall(function()
			h.PlatformStand = false
			h.Sit = false
			h.AutoRotate = true
			h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
			h:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
			h:SetStateEnabled(Enum.HumanoidStateType.Running, true)
			h:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
			h:ChangeState(Enum.HumanoidStateType.GettingUp)
		end)
		task.defer(function()
			if not h or not h.Parent then return end
			pcall(function()
				if h.PlatformStand then h.PlatformStand = false end
				local st = h:GetState()
				if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll then
					h:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end)
		end)
	end
	if root then
		pcall(function()
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end)
	end
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam then cam.CameraType = Enum.CameraType.Custom end
	end)
end

local function destroyNamedFlyMovers(root)
	if not root then return end
	pcall(function()
		local vel = root:FindFirstChild("_nvFlyVel")
		local gyro = root:FindFirstChild("_nvFlyGyro")
		if vel then vel:Destroy() end
		if gyro then gyro:Destroy() end
	end)
end

_nvL.setFlySpeed = function(v)
	_mv.iyflyspeed = v
	if _G._flySlider and _G._flySlider.setValue then
		_G._flySlider.setValue(v)
	end
	if _mv._flyControl then
		if _mv._flyControl.F ~= 0 then _mv._flyControl.F = v end
		if _mv._flyControl.B ~= 0 then _mv._flyControl.B = -v end
		if _mv._flyControl.L ~= 0 then _mv._flyControl.L = -v end
		if _mv._flyControl.R ~= 0 then _mv._flyControl.R = v end
		if _mv._flyControl.Q ~= 0 then _mv._flyControl.Q = v * 2 end
		if _mv._flyControl.E ~= 0 then _mv._flyControl.E = -v * 2 end
	end
end

_nvL.sFLY = function(vfly)
	if _isMobile then _nvL.mobilefly(vfly); return end
	local char = _nvL.lp.Character or _nvL.lp.CharacterAdded:Wait()
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		repeat task.wait() until char:FindFirstChildOfClass("Humanoid")
		humanoid = char:FindFirstChildOfClass("Humanoid")
	end

	if _mv.flyKeyDown or _mv.flyKeyUp then
		_mv.flyKeyDown:Disconnect()
		_mv.flyKeyUp:Disconnect()
	end

	local T = getRootPart(char)
	destroyNamedFlyMovers(T)
	local CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
	_mv._flyControl = CONTROL
	local SPEED = 0

	local function FLY()
		_mv.FLYING = true
		local BG = createInstance('BodyGyro')
		local BV = createInstance('BodyVelocity')
		BG.Name = "_nvFlyGyro"
		BV.Name = "_nvFlyVel"
		BG.P = 9e4
		BG.Parent = T
		BV.Parent = T
		BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		BG.CFrame = T.CFrame
		BV.Velocity = Vector3.new(0, 0, 0)
		BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		local smoothVel = Vector3.new(0, 0, 0)
		pcall(function()
			humanoid.Sit = false
			humanoid.AutoRotate = false
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
			humanoid.PlatformStand = true
		end)
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam then cam.CameraType = Enum.CameraType.Custom end
		end)
		task.spawn(function()
			repeat
				local dt = task.wait()
				if not _mv.FLYING then break end
				local camera = workspace.CurrentCamera
				if not camera or not BV.Parent then break end
				if not T or not T.Parent then
					T = getRootPart(_nvL.lp.Character)
					if T then
						BG.Parent = T
						BV.Parent = T
					end
				end
				if not humanoid or not humanoid.Parent then
					humanoid = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
				end
				if not vfly and humanoid and humanoid.PlatformStand ~= true then
					humanoid.PlatformStand = true
				end

				local baseSpeed = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
				local fB = 0
				local lR = 0
				local qE = 0
				if not userInputService:GetFocusedTextBox() then
					if userInputService:IsKeyDown(Enum.KeyCode.W) then fB = fB + 1 end
					if userInputService:IsKeyDown(Enum.KeyCode.S) then fB = fB - 1 end
					if userInputService:IsKeyDown(Enum.KeyCode.D) then lR = lR + 1 end
					if userInputService:IsKeyDown(Enum.KeyCode.A) then lR = lR - 1 end
					if _mv.QEfly then
						if userInputService:IsKeyDown(Enum.KeyCode.E) then qE = qE + 1 end
						if userInputService:IsKeyDown(Enum.KeyCode.Q) then qE = qE - 1 end
					end
					if userInputService:IsKeyDown(Enum.KeyCode.Space) then qE = qE + 1 end
					if userInputService:IsKeyDown(Enum.KeyCode.LeftControl) or userInputService:IsKeyDown(Enum.KeyCode.RightControl) then
						qE = qE - 1
					end
				end

				local superMode = _G._nvSuperfly and _G._nvSuperfly.enabled
				local superMouse = superMode and _mv._flyMouseHeld
				local camCF = camera.CFrame
				local look = camCF.LookVector
				local right = camCF.RightVector

				local dir = Vector3.new(0, 0, 0)
				if superMouse then
					dir = dir + look
				end
				if fB ~= 0 then dir = dir + look * fB end
				if lR ~= 0 then dir = dir + right * lR end
				if qE ~= 0 then dir = dir + Vector3.new(0, 1, 0) * qE end

				local hasInput = dir.Magnitude > 0.05
				SPEED = hasInput and (baseSpeed * 50) or 0

				local target = hasInput and (dir.Unit * SPEED) or Vector3.new(0, 0, 0)

				local resp = hasInput and 9 or 3.5
				smoothVel = smoothVel:Lerp(target, 1 - math.exp(-dt * resp))
				if not hasInput then
					smoothVel = Vector3.new(0, 0, 0)
				end
				BV.Velocity = smoothVel
				if not hasInput and T then
					local av = T.AssemblyLinearVelocity
					if av.Magnitude > 0 then
						T.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
					end
				end
				BG.CFrame = BG.CFrame:Lerp(camCF, 1 - math.exp(-dt * 14))
			until not _mv.FLYING

			local settleUntil = os.clock() + 0.08
			while os.clock() < settleUntil and BV.Parent and smoothVel.Magnitude > 4 do
				local dt = task.wait()
				smoothVel = smoothVel:Lerp(Vector3.new(0, 0, 0), 1 - math.exp(-dt * 16))
				BV.Velocity = smoothVel
			end

			CONTROL = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
			SPEED = 0
			pcall(function() BG:Destroy() end)
			pcall(function() BV:Destroy() end)
			restoreFlyHumanoid(humanoid, T)
		end)
	end

	_mv.flyKeyDown = userInputService.InputBegan:Connect(function(input, processed)
		if processed or userInputService:GetFocusedTextBox() then return end
		if input.KeyCode == Enum.KeyCode.W then
			CONTROL.F = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.S then
			CONTROL.B = -(vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.A then
			CONTROL.L = -(vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.D then
			CONTROL.R = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed)
		elseif input.KeyCode == Enum.KeyCode.E and _mv.QEfly then
			CONTROL.Q = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed) * 2
		elseif input.KeyCode == Enum.KeyCode.Q and _mv.QEfly then
			CONTROL.E = -(vfly and _mv.vehicleflyspeed or _mv.iyflyspeed) * 2
		end
	end)

	_mv.flyKeyUp = userInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.W then
			CONTROL.F = 0
		elseif input.KeyCode == Enum.KeyCode.S then
			CONTROL.B = 0
		elseif input.KeyCode == Enum.KeyCode.A then
			CONTROL.L = 0
		elseif input.KeyCode == Enum.KeyCode.D then
			CONTROL.R = 0
		elseif input.KeyCode == Enum.KeyCode.E then
			CONTROL.Q = 0
		elseif input.KeyCode == Enum.KeyCode.Q then
			CONTROL.E = 0
		end
	end)

	_mv._flyMouseHeld = false
	_mv.flyMouseDown = userInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			_mv._flyMouseHeld = true
		end
	end)
	_mv.flyMouseUp = userInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			_mv._flyMouseHeld = false
		end
	end)

	FLY()
end

_nvL.NOFLY = function()
	if _G._nvSuperfly and _G._nvSuperfly.enabled then
		_G._nvSuperfly.enabled = false
		if _G._nvSuperfly.conn then _G._nvSuperfly.conn:Disconnect() ; _G._nvSuperfly.conn = nil end
		if _G._nvSuperfly.stopTracks then pcall(_G._nvSuperfly.stopTracks) end
		if _G._flyToggleSet then _G._flyToggleSet(false) end
	end
	if _isMobile then _nvL.unmobilefly(); return end
	_mv.FLYING = false
	_mv._flyControl = nil
	if _mv.flyKeyDown then pcall(function() _mv.flyKeyDown:Disconnect() end) ; _mv.flyKeyDown = nil end
	if _mv.flyKeyUp then pcall(function() _mv.flyKeyUp:Disconnect() end) ; _mv.flyKeyUp = nil end
	if _mv.flyMouseDown then _mv.flyMouseDown:Disconnect() ; _mv.flyMouseDown = nil end
	if _mv.flyMouseUp then _mv.flyMouseUp:Disconnect() ; _mv.flyMouseUp = nil end
	_mv._flyMouseHeld = false
	local char = _nvL.lp.Character
	local h = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and getRootPart(char)
	destroyNamedFlyMovers(root)
	restoreFlyHumanoid(h, root)
end

do
	local _mflyVelName = tostring(math.random(100000000, 999999999))
	local _mflyGyroName = tostring(math.random(100000000, 999999999))
	local _mfly1, _mfly2, _mflyTouch1, _mflyTouch2

	_nvL.unmobilefly = function()
		pcall(function()
			_mv.FLYING = false
			local root = getRootPart(_nvL.lp.Character)
			if root and root:FindFirstChild(_mflyVelName)  then root:FindFirstChild(_mflyVelName):Destroy()  end
			if root and root:FindFirstChild(_mflyGyroName) then root:FindFirstChild(_mflyGyroName):Destroy() end
			local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
			restoreFlyHumanoid(h, root)
			if _mfly1 then _mfly1:Disconnect() end
			if _mfly2 then _mfly2:Disconnect() end
			if _mflyTouch1 then _mflyTouch1:Disconnect() ; _mflyTouch1 = nil end
			if _mflyTouch2 then _mflyTouch2:Disconnect() ; _mflyTouch2 = nil end
			_mv._flyMouseHeld = false
		end)
	end

	_nvL.mobilefly = function(vfly)
		_nvL.unmobilefly()
		_mv.FLYING = true
		local root = getRootPart(_nvL.lp.Character)
		local camera = workspace.CurrentCamera
		local v3inf = Vector3.new(9e9, 9e9, 9e9)
		local v3zero = Vector3.new(0, 0, 0)
		local _v3none = Vector3.new()

		local bv = createInstance("BodyVelocity", {
			Name = _mflyVelName,
			Parent = root,
			MaxForce = v3zero,
			Velocity = v3zero,
		})

		local bg = createInstance("BodyGyro", {
			Name = _mflyGyroName,
			Parent = root,
			MaxTorque = v3inf,
			P = 1000,
			D = 50,
		})

		local ok, controlModule = pcall(require, _nvL.lp.PlayerScripts:WaitForChild("PlayerModule", 5):WaitForChild("ControlModule", 5))
		if not ok or not controlModule then return end

		_mv._flyMouseHeld = false
		_mflyTouch1 = userInputService.InputBegan:Connect(function(input, processed)
			if processed then return end
			if input.UserInputType == Enum.UserInputType.Touch then
				_mv._flyMouseHeld = true
			end
		end)
		_mflyTouch2 = userInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				_mv._flyMouseHeld = false
			end
		end)

		_mfly1 = _nvL.lp.CharacterAdded:Connect(function()
			local newRoot = getRootPart(_nvL.lp.Character)
			local bv2 = createInstance("BodyVelocity", {
				Name = _mflyVelName,
				Parent = newRoot,
				MaxForce = v3zero,
				Velocity = v3zero,
			})
			local bg2 = createInstance("BodyGyro", {
				Name = _mflyGyroName,
				Parent = newRoot,
				MaxTorque = v3inf,
				P = 1000,
				D = 50,
			})
			if not vfly then
				local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
				if h then
					pcall(function()
						h.Sit = false
						h.AutoRotate = false
						h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
						h.PlatformStand = true
					end)
				end
			end
		end)

		if not vfly then
			local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
			if h then
				pcall(function()
					h.Sit = false
					h.AutoRotate = false
					h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
					h.PlatformStand = true
				end)
			end
		end

		local mSmooth = Vector3.new(0, 0, 0)
		_mfly2 = runService.RenderStepped:Connect(function(dt)
			root = getRootPart(_nvL.lp.Character)
			camera = workspace.CurrentCamera
			if not root then return end
			local VH = root:FindFirstChild(_mflyVelName)
			local GH = root:FindFirstChild(_mflyGyroName)
			local humanoid = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
			if not (humanoid and VH and GH) then return end
			VH.MaxForce = v3inf
			GH.MaxTorque = v3inf
			if not vfly and humanoid.PlatformStand ~= true then
				humanoid.PlatformStand = true
			end

			local spd = (vfly and _mv.vehicleflyspeed or _mv.iyflyspeed) * 50
			local superMode = _G._nvSuperfly and _G._nvSuperfly.enabled
			local target, moving
			if superMode then
				moving = _mv._flyMouseHeld == true
				target = moving and (camera.CFrame.LookVector * spd) or Vector3.new(0, 0, 0)
			else
				local dir = controlModule:GetMoveVector()
				target = (camera.CFrame.RightVector * (dir.X * spd))
					- (camera.CFrame.LookVector * (dir.Z * spd))
				moving = dir.Magnitude > 0.05
			end
			local resp = moving and 9 or 3.5
			mSmooth = mSmooth:Lerp(target, 1 - math.exp(-dt * resp))
			if not moving then
				mSmooth = Vector3.new(mSmooth.X, 0, mSmooth.Z)
				target = Vector3.new(0, 0, 0)
			end
			VH.Velocity = mSmooth
			if not moving then
				local av = root.AssemblyLinearVelocity
				if av.Y ~= 0 then
					root.AssemblyLinearVelocity = Vector3.new(av.X, 0, av.Z)
				end
			end
			GH.CFrame = GH.CFrame:Lerp(camera.CoordinateFrame, 1 - math.exp(-dt * 14))
		end)
	end
end
end
