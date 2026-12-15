return function(env)
	local LRCLIB = "https://lrclib.net/api"
	local LY = {cache = {}, waiting = {}}
	_G._nv_lyrics = LY
	local hs = game:GetService("HttpService")
	local AGENT = "Yunk (https://gitlab.com/PrismSoftworks/novoline)"
	function LY.clean(s)
		s = tostring(s or "")
		s = s:gsub("%b()", ""):gsub("%b[]", "")
		s = s:gsub("%s+[Ff]t%.?%s.*$", ""):gsub("%s+[Ff]eat%.?%s.*$", "")
		s = s:gsub("%s+%-%s+[Rr]emaster.*$", ""):gsub("%s+%-%s+[Ss]ped [Uu]p.*$", ""):gsub("%s+%-%s+[Ss]lowed.*$", "")
		return (s:gsub("%s+", " "):match("^%s*(.-)%s*$"))
	end
	function LY.parse(lrc)
		local lines = {}
		for raw in tostring(lrc or ""):gmatch("[^\r\n]+") do
			local stamps = {}
			local text = raw:gsub("%[(%d+):(%d+%.?%d*)%]", function(m, s)
				stamps[#stamps + 1] = tonumber(m) * 60 + tonumber(s)
				return ""
			end)
			text = text:match("^%s*(.-)%s*$")
			for _, t in stamps do lines[#lines + 1] = {t = t, text = text} end
		end
		table.sort(lines, function(a, b) return a.t < b.t end)
		return lines
	end
	function LY.plain(text)
		local lines = {}
		for raw in (tostring(text or "") .. "\n"):gmatch("(.-)\r?\n") do
			if #lines > 0 or raw:match("%S") then lines[#lines + 1] = {text = raw:match("^%s*(.-)%s*$")} end
		end
		while #lines > 0 and lines[#lines].text == "" do lines[#lines] = nil end
		return lines
	end
	local function get(url)
		local send = _G._nv_httpSend
		local res = send and send({Url = url, Method = "GET", Headers = {["User-Agent"] = AGENT}})
		if not res then
			local ok, body = pcall(function() return game:HttpGet(url) end)
			return ok and body or nil, ok and 200 or 0
		end
		return res.Body, res.StatusCode
	end
	local function decode(body)
		local ok, data = pcall(hs.JSONDecode, hs, body or "")
		return ok and data or nil
	end
	local function shape(rec)
		if type(rec) ~= "table" then return nil end
		if rec.instrumental then return {instrumental = true, lines = {}} end
		if type(rec.syncedLyrics) == "string" and rec.syncedLyrics ~= "" then
			local lines = LY.parse(rec.syncedLyrics)
			if #lines > 0 then return {synced = true, lines = lines} end
		end
		if type(rec.plainLyrics) == "string" and rec.plainLyrics ~= "" then return {synced = false, lines = LY.plain(rec.plainLyrics)} end
		return nil
	end
	local function good(h) return h ~= nil and (h.instrumental or #h.lines >= 4) end
	local function lookup(artist, title, duration)
		local q = "track_name=" .. hs:UrlEncode(title)
		if artist ~= "" then q ..= "&artist_name=" .. hs:UrlEncode(artist) end
		if artist ~= "" and duration and duration > 0 then
			local body, code = get(LRCLIB .. "/get?" .. q .. "&duration=" .. math.floor(duration + 0.5))
			local hit = code == 200 and shape(decode(body)) or nil
			if good(hit) then return hit end
		end
		local body, code = get(LRCLIB .. "/search?" .. (artist ~= "" and q or ("q=" .. hs:UrlEncode(title))))
		local list = code == 200 and decode(body)
		if type(list) ~= "table" then return nil, code == 0 end
		local best, bestScore
		for _, rec in list do
			if type(rec) == "table" then
				local h = shape(rec)
				local score = (type(rec.syncedLyrics) == "string" and rec.syncedLyrics ~= "" and 100 or 0) + math.min(40, h and #h.lines or 0)
				if duration and duration > 0 and tonumber(rec.duration) then score -= math.min(60, math.abs(rec.duration - duration)) end
				if good(h) and (not bestScore or score > bestScore) then best, bestScore = rec, score end
			end
		end
		return shape(best)
	end
	function LY.get(artist, title, duration, cb)
		artist, title = LY.clean(artist), LY.clean(title)
		local key = (artist .. "|" .. title):lower()
		local hit = LY.cache[key]
		if hit ~= nil then
			task.spawn(cb, hit or nil)
			return key
		end
		local q = LY.waiting[key]
		if q then q[#q + 1] = cb return key end
		LY.waiting[key] = {cb}
		task.spawn(function()
			local ok, res, offline = pcall(lookup, artist, title, duration)
			if not ok then res = nil end
			if res or not offline then LY.cache[key] = res or false end
			local list = LY.waiting[key]
			LY.waiting[key] = nil
			for _, f in list do task.spawn(f, res) end
		end)
		return key
	end
	function LY.index(lines, t)
		local lo, hi, at = 1, #lines, 0
		while lo <= hi do
			local mid = (lo + hi) // 2
			if lines[mid].t <= t then at, lo = mid, mid + 1 else hi = mid - 1 end
		end
		return at
	end
end
