return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local getRootPart = env.getRootPart
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local runService = env.runService
	_G._automatePanel = nil
	local az = _G._nvAutomate or { rules = {}, conn = nil }
	_G._nvAutomate = az
	local hs = game:GetService("HttpService")
	local tps = game:GetService("TeleportService")
	local FILE = "Yunk/automate_rules.json"

	local IF_DEFS = {
		{ id = "game_id", label = "Game Id equals", placeholder = tostring(game.PlaceId) },
		{ id = "health_lte", label = "Health <= ", placeholder = "25" },
		{ id = "speed_gte", label = "WalkSpeed >= ", placeholder = "24" },
	}
	local THEN_DEFS = {
		{ id = "tp_place", label = "Teleport to PlaceId", placeholder = "place id" },
		{ id = "tp_left", label = "Teleport left studs", placeholder = "30" },
		{ id = "tp_right", label = "Teleport right studs", placeholder = "30" },
	}

	local function findDef(list, id)
		for _, d in list do if d.id == id then return d end end
		return list[1]
	end

	local function saveRules()
		pcall(function()
			if not isfolder("Yunk") then makefolder("Yunk") end
			writefile(FILE, hs:JSONEncode(az.rules))
		end)
	end

	local function loadRules()
		pcall(function()
			if not (isfile and isfile(FILE)) then return end
			local ok, data = pcall(hs.JSONDecode, hs, readfile(FILE))
			if ok and type(data) == "table" then
				az.rules = {}
				for _, r in data do
					if type(r) == "table" then
						az.rules[#az.rules + 1] = {
							id = tostring(r.id or (os.clock() .. math.random(100, 999))),
							name = tostring(r.name or "Rule"),
							ifType = tostring(r.ifType or "game_id"),
							ifValue = tostring(r.ifValue or ""),
							thenType = tostring(r.thenType or "tp_left"),
							thenValue = tostring(r.thenValue or "30"),
							cooldown = tonumber(r.cooldown) or 1.5,
							enabled = (r.enabled ~= false),
							lastAt = 0,
						}
					end
				end
			end
		end)
	end

	local function startEngine()
		if az.conn then az.conn:Disconnect()  az.conn = nil end
		az.conn = runService.Heartbeat:Connect(function()
			if not az.rules or #az.rules == 0 then return end
			local char = _nvL.lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = getRootPart(char)
			local now = os.clock()
			for _, r in az.rules do
				if r.enabled then
					local pass = false
					if r.ifType == "game_id" then
						pass = tonumber(r.ifValue) == game.PlaceId
					elseif r.ifType == "health_lte" then
						pass = hum and (hum.Health <= (tonumber(r.ifValue) or 0))
					elseif r.ifType == "speed_gte" then
						pass = hum and (hum.WalkSpeed >= (tonumber(r.ifValue) or math.huge))
					end
					if pass and (now - (r.lastAt or 0)) >= (tonumber(r.cooldown) or 1.5) then
						r.lastAt = now
						if r.thenType == "tp_place" then
							local pid = tonumber(r.thenValue)
							if pid then pcall(function() tps:Teleport(pid, _nvL.lp) end) end
						elseif r.thenType == "tp_left" then
							if root then
								local studs = tonumber(r.thenValue) or 30
								root.CFrame = root.CFrame * CFrame.new(-studs, 0, 0)
							end
						elseif r.thenType == "tp_right" then
							if root then
								local studs = tonumber(r.thenValue) or 30
								root.CFrame = root.CFrame * CFrame.new(studs, 0, 0)
							end
						end
					end
				end
			end
		end)
	end

	loadRules()
	startEngine()


	local function _setup()
		local PANEL_W, PANEL_H = 340, 550
		_G._automatePanel = makeFloatingPanel(PANEL_W, PANEL_H, 0.5, 0.45)
		_G._automatePanel.Name = "AutomatePanel"
		_G._automatePanel.BackgroundTransparency = 0

		local bar = makePanelTitleBar(_G._automatePanel, "Automate", function()
			_G._automatePanel.Visible = false
		end)
		_cs.makePanelDraggable(_G._automatePanel, bar)

		local pk = _G._nv_popC
		local azBody, BW = pk.body(_G._automatePanel)

		local ifChip = pk.chip(azBody, 0, 0, 64, "If")
		local thenChip = pk.chip(azBody, 70, 0, 72, "Then")
		local ifTab, thenTab = ifChip.button, thenChip.button
		pk.label(azBody, "Tap a row to change it", Enum.Font.GothamMedium, 11, pk.SUBTLE, UDim2.fromOffset(150, 0), UDim2.new(1, -150, 0, 28), Enum.TextXAlignment.Right)

		local buildCard = pk.group(azBody, 40, 157)

		local ifFrame = createInstance("Frame", { Parent = buildCard, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 0, 96), ZIndex = 21 })

		local thenFrame = createInstance("Frame", { Parent = buildCard, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 0, 96), ZIndex = 21, Visible = false })

		local ifTypeIdx, thenTypeIdx = 1, 1
		local function typeButton(parent)
			local b = createInstance("TextButton", {
				Parent = parent,
				Size = UDim2.new(1, 0, 0, 48),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = C.TEXT,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 22,
			})
			local pad = createInstance("UIPadding", { Parent = b, PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 44) })
			local hint = pk.icon(b, "shuffle", 16, 0, 16, pk.SUBTLE)
			hint.AnchorPoint = Vector2.new(1, 0)
			hint.Position = UDim2.new(1, 30, 0, 16)
			pk.press(b, 0.985)
			return b
		end
		local ifTypeBtn = typeButton(ifFrame)
		local ifVal = pk.field(ifFrame, UDim2.fromOffset(12, 50), UDim2.new(1, -24, 0, 36), "", "")
		local thenTypeBtn = typeButton(thenFrame)
		local thenVal = pk.field(thenFrame, UDim2.fromOffset(12, 50), UDim2.new(1, -24, 0, 36), "", "")

		pk.line(buildCard, 96)
		local ruleName = pk.field(buildCard, UDim2.fromOffset(12, 109), UDim2.new(1, -132, 0, 36), "Rule name", "")
		local cooldown = pk.field(buildCard, UDim2.new(1, -112, 0, 109), UDim2.fromOffset(100, 36), "Seconds", "1.5", "clock")

		local addBtn = pk.pill(azBody, 0, 207, BW, 40, "Add rule")

		pk.caption(azBody, 261, "Rules")
		local listCard = pk.group(azBody, 283, 0)
		listCard.Size = UDim2.new(1, 0, 1, -283)

		local scroll = createInstance("ScrollingFrame", {
			Parent = listCard,
			Size = UDim2.new(1, 0, 1, -8),
			Position = UDim2.new(0, 0, 0, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ZIndex = 21,
		})
		local layout = createInstance("UIListLayout", { Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) })

		local function refreshTypeLabels()
			local ifDef = IF_DEFS[ifTypeIdx] or IF_DEFS[1]
			local thenDef = THEN_DEFS[thenTypeIdx] or THEN_DEFS[1]
			ifTypeBtn.Text = "IF: " .. ifDef.label
			thenTypeBtn.Text = "THEN: " .. thenDef.label
			if ifVal.Text == "" then ifVal.PlaceholderText = ifDef.placeholder or "value" end
			if thenVal.Text == "" then thenVal.PlaceholderText = thenDef.placeholder or "value" end
		end
		local function setTab(isIf)
			ifFrame.Visible = isIf
			thenFrame.Visible = not isIf
			pk.paintChip(ifChip, isIf)
			pk.paintChip(thenChip, not isIf)
		end
		ifTab.MouseButton1Click:Connect(function() setTab(true) end)
		thenTab.MouseButton1Click:Connect(function() setTab(false) end)
		ifTypeBtn.MouseButton1Click:Connect(function()
			ifTypeIdx = ifTypeIdx + 1 ; if ifTypeIdx > #IF_DEFS then ifTypeIdx = 1 end
			refreshTypeLabels()
		end)
		thenTypeBtn.MouseButton1Click:Connect(function()
			thenTypeIdx = thenTypeIdx + 1 ; if thenTypeIdx > #THEN_DEFS then thenTypeIdx = 1 end
			refreshTypeLabels()
		end)
		refreshTypeLabels()
		setTab(true)

		local function refreshRules()
			for _, child in scroll:GetChildren() do
				if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
			end
			for i, r in az.rules do
				local row = createInstance("Frame", { Parent = scroll, Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = i, ZIndex = 21 })
				if i > 1 then pk.line(row, 0) end

				pk.label(row, r.name or ("Rule " .. i), Enum.Font.GothamBold, 13, C.TEXT, UDim2.fromOffset(14, 9), UDim2.new(1, -124, 0, 16))

				local ifLbl = findDef(IF_DEFS, r.ifType).label
				local thenLbl = findDef(THEN_DEFS, r.thenType).label
				local t2 = pk.label(row, ("If %s (%s)\nThen %s (%s)"):format(ifLbl, tostring(r.ifValue), thenLbl, tostring(r.thenValue)),
					Enum.Font.GothamMedium, 11, pk.SUBTLE, UDim2.fromOffset(14, 27), UDim2.new(1, -124, 0, 28))
				t2.TextYAlignment = Enum.TextYAlignment.Top
				t2.TextWrapped = true

				local toggleBtn = createInstance("TextButton", {
					Parent = row,
					Text = "",
					AutoButtonColor = false,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -54, 0.5, 0),
					Size = UDim2.new(0, 48, 0, 36),
					ZIndex = 22,
				})
				local _, ruleSwitch = pk.switch(toggleBtn, r.enabled)
				ruleSwitch.Position = UDim2.new(1, -4, 0.5, 0)
				pk.press(toggleBtn)
				toggleBtn.MouseButton1Click:Connect(function()
					r.enabled = not r.enabled
					saveRules()
					refreshRules()
				end)

				local delBtn = _G._nv_kit.softButton(row, 0, 0, 32, 32, nil, pk.TINTS.red[1], 16)
				delBtn.AnchorPoint = Vector2.new(1, 0.5)
				delBtn.Position = UDim2.new(1, -14, 0.5, 0)
				pk.icon(delBtn, "clear", 14, 9, 9, pk.TINTS.red[2])
				delBtn.MouseButton1Click:Connect(function()
					table.remove(az.rules, i)
					saveRules()
					refreshRules()
				end)
			end
			if #az.rules == 0 then
				pk.label(scroll, "No rules yet. Build one above.", Enum.Font.GothamMedium, 12, pk.SUBTLE, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 52), Enum.TextXAlignment.Center)
			end
			scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(24, #az.rules * 60))
		end
		addBtn.MouseButton1Click:Connect(function()
			local ifDef = IF_DEFS[ifTypeIdx] or IF_DEFS[1]
			local thenDef = THEN_DEFS[thenTypeIdx] or THEN_DEFS[1]
			local nm = ruleName.Text:match("^%s*(.-)%s*$")
			if nm == "" then nm = ifDef.label .. " - " .. thenDef.label end
			az.rules[#az.rules + 1] = {
				id = tostring(os.clock()) .. tostring(math.random(100, 999)),
				name = nm,
				ifType = ifDef.id,
				ifValue = ifVal.Text ~= "" and ifVal.Text or (ifDef.placeholder or ""),
				thenType = thenDef.id,
				thenValue = thenVal.Text ~= "" and thenVal.Text or (thenDef.placeholder or ""),
				cooldown = tonumber(cooldown.Text) or 1.5,
				enabled = true,
				lastAt = 0,
			}
			saveRules()
			refreshRules()
		end)
		refreshRules()
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._automatePanel) end)
end
