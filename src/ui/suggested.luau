return function(env)
local _nvL = env._nvL
local _safeHttpGet = env._safeHttpGet
local _safeLoadstring = env._safeLoadstring
	local rank = require("../core/suggestRank")
	local http = game:GetService("HttpService")
	local FEED = "https://novoline.pro/api/suggested"
	local PREFS = "Yunk/suggested.json"
	local MONTHS = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}
	local G = {}
	_G._nv_suggest = G

	local function readPrefs()
		local ok, data = pcall(function() return isfile(PREFS) and http:JSONDecode(readfile(PREFS)) end)
		data = ok and type(data) == "table" and data or {}
		if data.enabled == nil then data.enabled = true end
		data.auto = type(data.auto) == "table" and data.auto or {}
		data.seen = type(data.seen) == "table" and data.seen or {}
		return data
	end
	local prefs = readPrefs()
	local function savePrefs()
		pcall(function()
			if not isfolder("Yunk") then makefolder("Yunk") end
			writefile(PREFS, http:JSONEncode(prefs))
		end)
	end
	function G.enabled() return prefs.enabled ~= false end
	function G.setEnabled(v)
		prefs.enabled = v and true or false
		savePrefs()
	end

	function G.load()
		if G.registry then return G.registry end
		local raw = type(_G._nv_suggestFeed) == "string" and _G._nv_suggestFeed or nil
		if not raw then
			local ok, body = pcall(_safeHttpGet, game, FEED .. "?t=" .. os.time())
			raw = ok and type(body) == "string" and body or nil
		end
		local ok, data = pcall(function() return http:JSONDecode(raw) end)
		G.registry = ok and type(data) == "table" and data or {games = {}}
		return G.registry
	end
	local arts = {}
	function G.art(s)
		local img = s.image
		if tonumber(img) then return "rbxassetid://" .. img end
		if type(img) ~= "string" or img == "" then return nil end
		if not img:match("^https://") then return img end
		if arts[img] ~= nil then return arts[img] or nil end
		local h = 5381
		for i = 1, #img do h = (h * 33 + img:byte(i)) % 4294967296 end
		local ext = img:lower():match("%.(%a+)$")
		ext = (ext == "jpg" or ext == "jpeg") and ext or "png"
		local file = "Yunk/suggested_" .. string.format("%08x", h) .. "." .. ext
		local ok, asset = pcall(function()
			if not isfile(file) then
				local body = _safeHttpGet(game, img)
				if type(body) ~= "string" or #body < 64 then return nil end
				if not isfolder("Yunk") then makefolder("Yunk") end
				writefile(file, body)
			end
			return getcustomasset(file)
		end)
		arts[img] = ok and type(asset) == "string" and asset ~= "" and asset or false
		return arts[img] or nil
	end
	function G.list()
		local name, scripts = rank.match(G.load(), game.GameId, game.PlaceId)
		local ranked = rank.rank(scripts, os.date("!%Y%m%d"))
		for _, s in ranked do s._art = G.art(s) end
		return name, ranked
	end
	local function onCard(list)
		local out = {}
		for _, s in list do
			if s.tier == "featured" or s.tier == "verified" then out[#out + 1] = s end
		end
		return out
	end
	local function gameKey()
		return tostring(game.GameId)
	end
	local function when(d)
		local y, m, day = tostring(d or ""):match("^(%d+)-(%d+)-(%d+)")
		if not (y and MONTHS[tonumber(m)]) then return nil end
		return MONTHS[tonumber(m)] .. " " .. tonumber(day)
	end
	local function codeOf(s)
		return 'loadstring(game:HttpGet("' .. s.url .. '"))()'
	end

	function G.run(s)
		_nvL.notify(s.title or "Script", (type(s.dev) == "string" and s.dev ~= "") and ("Running, made by " .. s.dev) or "Running", 4)
		task.spawn(function()
			local ok, src = pcall(_safeHttpGet, game, s.url)
			if not ok or type(src) ~= "string" or src == "" then _nvL.notify(s.title or "Script", "Could not download it", 5) return end
			local fn, err = _safeLoadstring(src)
			if not fn then _nvL.notify(s.title or "Script", "Could not load it: " .. tostring(err), 5) return end
			local good, runErr = pcall(fn)
			if not good then _nvL.notify(s.title or "Script", "It hit an error: " .. tostring(runErr), 6) end
		end)
	end

	function G.infos(query)
		local name, list = G.list()
		local q, out = tostring(query or ""):lower(), {}
		for _, s in list do
			local title = tostring(s.title or s.id)
			if q == "" or title:lower():find(q, 1, true) or tostring(s.dev or ""):lower():find(q, 1, true) then
				out[#out + 1] = {
					provider = "yunk", id = s.id, slug = s.id,
					title = title,
					about = tostring(s.desc or ""),
					author = s.dev,
					authorVerified = s.tier == "featured" or s.tier == "verified",
					avatar = tonumber(s.devId) and ("rbxthumb://type=AvatarHeadShot&id=" .. s.devId .. "&w=150&h=150") or nil,
					game = name or "This game",
					updated = s.reviewed,
					key = s.keyless == false,
					verified = s.tier == "featured" or s.tier == "verified",
					tags = s.paid == true and (s.tier == "featured" and {"Featured", "Paid"} or {"Paid"}) or (s.tier == "featured" and {"Featured"} or {}),
					code = codeOf(s),
					url = s.url,
					image = s._art,
					fallback = "rbxthumb://type=Asset&id=" .. game.PlaceId .. "&w=768&h=432",
				}
			end
		end
		return out
	end

	function G.openLink(s, which)
		local link = which == "discord" and s.discord or s.buy or s.discord
		if type(link) ~= "string" or not link:match("^https://") then return false end
		local f = setclipboard or toclipboard
		local ok = f and pcall(f, link)
		local what = (which == "discord" or not s.buy) and "Discord invite copied" or "Link copied"
		_nvL.notify(tostring(s.title or "Script"), ok and (what .. ", paste it in your browser") or link, 6)
		return true
	end

	function G.autoId()
		return prefs.auto[gameKey()]
	end
	function G.toggleAuto(s)
		local key = gameKey()
		prefs.auto[key] = prefs.auto[key] ~= s.id and s.id or nil
		savePrefs()
		_nvL.notify(tostring(s.title or s.id), prefs.auto[key] and "Runs every time you join this game" or "Won't run by itself any more", 4)
	end
	function G.openScripts()
		if _G._nv_tabs and _G._nv_tabs.open then pcall(_G._nv_tabs.open, 5) end
		task.delay(0.3, function()
			if _G._nv_scriptsScope then pcall(_G._nv_scriptsScope, "suggested") end
		end)
	end
	function G.hasCard()
		if not G.enabled() then return false end
		local _, list = G.list()
		return #onCard(list) > 0
	end
	function G.show()
		local name, all = G.list()
		local list = onCard(all)
		if #list == 0 then
			if #all > 0 then G.openScripts() return true end
			_nvL.notify("Suggested scripts", "None for this game yet", 4)
			return false
		end
		if _G._nv_islandSuggest and _G._nv_islandSuggest(name, list, #list) then return true end
		G.openScripts()
		return true
	end

	function G.announce()
		if not G.enabled() then return end
		local name, list = G.list()
		if #list == 0 then return end
		local key, today = gameKey(), os.date("%Y-%m-%d")
		local autoId = prefs.auto[key]
		if autoId then
			for _, s in list do
				if s.id == autoId then G.run(s) return end
			end
		end
		list = onCard(list)
		if #list == 0 or prefs.seen[key] == today then return end
		prefs.seen[key] = today
		savePrefs()
		if _G._nv_islandSuggest and _G._nv_islandSuggest(name, list, #list) then return end
		_nvL.notify("Top scripts for " .. tostring(name or "this game"), "Open Scripts, then Suggested, to see them", 6)
	end

	task.spawn(function()
		local began = os.clock()
		repeat task.wait(1) until (_G._nvBoot and _G._nvBoot.welcomeDone) or os.clock() - began > 60
		task.wait(6)
		pcall(G.announce)
	end)
end
