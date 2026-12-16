return function(env)
local C = env.C
local ICONS = env.ICONS
local _globalBg = env._globalBg
local _globalOv = env._globalOv
local _isMobile = env._isMobile
local _nvAny = env._nvAny
local _nvClear = env._nvClear
local _nvL = env._nvL
local _nv_createTabFrame = env._nv_createTabFrame
local _nv_ensureTabBuilt = env._nv_ensureTabBuilt
local _tabBuilt = env._tabBuilt
local builders = env.builders
local contentArea = env.contentArea
local contentFrames = env.contentFrames
local createInstance = env.createInstance
local hideMusicCover = env.hideMusicCover
local logo = env.logo
local main = env.main
local players = env.players
local runService = env.runService
local saveSettings = env.saveSettings
local tween = env.tween
local tweenService = env.tweenService
local userInputService = env.userInputService
local CONTENT_W, CONTENT_H = 540, 350
local pill = {
	closedW = 304, closedH = 52, openW = 580, openH = 476,
	expanded = false, token = 0, hoverToken = 0,
	motion = TweenInfo.new(0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	openMotion = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	closeMotion = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	fadeMotion = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	hoverMotion = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}
local wrapSg = createInstance("ScreenGui", { Name = "NV_WrapBar", IgnoreGuiInset = true, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 55 })
_G._nv_stealthParent(wrapSg)
wrapSg.Destroying:Connect(_G._nv_previewCleanup)
_nvL.wrap = createInstance("Frame", { Parent = wrapSg, Name = "Wrap" })
_nvL.wrap:SetAttribute("Expanded", false)
_nvL.wrap.AnchorPoint = Vector2.new(0.5, 1)
_nvL.wrap.Position = UDim2.new(0.5, 0, 1, -24)
_nvL.wrap.Size = UDim2.fromOffset(pill.closedW, pill.closedH)
_nvL.wrap.BackgroundColor3 = Color3.new(1, 1, 1)
_nvL.wrap.BackgroundTransparency = 0.06
_nvL.wrap.BorderSizePixel = 0
_nvL.wrap.ClipsDescendants = false
_nvL.wrap.Active = true
_nvL.wrap.ZIndex = 11
_nvL.wrap.Visible = false
pill.corner = createInstance("UICorner", { Parent = _nvL.wrap, CornerRadius = UDim.new(1, 0) })
pill.gradient = createInstance("UIGradient", {
  Parent = _nvL.wrap,
  Rotation = 90,
  Color = ColorSequence.new({
 ColorSequenceKeypoint.new(0, Color3.fromRGB(18,18,18)),
 ColorSequenceKeypoint.new(.45, Color3.fromRGB(12,12,12)),
 ColorSequenceKeypoint.new(1, Color3.fromRGB(8,8,8)),
}),
})
pill.edge = createInstance("UIStroke", {
  Parent = _nvL.wrap,
  ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
  Color = Color3.fromRGB( 90, 90, 90),
  Transparency = 0.75,
  Thickness = 1,
})
pill.gradient:Destroy()
pill.edge:Destroy()
pill.edge = _G._nv_glass(_nvL.wrap, 26)
pill.corner.CornerRadius = UDim.new(1, 0)
local _wrapUIScale = createInstance("UIScale", { Parent = _nvL.wrap })
_G._currentScale = 1
_G._getScale = function() return tonumber(_G._currentScale) or 1 end
pill.clampPosition = function()
	local camera = workspace.CurrentCamera
	local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local s = _G._getScale()
	local w = pill.openW * s
	local h = pill.openH * s
	local pos = _nvL.wrap.Position
	local x, y = pos.X.Scale * vp.X + pos.X.Offset, pos.Y.Scale * vp.Y + pos.Y.Offset
	x = math.clamp(x, w / 2 + 8, math.max(w / 2 + 8, vp.X - w / 2 - 8))
	y = math.clamp(y, h + 8, math.max(h + 8, vp.Y - 8))
	_nvL.wrap.Position = UDim2.new(pos.X.Scale, x - pos.X.Scale * vp.X, pos.Y.Scale, y - pos.Y.Scale * vp.Y)
end
_nvL._updateScale = function()
	local camera = workspace.CurrentCamera
	local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local s = math.max(0.1, math.min(1, (vp.X - 24) / pill.openW, (vp.Y - 116) / pill.openH))
	_G._currentScale = s
	_wrapUIScale.Scale = s
	pill.clampPosition()
	if pill.onScale then pill.onScale(s) end
	if _G._floatingPanelScales then
		for i = #_G._floatingPanelScales, 1, -1 do
			local entry = _G._floatingPanelScales[i]
			if type(entry) == "table" and entry.instance then
				if entry.instance.Parent then entry.instance.Scale = entry.recompute()
				else table.remove(_G._floatingPanelScales, i) end
			elseif entry and entry.Parent then entry.Scale = s
			else table.remove(_G._floatingPanelScales, i) end
		end
	end
end
_nvL._updateScale()
pill.watchCamera = function()
	if pill.cameraConnection then pill.cameraConnection:Disconnect() end
	local camera = workspace.CurrentCamera
	if camera then pill.cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(_nvL._updateScale) end
	_nvL._updateScale()
end
pill.watchCamera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(pill.watchCamera)
pill.deck = createInstance("Frame", { Parent = wrapSg })
pill.deck.Name = "Deck"
pill.deck.AnchorPoint = Vector2.new(0, 1)
pill.deck.Size = UDim2.fromOffset(1000, 600)
pill.deck.BackgroundTransparency = 1
pill.deck.BorderSizePixel = 0
pill.deck.ZIndex = 12
createInstance("UIScale", { Parent = pill.deck })
local contentPanel = createInstance("CanvasGroup", { Parent = pill.deck, GroupTransparency = 1, Name = "ContentPanel", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0) })
contentPanel:SetAttribute("RestX", 0)
contentPanel:SetAttribute("RestY", 0)
contentPanel.Size = UDim2.fromOffset(CONTENT_W + 40, CONTENT_H + 42)
contentPanel.BackgroundColor3 = Color3.new(1, 1, 1)
contentPanel.BackgroundTransparency = 1
local panelSurface = createInstance("Frame", {
	Parent = contentPanel,
	Name = "PanelSurface",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = _nvL.wrap.BackgroundTransparency,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 12,
})
createInstance("UICorner", { Parent = panelSurface, CornerRadius = UDim.new(0, 26) })
createInstance("UICorner", { Parent = contentPanel, CornerRadius = UDim.new(0, 26) })
local panelGradient = createInstance("UIGradient", {
	Parent = panelSurface,
	Color = ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(26,26,26)),ColorSequenceKeypoint.new(.45,Color3.fromRGB(19,19,19)),ColorSequenceKeypoint.new(1,Color3.fromRGB(12,12,12))}),
	Rotation = 90,
})
local panelEdge = createInstance("UIStroke", { Parent = contentPanel, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1,1,1), Transparency = 0.36, Thickness = pill.edge.Thickness })
local rim = createInstance('UIGradient', { Parent = panelEdge, Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(139,139,139),Color3.fromRGB(42,42,42)) })
pcall(function()
 local glow = createInstance('UIShadow', {
   Name = 'SurfaceGlow',
   BlurRadius = UDim.new(0,20),
   Color = Color3.new(1,1,1),
   Offset = UDim2.fromOffset(0,-8),
   Spread = UDim2.fromOffset(-4,-16),
   Transparency = .9,
   ZIndex = -1,
   Parent = contentPanel,
 })
end)
panelGradient:Destroy()
panelEdge:Destroy()
pcall(function() contentPanel.SurfaceGlow:Destroy() end)
contentPanel.BackgroundTransparency = 1
panelSurface.BackgroundTransparency = 1
_G._nv_glass(contentPanel, 32)
contentPanel.BorderSizePixel = 0
contentPanel.ClipsDescendants = true
contentPanel.Visible = false
contentPanel.ZIndex = 12
contentArea.Parent = contentPanel
contentArea.Position = UDim2.fromOffset(20, 22)
contentArea.Size = UDim2.fromOffset(CONTENT_W, CONTENT_H)
contentArea.Visible = false
contentArea.ZIndex = 16
_globalBg.Parent = contentArea
_globalOv.Parent = contentArea
main:Destroy()
_nvL.shadow:Destroy()
pcall(function() logo.Visible = false; _nvL._activeTabLabel.Visible = false; _nvL._tdiv.Visible = false end)
local navbar = createInstance("Frame", {
	Parent = _nvL.wrap,
	Name = "Navbar",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, 0),
	Size = UDim2.fromOffset(pill.closedW, pill.closedH),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 50,
})
_nvL.navIcons = {}
pill.dragHandle = createInstance('TextButton', {
  Parent = contentPanel,
  Name = 'WindowDragHandle',
  Text = '',
  AutoButtonColor = false,
  BackgroundTransparency = 1,
  Position = UDim2.fromOffset(12,0),
})
pill.dragHandle.Size=UDim2.new(1,-24,0,32)
pill.dragHandle.ZIndex=20;
pill.dragHandle.Visible=false
local grip = createInstance('Frame', {
	Parent = pill.dragHandle,
	Name = 'Grip',
	AnchorPoint = Vector2.new(.5,.5),
	Position = UDim2.fromScale(.5,.5),
	Size = UDim2.fromOffset(34,3),
	BackgroundColor3 = Color3.fromRGB(165,170,181),
	BackgroundTransparency = .58,
	BorderSizePixel = 0,
	ZIndex = 21,
})
createInstance('UICorner', { Parent = grip, CornerRadius = UDim.new(1,0) })
pill.restOf = function(c)
	return UDim2.new(c:GetAttribute("RestXS") or 0, (c:GetAttribute("RestX") or 0) + (c:GetAttribute("DragDX") or 0),
		c:GetAttribute("RestYS") or 1, (c:GetAttribute("RestY") or 0) + (c:GetAttribute("DragDY") or 0))
end
pill.setFade = function(c, value)
	if c:IsA("CanvasGroup") and not c:GetAttribute("NvFade") then c.GroupTransparency = value else _G._nv_frameFade(c, value) end
end
pill.fadeOf = function(c)
	if c:IsA("CanvasGroup") and not c:GetAttribute("NvFade") then return c.GroupTransparency end
	return _G._nv_frameFadeOf(c)
end
pill.snap = function(obj, goals)
	if not obj then return end
	pcall(function() tween(obj, TweenInfo.new(0), goals) end)
	local nvFade = obj:GetAttribute("NvFade")
	for k, v in goals do
		if not (nvFade and k == "GroupTransparency") then pcall(function() obj[k] = v end) end
	end
end
pill.rimTo = function(c, transparency, info)
	local rim = c:FindFirstChild("Rim")
	if not rim then return end
	if info then pcall(function() tween(rim, info, {Transparency = transparency}) end)
	else pill.snap(rim, {Transparency = transparency}) end
end
pill.shadowTo = function(c, transparency, info)
	local sh = c:FindFirstChild("DarkGlow")
	if not sh then return end
	transparency = _G._nv_glowT(sh, transparency)
	if info then pcall(function() tween(sh, info, {Transparency = transparency}) end)
	else pill.snap(sh, {Transparency = transparency}) end
end
pill.deckCards = function(mode)
	if mode == "panel" then return {contentPanel} end
	local all = (pill.decks and pill.decks[mode]) or {}
	if next(_nvL.cardHidden) == nil then return all end
	local list = {}
	for _, c in all do
		if _nvL.cardHidden[mode .. ":" .. c.Name] then
			c.Visible = false
		else
			list[#list + 1] = c
		end
	end
	return list
end
pill.dockLocal = function(parent)
	local scale = 1
	local ui = parent:FindFirstChildOfClass("UIScale")
	if ui then scale = ui.Scale end
	local dockCentre = _nvL.wrap.AbsolutePosition + _nvL.wrap.AbsoluteSize / 2
	local rel = (dockCentre - parent.AbsolutePosition) / scale
	return UDim2.fromOffset(rel.X, rel.Y)
end
local function restSize(c)
	if not c:GetAttribute("RestW") then c:SetAttribute("RestW", c.Size.X.Offset) c:SetAttribute("RestH", c.Size.Y.Offset) end
	return UDim2.fromOffset(c:GetAttribute("RestW"), c:GetAttribute("RestH"))
end
pill.revealClip = setmetatable({}, {__mode = "k"})
pill.deckHost = function(c)
	local clip = pill.revealClip[c]
	if clip and clip.Parent and c.Parent == clip then return clip end
	return c
end
pill.deckParent = function(c)
	local host = pill.deckHost(c)
	if host ~= c then return host.Parent end
	return c.Parent
end
pill.deckAnchor = function(c)
	local clip = pill.revealClip[c]
	if clip and clip.Parent and c.Parent == clip then
		return Vector2.new(clip:GetAttribute("HomeAnchorX") or 0, clip:GetAttribute("HomeAnchorY") or 0)
	end
	return c.AnchorPoint
end
pill.unwrapReveal = function(c)
	local clip = c and pill.revealClip[c]
	if not clip then return end
	local live = _G._nv_propertyTweens and _G._nv_propertyTweens[clip]
	if live then
		for _, m in live do pcall(function() m:Cancel() end) end
	end
	local corner = clip:FindFirstChildOfClass("UICorner")
	local cornerTweens = corner and _G._nv_propertyTweens and _G._nv_propertyTweens[corner]
	if cornerTweens then
		for _, m in cornerTweens do pcall(function() m:Cancel() end) end
	end
	pill.revealClip[c] = nil
	if c.Parent == clip then
		local parent = clip.Parent
		c.AnchorPoint = Vector2.new(clip:GetAttribute("HomeAnchorX") or 0, clip:GetAttribute("HomeAnchorY") or 0)
		c.Size = restSize(c)
		c.ZIndex = clip.ZIndex
		c.Position = clip.Position
		if parent then c.Parent = parent end
	end
	clip:Destroy()
end
local PLATE_SKIP = {Surface = true, DarkGlow = true, DragHandle = true, ResizeCorner = true, ResizeSide = true, ResizeTop = true, NvPlate = true}
pill.revealPlate = setmetatable({}, {__mode = "k"})
pill.mountPlate = function(c)
	local plate = pill.revealPlate[c]
	local full = restSize(c)
	local deckKit = pill.kit
	if not (plate and plate.Parent == c) then
		plate = createInstance("Frame", {
			Name = "NvPlate",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = full,
			ZIndex = 4,
			Active = false,
			Parent = c,
		})
		local moving = {}
		for _, ch in c:GetChildren() do
			if ch:IsA("GuiObject") and ch ~= plate and not PLATE_SKIP[ch.Name] then
				moving[#moving + 1] = ch
			end
		end
		for i = 1, #moving do moving[i].Parent = plate end
		pill.revealPlate[c] = plate
		if not c:IsA("CanvasGroup") then c.ClipsDescendants = true end
		if deckKit and deckKit.adoptReflow then deckKit.adoptReflow(c, plate) end
	else
		for _, ch in c:GetChildren() do
			if ch:IsA("GuiObject") and ch ~= plate and not PLATE_SKIP[ch.Name] then ch.Parent = plate end
		end
	end
	plate.Size = full
	plate.AnchorPoint = Vector2.new(0.5, 0.5)
	plate.Position = UDim2.fromScale(0.5, 0.5)
	return plate
end
pill.restPlate = function(c)
	local plate = c and pill.revealPlate[c]
	if not (plate and plate.Parent == c) then return end
	plate.Size = UDim2.fromScale(1, 1)
	plate.Visible = true
end
pill.shadowFit = function(c, w, h, info)
	local sh = c:FindFirstChild("DarkGlow")
	if not sh then return end
	local full = restSize(c)
	local fw, fh = math.max(full.X.Offset, 1), math.max(full.Y.Offset, 1)
	local t = math.min(w / fw, h / fh)
	if t < 0 then t = 0 elseif t > 1 then t = 1 end
	local s = 0.4 + 0.6 * t
	local goal = {BlurRadius = UDim.new(0, 26 * s), Offset = UDim2.fromOffset(0, 10 * s)}
	if info then tween(sh, info, goal) else sh.BlurRadius = goal.BlurRadius sh.Offset = goal.Offset end
end
pill.restShadow = function(c)
	if not c then return end
	local sh = c:FindFirstChild("DarkGlow")
	if not sh then return end
	local live = _G._nv_propertyTweens and _G._nv_propertyTweens[sh]
	if live then
		for _, m in live do pcall(function() m:Cancel() end) end
	end
	sh.BlurRadius = UDim.new(0, 26)
	sh.Offset = UDim2.fromOffset(0, 10)
end
pill.finishReveal = function(c)
	if not c then return end
	pill.restPlate(c)
	pill.restShadow(c)
end
pill.holdReveal = function(c)
	if not c then return end
	c:SetAttribute("RevealGen", (c:GetAttribute("RevealGen") or 0) + 1)
	local live = _G._nv_propertyTweens and _G._nv_propertyTweens[c]
	if live then
		for _, m in live do pcall(function() m:Cancel() end) end
	end
	pill.unwrapReveal(c)
	if c.Parent then c.Size = restSize(c) end
	pill.restShadow(c)
end
pill.releaseReveal = function(c)
	pill.holdReveal(c)
	pill.restPlate(c)
end
pill.playReveal = function(c, size, pos, info, goalSize, goalPos, unwrapWhenDone, modeToken)
	if pill.revealClip[c] then pill.unwrapReveal(c) end
	if not c.Parent then return end
	pill.mountPlate(c)
	local gen = (c:GetAttribute("RevealGen") or 0) + 1
	c:SetAttribute("RevealGen", gen)
	local tracked = _G._nv_propertyTweens and _G._nv_propertyTweens[c]
	if tracked then
		for _, m in tracked do pcall(function() m:Cancel() end) end
	end
	local edge = unwrapWhenDone and 18 or 0
	if edge <= 0 then
		c.Size = size
		c.Position = pos
		pill.shadowFit(c, size.X.Offset, size.Y.Offset)
		pill.shadowFit(c, goalSize.X.Offset, goalSize.Y.Offset, info)
		tween(c, info, {Position = goalPos, Size = goalSize})
		return c
	end
	local gw, gh = goalSize.X.Offset, goalSize.Y.Offset
	pill.shadowFit(c, size.X.Offset, size.Y.Offset)
	pill.shadowFit(c, gw, gh, info)
	local ax, ay = c.AnchorPoint.X, c.AnchorPoint.Y
	local function place(alpha)
		local baseSize = size:Lerp(goalSize, alpha)
		local basePos = pos:Lerp(goalPos, alpha)
		local bw, bh = baseSize.X.Offset, baseSize.Y.Offset
		local remainW, remainH = gw - bw, gh - bh
		if remainW < 0 then remainW = 0 end
		if remainH < 0 then remainH = 0 end
		local addW = remainW * 0.45
		local addH = remainH * 0.45
		if addW > edge * 2 then addW = edge * 2 end
		if addH > edge * 2 then addH = edge * 2 end
		local w, h = bw + addW, bh + addH
		local left = basePos.X.Offset - ax * bw - addW * 0.5
		local top = basePos.Y.Offset - ay * bh - addH * 0.5
		c.Size = UDim2.fromOffset(w, h)
		c.Position = UDim2.new(basePos.X.Scale, left + ax * w, basePos.Y.Scale, top + ay * h)
		local plateNow = pill.revealPlate[c]
		if plateNow then
			local coverW = gw > 1 and bw / gw or 1
			local coverH = gh > 1 and bh / gh or 1
			local cover = coverW < coverH and coverW or coverH
			local was = plateNow.Visible
			plateNow.Visible = cover >= 0.86
			if plateNow.Visible and not was and _G._nv_reveal then _G._nv_reveal(plateNow, 0, 0) end
		end
	end
	place(0)
	local driver = createInstance("NumberValue", { Name = "NvRevealDrive", Value = 0, Parent = c })
	local tw = tweenService:Create(driver, info, { Value = 1 })
	if not tracked then
		tracked = {}
		_G._nv_propertyTweens[c] = tracked
	end
	tracked.NvDrive = tw
	local done = false
	local function settle(state)
		if done then return end
		done = true
		if tracked.NvDrive == tw then tracked.NvDrive = nil end
		_nvL.discard(driver)
		if state ~= Enum.PlaybackState.Completed then return end
		if c:GetAttribute("RevealGen") ~= gen or not c.Parent then return end
		if pill.deckMode ~= modeToken or not c.Visible then return end
		c.Size = goalSize
		c.Position = goalPos
		pill.finishReveal(c)
	end
	driver.Changed:Connect(function(v)
		if done or c:GetAttribute("RevealGen") ~= gen then return end
		place(v)
	end)
	tw.Completed:Connect(settle)
	tw:Play()
	return c
end
pill.cardFade = setmetatable({}, {__mode = "k"})
pill.playFade = function(c, target, info)
	local prev = pill.cardFade[c]
	if prev then pcall(function() prev:Cancel() end) pill.cardFade[c] = nil end
	if c:IsA("CanvasGroup") then
		if info and info.Time > 0 then
			local tw = tweenService:Create(c, info, {GroupTransparency = target})
			pill.cardFade[c] = tw
			tw:Play()
		else
			c.GroupTransparency = target
		end
	else
		tween(c, info or TweenInfo.new(0), {GroupTransparency = target})
		local sh = c:FindFirstChild("DarkGlow")
		if sh then
			local shade = _G._nv_glowT(sh, target >= 1 and 1 or 0.45)
			if info and info.Time > 0 then tween(sh, info, {Transparency = shade}) else sh.Transparency = shade end
		end
	end
end
pill.deckRise = function(cards, startDelay, opening, fromCards)
	local partners, used = {}, {}
	if fromCards then
		for _, c in cards do
			if not c:GetAttribute("Bare") then
				for _, o in fromCards do
					if not used[o] and pill.deckParent(o) == pill.deckParent(c) and not o:GetAttribute("Bare") then
						local host = pill.deckHost(o)
						partners[c] = {pos = host.Position, size = host.Size}
						used[o] = true
						break
					end
				end
			end
		end
	end
	local glide = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local order = {}
	for i = 1, #cards do order[i] = i end
	if opening then
		for i = #order, 2, -1 do
			local j = math.random(1, i)
			order[i], order[j] = order[j], order[i]
		end
	end
	for n, c in cards do
		local rest, size = pill.restOf(c), restSize(c)
		local d = startDelay + math.min((order[n] - 1) * (opening and 0.04 or 0.018), opening and 0.22 or 0.12)
		pill.sinkUnwrap(c)
		c.Visible = true
		if c:GetAttribute("Bare") then
			pill.setFade(c, 1)
		elseif c:IsA("CanvasGroup") then
			pill.setFade(c, 0)
			c.GroupTransparency = 1
		else
			pill.setFade(c, 1)
		end
		local myMode = pill.deckMode
		if c:GetAttribute("Bare") then
			c.Size = size
			c.Position = rest + UDim2.fromOffset(0, opening and 14 or 6)
			tween(c, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, d), {Position = rest})
			pill.playFade(c, 0, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, d))
		else
			local anchor = pill.deckAnchor(c)
			local parent = pill.deckParent(c)
			local info
			local startSize, startPos
			if opening then
				local dock = pill.dockLocal(parent)
				startSize = UDim2.fromOffset(120, 44)
				startPos = dock + UDim2.fromOffset((anchor.X - 0.5) * 120, (anchor.Y - 0.5) * 44)
				info = TweenInfo.new(0.56, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, d)
				pill.playFade(c, 0, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, d))
			elseif partners[c] then
				startSize = partners[c].size
				startPos = partners[c].pos
				info = glide
				pill.playFade(c, 0, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			else
				startSize = UDim2.fromOffset(size.X.Offset * 0.96, size.Y.Offset * 0.96)
				startPos = rest
				info = glide
				pill.playFade(c, 0, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, d))
			end
			pill.playReveal(c, startSize, startPos, info, size, rest, true, myMode)
		end
		task.delay(d + 0.75, function()
			if pill.deckMode ~= myMode or not c.Visible or not c.Parent then return end
			if c.ZIndex >= 40 then return end
			local live = _G._nv_propertyTweens and _G._nv_propertyTweens[c]
			if live then
				for _, m in live do
					local st = m.PlaybackState
					if st == Enum.PlaybackState.Playing or st == Enum.PlaybackState.Delayed then return end
				end
			end
			local goalSize, goalPos = restSize(c), pill.restOf(c)
			if pill.revealPlate[c] and (c.Size ~= goalSize or c.Position ~= goalPos) then
				pill.playReveal(c, c.Size, c.Position, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goalSize, goalPos, true, myMode)
			elseif c.Size ~= goalSize or c.Position ~= goalPos then
				tween(c, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = goalSize, Position = goalPos})
			elseif pill.revealPlate[c] then
				pill.finishReveal(c)
			end
			if c:IsA("CanvasGroup") and c.GroupTransparency > 0.01 then c.GroupTransparency = 0 end
			pill.setFade(c, 0)
		end)
	end
end
pill.sinkGroups = setmetatable({}, {__mode = "k"})
pill.sinkOwn = setmetatable({}, {__mode = "k"})
pill.sinkUnwrap = function(c)
	local group = pill.sinkGroups[c]
	if not group then return end
	pill.sinkGroups[c] = nil
	for _, ch in group:GetChildren() do
		if ch:IsA("GuiObject") then ch.Parent = c end
	end
	group:Destroy()
	local own = pill.sinkOwn[c]
	pill.sinkOwn[c] = nil
	for _, item in own or {} do
		item.tween:Cancel()
		item.inst[item.prop] = item.base
	end
end
pill.sinkFade = function(c, info)
	if c:IsA("CanvasGroup") then
		pill.playFade(c, 1, info)
		return
	end
	pill.sinkUnwrap(c)
	local group = createInstance("CanvasGroup", {
		Name = "NvSink",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Active = false,
	})
	group:SetAttribute("NvNoTone", true)
	local corner = c:FindFirstChildOfClass("UICorner")
	if corner then createInstance("UICorner", { Parent = group, CornerRadius = corner.CornerRadius }) end
	local moving = {}
	for _, ch in c:GetChildren() do
		if ch:IsA("GuiObject") then moving[#moving + 1] = ch end
	end
	group.Parent = c
	for _, ch in moving do ch.Parent = group end
	pill.sinkGroups[c] = group
	tweenService:Create(group, info, {GroupTransparency = 1}):Play()
	local own = {}
	local function fadeOwn(inst, prop)
		local base = inst[prop]
		if base >= 1 then return end
		local tw = tweenService:Create(inst, info, {[prop] = 1})
		own[#own + 1] = {inst = inst, prop = prop, base = base, tween = tw}
		tw:Play()
	end
	fadeOwn(c, "BackgroundTransparency")
	for _, ch in c:GetChildren() do
		if ch:IsA("UIStroke") or (ch.ClassName == "UIShadow" and ch.Name ~= "DarkGlow") then fadeOwn(ch, "Transparency") end
	end
	pill.sinkOwn[c] = own
	local sh = c:FindFirstChild("DarkGlow")
	if sh then tween(sh, info, {Transparency = 1}) end
end
pill.deckSink = function(cards, mode, toDock)
	for n, c in cards do
		local rest = pill.restOf(c)
		if not toDock then
			pill.sinkFade(c, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		elseif c:GetAttribute("Bare") then
			local info = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			tween(c, info, {Position = rest + UDim2.fromOffset(0, 10)})
			pill.sinkFade(c, info)
		else
			local info = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.In, 0, false, (n - 1) * 0.012)
			local anchor = pill.deckAnchor(c)
			local dock = pill.dockLocal(pill.deckParent(c))
			local w, h = c:GetAttribute("RestW") or c.Size.X.Offset, c:GetAttribute("RestH") or c.Size.Y.Offset
			local host = pill.deckHost(c)
			local targetSize = UDim2.fromOffset(w * 0.6, h * 0.6)
			local target = rest:Lerp(dock + UDim2.fromOffset((anchor.X - 0.5) * w * 0.6, (anchor.Y - 0.5) * h * 0.6), 0.45)
			pill.playReveal(c, host.Size, host.Position, info, targetSize, target, false, mode)
			pill.sinkFade(c, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, info.DelayTime + info.Time * 0.55))
		end
	end
	task.delay(toDock and 0.46 or 0.16, function()
		if pill.deckMode == mode then return end
		for _, c in cards do
			pill.sinkUnwrap(c)
			local prev = pill.cardFade[c]
			if prev then pcall(function() prev:Cancel() end) pill.cardFade[c] = nil end
			c.Visible = false
			pill.unwrapReveal(c)
			if c:GetAttribute("RestW") then c.Size = UDim2.fromOffset(c:GetAttribute("RestW"), c:GetAttribute("RestH")) end
			pill.finishReveal(c)
			c.Position = pill.restOf(c)
			if c:IsA("CanvasGroup") then c.GroupTransparency = 0 end
		end
		if mode == "panel" and pill.deckMode ~= "panel" then contentArea.Visible = false end
	end)
end
pill.showDeck = function(instant)
	local want = pill.expanded and _nvL.wrap.Visible and ((pill.decks and pill.decks[_nvL.activeIndex]) and _nvL.activeIndex or "panel") or nil
	if want == pill.deckMode and not instant then return end
	local old = pill.deckMode
	pill.deckMode = want
	if instant then
		if want and pill.prepareDeck then pill.prepareDeck(want) end
		local modes = {"panel"}
		for key in pill.decks or {} do modes[#modes + 1] = key end
		for _, mode in modes do
			for _, c in pill.deckCards(mode) do
				pill.sinkUnwrap(c)
				if pill.releaseReveal then pill.releaseReveal(c) end
				c.Visible = mode == want
				local goals = {GroupTransparency = mode == want and 0 or 1, Position = pill.restOf(c)}
				if c:GetAttribute("RestW") then goals.Size = UDim2.fromOffset(c:GetAttribute("RestW"), c:GetAttribute("RestH")) end
				if not c:IsA("CanvasGroup") and not c:GetAttribute("NvFade") then goals.GroupTransparency = nil end
				pill.snap(c, goals)
				pill.shadowTo(c, mode == want and 0.45 or 1)
				pill.rimTo(c, mode == want and 0 or 1)
			end
		end
		contentArea.Visible = want == "panel"
		if want and pill.deckRefresh and pill.deckRefresh[want] then pcall(pill.deckRefresh[want]) end
		return
	end
	if want and pill.prepareDeck then pill.prepareDeck(want) end
	if pill.paintReset then task.defer(pill.paintReset) end
	local outgoing = old and pill.deckCards(old) or nil
	if old then pill.deckSink(outgoing, old, want == nil) end
	if want == "panel" then
		contentArea.Visible = true
		if _G._nv_cascade then
			for _, frame in contentArea:GetChildren() do
				if frame:IsA("GuiObject") and frame.Visible and frame.Name:match("^Content_") then
					pcall(_G._nv_cascade, frame, {delay = 0.12, step = 0.04})
				end
			end
		end
	elseif want and pill.deckRefresh and pill.deckRefresh[want] then
		pcall(pill.deckRefresh[want])
	end
	if want then pill.deckRise(pill.deckCards(want), 0, old == nil, outgoing) end
end
pill.setExpanded = function(expanded, instant)
	if expanded and _nvL.wrap and not _nvL.wrap.Visible then expanded = false end
	pill.expanded = expanded
	pill.token += 1
	if pill.paintReset then task.defer(pill.paintReset) end
	_nvL.wrap:SetAttribute("Expanded", expanded)
	if pill.paintNavigation then pill.paintNavigation(instant) end
	local shadeGoal = {BackgroundTransparency = expanded and 0 or 1}
	local clockGoal = {GroupTransparency = expanded and 0 or 1}
	if pill.shade then
		tween(pill.shade, TweenInfo.new(instant and 0 or (expanded and 0.45 or 0.3), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), shadeGoal)
	end
	if pill.paintMenuWall then pill.paintMenuWall() end
	if pill.paintScene then pill.paintScene() end
	if pill.clock then
		pill.clock.Visible = true
		if instant then pill.clock.GroupTransparency = clockGoal.GroupTransparency pill.clock.Visible = expanded
		else
			local t = tween(pill.clock, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, expanded and 0.15 or 0), clockGoal)
			local token = pill.token
			if t and not expanded then t.Completed:Connect(function() if token == pill.token then pill.clock.Visible = false end end) end
		end
	end
	pill.showDeck(instant)
end
pill.dock = {pad = 6, h = 40, w = 40, gap = 2}
pill.tabList = function()
 local list = {}
 for _, i in _nvL.tabOrder do
  if _nvL.navIcons[i] and not _nvL.tabHidden[i] then list[#list + 1] = i end
 end
 return list
end
_nvL.tabHiddenList = function()
 local list = {}
 for i = 1, 7 do
  if _nvL.tabHidden[i] then list[#list + 1] = i end
 end
 return list
end
_nvL.firstTab = function()
 local start = _nvL.startTab
 if start >= 1 and not _nvL.tabHidden[start] then return start end
 return pill.tabList()[1] or 6
end
pill.paintNavigation = function(instant)
 local motion = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local x, selX, selW, actX = pill.dock.pad, nil, nil, nil
 for i, ref in _nvL.navIcons do ref.button.Visible = not _nvL.tabHidden[i] end
 for _, i in pill.tabList() do
  local ref = _nvL.navIcons[i]
  local selected = i == _nvL.activeIndex and pill.expanded
  local w = selected and ref.wide or pill.dock.w
  if ref.layoutTween then ref.layoutTween:Cancel() end
  local goal = {Size = UDim2.fromOffset(w, pill.dock.h), Position = UDim2.fromOffset(x, pill.dock.pad)}
  if instant then ref.button.Size = goal.Size ref.button.Position = goal.Position
  else ref.layoutTween = tween(ref.button, motion, goal) end
  if selected then selX, selW = x, w end
  if i == _nvL.activeIndex then actX = x end
  ref.select(selected, instant)
  if not _nvL.wrap.Visible and ref.reset then ref.reset() end
  x = x + w + pill.dock.gap
 end
 local barSize = UDim2.fromOffset(x - pill.dock.gap + pill.dock.pad, pill.closedH)
 if pill.barTween then pill.barTween:Cancel() end
 if instant then _nvL.wrap.Size = barSize else pill.barTween = tween(_nvL.wrap, motion, {Size = barSize}) end
 navbar.Size = UDim2.fromScale(1, 1)
 local ind = pill.indicator
 if not ind then return end
 if pill.indicatorTween then pill.indicatorTween:Cancel() end
 local fade = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
 local rim = pill.indicatorRim
 if selX then
  local goal = {Position = UDim2.fromOffset(selX, pill.dock.pad), Size = UDim2.fromOffset(selW, pill.dock.h), BackgroundTransparency = 0}
  if instant or ind.BackgroundTransparency > 0.99 then
   pill.snap(ind, {Position = goal.Position, Size = UDim2.fromOffset(pill.dock.w, pill.dock.h)})
   if instant then
    pill.snap(ind, goal)
    if rim then rim.Transparency = 0 end
    return
   end
  end
  pill.indicatorTween = tween(ind, motion, goal)
  if rim then tween(rim, motion, {Transparency = 0}) end
 else
  local shape = {Size = UDim2.fromOffset(pill.dock.w, pill.dock.h)}
  if actX then shape.Position = UDim2.fromOffset(actX, pill.dock.pad) end
  if instant then
   shape.BackgroundTransparency = 1
   pill.snap(ind, shape)
   if rim then rim.Transparency = 1 end
  else
   tween(ind, motion, shape)
   pill.indicatorTween = tween(ind, fade, {BackgroundTransparency = 1})
   if rim then tween(rim, fade, {Transparency = 1}) end
  end
 end
end
_G._nv_collapsePill = function(instant)
	if not pill.expanded then return false end
	pill.setExpanded(false, instant)
	hideMusicCover()
	return true
end
pill.fadeTok = 0
pill.fadeShot = function()
	local shot = {}
	local function take(o)
		local props = {}
		if o:IsA("GuiObject") then props.BackgroundTransparency = o.BackgroundTransparency end
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then props.ImageTransparency = o.ImageTransparency end
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then props.TextTransparency = o.TextTransparency end
		if o:IsA("UIStroke") or (o.ClassName == "UIShadow" and o.Name ~= "AccentGlow") then props.Transparency = o.Transparency end
		if _nvAny(props) then shot[o] = props end
	end
	take(_nvL.wrap)
	for _, d in _nvL.wrap:GetDescendants() do take(d) end
	return shot
end
pill.fadeWrap = function(show, info)
	if not pill.fadeSnap then pill.fadeSnap = pill.fadeShot() end
	for o, props in pill.fadeSnap do
		if o.Parent then
			local goal = {}
			for k, v in props do goal[k] = show and v or 1 end
			pcall(tween, o, info, goal)
		end
	end
end
pill.endFade = function()
	local shot = pill.fadeSnap
	pill.fadeSnap = nil
	pill.snap(_wrapUIScale, {Scale = _G._getScale()})
	if not shot then return end
	for o, props in shot do
		if o.Parent then pill.snap(o, props) end
	end
end
pill.popIn = function(tok)
	local base = _G._getScale()
	pill.fadeSnap = pill.fadeShot()
	for o, props in pill.fadeSnap do
		local hidden = {}
		for k in props do hidden[k] = 1 end
		pill.snap(o, hidden)
	end
	pill.snap(_wrapUIScale, {Scale = base * 0.86})
	pill.fadeWrap(true, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
	tween(_wrapUIScale, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = base})
	task.delay(0.4, function()
		if tok == pill.fadeTok then pill.fadeSnap = nil end
	end)
end
pill.popOut = function(tok)
	local open = pill.expanded
	if open then pill.setExpanded(false) end
	task.delay(open and 0.14 or 0, function()
		if tok ~= pill.fadeTok then return end
		local info = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		pill.fadeWrap(false, info)
		tween(_wrapUIScale, info, {Scale = _G._getScale() * 0.82})
		task.delay(0.24, function()
			if tok ~= pill.fadeTok then return end
			_nvL.wrap.Visible = false
			pill.endFade()
			pill.setExpanded(false, true)
		end)
	end)
end
_G._nv_setWrapVisible = function(visible, instant)
	if visible and (_G._nvDiscordHoldUi or _G._nv_bootHold) then return end
	if not _nvL.wrap or not _nvL.wrap.Parent then return end
	_G._nv_menuShown = visible and true or false
	_nvL.isOpen = visible and true or false
	if _G._nv_previewVisibility then _G._nv_previewVisibility(visible)end
	pill.hoverToken += 1
	pill.fadeTok += 1
	local tok = pill.fadeTok
	if not visible then
		if instant or not _nvL.wrap.Visible then
			pill.endFade()
			pill.setExpanded(false, true)
			_nvL.wrap.Visible = false
		else
			pill.popOut(tok)
		end
	else
		local hidden = not _nvL.wrap.Visible
		pill.endFade()
		_nvL.wrap.Visible = true
		pill.clampPosition()
		if hidden and not instant then pill.popIn(tok) end
		task.defer(function()
			if _nvL.wrap.Visible and not pill.expanded and type(_nvL.setActiveTab) == "function" then
				pcall(_nvL.setActiveTab, (_nvL._savedTabIndex and _nvL._savedTabIndex > 0) and _nvL._savedTabIndex or 1, true)
			end
		end)
	end
end
_G._nv_applyAutoHideNavbar = function(enabled)
	_nvL.autoHideNavbar = enabled and true or false
	pill.hoverToken += 1
end
_nvL.wrap.MouseEnter:Connect(function() pill.hoverToken += 1 end)
pill.armIdleCollapse = function()
	pill.hoverToken += 1
	local token = pill.hoverToken
	if _isMobile or not _nvL.autoHideNavbar then return end
	task.delay(5.3, function()
		if token ~= pill.hoverToken or not _nvL.autoHideNavbar or not _nvL.wrap.Visible then return end
		if pill.dragging or userInputService:GetFocusedTextBox() then return end
		_G._nv_collapsePill()
	end)
end
_nvL.wrap.MouseLeave:Connect(pill.armIdleCollapse)
contentPanel.MouseEnter:Connect(function() pill.hoverToken += 1 end)
contentPanel.MouseLeave:Connect(pill.armIdleCollapse)
do
 local textService = game:GetService("TextService")
 local ICON_OFF, ICON_HOVER, ICON_ON = Color3.fromRGB(150, 150, 156), Color3.fromRGB(235, 235, 238), Color3.fromRGB(242, 242, 244)
 local LABELS = {Playerlist = "Players"}
 local quick = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local slide = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local ind = createInstance("Frame", {
 	Parent = navbar,
 	Name = "Capsule",
 	BackgroundColor3 = Color3.new(1, 1, 1),
 	BackgroundTransparency = 1,
 	BorderSizePixel = 0,
 	Size = UDim2.fromOffset(pill.dock.w, pill.dock.h),
 	Position = UDim2.fromOffset(pill.dock.pad, pill.dock.pad),
 	ZIndex = 52,
 })
 createInstance("UICorner", { Parent = ind, CornerRadius = UDim.new(1, 0) })
 local indGrad = createInstance("UIGradient", {
 	Parent = ind,
 	Rotation = 90,
 	Color = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35)),
 })
 local indRim = createInstance("UIStroke", {
 	Parent = ind,
 	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
 	Color = Color3.new(1, 1, 1),
 	Thickness = 1,
 	Transparency = 1,
 })
 pcall(function() indRim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
 createInstance("UIGradient", {
 	Parent = indRim,
 	Rotation = 90,
 	Transparency = NumberSequence.new({
 		NumberSequenceKeypoint.new(0, 0.86),
 		NumberSequenceKeypoint.new(0.4, 0.96),
 		NumberSequenceKeypoint.new(1, 0.97),
 	}),
 })
 if _G._nv_tone then _G._nv_tone(indGrad, indRim) end
 pill.indicator = ind
 pill.indicatorRim = indRim
 local x = pill.dock.pad
 for i, d in ICONS do
  local label = LABELS[d.name] or d.name
  local textW = textService:GetTextSize(label, 12, Enum.Font.GothamBold, Vector2.new(300, 20)).X
  if _G._nv_i18n then
   local translated = _G._nv_i18n.t(label)
   if translated ~= label then
    local tw = textService:GetTextSize(translated, 12, Enum.Font.GothamBold, Vector2.new(300, 20)).X
    if tw > textW then textW = tw end
   end
  end
  local item = createInstance("TextButton", {
  	Parent = navbar,
  	Name = d.name,
  	Text = "",
  	AutoButtonColor = false,
  	Position = UDim2.fromOffset(x, pill.dock.pad),
  	Size = UDim2.fromOffset(pill.dock.w, pill.dock.h),
  	BackgroundColor3 = Color3.new(1, 1, 1),
  	BackgroundTransparency = 1,
  	BorderSizePixel = 0,
  	ZIndex = 53,
  	ClipsDescendants = true,
  })
  createInstance("UICorner", { Parent = item, CornerRadius = UDim.new(1, 0) })
  if _G._nv_toneFill then _G._nv_toneFill(item, 0.45) end
  local img = createInstance("ImageLabel", {
  	Parent = item,
  	BackgroundTransparency = 1,
  	AnchorPoint = Vector2.new(0.5, 0.5),
  	Position = UDim2.fromOffset(pill.dock.w / 2, pill.dock.h / 2),
  	Size = UDim2.fromOffset(20, 20),
  	ImageColor3 = ICON_OFF,
  })
  img:SetAttribute("NvNoTone", true)
  _G._nv_lazyFluent(img, ({"home", "apps", "people", "note", "code", "settings", "sparkle"})[i] or "apps")
  img.ScaleType = Enum.ScaleType.Fit img.ZIndex = 54
  local name = createInstance("TextLabel", {
  	Parent = item,
  	BackgroundTransparency = 1,
  	Font = Enum.Font.GothamBold,
  	TextSize = 12,
  	Text = label,
  	TextColor3 = ICON_ON,
  	TextTransparency = 1,
  	TextXAlignment = Enum.TextXAlignment.Left,
  	AnchorPoint = Vector2.new(0, 0.5),
  	Position = UDim2.new(0, 36, 0.5, 0),
  	Size = UDim2.fromOffset(textW + 4, 16),
  	ZIndex = 54,
  })
  local selected, hovered, focused = false, false, false
  local animations = {}
  local function animate(key, obj, info, goal, instant)
   if animations[key] then animations[key]:Cancel() end
   if instant then
    local tracked = _G._nv_propertyTweens[obj]
    if tracked then
     for prop in goal do
      local previous = tracked[prop]
      if previous then
       pcall(function() previous:Cancel() end)
       for trackedProperty, trackedTween in tracked do
        if trackedTween == previous then tracked[trackedProperty] = nil end
       end
      end
     end
    end
    for prop, value in goal do obj[prop] = value end
   else animations[key] = tween(obj, info, goal) end
  end
  local function paint(instant)
   local over = (hovered or focused) and not selected
   animate("fill", item, quick, {BackgroundTransparency = over and 0.92 or 1}, instant)
   animate("icon", img, quick, {ImageColor3 = selected and ICON_ON or (over and ICON_HOVER or ICON_OFF)}, instant)
   animate("iconPos", img, slide, {Position = UDim2.fromOffset(selected and 24 or pill.dock.w / 2, pill.dock.h / 2)}, instant)
   animate("name", name, TweenInfo.new(selected and 0.3 or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, selected and 0.08 or 0), {TextTransparency = selected and 0 or 1}, instant)
  end
  item.MouseEnter:Connect(function() hovered = true; paint() end)
  item.MouseLeave:Connect(function() hovered = false; paint() end)
  item.SelectionGained:Connect(function() focused = true; paint() end)
  item.SelectionLost:Connect(function() focused = false; paint() end)
  if _G._nv_pressable then pcall(_G._nv_pressable, item, 0.94) end
  item.Activated:Connect(function()
   if os.clock() - (pill.tabAt or 0) < 0.25 then return end
   pill.tabAt = os.clock()
   if _nvL.activeIndex == i and pill.expanded then _G._nv_collapsePill() else _nvL.setActiveTab(i, true) end
  end)
  _nvL.navIcons[i] = {button = item, img = img, wide = 14 + 20 + 6 + textW + 16,
   select = function(on, instant) selected = on; paint(instant) end,
   reset = function() hovered = false; focused = false; paint(true) end}
  paint(true)
  x += pill.dock.w + pill.dock.gap
 end
end
pill.paintNavigation(true)


;
(function()
return require("./deckShell")({
	C = C,
	_isMobile = _isMobile,
	_nvL = _nvL,
	createInstance = createInstance,
	pill = pill,
	runService = runService,
	saveSettings = saveSettings,
	tween = tween,
	userInputService = userInputService,
	wrapSg = wrapSg,
})
end)()

;
(function()
return require("./assistant")()
end)()

;
(function()
return require("./themeScene")({
	createInstance = createInstance,
	pill = pill,
	runService = runService,
	tween = tween,
	wrapSg = wrapSg,
})
end)()

;
(function()
return require("./wavesFx")({
	createInstance = createInstance,
	pill = pill,
	runService = runService,
	wrapSg = wrapSg,
})
end)()

;
(function()
return require("../decks/home")({
	C = C,
	_nvL = _nvL,
	createInstance = createInstance,
	pill = pill,
	players = players,
	wrapSg = wrapSg,
})
end)()

;
xpcall(function()
return require("./widgets")({
	C = C,
	_nvL = _nvL,
	createInstance = createInstance,
	pill = pill,
	players = players,
	runService = runService,
	tween = tween,
	userInputService = userInputService,
	wrapSg = wrapSg,
})
end, function(err) warn("Yunk widgets: " .. tostring(err)) end)
do
	local queued, opened, busy = {}, {}, {}
	local function warmPanel(idx)
		if _tabBuilt[idx] or not builders[idx] then return end
		if not contentFrames[idx] or not contentFrames[idx].Parent then
			_nv_createTabFrame(idx, false)
		end
		_nv_ensureTabBuilt(idx)
		local cf = contentFrames[idx]
		if cf and _nvL.activeIndex ~= idx then cf.Visible = false end
	end
	_G._nv_buildTab = function(idx)
		if type(idx) ~= "number" or idx <= 1 then return true end
		if busy[idx] then return false end
		opened[idx] = true
		busy[idx] = true
		local job = queued[idx]
		queued[idx] = nil
		if job then
			local ok, err = pcall(job)
			if not ok then warn("Yunk: tab " .. tostring(idx) .. " failed to load: " .. tostring(err)) end
		end
		pcall(warmPanel, idx)
		busy[idx] = false
		if (job or pill.deckMode ~= idx) and pill.expanded and _nvL.activeIndex == idx and pill.showDeck then pcall(pill.showDeck, true) end
		return true
	end
	_G._nv_queueTab = function(idx, job)
		if type(job) ~= "function" then return end
		if type(idx) ~= "number" or idx <= 1 or opened[idx] then
			local ok, err = pcall(job)
			if not ok then warn("Yunk: tab " .. tostring(idx) .. " failed to load: " .. tostring(err)) end
			if type(idx) == "number" and idx > 1 and _nvL.activeIndex == idx and pill.showDeck then pcall(pill.showDeck, true) end
			return
		end
		queued[idx] = job
	end
	task.spawn(function()
		while not _G._nv_homeReady and _nvL.wrap and _nvL.wrap.Parent do
			task.wait(0.05)
		end
		for idx = 2, #ICONS do
			if not (_nvL.wrap and _nvL.wrap.Parent) then break end
			if not opened[idx] then
				local spins = 0
				while not builders[idx] and not opened[idx] and _nvL.wrap.Parent and spins < 400 do
					spins += 1
					task.wait(0.05)
				end
				if _nvL.wrap and _nvL.wrap.Parent and not opened[idx] then _G._nv_buildTab(idx) end
			end
			task.wait()
		end
	end)
end

;
(function()
return require("../decks/commands")({
	C = C,
	_nvClear = _nvClear,
	_nvL = _nvL,
	createInstance = createInstance,
	pill = pill,
	players = players,
	tween = tween,
	tweenService = tweenService,
	userInputService = userInputService,
	wrapSg = wrapSg,
})
end)()
_G._nvNavTabSoundId = "rbxassetid://1180994874"
_G._nvOpenSoundId = "rbxassetid://255881176"
_G._nv_playOpenSound = function(closing)
	local snd = createInstance("Sound", {
		Name = closing and "NV_Close" or "NV_Open",
		SoundId = _G._nvOpenSoundId,
		Volume = 0.8,
		PlaybackSpeed = closing and 0.7 or 0.9,
		Parent = game:GetService("SoundService"),
	})
	pcall(function() snd:Play() end)
	game:GetService("Debris"):AddItem(snd, 3)
end
_G._nvEnsureNavTabSound = function(play)
	if not play then return end
	local snd = _G._nvNavTabSound
	if not (snd and snd.Parent) then
		snd = createInstance("Sound", { Name = "NV_NavTab", Volume = 0.8, SoundId = _G._nvNavTabSoundId, Parent = game:GetService("SoundService") })
		_G._nvNavTabSound = snd
	end
	snd.TimePosition = 0
	pcall(function() snd:Play() end)
end
_G._nvCmdClickSoundUrl = "https://pomf2.lain.la/f/fw30ngxi.mp3"
task.spawn(function()
	pcall(function()
		local file = "Yunk/sfx_forward.mp3"
		if not isfile(file) then
			if not isfolder("Yunk") then makefolder("Yunk") end
			local body = _nvL._nvHttpGet and _nvL._nvHttpGet(_G._nvCmdClickSoundUrl, { minLen = 1024, retries = 2, retryDelay = 0.6 })
			if type(body) ~= "string" or #body < 1024 then return end
			writefile(file, body)
		end
		_G._nvCmdClickSound = createInstance("Sound", { Name = "NV_CmdClick", Volume = 0.015, SoundId = getcustomasset(file), Parent = game:GetService("SoundService") })
	end)
end)
_G._nvPlayCmdClick = function()
	local snd = _G._nvCmdClickSound
	if not (snd and snd.Parent) then return end
	snd.TimePosition = 0
	pcall(function() snd:Play() end)
end
pill.tabsChanged = function()
	saveSettings()
	if _G._nv_settingsRefresh then task.defer(_G._nv_settingsRefresh) end
end
_G._nv_tabs = {
	state = function() return _nvL.tabOrder, _nvL.tabHidden, _nvL.startTab end,
	name = function(idx) return ICONS[idx] and (ICONS[idx].name == "Playerlist" and "Players" or ICONS[idx].name) or "" end,
	move = function(idx, by)
		local at = table.find(_nvL.tabOrder, idx)
		local to = at and at + by
		if not to or to < 1 or to > #_nvL.tabOrder then return end
		_nvL.tabOrder[at], _nvL.tabOrder[to] = _nvL.tabOrder[to], _nvL.tabOrder[at]
		pill.paintNavigation(false)
		pill.tabsChanged()
	end,
	hide = function(idx, on)
		if idx == 6 or not ICONS[idx] then return end
		_nvL.tabHidden[idx] = on and true or nil
		if on and _nvL.startTab == idx then _nvL.startTab = 0 end
		if on and _nvL.activeIndex == idx then _nvL.setActiveTab(6, true) else pill.paintNavigation(false) end
		pill.tabsChanged()
	end,
	open = function(idx)
		if not ICONS[idx] then return end
		if not _nvL.wrap.Visible and _G._nv_setWrapVisible then _G._nv_setWrapVisible(true) end
		_nvL.setActiveTab(idx, true)
	end,
	start = function(idx)
		_nvL.startTab = (_nvL.startTab == idx or _nvL.tabHidden[idx]) and 0 or idx
		pill.tabsChanged()
	end,
}
_nvL.cardHiddenList = function()
	local list = {}
	for key in _nvL.cardHidden do list[#list + 1] = key end
	table.sort(list)
	return list
end
_G._nv_panels = {
	list = function(idx)
		local out = {}
		if idx == 6 or not ICONS[idx] then return out end
		if idx ~= 1 and _G._nv_buildTab then pcall(_G._nv_buildTab, idx) end
		for _, c in (pill.decks and pill.decks[idx]) or {} do
			if typeof(c) == "Instance" and c.Name ~= "Title" and string.sub(c.Name, 1, 7) ~= "Widget_" then
				out[#out + 1] = {name = c.Name, hidden = _nvL.cardHidden[idx .. ":" .. c.Name] == true}
			end
		end
		return out
	end,
	hide = function(idx, name, on)
		if idx == 6 or not ICONS[idx] or type(name) ~= "string" or name == "Title" then return end
		_nvL.cardHidden[idx .. ":" .. name] = on and true or nil
		if pill.deckMode == idx then
			for _, c in (pill.decks and pill.decks[idx]) or {} do
				if typeof(c) == "Instance" and c.Name == name then
					if on then c.Visible = false else pill.deckRise({c}, 0, false) end
				end
			end
		end
		pill.tabsChanged()
	end,
}
userInputService.InputBegan:Connect(function(input, typing)
	if typing or not pill.expanded or input.UserInputType ~= Enum.UserInputType.Keyboard or userInputService:GetFocusedTextBox() then return end
	local idx = pill.tabList()[input.KeyCode.Value - Enum.KeyCode.One.Value + 1]
	if not idx or idx == _nvL.activeIndex or os.clock() - (pill.tabAt or 0) < 0.25 then return end
	pill.tabAt = os.clock()
	_nvL.setActiveTab(idx, true)
end)
_nvL.setActiveTab = function(idx, anim)
	if _G._nvDiscordHoldUi then return end
	if not ICONS[idx] then return end
	local deckReady = true
	if idx ~= 1 and _G._nv_buildTab then
		local ok, result = pcall(_G._nv_buildTab, idx)
		deckReady = ok and result ~= false
	end
	local changed = _nvL.activeIndex ~= idx
	if changed and _nvL.activeIndex ~= 0 and anim ~= false then pcall(_G._nvEnsureNavTabSound, true) end
	_nvL.activeIndex = idx
	_nvL._savedTabIndex = idx
	pill.paintNavigation(anim == false)
	_nvL.showTab(idx, false)
	if not deckReady then
		if not pill.expanded then
			pill.expanded = true
			if _nvL.wrap then _nvL.wrap:SetAttribute("Expanded", true) end
			if pill.paintNavigation then pill.paintNavigation(anim == false) end
		elseif pill.deckMode and pill.deckMode ~= idx and pill.deckSink then
			pill.deckSink(pill.deckCards(pill.deckMode), pill.deckMode, false)
			pill.deckMode = nil
		end
		return
	end
	if not pill.expanded then
		pill.setExpanded(true, anim == false)
	else
		pill.showDeck()
	end
end
_nvL.wrap:GetPropertyChangedSignal("Visible"):Connect(function()
	if _nvL.wrap.Visible then
		pill.paintNavigation(true)
	else
		pill.setExpanded(false, true)
		if pill.shade then pcall(function() tween(pill.shade, TweenInfo.new(0), {BackgroundTransparency = 1}) end) end
		if pill.menuWall then pcall(function() tween(pill.menuWall, TweenInfo.new(0), {ImageTransparency = 1}) end) end
		if pill.decks then
			for _, deck in pill.decks do
				for _, c in deck do
					c.Visible = false
					pcall(function() pill.shadowTo(c, 1, TweenInfo.new(0.05)) end)
				end
			end
		end
		local toDrop = {}
		for i in contentFrames do toDrop[#toDrop + 1] = i end
		for _, i in toDrop do _nvL._nv_unloadTab(i) end
		_nvL.activeIndex = 0
	end
end)
do
 local pointer, origin, startPosition
 local connections={}
 local function stop()pointer=nil;origin=nil;startPosition=nil;pill.dragging=false end
 local function begin(input)
  if not _nvL.wrap.Visible or (_cs and _cs._nvDragOwner) then return end
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  pointer=input;origin=Vector2.new(input.Position.X,input.Position.Y)startPosition=_nvL.wrap.Position
  pill.dragging=true;pill.hoverToken+=1
 end
 local function move(input)
  if not pointer or not _nvL.wrap.Visible then return end
  if pointer.UserInputType==Enum.UserInputType.Touch then
   if input~=pointer then return end
  elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
  local delta=Vector2.new(input.Position.X,input.Position.Y)-origin
  _nvL.wrap.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+delta.X,startPosition.Y.Scale,startPosition.Y.Offset+delta.Y)
  pill.clampPosition()
 end
 for _,handle in {pill.dragHandle} do
  table.insert(connections,handle.InputBegan:Connect(begin))
 end
 table.insert(connections,userInputService.InputChanged:Connect(move))
 table.insert(connections,userInputService.InputEnded:Connect(function(input)
  if input==pointer or (pointer and pointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1)then stop()end
 end))
 table.insert(connections,userInputService.WindowFocusReleased:Connect(stop))
 table.insert(connections,_nvL.wrap:GetPropertyChangedSignal('Visible'):Connect(function()if not _nvL.wrap.Visible then stop()end end))
 _nvL.wrap.Destroying:Connect(function()stop();for _,c in connections do c:Disconnect()end end)
end
end
