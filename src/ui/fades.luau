return function(env)
local _nvAny = env._nvAny
local runService = env.runService
local tweenService = env.tweenService
	local fades = {}
	local function propsOf(d)
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then return "TextTransparency", "BackgroundTransparency" end
		if d:IsA("ImageLabel") or d:IsA("ImageButton") then return "ImageTransparency", "BackgroundTransparency" end
		if d:IsA("GuiObject") then return "BackgroundTransparency" end
		if d:IsA("UIStroke") or d.ClassName == "UIShadow" then return "Transparency" end
		return nil
	end
	local running = {}
	local stepper = nil
	local restMap = setmetatable({}, {__mode = "k"})
	local restAll = setmetatable({}, {__mode = "k"})
	local function track(d, r)
		local list = restAll[d]
		if not list then
			list = setmetatable({}, {__mode = "k"})
			restAll[d] = list
		end
		list[r] = true
	end
	_G._nv_fadeRestOf = function(d) return restMap[d] end
	_G._nv_fadeRestSet = function(d, prop, v)
		local list = restAll[d]
		if not list then return end
		for r in list do
			if r[prop] ~= nil then r[prop] = v end
		end
	end
	local wrote = setmetatable({}, {__mode = "k"})
	local function fresh(d, prop)
		local w = wrote[d]
		w = w and w[prop]
		return not (w and math.abs(d[prop] - w) < 1e-4)
	end
	local function restValue(d, prop)
		local v = d[prop]
		if fresh(d, prop) then return v end
		local known = restMap[d]
		return known and known[prop] or v
	end
	_G._nv_fadeRestValue = restValue
	local function capture(st, d)
		if st.rest[d] then return end
		if d.Name == "DarkGlow" and d.Parent == st.obj and st.obj:IsA("CanvasGroup") then return end
		if d.Name == "AccentGlow" then return end
		local a, b = propsOf(d)
		if not a then return end
		local lock = d:GetAttribute("NvFadeLock") == true
		local r, any = {}, false
		local va, vb = restValue(d, a), b and restValue(d, b)
		if va < 1 or lock then r[a] = va any = true end
		if vb and vb < 1 then r[b] = vb any = true end
		if not any then return end
		st.rest[d] = r
		restMap[d] = r
		track(d, r)
		d.Destroying:Connect(function() st.rest[d] = nil end)
	end
	local function paintOne(d, r, gt)
		for prop, rest in r do
			local v = rest + (1 - rest) * gt
			if d[prop] ~= v then d[prop] = v end
			local w = wrote[d]
			if not w then w = {} wrote[d] = w end
			w[prop] = v
		end
	end
	local function paint(obj, st)
		local gt = st.gt
		for d, r in st.rest do
			if d == obj or d.Parent then paintOne(d, r, gt) end
		end
	end
	local function stateOf(obj)
		local st = fades[obj]
		if st then return st end
		st = {gt = 0, rest = {}, anim = nil, obj = obj}
		fades[obj] = st
		obj.Destroying:Connect(function() fades[obj] = nil; running[obj] = nil end)
		capture(st, obj)
		for _, d in obj:GetDescendants() do capture(st, d) end
		obj.DescendantAdded:Connect(function(d)
			task.defer(function()
				if not d.Parent or st.rest[d] then return end
				capture(st, d)
				local r = st.rest[d]
				if r and st.gt > 0 then paintOne(d, r, st.gt) end
			end)
		end)
		return st
	end
	local function step()
		local now = os.clock()
		for obj, st in running do
			local m = st.anim
			if not m or not obj.Parent then
				running[obj] = nil
			else
				local t = now - m.start - m.delay
				if t >= 0 then
					local a = m.time > 0 and math.min(t / m.time, 1) or 1
					st.gt = m.from + (m.to - m.from) * tweenService:GetValue(a, m.style, m.dir)
					if a >= 1 then
						st.gt = m.to
						st.anim = nil
						running[obj] = nil
					end
					paint(obj, st)
				end
			end
		end
		if stepper and not _nvAny(running) then
			stepper:Disconnect()
			stepper = nil
		end
	end
	local function release(st)
		local goals = {}
		local tracked = _G._nv_propertyTweens
		if not tracked then return goals end
		local meta = _G._nv_tweenMeta
		for d, r in st.rest do
			local live = tracked[d]
			if live then
				for prop in r do
					local m = live[prop]
					if m then
						local info = meta and meta[m]
						if info and info.goals and info.goals[prop] ~= nil then
							goals[d] = goals[d] or {}
							goals[d][prop] = info.goals[prop]
						end
						pcall(function() m:Cancel() end)
						live[prop] = nil
					end
				end
			end
		end
		return goals
	end
	_G._nv_frameFadeRest = function(host, inst, prop, value)
		if not (host and inst and prop) then return end
		local st = stateOf(host)
		local r = st.rest[inst]
		if not r then
			r = {}
			st.rest[inst] = r
			track(inst, r)
			inst.Destroying:Connect(function() st.rest[inst] = nil end)
		end
		r[prop] = value
		paintOne(inst, r, st.gt)
	end
	_G._nv_frameFade = function(obj, target, info)
		local st = stateOf(obj)
		if not info and not st.anim and st.gt == target then return nil end
		local goals = release(st)
		if st.gt == 0 and not st.anim then
			for d, r in st.rest do
				if d:GetAttribute("NvFadeLock") ~= true then
					local g = goals[d]
					for prop in r do
						if g and g[prop] ~= nil then r[prop] = g[prop]
						elseif fresh(d, prop) then r[prop] = d[prop] end
					end
				end
			end
		end
		st.anim = nil
		running[obj] = nil
		if not info or (info.Time <= 0 and info.DelayTime <= 0) then
			st.gt = target
			paint(obj, st)
			return nil
		end
		st.anim = {from = st.gt, to = target, start = os.clock(), delay = info.DelayTime, time = info.Time, style = info.EasingStyle, dir = info.EasingDirection}
		running[obj] = st
		if not stepper then stepper = runService.RenderStepped:Connect(step) end
		return nil
	end
	_G._nv_frameFadeOf = function(obj)
		local st = fades[obj]
		return st and st.gt or 0
	end
end
