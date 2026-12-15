return function(env)
local container = env.container
local userInputService = env.userInputService
	local cache = {}
	local stamp = {any = 0, tap = 0, strong = 0}
	local supported = pcall(function()
		local probe = Instance.new("HapticEffect")
		probe:Destroy()
		assert(Enum.HapticEffectType.Custom and Enum.HapticEffectType.UIClick and Enum.HapticEffectType.UIHover)
	end)
	local FEELS = {
		tap = {preset = "UIHover", light = true},
		toggle = {preset = "UIHover", light = true},
		tick = {preset = "UIHover", light = true, wave = {{0, 0.32}, {16, 0}}},
		success = {preset = "UIClick", wave = {{0, 0.5}, {32, 0}, {90, 0.65}, {126, 0}}},
		error = {preset = "UIClick", wave = {{0, 0.7}, {40, 0}, {75, 0.5}, {110, 0}, {145, 0.32}, {175, 0}}},
		notify = {preset = "UIClick"},
	}
	local function shape(fx, wave)
		local keys = {}
		for _, point in wave do
			keys[#keys + 1] = FloatCurveKey.new(point[1], point[2], Enum.KeyInterpolationMode.Constant)
		end
		fx.Type = Enum.HapticEffectType.Custom
		fx:SetWaveformKeys(keys)
	end
	local function make(kind)
		local feel = FEELS[kind]
		local ok, fx = pcall(Instance.new, "HapticEffect")
		if not ok then return nil end
		fx.Name = "NV_Haptic"
		if not (feel.wave and pcall(shape, fx, feel.wave)) then
			local typed = pcall(function() fx.Type = Enum.HapticEffectType[feel.preset] end)
			if not typed then fx:Destroy() return nil end
		end
		if not pcall(function() fx.Parent = container end) then
			fx:Destroy()
			return nil
		end
		cache[kind] = fx
		return fx
	end
	local function able()
		if not supported or _G._nv_haptics == false then return false end
		return userInputService.TouchEnabled or userInputService.GamepadEnabled or userInputService.VREnabled
	end
	local function reset()
		for kind, fx in cache do
			pcall(fx.Destroy, fx)
			cache[kind] = nil
		end
	end
	local function fire(kind, source)
		local feel = FEELS[kind]
		if not feel or not able() then return end
		if typeof(source) == "Instance" and source:GetAttribute("NvNoHaptic") then return end
		local now = os.clock()
		if feel.light then
			if now - stamp.any < 0.09 then return end
			if kind == "toggle" and now - stamp.tap < 0.35 then return end
		elseif now - stamp.strong < 0.3 then
			return
		end
		local fx = cache[kind]
		if not (fx and fx.Parent) then fx = make(kind) end
		if not fx then return end
		stamp.any = now
		if kind == "tap" then stamp.tap = now end
		if not feel.light then stamp.strong = now end
		pcall(fx.Play, fx)
	end
	_G._nv_hapticsReset = function() pcall(reset) end
	_G._nv_haptic = function(kind, source) pcall(fire, kind, source) end
end
