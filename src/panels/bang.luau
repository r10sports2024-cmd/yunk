return function(env)
local _cs = env._cs
local _nvL = env._nvL
local getRootPart = env.getRootPart
local runService = env.runService

local function rootOf(p) return p.Character and getRootPart(p.Character) end

_cs.bangBuild = function()
	if _cs.bangPanel then return _cs.bangPanel end
	local api = _cs.targetPanel({
		key = "bang", name = "BangPanel", title = "BANG", label = "Bang", y = 0.32,
		sliders = {
			{"Speed", math.round(_cs.BANG_SPEED / 0.01), 0, 50, function(v) _cs.BANG_SPEED = v * 0.01 end},
			{"Distance", math.round(_cs.BANG_DIST / 0.1), 1, 70, function(v) _cs.BANG_DIST = v * 0.1 end, _cs.tenths},
			{"Height", math.round(_cs.BANG_HEIGHT / 0.1), -20, 30, function(v) _cs.BANG_HEIGHT = v * 0.1 end, _cs.tenths},
		},
		active = function() return _cs.bangActive == true end,
		target = function() return _cs.bangTarget end,
		part = rootOf,
		nearest = _cs.bangFindNearest,
		run = function(root, p)
			if p then _cs.bangTarget = p end
			_cs.bangActive = true
			if _cs.bangHeartConn then _cs.bangHeartConn:Disconnect() end
			_cs.bangHeartConn = runService.Heartbeat:Connect(function()
				_cs.bangHeartTick = (_cs.bangHeartTick or 0) + 1
				if _cs.bangHeartTick % 6 ~= 0 then return end
				pcall(_cs.fbStopAnims)
			end)
			task.spawn(function() pcall(_cs.bangLoop, root) end)
		end,
		halt = function() pcall(_cs.stopBang) end,
	})
	_cs.bangPanel = api.panel
	_cs.bangPaint = api.paint
	return _cs.bangPanel
end

local function weldMode(st, key, title, label, y, part)
	return function()
		if st.panel then return st.panel end
		local api = _cs.targetPanel({
			key = key, name = label .. "Panel", title = title, label = label, y = y,
			sliders = {
				{"Speed", math.round(st.speed / 0.01), 0, 50, function(v) st.speed = v * 0.01 end},
				{"Distance", math.round(st.dist / 0.1), 1, 70, function(v) st.dist = v * 0.1 end, _cs.tenths},
				{"Height", math.round(st.height / 0.1), -20, 30, function(v) st.height = v * 0.1 end, _cs.tenths},
			},
			active = function() return st.active == true end,
			target = function() return st.target end,
			part = part,
			nearest = function() return st.findNearest and st.findNearest() end,
			run = function(at, p)
				if p then st.target = p end
				st.active = true
				if st.hconn then st.hconn:Disconnect() end
				st.hconn = runService.Heartbeat:Connect(function() pcall(st.stopAnims) end)
				task.spawn(function() if st.loop then pcall(st.loop, at) end end)
			end,
			halt = function()
				st.active = false ; st.target = nil
				if st.hconn then st.hconn:Disconnect() ; st.hconn = nil end
				if st.enableAnims then pcall(st.enableAnims, _nvL.lp.Character) end
			end,
		})
		st.panel = api.panel
		st.paint = api.paint
		return st.panel
	end
end

_cs.fb2Build = weldMode(_G._nvFB2, "facebang2", "FACEBANG2", "Facebang2", 0.55, function(p) return p.Character and p.Character:FindFirstChild("Head") end)
_cs.bg2Build = weldMode(_G._nvBG2, "bang2", "BANG2", "Bang2", 0.38, rootOf)
end
