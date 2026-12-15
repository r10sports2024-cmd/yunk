return function(env)
local _cs = env._cs
local _nvL = env._nvL
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local players = env.players
	local function makeTimestopToggle(parent, yOff, label, default, callback)
		return (_G._nv_popKit.featureTile(parent, 18, yOff + 8, 224, 84, {
			tint = "yellow", icon = "clock", label = label, default = default, callback = callback,
		}))
	end

	local function doTimestop(enable, init)
		for _, c in _G._timestopConns do pcall(function() c:Disconnect() end) end
		_G._timestopConns = {}
		if enable then
			local function anchorChar(char)
				if not char then return end
				for _, v in char:GetDescendants() do
					pcall(function() if v:IsA("BasePart") then v.Anchored = true end end)
				end
			end
			for _, plr in players:GetPlayers() do
				if plr ~= _nvL.lp then
					anchorChar(plr.Character)
					local c = plr.CharacterAdded:Connect(function(char)
						task.wait(0.1)
						anchorChar(char)
					end)
					_G._timestopConns[#_G._timestopConns+1] = c
				end
			end
			local c2 = players.PlayerAdded:Connect(function(plr)
				local c3 = plr.CharacterAdded:Connect(function(char)
					task.wait(0.1)
					anchorChar(char)
				end)
				_G._timestopConns[#_G._timestopConns+1] = c3
			end)
			_G._timestopConns[#_G._timestopConns+1] = c2
			_nvL.notify("Timestop", "ZA WARUDO! All players frozen")
		else
			for _, plr in players:GetPlayers() do
				if plr ~= _nvL.lp and plr.Character then
					for _, v in plr.Character:GetDescendants() do
						pcall(function() if v:IsA("BasePart") then v.Anchored = false end end)
					end
				end
			end
			if not init then _nvL.notify("Timestop", "Time resumed") end
		end
	end

	local function _setup()
		_G._timestopPanel = makeFloatingPanel(260, 144, 0.5, 0.45)
		_G._timestopPanel.Name = "TimestopPanel"
		_G._timestopPanel.BackgroundTransparency = 0
		local tsBar = makePanelTitleBar(_G._timestopPanel, "Timestop", function() _G._timestopPanel.Visible = false end)
		_cs.makePanelDraggable(_G._timestopPanel, tsBar)
		local tsCard = _G._nv_popKit.body(_G._timestopPanel)
		local setTs = makeTimestopToggle(tsCard, 0, "Freeze all", false, function(v, init)
			doTimestop(v, init)
			if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("timestop", v) end
		end)
		_G._nvTimestopSetEnable = function(on, fire)
			if setTs then setTs(on, fire ~= false) end
		end
	end
	_setup()
	pcall(function() _nvL.applyThemeTo(_G._timestopPanel) end)
end
