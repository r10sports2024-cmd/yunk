return function(env)
local _genv = env._genv
local _nvN = env._nvN
	local bootAt = tick()
	local lastAt = 0
	local failStreak = 0
	local busy = false
	local wrapped = {}
	local BOOT_GRACE_SEC = 90
	local HEAVY_HOST = "ugh.rawth.net"
	local function isHeavyUrl(url)
		url = string.lower(tostring(url or ""))
		if url == "" then return false end
		if string.find(url, HEAVY_HOST, 1, true) then return true end
		if string.find(url, "/flow/", 1, true) then return true end
		return false
	end
	local function gate(url)
		if not isHeavyUrl(url) then return end
		if (tick() - bootAt) < BOOT_GRACE_SEC then
			lastAt = tick()
			return
		end
		local spins = 0
		while busy and spins < 100 do
			spins = _nvN(spins) + 1
			task.wait(0.05)
		end
		if lastAt > 0 then
			local gap = math.min(25, 8 + (failStreak * 4))
			local waitFor = (lastAt + gap) - tick()
			if waitFor > 0 then
				task.wait(waitFor)
			end
		end
		busy = true
		lastAt = tick()
	end
	local function finish(ok)
		busy = false
		if ok then
			failStreak = 0
		else
			failStreak = math.min(failStreak + 1, 5)
		end
	end
	local function wrapConnect(fn)
		if type(fn) ~= "function" then return fn end
		if wrapped[fn] then return wrapped[fn] end
		local w = function(url, ...)
			gate(url)
			local pack = table.pack(pcall(fn, url, ...))
			finish(pack[1] == true)
			if not pack[1] then
				error(pack[2], 0)
			end
			return table.unpack(pack, 2, pack.n)
		end
		wrapped[fn] = w
		wrapped[w] = w
		return w
	end
	local function patchEnv(env)
		if type(env) ~= "table" then return end
		pcall(function()
			local ws = rawget(env, "WebSocket")
			if type(ws) == "table" then
				if type(ws.connect) == "function" then
					ws.connect = wrapConnect(ws.connect)
				end
				if type(ws.new) == "function" then
					ws.new = wrapConnect(ws.new)
				end
			end
		end)
		pcall(function()
			local ws = rawget(env, "websocket")
			if type(ws) == "table" and type(ws.connect) == "function" then
				ws.connect = wrapConnect(ws.connect)
			end
		end)
		pcall(function()
			local synT = rawget(env, "syn")
			if type(synT) == "table" and type(synT.websocket) == "table" and type(synT.websocket.connect) == "function" then
				synT.websocket.connect = wrapConnect(synT.websocket.connect)
			end
		end)
		pcall(function()
			if type(rawget(env, "WebSocketConnect")) == "function" then
				env.WebSocketConnect = wrapConnect(env.WebSocketConnect)
			end
		end)
	end
	local function installWsThrottle()
		patchEnv(_genv)
		patchEnv(_G)
	end
	_G._nv_installWsThrottle = installWsThrottle
end
