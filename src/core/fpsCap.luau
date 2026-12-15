return function(env)
local _isMobile = env._isMobile
local _nvL = env._nvL
local userInputService = env.userInputService
	local UNFOCUS_FPS = 24
	local UNCAPPED = 999
	local UNFOCUS_DEBOUNCE = 0.35
	local savedCap = nil
	local capped = false
	local unfocusToken = 0
	local _weUnlocked = false
	local function canSetFps()
		return not _isMobile and typeof(setfpscap) == "function"
	end
	local function sanitizeCap(v)
		if typeof(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
			return nil
		end
		if v <= 0 then return UNCAPPED end
		if v > 1000 then return UNCAPPED end
		return math.floor(v + 0.5)
	end
	local lastApplied = nil
	local function readFpsCap()
		if typeof(getfpscap) == "function" then
			local ok, v = pcall(getfpscap)
			local cap = ok and sanitizeCap(v)
			if cap ~= nil and cap ~= false then return cap end
		end
		return nil
	end
	local function applyCap(v)
		if not canSetFps() then return end
		local cap = sanitizeCap(v)
		if cap == nil then return end
		if pcall(setfpscap, cap) then lastApplied = cap end
	end
	local function applyUnlocked()
		if not canSetFps() then return end
		applyCap(UNCAPPED)
		_weUnlocked = true
	end
	local function restoreForeground()
		if not canSetFps() then return end
		if _nvL.unlockFpsEnabled then
			applyUnlocked()
			return
		end
		applyCap(savedCap or UNCAPPED)
	end
	_G._nv_applyUnlockFps = function(enabled)
		_nvL.unlockFpsEnabled = enabled and true or false
		if not canSetFps() then return end
		if capped then return end
		if _nvL.unlockFpsEnabled then
			applyUnlocked()
		elseif _weUnlocked then
			_weUnlocked = false
			applyCap(UNCAPPED)
		end
	end
	_G._nv_applyBgFpsCap = function(enabled)
		_nvL.bgFpsCapEnabled = enabled and true or false
		unfocusToken = unfocusToken + 1
		if not canSetFps() then return end
		if not _nvL.bgFpsCapEnabled and (capped or lastApplied == UNFOCUS_FPS) then
			capped = false
			restoreForeground()
			savedCap = nil
		end
	end
	if canSetFps() then
		if _nvL.unlockFpsEnabled then
			applyUnlocked()
		end

		userInputService.WindowFocusReleased:Connect(function()
			if not _nvL.bgFpsCapEnabled or capped or not canSetFps() then return end
			unfocusToken = unfocusToken + 1
			local token = unfocusToken
			task.delay(UNFOCUS_DEBOUNCE, function()
				if token ~= unfocusToken then return end
				if not _nvL.bgFpsCapEnabled or capped or not canSetFps() then return end
				savedCap = readFpsCap()
				if savedCap == UNFOCUS_FPS then
					savedCap = _nvL.unlockFpsEnabled and UNCAPPED or nil
				end
				applyCap(UNFOCUS_FPS)
				capped = true
			end)
		end)

		userInputService.WindowFocused:Connect(function()
			unfocusToken = unfocusToken + 1
			if not (capped or lastApplied == UNFOCUS_FPS) or not canSetFps() then return end
			restoreForeground()
			capped = false
			savedCap = nil
		end)
	end
end
