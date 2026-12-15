return function(env)
local C = env.C
local _cs = env._cs
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
	local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
	local WHITE = Color3.new(1, 1, 1)
	local BLACK = Color3.new(0, 0, 0)
	local SUBTLE = Color3.fromRGB(150, 150, 156)
	local textService = game:GetService("TextService")
	local function text(parent, value, font, size, color, props)
		local l = createInstance("TextLabel", {
			Parent = parent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Font = font,
			TextSize = size,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = value,
			ZIndex = 160,
		})
		for k, v in props or {} do l[k] = v end
		return l
	end
	local function frame(parent, props)
		local f = createInstance("Frame", {
			Parent = parent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 158,
		})
		for k, v in props or {} do f[k] = v end
		return f
	end
	local function corner(parent, r)
		createInstance("UICorner", { Parent = parent, CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) })
	end
	local function lift(obj, z)
		if obj:IsA("GuiObject") then obj.ZIndex = z end
		for _, d in obj:GetDescendants() do
			if d:IsA("GuiObject") then d.ZIndex = z + 1 end
		end
	end
	local function button(parent, order, b, small)
		local kit = _G._nv_kit
		local size = small and 30 or 32
		local width = small and size or math.ceil(textService:GetTextSize(b.label, 12, BOLD, Vector2.new(400, 40)).X) + (b.icon and 46 or 28)
		local btn
		if kit and kit.softButton then
			btn = kit.softButton(parent, 0, 0, width, size, function() task.spawn(b.run) end)
			if small then
				kit.icon(btn, b.icon, 14, 8, 8, C.TEXT)
			else
				if b.icon then kit.icon(btn, b.icon, 14, 14, 9, C.TEXT) end
				kit.text(btn, b.label, BOLD, 12, C.TEXT, b.icon and 34 or 14, 0, width - (b.icon and 40 or 20), 32)
			end
		else
			btn = createInstance("TextButton", {
				Parent = parent,
				AutoButtonColor = false,
				BackgroundColor3 = Color3.fromRGB(40, 40, 43),
				Size = UDim2.fromOffset(width, 32),
				Font = BOLD,
				TextSize = 12,
				TextColor3 = C.TEXT,
				Text = b.label,
			})
			corner(btn, 16)
			btn.Activated:Connect(function() task.spawn(b.run) end)
		end
		btn.LayoutOrder = order
		lift(btn, 161)
		return btn
	end
	local function flag(parent, color)
		local tile = createInstance("CanvasGroup", {
			Parent = parent,
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(42, 42),
			ZIndex = 159,
		})
		corner(tile, 11)
		local dark = color:Lerp(BLACK, 0.45)
		local cells = 4
		local step = 42 / cells
		for r = 0, cells - 1 do
			for c = 0, cells - 1 do
				if (r + c) % 2 == 1 then
					frame(tile, {
						BackgroundTransparency = 0,
						BackgroundColor3 = dark,
						Position = UDim2.fromOffset(c * step, r * step),
						Size = UDim2.fromOffset(math.ceil(step), math.ceil(step)),
						ZIndex = 160,
					})
				end
			end
		end
		createInstance("UIStroke", { Parent = tile, Color = color:Lerp(WHITE, 0.35), Thickness = 1, Transparency = 0.3 })
		return tile
	end
	local function faces(parent, ids)
		local row = frame(parent, {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 26)})
		local shown = math.min(#ids, 8)
		for i = 1, shown do
			local img = createInstance("ImageLabel", {
				Parent = row,
				BackgroundColor3 = Color3.fromRGB(40, 40, 44),
				BorderSizePixel = 0,
				Position = UDim2.fromOffset((i - 1) * 19, 0),
				Size = UDim2.fromOffset(26, 26),
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. ids[i] .. "&w=48&h=48",
				ZIndex = 160 + i,
			})
			corner(img)
			createInstance("UIStroke", { Parent = img, Color = Color3.fromRGB(18, 18, 20), Thickness = 2 })
		end
		if #ids > shown then
			text(row, "+" .. (#ids - shown), BOLD, 12, SUBTLE, {Position = UDim2.fromOffset(shown * 19 + 14, 0), Size = UDim2.fromOffset(60, 26), ZIndex = 170})
		end
		return row
	end
	local function inlineRow(parent, i, r, boxed)
		local row = frame(parent, {
			LayoutOrder = i,
			BackgroundTransparency = boxed and 0.955 or 1,
			BackgroundColor3 = WHITE,
			Size = UDim2.new(1, 0, 0, r.sub and 56 or 42),
			ZIndex = 157,
		})
		if boxed then corner(row, 14) end
		local pad = boxed and 14 or 4
		local buttons = frame(row, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -pad + 2, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 30),
		})
		createInstance("UIListLayout", {
			Parent = buttons,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		})
		for n, b in r.buttons or {} do button(buttons, n, b, true) end
		local room = -(pad + 8 + #(r.buttons or {}) * 36)
		if r.right then
			text(row, r.right, MEDIUM, 11, SUBTLE, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, room, 0.5, 0),
				Size = UDim2.fromOffset(70, 16),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			room -= 76
		end
		if r.sub then
			text(row, r.title, BOLD, 13, C.TEXT, {Position = UDim2.fromOffset(pad, 10), Size = UDim2.new(1, room - pad, 0, 18)})
			text(row, r.sub, MEDIUM, 11, SUBTLE, {Position = UDim2.fromOffset(pad, 29), Size = UDim2.new(1, room - pad, 0, 15)})
		else
			text(row, r.title, r.mono and MEDIUM or BOLD, 13, C.TEXT, {Position = UDim2.fromOffset(pad, 0), Size = UDim2.new(1, room - pad, 1, 0)})
		end
		return row
	end
	local function bright(c)
		local h, s, v = c:ToHSV()
		return Color3.fromHSV(h, s, math.max(v, 0.55))
	end
	local function card(parent, i, r)
		local tint = r.flag
		local c = frame(parent, {
			LayoutOrder = i,
			BackgroundTransparency = tint and 0 or 0.955,
			BackgroundColor3 = WHITE,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = 157,
		})
		corner(c, 14)
		if r.edge and not tint then
			createInstance("UIStroke", { Parent = c, Color = r.edge, Thickness = 1.5, Transparency = 0.3 })
		end
		if tint then
			createInstance("UIGradient", {
				Parent = c,
				Rotation = 0,
				Color = ColorSequence.new(tint:Lerp(BLACK, 0.55), Color3.fromRGB(22, 22, 25)),
				Transparency = NumberSequence.new(0.35, 0.15),
			})
			createInstance("UIStroke", { Parent = c, Color = bright(tint), Thickness = 1.5, Transparency = 0.25 })
		end
		createInstance("UIPadding", {
			Parent = c,
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
		})
		createInstance("UIListLayout", { Parent = c, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) })
		local visual = r.flag or r.thumb
		local head = frame(c, {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, visual and 42 or (r.sub and 34 or 18))})
		local x = 0
		if r.flag then
			flag(head, r.flag)
			x = 54
		elseif r.thumb then
			local img = createInstance("ImageLabel", {
				Parent = head,
				BackgroundColor3 = Color3.fromRGB(40, 40, 44),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(42, 42),
				Image = r.thumb,
				ZIndex = 159,
			})
			corner(img, not r.round and 11 or nil)
			x = 54
		end
		local top = visual and (r.sub and 4 or 12) or 0
		local titleRow = frame(head, {Position = UDim2.fromOffset(x, top), Size = UDim2.new(1, -x, 0, 18)})
		local t = text(titleRow, r.title, BOLD, 14, C.TEXT, {Size = UDim2.new(1, r.badge and -70 or 0, 1, 0)})
		if r.badge then
			t.AutomaticSize = Enum.AutomaticSize.X
			t.Size = UDim2.new(0, 0, 1, 0)
			local chip = createInstance("TextLabel", {
				Parent = titleRow,
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = r.badgeColor or r.flag or WHITE,
				BackgroundTransparency = (r.badgeColor or r.flag) and 0.55 or 0.88,
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(0, 18),
				Font = BOLD,
				TextSize = 11,
				TextColor3 = WHITE,
				Text = r.badge,
				ZIndex = 161,
			})
			corner(chip)
			createInstance("UIPadding", { Parent = chip, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
			createInstance("UIListLayout", {
				Parent = titleRow,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})
			t.LayoutOrder, chip.LayoutOrder = 1, 2
		end
		if r.sub then
			text(head, r.sub, MEDIUM, 12, SUBTLE, {Position = UDim2.fromOffset(x, top + 20), Size = UDim2.new(1, -x, 0, 16)})
		end
		if r.desc then
			text(c, r.desc, MEDIUM, 12, Color3.fromRGB(206, 206, 212), {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.None,
				TextYAlignment = Enum.TextYAlignment.Top,
			})
		end
		if r.faces and #r.faces > 0 then faces(c, r.faces) end
		if r.buttons and #r.buttons > 0 then
			local row = frame(c, {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 32)})
			createInstance("UIListLayout", {
				Parent = row,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})
			for n, b in r.buttons do button(row, n, b) end
		end
		return c
	end

	return function(title, opts)
		opts = opts or {}
		local w, maxH, style = opts.w or 340, opts.maxH or 460, opts.style or "cards"
		local L = {}
		local pnl
		local scroll
		local layout
		local function fit()
			if not (pnl and layout) then return end
			local top = tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34
			local want = math.clamp(layout.AbsoluteContentSize.Y + top + 26, opts.minH or 130, maxH)
			if math.abs(pnl.AbsoluteSize.Y - want) > 1 then pnl.Size = UDim2.fromOffset(w, want) end
		end
		local function build()
			pnl = makeFloatingPanel(w, maxH, 0.5, 0.45)
			pnl.Name = title:gsub("%s", "") .. "Panel"
			pnl.BackgroundTransparency = 0
			local bar = makePanelTitleBar(pnl, title, function() pnl.Visible = false end)
			_cs.makePanelDraggable(pnl, bar)
			local top = tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34
			scroll = createInstance("ScrollingFrame", {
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
				PaddingBottom = UDim.new(0, 16),
			})
			layout = createInstance("UIListLayout", { Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, style == "cards" and 10 or 8) })
			layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
			L.panel = pnl
		end
		function L.set(rows, empty)
			if not pnl or not pnl.Parent then build() end
			for _, c in scroll:GetChildren() do
				if c:IsA("GuiObject") then c:Destroy() end
			end
			if #rows == 0 then
				text(scroll, empty or "Nothing here yet", MEDIUM, 13, SUBTLE, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 60),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextWrapped = true,
				})
				return
			end
			if style == "list" then
				local box = frame(scroll, {
					LayoutOrder = 1,
					BackgroundTransparency = 0.955,
					BackgroundColor3 = WHITE,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 157,
				})
				corner(box, 14)
				createInstance("UIPadding", { Parent = box, PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) })
				createInstance("UIListLayout", { Parent = box, SortOrder = Enum.SortOrder.LayoutOrder })
				for i, r in rows do
					if i > 1 then
						frame(box, {LayoutOrder = i * 2 - 1, BackgroundTransparency = 0.93, BackgroundColor3 = WHITE, Size = UDim2.new(1, 0, 0, 1), ZIndex = 158})
					end
					inlineRow(box, i * 2, r, false)
				end
			elseif style == "inline" then
				for i, r in rows do inlineRow(scroll, i, r, true) end
			else
				for i, r in rows do card(scroll, i, r) end
			end
			task.defer(fit)
		end
		function L.show(rows, empty)
			L.set(rows, empty)
			pnl.Visible = true
		end
		function L.open()
			return pnl ~= nil and pnl.Parent ~= nil and pnl.Visible
		end
		return L
	end
end
