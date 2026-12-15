return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
local getRootPart = env.getRootPart
local runService = env.runService
local userInputService = env.userInputService
	local hf = _G._nvHatFly or {
		active = false,
		ctrl = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0},
		conns = {},
		vel = Vector3.zero,
		hatPos = nil,
		srcHats = {},
		flyParts = {},
	}
	_G._nvHatFly = hf
	local function _disconnectAll()
		for i = #hf.conns, 1, -1 do
			local c = hf.conns[i]
			pcall(function() c:Disconnect() end)
			hf.conns[i] = nil
		end
	end
	local function _hatHandles(char)
		local out = {}
		if not char then return out end
		for _, v in char:GetChildren() do
			if v:IsA("Accessory") then
				local h = v:FindFirstChild("Handle")
				if h and h:IsA("BasePart") then out[#out + 1] = h end
			end
		end
		return out
	end
	_nvL.StopHatFly = function()
		if not hf.active and not hf.baseplate and not hf.flyHat then return end
		hf.active = false
		_disconnectAll()
		for _, fp in hf.flyParts or {} do
			if fp and fp.part and fp.part.Parent then pcall(function() fp.part:Destroy() end) end
		end
		if hf.baseplate and hf.baseplate.Parent then pcall(function() hf.baseplate:Destroy() end) end
		for _, sh in hf.srcHats or {} do
			if sh and sh.Parent then pcall(function() sh.LocalTransparencyModifier = 0 end) end
		end
		if hf.root and hf.root.Parent then
			pcall(function()
				hf.root.AssemblyLinearVelocity = Vector3.zero
				hf.root.AssemblyAngularVelocity = Vector3.zero
				if hf.savedCF then hf.root.CFrame = hf.savedCF end
			end)
		end
		if hf.hum and hf.hum.Parent then pcall(function() hf.hum.PlatformStand = false end) end
		pcall(function()
			local cam = workspace.CurrentCamera
			if cam and hf.savedCamType then cam.CameraType = hf.savedCamType end
			if cam and hf.savedCamSubject then cam.CameraSubject = hf.savedCamSubject end
		end)
		hf.ctrl = {F = 0, B = 0, L = 0, R = 0, Q = 0, E = 0}
		hf.vel = Vector3.zero
		hf.hatPos = nil
		hf.srcHats = {}
		hf.flyParts = {}
		hf.root, hf.hum, hf.flyHat, hf.baseplate, hf.savedCF, hf.savedCamType, hf.savedCamSubject = nil, nil, nil, nil, nil, nil, nil
	end
	_nvL.StartHatFly = function()
		_nvL.StopHatFly()
		local char = _nvL.lp.Character or _nvL.lp.CharacterAdded:Wait()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = getRootPart(char)
		local srcHats = _hatHandles(char)
		if not hum or not root then return false, "Character not ready" end
		if #srcHats == 0 then return false, "No accessory handle found" end

		local origRootCF = root.CFrame
		local primarySrc = srcHats[1]
		local primaryWorldCF = primarySrc.CFrame

		local plate = createInstance("Part", {
			Name = "NV_HatFlyBaseplate",
			Anchored = true,
			CanCollide = true,
			CanTouch = false,
			CanQuery = false,
			CastShadow = false,
			Material = Enum.Material.SmoothPlastic,
			Color = Color3.fromRGB(30, 30, 34),
			Transparency = 0.45,
			Size = Vector3.new(220, 1, 220),
			CFrame = CFrame.new(root.Position.X, -4500, root.Position.Z),
			Parent = workspace,
		})

		local function cleanClone(src)
			local clone = src:Clone()
			clone.Anchored = true
			clone.CanCollide = false
			clone.CanTouch = false
			clone.CanQuery = false
			clone.Massless = true
			for _, w in clone:GetDescendants() do
				if w:IsA("JointInstance") or w:IsA("WeldConstraint") then w:Destroy() end
			end
			return clone
		end

		local flyHat = cleanClone(primarySrc)
		flyHat.Name = "NV_HatFlyHandle"
		flyHat.CFrame = primaryWorldCF
		flyHat.Parent = workspace

		local flyParts = {}
		for _, sh in srcHats do
			local clone
			if sh == primarySrc then
				clone = flyHat
			else
				clone = cleanClone(sh)
				clone.Name = "NV_HatFlyHandle"
				clone.CFrame = sh.CFrame
				clone.Parent = workspace
			end
			flyParts[#flyParts + 1] = {
				part = clone,
				offset = primaryWorldCF:ToObjectSpace(sh.CFrame),
			}
		end

		hf.active = true
		hf.root = root
		hf.hum = hum
		hf.srcHats = srcHats
		hf.flyHat = flyHat
		hf.flyParts = flyParts
		hf.baseplate = plate
		hf.savedCF = origRootCF
		hf.hatPos = primaryWorldCF.Position
		hf.vel = Vector3.zero

		pcall(function()
			local cam = workspace.CurrentCamera
			hf.savedCamType = cam and cam.CameraType or nil
			hf.savedCamSubject = cam and cam.CameraSubject or nil
			if cam then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = flyHat
			end
		end)

		for _, sh in srcHats do pcall(function() sh.LocalTransparencyModifier = 1 end) end
		pcall(function()
			if hum.SeatPart then hum.Sit = false end
			hum.PlatformStand = true
			root.CFrame = plate.CFrame + Vector3.new(0, 6, 0)
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end)

		hf.conns[#hf.conns + 1] = userInputService.InputBegan:Connect(function(input, gp)
			if gp or userInputService:GetFocusedTextBox() then return end
			local kc = input.KeyCode
			if kc == Enum.KeyCode.W then hf.ctrl.F = 1
			elseif kc == Enum.KeyCode.S then hf.ctrl.B = -1
			elseif kc == Enum.KeyCode.A then hf.ctrl.L = -1
			elseif kc == Enum.KeyCode.D then hf.ctrl.R = 1
			elseif kc == Enum.KeyCode.E then hf.ctrl.Q = 1
			elseif kc == Enum.KeyCode.Q then hf.ctrl.E = -1 end
		end)
		hf.conns[#hf.conns + 1] = userInputService.InputEnded:Connect(function(input)
			local kc = input.KeyCode
			if kc == Enum.KeyCode.W then hf.ctrl.F = 0
			elseif kc == Enum.KeyCode.S then hf.ctrl.B = 0
			elseif kc == Enum.KeyCode.A then hf.ctrl.L = 0
			elseif kc == Enum.KeyCode.D then hf.ctrl.R = 0
			elseif kc == Enum.KeyCode.E then hf.ctrl.Q = 0
			elseif kc == Enum.KeyCode.Q then hf.ctrl.E = 0 end
		end)
		hf.conns[#hf.conns + 1] = _nvL.lp.CharacterAdded:Connect(function() _nvL.StopHatFly() end)
		hf.conns[#hf.conns + 1] = runService.Heartbeat:Connect(function(dt)
			if not hf.active or not hf.flyHat or not hf.flyHat.Parent then return end
			local cam = workspace.CurrentCamera
			if cam and cam.CameraSubject ~= hf.flyHat then
				pcall(function()
					cam.CameraType = Enum.CameraType.Custom
					cam.CameraSubject = hf.flyHat
				end)
			end
			local f, s, v = 0, 0, 0
			if not userInputService:GetFocusedTextBox() then
				local mv = hf.ctrl
				f = (mv.F + mv.B)
				s = (mv.R + mv.L)
				v = (mv.Q + mv.E)
				if userInputService:IsKeyDown(Enum.KeyCode.Space) then v = v + 1 end
				if userInputService:IsKeyDown(Enum.KeyCode.LeftControl) or userInputService:IsKeyDown(Enum.KeyCode.RightControl) then
					v = v - 1
				end
			end
			local look = cam.CFrame.LookVector
			local right = cam.CFrame.RightVector
			local lookH = Vector3.new(look.X, 0, look.Z)
			if lookH.Magnitude > 0.001 then lookH = lookH.Unit else lookH = Vector3.new(0, 0, -1) end
			local rightH = Vector3.new(right.X, 0, right.Z)
			if rightH.Magnitude > 0.001 then rightH = rightH.Unit else rightH = Vector3.new(1, 0, 0) end
			local desired = (lookH * f) + (rightH * s) + Vector3.new(0, v, 0)
			if desired.Magnitude > 0 then
				desired = desired.Unit * (math.max(_G._nvMove.iyflyspeed, 0.5) * 85)
			else
				desired = Vector3.zero
			end
			if v == 0 then
				desired = Vector3.new(desired.X, 0, desired.Z)
			end
			local alpha = desired.Magnitude > 0 and 0.26 or 0.08
			hf.vel = hf.vel + (desired - hf.vel) * alpha
			if v == 0 then
				hf.vel = Vector3.new(hf.vel.X, 0, hf.vel.Z)
			end
			hf.hatPos = hf.hatPos + hf.vel * math.max(dt or 0.016, 0.016)
			local primaryCF = CFrame.new(hf.hatPos, hf.hatPos + cam.CFrame.LookVector)
			for _, fp in hf.flyParts do
				if fp and fp.part and fp.part.Parent then
					fp.part.CFrame = primaryCF * fp.offset
				end
			end
			if hf.root and hf.root.Parent and hf.baseplate and hf.baseplate.Parent then
				hf.root.CFrame = hf.baseplate.CFrame + Vector3.new(0, 6, 0)
				hf.root.AssemblyLinearVelocity = Vector3.zero
				hf.root.AssemblyAngularVelocity = Vector3.zero
			end
		end)
		return true
	end
end
