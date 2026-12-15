return function(env)
local _cs = env._cs
local _nvL = env._nvL
local bgWallpaper = env.bgWallpaper
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local players = env.players
local runService = env.runService
	local tfFlingEnabled = false
	local tfCollisionEnabled = false
	local tfFlingConn = nil
	local tfCollConn = nil
	local tfCollWas = setmetatable({}, {__mode = "k"})

	local function tfSetFling(enabled)
		tfFlingEnabled = enabled
		_cs.tfFlingOn = enabled
		if tfFlingConn then tfFlingConn:Disconnect() tfFlingConn = nil end
		if not enabled then return end
		tfFlingConn = runService.Heartbeat:Connect(function()
			if not tfFlingEnabled then return end
			local char = _nvL.lp.Character
			if not char or not char.Parent then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not root or not root.Parent or not hum or hum.Health <= 0 then return end
			local vel = root.Velocity
			root.Velocity = vel * 500000 + Vector3.new(0, 500000, 0)
			runService.RenderStepped:Wait()
			if root and root.Parent then root.Velocity = vel end
		end)
	end

	local function tfSetCollision(enabled)
		tfCollisionEnabled = enabled
		if tfCollConn then tfCollConn:Disconnect() tfCollConn = nil end
		if not enabled then
			for part in tfCollWas do
				if part.Parent then pcall(function() part.CanCollide = true end) end
			end
			table.clear(tfCollWas)
			return
		end
		tfCollConn = runService.Stepped:Connect(function()
			if not tfCollisionEnabled then return end
			for _, player in players:GetPlayers() do
				if player ~= _nvL.lp and player.Character then
					pcall(function()
						for _, part in player.Character:GetChildren() do
							if part:IsA("BasePart") and part.CanCollide then
								tfCollWas[part] = true
								part.CanCollide = false
							end
						end
					end)
				end
			end
		end)
	end

	local function _setup()
		_G._touchFlingPanel = makeFloatingPanel(260, 198, 0.5, 0.45)
		_G._touchFlingPanel.Name = "TouchFlingPanel"
		_G._touchFlingPanel.BackgroundTransparency = 0

		bgWallpaper:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
		end)

		local tfBar = makePanelTitleBar(_G._touchFlingPanel, "Touch fling", function() _G._touchFlingPanel.Visible = false end)
		_cs.makePanelDraggable(_G._touchFlingPanel, tfBar)

		local K = _G._nv_popKit
		local tfBody = K.body(_G._touchFlingPanel)
		local setFling = K.featureTile(tfBody, 18, 8, 224, 84, {
			tint = "red", icon = "flash", label = "Fling", onText = "On, touch someone", offText = "Off",
			callback = function(v)
				tfSetFling(v)
				if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("touchfling", v) end
			end,
		})
		local tfGroup = K.group(tfBody, 18, 102, 224, 44)
		K.toggleRow(tfGroup, 0, 224, "No-Clip", "Pass through other players", false, function(v) tfSetCollision(v) end)
		_G._nvTouchFlingSetEnable = function(on, fire)
			if setFling then setFling(on, fire ~= false) end
		end
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._touchFlingPanel) end)
end
