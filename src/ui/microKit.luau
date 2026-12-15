return function(env)
local C = env.C
local createInstance = env.createInstance
local tween = env.tween
	local M = {}
	local runService = game:GetService("RunService")
	local userInput = game:GetService("UserInputService")
	local guiService = game:GetService("GuiService")
	local MOUSE, TOUCH, MOVE = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement
	local QUINT = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local SETTLE = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local FADE = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local HIDDEN, SOLID = NumberSequence.new(1), NumberSequence.new(0)
	M.SWEEP = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.14, 0.28),
		NumberSequenceKeypoint.new(0.32, 0.86),
		NumberSequenceKeypoint.new(1, 0.86),
	})

	local steps, queued, running, conn = {}, {}, false, nil
	local function drive(fn)
		if steps[fn] or queued[fn] then return end
		if running then queued[fn] = true else steps[fn] = true end
		if conn then return end
		conn = runService.RenderStepped:Connect(function(dt)
			dt = math.min(dt, 1 / 20)
			running = true
			for f in steps do
				local ok, keep = pcall(f, dt)
				if not ok or keep == false then steps[f] = nil end
			end
			running = false
			for f in queued do steps[f] = true end
			table.clear(queued)
			if next(steps) == nil then
				conn:Disconnect()
				conn = nil
			end
		end)
	end
	M.drive = drive

	function M.reduced()
		local on = false
		pcall(function() on = game:GetService("GuiService").ReducedMotionEnabled == true end)
		if not on then pcall(function() on = UserSettings():GetService("UserGameSettings").ReducedMotion == true end) end
		return on
	end

	local function spring(s, goal, k, c, m, dt)
		local h = dt / 4
		for _ = 1, 4 do
			s.v += (-k * (s.x - goal) - c * s.v) / m * h
			s.x += s.v * h
		end
		return s.x
	end
	M.spring = spring

	local function outCubic(t)
		t = math.clamp(t, 0, 1)
		return 1 - (1 - t) ^ 3
	end
	local function outQuint(t)
		t = math.clamp(t, 0, 1)
		return 1 - (1 - t) ^ 5
	end
	local function smooth(t)
		t = math.clamp(t, 0, 1)
		return t * t * (3 - 2 * t)
	end

	local rests = setmetatable({}, {__mode = "k"})
	local function crossfade(label, text)
		if not (label and label.Parent) or label.Text == text then return end
		if rests[label] == nil then rests[label] = label.TextTransparency end
		local rest = rests[label]
		tween(label, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextTransparency = 1})
		task.delay(0.1, function()
			if not label.Parent then return end
			label.Text = text
			tween(label, SETTLE, {TextTransparency = rest})
		end)
	end
	M.crossfade = crossfade

	local function edgeOf(p)
		if p <= 0.0005 then return HIDDEN end
		if p >= 0.998 then return SOLID end
		return NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(p, 0),
			NumberSequenceKeypoint.new(p + 0.0015, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
	end

	function M.hold(button, o)
		o = o or {}
		local host = o.host or button
		local time, grace = o.time or 2, o.grace or 0
		local color = o.color or C.DANGER
		local alpha = o.alpha or 0
		local amp = o.amp or 6
		local z = o.z or host.ZIndex
		local reduce = M.reduced()
		local st = {phase = "idle", p = 0, from = 0}
		local fill, grad, strips, glow, pulse, scale, clip, idleText
		local copies = {}
		local binds = {}
		local finish, complete

		local function unbind()
			for _, c in binds do c:Disconnect() end
			table.clear(binds)
		end
		local function geometry()
			local abs = host.AbsoluteSize
			local sy, s = host.Size.Y, 1
			if sy.Scale == 0 and sy.Offset > 0 and abs.Y > 0 then s = abs.Y / sy.Offset end
			local w, h = abs.X / s, abs.Y / s
			local r = 0
			local corner = host:FindFirstChildOfClass("UICorner")
			if corner then
				r = math.min(corner.CornerRadius.Scale * math.min(w, h) + corner.CornerRadius.Offset, h / 2, w / 2)
			end
			return w, h, r
		end
		local function build()
			if fill then return end
			fill = createInstance("Frame", {
				Parent = host,
				Name = "HoldFill",
				BackgroundColor3 = color,
				BackgroundTransparency = alpha,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Active = false,
				ZIndex = z,
			})
			local corner = host:FindFirstChildOfClass("UICorner")
			if corner then createInstance("UICorner", { Parent = fill, CornerRadius = corner.CornerRadius }) end
			grad = createInstance("UIGradient", { Parent = fill, Transparency = HIDDEN })
			strips = {}
			if not reduce and o.wave ~= false then
				local _, h = geometry()
				for i = 1, math.clamp(math.floor(h / 2 + 0.5), 8, 28) do
					strips[i] = createInstance("Frame", {
						Parent = host,
						Name = "HoldWave",
						BackgroundColor3 = color,
						BackgroundTransparency = alpha,
						BorderSizePixel = 0,
						Active = false,
						Visible = false,
						ZIndex = z,
					})
				end
			end
			if o.glow then
				pcall(function()
					glow = createInstance("UIShadow", {
						Parent = host,
						Name = "HoldGlow",
						Color = color,
						BlurRadius = UDim.new(0, 18),
						Offset = UDim2.fromOffset(0, 6),
						Transparency = 1,
						ZIndex = -2,
					})
				end)
			end
			local inkSource = o.inkFrom or (o.label and {o.label})
			if o.ink and inkSource then
				clip = createInstance("Frame", {
					Parent = host,
					Name = "HoldInk",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Active = false,
					Size = UDim2.fromOffset(0, 0),
					ZIndex = inkSource[1].ZIndex + 1,
				})
				for _, src in inkSource do
					local copy = src:Clone()
					for _, d in copy:GetChildren() do
						if d:IsA("UIScale") then d:Destroy() end
					end
					if copy:IsA("TextLabel") then copy.TextColor3 = o.ink else copy.ImageColor3 = o.ink end
					copy.Parent = clip
					copies[src] = copy
				end
			end
			if type(o.press) == "number" and not reduce then
				local target = o.scaleTarget or host
				if not target:FindFirstChildOfClass("UIScale") then
					scale = createInstance("UIScale", { Parent = target, Name = "HoldScale" })
				end
			end
		end
		local function teardown()
			for _, s in strips or {} do s:Destroy() end
			if fill then fill:Destroy() end
			if glow then glow:Destroy() end
			if pulse then pulse:Destroy() end
			if scale then scale:Destroy() end
			if clip then clip:Destroy() end
			fill, grad, strips, glow, pulse, scale, clip = nil, nil, nil, nil, nil, nil, nil
			table.clear(copies)
		end
		local function paint()
			if not fill then return end
			local p = st.p
			local w, h, r = geometry()
			if reduce then
				grad.Transparency = p > 0 and SOLID or HIDDEN
				fill.BackgroundTransparency = 1 - (1 - alpha) * p
				if clip then clip.Size = UDim2.fromOffset(p >= 0.998 and w or 0, h) end
				return
			end
			grad.Transparency = edgeOf(p)
			if glow then glow.Transparency = 1 - 0.28 * p end
			if clip then clip.Size = UDim2.fromOffset(p * w, h) end
			local n = #strips
			if n == 0 then return end
			local fx = p * w
			local shift = p * (time / 1.1) * h
			local band = h / n
			local live = p > 0.0005 and p < 0.998
			for i, s in strips do
				local y0 = math.floor((i - 1) * band + 0.5)
				local y1 = math.floor(i * band + 0.5)
				local yc = (y0 + y1) / 2
				local crest = amp * (0.5 + 0.5 * math.sin((yc + shift) / (2 * h) * math.pi * 2))
				local dy = math.max(0, math.abs(yc - h / 2) - (h / 2 - r))
				local half = math.sqrt(math.max(0, r * r - dy * dy))
				local lo, hi = r - half, w - r + half
				local x0, x1 = math.max(fx, lo), math.min(fx + crest, hi)
				local on = live and fx >= lo and x1 - x0 > 0.3
				if on then
					s.Position = UDim2.fromOffset(x0, y0)
					s.Size = UDim2.fromOffset(x1 - x0, y1 - y0)
				end
				if s.Visible ~= on then s.Visible = on end
			end
		end
		local function step()
			if not host.Parent then
				unbind()
				return false
			end
			local now = os.clock()
			if st.phase == "hold" then
				local e = now - st.t0
				st.p = math.clamp((e - grace) / time, 0, 1)
				if st.p > 0 and not st.shown then
					st.shown = true
					if scale then tween(scale, QUINT, {Scale = o.press or 0.97}) end
				end
				if e >= grace + time - 0.05 then complete() end
			elseif st.phase == "drain" then
				local k = outCubic((now - st.t1) / (o.release or 0.2))
				st.p = st.from * (1 - k)
				if k >= 1 then
					st.phase, st.p = "idle", 0
					teardown()
					return false
				end
			elseif st.phase == "done" then
				if pulse then
					local k = outQuint((now - st.t2) / 0.6)
					pulse.BlurRadius = UDim.new(0, math.floor(6 + 14 * k + 0.5))
					pulse.Transparency = 0.55 + 0.45 * k
				end
				if now >= st.t2 + (o.resetAfter or 1.2) then
					if idleText and o.label then
						crossfade(o.label, idleText)
						if copies[o.label] then crossfade(copies[o.label], idleText) end
					end
					st.phase, st.t1, st.from = "drain", now, st.p
				end
			end
			paint()
			return true
		end
		finish = function(tap)
			if st.phase ~= "hold" then return end
			unbind()
			local held = os.clock() - st.t0
			st.phase, st.t1, st.from = "drain", os.clock(), st.p
			if scale then tween(scale, QUINT, {Scale = 1}) end
			if tap and held < 0.25 and o.onTap then task.spawn(o.onTap) end
			drive(step)
		end
		complete = function()
			unbind()
			st.phase, st.p, st.t2 = "done", 1, os.clock()
			if scale then tween(scale, QUINT, {Scale = 1}) end
			if _G._nv_haptic then _G._nv_haptic("success") end
			if o.label and o.done then
				idleText = o.label.Text
				crossfade(o.label, o.done)
				if copies[o.label] then crossfade(copies[o.label], o.done) end
			end
			if o.glow and not reduce then
				pcall(function()
					pulse = createInstance("UIShadow", {
						Parent = host,
						Name = "HoldPulse",
						Color = color,
						BlurRadius = UDim.new(0, 6),
						Transparency = 0.55,
						ZIndex = -3,
					})
				end)
			end
			if o.onHold then task.delay(o.after or 0, function() pcall(o.onHold) end) end
		end
		button.InputBegan:Connect(function(input)
			local t = input.UserInputType
			if t ~= MOUSE and t ~= TOUCH then return end
			if st.phase == "done" or st.phase == "hold" then return end
			if o.enabled and not o.enabled() then return end
			unbind()
			build()
			st.phase, st.t0, st.shown = "hold", os.clock(), false
			local origin = input.Position
			table.insert(binds, userInput.InputEnded:Connect(function(i)
				if i.UserInputType == MOUSE or i.UserInputType == TOUCH then finish(true) end
			end))
			table.insert(binds, userInput.WindowFocusReleased:Connect(function() finish(false) end))
			if t == TOUCH then
				table.insert(binds, userInput.InputChanged:Connect(function(i)
					if i == input and (i.Position - origin).Magnitude > 10 then finish(false) end
				end))
			end
			drive(step)
		end)
		button.MouseLeave:Connect(function() finish(false) end)
		return {
			engaged = function() return st.p > 0 or st.phase == "done" end,
			cancel = function() finish(false) end,
		}
	end

	function M.slide(parent, x, y, w, h, o)
		o = o or {}
		local PAD = 4
		local grip = h - PAD * 2
		local travel = w - PAD * 2 - grip
		local k = 260 + math.clamp(o.speed or 50, 0, 100) / 100 * 640
		local mass = 0.9
		local crit = 2 * math.sqrt(k * mass)
		local back = crit * (1 - (o.bounce or 0.2))
		local fold = 2 * math.pi / 0.3
		local z = o.z or 20
		local HANDLE = o.handle or Color3.fromRGB(245, 245, 245)
		local GOOD = o.good or Color3.fromRGB(52, 199, 89)
		local BAD = o.bad or C.DANGER
		local INK = Color3.fromRGB(24, 24, 27)
		local textSize = math.clamp(math.floor(h * 0.25 + 0.5), 13, 17)
		local iconPx = math.floor(grip * 0.42 + 0.5)

		local track = createInstance("Frame", {
			Parent = parent,
			Name = "SlideCommit",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, h),
			ZIndex = z,
		})
		local body = createInstance("Frame", {
			Parent = track,
			Name = "Track",
			BackgroundColor3 = o.track or Color3.fromRGB(38, 38, 40),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = z,
		})
		createInstance("UICorner", { Parent = body, CornerRadius = UDim.new(0.5, 0) })
		createInstance("UIStroke", {
			Parent = body,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.new(1, 1, 1),
			Transparency = 0.92,
			Thickness = 1,
		})
		local dip = createInstance("UIScale", { Parent = body })
		local label = createInstance("TextLabel", {
			Parent = track,
			Name = "Label",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.GothamMedium,
			TextSize = textSize,
			TextColor3 = Color3.fromRGB(150, 150, 156),
			Text = o.label or "Slide to confirm",
			ZIndex = z + 1,
		})
		local trail = createInstance("Frame", {
			Parent = track,
			Name = "Trail",
			BackgroundColor3 = HANDLE,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(PAD, PAD),
			Size = UDim2.fromOffset(grip, grip),
			ZIndex = z + 2,
		})
		createInstance("UICorner", { Parent = trail, CornerRadius = UDim.new(0.5, 0) })
		local pill = createInstance("Frame", {
			Parent = track,
			Name = "Handle",
			BackgroundColor3 = HANDLE,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(PAD, PAD),
			Size = UDim2.fromOffset(grip, grip),
			ZIndex = z + 3,
		})
		createInstance("UICorner", { Parent = pill, CornerRadius = UDim.new(0.5, 0) })
		local grab = createInstance("TextButton", {
			Parent = pill,
			Name = "Grip",
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(grip, grip),
			ZIndex = z + 7,
		})
		local arrow = createInstance("ImageLabel", {
			Parent = pill,
			Name = "Arrow",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(grip / 2, grip / 2),
			Size = UDim2.fromOffset(iconPx, iconPx),
			ImageColor3 = INK,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = z + 4,
		})
		_G._nv_setIcon(arrow, o.icon or "arrowright")
		local ring = createInstance("Frame", {
			Parent = pill,
			Name = "Spinner",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(grip / 2, grip / 2),
			Size = UDim2.fromOffset(iconPx - 2, iconPx - 2),
			ZIndex = z + 4,
		})
		createInstance("UICorner", { Parent = ring, CornerRadius = UDim.new(0.5, 0) })
		local spin = createInstance("UIStroke", {
			Parent = ring,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = INK,
			Thickness = 2,
			Transparency = 1,
		})
		pcall(function() spin.BorderStrokePosition = Enum.BorderStrokePosition.Center end)
		local sweep = createInstance("UIGradient", { Parent = spin, Rotation = 90, Transparency = M.SWEEP })
		local done = createInstance("Frame", {
			Parent = pill,
			Name = "Result",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 4),
			Size = UDim2.fromOffset(0, grip),
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = z + 4,
		})
		createInstance("UIListLayout", {
			Parent = done,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		})
		local mark = createInstance("ImageLabel", {
			Parent = done,
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(iconPx - 2, iconPx - 2),
			ImageColor3 = Color3.new(1, 1, 1),
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = z + 5,
		})
		local doneText = createInstance("TextLabel", {
			Parent = done,
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, grip),
			Font = Enum.Font.GothamBold,
			TextSize = textSize,
			TextColor3 = Color3.new(1, 1, 1),
			TextTransparency = 1,
			Text = "",
			ZIndex = z + 5,
		})

		local st = {phase = "idle", x = {x = 0, v = 0}, anchor = {x = 0, v = 0}}
		local ctrl = {frame = track}
		local samples, binds = {}, {}
		local step

		local function unbind()
			for _, c in binds do c:Disconnect() end
			table.clear(binds)
		end
		local function render(now)
			local seen = st.x.x
			local width = grip + math.clamp(st.anchor.x - seen, 0, travel)
			local sx, sy = 1, 1
			if seen < 0 then
				local q = 1 - math.min(0.08, -seen / 110)
				sx, sy = q, 1 / q
			end
			local pw, ph = width * sx, grip * sy
			pill.Size = UDim2.fromOffset(pw, ph)
			pill.Position = UDim2.fromOffset(PAD + seen - (pw - width) / 2, PAD - (ph - grip) / 2)
			local resting = st.phase == "idle" or st.phase == "drag" or st.phase == "home"
			local trailing = resting or st.phase == "pending"
			if trail.Visible ~= trailing then trail.Visible = trailing end
			trail.Size = UDim2.fromOffset(math.max(grip, seen + grip), grip)
			if trailing and trail.BackgroundColor3 ~= pill.BackgroundColor3 then
				trail.BackgroundColor3 = pill.BackgroundColor3
			end
			local lt = resting and math.clamp(seen / (travel * 0.55), 0, 1) or 1
			if label.TextTransparency ~= lt then label.TextTransparency = lt end
			if st.spinning then sweep.Rotation = (now * 360) % 360 end
			if st.dipAt then
				local t = (now - st.dipAt - 0.1) / 0.46
				if t >= 1 then
					dip.Scale, st.dipAt = 1, nil
				elseif t > 0 then
					dip.Scale = t < 0.62 and 1 - 0.026 * smooth(t / 0.62) or 0.974 + 0.026 * smooth((t - 0.62) / 0.38)
				end
			end
			if st.shakeAt then
				local t = (now - st.shakeAt) / 0.5
				if t >= 1 then
					track.Position, st.shakeAt = UDim2.fromOffset(x, y), nil
				else
					local keys = {0, -3, 2.5, -1.5, 0.75, 0}
					local f = t * 5
					local i = math.floor(f)
					track.Position = UDim2.fromOffset(x + keys[i + 1] + (keys[i + 2] - keys[i + 1]) * smooth(f - i), y)
				end
			end
		end
		local function settle()
			st.phase = "fold"
			tween(done, FADE, {Position = UDim2.new(0.5, 0, 0.5, 4)})
			tween(mark, FADE, {ImageTransparency = 1})
			tween(doneText, FADE, {TextTransparency = 1})
			tween(pill, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = st.rest or HANDLE})
			tween(arrow, FADE, {ImageTransparency = 0})
		end
		step = function(dt)
			if not track.Parent then
				unbind()
				return false
			end
			local now = os.clock()
			local X, A = st.x, st.anchor
			if st.phase == "home" then
				spring(X, 0, k, back, mass, dt)
				if math.abs(X.x) < 0.05 and math.abs(X.v) < 0.05 then
					X.x, X.v, st.phase = 0, 0, "idle"
				end
			elseif st.phase == "pending" then
				spring(X, travel, k, crit, mass, dt)
			elseif st.phase == "done" or st.phase == "fail" then
				spring(X, 0, k, crit, mass, dt)
				if now >= st.untilAt then settle() end
			elseif st.phase == "fold" then
				spring(X, 0, k, crit, mass, dt)
				spring(A, 0, fold * fold, 2 * fold, 1, dt)
				if A.x < 0.05 and math.abs(A.v) < 0.05 then
					A.x, A.v, X.x, X.v, st.phase = 0, 0, 0, 0, "idle"
					if o.onIdle then task.spawn(pcall, o.onIdle) end
				end
			end
			render(now)
			return not (st.phase == "idle" and not st.dipAt and not st.shakeAt and X.x == 0)
		end
		local function confirm(pointer)
			st.rest = pill.BackgroundColor3
			st.phase, st.pointer, st.pendingAt, st.spinning = "pending", pointer, os.clock(), true
			tween(arrow, FADE, {ImageTransparency = 1})
			tween(spin, FADE, {Transparency = 0})
			if o.onConfirm then task.spawn(pcall, o.onConfirm, ctrl) end
			drive(step)
		end
		local function resolve(kind, text)
			if st.phase ~= "pending" then ctrl.busy() end
			local left = 0.3 - (os.clock() - st.pendingAt)
			if left > 0 then
				task.delay(left, function() if st.phase == "pending" then resolve(kind, text) end end)
				return
			end
			st.phase, st.spinning = kind, false
			st.x.x = math.max(st.x.x, 0)
			st.anchor.x, st.anchor.v = travel, 0
			tween(spin, FADE, {Transparency = 1})
			tween(arrow, FADE, {ImageTransparency = 1})
			tween(pill, FADE, {BackgroundColor3 = kind == "done" and GOOD or BAD})
			_G._nv_setIcon(mark, kind == "done" and "check" or "dismiss")
			doneText.Text = text or (kind == "done" and (o.doneLabel or "Done") or (o.errorLabel or "Failed"))
			done.Position = UDim2.new(0.5, 0, 0.5, 4)
			tween(done, SETTLE, {Position = UDim2.fromScale(0.5, 0.5)})
			tween(mark, SETTLE, {ImageTransparency = 0})
			tween(doneText, SETTLE, {TextTransparency = 0})
			if kind == "done" then
				if st.pointer then st.dipAt = os.clock() end
				if _G._nv_haptic then _G._nv_haptic("success") end
			else
				st.shakeAt = os.clock()
				if _G._nv_haptic then _G._nv_haptic("notify") end
			end
			st.untilAt = os.clock() + (o.holdTime or 1.5)
			drive(step)
		end
		function ctrl.busy()
			if st.phase == "pending" then return end
			unbind()
			if st.phase == "idle" or st.phase == "home" or st.phase == "drag" then st.rest = pill.BackgroundColor3 end
			st.phase, st.pointer, st.pendingAt, st.spinning = "pending", false, os.clock(), true
			st.anchor.x, st.anchor.v = 0, 0
			tween(arrow, FADE, {ImageTransparency = 1})
			tween(spin, FADE, {Transparency = 0})
			tween(doneText, FADE, {TextTransparency = 1})
			tween(mark, FADE, {ImageTransparency = 1})
			tween(pill, FADE, {BackgroundColor3 = st.rest or HANDLE})
			drive(step)
		end
		function ctrl.reset()
			unbind()
			st.phase, st.spinning, st.dipAt, st.shakeAt = "idle", false, nil, nil
			st.x.x, st.x.v, st.anchor.x, st.anchor.v = 0, 0, 0, 0
			track.Position, dip.Scale = UDim2.fromOffset(x, y), 1
			spin.Transparency, arrow.ImageTransparency = 1, 0
			mark.ImageTransparency, doneText.TextTransparency = 1, 1
			pill.BackgroundColor3 = st.rest or pill.BackgroundColor3
			drive(step)
		end
		function ctrl.done(text) resolve("done", text) end
		function ctrl.fail(text) resolve("fail", text) end
		function ctrl.phase() return st.phase end
		grab.InputBegan:Connect(function(input)
			local kind = input.UserInputType
			if kind ~= MOUSE and kind ~= TOUCH then return end
			if st.phase ~= "idle" and st.phase ~= "home" then return end
			if o.enabled and not o.enabled() then return end
			st.phase = "drag"
			local ratio = track.AbsoluteSize.X / w
			if ratio <= 0 then ratio = 1 end
			local startX, from = input.Position.X, math.max(st.x.x, 0)
			table.clear(samples)
			local function sample()
				samples[#samples + 1] = {os.clock(), st.x.x}
				if #samples > 4 then table.remove(samples, 1) end
			end
			sample()
			unbind()
			table.insert(binds, userInput.InputChanged:Connect(function(i)
				if kind == TOUCH then
					if i ~= input then return end
				elseif i.UserInputType ~= MOVE then
					return
				end
				st.x.x, st.x.v = math.clamp(from + (i.Position.X - startX) / ratio, 0, travel), 0
				sample()
			end))
			table.insert(binds, userInput.InputEnded:Connect(function(i)
				if i.UserInputType ~= kind then return end
				unbind()
				if st.x.x >= travel - 0.5 then
					confirm(true)
					return
				end
				local v = 0
				if #samples >= 2 then
					local a, b = samples[1], samples[#samples]
					if b[1] > a[1] then v = (b[2] - a[2]) / (b[1] - a[1]) end
				end
				st.x.v, st.phase = math.min(v, 0), "home"
				drive(step)
			end))
			drive(step)
		end)
		render(os.clock())
		return ctrl
	end

	local paletteKey, paletteLook, palette
	function M.themeColors()
		local c = _G._nv_tintColor
		if typeof(c) ~= "Color3" then c = _G._nv_themeColor end
		local look = _G._nv_themeLook
		if c == paletteKey and look == paletteLook and palette then return palette end
		paletteKey, paletteLook = c, look
		local white = Color3.fromRGB(246, 246, 248)
		if look and look.ink then
			local keys = look.ink.Keypoints
			palette = {keys[1].Value, keys[#keys].Value, white}
		elseif typeof(c) ~= "Color3" then
			palette = {white, Color3.fromRGB(196, 196, 206), white}
		else
			local h, s = c:ToHSV()
			local soft = Color3.fromHSV(h, math.min(s, 0.55), 1)
			palette = {white, white:Lerp(soft, 0.55), white:Lerp(soft, 0.25)}
		end
		return palette
	end

	function M.gradientText(label, o)
		o = o or {}
		if not (label and label:IsA("GuiObject")) then return end
		local grad = label:FindFirstChild("LiveGradient")
		if grad then return grad end
		label.TextColor3 = Color3.new(1, 1, 1)
		grad = createInstance("UIGradient", { Parent = label, Name = "LiveGradient", Rotation = o.angle and (o.angle - 90) or 0 })
		local speed = math.max(0.2, o.speed or 8)
		local reduce = M.reduced()
		local clock = o.offset or 0
		local lastOff, lastSet
		local function colorAt(set, g)
			g %= 300
			local i = math.floor(g / 100)
			local f = g / 100 - i
			return set[i + 1]:Lerp(set[(i + 1) % 3 + 1], f)
		end
		drive(function(dt)
			if not label.Parent then return false end
			if not label.Visible or label.AbsoluteSize.X <= 0 then return true end
			if not reduce then clock += dt end
			local cycle = clock / speed
			local swing = cycle % 2
			local t = swing < 1 and swing or 2 - swing
			local off = math.floor((0.5 - math.cos(math.pi * t) / 2) * 2000 + 0.5) / 10
			local set = o.colors and o.colors() or M.themeColors()
			if off == lastOff and set == lastSet then return true end
			lastOff, lastSet = off, set
			local keys = {ColorSequenceKeypoint.new(0, colorAt(set, off))}
			local edge = (math.floor(off / 100) + 1) * 100
			local u = (edge - off) / 100
			if u > 0.001 and u < 0.999 then keys[#keys + 1] = ColorSequenceKeypoint.new(u, colorAt(set, edge)) end
			keys[#keys + 1] = ColorSequenceKeypoint.new(1, colorAt(set, off + 100))
			grad.Color = ColorSequence.new(keys)
			return true
		end)
		return grad
	end

	local focus, focusUsers = nil, 0
	local function useFocus(on)
		focusUsers = math.max(0, focusUsers + (on and 1 or -1))
		local cam = workspace.CurrentCamera
		if focusUsers > 0 and (not focus or not focus.Parent) and cam then
			focus = createInstance("DepthOfFieldEffect", {
				Name = "Focus",
				FarIntensity = 0,
				FocusDistance = 51.6,
				InFocusRadius = 50,
				NearIntensity = 1,
				Parent = cam,
			})
		end
		if focus then focus.Enabled = focusUsers > 0 end
	end

	function M.glass(frame, o)
		o = o or {}
		local panes = {}
		local function newPane(i)
			return createInstance("Part", {
				Name = "Pane",
				Anchored = true,
				CanCollide = false,
				CanTouch = false,
				CanQuery = false,
				CastShadow = false,
				Material = Enum.Material.Glass,
				Color = Color3.new(0, 0, 0),
				Transparency = 0.98,
				Reflectance = 0,
				Shape = i > 3 and Enum.PartType.Cylinder or Enum.PartType.Block,
				Size = Vector3.new(0.01, 0.01, 0.01),
			})
		end
		for i = 1, 7 do panes[i] = newPane(i) end
		local function attach(parent)
			for i = 1, 7 do
				if panes[i].Parent ~= parent and not pcall(function() panes[i].Parent = parent end) then
					panes[i] = newPane(i)
					pcall(function() panes[i].Parent = parent end)
				end
			end
		end
		local live = false
		local function shown()
			local gui = frame:FindFirstAncestorWhichIsA("LayerCollector")
			if not (gui and gui.Enabled) then return false end
			local node = frame
			while node and node ~= gui do
				if node:IsA("GuiObject") and not node.Visible then return false end
				node = node.Parent
			end
			if o.enabled and not o.enabled() then return false end
			return frame.AbsoluteSize.X > 2, gui
		end
		local function setLive(on)
			if on == live then return end
			live = on
			attach(on and workspace.CurrentCamera or nil)
			useFocus(on)
		end
		local function place(gui)
			local cam = workspace.CurrentCamera
			if not cam then return end
			attach(cam)
			if focus and focus.Parent ~= cam and not pcall(function() focus.Parent = cam end) then focus = nil end
			if not focus and focusUsers > 0 then
				focusUsers -= 1
				useFocus(true)
			end
			local cf = cam.CFrame
			local rot = cf.Rotation
			local depth = math.clamp(math.abs(cam.NearPlaneZ) + 0.25, 0.6, 1.2)
			local vp = cam.ViewportSize
			if vp.X < 2 or vp.Y < 2 then return end
			local ok, shift = pcall(function() return guiService:GetGuiInset() end)
			if not (ok and typeof(shift) == "Vector2") then shift = -gui.AbsolutePosition end
			local t = math.tan(math.rad(cam.FieldOfView) / 2)
			local wide = t * vp.X / vp.Y
			local function at(px, py)
				local nx, ny = (px + shift.X) / vp.X * 2 - 1, 1 - (py + shift.Y) / vp.Y * 2
				return cf:PointToWorldSpace(Vector3.new(nx * wide * depth, ny * t * depth, -depth))
			end
			local ap, as = frame.AbsolutePosition, frame.AbsoluteSize
			local s = as.X / math.max(1, frame.Size.X.Offset)
			local inset = (o.inset or 0) * s + vp.Y / 120
			local from = o.from or 0
			local x0, x1 = ap.X + inset, ap.X + as.X - inset
			local y0, y1 = ap.Y + math.max(as.Y * from, inset), ap.Y + as.Y - inset
			local radius = type(o.radius) == "function" and (tonumber(o.radius()) or 0) or o.radius or 0
			local r = math.clamp(radius * s - inset, 0, math.min((x1 - x0) / 2, (y1 - y0) / 2))
			local rt = from <= 0 and r or 0
			local function rect(p, ax, ay, bx, by)
				if bx - ax < 0.5 or by - ay < 0.5 then
					p.Size = Vector3.new(0.001, 0.001, 0.001)
					p.CFrame = cf
					return
				end
				local tl, tr, bl = at(ax, ay), at(bx, ay), at(ax, by)
				p.Size = Vector3.new((tr - tl).Magnitude, (bl - tl).Magnitude, 0.001)
				p.CFrame = CFrame.new(at((ax + bx) / 2, (ay + by) / 2)) * rot
			end
			local function disc(p, cx, cy)
				if r < 0.5 then
					p.Size = Vector3.new(0.001, 0.001, 0.001)
					p.CFrame = cf
					return
				end
				local d = (at(cx + r, cy) - at(cx - r, cy)).Magnitude
				p.Size = Vector3.new(0.001, d, d)
				p.CFrame = CFrame.new(at(cx, cy)) * rot * CFrame.Angles(0, math.pi / 2, 0)
			end
			rect(panes[1], x0 + r, y0, x1 - r, y1)
			rect(panes[2], x0, y0 + rt, x0 + r, y1 - r)
			rect(panes[3], x1 - r, y0 + rt, x1, y1 - r)
			disc(panes[4], x0 + r, y1 - r)
			disc(panes[5], x1 - r, y1 - r)
			if rt > 0 then
				disc(panes[6], x0 + r, y0 + r)
				disc(panes[7], x1 - r, y0 + r)
			else
				for i = 6, 7 do
					panes[i].Size = Vector3.new(0.001, 0.001, 0.001)
					panes[i].CFrame = cf
				end
			end
		end
		local key = game:GetService("HttpService"):GenerateGUID(false)
		runService:BindToRenderStep(key, Enum.RenderPriority.Camera.Value + 1, function()
			if not frame.Parent then
				pcall(setLive, false)
				runService:UnbindFromRenderStep(key)
				for _, p in panes do p:Destroy() end
				return
			end
			local ok, on, gui = pcall(shown)
			on = ok and on == true
			pcall(setLive, on)
			if on then pcall(place, gui) end
		end)
		return {
			destroy = function()
				pcall(setLive, false)
				pcall(function() runService:UnbindFromRenderStep(key) end)
				for _, p in panes do p:Destroy() end
			end,
		}
	end

	_G._nv_micro = M
end
