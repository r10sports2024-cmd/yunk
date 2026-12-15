return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local tween = env.tween
	local function ensureEffectPanel(cmdName, opts)
		opts = opts or {}
		_G._nvEffectPanels = _G._nvEffectPanels or {}
		local hasArgs = opts.hasArgs == true or (type(opts.args) == "string" and opts.args ~= "")
		local panelH = hasArgs and 156 or 110
		local cardH = 48
		local cardY = 44

		local existing = _G._nvEffectPanels[cmdName]
		if existing and existing.panel and existing.panel.Parent then
			local pnl0 = existing.panel
			local needRebuild = false
			if math.abs((pnl0.Size and pnl0.Size.Y.Offset or 0) - panelH) > 1 then
				needRebuild = true
			end
			if needRebuild then
				pcall(function() pnl0:Destroy() end)
				_G._nvEffectPanels[cmdName] = nil
			else
				return existing
			end
		end

		local pnl = makeFloatingPanel(260, panelH, 0.5, 0.45)
		pnl.Name = "EffectPanel_" .. tostring(cmdName)

		local title = opts.title or string.upper(tostring(cmdName))
		pnl:SetAttribute("_nvIcon", "sparkle")
		local bar = makePanelTitleBar(pnl, title, function() pnl.Visible = false end)
		if _cs and _cs.makePanelDraggable then
			_cs.makePanelDraggable(pnl, bar)
		end

		local Pk = _cs.nvPop
		local card = Pk.group(pnl, 18, cardY, 224, cardH)

		local BASE = 152
		local row = createInstance("Frame", { Parent = card, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 0, cardH), ZIndex = BASE })

		Pk.tile(row, "toggle", 14, 9)
		local lbl = createInstance("TextLabel", {
			Parent = row,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 56, 0.5, 0),
			Size = UDim2.new(1, -(56 + 66), 1, 0),
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = C.TEXT,
			Text = "Enable",
			ZIndex = BASE + 1,
		})

		local setSwitch = Pk.switch(row, false)

		local btn = createInstance("TextButton", { Parent = row, Text = "" })
		Pk.rowButton(btn, 0, 0, 224, cardH)
		btn.Size = UDim2.new(1, 0, 1, 0)
		btn.ZIndex = BASE + 8

		local argBox = nil
		if hasArgs then
			local box = Pk.field(pnl, 18, cardY + cardH + 10, 224, 36)
			local bstroke = createInstance("UIStroke", { Parent = box, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 1 })

			argBox = createInstance("TextBox", { Parent = box, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -28, 1, 0) })
			Pk.styleBox(argBox)
			argBox.PlaceholderText = (type(opts.args) == "string" and opts.args ~= "") and opts.args or "args"
			argBox.Text = ""
			argBox.ClearTextOnFocus = false
			argBox.TextXAlignment = Enum.TextXAlignment.Left
			argBox.TextYAlignment = Enum.TextYAlignment.Center
			argBox.TextTruncate = Enum.TextTruncate.AtEnd
			argBox.ZIndex = BASE + 1
			argBox.Focused:Connect(function()
				tween(bstroke, TweenInfo.new(0.15), {Transparency = 0.8})
			end)
			argBox.FocusLost:Connect(function()
				tween(bstroke, TweenInfo.new(0.2), {Transparency = 1})
			end)
		end

		local enabled = false
		local appliedArgs = nil

		local function resolveUnCmd()
			if type(opts.unCmd) == "string" and opts.unCmd ~= "" then
				return opts.unCmd
			end
			local prof = _G._nv_profileRuntime
			if prof and prof.getInverse then
				local inv = prof:getInverse(cmdName)
				if inv then return inv end
			end
			return "un" .. cmdName
		end

		local function setEnabled(v, fire)
			enabled = v and true or false
			setSwitch(enabled, true)
			if not fire then return end
			local argsText = ""
			if argBox then
				argsText = (argBox.Text or ""):match("^%s*(.-)%s*$") or ""
			end
			if enabled then
				local parts = { cmdName }
				if argsText ~= "" then
					for w in argsText:gmatch("%S+") do parts[#parts + 1] = w end
				end
				local startFn = opts.startFn
				local ok, ret = false, false
				if type(startFn) == "function" then
					ok, ret = pcall(startFn, parts)
				elseif _G._nv_execCmd then
					local line = cmdName
					if argsText ~= "" then line = cmdName .. " " .. argsText end
					_G._nvEffectPanelInternal = true
					ok, ret = pcall(_G._nv_execCmd, line, false)
					_G._nvEffectPanelInternal = false
					ok = ok and ret ~= false
					ret = ok and true or false
				end
				if not ok or ret == false then
					enabled = false
					setSwitch(false, true)
				else
					appliedArgs = argsText
					local prof = _G._nv_profileRuntime
					if prof and prof.update then
						pcall(function() prof:update(cmdName, parts) end)
					end
				end
				if _G._nv_syncEffectPanels then task.defer(_G._nv_syncEffectPanels) end
			else
				appliedArgs = nil
				local unCmd = resolveUnCmd()
				local line = unCmd
				local prof = _G._nv_profileRuntime
				local forward = prof and prof.argForward and prof.argForward[cmdName]
				local unDef = nil
				if prof and prof.find then unDef = prof:find(unCmd) end
				if (forward or (unDef and unDef.args and unDef.args ~= "")) and argsText ~= "" then
					line = unCmd .. " " .. argsText
				end
				if _G._nv_execCmd then
					pcall(_G._nv_execCmd, line, false)
				end
				if _G._nv_syncEffectPanels then task.defer(_G._nv_syncEffectPanels) end
			end
		end

		btn.MouseButton1Click:Connect(function()
			setEnabled(not enabled, true)
		end)
		if argBox then
			argBox.FocusLost:Connect(function()
				if not enabled then return end
				local t = (argBox.Text or ""):match("^%s*(.-)%s*$") or ""
				if t == "" or t == appliedArgs then return end
				setEnabled(true, true)
			end)
		end

		local api = {
			panel = pnl,
			setEnabled = setEnabled,
			setArgs = function(t)
				if argBox then argBox.Text = tostring(t or "") end
			end,
			getArgs = function()
				if not argBox then return "" end
				return (argBox.Text or ""):match("^%s*(.-)%s*$") or ""
			end,
			show = function()
				pnl.Visible = true
			end,
			hide = function()
				pnl.Visible = false
			end,
			toggle = function()
				pnl.Visible = not pnl.Visible
			end,
			isEnabled = function()
				return enabled
			end,
			isVisible = function()
				return pnl.Visible
			end,
		}
		_G._nvEffectPanels[cmdName] = api
		pcall(function() _nvL.applyThemeTo(pnl) end)
		return api
	end
	_G._nv_ensureEffectPanel = ensureEffectPanel
	_G._nvEnsureEffectPanel = ensureEffectPanel
	_G._nv_syncEffectPanels = function()
		local prof = _G._nv_profileRuntime
		local panels = _G._nvEffectPanels
		if type(panels) == "table" then
			for name, api in panels do
				if api and api.setEnabled then
					local on = prof and prof.activeArgs and prof.activeArgs[name] ~= nil
					api.setEnabled(on and true or false, false)
				end
			end
		end
		local specs = _G._nvPanelEnable
		if type(specs) == "table" then
			for name, spec in specs do
				if spec and spec.setOn then
					local on = prof and prof.activeArgs and prof.activeArgs[name] ~= nil
					pcall(spec.setOn, on and true or false, false)
				end
			end
		end
		if _G._nv_syncCmdRowToggles then
			task.defer(_G._nv_syncCmdRowToggles)
		end
	end
end
