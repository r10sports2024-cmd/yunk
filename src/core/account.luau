return function(env)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local tweenService = env.tweenService
	local ACC_FILE = "Yunk/last_account.txt"
	local _prevAcc = nil
	pcall(function() if isfile and isfile(ACC_FILE) then _prevAcc = readfile(ACC_FILE) end end)
	local _curAcc = tostring(_nvL.lp.UserId)
	pcall(function()
		if makefolder and isfolder and not isfolder("Yunk") then makefolder("Yunk") end
		if writefile then writefile(ACC_FILE, _curAcc) end
	end)
	if _prevAcc ~= _curAcc then
		local _toast = createInstance("Frame", {
			Name = "SignedInToast",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 18, 1, -18),
			Size = UDim2.new(0, 198, 0, 52),
			BackgroundColor3 = C.PANEL,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 60,
			Parent = _nvL.wrap.Parent,
		})
		createInstance("UICorner", { Parent = _toast, CornerRadius = UDim.new(0, 16) })



		local _tScale = createInstance("UIScale", { Parent = _toast, Scale = 0.86 })

		local _tStroke = createInstance("UIStroke", { Parent = _toast, Color = C.STROKE, Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })

		local _av = createInstance("ImageLabel", { Parent = _toast, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = UDim2.new(0, 34, 0, 34), BackgroundColor3 = C.CARD })
		_G._nv_setThumb(_av, _nvL.lp.UserId, "AvatarHeadShot", 150)
		_av.ImageTransparency = 1
		_av.ScaleType = Enum.ScaleType.Fit
		_av.ZIndex = 61
		createInstance("UICorner", { Parent = _av, CornerRadius = UDim.new(1, 0) })
		do
			local _avs = createInstance("UIStroke", { Parent = _av, Color = C.STROKE, Thickness = 1, Transparency = 0.5 })
		end

		local _lbl1 = createInstance("TextLabel", {
			Parent = _toast,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 52, 0, 10),
			Size = UDim2.new(1, -60, 0, 14),
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = C.DIM,
			Text = "Signed in as",
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 61,
		})

		local _lbl2 = createInstance("TextLabel", {
			Parent = _toast,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 52, 0, 25),
			Size = UDim2.new(1, -60, 0, 18),
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextColor3 = C.TEXT,
			Text = _nvL.lp.Name,
			TextTransparency = 1,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 61,
		})

		task.spawn(function()
			local IN = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			local FADE = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tweenService:Create(_tScale, IN, {Scale = 1}):Play()
			local _op = (_G._nv_getUiOpacity and _G._nv_getUiOpacity("main")) or (_nvL.uiOpSaved and _nvL.uiOpSaved.main) or 1
			tweenService:Create(_toast, FADE, {BackgroundTransparency = 1 - _op}):Play()
			tweenService:Create(_tStroke, FADE, {Transparency = 0.4}):Play()
			tweenService:Create(_av, FADE, {ImageTransparency = 0}):Play()
			tweenService:Create(_lbl1, FADE, {TextTransparency = 0}):Play()
			tweenService:Create(_lbl2, FADE, {TextTransparency = 0}):Play()

			task.wait(4.5)
			if not (_toast and _toast.Parent) then return end

			tweenService:Create(_tScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {Scale = 1.05}):Play()
			tweenService:Create(_lbl1, TweenInfo.new(0.12), {TextTransparency = 1}):Play()
			tweenService:Create(_lbl2, TweenInfo.new(0.12), {TextTransparency = 1}):Play()
			task.wait(0.1)

			local BLINK = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			tweenService:Create(_toast, BLINK, {Size = UDim2.new(0, 198, 0, 0), BackgroundTransparency = 1}):Play()
			tweenService:Create(_tStroke, BLINK, {Transparency = 1}):Play()
			tweenService:Create(_av, TweenInfo.new(0.14), {ImageTransparency = 1}):Play()
			task.wait(0.26)
			pcall(function() _toast:Destroy() end)
		end)
	end
end
