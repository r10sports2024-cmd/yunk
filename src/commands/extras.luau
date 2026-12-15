return function(env)
local _nvL = env._nvL
local _request = env._request
local cmdReg = env.cmdReg
local findPlayers = env.findPlayers
local getRootPart = env.getRootPart
local listPanel = env.listPanel
local players = env.players
local reg = env.reg
local runService = env.runService
local userInputService = env.userInputService
	local lighting = game:GetService("Lighting")
	local lp = players.LocalPlayer
	local live = {}
	local function add(cat, name, desc, args, aliases, fn)
		reg(name, desc, args, aliases, fn)
		cmdReg[#cmdReg].cat = cat
		cmdReg[#cmdReg].exact = true
	end
	local function stop(name)
		if live[name] then live[name]() live[name] = nil end
	end
	local function toggle(cat, name, aliases, desc, args, title, start)
		add(cat, name, desc, args, aliases, function(a)
			stop(name)
			local undo = start(a)
			if not undo then return false end
			live[name] = undo
			_nvL.notify(title, "On")
		end)
		add(cat, "un" .. name, "Turn off " .. title:lower(), "", {}, function()
			local undo = live[name]
			live[name] = nil
			if undo then undo() end
			_nvL.notify(title, "Off")
		end)
	end
	local function rest(a, from)
		return table.concat(a, " ", from):match("^%s*(.-)%s*$")
	end
	local function myParts()
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		return char, hum, char and getRootPart(char)
	end
	local function otherPlayer(q, title)
		local p = q and q ~= "" and findPlayers(q)[1] or nil
		if not p or p == lp then
			_nvL.notify(title, "Pick another player")
			return nil
		end
		return p
	end

	local CLOCKS = {"irltime", "loopday", "loopnight"}
	local function stopClocks(except)
		for _, other in CLOCKS do
			if other ~= except and live[other] then
				stop(other)
				if _G._nvMarkCmdToggle then pcall(_G._nvMarkCmdToggle, other, false) end
			end
		end
		if _G._nv_syncEffectPanels then task.defer(_G._nv_syncEffectPanels) end
	end
	local function holdClock(name, aliases, desc, title, hour)
		toggle("world", name, aliases, desc, "", title, function()
			stopClocks(name)
			local before = lighting.ClockTime
			local conn = runService.Heartbeat:Connect(function()
				lighting.ClockTime = hour()
			end)
			return function()
				conn:Disconnect()
				lighting.ClockTime = before
			end
		end)
	end
	holdClock("irltime", {"realtime"}, "Match the in-game time to your real clock", "Real time", function()
		local t = os.date("*t")
		return t.hour + t.min / 60 + t.sec / 3600
	end)
	holdClock("loopday", {}, "Keep it daytime even if the game changes it", "Loop day", function() return 14 end)
	holdClock("loopnight", {}, "Keep it night even if the game changes it", "Loop night", function() return 0 end)

	local LIGHT_KEYS = {
		"Ambient", "Brightness", "ClockTime", "ColorShift_Bottom", "ColorShift_Top", "EnvironmentDiffuseScale",
		"EnvironmentSpecularScale", "ExposureCompensation", "FogColor", "FogEnd", "FogStart", "GeographicLatitude",
		"GlobalShadows", "OutdoorAmbient", "ShadowSoftness",
	}
	local joinLighting = {}
	for _, k in LIGHT_KEYS do
		pcall(function() joinLighting[k] = lighting[k] end)
	end
	add("world", "restorelighting", "Put the lighting back to how it was when Yunk loaded", "", {"resetlights"}, function()
		stopClocks(nil)
		for k, v in joinLighting do
			pcall(function() lighting[k] = v end)
		end
		_nvL.notify("Lighting", "Back to how it was when Yunk loaded")
	end)

	add("movement", "gotospawn", "Go to a spawn point, your team's when there is one", "", {"tospawn"}, function()
		local _, _, root = myParts()
		if not root then return false end
		local mine, neutral, any
		for _, d in workspace:GetDescendants() do
			if d:IsA("SpawnLocation") and d.Enabled then
				any = any or d
				if d.Neutral then
					neutral = neutral or d
				elseif d.TeamColor == lp.TeamColor then
					mine = mine or d
				end
			end
		end
		local spawn = mine or neutral or any
		if not spawn then
			_nvL.notify("Spawn", "This game has no spawn points")
			return false
		end
		root.CFrame = spawn.CFrame + Vector3.new(0, spawn.Size.Y / 2 + 3, 0)
	end)

	add("movement", "walktopart", "Walk to the nearest part with a name", "<name>", {}, function(a)
		local q = rest(a, 2):lower()
		local _, hum, root = myParts()
		if not (hum and root) then return false end
		if q == "" then
			_nvL.notify("Walk to part", "Add a part name, like walktopart door")
			return false
		end
		local best, bestDist
		for _, d in workspace:GetDescendants() do
			if d:IsA("BasePart") and d.Name:lower():find(q, 1, true) and not d:IsDescendantOf(lp.Character) then
				local dist = (d.Position - root.Position).Magnitude
				if not bestDist or dist < bestDist then best, bestDist = d, dist end
			end
		end
		if not best then
			_nvL.notify("Walk to part", "No part called " .. q)
			return false
		end
		hum:MoveTo(best.Position)
		_nvL.notify("Walk to part", "Walking to " .. best.Name)
	end)

	toggle("movement", "autofollow", {"followplayer"}, "Keep walking after a player", "<player>", "Follow", function(a)
		local target = otherPlayer(a[2], "Follow")
		if not target then return nil end
		local running = true
		task.spawn(function()
			while running do
				local _, hum, root = myParts()
				local troot = target.Character and getRootPart(target.Character)
				if not target.Parent then break end
				if hum and root and troot and (troot.Position - root.Position).Magnitude > 6 then
					hum:MoveTo(troot.Position - troot.CFrame.LookVector * 3)
				end
				task.wait(0.2)
			end
		end)
		return function()
			running = false
			local _, hum, root = myParts()
			if hum and root then hum:MoveTo(root.Position) end
		end
	end)

	add("movement", "pathfindwalkto", "Walk to a player and find a way around walls", "<player>", {}, function(a)
		local target = otherPlayer(a[2], "Path")
		local troot = target and target.Character and getRootPart(target.Character)
		if not troot then
			if target then _nvL.notify("Path", target.DisplayName .. " has no character right now") end
			return false
		end
		local p = troot.Position
		return _nvL.execCmd(string.format("pathfind %.1f,%.1f,%.1f", p.X, p.Y, p.Z))
	end)

	add("character", "clearhats", "Take off your hats and accessories, only you see it", "", {"removehats"}, function()
		local char = lp.Character
		if not char then return false end
		local n = 0
		for _, d in char:GetChildren() do
			if d:IsA("Accessory") then
				d:Destroy()
				n += 1
			end
		end
		_nvL.notify("Hats", n == 0 and "You aren't wearing any" or ("Took off " .. n .. ", only you see it"))
	end)

	toggle("view", "freemouse", {}, "Keep your mouse free, even in games that lock it", "", "Free mouse", function()
		local conn = runService.RenderStepped:Connect(function()
			if userInputService.MouseBehavior ~= Enum.MouseBehavior.Default then userInputService.MouseBehavior = Enum.MouseBehavior.Default end
			if not userInputService.MouseIconEnabled then userInputService.MouseIconEnabled = true end
		end)
		return function() conn:Disconnect() end
	end)

	local gameSettings = UserSettings():GetService("UserGameSettings")
	add("view", "sensitivity", "Set your camera sensitivity, 1 is normal", "<0.1 to 4>", {"sens"}, function(a)
		local n = tonumber(a[2])
		if not n then
			_nvL.notify("Sensitivity", string.format("It's %.2f right now", gameSettings.MouseSensitivity))
			return
		end
		gameSettings.MouseSensitivity = math.clamp(n, 0.1, 4)
		_nvL.notify("Sensitivity", string.format("Set to %.2f", gameSettings.MouseSensitivity))
	end)

	toggle("view", "streamermode", {"hidenames"}, "Hide other players' names and health bars on your screen", "", "Streamer mode", function()
		local saved, conns = {}, {}
		local function hide(char)
			local hum = char and char:WaitForChild("Humanoid", 5)
			if hum and hum:IsA("Humanoid") then
				if saved[hum] == nil then saved[hum] = hum.DisplayDistanceType end
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
		local function watch(p)
			if p == lp then return end
			if p.Character then task.spawn(hide, p.Character) end
			conns[#conns + 1] = p.CharacterAdded:Connect(hide)
		end
		for _, p in players:GetPlayers() do watch(p) end
		conns[#conns + 1] = players.PlayerAdded:Connect(watch)
		return function()
			for _, c in conns do c:Disconnect() end
			for hum, old in saved do
				if hum.Parent then hum.DisplayDistanceType = old end
			end
		end
	end)

	local function copy(title, value, done)
		local cb = setclipboard or toclipboard
		if not cb then
			_nvL.notify(title, tostring(value), 8)
			return
		end
		pcall(cb, tostring(value))
		_nvL.notify(title, done or "Copied")
	end
	add("misc", "gameid", "Copy this game's place, game and server ids", "", {"ids"}, function()
		copy("Game ids", string.format("Place %d, game %d, server %s", game.PlaceId, game.GameId, game.JobId), "Copied the place, game and server ids")
	end)
	add("misc", "robloxversion", "See which Roblox version you're on", "", {"rbxversion"}, function()
		local ok, v = pcall(version)
		_nvL.notify("Roblox version", ok and tostring(v) or "Your executor doesn't share it")
	end)
	add("misc", "instances", "Count how many things are in this game", "", {"instancecount"}, function()
		_nvL.notify("Instances", string.format("%d in the workspace, %d in the whole game", #workspace:GetDescendants(), #game:GetDescendants()), 6)
	end)

	local soundPanel
	local function showSounds()
		soundPanel = soundPanel or listPanel("Playing sounds", {w = 320, maxH = 420})
		local rows = {}
		for _, d in game:GetDescendants() do
			if d:IsA("Sound") and d.IsPlaying and d.Volume > 0 and not d.Name:find("^Yunk") and not d:IsDescendantOf(game:GetService("CoreGui")) then
				local id = tostring(d.SoundId):match("%d+") or ""
				rows[#rows + 1] = {
					title = d.Name,
					sub = (id ~= "" and ("Id " .. id .. ", ") or "") .. "volume " .. string.format("%.1f", d.Volume),
					buttons = {
						{label = "Copy id", icon = "copy", run = function() copy("Sound", id) end},
						{label = "Stop", icon = "stop", run = function() d:Stop() showSounds() end},
					},
				}
			end
		end
		soundPanel.show(rows, "Nothing is playing right now")
	end
	add("misc", "playingaudios", "See every sound that's playing and copy or stop it", "", {"sounds"}, showSounds)

	add("misc", "notify", "Show your own notification, handy in binds", "<text>", {"note"}, function(a)
		local text = rest(a, 2)
		if text == "" then return false end
		_nvL.notify("Note", text, 5)
	end)

	add("misc", "timedcmd", "Run a command after a few seconds", "<seconds> <command>", {"delaycmd"}, function(a)
		local secs, cmd = tonumber(a[2]), rest(a, 3)
		if not secs or cmd == "" then
			_nvL.notify("Timed command", "Use it like timedcmd 5 fly")
			return false
		end
		secs = math.clamp(secs, 0, 3600)
		task.delay(secs, function() _nvL.execCmd(cmd) end)
		_nvL.notify("Timed command", string.format("Runs %s in %ss", cmd, secs))
	end)

	add("misc", "cmdinfo", "See what a command does and how to use it", "<command>", {"whatis"}, function(a)
		local q = (a[2] or ""):lower()
		if q == "" then return false end
		for _, c in cmdReg do
			local hit = c.name == q
			if not hit and type(c.aliases) == "table" then hit = table.find(c.aliases, q) ~= nil end
			if hit then
				local usage = c.name .. ((c.args and c.args ~= "") and (" " .. c.args) or "")
				local also = type(c.aliases) == "table" and #c.aliases > 0 and (". Also works as " .. table.concat(c.aliases, ", ")) or ""
				_nvL.notify(c.name, (c.desc or "") .. ". Use it like " .. usage .. also, 8)
				return
			end
		end
		_nvL.notify("Command info", "No command called " .. q)
	end)

	local http = game:GetService("HttpService")
	local function readJson(path)
		local ok, data = pcall(function() return isfile(path) and http:JSONDecode(readfile(path)) end)
		return ok and type(data) == "table" and data or {}
	end
	local function writeJson(path, data)
		pcall(function()
			if not isfolder("Yunk") then makefolder("Yunk") end
			writefile(path, http:JSONEncode(data))
		end)
	end
	local function eachCharacter(fn, includeMe)
		local conns = {}
		local function watch(p)
			if p == lp and not includeMe then return end
			if p.Character then task.spawn(fn, p.Character, p) end
			conns[#conns + 1] = p.CharacterAdded:Connect(function(c) fn(c, p) end)
		end
		for _, p in players:GetPlayers() do watch(p) end
		conns[#conns + 1] = players.PlayerAdded:Connect(watch)
		return function() for _, c in conns do c:Disconnect() end end
	end
	local function onMine(fn)
		if lp.Character then task.spawn(fn, lp.Character) end
		return lp.CharacterAdded:Connect(fn)
	end

	add("world", "ambient", "Tint the shadows and indoor light, reset puts it back", "<r g b | reset>", {}, function(a)
		if (a[2] or ""):lower() == "reset" then
			lighting.Ambient = joinLighting.Ambient or lighting.Ambient
			lighting.OutdoorAmbient = joinLighting.OutdoorAmbient or lighting.OutdoorAmbient
			_nvL.notify("Ambient", "Back to normal")
			return
		end
		local r, g, b = tonumber(a[2]), tonumber(a[3]), tonumber(a[4])
		if not (r and g and b) then
			_nvL.notify("Ambient", "Use it like ambient 255 120 60")
			return false
		end
		local col = Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
		lighting.Ambient, lighting.OutdoorAmbient = col, col
		_nvL.notify("Ambient", "Set")
	end)

	local hiddenAtmosphere
	add("world", "atmosphere", "Change the haze in the air, off hides it and on brings it back", "<0 to 1 | off | on>", {}, function(a)
		local arg = (a[2] or ""):lower()
		local atmo = lighting:FindFirstChildOfClass("Atmosphere")
		if arg == "off" then
			if not atmo then _nvL.notify("Atmosphere", "There's none to hide") return end
			hiddenAtmosphere = atmo
			atmo.Parent = nil
			_nvL.notify("Atmosphere", "Hidden")
			return
		end
		if arg == "on" then
			if hiddenAtmosphere then hiddenAtmosphere.Parent = lighting hiddenAtmosphere = nil end
			_nvL.notify("Atmosphere", "Back")
			return
		end
		local n = tonumber(arg)
		if not n then
			_nvL.notify("Atmosphere", "Use a number from 0 to 1, or off and on")
			return false
		end
		if not atmo then
			atmo = Instance.new("Atmosphere")
			atmo.Name = "YunkAtmosphere"
			atmo.Parent = lighting
		end
		atmo.Density = math.clamp(n, 0, 1)
		_nvL.notify("Atmosphere", string.format("Density %.2f", atmo.Density))
	end)

	toggle("world", "nightmare", {}, "Turn the lights down to a dark red horror look", "", "Nightmare", function()
		local keys = {"Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogColor", "FogStart", "FogEnd"}
		local saved = {}
		for _, k in keys do saved[k] = lighting[k] end
		local atmo = lighting:FindFirstChildOfClass("Atmosphere")
		if atmo then atmo.Parent = nil end
		local look = {
			Ambient = Color3.fromRGB(70, 0, 0), OutdoorAmbient = Color3.fromRGB(40, 0, 0), Brightness = 0,
			ClockTime = 0, FogColor = Color3.fromRGB(25, 0, 0), FogStart = 0, FogEnd = 140,
		}
		local conn = runService.Heartbeat:Connect(function()
			for k, v in look do
				if lighting[k] ~= v then lighting[k] = v end
			end
		end)
		return function()
			conn:Disconnect()
			for k, v in saved do lighting[k] = v end
			if atmo then atmo.Parent = lighting end
		end
	end)

	toggle("misc", "darkbubbles", {}, "Make chat bubbles dark with white text", "", "Dark bubbles", function()
		local tcs = game:GetService("TextChatService")
		local cfg = tcs:FindFirstChildOfClass("BubbleChatConfiguration")
		if tcs.ChatVersion ~= Enum.ChatVersion.TextChatService or not cfg then
			_nvL.notify("Dark bubbles", "This game uses the old chat, so bubbles can't be styled")
			return nil
		end
		local old = {cfg.BackgroundColor3, cfg.TextColor3, cfg.BackgroundTransparency}
		cfg.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
		cfg.TextColor3 = Color3.fromRGB(240, 240, 244)
		cfg.BackgroundTransparency = 0.1
		return function()
			cfg.BackgroundColor3, cfg.TextColor3, cfg.BackgroundTransparency = old[1], old[2], old[3]
		end
	end)

	local function hideLimbs(name, title, desc, match)
		toggle("character", name, {}, desc, "", title, function()
			local conn = runService.RenderStepped:Connect(function()
				local char = lp.Character
				if not char then return end
				for _, d in char:GetChildren() do
					if d:IsA("BasePart") and match(d.Name) then d.LocalTransparencyModifier = 1 end
				end
			end)
			return function()
				conn:Disconnect()
				local char = lp.Character
				if not char then return end
				for _, d in char:GetChildren() do
					if d:IsA("BasePart") and match(d.Name) then d.LocalTransparencyModifier = 0 end
				end
			end
		end)
	end
	local function isArm(n) return n:find("Arm") ~= nil or n:find("Hand") ~= nil end
	local function isLeg(n) return n:find("Leg") ~= nil or n:find("Foot") ~= nil end
	hideLimbs("noarms", "No arms", "Hide your arms, only you see it", isArm)
	hideLimbs("nolegs", "No legs", "Hide your legs, only you see it", isLeg)
	hideLimbs("nolimbs", "No limbs", "Hide your arms and legs, only you see it", function(n) return isArm(n) or isLeg(n) end)

	toggle("character", "hidename", {}, "Hide the name over your own head, only you see it", "", "Hide name", function()
		local saved = {}
		local conn = onMine(function(char)
			local hum = char:WaitForChild("Humanoid", 5)
			if not (hum and hum:IsA("Humanoid")) then return end
			if saved[hum] == nil then saved[hum] = hum.DisplayDistanceType end
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end)
		return function()
			conn:Disconnect()
			for hum, old in saved do
				if hum.Parent then hum.DisplayDistanceType = old end
			end
		end
	end)

	add("view", "removecustomnametag", "Remove custom name tags games put over players' heads, on your side", "", {"nocustomtags"}, function()
		local n = 0
		for _, p in players:GetPlayers() do
			if p.Character then
				for _, d in p.Character:GetDescendants() do
					if d:IsA("BillboardGui") then
						d:Destroy()
						n += 1
					end
				end
			end
		end
		_nvL.notify("Name tags", n == 0 and "No custom name tags here" or ("Removed " .. n .. " on your side"))
	end)

	toggle("view", "displaynames", {"showusernames"}, "Show usernames over heads instead of display names", "", "Usernames", function()
		local saved = {}
		local unwatch = eachCharacter(function(char, p)
			local hum = char:WaitForChild("Humanoid", 5)
			if not (hum and hum:IsA("Humanoid")) then return end
			if saved[hum] == nil then saved[hum] = hum.DisplayName end
			hum.DisplayName = p.Name
		end, true)
		return function()
			unwatch()
			for hum, old in saved do
				if hum.Parent then hum.DisplayName = old end
			end
		end
	end)

	local materialBefore = {}
	add("character", "material", "Change what your body is made of, only you see it", "<name | reset>", {"bodymaterial"}, function(a)
		local char = lp.Character
		if not char then return false end
		local arg = rest(a, 2)
		if arg:lower() == "reset" then
			for part, m in materialBefore do
				if part.Parent then part.Material = m end
			end
			table.clear(materialBefore)
			_nvL.notify("Material", "Back to normal")
			return
		end
		local mat
		for _, m in Enum.Material:GetEnumItems() do
			if m.Name:lower() == arg:lower() then mat = m end
		end
		if not mat then
			_nvL.notify("Material", "Try neon, glass, forcefield, foil or wood")
			return false
		end
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
				if materialBefore[d] == nil then materialBefore[d] = d.Material end
				d.Material = mat
			end
		end
		_nvL.notify("Material", mat.Name)
	end)

	toggle("character", "antitouch", {}, "Stop your body from touching things, so touch traps can't hit you", "", "Anti touch", function()
		local saved = {}
		local function apply(char)
			for _, d in char:GetDescendants() do
				if d:IsA("BasePart") then
					if saved[d] == nil then saved[d] = d.CanTouch end
					d.CanTouch = false
				end
			end
		end
		local conns = {}
		table.insert(conns, onMine(function(char)
			apply(char)
			conns[#conns + 1] = char.DescendantAdded:Connect(function(d)
				if d:IsA("BasePart") then
					if saved[d] == nil then saved[d] = d.CanTouch end
					d.CanTouch = false
				end
			end)
		end))
		return function()
			for _, c in conns do c:Disconnect() end
			for part, v in saved do
				if part.Parent then part.CanTouch = v end
			end
		end
	end)

	add("misc", "copydisplay", "Copy a player's display name and username", "<player>", {}, function(a)
		local p = a[2] and findPlayers(a[2])[1]
		if not p then _nvL.notify("Copy name", "Pick a player") return false end
		copy("Copy name", p.DisplayName .. " (@" .. p.Name .. ")", "Copied " .. p.DisplayName)
	end)

	local function myTools()
		local list = {}
		local char = lp.Character
		if char then
			for _, d in char:GetChildren() do
				if d:IsA("Tool") then list[#list + 1] = d end
			end
		end
		local pack = lp:FindFirstChildOfClass("Backpack")
		if pack then
			for _, d in pack:GetChildren() do
				if d:IsA("Tool") then list[#list + 1] = d end
			end
		end
		return list
	end

	add("misc", "deletetools", "Delete every tool you have, on your side", "", {}, function()
		local list = myTools()
		for _, t in list do t:Destroy() end
		_nvL.notify("Tools", #list == 0 and "You don't have any tools" or ("Deleted " .. #list .. " on your side"))
	end)
	add("misc", "deleteselectedtool", "Delete the tool in your hand, on your side", "", {"deleteheld"}, function()
		local t = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
		if not t then _nvL.notify("Tools", "You're not holding anything") return false end
		local name = t.Name
		t:Destroy()
		_nvL.notify("Tools", "Deleted " .. name .. " on your side")
	end)
	add("misc", "removespecifictool", "Delete your tools with a name, on your side", "<name>", {"deletetool"}, function(a)
		local q = rest(a, 2):lower()
		if q == "" then _nvL.notify("Tools", "Add a tool name") return false end
		local n = 0
		for _, t in myTools() do
			if t.Name:lower():find(q, 1, true) then t:Destroy() n += 1 end
		end
		_nvL.notify("Tools", n == 0 and ("No tool called " .. q) or ("Deleted " .. n .. " on your side"))
	end)

	add("misc", "copytools", "Copy the tools a player is holding into your backpack, only you have them", "<player>", {}, function(a)
		local target = otherPlayer(a[2], "Copy tools")
		if not target then return false end
		local pack = lp:FindFirstChildOfClass("Backpack")
		if not pack then return false end
		local n = 0
		for _, holder in {target.Character, target:FindFirstChildOfClass("Backpack")} do
			if holder then
				for _, t in holder:GetChildren() do
					if t:IsA("Tool") then
						local ok = pcall(function() t:Clone().Parent = pack end)
						if ok then n += 1 end
					end
				end
			end
		end
		_nvL.notify("Copy tools", n == 0 and (target.DisplayName .. " isn't holding anything you can copy") or ("Copied " .. n .. ", only you have them"))
	end)

	local function promptToggle(name, title, desc, prop, value)
		toggle("misc", name, {}, desc, "", title, function()
			local saved = {}
			local function apply(d)
				if d:IsA("ProximityPrompt") then
					if saved[d] == nil then saved[d] = d[prop] end
					d[prop] = value
				end
			end
			for _, d in workspace:GetDescendants() do apply(d) end
			local conn = workspace.DescendantAdded:Connect(apply)
			return function()
				conn:Disconnect()
				for prompt, v in saved do
					if prompt.Parent then prompt[prop] = v end
				end
			end
		end)
	end
	promptToggle("promptwalls", "Prompts through walls", "Use prompts even when a wall is in the way", "RequiresLineOfSight", false)

	toggle("misc", "partname", {"whatpart"}, "Click a part to see its name and copy where it is", "", "Part name", function()
		local mouse = lp:GetMouse()
		local conn = userInputService.InputBegan:Connect(function(input, busy)
			if busy or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			local part = mouse.Target
			if not part then return end
			copy(part.Name, part:GetFullName(), part.ClassName .. ", path copied")
		end)
		return function() conn:Disconnect() end
	end)

	add("movement", "gotonpcs", "Go to the nearest NPC", "", {"gotonpc"}, function()
		local _, _, root = myParts()
		if not root then return false end
		local best, bestDist
		for _, d in workspace:GetDescendants() do
			if d:IsA("Humanoid") and d.Health > 0 then
				local model = d.Parent
				local troot = model and model:IsA("Model") and getRootPart(model)
				if troot and not players:GetPlayerFromCharacter(model) then
					local dist = (troot.Position - root.Position).Magnitude
					if not bestDist or dist < bestDist then best, bestDist = troot, dist end
				end
			end
		end
		if not best then _nvL.notify("NPCs", "There are no NPCs here") return false end
		root.CFrame = best.CFrame * CFrame.new(0, 0, -4) * CFrame.Angles(0, math.pi, 0)
		_nvL.notify("NPCs", "Went to " .. best.Parent.Name)
	end)

	local function sitIn(name, class, title, desc)
		add("movement", name, desc, "", {}, function()
			local _, hum, root = myParts()
			if not (hum and root) then return false end
			local best, bestDist
			for _, d in workspace:GetDescendants() do
				if d:IsA(class) and (class ~= "Seat" or not d:IsA("VehicleSeat")) and not d.Occupant and not d.Disabled then
					local dist = (d.Position - root.Position).Magnitude
					if not bestDist or dist < bestDist then best, bestDist = d, dist end
				end
			end
			if not best then _nvL.notify(title, "There's no free one here") return false end
			root.CFrame = best.CFrame + Vector3.new(0, 2, 0)
			task.wait(0.1)
			pcall(function() best:Sit(hum) end)
		end)
	end
	sitIn("seat", "Seat", "Seat", "Sit in the nearest free seat")
	sitIn("vehicleseat", "VehicleSeat", "Vehicle seat", "Get in the nearest free vehicle seat")

	toggle("view", "crosshair", {}, "Put a small dot in the middle of your screen", "", "Crosshair", function()
		local gui = Instance.new("ScreenGui")
		gui.Name = "NV_Crosshair"
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 50
		local dot = Instance.new("Frame")
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.Size = UDim2.fromOffset(6, 6)
		dot.BackgroundColor3 = Color3.new(1, 1, 1)
		dot.BorderSizePixel = 0
		dot.Parent = gui
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
		local ring = Instance.new("UIStroke", dot)
		ring.Color = Color3.new(0, 0, 0)
		ring.Transparency = 0.4
		ring.Thickness = 1.5
		local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
		if not ok then gui.Parent = lp:WaitForChild("PlayerGui") end
		return function() gui:Destroy() end
	end)

	local animPanel
	local function showAnims()
		animPanel = animPanel or listPanel("Your animations", {w = 320, maxH = 420})
		local _, hum = myParts()
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		local rows = {}
		for _, track in animator and animator:GetPlayingAnimationTracks() or {} do
			local id = tostring(track.Animation and track.Animation.AnimationId or ""):match("%d+") or ""
			rows[#rows + 1] = {
				title = track.Name ~= "" and track.Name or "Animation",
				sub = (id ~= "" and ("Id " .. id .. ", ") or "") .. string.format("speed %.1f", track.Speed),
				buttons = {{label = "Copy id", icon = "copy", run = function() copy("Animation", id) end}},
			}
		end
		animPanel.show(rows, "No animations are playing")
	end
	add("character", "animdata", "See the animations playing on you and copy their ids", "", {"animids"}, showAnims)

	local testSound
	add("misc", "testaudio", "Play a sound id to hear it, run it again to stop", "<id>", {"previewsound"}, function(a)
		if testSound then
			testSound:Destroy()
			testSound = nil
			if not a[2] then _nvL.notify("Test audio", "Stopped") return end
		end
		local id = tostring(a[2] or ""):match("%d+")
		if not id then _nvL.notify("Test audio", "Add a sound id") return false end
		testSound = Instance.new("Sound")
		testSound.SoundId = "rbxassetid://" .. id
		testSound.Volume = 1
		testSound.Parent = game:GetService("SoundService")
		testSound:Play()
		_nvL.notify("Test audio", "Playing " .. id .. ", run testaudio again to stop")
	end)

	toggle("misc", "supermute", {}, "Mute every sound in the game, on your side", "", "Mute all", function()
		local hush = Instance.new("SoundGroup")
		hush.Name = "NV_SuperMute"
		hush.Volume = 0
		hush.Parent = game:GetService("SoundService")
		local saved = {}
		local function quiet(s)
			if s:IsA("Sound") and s ~= testSound then
				if saved[s] == nil then saved[s] = s.SoundGroup or false end
				s.SoundGroup = hush
			end
		end
		for _, d in game:GetDescendants() do pcall(quiet, d) end
		local conn = game.DescendantAdded:Connect(function(d) pcall(quiet, d) end)
		return function()
			conn:Disconnect()
			for s, g in saved do
				if s.Parent then pcall(function() s.SoundGroup = g or nil end) end
			end
			hush:Destroy()
		end
	end)

	add("misc", "invitefriends", "Open the invite friends window for this game", "", {"invite"}, function()
		local ok = pcall(function() game:GetService("SocialService"):PromptGameInvite(lp) end)
		if not ok then _nvL.notify("Invite", "This game doesn't allow invites") return false end
	end)
	add("misc", "exit", "Close Roblox", "", {"quit"}, function()
		game:Shutdown()
	end)
	add("misc", "teleporttoplace", "Join another game by its place id", "<place id>", {"joinplace"}, function(a)
		local id = tonumber(a[2])
		if not id then _nvL.notify("Join game", "Add a place id") return false end
		_nvL.notify("Join game", "Joining " .. id)
		local ok = pcall(function() game:GetService("TeleportService"):Teleport(id, lp) end)
		if not ok then _nvL.notify("Join game", "Couldn't join that place") return false end
	end)

	local COMBOS = "Yunk/combos.json"
	local function runCombo(steps)
		task.spawn(function()
			for _, step in steps do
				if step ~= "" then
					pcall(_nvL.execCmd, step)
					task.wait(0.15)
				end
			end
		end)
	end
	local function splitSteps(text)
		local steps = {}
		for step in (text .. ";"):gmatch("(.-);") do
			step = step:match("^%s*(.-)%s*$")
			if step ~= "" then steps[#steps + 1] = step end
		end
		return steps
	end
	add("misc", "combonew", "Save a list of commands under one name, split them with ;", "<name> <cmd; cmd>", {"newcombo"}, function(a)
		local name = (a[2] or ""):lower()
		local steps = splitSteps(rest(a, 3))
		if name == "" or #steps == 0 then
			_nvL.notify("Combo", "Use it like combonew start fly; noclip; speed 50")
			return false
		end
		local data = readJson(COMBOS)
		data[name] = steps
		writeJson(COMBOS, data)
		_nvL.notify("Combo", "Saved " .. name .. " with " .. #steps .. " commands")
	end)
	add("misc", "combo", "Run a saved combo", "<name>", {}, function(a)
		local name = (a[2] or ""):lower()
		local steps = readJson(COMBOS)[name]
		if type(steps) ~= "table" then _nvL.notify("Combo", "No combo called " .. name) return false end
		runCombo(steps)
	end)
	local comboPanel
	local function showCombos()
		comboPanel = comboPanel or listPanel("Combos", {w = 320, maxH = 420, style = "inline"})
		local data = readJson(COMBOS)
		local names = {}
		for n in data do names[#names + 1] = n end
		table.sort(names)
		local rows = {}
		for _, n in names do
			rows[#rows + 1] = {
				title = n,
				sub = table.concat(data[n], ", "),
				buttons = {
					{label = "Run", icon = "play", run = function() runCombo(data[n]) end},
					{label = "Delete", icon = "delete", run = function()
						local d = readJson(COMBOS)
						d[n] = nil
						writeJson(COMBOS, d)
						showCombos()
					end},
				},
			}
		end
		comboPanel.show(rows, "Make one with combonew")
	end
	add("misc", "combos", "See your saved combos", "", {"mycombos"}, showCombos)
	add("misc", "combodel", "Delete a saved combo", "<name>", {"delcombo"}, function(a)
		local name = (a[2] or ""):lower()
		local data = readJson(COMBOS)
		if not data[name] then _nvL.notify("Combo", "No combo called " .. name) return false end
		data[name] = nil
		writeJson(COMBOS, data)
		_nvL.notify("Combo", "Deleted " .. name)
	end)

	local vim = game:GetService("VirtualInputManager")
	local function keyOf(name)
		name = tostring(name or "")
		for _, k in Enum.KeyCode:GetEnumItems() do
			if k.Name:lower() == name:lower() then return k end
		end
		return nil
	end
	local function tap(key)
		vim:SendKeyEvent(true, key, false, game)
		task.wait(0.03)
		vim:SendKeyEvent(false, key, false, game)
	end
	add("misc", "firekey", "Press a key once, handy in combos", "<key>", {"presskey"}, function(a)
		local key = keyOf(a[2])
		if not key then _nvL.notify("Press key", "Add a key like E or Space") return false end
		task.spawn(tap, key)
	end)
	toggle("misc", "autokeypress", {"spamkey"}, "Keep pressing a key every few seconds", "<key> <seconds>", "Auto key", function(a)
		local key = keyOf(a[2])
		if not key then _nvL.notify("Auto key", "Add a key like E or Space") return nil end
		local gap = math.max(tonumber(a[3]) or 1, 0.05)
		local running = true
		task.spawn(function()
			while running do
				tap(key)
				task.wait(gap)
			end
		end)
		return function() running = false end
	end)

	local function uwu(text)
		text = text:gsub("[rl]", "w"):gsub("[RL]", "W"):gsub("n([aeiou])", "ny%1"):gsub("N([aeiou])", "Ny%1"):gsub("ove", "uv")
		local tails = {" uwu", " owo", " >w<", " :3"}
		return text .. tails[math.random(#tails)]
	end
	add("misc", "uwuify", "Say something in chat, uwu style", "<text>", {"uwu"}, function(a)
		local text = rest(a, 2)
		if text == "" then _nvL.notify("Uwuify", "Type a message") return false end
		return _nvL.execCmd("chat " .. uwu(text))
	end)

	local function espBy(name, title, desc, args, collect)
		toggle("view", name, {}, desc, args, title, function(a)
			local q = rest(a, 2):lower()
			if q == "" then _nvL.notify(title, "Add a name") return nil end
			local lights, conns, count = {}, {}, 0
			local function mark(inst)
				if lights[inst] or count >= 120 then return end
				count += 1
				local hl = Instance.new("Highlight")
				hl.Name = "NV_FindGlow"
				hl.Adornee = inst
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.FillColor = Color3.fromRGB(245, 197, 66)
				hl.OutlineColor = Color3.fromRGB(245, 197, 66):Lerp(Color3.new(1, 1, 1), 0.55)
				hl.FillTransparency = 0.7
				hl.Parent = _nvL.coreGui or game:GetService("CoreGui")
				lights[inst] = hl
			end
			local found = collect(q, mark, conns)
			if found == 0 then
				for _, c in conns do c:Disconnect() end
				_nvL.notify(title, "Nothing called " .. q)
				return nil
			end
			return function()
				for _, c in conns do c:Disconnect() end
				for _, hl in lights do hl:Destroy() end
			end
		end)
	end
	espBy("modelesp", "Model ESP", "Highlight every model with a name, through walls", "<name>", function(q, mark, conns)
		local n = 0
		for _, d in workspace:GetDescendants() do
			if d:IsA("Model") and d.Name:lower():find(q, 1, true) then mark(d) n += 1 end
		end
		conns[1] = workspace.DescendantAdded:Connect(function(d)
			if d:IsA("Model") and d.Name:lower():find(q, 1, true) then task.defer(mark, d) end
		end)
		return n
	end)
	espBy("folderesp", "Folder ESP", "Highlight everything inside a folder, through walls", "<folder name>", function(q, mark, conns)
		local n = 0
		for _, d in workspace:GetDescendants() do
			if (d:IsA("Folder") or d:IsA("Model")) and d.Name:lower() == q then
				for _, c in d:GetChildren() do
					if c:IsA("Model") or c:IsA("BasePart") then mark(c) n += 1 end
				end
				conns[#conns + 1] = d.ChildAdded:Connect(function(c)
					if c:IsA("Model") or c:IsA("BasePart") then task.defer(mark, c) end
				end)
			end
		end
		return n
	end)

	local function waypointAt(name)
		local data = readJson("Yunk/waypoints.json")
		local c = data[name]
		if c == nil then
			for k, v in data do
				if type(k) == "string" and k:lower() == name:lower() then c = v break end
			end
		end
		if type(c) ~= "table" then return nil end
		local x, y, z = tonumber(c[1] or c.x), tonumber(c[2] or c.y), tonumber(c[3] or c.z)
		return x and y and z and Vector3.new(x, y, z) or nil
	end
	local function waypointCmd(name, title, desc, run)
		add("movement", name, desc, "<waypoint>", {}, function(a)
			local q = rest(a, 2)
			if q == "" then _nvL.notify(title, "Add a waypoint name, see yours with waypoints") return false end
			local pos = waypointAt(q)
			if not pos then _nvL.notify(title, "No waypoint called " .. q) return false end
			return run(pos)
		end)
	end
	waypointCmd("walktowaypoint", "Walk to waypoint", "Walk to a saved waypoint and find a way around walls", function(pos)
		return _nvL.execCmd(string.format("pathfind %.1f,%.1f,%.1f", pos.X, pos.Y, pos.Z))
	end)
	waypointCmd("tweenwaypoint", "Glide to waypoint", "Glide smoothly to a saved waypoint", function(pos)
		return _nvL.execCmd(string.format("tweenpos %.1f %.1f %.1f", pos.X, pos.Y + 3, pos.Z))
	end)
	toggle("view", "hidewaypoints", {}, "Hide your waypoint markers until you turn it off", "", "Hide waypoints", function()
		local hidden, conns = {}, {}
		local function boxes(part, on)
			for _, s in part:GetChildren() do
				if s:IsA("SelectionBox") then s.Visible = on end
			end
		end
		local function hide(d)
			if hidden[d] ~= nil or d.Name:sub(1, 6) ~= "NV_WP_" then return end
			if d:IsA("BasePart") then
				hidden[d] = d.Transparency
				d.Transparency = 1
				boxes(d, false)
			elseif d:IsA("BillboardGui") then
				hidden[d] = true
				d.Enabled = false
			end
		end
		for _, holder in {workspace, _nvL.coreGui} do
			for _, d in holder:GetChildren() do hide(d) end
			conns[#conns + 1] = holder.ChildAdded:Connect(function(d) task.defer(hide, d) end)
		end
		return function()
			for _, c in conns do c:Disconnect() end
			for d, v in hidden do
				if d.Parent and d:IsA("BasePart") then
					d.Transparency = v
					boxes(d, true)
				elseif d.Parent then
					d.Enabled = true
				end
			end
		end
	end)

	local function spotOf(d)
		if d:IsA("BasePart") then return d end
		if d:IsA("Model") then return d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true) end
		local p = d.Parent
		if p and p:IsA("Attachment") then p = p.Parent end
		return p and p:IsA("BasePart") and p or nil
	end
	local function nearestWhere(test)
		local char, _, root = myParts()
		if not root then return nil end
		local best, bestDist
		for _, d in workspace:GetDescendants() do
			if test(d) and not d:IsDescendantOf(char) then
				local spot = spotOf(d)
				if spot then
					local dist = (spot.Position - root.Position).Magnitude
					if not bestDist or dist < bestDist then best, bestDist = d, dist end
				end
			end
		end
		return best, best and spotOf(best), root
	end
	add("movement", "gotoclass", "Go to the nearest thing of a class, like gotoclass SpawnLocation", "<class>", {"gotopartclass"}, function(a)
		local q = rest(a, 2)
		if q == "" then _nvL.notify("Go to class", "Add a class, like gotoclass Seat") return false end
		local low = q:lower()
		local hit, spot, root = nearestWhere(function(d)
			return d.ClassName:lower() == low or d:IsA(q)
		end)
		if not hit then _nvL.notify("Go to class", "Nothing of class " .. q .. " here") return false end
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(spot.Position + Vector3.new(0, spot.Size.Y / 2 + 3, 0))
		_nvL.notify("Go to class", "Went to " .. hit.Name)
	end)
	local function glideTo(name, title, desc, class)
		add("movement", name, desc, "<name>", {}, function(a)
			local q = rest(a, 2):lower()
			if q == "" then _nvL.notify(title, "Add a name") return false end
			local hit, spot = nearestWhere(function(d)
				return d:IsA(class) and d.Name:lower():find(q, 1, true) ~= nil
			end)
			if not hit then _nvL.notify(title, "Nothing called " .. q) return false end
			local p = spot.Position + Vector3.new(0, spot.Size.Y / 2 + 3, 0)
			return _nvL.execCmd(string.format("tweenpos %.1f %.1f %.1f", p.X, p.Y, p.Z))
		end)
	end
	glideTo("tweengotopart", "Glide to part", "Glide smoothly to the nearest part with a name", "BasePart")
	glideTo("tweengotomodel", "Glide to model", "Glide smoothly to the nearest model with a name", "Model")

	local function fetch(url)
		local req = _request or request or http_request
		if req then
			local res = req({Url = url, Method = "GET"})
			return type(res) == "table" and res.Body or nil
		end
		return game:HttpGet(url)
	end
	local serverPanel
	add("misc", "serverlist", "See this game's servers and join one", "", {"servers"}, function()
		serverPanel = serverPanel or listPanel("Servers", {w = 320, maxH = 420})
		task.spawn(function()
			local ok, body = pcall(function()
				return http:JSONDecode(fetch("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"))
			end)
			local list = ok and type(body) == "table" and type(body.data) == "table" and body.data or nil
			if not list then _nvL.notify("Servers", "Couldn't load the servers, try again in a bit") return end
			local rows = {}
			for _, s in list do
				if type(s) == "table" and type(s.id) == "string" and tonumber(s.playing) and tonumber(s.maxPlayers) then
					local here = s.id == game.JobId
					local ping = tonumber(s.ping)
					rows[#rows + 1] = {
						title = s.playing .. " of " .. s.maxPlayers .. " players",
						sub = (ping and (math.floor(ping) .. " ms ping") or "Ping unknown") .. (here and ", you're in this one" or ""),
						buttons = here and {} or {
							{label = "Join", icon = "goto", run = function()
								_nvL.notify("Servers", "Joining")
								game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, lp)
							end},
						},
					}
				end
			end
			serverPanel.show(rows, "No servers found")
		end)
	end)
	add("misc", "health", "See a player's health, or yours", "<player>", {}, function(a)
		local p = lp
		if a[2] and a[2] ~= "" then
			p = findPlayers(a[2])[1]
			if not p then _nvL.notify("Health", "No player called " .. a[2]) return false end
		end
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if not hum then _nvL.notify("Health", "No character to check") return false end
		local function show(v)
			if v == math.huge or v ~= v then return "infinite" end
			return tostring(math.ceil(v))
		end
		_nvL.notify(p.DisplayName, show(hum.Health) .. " of " .. show(hum.MaxHealth) .. " health")
	end)

	add("misc", "droptool", "Drop the tool in your hand", "", {}, function()
		local t = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
		if not t then _nvL.notify("Tools", "You're not holding anything") return false end
		local ok = pcall(function() t.Parent = workspace end)
		_nvL.notify("Tools", ok and ("Dropped " .. t.Name) or "Couldn't drop it")
		if not ok then return false end
	end)
	local heldPanel
	local function showHeld()
		heldPanel = heldPanel or listPanel("Tools", {w = 320, maxH = 420})
		local rows = {}
		for _, p in players:GetPlayers() do
			local held, packed = {}, {}
			for _, t in p.Character and p.Character:GetChildren() or {} do
				if t:IsA("Tool") then held[#held + 1] = t.Name end
			end
			local pack = p:FindFirstChildOfClass("Backpack")
			for _, t in pack and pack:GetChildren() or {} do
				if t:IsA("Tool") then packed[#packed + 1] = t.Name end
			end
			if #held + #packed > 0 then
				local sub = #held > 0 and ("Holding " .. table.concat(held, ", ")) or "Not holding anything"
				if #packed > 0 then sub ..= ", also has " .. table.concat(packed, ", ") end
				rows[#rows + 1] = {
					title = p == lp and "You" or p.DisplayName,
					sub = sub,
					buttons = p == lp and {} or {
						{label = "Copy", icon = "copy", run = function() _nvL.execCmd("copytools " .. p.Name) end},
					},
				}
			end
		end
		heldPanel.show(rows, "Nobody has a tool right now")
	end
	add("misc", "toolview", "See which tools every player has", "", {"whoholds"}, showHeld)
	toggle("misc", "preventtools", {"notools"}, "Put tools away as soon as something puts one in your hand", "", "No tools", function()
		local conns = {}
		local function watch(char)
			local function away()
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then hum:UnequipTools() end
			end
			away()
			conns[#conns + 1] = char.ChildAdded:Connect(function(c)
				if c:IsA("Tool") then task.defer(away) end
			end)
		end
		table.insert(conns, onMine(watch))
		return function() for _, c in conns do c:Disconnect() end end
	end)
	toggle("misc", "disabledrops", {"nodrop"}, "Stop Backspace from dropping your tools", "", "No dropping", function()
		local saved, conns = {}, {}
		local function fix(t)
			if t:IsA("Tool") and saved[t] == nil then
				saved[t] = t.CanBeDropped
				t.CanBeDropped = false
			end
		end
		local function watch(holder)
			for _, t in holder:GetChildren() do fix(t) end
			conns[#conns + 1] = holder.ChildAdded:Connect(fix)
		end
		local pack = lp:FindFirstChildOfClass("Backpack")
		if pack then watch(pack) end
		conns[#conns + 1] = lp.ChildAdded:Connect(function(c)
			if c:IsA("Backpack") then watch(c) end
		end)
		table.insert(conns, onMine(watch))
		return function()
			for _, c in conns do c:Disconnect() end
			for t, v in saved do
				if t.Parent then t.CanBeDropped = v end
			end
		end
	end)
	toggle("character", "notoolanim", {"notoolpose"}, "Stop the arm out pose when you hold a tool", "", "No tool pose", function()
		local conns = {}
		local function isPose(track)
			local anim = track.Animation
			return (track.Name .. (anim and anim.Name or "")):lower():find("toolnone") ~= nil
		end
		local function watch(char)
			local hum = char:WaitForChild("Humanoid", 5)
			local animator = hum and hum:WaitForChild("Animator", 5)
			if not animator then return end
			for _, track in animator:GetPlayingAnimationTracks() do
				if isPose(track) then track:Stop(0) end
			end
			conns[#conns + 1] = animator.AnimationPlayed:Connect(function(track)
				if isPose(track) then task.defer(function() track:Stop(0) end) end
			end)
		end
		table.insert(conns, onMine(watch))
		return function() for _, c in conns do c:Disconnect() end end
	end)

	toggle("world", "futurelighting", {"futurelights"}, "Switch to the best lighting, every lamp casts real shadows", "", "Future lighting", function()
		local before = lighting.Technology
		if not pcall(function() lighting.Technology = Enum.Technology.Future end) and sethiddenproperty then
			pcall(sethiddenproperty, lighting, "Technology", Enum.Technology.Future)
		end
		if lighting.Technology ~= Enum.Technology.Future then
			_nvL.notify("Future lighting", "This game won't let it change")
			return nil
		end
		return function() pcall(function() lighting.Technology = before end) end
	end)
	local sounds = game:GetService("SoundService")
	local joinReverb = sounds.AmbientReverb
	add("world", "reverb", "Make every sound echo like a place, off turns it back", "<cave | hall | bathroom | off>", {"echo"}, function(a)
		local q = rest(a, 2):lower():gsub("%s", "")
		if q == "" then _nvL.notify("Reverb", "Pick one, like cave, hall, bathroom, underwater or off") return false end
		if q == "off" or q == "reset" then
			sounds.AmbientReverb = joinReverb
			_nvL.notify("Reverb", "Back to normal")
			return
		end
		local exact, starts, has
		for _, item in Enum.ReverbType:GetEnumItems() do
			local n = item.Name:lower()
			if n == q then exact = item end
			if not starts and n:sub(1, #q) == q then starts = item end
			if not has and n:find(q, 1, true) then has = item end
		end
		local pick = exact or starts or has
		if not pick then _nvL.notify("Reverb", "No echo called " .. q) return false end
		sounds.AmbientReverb = pick
		_nvL.notify("Reverb", (pick.Name:gsub("(%l)(%u)", "%1 %2")))
	end)
	toggle("view", "farlabels", {"billboardmaxdistance"}, "See labels over things from any distance", "", "Far labels", function()
		local saved, conns = {}, {}
		local function apply(d)
			if d:IsA("BillboardGui") and saved[d] == nil and d.MaxDistance < math.huge then
				saved[d] = d.MaxDistance
				d.MaxDistance = math.huge
			end
		end
		for _, holder in {workspace, lp:FindFirstChildOfClass("PlayerGui")} do
			for _, d in holder:GetDescendants() do apply(d) end
			conns[#conns + 1] = holder.DescendantAdded:Connect(apply)
		end
		return function()
			for _, c in conns do c:Disconnect() end
			for d, v in saved do
				if d.Parent then d.MaxDistance = v end
			end
		end
	end)
	toggle("misc", "guidelete", {"clickhidegui"}, "Click a game menu or popup to hide it, on your side", "", "Click to hide", function()
		local gui = lp:FindFirstChildOfClass("PlayerGui")
		if not gui then return nil end
		local hidden = {}
		local function solid(g)
			if not g:IsA("GuiObject") then return false end
			local p = g
			while p and not p:IsA("LayerCollector") do
				if p:IsA("GuiObject") and not p.Visible then return false end
				p = p.Parent
			end
			if not (p and p.Enabled) then return false end
			return g:IsA("GuiButton") or g.BackgroundTransparency < 0.95 or (g:IsA("ImageLabel") and g.Image ~= "" and g.ImageTransparency < 1)
		end
		local function overMenus(x, y)
			local owns = _G._nv_ownsGui
			if not owns then return false end
			local roots = {_nvL.coreGui}
			local hui = _G._nv_getHui and _G._nv_getHui()
			if typeof(hui) == "Instance" and hui:IsA("BasePlayerGui") and hui ~= _nvL.coreGui then roots[2] = hui end
			for _, root in roots do
				local ok, list = pcall(function() return root:GetGuiObjectsAtPosition(x, y) end)
				if ok then
					for _, g in list do
						if owns(g) and solid(g) then return true end
					end
				end
			end
			return false
		end
		local conn = userInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if overMenus(input.Position.X, input.Position.Y) then return end
			local hit = gui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)[1]
			while hit and hit.Parent and not hit.Parent:IsA("LayerCollector") do hit = hit.Parent end
			if hit and hit:IsA("GuiObject") and hit.Visible then
				hit.Visible = false
				hidden[#hidden + 1] = hit
			end
		end)
		return function()
			conn:Disconnect()
			for _, g in hidden do
				if g.Parent then g.Visible = true end
			end
		end
	end)

	local aliasPanel
	local function showAliases()
		aliasPanel = aliasPanel or listPanel("Aliases", {w = 300, maxH = 420, style = "inline"})
		local data = readJson("Yunk/aliases.json")
		local names = {}
		for k in data do names[#names + 1] = k end
		table.sort(names)
		local rows = {}
		for _, al in names do
			rows[#rows + 1] = {
				title = al,
				sub = "Runs " .. tostring(data[al]),
				buttons = {
					{label = "Remove", icon = "delete", run = function()
						_nvL.execCmd("removealias " .. al)
						showAliases()
					end},
				},
			}
		end
		aliasPanel.show(rows, "Make one with addalias")
	end
	add("misc", "aliases", "See the command names you added and remove them", "", {"myaliases"}, showAliases)
	add("misc", "toggle", "Turn a command on, or off when it's already on", "<command>", {}, function(a)
		local q = (a[2] or ""):lower()
		if q == "" then _nvL.notify("Toggle", "Add a command, like toggle fly") return false end
		local name
		for _, c in cmdReg do
			if c.name == q then name = c.name break end
			for _, al in type(c.aliases) == "table" and c.aliases or {} do
				if al:lower() == q then name = c.name end
			end
			if name then break end
		end
		if not name then _nvL.notify("Toggle", "No command called " .. q) return false end
		local prof = _G._nv_profileRuntime
		local inverse = prof and prof:getInverse(name)
		if not inverse then _nvL.notify("Toggle", name .. " has no off switch") return false end
		if prof.activeArgs[name] ~= nil then return _nvL.execCmd(inverse) end
		return _nvL.execCmd(name .. (a[3] and (" " .. rest(a, 3)) or ""))
	end)

	toggle("view", "nopausescreen", {"antigameplaypaused"}, "Hide the Gameplay paused screen while the game loads", "", "No pause screen", function()
		local gs = game:GetService("GuiService")
		if not pcall(function() gs:SetGameplayPausedNotificationEnabled(false) end) then
			_nvL.notify("No pause screen", "Your executor can't change this")
			return nil
		end
		return function() pcall(function() gs:SetGameplayPausedNotificationEnabled(true) end) end
	end)
	add("character", "enablereset", "Bring back the reset button when a game turns it off", "", {"allowreset"}, function()
		local ok = pcall(function() game:GetService("StarterGui"):SetCore("ResetButtonCallback", true) end)
		_nvL.notify("Reset", ok and "You can reset from the menu again" or "Couldn't turn it back on")
		if not ok then return false end
	end)
	local coreOwner = {}
	local function coreToggle(name, title, desc, kind, shown)
		toggle("view", name, {}, desc, "", title, function()
			local other = coreOwner[kind]
			if other and other ~= name and live[other] then
				stop(other)
				if _G._nvMarkCmdToggle then pcall(_G._nvMarkCmdToggle, other, false) end
				if _G._nv_syncEffectPanels then task.defer(_G._nv_syncEffectPanels) end
			end
			coreOwner[kind] = name
			local sg = game:GetService("StarterGui")
			local function menuHeld()
				local saved = _G._nv_robloxUiSaved
				return type(saved) == "table" and type(saved.core) == "table" and saved.core or nil
			end
			local held = menuHeld()
			local before = sg:GetCoreGuiEnabled(kind) or (held ~= nil and held[kind.Name] == true)
			local function apply()
				local core = menuHeld()
				if core then
					core[kind.Name] = shown or nil
					if shown then return end
				end
				if sg:GetCoreGuiEnabled(kind) ~= shown then pcall(sg.SetCoreGuiEnabled, sg, kind, shown) end
			end
			apply()
			local acc = 0
			local conn = runService.Heartbeat:Connect(function(dt)
				acc += dt
				if acc < 0.25 then return end
				acc = 0
				apply()
			end)
			return function()
				conn:Disconnect()
				if coreOwner[kind] == name then coreOwner[kind] = nil end
				local core = menuHeld()
				if core then
					core[kind.Name] = before or nil
					pcall(sg.SetCoreGuiEnabled, sg, kind, false)
				else
					pcall(sg.SetCoreGuiEnabled, sg, kind, before)
				end
			end
		end)
	end
	coreToggle("hideplayerlist", "Hide player list", "Hide the player list in the top corner", Enum.CoreGuiType.PlayerList, false)
	coreToggle("hidebackpack", "Hide hotbar", "Hide your tool hotbar at the bottom", Enum.CoreGuiType.Backpack, false)
	coreToggle("hidehealthbar", "Hide health bar", "Hide the health bar at the top", Enum.CoreGuiType.Health, false)
	coreToggle("hideemotes", "Hide emotes", "Turn off the emote wheel", Enum.CoreGuiType.EmotesMenu, false)
	coreToggle("showplayerlist", "Show player list", "Keep the player list on, even when the game hides it", Enum.CoreGuiType.PlayerList, true)
	coreToggle("showbackpack", "Show hotbar", "Keep your tool hotbar on, even when the game hides it", Enum.CoreGuiType.Backpack, true)
	coreToggle("showhealthbar", "Show health bar", "Keep the health bar on, even when the game hides it", Enum.CoreGuiType.Health, true)
	coreToggle("showemotes", "Show emotes", "Keep the emote wheel on, even when the game turns it off", Enum.CoreGuiType.EmotesMenu, true)

	toggle("movement", "autowalk", {"walkforward"}, "Keep walking the way your camera faces until you turn it off", "", "Auto walk", function()
		local bind = "NvAutoWalk"
		runService:BindToRenderStep(bind, Enum.RenderPriority.Input.Value + 1, function()
			local _, hum = myParts()
			local cam = workspace.CurrentCamera
			if not (hum and cam) then return end
			local look = cam.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.01 then hum:Move(flat.Unit, false) end
		end)
		return function()
			pcall(runService.UnbindFromRenderStep, runService, bind)
			local _, hum = myParts()
			if hum then hum:Move(Vector3.zero, false) end
		end
	end)
	toggle("movement", "bunnyhop", {"bhop"}, "Jump again right as you land to build up speed", "", "Bunny hop", function()
		local conns, hum, base, streak, landed = {}, nil, nil, 0, 0
		local function reset()
			streak = 0
			if hum and base then hum.WalkSpeed = base end
		end
		local function watch(char)
			local h = char:WaitForChild("Humanoid", 5)
			if not h then return end
			hum, base, streak = h, h.WalkSpeed, 0
			conns[#conns + 1] = h.StateChanged:Connect(function(_, state)
				if state == Enum.HumanoidStateType.Landed then
					landed = os.clock()
					local at = landed
					task.delay(0.3, function()
						local now = h:GetState()
						if landed == at and streak > 0 and now ~= Enum.HumanoidStateType.Jumping and now ~= Enum.HumanoidStateType.Freefall then reset() end
					end)
				elseif state == Enum.HumanoidStateType.Jumping then
					if os.clock() - landed < 0.3 then
						streak = math.min(streak + 1, 12)
					else
						streak = 0
						base = h.WalkSpeed
					end
					h.WalkSpeed = base + streak * 2
				end
			end)
		end
		table.insert(conns, onMine(watch))
		return function()
			for _, c in conns do c:Disconnect() end
			reset()
		end
	end)

	local REJOIN = "Yunk/rejoinhere.json"
	task.spawn(function()
		local data = readJson(REJOIN)
		if data.job ~= game.JobId or type(data.cf) ~= "table" or os.time() - (tonumber(data.at) or 0) > 120 then return end
		writeJson(REJOIN, {})
		local char = lp.Character or lp.CharacterAdded:Wait()
		local root = char:WaitForChild("HumanoidRootPart", 10)
		if not root then return end
		task.wait(0.5)
		root.CFrame = CFrame.new(table.unpack(data.cf))
		_nvL.notify("Rejoin here", "Back where you were")
	end)
	add("misc", "rejoinhere", "Rejoin this server and come back to the same spot", "", {"rjhere"}, function()
		local _, _, root = myParts()
		if not root then return false end
		writeJson(REJOIN, {job = game.JobId, at = os.time(), cf = {root.CFrame:GetComponents()}})
		return _nvL.execCmd("rejoin")
	end)

	local lockKeysBefore
	local LOCK_KEYS = {ctrl = "LeftControl,RightControl", control = "LeftControl,RightControl", alt = "LeftAlt,RightAlt", shift = "LeftShift,RightShift"}
	add("view", "shiftlockkey", "Change the key that turns on shift lock, reset puts Shift back", "<key | reset>", {"lockkey"}, function(a)
		local scripts = lp:FindFirstChildOfClass("PlayerScripts")
		local controller = scripts and scripts:FindFirstChild("MouseLockController", true)
		local keys = controller and controller:FindFirstChild("BoundKeys")
		if not (keys and keys:IsA("StringValue")) then
			_nvL.notify("Shift lock key", "This game uses its own camera, so it can't be changed")
			return false
		end
		lockKeysBefore = lockKeysBefore or keys.Value
		local q = rest(a, 2):lower()
		if q == "" then _nvL.notify("Shift lock key", "Add a key, like shiftlockkey ctrl") return false end
		if q == "reset" then
			keys.Value = lockKeysBefore
			_nvL.notify("Shift lock key", "Back to Shift")
			return
		end
		local value = LOCK_KEYS[q]
		if not value then
			local key = keyOf(q)
			value = key and key.Name
		end
		if not value then _nvL.notify("Shift lock key", "No key called " .. q) return false end
		keys.Value = value
		_nvL.notify("Shift lock key", "Shift lock is on " .. q .. " now")
	end)

	local staffPanel
	add("misc", "staffcheck", "See who here has a rank in the game's group", "<group id>", {"mods"}, function(a)
		local gid = tonumber(a[2]) or (game.CreatorType == Enum.CreatorType.Group and game.CreatorId) or nil
		staffPanel = staffPanel or listPanel("Staff", {w = 320, maxH = 420})
		task.spawn(function()
			local found = {}
			for _, p in players:GetPlayers() do
				if game.CreatorType == Enum.CreatorType.User and p.UserId == game.CreatorId then
					found[#found + 1] = {p = p, rank = 256, role = "Owns this game"}
				elseif gid then
					local ok, rank = pcall(p.GetRankInGroup, p, gid)
					if ok and type(rank) == "number" and rank > 1 then
						local okRole, role = pcall(p.GetRoleInGroup, p, gid)
						found[#found + 1] = {p = p, rank = rank, role = okRole and tostring(role) or "Member"}
					end
				end
			end
			table.sort(found, function(x, y) return x.rank > y.rank end)
			local rows = {}
			for _, f in found do
				rows[#rows + 1] = {
					title = f.p.DisplayName,
					sub = f.rank == 256 and f.role or (f.role .. ", rank " .. f.rank),
					buttons = {
						{label = "View", icon = "spectate", run = function() _nvL.execCmd("spectate " .. f.p.Name) end},
					},
				}
			end
			staffPanel.show(rows, gid and "Nobody here has a rank in that group" or "The owner isn't here, add a group id to check a group")
		end)
	end)

	toggle("world", "clearwater", {}, "Make water see through so you can look underwater", "", "Clear water", function()
		local terrain = workspace.Terrain
		local transparency, reflectance = terrain.WaterTransparency, terrain.WaterReflectance
		terrain.WaterTransparency, terrain.WaterReflectance = 1, 0
		return function()
			terrain.WaterTransparency, terrain.WaterReflectance = transparency, reflectance
		end
	end)
end
