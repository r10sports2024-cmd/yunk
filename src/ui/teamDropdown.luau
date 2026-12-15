return function(env, parent, yOff, zBase, onHeight)
local C = env.C
local createInstance = env.createInstance
local tween = env.tween
	local cfg = _G._nvEspTeam
	local teamsSvc = game:GetService("Teams")
	local K = _G._nv_popKit
	local z = zBase or 160
	local ROW = 44
	local MAX_LIST = 176
	local TI = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	local wrap = createInstance("Frame", {
		Parent = parent,
		Name = "HideTeams",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, yOff),
		Size = UDim2.new(1, 0, 0, ROW),
		ZIndex = z,
		ClipsDescendants = true,
	})

	local head = createInstance("TextButton", {
		Parent = wrap,
		Name = "Head",
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, ROW),
		ZIndex = z + 1,
	})
	if _G._nv_pressable then pcall(_G._nv_pressable, head) end
	K.rowText(head, "Hide teams", "Pick which teams ESP shows", 180)
	local chevron = _G._nv_kit.icon(head, "chevrondown", 16, 0, 0, K.SUBTLE)
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -16, 0.5, 0)
	chevron.ZIndex = z + 2

	local list = createInstance("ScrollingFrame", {
		Parent = wrap,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, ROW),
		Size = UDim2.new(1, 0, 0, 0),
		ScrollBarThickness = 0,
		ScrollBarImageColor3 = C.ACCENT,
		CanvasSize = UDim2.new(0, 0, 0, 0),
	})
	pcall(function() list.AutomaticCanvasSize = Enum.AutomaticSize.None end)
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ZIndex = z + 1

	local layout = createInstance("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0) })

	local open = false
	local hovered = false
	local contentH = 0

	local function paintIcon()
		local bright = open or hovered
		tween(chevron, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Rotation = open and 180 or 0,
			ImageColor3 = bright and C.TEXT or K.SUBTLE,
		})
	end

	local function applyHeight()
		local listH = open and math.min(contentH, MAX_LIST) or 0
		tween(list, TI, { Size = UDim2.new(1, 0, 0, listH) })
		local wrapH = ROW + listH
		tween(wrap, TI, { Size = UDim2.new(1, 0, 0, wrapH) })
		if onHeight then onHeight(wrapH) end
	end
	local function addTeamRow(key, name, order)
		local row = createInstance("Frame", { Parent = list, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ROW), LayoutOrder = order, ZIndex = z + 2 })

		local line = K.line(row, 14, 0, 0)
		line.Size = UDim2.new(1, -14, 0, 1)
		local nm = K.rowText(row, name, nil, 160)
		nm.ZIndex = z + 3

		local shown = cfg.hidden[key] ~= true
		local setSwitch = K.switch(row, shown)
		local btn = createInstance("TextButton", { Parent = row, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = z + 5 })

		btn.MouseButton1Click:Connect(function()
			shown = not shown
			setSwitch(shown, true)
			if shown then
				cfg.hidden[key] = nil
			else
				cfg.hidden[key] = true
			end
			if _G._nvEspTeamPing then _G._nvEspTeamPing() end
		end)
	end
	local function rebuild()
		for _, ch in list:GetChildren() do
			if ch:IsA("Frame") then ch:Destroy() end
		end
		addTeamRow("__none", "No team", 1)
		local order = 2
		local ok, teamList = pcall(function() return teamsSvc:GetTeams() end)
		if ok and type(teamList) == "table" then
			for _, team in teamList do
				if typeof(team) == "Instance" then
					addTeamRow(team.Name, team.Name, order)
					order = order + 1
				end
			end
		end
		contentH = math.max(0, order - 1) * ROW
		list.CanvasSize = UDim2.new(0, 0, 0, contentH)
		applyHeight()
	end
	local function setOpen(v)
		open = v and true or false
		paintIcon()
		applyHeight()
	end
	head.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)
	head.MouseEnter:Connect(function()
		hovered = true
		paintIcon()
	end)
	head.MouseLeave:Connect(function()
		hovered = false
		paintIcon()
	end)
	pcall(function()
		teamsSvc.ChildAdded:Connect(function() task.defer(rebuild) end)
		teamsSvc.ChildRemoved:Connect(function() task.defer(rebuild) end)
	end)
	rebuild()
	return wrap
end
