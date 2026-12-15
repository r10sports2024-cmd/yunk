return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local tween = env.tween
	local MKT = game:GetService("MarketplaceService")
	local autoSpeed = 100
	local suppressCtr = 0
	local eventCount = 0
	local entries = {}
	local activeAuto = {}
	local activeSpam = {}

	local gpPanel = makeFloatingPanel(500, 420, 0.5, 0.45)
	gpPanel.Name = "GamepassPanel"
	gpPanel.BackgroundTransparency = 0

	local gpBar = makePanelTitleBar(gpPanel, "GAMEPASS", function() gpPanel.Visible = false end)
	_cs.makePanelDraggable(gpPanel, gpBar)

	local CTRL_Y = 46
	local CTRL_H = 28

	local countChip = createInstance("Frame", {
		Parent = gpPanel,
		BackgroundColor3 = C.CARD,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 0, CTRL_Y),
		Size = UDim2.new(0, 140, 0, CTRL_H),
		ZIndex = 152,
	})
	createInstance("UICorner", { Parent = countChip, CornerRadius = UDim.new(0, 10) })
	local cStroke = createInstance("UIStroke", {
		Parent = countChip,
		Color = C.DIV,
		Thickness = 1,
		Transparency = 0.5,
	})

	local countDot = createInstance("Frame", {
		Parent = countChip,
		Size = UDim2.new(0, 6, 0, 6),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		BackgroundColor3 = C.DIV,
		BorderSizePixel = 0,
		ZIndex = 153,
	})
	createInstance("UICorner", { Parent = countDot, CornerRadius = UDim.new(1, 0) })

	local countLbl = createInstance("TextLabel", {
		Parent = countChip,
		Size = UDim2.new(1, -26, 1, 0),
		Position = UDim2.new(0, 22, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		TextSize = 11,
		TextColor3 = C.SUB,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextStrokeTransparency = 1,
		Text = "0 events",
		ZIndex = 153,
	})

	local setBtn = createInstance("TextBox", {
		Parent = gpPanel,
		Size = UDim2.new(0, 64, 0, CTRL_H),
		Position = UDim2.new(0, 160, 0, CTRL_Y),
		BackgroundColor3 = C.CARD,
		BackgroundTransparency = 0.6,
		Font = Enum.Font.GothamSemibold,
		TextSize = 11,
		TextColor3 = C.TEXT,
		TextStrokeTransparency = 1,
		PlaceholderColor3 = C.DIM,
		PlaceholderText = "100",
		Text = tostring(autoSpeed),
		ClearTextOnFocus = false,
		BorderSizePixel = 0,
		ZIndex = 152,
	})
	createInstance("UICorner", { Parent = setBtn, CornerRadius = UDim.new(0, 10) })
	setBtn:GetPropertyChangedSignal("Text"):Connect(function()
		local stripped = setBtn.Text:gsub("%D", ""):sub(1, 4)
		if stripped ~= setBtn.Text then setBtn.Text = stripped end
	end)
	setBtn.FocusLost:Connect(function()
		local v = tonumber(setBtn.Text)
		if v and v >= 1 and v <= 1000 then
			autoSpeed = math.floor(v)
			setBtn.Text = tostring(autoSpeed)
		else
			setBtn.Text = tostring(autoSpeed)
		end
	end)

	local stopAllBtn = createInstance("TextButton", {
		Parent = gpPanel,
		Size = UDim2.new(0, 76, 0, CTRL_H),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -96, 0, CTRL_Y),
		BackgroundColor3 = C.CARD,
		BackgroundTransparency = 0.6,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = C.SUB,
		TextStrokeTransparency = 1,
		Text = "Stop",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 152,
	})
	createInstance("UICorner", { Parent = stopAllBtn, CornerRadius = UDim.new(0, 10) })

	local clearBtn = createInstance("TextButton", {
		Parent = gpPanel,
		Size = UDim2.new(0, 72, 0, CTRL_H),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, CTRL_Y),
		BackgroundColor3 = C.CARD,
		BackgroundTransparency = 0.6,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = C.SUB,
		TextStrokeTransparency = 1,
		Text = "Clear",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 152,
	})
	createInstance("UICorner", { Parent = clearBtn, CornerRadius = UDim.new(0, 10) })

	do
		local div = createInstance("Frame", {
			Parent = gpPanel,
			BackgroundColor3 = C.DIV,
			BorderSizePixel = 0,
			BackgroundTransparency = 0,
			Position = UDim2.new(0, 12, 0, CTRL_Y + CTRL_H + 6),
			Size = UDim2.new(1, -24, 0, 1),
			Visible = false,
			ZIndex = 152,
		})
		local dg = createInstance("UIGradient", {
			Parent = div,
			Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.8),
			NumberSequenceKeypoint.new(0.15, 0),
			NumberSequenceKeypoint.new(0.85, 0),
			NumberSequenceKeypoint.new(1, 0.8),
		}),
		})
	end

	local SCROLL_Y = CTRL_Y + CTRL_H + 14
	local PANEL_H = 420

	local scrollBox = createInstance("Frame", {
		Parent = gpPanel,
		BackgroundColor3 = C.BG,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 0, SCROLL_Y),
		Size = UDim2.new(1, -24, 0, PANEL_H - SCROLL_Y - 10),
		ClipsDescendants = true,
		ZIndex = 152,
	})
	createInstance("UICorner", { Parent = scrollBox, CornerRadius = UDim.new(0, 10) })
	local sbStroke = createInstance("UIStroke", {
		Parent = scrollBox,
		Color = C.DIV,
		Thickness = 1,
		Transparency = 0.6,
	})

	local scroll = createInstance("ScrollingFrame", {
		Parent = scrollBox,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		ScrollBarImageColor3 = C.ACCENT,
		ScrollBarImageTransparency = 0.6,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
	})
	pcall(function() scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
	scroll.ZIndex = 152

	local listLayout = createInstance("UIListLayout", {
		Parent = scroll,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
		VerticalAlignment = Enum.VerticalAlignment.Top,
	})
	local listPad = createInstance("UIPadding", {
		Parent = scroll,
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	})

	local function setEmpty(show)
		local e = scroll:FindFirstChild("_GP_Empty")
		if show and not e then
			local el = createInstance("TextLabel", {
				Parent = scroll,
				Name = "_GP_Empty",
				Size = UDim2.new(1, -8, 0, 260),
				BackgroundTransparency = 1,
				Text = "Waiting for marketplace events...\n\nProduct  -  Gamepass  -  Bulk  -  Purchase\nevents will appear here.",
				TextColor3 = C.DIM,
				TextStrokeTransparency = 1,
				Font = Enum.Font.GothamSemibold,
				TextSize = 12,
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Center,
				LayoutOrder = 99999,
				ZIndex = 153,
			})
		elseif not show and e then
			e:Destroy()
		end
	end

	local TYPE_COL = {
		Product = Color3.fromRGB(200,  40,  40),
		Gamepass = Color3.fromRGB( 80, 120, 220),
		Bulk = Color3.fromRGB(180, 140,  10),
		Purchase = Color3.fromRGB(200,  90,  20),
	}

	local function fireFakeSignal(signalType, id)
		suppressCtr = suppressCtr + 1
		pcall(function()
			if signalType == "Product" then
				MKT:SignalPromptProductPurchaseFinished(_nvL.lp.UserId, id, true)
			elseif signalType == "Gamepass" then
				MKT:SignalPromptGamePassPurchaseFinished(_nvL.lp, id, true)
			elseif signalType == "Bulk" then
				MKT:SignalPromptBulkPurchaseFinished(_nvL.lp.UserId, id, true)
			elseif signalType == "Purchase" then
				MKT:SignalPromptPurchaseFinished(_nvL.lp.UserId, id, true)
			end
		end)
		suppressCtr = suppressCtr - 1
	end

	local function stopAll()
		for btn, data in activeAuto do
			data.active = false
			if data.loop then task.cancel(data.loop) end
			if btn and btn.Parent then
				btn.Text = "Auto"
				btn.TextColor3 = C.SUB
				btn.BackgroundColor3 = C.BG
			end
		end
		table.clear(activeAuto)
		for btn, data in activeSpam do
			data.active = false
			if data.loop then task.cancel(data.loop) end
			if btn and btn.Parent then
				btn.Text = "Run"
				btn.TextColor3 = C.SUB
				btn.BackgroundColor3 = C.BG
			end
		end
		table.clear(activeSpam)
	end

	local function addLog(label, id, signalType)
		if suppressCtr > 0 then return end
		setEmpty(false)

		local ENTRY_H = 44
		local badgeCol = TYPE_COL[signalType] or C.ACCENT

		local entry = createInstance("Frame", {
			Parent = scroll,
			Size = UDim2.new(1, -8, 0, ENTRY_H),
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = -eventCount,
			ZIndex = 153,
		})
		createInstance("UICorner", { Parent = entry, CornerRadius = UDim.new(0, 10) })
		tween(entry, TweenInfo.new(0.18), {BackgroundTransparency = 0.6})

		local badge = createInstance("Frame", {
			Parent = entry,
			Size = UDim2.new(0, 70, 0, 22),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			BackgroundColor3 = badgeCol,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 154,
		})
		createInstance("UICorner", { Parent = badge, CornerRadius = UDim.new(0, 4) })
		local badgeLbl = createInstance("TextLabel", {
			Parent = badge,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = Color3.new(1, 1, 1),
			TextStrokeTransparency = 1,
			Text = string.upper(label),
			ZIndex = 155,
		})

		local idLbl = createInstance("TextLabel", {
			Parent = entry,
			Size = UDim2.new(1, -340, 1, 0),
			Position = UDim2.new(0, 88, 0, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextColor3 = C.TEXT,
			TextStrokeTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Text = tostring(id),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 154,
		})

		local timeLbl = createInstance("TextLabel", {
			Parent = entry,
			Size = UDim2.new(0, 56, 1, 0),
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -174, 0, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamSemibold,
			TextSize = 10,
			TextColor3 = C.DIM,
			TextStrokeTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			Text = os.date("%H:%M:%S"),
			ZIndex = 154,
		})

		local BTN_W, BTN_H = 50, 26
		local function makeBtn(text, xOff)
			local b = createInstance("TextButton", {
				Parent = entry,
				Size = UDim2.new(0, BTN_W, 0, BTN_H),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, xOff, 0.5, 0),
				BackgroundColor3 = C.BG,
				BackgroundTransparency = 0,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextColor3 = C.SUB,
				TextStrokeTransparency = 1,
				Text = text,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				ZIndex = 155,
			})
			createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(0, 10) })
			return b
		end

		local copyBtn = makeBtn("Copy",  -8)
		local autoBtn = makeBtn("Auto",  -64)
		local runBtn = makeBtn("Run",   -120)

		copyBtn.MouseButton1Click:Connect(function()
			pcall(setclipboard, tostring(id))
			copyBtn.Text = "Copied!"
			copyBtn.TextColor3 = C.ACTION
			task.wait(1.5)
			if copyBtn.Parent then
				copyBtn.Text = "Copy"
				copyBtn.TextColor3 = C.SUB
			end
		end)

		local autoActive = false
		local autoLoop = nil
		local function startAuto()
			if autoActive then return end
			autoActive = true
			autoBtn.Text = "Auto ON"
			autoBtn.TextColor3 = C.ACCENT
			autoBtn.BackgroundColor3 = C.CARD
			autoLoop = task.spawn(function()
				local delay = autoSpeed > 0 and (1 / autoSpeed) or 0.01
				while autoActive and autoBtn.Parent do
					fireFakeSignal(signalType, id)
					task.wait(delay)
				end
			end)
			activeAuto[autoBtn] = {active = true, loop = autoLoop}
		end
		local function stopAuto()
			autoActive = false
			if autoLoop then task.cancel(autoLoop) end
			activeAuto[autoBtn] = nil
			if autoBtn.Parent then
				autoBtn.Text = "Auto"
				autoBtn.TextColor3 = C.SUB
				autoBtn.BackgroundColor3 = C.BG
			end
		end
		autoBtn.MouseButton1Click:Connect(function()
			if autoActive then stopAuto() else startAuto() end
		end)
		autoBtn.MouseEnter:Connect(function()
			if not autoActive then tween(autoBtn, TweenInfo.new(0.12), {TextColor3 = C.TEXT}) end
		end)
		autoBtn.MouseLeave:Connect(function()
			if not autoActive then tween(autoBtn, TweenInfo.new(0.15), {TextColor3 = C.SUB}) end
		end)

		local isSpamming = false
		local spamLoop = nil
		local holdStart = nil
		local holdConn = nil
		local function startSpam()
			if isSpamming then return end
			isSpamming = true
			runBtn.Text = "Spam..."
			runBtn.TextColor3 = Color3.fromRGB(255, 200, 0)
			runBtn.BackgroundColor3 = Color3.fromRGB(40, 30, 8)
			spamLoop = task.spawn(function()
				while isSpamming and runBtn.Parent do
					fireFakeSignal(signalType, id)
					task.wait(0.1)
				end
			end)
			activeSpam[runBtn] = {active = true, loop = spamLoop}
		end
		local function stopSpam()
			isSpamming = false
			if spamLoop then task.cancel(spamLoop) end
			activeSpam[runBtn] = nil
			if runBtn.Parent then
				runBtn.Text = "Run"
				runBtn.TextColor3 = C.SUB
				runBtn.BackgroundColor3 = C.BG
			end
		end
		runBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
				if isSpamming then return end
				holdStart = tick()
				holdConn = task.spawn(function()
					while holdStart and (tick() - holdStart) < 1 do task.wait(0.05) end
					if holdStart and not isSpamming then startSpam() end
				end)
			end
		end)
		runBtn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
				local held = holdStart and (tick() - holdStart) or 0
				holdStart = nil
				if holdConn then task.cancel(holdConn) end
				if isSpamming then
					stopSpam()
				elseif held < 1 then
					fireFakeSignal(signalType, id)
					runBtn.Text = "Sent!"
					runBtn.TextColor3 = C.ACTION
					task.wait(1.5)
					if runBtn.Parent then
						runBtn.Text = "Run"
						runBtn.TextColor3 = C.SUB
					end
				end
			end
		end)
		runBtn.MouseEnter:Connect(function()
			if not isSpamming and runBtn.Text == "Run" then
				tween(runBtn, TweenInfo.new(0.12), {TextColor3 = C.ACTION})
			end
		end)
		runBtn.MouseLeave:Connect(function()
			if not isSpamming and runBtn.Text == "Run" then
				tween(runBtn, TweenInfo.new(0.15), {TextColor3 = C.SUB})
			end
		end)

		entry.AncestryChanged:Connect(function()
			if not entry.Parent then
				if autoActive  then stopAuto() end
				if isSpamming  then stopSpam() end
				for i, e in entries do
					if e == entry then table.remove(entries, i) ; break end
				end
			end
		end)

		eventCount = eventCount + 1
		countLbl.Text = eventCount .. (eventCount == 1 and " event" or " events")
		tween(countDot, TweenInfo.new(0.3), {BackgroundColor3 = C.ACTION})
		table.insert(entries, entry)
	end

	stopAllBtn.MouseButton1Click:Connect(stopAll)

	clearBtn.MouseButton1Click:Connect(function()
		stopAll()
		for _, e in entries do pcall(function() e:Destroy() end) end
		entries = {}
		eventCount = 0
		countLbl.Text = "0 events"
		tween(countDot, TweenInfo.new(0.3), {BackgroundColor3 = C.DIV})
		setEmpty(true)
	end)

	MKT.PromptProductPurchaseFinished:Connect(function(plr, id, bought)
		if suppressCtr == 0 then addLog("Product", id, "Product") end
	end)
	MKT.PromptGamePassPurchaseFinished:Connect(function(plr, id, bought)
		if suppressCtr == 0 then addLog("Gamepass", id, "Gamepass") end
	end)
	MKT.PromptBulkPurchaseFinished:Connect(function(userId, id, bought)
		if suppressCtr == 0 then addLog("Bulk", id, "Bulk") end
	end)
	MKT.PromptPurchaseFinished:Connect(function(userId, id, bought)
		if suppressCtr == 0 then addLog("Purchase", id, "Purchase") end
	end)

	setEmpty(true)
end
