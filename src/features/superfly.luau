return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
local getRootPart = env.getRootPart
local runService = env.runService
	local sf = _G._nvSuperfly or {
		enabled = false,
		conn = nil,
		state = "",
		hum = nil,
		animator = nil,
		anims = {},
		tracks = {},
		currentTrack = nil,
		sF = 0, sS = 0, sV = 0,
		lastMoveAt = 0,
		pendingState = "idle",
		pendingAt = 0,
		ids = {
			idle = 98353973763565,
			forward = 123269449592573,
			backward = 101457848070067,
			left = 123269449592573,
			right = 123269449592573,
			up = 102256275785620,
			down = 616108001,
		},
	}
	_G._nvSuperfly = sf
	sf.stopTracks = function()
		if sf.conn then sf.conn:Disconnect()  sf.conn = nil end
		for _, tr in sf.tracks do pcall(function() tr:Stop(0.15) end) end
		sf.tracks = {}
		sf.anims = {}
		sf.currentTrack = nil
		sf.hum = nil
		sf.animator = nil
		sf.state = ""
		sf.sF, sf.sS, sf.sV = 0, 0, 0
		sf.lastMoveAt = 0
		sf.pendingState = "idle"
		sf.pendingAt = 0
	end
	sf.resolveAnim = function(id)
		local ok, objs = pcall(function()
			return game:GetObjects("rbxassetid://" .. tostring(id))
		end)
		if ok and objs and #objs > 0 then
			local obj = objs[1]
			if obj:IsA("Animation") then return obj end
			local found = obj:FindFirstChildWhichIsA("Animation", true)
			if found then return found end
			local kfs = nil
			if obj:IsA("KeyframeSequence") then
				kfs = obj
			else
				kfs = obj:FindFirstChildWhichIsA("KeyframeSequence", true)
			end
			if kfs then
				local okReg, contentId = pcall(function()
					return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(kfs)
				end)
				if okReg and contentId then
					local animFromKfs = createInstance("Animation", { AnimationId = contentId })
					return animFromKfs
				end
			end
		end
		local anim = createInstance("Animation", { AnimationId = "rbxassetid://" .. tostring(id) })
		return anim
	end
	local function isTrack(tr)
		return typeof(tr) == "Instance" and tr:IsA("AnimationTrack")
	end
	local function ensureAnimator(hum)
		if sf.hum == hum and sf.animator then return sf.animator end
		sf.hum = hum
		sf.animator = hum:FindFirstChildOfClass("Animator")
		if not sf.animator then
			sf.animator = createInstance("Animator", { Parent = hum })
		end
		sf.tracks = {}
		sf.currentTrack = nil
		sf.state = ""
		return sf.animator
	end
	local function loadTrackForId(hum, id)
		local animator = ensureAnimator(hum)
		local emoteTrack = nil
		local okEmote, emoteOk, tr = pcall(function()
			if hum.PlayEmoteAndGetAnimTrackById then
				return hum:PlayEmoteAndGetAnimTrackById(tonumber(id))
			end
			return nil
		end)
		if okEmote and emoteOk and isTrack(tr) then
			emoteTrack = tr
			pcall(function() emoteTrack:Stop(0) end)
		end
		if emoteTrack then
			pcall(function() emoteTrack.Priority = Enum.AnimationPriority.Action4 end)
			pcall(function() emoteTrack.Looped = true end)
			return emoteTrack
		end
		local anim = sf.resolveAnim(id)
		local ok, loaded = pcall(function() return animator:LoadAnimation(anim) end)
		if ok and isTrack(loaded) then
			loaded.Priority = Enum.AnimationPriority.Action4
			loaded.Looped = true
			return loaded
		end
		return nil
	end
	local function getStateTrack(hum, state)
		local cached = sf.tracks[state]
		if isTrack(cached) then return cached end
		local id = sf.ids[state] or sf.ids.idle
		local tr = id and loadTrackForId(hum, id) or nil
		if (not tr) and state ~= "idle" then
			tr = sf.tracks.idle
			if not isTrack(tr) then tr = sf.ids.idle and loadTrackForId(hum, sf.ids.idle) or nil end
		end
		if isTrack(tr) then sf.tracks[state] = tr end
		return isTrack(tr) and tr or nil
	end
	_G._nvSuperflyStart = function()
		sf.enabled = true
		if sf.conn then sf.conn:Disconnect()  sf.conn = nil end
		sf.conn = runService.RenderStepped:Connect(function()
			if not sf.enabled or not _G._nvMove.FLYING then return end
			local char = _nvL.lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = getRootPart(char)
			if not hum or not root then return end

			local lv = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
			local vx, vy, vz = lv.X, lv.Y, lv.Z
			local hspd = math.sqrt(vx * vx + vz * vz)
			local _tspd = math.sqrt(vx * vx + vy * vy + vz * vz)
			local now = os.clock()

			local flySpeed = (_G._nvMove and _G._nvMove.iyflyspeed) or 1
			local moveThresh = math.max(10, flySpeed * 50 * 0.4)

			local state = "idle"
			if math.abs(vy) > moveThresh and math.abs(vy) >= (hspd * 0.9) then
				state = (vy > 0) and "up" or "down"
			elseif hspd > moveThresh then
				state = (vz > 0) and "backward" or "forward"
			end

			if sf.pendingState ~= state then
				sf.pendingState = state
				sf.pendingAt = now
			end
			local holdFor = (state == "idle") and 0.05 or 0.12
			if state ~= sf.state and (now - (sf.pendingAt or now)) < holdFor then
				state = sf.state
			end

			local desired = getStateTrack(hum, state)
			if isTrack(desired) then
				local fade = (state == "idle") and 0.14 or 0.3
				if sf.currentTrack ~= desired then
					if isTrack(sf.currentTrack) and sf.currentTrack.IsPlaying then
						pcall(function() sf.currentTrack:Stop(fade) end)
					end
					pcall(function() desired:Play(fade, 1, 1) end)
					sf.currentTrack = desired
					sf.state = state
				elseif not desired.IsPlaying then
					pcall(function() desired:Play(fade, 1, 1) end)
				end
			end
		end)
	end
end
