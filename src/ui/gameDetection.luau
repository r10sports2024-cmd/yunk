return function(env)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local screen = env.screen
local sfx = env.sfx
local tween = env.tween
_G._nvGameScriptPromptTable = _G._nvGameScriptPromptTable or {}
_G._nvGameScriptPromptTable[2809202155] = {
	title = "Yunk",
	text = "Game-specific script found, execute?",
	yes = "Yes",
	url = "https://vanta.my/premium",
}
_G._nvGameScriptPromptTable[891852901] = {
	title = "Yunk",
	text = "Game-specific script found, no externals allowed. Execute?",
	yes = "Yes",
	url = "https://api.xnexus.cc/request/12d2fd60e7a67b48ece6f8fce7167a1d",
}
local function _nv_showGameDetection(entry, onRun)
	if _G._nv_gameDetectShown then return end
	_G._nv_gameDetectShown = true

	local gameName = entry.name
	if not gameName or gameName == "" or gameName == "Yunk" then
		pcall(function()
			local info = _nvL.marketplaceService:GetProductInfo(game.PlaceId)
			if info and info.Name and info.Name ~= "" then gameName = info.Name end
		end)
	end
	gameName = gameName or "Unknown Experience"
	local subtitleText = entry.description or "Yunk found a script for this experience. Run it?"
	local thumbId = "rbxthumb://type=Asset&id=" .. tostring(game.PlaceId) .. "&w=420&h=420"

	local CARD_W   = 470
	local CARD_H   = 150
	local PILL_W   = 330
	local PILL_H   = 46

	local prompt = createInstance("Frame", {
		Parent = screen,
		Name = "GameDetection",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 120),
		Size = UDim2.new(0, PILL_W, 0, 0),
		BackgroundColor3 = C.CARD,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 250,
	})
	local pCorner = createInstance("UICorner", { Parent = prompt, CornerRadius = UDim.new(0, 9) })


	local stroke = createInstance("UIStroke", {
		Parent = prompt,
		Color = C.STROKE,
		Thickness = 1,
		Transparency = 1,
	})

	local shadow = createInstance("ImageLabel", {
		Parent = prompt,
		Name = "Shadow",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, -18, 0, -18),
		Size = UDim2.new(1, 36, 1, 36),
		Image = "rbxassetid://3523728077",
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(50, 50, 50, 50),
		ZIndex = 249,
	})

	local thumb = createInstance("ImageLabel", {
		Parent = prompt,
		Name = "Thumbnail",
		BackgroundColor3 = Color3.fromRGB(20, 20, 24),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 18, 0.5, 0),
		Size = UDim2.new(0, 28, 0, 28),
		Image = thumbId,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 252,
	})
	local thumbCorner = createInstance("UICorner", { Parent = thumb, CornerRadius = UDim.new(0, 6) })
	local thumbStroke = createInstance("UIStroke", {
		Parent = thumb,
		Color = Color3.fromRGB(255, 255, 255),
		Thickness = 1,
		Transparency = 1,
	})

	local TITLE_X = 156
	local title = createInstance("TextLabel", {
		Parent = prompt,
		Name = "ScriptTitle",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 56, 0.5, 0),
		Size = UDim2.new(0, CARD_W - TITLE_X - 24, 0, 22),
		Font = Enum.Font.GothamBold,
		TextSize = 17,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextColor3 = C.TEXT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = gameName,
		TextTransparency = 1,
		ZIndex = 252,
	})

	local subtitle = createInstance("TextLabel", {
		Parent = prompt,
		Name = "ScriptSubtitle",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, TITLE_X, 0.56, 0),
		Size = UDim2.new(0, CARD_W - TITLE_X - 24, 0, 40),
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		TextColor3 = C.DIM,
		Text = subtitleText,
		TextTransparency = 1,
		ZIndex = 252,
	})

	local runBtn = createInstance("TextButton", {
		Parent = prompt,
		Name = "Run",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, TITLE_X, 1, -18),
		Size = UDim2.new(0, 122, 0, 32),
		BackgroundColor3 = C.ACCENT,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Text = "Run Script",
		TextColor3 = C.TEXT,
		TextTransparency = 1,
		ZIndex = 253,
	})
	createInstance("UICorner", { Parent = runBtn, CornerRadius = UDim.new(0, 9) })

	local closeBtn = createInstance("TextButton", {
		Parent = prompt,
		Name = "Close",
		Text = "",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 12),
		Size = UDim2.new(0, 22, 0, 22),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 253,
	})

	local closeIcon = createInstance("ImageLabel", {
		Parent = closeBtn,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 13, 0, 13),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Icon = "dismiss",
		ImageColor3 = Color3.new(1, 1, 1),
		ImageTransparency = 1,
		ZIndex = 254,
	})

	local closed = false
	local acted = false

	local function closeDetection()
		if closed then return end
		closed = true
		tween(subtitle,    TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1})
		tween(runBtn,      TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1, BackgroundTransparency = 1})
		tween(closeIcon,   TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 1})
		tween(thumb,       TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 1})
		tween(thumbStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1})
		tween(title,       TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1})
		tween(stroke,      TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1})
		tween(shadow,      TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 1})
		task.wait(0.05)
		tween(prompt,   TweenInfo.new(0.4, Enum.EasingStyle.Quint), {Size = UDim2.new(0, CARD_W - 90, 0, 0), BackgroundTransparency = 1})
		tween(pCorner,  TweenInfo.new(0.2, Enum.EasingStyle.Exponential), {CornerRadius = UDim.new(0, 5)})
		task.wait(0.42)
		if prompt and prompt.Parent then prompt:Destroy() end
	end

	closeBtn.MouseEnter:Connect(function() if not closed then tween(closeIcon, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 0}) end end)
	closeBtn.MouseLeave:Connect(function() if not closed then tween(closeIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {ImageTransparency = 0.45}) end end)
	closeBtn.MouseButton1Click:Connect(function()
		if acted or closed then return end
		acted = true
		closeDetection()
	end)

	runBtn.MouseEnter:Connect(function() if not closed and not acted then tween(runBtn, TweenInfo.new(0.15), {BackgroundTransparency = 0.32}) end end)
	runBtn.MouseLeave:Connect(function() if not closed and not acted then tween(runBtn, TweenInfo.new(0.15), {BackgroundTransparency = 0.5}) end end)
	runBtn.MouseButton1Click:Connect(function()
		if acted or closed then return end
		acted = true
		runBtn.AutoButtonColor = false
		runBtn.Text = "Loading..."
		closeBtn.Active = false
		_nvL.notify("Game Detection", "Running script for " .. gameName .. "...", 4)
		task.spawn(function()
			local ok, err = pcall(onRun)
			if ok then
				runBtn.Text = "Loaded"
				tween(runBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(46, 160, 67), BackgroundTransparency = 0.15})
			else
				runBtn.Text = "Failed"
				tween(runBtn, TweenInfo.new(0.2), {BackgroundColor3 = C.DANGER, BackgroundTransparency = 0.15})
				_nvL.notify("Game Detection", "Failed to run script: " .. tostring(err), 8)
			end
			task.wait(0.9)
			closeDetection()
		end)
	end)

	task.spawn(function()
		sfx.notify()
		tween(prompt,  TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0})
		tween(thumb,   TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 0})
		tween(stroke,  TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 0.4})
		tween(title,   TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0})
		tween(shadow,  TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 0.82})
		tween(prompt,  TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Size = UDim2.new(0, PILL_W, 0, PILL_H)})
		tween(prompt,  TweenInfo.new(1.0, Enum.EasingStyle.Exponential), {Position = UDim2.new(0.5, 0, 0, 150)})

		task.wait(1)
		if closed then return end

		tween(prompt,      TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Size = UDim2.new(0, CARD_W, 0, CARD_H)})
		tween(prompt,      TweenInfo.new(1.0, Enum.EasingStyle.Exponential), {Position = UDim2.new(0.5, 0, 0, 200)})
		tween(pCorner,     TweenInfo.new(1.0, Enum.EasingStyle.Exponential), {CornerRadius = UDim.new(0, 13)})
		tween(thumb,       TweenInfo.new(1.0, Enum.EasingStyle.Exponential), {Size = UDim2.new(0, 126, 0, 126)})
		tween(thumbCorner, TweenInfo.new(1.0, Enum.EasingStyle.Exponential), {CornerRadius = UDim.new(0, 12)})
		tween(thumbStroke, TweenInfo.new(0.8, Enum.EasingStyle.Quint), {Transparency = 0.78})
		tween(title,       TweenInfo.new(1.0, Enum.EasingStyle.Exponential), {Position = UDim2.new(0, TITLE_X, 0.34, 0)})

		task.wait(0.3)
		if closed then return end
		tween(subtitle, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.15})
		tween(runBtn,   TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.5, TextTransparency = 0})

		task.wait(0.2)
		if closed then return end
		tween(closeIcon, TweenInfo.new(0.7, Enum.EasingStyle.Exponential), {ImageTransparency = 0.45})
	end)
end

_G._nvAfterBoot(1.6, function()
	if not _nvL.notifEnabled then return end
	if not _G._nvGameScriptPromptTable then return end
	local entry = _G._nvGameScriptPromptTable[game.PlaceId]
	if not entry then return end
	_nv_showGameDetection(entry, function()
		local src = game:HttpGet(entry.url)
		local fn = loadstring(src)
		if type(fn) ~= "function" then error("Invalid script") end
		task.defer(fn)
	end)
end)
end
