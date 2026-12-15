return function(env, pnl)
local _fixedPanels = env._fixedPanels
local _nvL = env._nvL
local screen = env.screen
	if not pnl or not pnl.Parent then return end
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize
	local vpX = tonumber(vp and vp.X) or 1280
	local vpY = tonumber(vp and vp.Y) or 720
	if vpX < 1 or vpY < 1 then return end
	local MARGIN = 22
	local TOP = 36
	local GAP = 10
	local us = pnl:FindFirstChildOfClass("UIScale")
	local sc = tonumber(us and us.Scale) or tonumber(_G._getScale and _G._getScale()) or 1
	if sc <= 0 then sc = 1 end
	local pw = tonumber(pnl.Size.X.Offset) or 0
	local ph = tonumber(pnl.Size.Y.Offset) or 0
	if pw <= 0 then pw = tonumber(pnl.AbsoluteSize.X) or 0 else pw = pw * sc end
	if ph <= 0 then ph = tonumber(pnl.AbsoluteSize.Y) or 0 else ph = ph * sc end
	pw = tonumber(pw) or 0
	ph = tonumber(ph) or 0
	if pw <= 1 or ph <= 1 then return end
	local padBottom = (tonumber(pnl:GetAttribute("_nvDragPadBottom")) or 0) * sc
	local totalH = ph + (tonumber(padBottom) or 0)

	local page, soft = {}, {}
	local seen = {}
	local function overlapArea(x, y, w, h, r)
		local ox = math.max(0, math.min(x + w, r.x + r.w) - math.max(x, r.x))
		local oy = math.max(0, math.min(y + h, r.y + r.h) - math.max(y, r.y))
		return ox * oy
	end
	local function addGui(gui, into, pad)
		if not gui or gui == pnl or seen[gui] or not gui.Parent or not gui.Visible then return end
		if not gui:IsA("GuiObject") or gui:IsDescendantOf(pnl) then return end
		if gui:IsA("CanvasGroup") and gui.GroupTransparency >= 0.98 then return end
		local ap, asz = gui.AbsolutePosition, gui.AbsoluteSize
		local ow = tonumber(asz and asz.X) or 0
		local oh = tonumber(asz and asz.Y) or 0
		if ow <= 8 or oh <= 8 then return end
		seen[gui] = true
		pad = pad or 0
		into[#into + 1] = {
			x = (tonumber(ap and ap.X) or 0) - pad,
			y = (tonumber(ap and ap.Y) or 0) - pad,
			w = ow + pad * 2,
			h = oh + pad * 2,
		}
	end
	local decks = _G._nv_decks
	if type(decks) == "table" then
		for _, deck in decks do
			if type(deck) == "table" then
				for _, card in deck do
					addGui(card, page, GAP)
				end
			end
		end
	end
	if _nvL.wrap and _nvL.wrap.Parent then
		local corner = _nvL.wrap.Parent:FindFirstChild("Corner_bl")
		addGui(corner and corner:FindFirstChild("ContentPanel"), page, GAP)
		addGui(_nvL.wrap, page, GAP)
	end
	local host = screen and screen:FindFirstChild("NotifyContainer")
	if host then
		for _, ch in host:GetChildren() do
			if ch:IsA("GuiObject") then
				addGui(ch, page, GAP)
			end
		end
	end
	for _, other in _fixedPanels do
		addGui(other, soft, 0)
	end

	local maxX = math.max(vpX - pw - MARGIN, MARGIN)
	local maxY = math.max(vpY - totalH - MARGIN, TOP)
	local function farCorner(x, y)
		local nearL = x < vpX * 0.14
		local nearR = x + pw > vpX * 0.86
		local nearT = y < vpY * 0.14
		local nearB = y + totalH > vpY * 0.86
		return (nearL or nearR) and (nearT or nearB)
	end
	local function pageOverlap(x, y)
		local hit = 0
		for i = 1, #page do
			hit = hit + overlapArea(x, y, pw, totalH, page[i])
		end
		return hit
	end
	local function softOverlap(x, y)
		local hit = 0
		for i = 1, #soft do
			hit = hit + overlapArea(x, y, pw, totalH, soft[i])
		end
		return hit
	end

	local leftEdge, rightEdge = MARGIN, vpX - MARGIN
	local cardsTop = vpY
	for i = 1, #page do
		local r = page[i]
		if r.y < vpY * 0.78 then
			cardsTop = math.min(cardsTop, r.y)
			local rcx = r.x + r.w * 0.5
			if rcx < vpX * 0.5 then
				leftEdge = math.max(leftEdge, r.x + r.w)
			else
				rightEdge = math.min(rightEdge, r.x)
			end
		end
	end
	local prefY = math.clamp((vpY - totalH) * 0.40, TOP, maxY)
	local gapX = (vpX - pw) * 0.5
	if rightEdge - leftEdge > 48 then
		gapX = leftEdge + (rightEdge - leftEdge - pw) * 0.5
	end
	gapX = math.clamp(gapX, MARGIN, maxX)
	local openWindows = #soft
	local stagger = openWindows % 4
	local dir = (math.floor(openWindows / 4) % 2 == 0) and 1 or -1
	local homeX = math.clamp(gapX + dir * stagger * 36, MARGIN, maxX)
	local homeY = math.clamp(prefY + (openWindows % 3) * 28, TOP, maxY)

	local cands = {}
	local function push(x, y)
		x = math.clamp(tonumber(x) or gapX, MARGIN, maxX)
		y = math.clamp(tonumber(y) or prefY, TOP, maxY)
		if farCorner(x, y) then return end
		cands[#cands + 1] = { x = x, y = y }
	end
	push(homeX, homeY)
	push(gapX, prefY)
	if cardsTop < vpY then
		push(gapX, cardsTop - totalH - GAP)
		push(homeX, cardsTop - totalH - GAP)
	end
	push(gapX, prefY - 72)
	push(gapX, prefY + 64)
	push(gapX - 72, prefY)
	push(gapX + 72, prefY)
	push(gapX - 36, prefY - 48)
	push(gapX + 36, prefY + 40)
	local innerL = math.max(MARGIN, vpX * 0.18)
	local innerT = math.max(MARGIN, vpY * 0.16)
	local innerR = math.min(maxX, vpX * 0.82 - pw)
	local innerB = math.min(maxY, vpY * 0.72 - totalH)
	if innerR < innerL then innerL, innerR = MARGIN, maxX end
	if innerB < innerT then innerT, innerB = MARGIN, maxY end
	for row = 0, 4 do
		for col = 0, 4 do
			push(innerL + (innerR - innerL) * (col / 4), innerT + (innerB - innerT) * (row / 4))
		end
	end

	local function apply(x, y)
		pnl.AnchorPoint = Vector2.new(0, 0)
		pnl.Position = UDim2.new(0, math.floor(x + 0.5), 0, math.floor(y + 0.5))
	end
	for i = 1, #cands do
		local c = cands[i]
		if pageOverlap(c.x, c.y) <= 8 then
			apply(c.x, c.y)
			return
		end
	end
	local best, bestPage, bestSoft = cands[1] or { x = gapX, y = prefY }, math.huge, math.huge
	for i = 1, #cands do
		local c = cands[i]
		local hit = pageOverlap(c.x, c.y)
		local stack = softOverlap(c.x, c.y)
		if hit < bestPage - 24 or (math.abs(hit - bestPage) <= 24 and stack < bestSoft) then
			best, bestPage, bestSoft = c, hit, stack
		end
	end
	apply(best.x, best.y)
end
