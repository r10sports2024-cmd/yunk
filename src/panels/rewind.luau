return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local runService = env.runService
local tween = env.tween
local userInputService = env.userInputService
	local rwKey = "R"
	local rwEnabled = false
	local rwListening = false
	local rwIsRewinding = false
	local rwHistory = {}
	local rwHeartbeat = nil
	local rwStatusLbl = nil
	local rwStatusDot = nil
	local rwBadgeLbl = nil
	local rwMobileHolding = false

	local KEY_SHORT = {
		RightAlt="RAlt",LeftAlt="LAlt",RightControl="RCtrl",LeftControl="LCtrl",
		RightShift="RShift",LeftShift="LShift",Return="Enter",CapsLock="Caps",
		Space="Space",PageUp="PgUp",PageDown="PgDn",Insert="Ins",Delete="Del",
	}
	local function shortName(k) return KEY_SHORT[k] or (k:len()<=5 and k or k:sub(1,4)..".") end

	local function setStatus(recording)
		if not rwStatusLbl or not rwStatusDot then return end
		if recording then
			rwStatusLbl.Text = "Recording"
			rwStatusLbl.TextColor3 = C.TEXT
			tween(rwStatusDot, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(255, 96, 96)})
		else
			rwStatusLbl.Text = "Stopped"
			rwStatusLbl.TextColor3 = Color3.fromRGB(150, 150, 156)
			tween(rwStatusDot, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(90, 90, 96)})
		end
	end

	local function stopRewindSystem()
		rwEnabled = false
		rwIsRewinding = false
		rwHistory = {}
		if rwHeartbeat then rwHeartbeat:Disconnect() rwHeartbeat = nil end
		setStatus(false)
	end

	local function startRewindSystem()
		if rwEnabled then return end
		rwEnabled = true
		rwHistory = {}
		setStatus(true)

		rwHeartbeat = runService.Heartbeat:Connect(function()
			local char = _nvL.lp.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local animScript = char and char:FindFirstChild("Animate")

			if not root or not hum or hum.Health <= 0 then
				rwHistory = {}
				return
			end

			local ok, kc = pcall(function() return Enum.KeyCode[rwKey] end)
			local holding = (ok and kc and userInputService:IsKeyDown(kc)) or rwMobileHolding

			if holding then
				rwIsRewinding = true
				if #rwHistory > 0 then
					if animScript then animScript.Disabled = true end
					local snap = table.remove(rwHistory, #rwHistory)
					root.CFrame = root.CFrame:Lerp(snap.cf, 0.5)
					root.AssemblyLinearVelocity = Vector3.zero
					for _, ad in snap.anims do
						local tr = ad.track
						if tr then
							if not tr.IsPlaying then tr:Play(0) end
							tr.TimePosition = ad.pos
							tr:AdjustSpeed(0)
							tr:AdjustWeight(ad.weight)
						end
					end
					if #rwHistory == 0 then
						if animScript then animScript.Disabled = false end
						for _, tr in hum:GetPlayingAnimationTracks() do
							tr:AdjustSpeed(1)
						end
						rwIsRewinding = false
					end
				else
					if animScript then animScript.Disabled = false end
					rwIsRewinding = false
				end
			else
				if rwIsRewinding then
					rwIsRewinding = false
					if animScript then animScript.Disabled = false end
					for _, tr in hum:GetPlayingAnimationTracks() do
						tr:Stop(0.1); tr:AdjustSpeed(1)
					end
				end
				local anims = {}
				for _, tr in hum:GetPlayingAnimationTracks() do
					if tr.WeightCurrent > 0 then
						anims[#anims+1] = {track=tr, pos=tr.TimePosition, weight=tr.WeightCurrent}
					end
				end
				rwHistory[#rwHistory+1] = {cf=root.CFrame, anims=anims}
				if #rwHistory > 7200 then table.remove(rwHistory, 1) end
			end
		end)
	end

	local function makeRWKeybind(parent, yOff)
		local row = _G._nv_popC.row(parent, yOff, 48, "Hold key", "Hold it to rewind", "keyboard")

		local badge = createInstance("Frame", {
			Parent = row,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.new(0, 56, 0, 28),
			BackgroundColor3 = Color3.fromRGB(46, 46, 50),
			BorderSizePixel = 0,
			ZIndex = 22,
		})
		createInstance("UICorner", { Parent = badge, CornerRadius = UDim.new(0, 14) })
		local bStroke = createInstance("UIStroke", { Parent = badge, Color = C.DIV, Thickness = 1, Transparency = 0.3 })

		rwBadgeLbl = createInstance("TextLabel", {
			Parent = badge,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextColor3 = C.TEXT,
			Text = shortName(rwKey),
			ZIndex = 23,
		})

		local btn = row

		btn.MouseButton1Click:Connect(function()
			if rwListening then return end
			rwListening = true
			rwBadgeLbl.Text = "..."
			tween(bStroke, TweenInfo.new(0.15), {Color = C.ACCENT, Transparency = 0})
			local conn
			conn = userInputService.InputBegan:Connect(function(input, gp)
				if gp then return end
				if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
				local kName = input.KeyCode.Name
				if kName == "Escape" or kName == "Backspace" then
					rwListening = false
					rwBadgeLbl.Text = shortName(rwKey)
					tween(bStroke, TweenInfo.new(0.15), {Color = C.DIV, Transparency = 0.3})
					conn:Disconnect() ; return
				end
				rwKey = kName
				rwListening = false
				rwBadgeLbl.Text = shortName(kName)
				tween(bStroke, TweenInfo.new(0.15), {Color = C.DIV, Transparency = 0.3})
				conn:Disconnect()
			end)
		end)
	end

	local function makeRWToggle(parent, yOff, label, default, callback, sub, icon)
		return _G._nv_popC.toggleRow(parent, yOff, label, sub, icon, default, callback)
	end

	local function _setup()
		_G._rewindPanel = makeFloatingPanel(260, 255, 0.5, 0.45)
		_G._rewindPanel.Name = "RewindPanel"
				_G._rewindPanel.BackgroundTransparency = 0

		local rwBar = makePanelTitleBar(_G._rewindPanel, "REWIND", function() _G._rewindPanel.Visible = false end)
		_cs.makePanelDraggable(_G._rewindPanel, rwBar)

		local pk = _G._nv_popC
		local rwBody = pk.body(_G._rewindPanel)

		local statusChip = createInstance("Frame", { Parent = rwBody, Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.955, BorderSizePixel = 0, ZIndex = 20 })
		createInstance("UICorner", { Parent = statusChip, CornerRadius = UDim.new(0, 16) })

		rwStatusDot = createInstance("Frame", {
			Parent = statusChip,
			Size = UDim2.new(0,8,0,8),
			AnchorPoint = Vector2.new(0,0.5),
			Position = UDim2.new(0,14,0.5,0),
			BackgroundColor3 = Color3.fromRGB(90, 90, 96),
			BorderSizePixel = 0,
			ZIndex = 21,
		})
		createInstance("UICorner", { Parent = rwStatusDot, CornerRadius = UDim.new(1,0) })

		rwStatusLbl = createInstance("TextLabel", {
			Parent = statusChip,
			Size = UDim2.new(1,-40,1,0),
			Position = UDim2.new(0,30,0,0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = pk.SUBTLE,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "Stopped",
			ZIndex = 21,
		})

		local rwCard = pk.group(rwBody, 42, 97)
		makeRWKeybind(rwCard, 0)
		pk.line(rwCard, 48)
		local setRw = makeRWToggle(rwCard, 49, "Enabled", false, function(v)
			if v then startRewindSystem() else stopRewindSystem() end
			if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("rewind", v) end
		end, "Keeps a trail of where you were", "record")
		_G._nvRewindSetEnable = function(on, fire)
			if setRw then setRw(on, fire ~= false) end
		end

		local mobileCard = pk.group(rwBody, 149, 48)
		makeRWToggle(mobileCard, 0, "Rewind", false, function(v)
			rwMobileHolding = v
		end, "Same as holding the key", "previous")
	end

	_setup()
end
