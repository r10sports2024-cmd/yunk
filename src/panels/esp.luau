return function(env)
local _cs = env._cs
local _nvL = env._nvL
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local tween = env.tween
	local function _setup()
		_G._espPanel = makeFloatingPanel(280, 340, 0.18, 0.42)
		_G._espPanel.Name = "EspPanel"
		_G._espPanel.BackgroundTransparency = 0
		_G._espPanel.ClipsDescendants = false

		local epBar = makePanelTitleBar(_G._espPanel, "ESP", function() _G._espPanel.Visible = false end)
		_cs.makePanelDraggable(_G._espPanel, epBar)

		local K = _G._nv_popKit
		local epBody, epTop = K.body(_G._espPanel)
		local W = 244

		local setEsp, setChams, _setHitboxes

		setEsp = K.featureTile(epBody, 18, 8, 117, 84, {
			tint = "blue", icon = "esp", label = "ESP",
			callback = function(v)
				if v then
					if setChams then setChams(false, false) end
					if _G._visSetMode then _G._visSetMode("esp") end
					_nvL.notify("ESP", "Enabled")
				else
					if _G._visGetMode and _G._visGetMode() == "esp" then
						if _G._visSetMode then _G._visSetMode("off") end
						_nvL.notify("ESP", "Disabled")
					end
				end
				if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("esp", v) end
			end,
		})

		setChams = K.featureTile(epBody, 18 + 127, 8, 117, 84, {
			tint = "purple", icon = "eye", label = "Chams",
			callback = function(v)
				if v then
					if setEsp then setEsp(false, false) end
					if _G._visSetMode then _G._visSetMode("chams") end
					_nvL.notify("Chams", "Enabled")
				else
					if _G._visGetMode and _G._visGetMode() == "chams" then
						if _G._visSetMode then _G._visSetMode("off") end
						_nvL.notify("Chams", "Disabled")
					end
				end
			end,
		})

		local extras = K.group(epBody, 18, 102, W, 132)
		_setHitboxes = K.toggleRow(extras, 0, W, "Hitboxes", nil, false, function(v)
			if _G._visSetHitboxes then _G._visSetHitboxes(v) end
			pcall(function() settings():GetService("RenderSettings").ShowBoundingBoxes = v end)
			_nvL.notify("Hitboxes", v and "Enabled" or "Disabled")
		end, true)

		K.toggleRow(extras, 44, W, "Team colors", nil, _G._nvEspTeam.useTeamColor, function(v)
			_G._nvEspTeam.useTeamColor = v and true or false
			if _G._nvEspTeamPing then _G._nvEspTeamPing() end
			_nvL.notify("ESP", v and "Using team colors" or "Default colors")
		end, true)
		K.toggleRow(extras, 88, W, "Tracers", "Lines to every player", _G._visGetTracers and _G._visGetTracers() or false, function(v)
			if _G._visSetTracers then _G._visSetTracers(v) end
			_nvL.notify("Tracers", v and "Enabled" or "Disabled")
		end)

		local teams = K.group(epBody, 18, 244, W, 44)
		local function sizeFromDrop(h)
			local TI = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			tween(teams, TI, { Size = UDim2.fromOffset(W, h) })
			if _G._espPanel then
				tween(_G._espPanel, TI, { Size = UDim2.new(0, 280, 0, epTop + 244 + h + 18) })
			end
		end
		_G._nvMakeTeamHideDropdown(teams, 0, 160, sizeFromDrop)

		_G._nvEspSetEnable = function(on, fire)
			if setEsp then setEsp(on, fire ~= false) end
		end
		_G._nvEspPanelSync = function(mode)
			if setEsp then setEsp(mode == "esp", false) end
			if setChams then setChams(mode == "chams", false) end
		end
	end

	_setup()
end
