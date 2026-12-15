return function(env, parent, yOff, zBase, opts)
local C = env.C
local createInstance = env.createInstance
local tween = env.tween
	opts = opts or {}
	local items = type(opts.items) == "table" and opts.items or {}
	local selectedId = opts.selected
	local onSelect = opts.onSelect
	local onHeight = opts.onHeight
	local z = zBase or 160
	local ROW = 38
	local MAX_LIST = 152
	local TI = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	local wrap = createInstance("Frame", {
		Parent = parent,
		Name = opts.name or "SelectDrop",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, yOff),
		Size = UDim2.new(1, 0, 0, ROW),
		ZIndex = z,
		ClipsDescendants = true,
	})

	local head = createInstance("Frame", { Parent = wrap, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ROW), ZIndex = z })

	local lbl = createInstance("TextLabel", {
		Parent = head,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.new(0.42, -12, 1, 0),
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.TEXT,
		Text = opts.label or "Select",
		ZIndex = z + 1,
	})

	local valLbl = createInstance("TextLabel", {
		Parent = head,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -40, 0.5, 0),
		Size = UDim2.new(0.5, -8, 1, 0),
		Font = Enum.Font.GothamSemibold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = C.DIM,
		Text = "",
		ZIndex = z + 1,
	})

	local minBtn = createInstance("TextButton", {
		Parent = head,
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.new(0, 22, 0, 22),
		ZIndex = z + 2,
	})

	local minIcon = createInstance("ImageLabel", {
		Parent = minBtn,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 13, 0, 13),
		Icon = "chevrondown",
		ImageColor3 = Color3.new(1, 1, 1),
		ImageTransparency = 0.45,
		ZIndex = z + 3,
	})

	local headBtn = createInstance("TextButton", { Parent = head, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = z + 4 })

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
	local rowById = {}

	local function itemName(id)
		for i = 1, #items do
			local it = items[i]
			if it and it.id == id then
				return it.name or tostring(id)
			end
		end
		return opts.fallbackName or ""
	end

	local function paintIcon()
		local bright = open or hovered
		tween(minIcon, TweenInfo.new(bright and 0.15 or 0.2, Enum.EasingStyle.Quint), {
			ImageTransparency = bright and 0 or 0.45,
		})
	end

	local function applyHeight()
		local listH = open and math.min(contentH, MAX_LIST) or 0
		tween(list, TI, { Size = UDim2.new(1, 0, 0, listH) })
		local wrapH = ROW + listH
		tween(wrap, TI, { Size = UDim2.new(1, 0, 0, wrapH) })
		if onHeight then onHeight(wrapH) end
	end

	local function paintRows()
		valLbl.Text = itemName(selectedId)
		for id, row in rowById do
			local nm = row:FindFirstChild("NameLbl")
			if nm and nm:IsA("TextLabel") then
				nm.TextColor3 = (id == selectedId) and C.ACCENT or C.TEXT
			end
		end
	end

	local function setSelected(id, fire)
		selectedId = id
		paintRows()
		if fire and onSelect then
			local picked
			for i = 1, #items do
				if items[i] and items[i].id == id then
					picked = items[i]
					break
				end
			end
			onSelect(id, picked)
		end
	end

	local function addRow(item, order)
		if not item or item.id == nil then return end
		local row = createInstance("Frame", { Parent = list, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ROW), LayoutOrder = order, ZIndex = z + 2 })
		rowById[item.id] = row

		local nm = createInstance("TextLabel", {
			Parent = row,
			Name = "NameLbl",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 16, 0.5, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Font = Enum.Font.GothamSemibold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = C.TEXT,
			Text = item.name or tostring(item.id),
			ZIndex = z + 3,
		})

		local btn = createInstance("TextButton", { Parent = row, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = z + 5 })

		btn.MouseButton1Click:Connect(function()
			setSelected(item.id, true)
			open = false
			paintIcon()
			applyHeight()
		end)
	end

	for i = 1, #items do
		addRow(items[i], i)
	end
	contentH = #items * ROW
	list.CanvasSize = UDim2.new(0, 0, 0, contentH)

	local function setOpen(v)
		open = v and true or false
		paintIcon()
		applyHeight()
	end
	headBtn.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)
	headBtn.MouseEnter:Connect(function()
		hovered = true
		paintIcon()
	end)
	headBtn.MouseLeave:Connect(function()
		hovered = false
		paintIcon()
	end)

	paintRows()
	applyHeight()
	return wrap, {
		setSelected = function(id, fire) setSelected(id, fire == true) end,
		getSelected = function() return selectedId end,
		setOpen = setOpen,
		setFallbackName = function(name)
			opts.fallbackName = name
			paintRows()
		end,
	}
end
