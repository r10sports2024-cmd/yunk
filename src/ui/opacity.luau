return function(env)
local _globalBg = env._globalBg
local _globalOv = env._globalOv
local _nvL = env._nvL
local createInstance = env.createInstance
local saveSettings = env.saveSettings
	local MIN = 0.35
	local saved = _nvL.uiOpSaved or {}
	local uiOp = {
		main = math.clamp(tonumber(saved.main) or 0.92, MIN, 1), pop = math.clamp(tonumber(saved.pop) or 0.92, MIN, 1),
		orig = {}, own = {}, fills = {}, fillSet = {}, hist = setmetatable({}, {__mode = "k"}), watch = {}, touched = false, queued = false, later = false,
	}
	_nvL.uiOp = uiOp
	_nvL.popRoots = _nvL.popRoots or {}
	local LAYERS = {Wallpaper = true, WpOverlay = true, GlobalTabBg = true, GlobalTabOverlay = true}
	local processFill
	local function groupOf(obj)
		local mainRoot = _nvL.wrap and _nvL.wrap.Parent
		if mainRoot and obj:IsDescendantOf(mainRoot) then return "main" end
		local p = obj
		while p and not p:IsA("LayerCollector") do
			if _nvL.popRoots[p] or p:GetAttribute("_nvDesignW") ~= nil or string.sub(p.Name, 1, 9) == "_nvMorph_" then return "pop" end
			p = p.Parent
		end
		return "pop"
	end
	local function scaled(seq, op)
		if op >= 0.999 then return seq end
		local kps = {}
		for i, kp in seq.Keypoints do
			kps[i] = NumberSequenceKeypoint.new(kp.Time, 1 - (1 - kp.Value) * op, kp.Envelope)
		end
		return NumberSequence.new(kps)
	end
	local function paintGrad(grad, op)
		local base = uiOp.orig[grad]
		if not base then
			if op >= 0.999 then return end
			base = grad.Transparency
			uiOp.orig[grad] = base
		end
		grad.Transparency = scaled(base, op)
	end
	local function paintLayer(obj, op)
		local g = uiOp.own[obj]
		if not (g and g.Parent == obj) then
			g = obj:FindFirstChildOfClass("UIGradient")
			if not g then
				if op >= 0.999 then return end
				g = createInstance("UIGradient", { Parent = obj })
				uiOp.own[obj] = g
			end
		end
		paintGrad(g, op)
	end
	local function lum(c) return c.R * 0.3 + c.G * 0.59 + c.B * 0.11 end
	local fitFill
	fitFill = function(d, prop, grp, eligible, force)
		local op = uiOp[grp] or 1
		local fills, fillSet = uiOp.fills, uiOp.fillSet
		local rv, goals, fadeRest = _G._nv_fadeRestValue, _G._nv_revealBase, _G._nv_fadeRestOf
		local bases = fills[d]
		local base = bases and bases[prop]
		local goal = goals and goals[d]
		local cur = (goal and goal[prop]) or (rv and rv(d, prop)) or d[prop]
		if base == nil then
			if op >= 0.999 or not eligible then return end
			if cur >= 0.3 then
				uiOp.waiting = uiOp.waiting or setmetatable({}, {__mode = "k"})
				if not uiOp.waiting[d] then
					local conn
					conn = d:GetPropertyChangedSignal(prop):Connect(function()
						if d[prop] < 0.3 then
							conn:Disconnect()
							uiOp.waiting[d] = nil
							task.delay(0.6, fitFill, d, prop, grp, true)
						end
					end)
					uiOp.waiting[d] = conn
				end
				return
			end
			base = cur
			bases = bases or {}
			bases[prop] = base
			fills[d] = bases
			pcall(function()
				d:GetPropertyChangedSignal(prop):Connect(function()
					local b = uiOp.fills[d] and uiOp.fills[d][prop]
					if not b then return end
					local now = d[prop]
					local h = uiOp.hist[d] and uiOp.hist[d][prop]
					local last = uiOp.fillSet[d] and uiOp.fillSet[d][prop]
					local stale = h and h[math.floor(now * 1000 + 0.5)] and not (last and math.abs(now - last) < 1e-4)
					if (math.abs(now - b) < 1e-4 and (uiOp[grp] or 1) < 0.999) or stale then
						task.defer(fitFill, d, prop, grp, true, true)
					end
				end)
			end)
		end
		local sets = fillSet[d]
		local last = sets and sets[prop]
		local hist = uiOp.hist[d]
		if not hist then
			hist = {}
			uiOp.hist[d] = hist
		end
		local wrote = hist[prop]
		if not wrote then
			wrote = {}
			hist[prop] = wrote
		end
		local function ours(x) return wrote[math.floor(x * 1000 + 0.5)] end
		if math.abs(cur - base) > 0.01 and not (last and math.abs(cur - last) < 0.01) and not ours(cur) then return end
		local v = 1 - (1 - base) * op
		wrote[math.floor(v * 1000 + 0.5)] = true
		sets = sets or {}
		sets[prop] = v
		fillSet[d] = sets
		if goal and goal[prop] ~= nil then goal[prop] = v end
		if _G._nv_fadeRestSet then
			_G._nv_fadeRestSet(d, prop, v)
		else
			local r = fadeRest and fadeRest(d)
			if r and r[prop] ~= nil then r[prop] = v end
		end
		local now = d[prop]
		local atRest = math.abs(now - base) < 1e-4 or (last and math.abs(now - last) < 1e-4) or ours(now)
		if force or (not goal and (atRest or not rv or math.abs(rv(d, prop) - now) < 1e-4)) then d[prop] = v end
	end
	function processFill(d, grp)
		if not d:IsA("GuiObject") or LAYERS[d.Name] or d.Name == "Surface" or d.Name == "UtilitySurface" or d:GetAttribute("NvNoTone") then return end
		local w = math.max(d.AbsoluteSize.X, d.Size.X.Offset)
		local h = math.max(d.AbsoluteSize.Y, d.Size.Y.Offset)
		if w < 8 or h < 8 then return end
		if d:IsA("Frame") or d:IsA("GuiButton") then
			local grad = d:FindFirstChildOfClass("UIGradient")
			if grad then
				if grad.Name ~= "Body" then
					local kp = grad.Color.Keypoints
					if lum(d.BackgroundColor3) * math.max(lum(kp[1].Value), lum(kp[#kp].Value)) < 0.35 then paintGrad(grad, uiOp[grp] or 1) end
				end
			else
				fitFill(d, "BackgroundTransparency", grp, lum(d.BackgroundColor3) < 0.35)
			end
		end
	end
	local function apply()
		if uiOp.main >= 0.999 and uiOp.pop >= 0.999 and not uiOp.touched then return end
		uiOp.touched = true
		for grad in uiOp.orig do
			if not grad.Parent then uiOp.orig[grad] = nil end
		end
		for obj, g in uiOp.own do
			if not obj.Parent or not g.Parent then uiOp.own[obj] = nil end
		end
		for root in _nvL.popRoots do
			if not root.Parent then _nvL.popRoots[root] = nil end
		end
		local hosts = {}
		for body in (_G._nv_glassParts or {}) do
			local host = body.Parent
			if host then
				local grp = groupOf(host)
				if grp then
					paintGrad(body, uiOp[grp])
					hosts[#hosts + 1] = {host, grp}
				end
			end
		end
		local seen = {}
		for _, h in hosts do
			local parent = h[1].Name == "UtilitySurface" and h[1].Parent or h[1]
			if parent and not seen[parent] then
				seen[parent] = true
				for _, ch in parent:GetChildren() do
					if LAYERS[ch.Name] and ch:IsA("GuiObject") then paintLayer(ch, uiOp[h[2]]) end
				end
			end
		end
		for _, h in hosts do
			local glow = h[1]:FindFirstChild("DarkGlow") or (h[1].Parent and h[1].Parent:FindFirstChild("DarkGlow"))
			if glow and glow:IsA("UIShadow") then
				local t = glow:GetAttribute("NvGlowT")
				if t == nil then t = glow.Transparency end
				glow.Transparency = _G._nv_glowT(glow, t)
				local op = uiOp[h[2]] or 1
				if _G._nv_fadeRestSet then _G._nv_fadeRestSet(glow, "Transparency", 1 - 0.55 * op * op) end
			end
		end
		for _, layer in {_globalBg, _globalOv} do
			if layer and layer.Parent then paintLayer(layer, uiOp.main) end
		end
		local done = {}
		for obj in uiOp.fills do
			if not obj.Parent then uiOp.fills[obj] = nil uiOp.fillSet[obj] = nil end
		end
		for root, conn in uiOp.watch do
			if not root.Parent then conn:Disconnect() uiOp.watch[root] = nil end
		end
		for _, h in hosts do
			local host = h[1]
			local root = (host.Name == "UtilitySurface" or host.Name == "Surface") and host.Parent or host
			local grp = h[2]
			if root and not done[root] then
				done[root] = true
				if not uiOp.watch[root] then
					uiOp.watch[root] = root.DescendantAdded:Connect(function(d)
						task.defer(function()
							if not d.Parent then return end
							local target = d:IsA("UIGradient") and d.Parent or d
							if target then pcall(processFill, target, grp) end
						end)
						uiOp.soon()
					end)
				end
				for _, d in root:GetDescendants() do
					if not done[d] then
						done[d] = true
						processFill(d, grp)
					end
				end
			end
		end
		for obj, bases in uiOp.fills do
			if not done[obj] then
				done[obj] = true
				local grp = groupOf(obj)
				for prop in bases do pcall(fitFill, obj, prop, grp, true) end
			end
		end
	end
	local function queue()
		if uiOp.queued or (uiOp.main >= 0.999 and uiOp.pop >= 0.999 and not uiOp.touched) then return end
		uiOp.queued = true
		task.defer(function()
			uiOp.queued = false
			pcall(apply)
		end)
	end
	_G._nv_setUiOpacity = function(which, value, skipSave)
		if which ~= "main" and which ~= "pop" then return end
		uiOp[which] = math.clamp(tonumber(value) or 1, MIN, 1)
		pcall(apply)
		if not skipSave and type(saveSettings) == "function" then pcall(saveSettings) end
	end
	_G._nv_getUiOpacity = function(which) return uiOp[which] or 1 end
	_G._nv_glowT = function(sh, t)
		sh:SetAttribute("NvGlowT", t)
		local op = uiOp[groupOf(sh)] or 1
		return 1 - (1 - t) * op * op
	end
	function uiOp.soon()
		if uiOp.later or (uiOp.main >= 0.999 and uiOp.pop >= 0.999) then return end
		uiOp.later = true
		task.delay(0.35, function()
			uiOp.later = false
			queue()
		end)
	end
	_G._nv_applyUiOpacity = queue
	_G._nv_applyUiOpacitySoon = uiOp.soon
	local baseGlass, baseSurface = _G._nv_glass, _G._nv_utilitySurface
	_G._nv_glass = function(...)
		local r = baseGlass(...)
		queue()
		return r
	end
	_G._nv_utilitySurface = function(...)
		local r = baseSurface(...)
		queue()
		return r
	end
	queue()
end
