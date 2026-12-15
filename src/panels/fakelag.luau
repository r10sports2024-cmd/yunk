return function(env)
local _cs = env._cs
local _nvL = env._nvL
local bgWallpaper = env.bgWallpaper
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
	local FAKELAG_MS = 100

	local function startFakelag()
		if _nvL.fakelagActive then return end
		_nvL.fakelagActive = true
		task.spawn(function()
			repeat task.wait()
				local hrp = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					hrp.Anchored = false
					task.wait(FAKELAG_MS * 0.001)
					hrp.Anchored = true
					task.wait(FAKELAG_MS * 0.001)
				end
			until not _nvL.fakelagActive
			local hrp = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.Anchored = false end
		end)
	end

	local function stopFakelag()
		_nvL.fakelagActive = false
	end


	local function _setup()
		_G._fakelagPanel = makeFloatingPanel(260, 159, 0.5, 0.45)
		_G._fakelagPanel.Name = "FakelagPanel"
				_G._fakelagPanel.BackgroundTransparency = 0

		bgWallpaper:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
		end)

		local fpBar = makePanelTitleBar(_G._fakelagPanel, "FAKELAG", function() _G._fakelagPanel.Visible = false end)
		_cs.makePanelDraggable(_G._fakelagPanel, fpBar)

		local fpCard = _G._nv_popC.group(_G._nv_popC.body(_G._fakelagPanel), 0, 101)

		local setFl = _G._nv_popC.toggleRow(fpCard, 0, "Fakelag", "Stutter your position for others", "pulse", false, function(v)
			if v then
				stopFakelag()
				task.wait()
				startFakelag()
				_nvL.notify("Fakelag", "Enabled")
			else
				stopFakelag()
				_nvL.notify("Fakelag", "Disabled")
			end
			if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("fakelag", v) end
		end)
		_G._nvFakelagSetEnable = function(on, fire)
			if setFl then setFl(on, fire ~= false) end
		end

		_G._nv_popC.line(fpCard, 48)
		_G._nv_popC.slider(fpCard, 53, "Delay", FAKELAG_MS, 50, 500, function(v)
			FAKELAG_MS = v
		end, function(v) return v .. " ms" end)
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._fakelagPanel) end)
end
