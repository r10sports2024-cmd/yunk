return function(env)
local createInstance = env.createInstance
local tween = env.tween
local userInputService = env.userInputService
	local TRACK_H = 10
	local THUMB = Vector2.new(30, 18)
	local HELD = Vector2.new(36, 20)
	local HOLD = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	local MOVE = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local JUMP = TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	local WHITE = Color3.new(1, 1, 1)
	_G._nv_glassSliderSize = {track = TRACK_H, thumb = THUMB, held = HELD}
	local tinted, lastTheme = {}, nil
	local function themed()
		local c = _G._nv_themeColor
		return typeof(c) == "Color3" and c:Lerp(WHITE, 0.18) or WHITE
	end
	local function tint(fill, track)
		local c = themed()
		tinted[fill] = track
		fill.BackgroundColor3 = c
		track.BackgroundColor3 = c
	end
	game:GetService("RunService").Heartbeat:Connect(function()
		local now = _G._nv_themeColor
		if now == lastTheme then return end
		lastTheme = now
		local c = themed()
		for fill, track in tinted do
			if fill.Parent then
				fill.BackgroundColor3 = c
				track.BackgroundColor3 = c
			else
				tinted[fill] = nil
			end
		end
	end)
	function _G._nv_glassKnob(knob)
		knob.Size = UDim2.fromOffset(THUMB.X, THUMB.Y)
		knob.BackgroundColor3 = WHITE
		knob.BackgroundTransparency = 0
		local corner = knob:FindFirstChildOfClass("UICorner") or createInstance("UICorner", { Parent = knob })
		corner.CornerRadius = UDim.new(1, 0)
		knob:SetAttribute("NvNoTone", true)
		local rim = createInstance("UIStroke", { Parent = knob, Name = "GlassRim", Color = WHITE, Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		pcall(function()
			createInstance("UIShadow", { Parent = knob, Name = "KnobShadow", Color = Color3.new(0, 0, 0), BlurRadius = UDim.new(0, 8), Offset = UDim2.fromOffset(0, 2), Transparency = 0.62 })
		end)
		return function(on)
			local size = on and HELD or THUMB
			tween(knob, HOLD, {Size = UDim2.fromOffset(size.X, size.Y), BackgroundTransparency = on and 0.72 or 0})
			tween(rim, HOLD, {Transparency = on and 0.3 or 1})
		end
	end
	function _G._nv_glassInset(r, width)
		return r, width / 2 - r * width
	end
	function _G._nv_glassSlider(o)
		local minimum, maximum = o.min or 0, o.max or 100
		local function snap(v)
			v = tonumber(v) or minimum
			if o.round ~= false then v = math.round(v) end
			return math.clamp(v, minimum, maximum)
		end
		local value = snap(o.value)
		local z = o.z or 20
		local width = o.width or UDim.new(1, 0)
		local track = createInstance("Frame", {
			Parent = o.parent,
			Name = "Track",
			AnchorPoint = o.anchor or Vector2.new(0, 0.5),
			Position = o.position or UDim2.fromScale(0, 0.5),
			Size = UDim2.new(width.Scale, width.Offset, 0, TRACK_H),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
			ZIndex = z,
		})
		createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
		local fill = createInstance("Frame", {
			Parent = track,
			Name = "Fill",
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			ZIndex = z + 1,
		})
		createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
		createInstance("UIGradient", {
			Parent = fill,
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.78), NumberSequenceKeypoint.new(1, 0)}),
		})
		tint(fill, track)
		local thumb = createInstance("Frame", {
			Parent = track,
			Name = "Thumb",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			ZIndex = z + 2,
		})
		local setHeld = _G._nv_glassKnob(thumb)
		local hit = createInstance("TextButton", {
			Parent = track,
			Name = "Adjust",
			Text = "",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, THUMB.X, 0, 32),
			ZIndex = z + 3,
		})
		hit:SetAttribute("NoPress", true)
		local held, dragging, pointer = false, false, nil
		local function render(info)
			local r = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
			local hw = held and HELD.X or THUMB.X
			local sc, off = _G._nv_glassInset(r, hw)
			local fillGoal = {Size = UDim2.new(sc, off, 1, 0)}
			local thumbGoal = {Position = UDim2.new(sc, off, 0.5, 0)}
			if info then
				tween(fill, info, fillGoal)
				tween(thumb, info, thumbGoal)
			else
				fill.Size = fillGoal.Size
				thumb.Position = thumbGoal.Position
			end
		end
		local function fromX(x)
			local w, hw = track.AbsoluteSize.X, thumb.AbsoluteSize.X
			if w <= hw then return value end
			local r = math.clamp((x - track.AbsolutePosition.X - hw / 2) / (w - hw), 0, 1)
			return snap(minimum + r * (maximum - minimum))
		end
		local function update(x, info)
			local v = fromX(x)
			if v == value then return end
			value = v
			if (v == minimum or v == maximum) and _G._nv_haptic then _G._nv_haptic("tick") end
			render(info or MOVE)
			if o.onChange then o.onChange(value) end
		end
		local function stop()
			if not dragging then return end
			dragging, pointer, held = false, nil, false
			local cs = _G._nv_csRef
			if cs and cs._nvDragOwner == hit then cs._nvDragOwner = nil end
			setHeld(false)
			render(HOLD)
			tween(track, MOVE, {BackgroundTransparency = 0.88})
			if o.onRelease then o.onRelease(value) end
		end
		hit.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local cs = _G._nv_csRef
			if cs and cs._nvDragOwner and cs._nvDragOwner ~= hit then return end
			dragging, pointer, held = true, input, true
			if cs then cs._nvDragOwner = hit end
			setHeld(true)
			update(input.Position.X, JUMP)
			render(HOLD)
		end)
		hit.MouseEnter:Connect(function() tween(track, MOVE, {BackgroundTransparency = 0.82}) end)
		hit.MouseLeave:Connect(function() if not dragging then tween(track, MOVE, {BackgroundTransparency = 0.88}) end end)
		local conns = {}
		conns[1] = userInputService.InputChanged:Connect(function(input)
			if not dragging then return end
			if input == pointer or (pointer and pointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				update(input.Position.X)
			end
		end)
		conns[2] = userInputService.InputEnded:Connect(function(input)
			if input == pointer or (pointer and pointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then stop() end
		end)
		conns[3] = userInputService.WindowFocusReleased:Connect(stop)
		if typeof(o.parent) == "Instance" and o.parent:IsA("GuiObject") then
			conns[4] = o.parent:GetPropertyChangedSignal("Visible"):Connect(function() if not o.parent.Visible then stop() end end)
		end
		track.Destroying:Connect(function()
			stop()
			for _, c in conns do c:Disconnect() end
		end)
		render(nil)
		return {
			track = track, fill = fill, thumb = thumb, hit = hit,
			set = function(v, animate)
				value = snap(v)
				render(animate and JUMP or nil)
			end,
			get = function() return value end,
			dragging = function() return dragging end,
		}
	end
	local PILL_REST, PILL_HELD = 6, 9
	local GROW = TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	local SHRINK = TweenInfo.new(0.26, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	function _G._nv_appleSlider(o)
		local minimum, maximum = o.min or 0, o.max or 100
		local function snap(v)
			v = tonumber(v) or minimum
			if o.round ~= false then v = math.round(v) end
			return math.clamp(v, minimum, maximum)
		end
		local value = snap(o.value)
		local z = o.z or 20
		local width = o.width or UDim.new(1, 0)
		local track = createInstance("Frame", {
			Parent = o.parent,
			Name = "Track",
			AnchorPoint = o.anchor or Vector2.new(0, 0.5),
			Position = o.position or UDim2.fromScale(0, 0.5),
			Size = UDim2.new(width.Scale, width.Offset, 0, PILL_REST),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			ZIndex = z,
		})
		createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
		local fill = createInstance("Frame", {
			Parent = track,
			Name = "Fill",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0, 1),
			ZIndex = z + 1,
		})
		createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
		tint(fill, track)
		local hit = createInstance("TextButton", {
			Parent = track,
			Name = "Adjust",
			Text = "",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 12, 0, 28),
			ZIndex = z + 3,
		})
		hit:SetAttribute("NoPress", true)
		local dragging, pointer = false, nil
		local function render(info)
			local r = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
			local goal = {Size = UDim2.fromScale(r, 1)}
			if info then tween(fill, info, goal) else fill.Size = goal.Size end
		end
		local function setHeight(h, info)
			tween(track, info, {Size = UDim2.new(width.Scale, width.Offset, 0, h)})
		end
		local function update(x, info)
			local w = track.AbsoluteSize.X
			if w <= 0 then return end
			local v = snap(minimum + math.clamp((x - track.AbsolutePosition.X) / w, 0, 1) * (maximum - minimum))
			if v == value then return end
			value = v
			if (v == minimum or v == maximum) and _G._nv_haptic then _G._nv_haptic("tick") end
			render(info or MOVE)
			if o.onChange then o.onChange(value) end
		end
		local function stop()
			if not dragging then return end
			dragging, pointer = false, nil
			local cs = _G._nv_csRef
			if cs and cs._nvDragOwner == hit then cs._nvDragOwner = nil end
			setHeight(PILL_REST, SHRINK)
			if o.onRelease then o.onRelease(value) end
		end
		hit.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local cs = _G._nv_csRef
			if cs and cs._nvDragOwner and cs._nvDragOwner ~= hit then return end
			dragging, pointer = true, input
			if cs then cs._nvDragOwner = hit end
			setHeight(PILL_HELD, GROW)
			update(input.Position.X, JUMP)
		end)
		local conns = {}
		conns[1] = userInputService.InputChanged:Connect(function(input)
			if not dragging then return end
			if input == pointer or (pointer and pointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
				update(input.Position.X)
			end
		end)
		conns[2] = userInputService.InputEnded:Connect(function(input)
			if input == pointer or (pointer and pointer.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then stop() end
		end)
		conns[3] = userInputService.WindowFocusReleased:Connect(stop)
		if typeof(o.parent) == "Instance" and o.parent:IsA("GuiObject") then
			conns[4] = o.parent:GetPropertyChangedSignal("Visible"):Connect(function() if not o.parent.Visible then stop() end end)
		end
		track.Destroying:Connect(function()
			stop()
			for _, c in conns do c:Disconnect() end
		end)
		render(nil)
		return {
			track = track, fill = fill, hit = hit,
			set = function(v, animate)
				value = snap(v)
				render(animate and JUMP or nil)
			end,
			get = function() return value end,
			dragging = function() return dragging end,
		}
	end
end
