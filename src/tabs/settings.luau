return function(env, panel)
local C = env.C
local _isMobile = env._isMobile
local _nvL = env._nvL
local _nv_env = env._nv_env
local _nv_safety = env._nv_safety
local createInstance = env.createInstance
local font = env.font
local hookWebhooks = env.hookWebhooks
local makeCard = env.makeCard
local makeKeybind = env.makeKeybind
local makeToggle = env.makeToggle
local saveSettings = env.saveSettings
local spamGuard = env.spamGuard
local startSpatialShield = env.startSpatialShield
local stopSpatialShield = env.stopSpatialShield
local tween = env.tween
	_G._nv_pageHeader(panel,"Settings","Make Yunk feel like yours")
	panel:SetAttribute("ContentRevision","Settings workspace 2")
	local scroll = _nvL.makeScroll(panel, 78, 0)
	scroll.Name="SettingsScroll";scroll.Position=UDim2.fromOffset(132,78)
	scroll.Size = UDim2.new(1,-132,1,-78)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.None

	local generalY = 14
	local navHideToggle = not _isMobile
	local generalH = navHideToggle and 360 or 324
	local generalCard = makeCard(scroll, generalY, generalH)
	generalCard.ClipsDescendants = false

	buildSettingsPrefixRow(generalCard)

	makeToggle(generalCard, 36, "Notifications", _nvL.notifEnabled, function(v)
		_nvL.notifEnabled = v
		saveSettings()
	end)

	makeToggle(generalCard, 72, "Welcome Message", _nvL.welcomeEnabled, function(v)
		_nvL.welcomeEnabled = v
		saveSettings()
	end)

	makeToggle(generalCard, 108, "Auto-Exec on Teleport", _nvL.autoExecEnabled, function(v)
		_nvL.autoExecEnabled = v
		saveSettings()
	end)

	makeToggle(generalCard, 144, "Unlock FPS", _nvL.unlockFpsEnabled, function(v)
		if _G._nv_applyUnlockFps then
			pcall(_G._nv_applyUnlockFps, v)
		else
			_nvL.unlockFpsEnabled = v and true or false
		end
		saveSettings()
	end)

	makeToggle(generalCard, 180, "Cap FPS in Background", _nvL.bgFpsCapEnabled, function(v)
		if _G._nv_applyBgFpsCap then
			pcall(_G._nv_applyBgFpsCap, v)
		else
			_nvL.bgFpsCapEnabled = v and true or false
		end
		saveSettings()
	end)

	if navHideToggle then
		makeToggle(generalCard, 252, "Auto-collapse contents", _nvL.autoHideNavbar, function(v)
			_nvL.autoHideNavbar = v and true or false
			if type(_G._nv_applyAutoHideNavbar) == "function" then
				pcall(_G._nv_applyAutoHideNavbar, _nvL.autoHideNavbar)
			end
			saveSettings()
		end)
	end

	buildSettingsSoundThemeRows(generalCard, navHideToggle and 36 or 0)

	local kbLabelY = generalY + generalH + 14
	local kbLabel = createInstance("TextLabel", {
		Parent = scroll,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, kbLabelY),
		Size = UDim2.new(1, -40, 0, 18),
		Font = font,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.SUB,
		Text = "KEYBINDS",
		ZIndex = 12,
	})

	local kbCardY = kbLabelY + 26
	local kbCard = makeCard(scroll, kbCardY, 72)
	makeKeybind(kbCard, 0,  "Toggle Interface",   _nvL.sidebarKeybind, function(kName)
		_nvL.sidebarKeybind = kName
		saveSettings()
	end)
	makeKeybind(kbCard, 36, "Command Bar",        _nvL.cmdBarKeybind, function(kName)
		_nvL.cmdBarKeybind = kName
		saveSettings()
	end)

	local kbHintY = kbCardY + 78
	local kbHint = createInstance("TextLabel", {
		Parent = scroll,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, kbHintY),
		Size = UDim2.new(1, -40, 0, 16),
		Font = font,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(70, 70, 85),
		Text = "Click the badge, then press any key.  Esc = cancel.",
		ZIndex = 12,
	})

	local spooferLabelY = kbHintY + 22
	local spooferLabel = createInstance("TextLabel", {
		Parent = scroll,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, spooferLabelY),
		Size = UDim2.new(1, -40, 0, 16),
		Font = font,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.SUB,
		Text = "SPOOFER",
		ZIndex = 12,
	})

	local spooferCardY = spooferLabelY + 26
	local spooferCard = makeCard(scroll, spooferCardY, 108)

	local function makeSpooferInputRow(yOff, labelText, placeholder, initialVal, onApply)
		local row = createInstance("Frame", { Parent = spooferCard, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, yOff), Size = UDim2.new(1, 0, 0, 36), ZIndex = 13 })

		local lbl = createInstance("TextLabel", {
			Parent = row,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.new(0.4, -20, 1, 0),
			Font = font,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = C.TEXT,
			Text = labelText,
			ZIndex = 14,
		})

		local inputBg = createInstance("Frame", {
			Parent = row,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.new(0, 140, 0, 24),
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 14,
			ClipsDescendants = true,
		})
		createInstance("UICorner", { Parent = inputBg, CornerRadius = UDim.new(0, 10) })

		local inputStroke = createInstance("UIStroke", { Parent = inputBg, Color = C.STROKE, Thickness = 1, Transparency = 0.3 })

		local box = createInstance("TextBox", {
			Parent = inputBg,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -8, 1, 0),
			Position = UDim2.new(0, 4, 0, 0),
			Font = font,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = C.SUB,
			PlaceholderColor3 = C.DIM,
			PlaceholderText = placeholder,
			Text = initialVal or "",
			ClearTextOnFocus = false,
			MultiLine = false,
			ZIndex = 15,
		})

		local MAX_SPOOF_LEN = 20
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local t = box.Text
			local n = utf8.len(t)
			if n then
				if n > MAX_SPOOF_LEN then
					local cut = utf8.offset(t, MAX_SPOOF_LEN + 1)
					box.Text = cut and string.sub(t, 1, cut - 1) or t
				end
			elseif #t > MAX_SPOOF_LEN then
				box.Text = string.sub(t, 1, MAX_SPOOF_LEN)
			end
		end)

		box.Focused:Connect(function()
			tween(inputStroke, TweenInfo.new(0.15), {Color = C.ACCENT, Transparency = 0})
			tween(box,         TweenInfo.new(0.15), {TextColor3 = C.TEXT})
		end)
		box.FocusLost:Connect(function()
			tween(inputStroke, TweenInfo.new(0.15), {Color = C.STROKE, Transparency = 0.3})
			tween(box,         TweenInfo.new(0.15), {TextColor3 = C.SUB})
			local val = box.Text:match("^%s*(.-)%s*$")
			onApply(val)
		end)

	end

	makeSpooferInputRow(0, "Display", "display name...", _nvL.spoofFakeDisplay, function(val)
		_nvL.spoofFakeDisplay = val
		_G._nv_spoof_display = val
		_nvL.spoofEnabled = (val ~= "") or _nvL.spoofVerified
		saveSettings()
		if _G._nv_disableSpoof then _G._nv_disableSpoof() end
		if (_nvL.spoofEnabled or _nvL.spoofVerified) and _G._nv_enableSpoof then _G._nv_enableSpoof() end
	end)

	makeSpooferInputRow(36, "User", "username...", _nvL.spoofFakeName, function(val)
		_nvL.spoofFakeName = val
		_G._nv_spoof_name = val
		_nvL.spoofEnabled = (val ~= "") or _nvL.spoofVerified
		saveSettings()
		if _G._nv_disableSpoof then _G._nv_disableSpoof() end
		if (_nvL.spoofEnabled or _nvL.spoofVerified) and _G._nv_enableSpoof then _G._nv_enableSpoof() end
	end)

	do
		local _verifiedInitDone = false
		local _vDiv = makeToggle(spooferCard, 72, "Verified", _nvL.spoofVerified, function(v)
			_nvL.spoofVerified = v
			_G._nv_spoof_verified = v
			saveSettings()
			if not _verifiedInitDone then _verifiedInitDone = true ; return end
			if _G._nv_disableSpoof then _G._nv_disableSpoof() end
			if (_nvL.spoofEnabled or _nvL.spoofVerified) and _G._nv_enableSpoof then _G._nv_enableSpoof() end
		end)
		_verifiedInitDone = true
		if _vDiv then _vDiv.Visible = false end
	end

	local ntagsLabelY = spooferCardY + 108 + 18
	local ntagsLabel = createInstance("TextLabel", {
		Parent = scroll,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, ntagsLabelY),
		Size = UDim2.new(1, -40, 0, 16),
		Font = font,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.SUB,
		Text = "NAMETAGS",
		ZIndex = 12,
	})

	local ntagsCardY = ntagsLabelY + 26
	local ntagsCard = makeCard(scroll, ntagsCardY, 36)

	makeToggle(ntagsCard, 0, "Hide Nametags", _nvL.hideNametags, function(v)
		_nvL.hideNametags = v
		pcall(function()
			_nv_env().tag_show = v and "false" or "true"
		end)
		saveSettings()
	end, false)

	local settingsBottomY, importsCard = buildSettingsAkWallpaperSections(scroll, ntagsCardY + 36 + 18)

	local chatSafetyLabelY = settingsBottomY + 14
	local chatSafetyLabel = createInstance("TextLabel", {
		Parent = scroll,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, chatSafetyLabelY),
		Size = UDim2.new(1, -40, 0, 16),
		Font = font,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.SUB,
		Text = "CHAT SAFETY",
		ZIndex = 12,
	})

	local chatSafetyCardY = chatSafetyLabelY + 26
	local chatSafetyCard = makeCard(scroll, chatSafetyCardY, 108)

	makeToggle(chatSafetyCard, 0, "Anti-Spam Bot", _nv_safety.antiSpam, function(v)
		_nv_safety.antiSpam = v
		if v then task.spawn(function() spamGuard:scrub() end) end
		saveSettings()
	end)
	makeToggle(chatSafetyCard, 36, "Spam Notifications", _nv_safety.spamNotifs, function(v)
		_nv_safety.spamNotifs = v
		saveSettings()
	end)
	makeToggle(chatSafetyCard, 72, "Spatial Shield", _nv_safety.spatialShield, function(v)
		_nv_safety.spatialShield = v
		if v then startSpatialShield() else stopSpatialShield() end
		saveSettings()
	end, false)

	local loggingLabelY = chatSafetyCardY + 108 + 14
	local loggingLabel = createInstance("TextLabel", {
		Parent = scroll,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, loggingLabelY),
		Size = UDim2.new(1, -40, 0, 16),
		Font = font,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.SUB,
		Text = "WEBHOOK LOGGING",
		ZIndex = 12,
	})

	local loggingCardY = loggingLabelY + 26
	local loggingCard = makeCard(scroll, loggingCardY, 144)

	local function makeWebhookInput(parent, yOff, labelText, initialVal, onApply, showDiv)
		local row = createInstance("Frame", { Parent = parent, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, yOff), Size = UDim2.new(1, 0, 0, 36), ZIndex = 13 })

		local lbl = createInstance("TextLabel", {
			Parent = row,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
			Size = UDim2.new(0.35, 0, 1, 0),
			Font = font,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = C.TEXT,
			Text = labelText,
			ZIndex = 14,
		})

		local inputBg = createInstance("Frame", {
			Parent = row,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.new(0.62, 0, 0, 24),
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 14,
			ClipsDescendants = true,
		})
		createInstance("UICorner", { Parent = inputBg, CornerRadius = UDim.new(0, 10) })

		local inputStroke = createInstance("UIStroke", { Parent = inputBg, Color = C.STROKE, Thickness = 1, Transparency = 0.3 })

		local box = createInstance("TextBox", {
			Parent = inputBg,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -8, 1, 0),
			Position = UDim2.new(0, 4, 0, 0),
			Font = font,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = C.SUB,
			PlaceholderColor3 = C.DIM,
			PlaceholderText = "https://discord.com/api/webhooks/...",
			Text = initialVal or "",
			ClearTextOnFocus = false,
			MultiLine = false,
			ZIndex = 15,
		})

		box.Focused:Connect(function()
			tween(inputStroke, TweenInfo.new(0.15), {Color = C.ACCENT, Transparency = 0})
			tween(box,         TweenInfo.new(0.15), {TextColor3 = C.TEXT})
		end)
		box.FocusLost:Connect(function()
			tween(inputStroke, TweenInfo.new(0.15), {Color = C.STROKE, Transparency = 0.3})
			tween(box,         TweenInfo.new(0.15), {TextColor3 = C.SUB})
			onApply(box.Text:match("^%s*(.-)%s*$"))
		end)

		local div = createInstance("Frame", {
			Parent = parent,
			BackgroundColor3 = C.STROKE,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 14, 0, yOff + 36),
			Size = UDim2.new(1, -28, 0, 1),
			Visible = false,
			BackgroundTransparency = 0,
			ZIndex = 12,
		})
	end

	makeToggle(loggingCard, 0, "Log Chat Messages", _nv_safety.webhookChat, function(v)
		_nv_safety.webhookChat = v
		hookWebhooks()
		saveSettings()
	end)
	makeWebhookInput(loggingCard, 36, "Chat URL", _nv_safety.webhookChatUrl, function(val)
		_nv_safety.webhookChatUrl = val
		hookWebhooks()
		saveSettings()
	end)
	makeToggle(loggingCard, 72, "Log Player Join/Leave", _nv_safety.webhookJoin, function(v)
		_nv_safety.webhookJoin = v
		hookWebhooks()
		saveSettings()
	end)
	makeWebhookInput(loggingCard, 108, "Join URL", _nv_safety.webhookJoinUrl, function(val)
		_nv_safety.webhookJoinUrl = val
		hookWebhooks()
		saveSettings()
	end, false)

	local categories = {"General", "Style", "Privacy", "Tools"}
	local pages, buttons, pageHeights, savedPositions = {}, {}, {}, {}
	local currentCategory
	for _, name in categories do
		local page = createInstance("Frame", { Parent = scroll, Name = "Settings_" .. name, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 12, Visible = false })
		pages[name] = page
		pageHeights[name] = 8
	end
	local function polishCard(card)
		card.BackgroundColor3 = Color3.new(1,1,1)
		card.BackgroundTransparency = .94
		card.BorderSizePixel = 0
		local corner = card:FindFirstChildOfClass("UICorner")
		if corner then corner.CornerRadius = UDim.new(0, 12) end
		local stroke = card:FindFirstChildOfClass("UIStroke")
		if stroke then stroke.Enabled = false end
		for _, item in card:GetDescendants() do
			if item:IsA("TextLabel") or item:IsA("TextBox") then
				item.TextStrokeTransparency = 1
				item.TextTruncate = item:IsA("TextBox") and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
				if item.TextSize < 12 then item.TextSize = 12 end
			end
		end
	end
	local function group(category, title, card)
		local y = pageHeights[category]
		local heading = createInstance("TextLabel", {
			Parent = pages[category],
			Name = "Section_" .. title,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(16, y),
			Size = UDim2.new(1, -32, 0, 24),
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = C.TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextStrokeTransparency = 1,
			Text = title,
			ZIndex = 14,
		})
		card.Parent = pages[category]
		card.Position = UDim2.fromOffset(2, y + 30)
		card.Size = UDim2.new(1, -4, 0, card.Size.Y.Offset)
		polishCard(card)
  for _,row in card:GetChildren() do
   if row:IsA("Frame") then
    for _,child in row:GetChildren() do
     if child:IsA("TextLabel") and child.Size.X.Scale==.6 then
      child.Size=UDim2.new(1,-94,1,0)child.TextWrapped=true;child.TextTruncate=Enum.TextTruncate.None
     end
    end
   end
  end
		pageHeights[category] = y + 30 + card.Size.Y.Offset + 16
	end
	local rowsByY = {}
	for _, item in generalCard:GetChildren() do
		if item:IsA("Frame") and item.Size.Y.Offset == 36 then rowsByY[item.Position.Y.Offset] = item end
	end
	local function regroup(category, title, offsets)
		local card = makeCard(scroll, 0, #offsets * 40 + 8)
		for i, offset in offsets do
			local row = rowsByY[offset]
			if row then
				row.Parent = card
				row.Position = UDim2.fromOffset(0, 4 + (i-1)*40)
			end
		end
		group(category, title, card)
	end
	regroup("General", "Interface", navHideToggle and {0, 36, 72, 252} or {0, 36, 72})
	regroup("General", "Session", {108, 216})
	regroup("General", "Performance", {144, 180})
	group("General", "Keyboard shortcuts", kbCard)
	kbHint.Parent = pages.General
	kbHint.Position = UDim2.fromOffset(18, pageHeights.General - 8)
	kbHint.Size = UDim2.new(1, -36, 0, 34)
	kbHint.TextSize = 12
	kbHint.TextColor3 = C.SUB
	kbHint.TextWrapped = true
	kbHint.Text = "Select a key badge, then press a key. Escape cancels."
	pageHeights.General = pageHeights.General + 30
	local soundY = navHideToggle and 288 or 252
	regroup("Style", "Theme", {soundY + 36})
	group("Style", "Local identity", spooferCard)
	group("Style", "Nametags", ntagsCard)
	group("Privacy", "Chat protection", chatSafetyCard)
	group("Privacy", "Webhook logging", loggingCard)
	group("Tools", "Import animations", importsCard)
	generalCard:Destroy()
	for _, item in scroll:GetChildren() do
		if item:IsA("TextLabel") then item:Destroy() end
	end
	for name, page in pages do
		pageHeights[name] = pageHeights[name] + 8
		page.Size = UDim2.new(1, 0, 0, pageHeights[name])
	end
	local categoryBar = createInstance("Frame", {
		Parent = panel,
		Name = "SettingsCategories",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(2,78),
		Size = UDim2.new(0,120,1,-80),
		ZIndex = 15,
		BackgroundColor3 = Color3.new(1,1,1),
		BackgroundTransparency = .955,
	})
	createInstance("UICorner", { Parent = categoryBar, CornerRadius = UDim.new(0,14) })
	local barStroke = createInstance("UIStroke", { Parent = categoryBar, Color = Color3.new(1,1,1), Transparency = .93, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local glide = createInstance("Frame", { Parent = categoryBar, Name = "Glide", BackgroundColor3 = Color3.new(1,1,1), BackgroundTransparency = .9, BorderSizePixel = 0, ZIndex = 16 })
	createInstance("UICorner", { Parent = glide, CornerRadius = UDim.new(0,9) })
	local glyphs={General="settings",Style="brush",Privacy="shield",Tools="wrench"}
	local labels={}
	local settle=TweenInfo.new(.34,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	local spring=TweenInfo.new(.42,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
	local function selectCategory(name)
		if currentCategory==name then return end
		local first=currentCategory==nil
		if currentCategory then savedPositions[currentCategory]=scroll.CanvasPosition end
		currentCategory=name
		for key,page in pages do
			local selected=key==name
			page.Visible=selected
			local parts=labels[key]
			tween(parts.title,settle,{TextTransparency=selected and 0 or .4})
			if parts.icon then tween(parts.icon,settle,{ImageTransparency=selected and 0 or .5})end
			if selected then
				if first then glide.Position=buttons[key].Position;glide.Size=buttons[key].Size
				else tween(glide,spring,{Position=buttons[key].Position,Size=buttons[key].Size})end
			end
		end
		scroll.CanvasSize=UDim2.fromOffset(0,pageHeights[name])
		scroll.CanvasPosition=savedPositions[name] or Vector2.zero
		if not first and _G._nv_cascade then pcall(_G._nv_cascade,pages[name],{step=.04,rise=8})end
	end
	for i,name in categories do
		local button = createInstance("TextButton", {
			Parent = categoryBar,
			Name = name,
			Position = UDim2.fromOffset(6,6+(i-1)*36),
			Size = UDim2.new(1,-12,0,32),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 17,
		})
		local img=_G._nv_fluentIcon and _G._nv_fluentIcon(glyphs[name]or"")or""
		local icon
		if img~="" then
			icon = createInstance("ImageLabel", {
				Parent = button,
				BackgroundTransparency = 1,
				ImageColor3 = Color3.new(1,1,1),
				AnchorPoint = Vector2.new(0,.5),
				Position = UDim2.new(0,10,.5,0),
				Size = UDim2.fromOffset(15,15),
				ZIndex = 18,
			})
			_G._nv_setIcon(icon, img)
		end
		local title = createInstance("TextLabel", {
			Parent = button,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(icon and 33 or 10,0),
			Size = UDim2.new(1,-(icon and 38 or 16),1,0),
			Text = name,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = C.TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 18,
		})
		buttons[name]=button;labels[name]={title=title,icon=icon}
		if _G._nv_pressable then _G._nv_pressable(button,.95)end
		button.MouseEnter:Connect(function()if currentCategory~=name then tween(title,settle,{TextTransparency=.15})end end)
		button.MouseLeave:Connect(function()if currentCategory~=name then tween(title,settle,{TextTransparency=.4})end end)
		button.Activated:Connect(function()selectCategory(name)end)
	end
	selectCategory("General")
end
