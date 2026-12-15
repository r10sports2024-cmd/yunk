return function(env)
	local TINT_SAT, RIM_SAT, RIM_LIFT, BANNER_SAT = 0.35, 0.45, 0.85, 0.5
	local TONE_SAT = 0.4
	local DURATION, SWEEP = 1.2, 0.45
	local createInstance = env.createInstance
	local saved = {}
	local attachGlow
	_G._nv_glassParts = setmetatable({}, {__newindex = function(parts, body, rim)
		rawset(parts, body, rim)
		if typeof(body) == "Instance" then
			body.Destroying:Connect(function()
				rawset(parts, body, nil)
				saved[body] = nil
			end)
			if _G._nv_toneWatch then task.defer(_G._nv_toneWatch, body) end
			if attachGlow then task.defer(attachGlow, body) end
		end
	end})
	local from, goal = {k = 0}, {k = 0}
	local progress, t0, conn = 1, 0, nil
	local function smooth(x)
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end
	local paintDepth = 0
	local function near(a, b)
		if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then return false end
		return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.04
	end
	local function same(a, b)
		if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then return false end
		return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.002
	end
	local function sameSeq(a, b)
		if not (a and b) then return false end
		local x, y = a.Keypoints, b.Keypoints
		if #x ~= #y then return false end
		for i = 1, #x do
			if math.abs(x[i].Time - y[i].Time) > 0.001 or not near(x[i].Value, y[i].Value) then return false end
		end
		return true
	end
	local function tintHue(tint, amount)
		local hue, sat = tint:ToHSV()
		local want = amount * math.min(1, sat / 0.5)
		local d = math.abs(hue - 0.694) / 0.111
		if d >= 1 or sat <= want then return hue, want end
		return hue - 0.029 * (1 + math.cos(math.pi * d)) * math.min(1, (1 - want / sat) / 0.6), want
	end
	local function shade(c, st, t, amount, at)
		local tint, k = st.tint, st.k
		if not tint or k <= 0 then return c end
		local hue, want = tintHue(tint, amount or TINT_SAT)
		want *= k
		local _, ps, pv = c:ToHSV()
		local ns = math.max(ps, ps + (want * t - ps) * math.min(1, t))
		local look = st.look
		if look and pv < 0.5 then
			local deep = k * (1 - pv * 2)
			hue += (look.hue - hue) * (1 - at)
			ns += (look.sat - ns) * deep
			pv += look.lift * deep
		end
		return Color3.fromHSV(hue, ns, pv)
	end
	local function brighter(seq, gain)
		local points = {}
		for i, p in seq.Keypoints do
			points[i] = NumberSequenceKeypoint.new(p.Time, 1 - math.min(1, (1 - p.Value) * gain))
		end
		return NumberSequence.new(points)
	end
	local function edgeShade(c, st)
		local tint, k = st.tint, st.k
		if not tint or k <= 0 then return c end
		if st.look then return c:Lerp(Color3.new(1, 1, 1), k) end
		local hue, want = tintHue(tint, RIM_SAT)
		local _, ps, pv = c:ToHSV()
		return Color3.fromHSV(hue, ps + (want - ps) * k, pv + (math.max(pv, RIM_LIFT) - pv) * k)
	end
	local function active()
		return (goal.tint ~= nil and goal.k > 0) or (progress < 1 and from.tint ~= nil and from.k > 0)
	end
	local paint
	local function remember(body, rim)
		local s = saved[body]
		if s then return s end
		s = {body = body.Color, rim = rim and rim.Color, full = body:GetAttribute("NvTintFull") == true, tone = body:GetAttribute("NvTintTone")}
		saved[body] = s
		body:GetPropertyChangedSignal("Color"):Connect(function()
			if paintDepth > 0 or sameSeq(body.Color, s.wroteBody) then return end
			s.body, s.wroteBody, s.key = body.Color, nil, nil
			if active() then paint(body, rim) end
		end)
		if rim then
			rim:GetPropertyChangedSignal("Color"):Connect(function()
				if paintDepth > 0 or (s.wroteRim and near(rim.Color, s.wroteRim)) then return end
				s.rim, s.wroteRim, s.key = rim.Color, nil, nil
				if active() then paint(body, rim) end
			end)
		end
		return s
	end
	local function rgbKey(c)
		return math.floor(c.R * 255 + 0.5) .. "," .. math.floor(c.G * 255 + 0.5) .. "," .. math.floor(c.B * 255 + 0.5)
	end
	local function keyOf(s)
		if s.key ~= nil then return s.key end
		if not s.tone then
			s.key = false
			return false
		end
		local bits = {tostring(s.tone)}
		for _, p in s.body.Keypoints do
			bits[#bits + 1] = math.floor(p.Time * 1000) .. ":" .. rgbKey(p.Value)
		end
		bits[#bits + 1] = s.rim and rgbKey(s.rim) or "-"
		s.key = table.concat(bits, "|")
		return s.key
	end
	paint = function(body, rim, cache)
		local s = remember(body, rim)
		local look = goal.k > 0 and goal.look or nil
		if rim and s.look ~= look then
			s.look = look
			if s.light == nil then
				s.light = rim:FindFirstChildOfClass("UIGradient") or false
				if s.light then s.lightT, s.lightC = s.light.Transparency, s.light.Color end
			end
			if s.light then
				s.light.Color = look and look.rim or s.lightC
				s.light.Transparency = look and brighter(s.lightT, look.edge) or s.lightT
			end
		end
		local key = cache and keyOf(s)
		local hit = key and cache[key]
		if hit then
			s.wroteBody = hit[1]
			paintDepth += 1
			body.Color = hit[1]
			if rim and s.rim and hit[2] then
				s.wroteRim = hit[2]
				rim.Color = hit[2]
			end
			paintDepth -= 1
			return
		end
		local points = {}
		for i, p in s.body.Keypoints do
			local e = smooth((progress - p.Time * SWEEP) / (1 - SWEEP))
			local t, amount = p.Time, nil
			if s.full then t, amount = 1, BANNER_SAT end
			if s.tone then t, amount = 1, type(s.tone) == "number" and s.tone or TONE_SAT end
			local a = shade(p.Value, from, t, amount, p.Time)
			local b = shade(p.Value, goal, t, amount, p.Time)
			points[i] = ColorSequenceKeypoint.new(p.Time, a:Lerp(b, e))
		end
		local seq = ColorSequence.new(points)
		s.wroteBody = seq
		local edge
		if rim and s.rim then
			edge = edgeShade(s.rim, from):Lerp(edgeShade(s.rim, goal), smooth(progress))
			s.wroteRim = edge
		end
		paintDepth += 1
		body.Color = seq
		if rim and s.rim then rim.Color = edge end
		paintDepth -= 1
		if key then cache[key] = {seq, edge} end
	end
	local fills = {}
	local function paintBg(obj, rec, cache)
		local c = cache and cache[rec.key]
		if not c then
			local _, baseSat = rec.base:ToHSV()
			if baseSat > 0.2 then
				c = rec.base
			else
				c = shade(rec.base, from, 1, rec.amount, 0.6):Lerp(shade(rec.base, goal, 1, rec.amount, 0.6), smooth(progress))
			end
			if cache then cache[rec.key] = c end
		end
		rec.wrote = c
		paintDepth += 1
		obj.BackgroundColor3 = c
		paintDepth -= 1
	end
	_G._nv_toneBg = function(obj, amount)
		if not obj or fills[obj] then return end
		local rec = {base = obj.BackgroundColor3, amount = amount or 0.3}
		rec.key = "bg|" .. rec.amount .. "|" .. rgbKey(rec.base)
		fills[obj] = rec
		obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			if paintDepth > 0 or (rec.wrote and same(obj.BackgroundColor3, rec.wrote)) then return end
			rec.base, rec.wrote = obj.BackgroundColor3, nil
			rec.key = "bg|" .. rec.amount .. "|" .. rgbKey(rec.base)
			if active() then paintBg(obj, rec) end
		end)
		obj.Destroying:Connect(function() fills[obj] = nil end)
		if active() and obj.Parent then paintBg(obj, rec) end
	end
	local function mix(a, b, e)
		if not a then return b end
		if not b then return a end
		return a:Lerp(b, e)
	end
	local WHITE, ACCENT_GLOW = Color3.new(1, 1, 1), 0.044
	local accent = {color = WHITE, alpha = 0, breath = 1}
	local glows = setmetatable({}, {__mode = "k"})
	local function accentOf(tint, k)
		if not tint or k <= 0 then return nil, 0 end
		local hue, sat = tint:ToHSV()
		return Color3.fromHSV(hue, sat, 1), math.clamp(sat, 0, 1) * k
	end
	local function readAccent()
		local e = smooth(progress)
		local ca, aa = accentOf(from.tint, from.k)
		local cb, ab = accentOf(goal.tint, goal.k)
		accent.color = mix(ca, cb, e) or WHITE
		accent.alpha = aa + (ab - aa) * e
	end
	local function paintGlow(rec)
		local sh = rec.shadow
		if not sh.Parent then return end
		if rec.dark then
			local seen = math.clamp((1 - rec.dark.Transparency) / 0.55, 0, 1)
			local neon = _G._nv_themeLook and _G._nv_themeLook.glow
			local t = math.max(0, 1 - (neon or ACCENT_GLOW) * accent.breath * accent.alpha * seen)
			local on = rec.dark.Enabled and t < 0.995
			local z = rec.dark.ZIndex + (neon and 1 or -1)
			if sh.ZIndex ~= z then sh.ZIndex = z end
			if not same(sh.Color, accent.color) then sh.Color = accent.color end
			if math.abs(sh.Transparency - t) > 0.001 then sh.Transparency = t end
			if sh.Enabled ~= on then sh.Enabled = on end
		else
			local c = WHITE:Lerp(accent.color, accent.alpha * 0.6)
			if not same(sh.Color, c) then sh.Color = c end
		end
	end
	attachGlow = function(body)
		local host = body.Parent
		if not host or glows[body] then return end
		local lit = host:FindFirstChild("ButtonGlow")
		if lit and lit:IsA("UIShadow") then
			glows[body] = {shadow = lit}
			paintGlow(glows[body])
			return
		end
		local dark = host:FindFirstChild("DarkGlow")
		if not dark and (host.Name == "Surface" or host.Name == "UtilitySurface") and host.Parent then
			dark = host.Parent:FindFirstChild("DarkGlow")
		end
		if not (dark and dark:IsA("UIShadow")) or dark.Parent:FindFirstChild("AccentGlow") then return end
		local ok, sh = pcall(createInstance, "UIShadow", {
			Name = "AccentGlow",
			Color = accent.color,
			BlurRadius = UDim.new(0, 30),
			Transparency = 1,
			Enabled = false,
			ZIndex = dark.ZIndex - 1,
			Parent = dark.Parent,
		})
		if not ok or not sh then return end
		local rec = {shadow = sh, dark = dark}
		glows[body] = rec
		dark:GetPropertyChangedSignal("Transparency"):Connect(function() paintGlow(rec) end)
		dark:GetPropertyChangedSignal("Enabled"):Connect(function() paintGlow(rec) end)
		dark.Destroying:Connect(function() sh:Destroy() end)
		paintGlow(rec)
	end
	_G._nv_glowBreath = function(level)
		accent.breath = level
		for _, rec in glows do paintGlow(rec) end
	end
	_G._nv_paintGlass = function(body, rim)
		if not active() or not body.Parent then return end
		paint(body, rim)
	end
	_G._nv_setTint = function(color, duration)
		if typeof(color) ~= "Color3" or _G._nv_immersiveMusic == false then color = nil end
		if typeof(_G._nv_themeColor) == "Color3" then color = _G._nv_themeColor end
		local e = smooth(progress)
		from = {tint = mix(from.tint, goal.tint, e), k = from.k + (goal.k - from.k) * e, look = e >= 0.5 and goal.look or from.look}
		goal = {tint = color, k = color and 1 or 0, look = color and _G._nv_themeLook or nil}
		_G._nv_tintColor = color
		if _G._nv_repaintSwitches then pcall(_G._nv_repaintSwitches, duration) end
		progress, t0 = 0, os.clock()
		duration = duration or DURATION
		if conn then conn:Disconnect() end
		conn = game:GetService("RunService").RenderStepped:Connect(function()
			progress = math.clamp((os.clock() - t0) / duration, 0, 1)
			local cache = {}
			for body, rim in _G._nv_glassParts do
				if body.Parent then paint(body, rim, cache) end
			end
			for obj, rec in fills do
				if obj.Parent then paintBg(obj, rec, cache) end
			end
			readAccent()
			for _, rec in glows do paintGlow(rec) end
			if progress >= 1 then
				conn:Disconnect()
				conn = nil
				from = {tint = goal.tint, k = goal.k, look = goal.look}
			end
		end)
	end
	_G._nv_tone = function(g, rim, amount)
		if not g then return end
		g:SetAttribute("NvTintTone", amount or true)
		_G._nv_glassParts[g] = rim or false
		_G._nv_paintGlass(g, rim or nil)
	end
end
