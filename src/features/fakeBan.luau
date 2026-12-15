return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
local runService = env.runService
local tweenService = env.tweenService
local userInputService = env.userInputService
local doFakeban
;(function()
	local fbActive = false
	doFakeban = function(targetName)
		if fbActive then return end
		fbActive = true
		local msg = (targetName or _nvL.lp.DisplayName) .. " has been banned from this experience.\n(Error Code: 267)"
		local hrp = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.Anchored = true end
		if _lighting:FindFirstChild("BPBlur") then _lighting:FindFirstChild("BPBlur"):Destroy() end
		createInstance("BlurEffect", { Parent = _lighting, Name = "BPBlur" })
		if _nvL.coreGui:FindFirstChild("BleedFakeBan") then _nvL.coreGui:FindFirstChild("BleedFakeBan"):Destroy() end
		local sg = createInstance("ScreenGui")
		_G._nv_stealthParent(sg)
		sg.Name = "BleedFakeBan"; sg.DisplayOrder = 9999
		local ov = createInstance("Frame", {
			Parent = sg,
			Size = UDim2.new(1,0,1,58),
			Position = UDim2.new(0,0,0,-58),
			BackgroundColor3 = Color3.fromRGB(0,0,0),
			BackgroundTransparency = 1,
			Active = true,
		})
		local pr = createInstance("Frame", {
			Parent = ov,
			AnchorPoint = Vector2.new(0.5,0.5),
			BackgroundColor3 = Color3.fromRGB(57,59,61),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5,0,0.5,0),
			Size = UDim2.new(0,400,0,250),
			ZIndex = 8,
		})
		local pll = createInstance("UIListLayout", { Parent = pr, HorizontalAlignment = Enum.HorizontalAlignment.Center })
		createInstance("UIScale", { Parent = pr })
		local tf = createInstance("Frame", {
			Parent = pr,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Size = UDim2.new(1,0,0,50),
			ZIndex = 8,
		})
		local tfp = createInstance("UIPadding", { Parent = tf, PaddingTop = UDim.new(0,11), PaddingBottom = UDim.new(0,11) })
		local ttl = createInstance("TextLabel", {
			Parent = tf,
			BackgroundTransparency = 1,
			Size = UDim2.new(1,0,0,28),
			ZIndex = 8,
			Text = "Disconnected",
			TextColor3 = Color3.fromRGB(255,255,255),
			TextSize = 25,
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json",Enum.FontWeight.Bold),
		})
		local sl = createInstance("Frame", {
			Parent = pr,
			BackgroundColor3 = Color3.fromRGB(189,190,190),
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Size = UDim2.new(1,-40,0,1),
			ZIndex = 8,
			Visible = false,
		})
		local ma = createInstance("Frame", {
			Parent = pr,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Size = UDim2.new(1,0,1,-51),
			ZIndex = 8,
		})
		local mp = createInstance("UIPadding", {
			Parent = ma,
			PaddingTop = UDim.new(0,20),
			PaddingBottom = UDim.new(0,20),
			PaddingLeft = UDim.new(0,20),
			PaddingRight = UDim.new(0,20),
		})
		local ef = createInstance("Frame", {
			Parent = ma,
			BackgroundTransparency = 1,
			Size = UDim2.new(1,0,1,0),
			ZIndex = 8,
		})
		local efl = createInstance("UIListLayout", {
			Parent = ef,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0,20),
		})
		local em = createInstance("TextLabel", {
			Parent = ef,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Size = UDim2.new(1,0,1,-56),
			ZIndex = 8,
			Text = msg,
			TextColor3 = Color3.fromRGB(189,190,190),
			TextSize = 20,
			TextWrapped = true,
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json",Enum.FontWeight.Medium),
		})
		local ba = createInstance("Frame", {
			Parent = ef,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.new(1,0,0,36),
			ZIndex = 8,
		})
		local bgl = createInstance("UIGridLayout", {
			Parent = ba,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			CellPadding = UDim2.new(0,10,0,0),
			CellSize = UDim2.new(0,360,0,36),
		})
		local lb = createInstance("ImageButton", {
			Parent = ba,
			AnchorPoint = Vector2.new(0.5,0.5),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Size = UDim2.new(1,0,1,0),
			ZIndex = 8,
			Image = "rbxasset://textures/ui/ErrorPrompt/PrimaryButton.png",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8,8,9,9),
		})
		local bt = createInstance("TextLabel", {
			Parent = lb,
			BackgroundTransparency = 1,
			Size = UDim2.new(1,0,1,0),
			ZIndex = 8,
			Text = "Leave",
			TextColor3 = Color3.fromRGB(35,37,39),
			TextSize = 20,
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json",Enum.FontWeight.Medium),
		})
		local function stop()
			fbActive = false
			pcall(function()
				local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
				if h then h.Anchored = false end
			end)
			if _lighting:FindFirstChild("BPBlur") then _lighting:FindFirstChild("BPBlur"):Destroy() end
			if _nvL.coreGui:FindFirstChild("BleedFakeBan") then _nvL.coreGui:FindFirstChild("BleedFakeBan"):Destroy() end
		end
		local face = createInstance("ImageLabel", {
			Parent = ov,
			AnchorPoint = Vector2.new(0.5,0.5),
			Position = UDim2.new(0.5,0,0.5,29),
			Size = UDim2.new(0,380,0,380),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=Asset&id=4561017145&w=420&h=420",
			ImageTransparency = 1,
			ZIndex = 10,
		})
		local trolled = false
		local function troll()
			if trolled then return end
			trolled = true
			pr.Visible = false
			ov.BackgroundColor3 = Color3.new(1,1,1)
			ov.BackgroundTransparency = 0
			face.ImageTransparency = 0
			task.delay(1, stop)
		end
		lb.MouseButton1Click:Connect(troll)
		ov.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then troll() end
		end)
	end
end)()

local freezeState = { bp = nil, bg = nil, conn = nil, h = nil }
local function doUnfreeze()
	pcall(function() if freezeState.conn then freezeState.conn:Disconnect() end end)
	pcall(function() if freezeState.bp and freezeState.bp.Parent then freezeState.bp:Destroy() end end)
	pcall(function() if freezeState.bg and freezeState.bg.Parent then freezeState.bg:Destroy() end end)
	pcall(function()
		local h = freezeState.h
		if h and h.Parent then h.WalkSpeed = 16; h.JumpPower = 50 end
	end)
	freezeState.bp = nil; freezeState.bg = nil; freezeState.conn = nil; freezeState.h = nil
end
local function doFreeze(secs)
	doUnfreeze()
	local c = _nvL.lp.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not hrp or not h then return end
	local bp = createInstance("BodyPosition", {
		Position = hrp.Position,
		MaxForce = Vector3.new(1e6,1e6,1e6),
		P = 1e5,
		D = 1e4,
		Parent = hrp,
	})
	local bg = createInstance("BodyGyro", {
		CFrame = hrp.CFrame,
		MaxTorque = Vector3.new(1e6,1e6,1e6),
		P = 1e5,
		D = 1e3,
		Parent = hrp,
	})
	h.WalkSpeed = 0; h.JumpPower = 0
	local conn
	conn = runService.Heartbeat:Connect(function()
		if hrp and hrp.Parent then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		else conn:Disconnect() end
	end)
	freezeState.bp = bp; freezeState.bg = bg; freezeState.conn = conn; freezeState.h = h
	task.delay(secs or 10, doUnfreeze)
end

local doWeed
;(function()
	doWeed = function()
		if _lighting:FindFirstChild("WeedCC")   then _lighting:FindFirstChild("WeedCC"):Destroy()   end
		if _lighting:FindFirstChild("WeedBlur") then _lighting:FindFirstChild("WeedBlur"):Destroy() end
		if _nvL.coreGui:FindFirstChild("WeedGui")    then _nvL.coreGui:FindFirstChild("WeedGui"):Destroy()    end
		local cc = createInstance("ColorCorrectionEffect", {
			Parent = _lighting,
			Name = "WeedCC",
			TintColor = Color3.fromRGB(30,255,60),
			Saturation = 1.8,
			Brightness = 0.12,
			Contrast = 0.2,
		})
		local blur = createInstance("BlurEffect", { Parent = _lighting, Name = "WeedBlur", Size = 6 })
		local wg = createInstance("ScreenGui")
		_G._nv_stealthParent(wg)
		wg.Name = "WeedGui"; wg.DisplayOrder = 9990
		wg.IgnoreGuiInset = true; wg.ResetOnSpawn = false
		local vig = createInstance("Frame", {
			Parent = wg,
			Size = UDim2.new(1,0,1,0),
			BackgroundColor3 = Color3.fromRGB(0,80,0),
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
		})
		local breatheFrame = createInstance("Frame", {
			Parent = wg,
			Size = UDim2.new(1,0,1,0),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5,0.5),
			Position = UDim2.new(0.5,0,0.5,0),
			BorderSizePixel = 0,
		})
		local trail = createInstance("Frame", {
			Parent = wg,
			Size = UDim2.new(1,0,1,0),
			BackgroundColor3 = Color3.fromRGB(0,255,30),
			BackgroundTransparency = 0.97,
			BorderSizePixel = 0,
		})
		local flash = createInstance("Frame", {
			Parent = wg,
			Size = UDim2.new(1,0,1,0),
			BackgroundColor3 = Color3.fromRGB(50,255,80),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		local pulseIn = tweenService:Create(vig,
			TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{BackgroundTransparency = 0})
		pulseIn:Play()
		local active = true; local t = 0
		local breatheConn
		breatheConn = runService.RenderStepped:Connect(function(dt)
			if not active then if breatheConn then breatheConn:Disconnect() end; return end
			t = t + dt
			breatheFrame.Size = UDim2.new(1 + math.sin(t*0.6)*0.015, 0, 1 + math.sin(t*0.6)*0.015, 0)
			blur.Size = 4 + math.sin(t*0.8)*4 + math.sin(t*2.1)*2
			trail.Position = UDim2.new(0, math.sin(t*0.4)*6, 0, math.cos(t*0.3)*4)
		end)
		task.spawn(function()
			local rng = Random.new()
			while active do
				task.wait(rng:NextNumber(1,3))
				if not active then break end
				tweenService:Create(flash, TweenInfo.new(0.05), {BackgroundTransparency=0.85}):Play()
				task.wait(0.06)
				tweenService:Create(flash, TweenInfo.new(0.2),  {BackgroundTransparency=1}):Play()
			end
		end)
		local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
		local hrp = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
		local moveConn
		if h and hrp then
			local rng = Random.new(); local origJump = h.JumpPower; h.JumpPower = 0
			local bv = createInstance("BodyVelocity", { MaxForce = Vector3.new(1e5,0,1e5), Velocity = Vector3.zero, Parent = hrp })
			local flipX = rng:NextNumber()>0.5 and 1 or -1; local flipZ = rng:NextNumber()>0.5 and 1 or -1
			local driftDir = Vector3.zero; local driftTimer = 0; local tripTimer = rng:NextNumber(1.5,3)
			moveConn = runService.Heartbeat:Connect(function(dt)
				if not h or not h.Parent or not hrp or not hrp.Parent then
					if moveConn then moveConn:Disconnect() end; return
				end
				driftTimer = driftTimer+dt; tripTimer = tripTimer-dt
				if driftTimer >= rng:NextNumber(1,2) then
					driftTimer=0; flipX=rng:NextNumber()>0.5 and 1 or -1; flipZ=rng:NextNumber()>0.5 and 1 or -1
					driftDir=Vector3.new(rng:NextNumber(-1,1),0,rng:NextNumber(-1,1))
				end
				if tripTimer <= 0 then
					tripTimer=rng:NextNumber(1.5,3); bv.MaxForce=Vector3.new(1e5,1e5,1e5)
					bv.Velocity=Vector3.new(rng:NextNumber(-30,30),-10,rng:NextNumber(-30,30))
					h:ChangeState(Enum.HumanoidStateType.FallingDown)
					task.delay(0.3, function() if bv and bv.Parent then bv.MaxForce=Vector3.new(1e5,0,1e5) end end)
					return
				end
				local cam=workspace.CurrentCamera; local mv=Vector3.zero
				if userInputService:IsKeyDown(Enum.KeyCode.W) then mv=mv+Vector3.new(0,0,flipZ) end
				if userInputService:IsKeyDown(Enum.KeyCode.S) then mv=mv+Vector3.new(0,0,-flipZ) end
				if userInputService:IsKeyDown(Enum.KeyCode.A) then mv=mv+Vector3.new(flipX,0,0) end
				if userInputService:IsKeyDown(Enum.KeyCode.D) then mv=mv+Vector3.new(-flipX,0,0) end
				local fd=mv+driftDir*0.6
				if fd.Magnitude>0 then
					local wd=cam.CFrame:VectorToWorldSpace(fd).Unit
					bv.Velocity=Vector3.new(wd.X,0,wd.Z)*(h.WalkSpeed*1.3)
				else bv.Velocity=Vector3.zero end
			end)
			task.delay(5, function()
				if moveConn then moveConn:Disconnect() end
				pcall(function() bv:Destroy() end)
				pcall(function() if h and h.Parent then h.JumpPower=origJump end end)
			end)
		end
		task.delay(5, function()
			active=false; if moveConn then moveConn:Disconnect() end; pulseIn:Cancel()
			tweenService:Create(cc,    TweenInfo.new(0.8), {TintColor=Color3.new(1,1,1),Saturation=0,Brightness=0,Contrast=0}):Play()
			tweenService:Create(blur,  TweenInfo.new(0.8), {Size=0}):Play()
			tweenService:Create(vig,   TweenInfo.new(0.5), {BackgroundTransparency=1}):Play()
			tweenService:Create(trail, TweenInfo.new(0.5), {BackgroundTransparency=1}):Play()
			task.wait(0.9)
			pcall(function() wg:Destroy() end); pcall(function() cc:Destroy() end); pcall(function() blur:Destroy() end)
		end)
	end
end)()

local doDrunk
;(function()
	doDrunk = function()
		if _lighting:FindFirstChild("DrunkCC")   then _lighting:FindFirstChild("DrunkCC"):Destroy()   end
		if _lighting:FindFirstChild("DrunkBlur") then _lighting:FindFirstChild("DrunkBlur"):Destroy() end
		if _nvL.coreGui:FindFirstChild("DrunkGui")    then _nvL.coreGui:FindFirstChild("DrunkGui"):Destroy()    end
		local cc = createInstance("ColorCorrectionEffect", {
			Parent = _lighting,
			Name = "DrunkCC",
			TintColor = Color3.fromRGB(255,210,140),
			Saturation = 0.3,
			Brightness = 0.06,
			Contrast = 0.1,
		})
		local blur = createInstance("BlurEffect", { Parent = _lighting, Name = "DrunkBlur", Size = 14 })
		local dg = createInstance("ScreenGui")
		_G._nv_stealthParent(dg)
		dg.Name = "DrunkGui"; dg.DisplayOrder = 9989
		dg.IgnoreGuiInset = true; dg.ResetOnSpawn = false
		local tiltFrame = createInstance("Frame", {
			Parent = dg,
			Size = UDim2.new(1.3,0,1.3,0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5,0.5),
			Position = UDim2.new(0.5,0,0.5,0),
		})
		local ghost = createInstance("Frame", {
			Parent = dg,
			Size = UDim2.new(1,0,1,0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		local wobbling = true; local t = 0
		local wobbleConn
		wobbleConn = runService.RenderStepped:Connect(function(dt)
			if not wobbling then if wobbleConn then wobbleConn:Disconnect() end; return end
			t = t + dt
			tiltFrame.Rotation = math.sin(t*0.7)*10 + math.sin(t*1.9)*5 + math.sin(t*3.1)*2
			blur.Size = 10 + math.sin(t*1.3)*8 + math.sin(t*2.7)*4
			ghost.Position = UDim2.new(0, math.sin(t*0.5)*8, 0, math.sin(t*0.8)*4)
		end)
		local stumbleConn = nil; local bv = nil; local origJump = nil
		local h = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
		local hrp = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
		if h and hrp then
			origJump = h.JumpPower; h.JumpPower = 0
			bv = createInstance("BodyVelocity", { MaxForce = Vector3.new(1e5,0,1e5), Velocity = Vector3.zero, Parent = hrp })
			local rng = Random.new(); local lurchDir = Vector3.zero; local lurchT = 0
			local tripT = rng:NextNumber(0.6,1.5)
			stumbleConn = runService.Heartbeat:Connect(function(dt)
				if not h or not h.Parent or not hrp or not hrp.Parent then
					if stumbleConn then stumbleConn:Disconnect() end; return
				end
				lurchT=lurchT+dt; tripT=tripT-dt
				if lurchT >= rng:NextNumber(0.4,1.0) then
					lurchT=0; lurchDir=Vector3.new(rng:NextNumber(-1,1),0,rng:NextNumber(-1,1))
				end
				if tripT <= 0 then
					tripT=rng:NextNumber(0.6,1.5); bv.MaxForce=Vector3.new(1e5,1e5,1e5)
					bv.Velocity=Vector3.new(rng:NextNumber(-25,25),-20,rng:NextNumber(-25,25))
					h:ChangeState(Enum.HumanoidStateType.FallingDown)
					task.delay(0.35, function() if bv and bv.Parent then bv.MaxForce=Vector3.new(1e5,0,1e5) end end)
					return
				end
				local cam=workspace.CurrentCamera; local mv=Vector3.zero
				if userInputService:IsKeyDown(Enum.KeyCode.W) then mv=mv+Vector3.new(0,0,-1) end
				if userInputService:IsKeyDown(Enum.KeyCode.S) then mv=mv+Vector3.new(0,0,1)  end
				if userInputService:IsKeyDown(Enum.KeyCode.A) then mv=mv+Vector3.new(-1,0,0) end
				if userInputService:IsKeyDown(Enum.KeyCode.D) then mv=mv+Vector3.new(1,0,0)  end
				local fd=mv*0.3+lurchDir*1.0
				if fd.Magnitude>0 then
					local wd=cam.CFrame:VectorToWorldSpace(fd).Unit
					bv.Velocity=Vector3.new(wd.X,0,wd.Z)*(h.WalkSpeed*0.8)
				else bv.Velocity=Vector3.zero end
			end)
		end
		task.delay(8, function()
			wobbling=false; if stumbleConn then stumbleConn:Disconnect() end
			pcall(function() if bv and bv.Parent then bv:Destroy() end end)
			pcall(function() if h and h.Parent and origJump then h.JumpPower=origJump end end)
			tweenService:Create(cc,   TweenInfo.new(1.2), {TintColor=Color3.new(1,1,1),Saturation=0,Brightness=0,Contrast=0}):Play()
			tweenService:Create(blur, TweenInfo.new(1.2), {Size=0}):Play()
			tiltFrame.Rotation=0; task.wait(1.3)
			pcall(function() dg:Destroy() end); pcall(function() cc:Destroy() end); pcall(function() blur:Destroy() end)
		end)
	end
end)()

local doFlashbang
;(function()
	doFlashbang = function()
		if _nvL.coreGui:FindFirstChild("FlashbangGui") then _nvL.coreGui:FindFirstChild("FlashbangGui"):Destroy() end
		local fg = createInstance("ScreenGui")
		_G._nv_stealthParent(fg)
		fg.Name = "FlashbangGui"; fg.DisplayOrder = 9997
		fg.IgnoreGuiInset = true; fg.ResetOnSpawn = false
		local snd = createInstance("Sound", {
			Parent = fg,
			SoundId = "rbxassetid://255881176",
			Volume = 1,
		}); snd:Play()
		local white = createInstance("Frame", {
			Parent = fg,
			Size = UDim2.new(1,0,1,0),
			BackgroundColor3 = Color3.new(1,1,1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 5,
		})
		task.delay(1, function()
			white.BackgroundTransparency = 0
		end)
		task.spawn(function()
			local waited = 0
			repeat task.wait(0.05); waited = waited + 0.05 until snd.TimeLength > 0 or waited >= 3
			local remaining = math.max(snd.TimeLength - snd.TimePosition, 0)
			task.wait(remaining)
			tweenService:Create(white, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()
			task.wait(1.3); pcall(function() fg:Destroy() end)
		end)
	end
end)()

local function doFlip()
	if _nvL.coreGui:FindFirstChild("FlipGui") then _nvL.coreGui:FindFirstChild("FlipGui"):Destroy() end
	local fg = createInstance("ScreenGui")
	_G._nv_stealthParent(fg)
	fg.Name = "FlipGui"; fg.DisplayOrder = 9992; fg.IgnoreGuiInset = true
	local cam = workspace.CurrentCamera; local flipped = true; local flipConn
	flipConn = runService.RenderStepped:Connect(function()
		if not flipped then if flipConn then flipConn:Disconnect() end; return end
		cam.CFrame = cam.CFrame * CFrame.Angles(0, 0, math.pi)
	end)
	task.delay(10, function() flipped=false; pcall(function() fg:Destroy() end) end)
end

local doSpasm
;(function()
	doSpasm = function()
		if _nvL.coreGui:FindFirstChild("SpasmGui") then _nvL.coreGui:FindFirstChild("SpasmGui"):Destroy() end
		local sg = createInstance("ScreenGui")
		_G._nv_stealthParent(sg)
		sg.Name = "SpasmGui"; sg.DisplayOrder = 9993
		sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false
		local rainbow = createInstance("Frame", {
			Parent = sg,
			Size = UDim2.new(1,0,1,0),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHSV(0,0.7,1),
			BackgroundTransparency = 0.65,
		})
		local active = true; local hue = 0
		local rainbowConn
		rainbowConn = runService.RenderStepped:Connect(function(dt)
			if not active then if rainbowConn then rainbowConn:Disconnect() end; return end
			hue = (hue + dt*0.4) % 1
			rainbow.BackgroundColor3 = Color3.fromHSV(hue, 0.8, 1)
		end)
		local c = _nvL.lp.Character; local h = c and c:FindFirstChildOfClass("Humanoid")
		local R6 = {"27789359","30196114","248263260","45834924","33796059","28488254","52155728"}
		local R15 = {"3333432454","4555808220","4049037604","4555782893","10214311282",
		             "10714010337","10713981723","10714372526","10714076981","10714392151","11444443576"}
		local dances = (h and h.RigType==Enum.HumanoidRigType.R15) and R15 or R6
		local rng = Random.new(); local current = nil; local running = true
		task.spawn(function()
			while running and c and h and h.Parent do
				pcall(function()
					if current then current:Stop(0) end
					local anim = createInstance("Animation", { AnimationId = "rbxassetid://" .. dances[rng:NextInteger(1,#dances)] })
					local track = h:LoadAnimation(anim)
					track.Looped = false; track:Play(0); current = track
				end)
				task.wait(0.18)
			end
		end)
		task.delay(6.7, function()
			running=false; active=false
			pcall(function() if current then current:Stop(0) end end)
			tweenService:Create(rainbow, TweenInfo.new(0.3), {BackgroundTransparency=1}):Play()
			task.wait(0.4); pcall(function() sg:Destroy() end)
		end)
	end
end)()

local function doBring(posArg)
	local c = _nvL.lp.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local parts = string.split(posArg or "", ",")
	local x, y, z = tonumber(parts[1]), tonumber(parts[2]), tonumber(parts[3])
	if not x or not y or not z then return end
	hrp.CFrame = CFrame.new(x, y, z)
end

_G.doFakeban = doFakeban
_G.doFreeze = doFreeze
_G.doUnfreeze = doUnfreeze
_G.doWeed = doWeed
_G.doDrunk = doDrunk
_G.doFlashbang = doFlashbang
_G.doFlip = doFlip
_G.doSpasm = doSpasm
_G.doBring = doBring
end
