return function(env, pnl, showAt)
local _nvL = env._nvL
local runService = env.runService
local screen = env.screen
local tween = env.tween
local tweenService = env.tweenService
local userInputService = env.userInputService
	local bag = _G._nvPlaceBag
	if not bag then
		bag = {q = {}}
		_G._nvPlaceBag = bag
	end
	bag.q[#bag.q + 1] = {pnl = pnl, showAt = showAt}
	if bag.busy then return end
	local function kick()
		if bag.busy then return end
		local item = table.remove(bag.q, 1)
		if not item then return end
		if not item.pnl or not item.pnl.Parent then kick() return end
		bag.busy = true
		local zoomFit = _G._nv_panelZooms(item.pnl)
		local refs = {}
		local host = _nvL.ui.mount({
			"Frame",
			ref = "host",
			Name = "PlaceGuide",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 500,
			children = {
				{
					"TextLabel",
					ref = "prompt",
					Name = "Prompt",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 64),
					Size = UDim2.new(1, -32, 0, 28),
					Font = Enum.Font.GothamMedium,
					TextSize = 15,
					TextColor3 = Color3.fromRGB(242, 242, 244),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					Text = "Drag a box to place your window in",
					TextTransparency = 0,
					Active = false,
					ZIndex = 504,
				},
				{
					"Frame",
					ref = "box",
					Name = "Box",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Visible = false,
					Active = false,
					ZIndex = 502,
					corner = 20,
					children = {
						{
							"UIStroke",
							ref = "stroke",
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Color = Color3.new(1, 1, 1),
							Thickness = 3,
							Transparency = 0,
							children = {
								{
									"UIGradient",
									ref = "strokeGrad",
									Rotation = 90,
									Color = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35)),
								},
							},
						},
					},
				},
			},
		}, screen, {refs = refs})
		local prompt, box, stroke = refs.prompt, refs.box, refs.stroke
		host:SetAttribute("NvFade", true)
		pcall(function() stroke.LineJoinMode = Enum.LineJoinMode.Round end)
		if _G._nv_tone then pcall(_G._nv_tone, refs.strokeGrad, stroke) end
		local function paint(x, y, w, h)
			box.Position = UDim2.fromOffset(x, y)
			box.Size = UDim2.fromOffset(math.max(w, 1), math.max(h, 1))
			box.Visible = true
		end
		local alive = true
		local conns = {}
		local origin, last, dragInput
		local function drop()
			for i = 1, #conns do pcall(function() conns[i]:Disconnect() end) end
		end
		local function pointer(input)
			if input and input.UserInputType == Enum.UserInputType.Touch then
				local inset = game:GetService("GuiService"):GetGuiInset()
				return Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
			end
			return userInputService:GetMouseLocation()
		end
		local function metrics()
			local designW = tonumber(item.pnl:GetAttribute("_nvDesignW")) or item.pnl.Size.X.Offset
			local designH = tonumber(item.pnl:GetAttribute("_nvDesignH")) or item.pnl.Size.Y.Offset
			designW, designH = math.max(1, designW), math.max(1, designH)
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local vpX, vpY, margin = vp.X, vp.Y, 8
			local gs = tonumber(_G._getScale and _G._getScale()) or 1
			if gs <= 0 then gs = 1 end
			local maxFit = math.min((vpX - 24) / designW, (vpY - 24) / designH)
			maxFit = math.max(tonumber(maxFit) or 0.35, 0.35)
			local sc = math.min(gs, maxFit)
			if sc <= 0 then sc = 1 end
			local padRaw = tonumber(item.pnl:GetAttribute("_nvDragPadBottom")) or 0
			local pad = padRaw * sc
			local minW, minH = designW * sc, designH * sc
			local screenW = math.max(minW, vpX - margin * 2)
			local screenH = math.max(minH, vpY - margin * 2 - pad)
			local maxZ = math.max(sc, math.min(sc * 1.8, (vpX - margin * 2) / designW, (vpY - margin * 2) / (designH + padRaw)))
			local maxW = zoomFit and designW * maxZ or math.min(screenW, minW * 1.5)
			local maxH = zoomFit and designH * maxZ or math.min(screenH, minH * 1.5)
			if maxW < minW then maxW = minW end
			if maxH < minH then maxH = minH end
			return {
				sc = sc, minW = minW, minH = minH,
				maxW = maxW, maxH = maxH,
				vpX = vpX, vpY = vpY, margin = margin, pad = pad,
				dw = designW, dh = designH, padRaw = padRaw, maxZ = maxZ,
			}
		end
		local function clampEnd(a, b)
			local m = metrics()
			local hiX = math.max(m.margin, m.vpX - m.margin)
			local hiY = math.max(m.margin, m.vpY - m.margin)
			local x1 = math.clamp(b.X, m.margin, hiX)
			local y1 = math.clamp(b.Y, m.margin, hiY)
			local dx, dy = x1 - a.X, y1 - a.Y
			if math.abs(dx) > m.maxW then x1 = a.X + (dx < 0 and -m.maxW or m.maxW) end
			if math.abs(dy) > m.maxH then y1 = a.Y + (dy < 0 and -m.maxH or m.maxH) end
			return Vector2.new(math.clamp(x1, m.margin, hiX), math.clamp(y1, m.margin, hiY))
		end
		local function fitRect(r)
			local m = metrics()
			local visW, visH = m.dw * m.sc, m.dh * m.sc
			local hiX = math.max(m.margin, m.vpX - m.margin - visW)
			local hiY = math.max(m.margin, m.vpY - m.margin - visH - m.pad)
			local x = math.clamp(r.x + (r.w - visW) * 0.5, m.margin, hiX)
			local y = math.clamp(r.y + (r.h - visH) * 0.5, m.margin, hiY)
			return {x = x, y = y, w = visW, h = visH, scale = m.sc, offsetW = m.dw, offsetH = m.dh}
		end
		local shown, goal
		local released = false
		local glideConn
		local finish
		local settleFrom, settleTo, settleStart
		local function drawSpan(a, b)
			local x = math.min(a.X, b.X)
			local y = math.min(a.Y, b.Y)
			paint(x, y, math.abs(b.X - a.X), math.abs(b.Y - a.Y))
		end
		local function ensureGlide()
			if glideConn then return end
			glideConn = runService.RenderStepped:Connect(function(dt)
				if not alive or not origin or not goal then return end
				if settleFrom then
					local t = math.clamp((os.clock() - settleStart) / 0.4, 0, 1)
					local e = tweenService:GetValue(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					local to = settleTo
					paint(
						settleFrom.x + (to.x - settleFrom.x) * e,
						settleFrom.y + (to.y - settleFrom.y) * e,
						settleFrom.w + (to.w - settleFrom.w) * e,
						settleFrom.h + (to.h - settleFrom.h) * e
					)
					if t >= 1 then finish(to) end
					return
				end
				if not shown then shown = origin end
				local a = 1 - math.exp(-math.max(dt, 0) * 22)
				shown = shown:Lerp(goal, a)
				drawSpan(origin, shown)
				if released and (shown - goal).Magnitude < 0.5 then
					released = false
					if (goal - origin).Magnitude < 12 then
						finish(nil)
						return
					end
					local raw = {
						x = math.min(origin.X, shown.X),
						y = math.min(origin.Y, shown.Y),
						w = math.abs(shown.X - origin.X),
						h = math.abs(shown.Y - origin.Y),
					}
					local fitted = fitRect(raw)
					local moved = math.abs(fitted.x - raw.x) > 0.5 or math.abs(fitted.y - raw.y) > 0.5
						or math.abs(fitted.w - raw.w) > 0.5 or math.abs(fitted.h - raw.h) > 0.5
					if not moved then finish(fitted) return end
					settleFrom, settleTo, settleStart = raw, fitted, os.clock()
				end
			end)
			conns[#conns + 1] = glideConn
		end
		finish = function(rect)
			if not alive then return end
			alive = false
			drop()
			if rect then paint(rect.x, rect.y, rect.w, rect.h) end
			local info = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			tween(host, info, {GroupTransparency = 1})
			task.delay(0.36, function()
				_nvL.discard(host)
				if rect and item.pnl.Parent and item.showAt then item.showAt(rect) end
				bag.busy = false
				kick()
			end)
		end
		conns[#conns + 1] = userInputService.InputBegan:Connect(function(input)
			if not alive then return end
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Escape then
				finish(nil)
				return
			end
			if origin or released then return end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			local m = metrics()
			local p = pointer(input)
			origin = Vector2.new(
				math.clamp(p.X, m.margin, math.max(m.margin, m.vpX - m.margin)),
				math.clamp(p.Y, m.margin, math.max(m.margin, m.vpY - m.margin))
			)
			shown, goal, last = origin, origin, origin
			dragInput = input
			ensureGlide()
		end)
		conns[#conns + 1] = userInputService.InputChanged:Connect(function(input)
			if not alive or not origin or released then return end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input ~= dragInput then return end
			last = pointer(input)
			goal = clampEnd(origin, last)
		end)
		conns[#conns + 1] = userInputService.InputEnded:Connect(function(input)
			if not alive or not origin or released then return end
			local ended = input.UserInputType == Enum.UserInputType.MouseButton1 or input == dragInput
			if not ended then return end
			last = pointer(input)
			goal = clampEnd(origin, last)
			if (goal - origin).Magnitude < 12 then finish(nil) else released = true end
		end)
		conns[#conns + 1] = userInputService.WindowFocusReleased:Connect(function()
			if not alive or not origin or released then return end
			if not goal or (goal - origin).Magnitude < 12 then finish(nil) else released = true end
		end)
		conns[#conns + 1] = item.pnl.AncestryChanged:Connect(function(_, parent)
			if parent then return end
			finish(nil)
		end)
	end
	kick()
end
