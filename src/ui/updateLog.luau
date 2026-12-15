return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local _safeHttpGet = env._safeHttpGet
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
	local http = game:GetService("HttpService")
	local FEED = "https://gitlab.com/PrismSoftworks/novoline/-/raw/main/public/updates.json"
	local SEEN = "Yunk/updates_seen.txt"
	local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
	local WHITE = Color3.new(1, 1, 1)
	local SUBTLE = Color3.fromRGB(150, 150, 156)
	local BODY = Color3.fromRGB(206, 206, 212)
	local MONTHS = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}
	local KINDS = {
		{key = "added", label = "Added", icon = "addcircle", color = Color3.fromRGB(78, 229, 154)},
		{key = "fixed", label = "Fixed", icon = "wrench", color = Color3.fromRGB(255, 170, 64)},
		{key = "changed", label = "Changed", icon = "refresh", color = Color3.fromRGB(64, 186, 255)},
		{key = "removed", label = "Removed", icon = "subtractcircle", color = Color3.fromRGB(255, 96, 96)},
	}
	local U = {}
	_G._nv_updates = U

	local function decode(raw)
		local ok, data = pcall(function() return http:JSONDecode(raw) end)
		if not ok or type(data) ~= "table" then return nil end
		local out = {}
		for _, e in data do
			if type(e) == "table" and type(e.version) == "string" then out[#out + 1] = e end
		end
		return #out > 0 and out or nil
	end
	function U.load()
		if U.list then return U.list end
		if type(_G._nv_updatesFeed) == "string" then U.list = decode(_G._nv_updatesFeed) end
		if not U.list then
			local ok, raw = pcall(_safeHttpGet, game, FEED .. "?t=" .. os.time())
			if ok and type(raw) == "string" then U.list = decode(raw) end
		end
		return U.list
	end
	local function seen()
		local ok, v = pcall(function() return isfile(SEEN) and readfile(SEEN) or nil end)
		return ok and v or nil
	end
	local function markSeen(v)
		pcall(function()
			if not isfolder("Yunk") then makefolder("Yunk") end
			writefile(SEEN, v)
		end)
	end
	function U.latest()
		local list = U.load()
		return list and list[1]
	end
	function U.unseen()
		local top = U.latest()
		return top ~= nil and seen() ~= top.version
	end

	local function accent()
		return typeof(_G._nv_themeColor) == "Color3" and _G._nv_themeColor or C.ACCENT
	end
	local function when(d)
		local y, m, day = tostring(d or ""):match("^(%d+)-(%d+)-(%d+)")
		if not (y and MONTHS[tonumber(m)]) then return tostring(d or "") end
		return MONTHS[tonumber(m)] .. " " .. tonumber(day) .. ", " .. y
	end
	local function text(parent, value, font, size, color, props)
		local l = createInstance("TextLabel", {
			Parent = parent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, size + 4),
			Font = font,
			TextSize = size,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Text = value,
			ZIndex = 160,
		})
		for k, v in props or {} do l[k] = v end
		return l
	end
	local function wrapText(parent, value, font, size, color, order)
		return text(parent, value, font, size, color, {
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
	end
	local function column(parent, order, gap, pad)
		local f = createInstance("Frame", {
			Parent = parent,
			LayoutOrder = order or 0,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 158,
		})
		createInstance("UIListLayout", { Parent = f, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap or 0) })
		if pad then
			createInstance("UIPadding", {
				Parent = f,
				PaddingLeft = UDim.new(0, pad[1]),
				PaddingRight = UDim.new(0, pad[2]),
				PaddingTop = UDim.new(0, pad[3]),
				PaddingBottom = UDim.new(0, pad[4]),
			})
		end
		return f
	end
	local function card(parent, order)
		local f = column(parent, order, 0)
		f.BackgroundColor3 = WHITE
		f.BackgroundTransparency = 0.955
		f.ZIndex = 157
		createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, 14) })
		return f
	end
	local function icon(parent, key, size, color)
		return createInstance("ImageLabel", {
			Parent = parent,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.fromOffset(size, size),
			ImageColor3 = color,
			Icon = key,
			ZIndex = 160,
		})
	end
	local function split(s)
		local name, rest = tostring(s):match("^([%w_]+):%s*(.+)$")
		if name then return name, rest end
		return nil, tostring(s)
	end

	local function section(parent, order, kind, items)
		local box = column(parent, order, 0, {0, 0, 4, 12})
		local head = createInstance("Frame", {
			Parent = box,
			LayoutOrder = 0,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 30),
			ZIndex = 159,
		})
		icon(head, kind.icon, 15, kind.color)
		text(head, kind.label, BOLD, 13, kind.color, {Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -90, 1, 0)})
		text(head, tostring(#items), MEDIUM, 12, SUBTLE, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 0),
			Size = UDim2.new(0, 40, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		local list = column(box, 1, 9, {38, 14, 0, 0})
		local nameColor = kind.color:Lerp(WHITE, 0.35)
		local bodyColor = BODY:Lerp(kind.color, 0.12)
		for i, s in items do
			local name, rest = split(s)
			local row = column(list, i, 2)
			if name then wrapText(row, name, BOLD, 13, nameColor, 0) end
			wrapText(row, rest, MEDIUM, 12, name and bodyColor or BODY, 1)
		end
		return box
	end
	local function sections(parent, e, boxed)
		local n = 0
		for _, kind in KINDS do
			local items = e[kind.key]
			if type(items) == "table" and #items > 0 then
				n += 1
				if boxed then
					section(card(parent, 10 + n), 0, kind, items)
				else
					section(parent, 10 + n, kind, items)
				end
			end
		end
	end
	local function about(e)
		if e.date then return "Version " .. e.version .. " on " .. when(e.date) end
		return "Version " .. e.version
	end

	function U.build(list)
		local pnl = makeFloatingPanel(360, 460, 0.5, 0.45)
		pnl.Name = "UpdatesPanel"
		pnl.BackgroundTransparency = 0
		U.panel = pnl
		local bar = makePanelTitleBar(pnl, "Updates", function() pnl.Visible = false end)
		_cs.makePanelDraggable(pnl, bar)
		local top = tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34
		local scroll = createInstance("ScrollingFrame", {
			Parent = pnl,
			Name = "Body",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, top),
			Size = UDim2.new(1, 0, 1, -top),
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 0,
			ScrollBarImageTransparency = 1,
			ZIndex = 155,
		})
		createInstance("UIPadding", {
			Parent = scroll,
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 18),
		})
		createInstance("UIListLayout", { Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) })

		local first = list[1]
		local head = createInstance("Frame", {
			Parent = scroll,
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 44),
			ZIndex = 158,
		})
		local tile = createInstance("Frame", {
			Parent = head,
			BackgroundColor3 = accent(),
			BackgroundTransparency = 0.82,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(40, 40),
			ZIndex = 159,
		})
		createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(0, 12) })
		local spark = icon(tile, "megaphone", 20, accent())
		spark.AnchorPoint = Vector2.new(0.5, 0.5)
		spark.Position = UDim2.fromScale(0.5, 0.5)
		local title = type(first.title) == "string" and first.title ~= "" and first.title or "What's new"
		text(head, title, BOLD, 15, C.TEXT, {Position = UDim2.fromOffset(52, 3), Size = UDim2.new(1, -52, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd})
		text(head, about(first), MEDIUM, 12, SUBTLE, {Position = UDim2.fromOffset(52, 23), Size = UDim2.new(1, -52, 0, 16)})
		U.tint = function()
			tile.BackgroundColor3 = accent()
			spark.ImageColor3 = accent()
		end

		sections(column(scroll, 2, 10), first, true)

		if #list > 1 then
			local gap = text(scroll, "Earlier updates", BOLD, 12, SUBTLE, {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 26), TextYAlignment = Enum.TextYAlignment.Bottom})
			createInstance("UIPadding", { Parent = gap, PaddingLeft = UDim.new(0, 4) })
			for i = 2, #list do
				local e = list[i]
				local box = card(scroll, 3 + i)
				local btn = createInstance("TextButton", {
					Parent = box,
					LayoutOrder = 0,
					AutoButtonColor = false,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 48),
					Text = "",
					ZIndex = 159,
				})
				local name = type(e.title) == "string" and e.title ~= "" and e.title or ("Version " .. e.version)
				text(btn, name, BOLD, 13, C.TEXT, {Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -50, 0, 17), TextTruncate = Enum.TextTruncate.AtEnd})
				text(btn, about(e), MEDIUM, 11, SUBTLE, {Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -50, 0, 14)})
				local chev = icon(btn, "chevrondown", 14, SUBTLE)
				chev.AnchorPoint = Vector2.new(1, 0.5)
				chev.Position = UDim2.new(1, -16, 0.5, 0)
				local inner = column(box, 1, 2, {0, 0, 0, 4})
				inner.Visible = false
				createInstance("Frame", {
					Parent = inner,
					LayoutOrder = 0,
					BackgroundColor3 = WHITE,
					BackgroundTransparency = 0.93,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 1),
					ZIndex = 159,
				})
				sections(inner, e, false)
				btn.Activated:Connect(function()
					inner.Visible = not inner.Visible
					chev.Rotation = inner.Visible and 180 or 0
				end)
				if _G._nv_pressable then pcall(_G._nv_pressable, btn) end
			end
		end
	end

	function U.open()
		local list = U.load()
		if not list then _nvL.notify("Updates", "Could not load the update log") return false end
		if not (U.panel and U.panel.Parent) then U.build(list) end
		if U.tint then U.tint() end
		U.panel.Visible = true
		markSeen(list[1].version)
		return true
	end

	function U.announce()
		local top = U.latest()
		if not top or not U.unseen() then return end
		if _G._nvBoot and _G._nvBoot.firstRun then markSeen(top.version) return end
		local cards = _G._nv_islandCards
		if not cards then
			_nvL.notify("Updated to " .. top.version, "Type updates to see what's new", 6)
			return
		end
		local h
		h = cards.open("update", {
			hold = 8,
			priority = 75,
			view = {icon = "megaphone", title = "Updated to " .. top.version, sub = "See what's new"},
			tap = function()
				if h then pcall(function() h:close() end) end
				U.open()
			end,
		})
		if h.alive then cards.ping() end
	end

	task.spawn(function()
		local began = os.clock()
		repeat task.wait(1) until (_G._nvBoot and _G._nvBoot.welcomeDone) or os.clock() - began > 60
		task.wait(3)
		pcall(U.load)
		pcall(U.announce)
	end)
end
