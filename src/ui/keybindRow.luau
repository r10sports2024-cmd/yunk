return function(env, parent, yOffset, label, defaultKey, onChange, clearOnEscape, allowMouse)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local font = env.font
local saveSettings = env.saveSettings
local sfx = env.sfx
local tween = env.tween
local userInputService = env.userInputService
	local KEY_SHORT = {
		RightAlt = "RAlt", LeftAlt = "LAlt", RightControl = "RCtrl", LeftControl = "LCtrl",
		RightShift = "RShift", LeftShift = "LShift", RightSuper = "RWin", LeftSuper = "LWin",
		Return = "Enter", CapsLock = "Caps", ScrollLock = "ScLck", NumLock = "NmLck",
		Insert = "Ins", Delete = "Del", Home = "Home", End = "End",
		PageUp = "PgUp", PageDown = "PgDn", Space = "Space",
		F10 = "F10", F11 = "F11", F12 = "F12",
		MouseButton1 = "LMB", MouseButton2 = "RMB", MouseButton3 = "MMB",
	}
	local function shortName(k) return KEY_SHORT[k] or (k:len() <= 5 and k or k:sub(1,4)..".") end

	local row = createInstance("Frame", { Parent = parent, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, yOffset), Size = UDim2.new(1, 0, 0, 36), ZIndex = 13 })

	local lbl = createInstance("TextLabel", {
		Parent = row,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.new(0.55, -20, 1, 0),
		Font = font,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.TEXT,
		Text = label,
		ZIndex = 14,
	})

	local badge = createInstance("Frame", {
		Parent = row,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.new(0, 52, 0, 24),
		BackgroundColor3 = C.CARD,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 14,
	})
	createInstance("UICorner", { Parent = badge, CornerRadius = UDim.new(0, 10) })

	local badgeStroke = createInstance("UIStroke", { Parent = badge, Color = C.STROKE, Thickness = 1, Transparency = 0.3 })

	local badgeLbl = createInstance("TextLabel", {
		Parent = badge,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		Font = font,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = C.SUB,
		Text = shortName(defaultKey),
		ZIndex = 15,
	})

	local btn = createInstance("TextButton", { Parent = row, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 16 })

	local restBg = badge.BackgroundColor3
	local restStroke = badgeStroke.Color

	local function resetBadge()
		badge.BackgroundColor3 = restBg
		tween(badge,       TweenInfo.new(0.15), {BackgroundColor3 = restBg})
		tween(badgeStroke, TweenInfo.new(0.15), {Color = restStroke, Transparency = 0.3})
		tween(badgeLbl,    TweenInfo.new(0.15), {TextColor3 = C.SUB})
	end

	btn.MouseEnter:Connect(function()
		if _nvL.keybindListening then return end
		sfx.hover()
		restBg = badge.BackgroundColor3
		restStroke = badgeStroke.Color
		local bc = restBg
		tween(badge, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(
			math.min(255, math.round(bc.R*255) + 13),
			math.min(255, math.round(bc.G*255) + 13),
			math.min(255, math.round(bc.B*255) + 13))})
		tween(badgeStroke, TweenInfo.new(0.15), {Color = C.ACCENT, Transparency = 0})
		tween(badgeLbl,    TweenInfo.new(0.15), {TextColor3 = C.TEXT})
	end)
	btn.MouseLeave:Connect(function()
		if _nvL.keybindListening then return end
		resetBadge()
	end)

	local currentKey = defaultKey

	btn.MouseButton1Click:Connect(function()
		if _nvL.keybindListening then return end
		_nvL.keybindListening = true
		badgeLbl.Text = "..."

		local conn
		conn = userInputService.InputBegan:Connect(function(input, gp)
			local kName
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if gp then return end
				kName = input.KeyCode.Name
			elseif allowMouse and (input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.MouseButton2
				or input.UserInputType == Enum.UserInputType.MouseButton3) then
				kName = input.UserInputType.Name
			else
				return
			end
			if kName == "Escape" or kName == "Backspace" then
				_nvL.keybindListening = false
				if clearOnEscape then
					currentKey = "None"
					badgeLbl.Text = "None"
					if onChange then onChange("None") end
				else
					badgeLbl.Text = shortName(currentKey)
				end
				resetBadge()
				conn:Disconnect() ; return
			end
			currentKey = kName
			_nvL.keybindListening = false
			badgeLbl.Text = shortName(kName)
			resetBadge()
			saveSettings()
			if _G._nv_haptic then _G._nv_haptic("success") end
			if onChange then onChange(kName) end
			conn:Disconnect()
		end)
	end)

	return badgeLbl
end
