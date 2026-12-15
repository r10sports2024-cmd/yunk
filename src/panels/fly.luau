return function(env)
local _cs = env._cs
local _isMobile = env._isMobile
local _mv = env._mv
local _nvL = env._nvL
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
	local function _setup()
		_G._flyPanel = makeFloatingPanel(260, 206, 0.5, 0.45)
		_G._flyPanel.Name = "SuperflyPanel"
		_G._flyPanel.BackgroundTransparency = 0

		local fpBar = makePanelTitleBar(_G._flyPanel, "Superfly", function() _G._flyPanel.Visible = false end)
		_cs.makePanelDraggable(_G._flyPanel, fpBar)

		local K = _G._nv_popKit
		local fpBody = K.body(_G._flyPanel)
		local setFlyToggle
		setFlyToggle = K.featureTile(fpBody, 18, 8, 224, 84, {
			tint = "blue", icon = "flash", label = "Superfly",
			note = _isMobile and "Hold the screen to fly" or "Hold the mouse to fly",
			callback = function(v)
				if v then
					_nvL.NOFLY() ; task.wait() ; _nvL.sFLY()
					if _G._nvSuperflyStart then _G._nvSuperflyStart() end
					_nvL.notify("Superfly", "Enabled")
				else
					_nvL.NOFLY()
					_nvL.notify("Superfly", "Disabled")
				end
				if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("superfly", v) end
			end,
		})

		_G._flyToggleSet = function(on, fire)
			setFlyToggle(on, fire ~= false)
		end

		local fpGroup = K.group(fpBody, 18, 102, 224, 52)
		_G._flySlider = K.slider(fpGroup, 0, 0, 224, "Speed",
			1, 20, math.clamp(math.round(_mv.iyflyspeed), 1, 20),
			function(v)
				_mv.iyflyspeed = v
				local c = _mv._flyControl
				if c then
					if c.F ~= 0 then c.F = v end
					if c.B ~= 0 then c.B = -v end
					if c.L ~= 0 then c.L = -v end
					if c.R ~= 0 then c.R = v end
					if c.Q ~= 0 then c.Q = v * 2 end
					if c.E ~= 0 then c.E = -v * 2 end
				end
			end)
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._flyPanel) end)
	_G._nvPanelEnable = _G._nvPanelEnable or {}
	_G._nvPanelEnable.superfly = {
		ensure = function()
			_G._nvEnsurePanel("_flyPanel", _G._initFlyPanel or _initFlyPanel)
			if _G._flyPanel then _G._flyPanel.Visible = true end
		end,
		setOn = function(on, fire)
			if _G._flyToggleSet then _G._flyToggleSet(on, fire ~= false) end
		end,
	}
end
