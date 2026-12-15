return function(env)
local _nvL = env._nvL
	local SPOTIFY_REDIRECT = "http://127.0.0.1:8888/callback"
	local SCOPES = "user-read-playback-state user-modify-playback-state user-read-currently-playing user-library-read user-library-modify playlist-read-private playlist-read-collaborative user-read-recently-played"
	local SP = {file = "Yunk/spotify.json", cfg = {}, st = {}, art = {}, queueList = {}, queueRev = 0, lists = {}, listRev = 0, liked = {}, redirect = SPOTIFY_REDIRECT, dashboard = "https://developer.spotify.com/dashboard"}
	_G._nv_spotify = SP
	local hs = game:GetService("HttpService")
	local K = {
		0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
		0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
		0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
		0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
		0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
		0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
		0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
		0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
	}
	local band, bxor, bnot, rr, rs = bit32.band, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift
	function SP.sha256(msg)
		local h = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19}
		local len = #msg
		msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64) .. string.pack(">I4I4", len // 2 ^ 29, (len * 8) % 2 ^ 32)
		local w = {}
		for at = 1, #msg, 64 do
			for i = 0, 15 do w[i] = string.unpack(">I4", msg, at + i * 4) end
			for i = 16, 63 do
				local a, b = w[i - 15], w[i - 2]
				w[i] = (w[i - 16] + bxor(rr(a, 7), rr(a, 18), rs(a, 3)) + w[i - 7] + bxor(rr(b, 17), rr(b, 19), rs(b, 10))) % 2 ^ 32
			end
			local a, b, c, d, e, f, g, hh = h[1], h[2], h[3], h[4], h[5], h[6], h[7], h[8]
			for i = 0, 63 do
				local t1 = (hh + bxor(rr(e, 6), rr(e, 11), rr(e, 25)) + bxor(band(e, f), band(bnot(e), g)) + K[i + 1] + w[i]) % 2 ^ 32
				local t2 = (bxor(rr(a, 2), rr(a, 13), rr(a, 22)) + bxor(band(a, b), band(a, c), band(b, c))) % 2 ^ 32
				hh, g, f, e, d, c, b, a = g, f, e, (d + t1) % 2 ^ 32, c, b, a, (t1 + t2) % 2 ^ 32
			end
			h[1], h[2], h[3], h[4] = (h[1] + a) % 2 ^ 32, (h[2] + b) % 2 ^ 32, (h[3] + c) % 2 ^ 32, (h[4] + d) % 2 ^ 32
			h[5], h[6], h[7], h[8] = (h[5] + e) % 2 ^ 32, (h[6] + f) % 2 ^ 32, (h[7] + g) % 2 ^ 32, (h[8] + hh) % 2 ^ 32
		end
		return string.pack(">I4I4I4I4I4I4I4I4", h[1], h[2], h[3], h[4], h[5], h[6], h[7], h[8])
	end
	local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
	function SP.b64url(s)
		local out = {}
		for i = 1, #s, 3 do
			local a, b, c = string.byte(s, i, i + 2)
			local n = a * 65536 + (b or 0) * 256 + (c or 0)
			for k = 1, 2 + (b and 1 or 0) + (c and 1 or 0) do
				local v = (n // 64 ^ (4 - k)) % 64
				out[#out + 1] = string.sub(B64, v + 1, v + 1)
			end
		end
		return table.concat(out)
	end
	function SP.send(o)
		local fn
		pcall(function() fn = request or http_request or (syn and syn.request) or (fluxus and fluxus.request) or (http and http.request) end)
		if type(fn) ~= "function" then return nil end
		local ok, res = pcall(fn, o)
		if ok and type(res) == "table" then return res end
		return nil
	end
	_G._nv_httpSend = SP.send
	local function say(text) if _nvL.notify then pcall(_nvL.notify, "Spotify", text, 4) end end
	local function form(t)
		local parts = {}
		for k, v in t do parts[#parts + 1] = k .. "=" .. hs:UrlEncode(tostring(v)) end
		return table.concat(parts, "&")
	end
	local function randomText(n)
		local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
		local rng, out = Random.new(), {}
		for i = 1, n do
			local k = rng:NextInteger(1, #chars)
			out[i] = string.sub(chars, k, k)
		end
		return table.concat(out)
	end
	local function decode(body)
		if type(body) ~= "string" or body == "" then return nil end
		local ok, data = pcall(hs.JSONDecode, hs, body)
		return ok and data or nil
	end
	function SP.load()
		local data
		pcall(function() if isfile(SP.file) then data = decode(readfile(SP.file)) end end)
		SP.cfg = type(data) == "table" and data or {}
	end
	function SP.save()
		pcall(function()
			if not isfolder("Yunk") then makefolder("Yunk") end
			writefile(SP.file, hs:JSONEncode(SP.cfg))
		end)
	end
	function SP.connected() return type(SP.cfg.refresh) == "string" and SP.cfg.refresh ~= "" end
	function SP.needsReconnect()
		return SP.connected() and not tostring(SP.cfg.scope or ""):find("user-library-read", 1, true)
	end
	function SP.on() return _G._nv_musicSpotify == true and SP.connected() end
	function SP.nameOf(s)
		if not (s and s.title) then return nil end
		return (s.artist and s.artist ~= "") and (s.artist .. " - " .. s.title) or s.title
	end
	function SP.authUrl(clientId)
		clientId = tostring(clientId or ""):match("^%s*(.-)%s*$")
		if not clientId:match("^%x+$") or #clientId < 16 then return nil, "That Client ID does not look right. Copy it from your app's Settings page." end
		SP.cfg.clientId = clientId
		SP.cfg.verifier = randomText(64)
		SP.cfg.state = randomText(16)
		SP.save()
		return "https://accounts.spotify.com/authorize?" .. form({
			response_type = "code", client_id = clientId, scope = SCOPES, redirect_uri = SPOTIFY_REDIRECT,
			code_challenge_method = "S256", code_challenge = SP.b64url(SP.sha256(SP.cfg.verifier)), state = SP.cfg.state,
		})
	end
	local function tokenCall(body)
		local res = SP.send({Url = "https://accounts.spotify.com/api/token", Method = "POST", Headers = {["Content-Type"] = "application/x-www-form-urlencoded"}, Body = form(body)})
		if not res then return nil, "Your executor could not reach Spotify" end
		local data = decode(res.Body)
		if type(data) ~= "table" or not data.access_token then
			local err = type(data) == "table" and (data.error_description or data.error) or ("Spotify answered " .. tostring(res.StatusCode))
			return nil, tostring(err), type(data) == "table" and data.error
		end
		SP.token, SP.tokenUntil = data.access_token, os.clock() + (tonumber(data.expires_in) or 3600) - 60
		local cfg = SP.frozen or SP.cfg
		if type(data.refresh_token) == "string" and data.refresh_token ~= "" then cfg.refresh = data.refresh_token end
		if type(data.scope) == "string" then cfg.scope = data.scope end
		if not SP.frozen then SP.save() end
		return true
	end
	function SP.refresh()
		if not (SP.connected() and SP.cfg.clientId) then return false end
		local ok, err, code = tokenCall({grant_type = "refresh_token", refresh_token = SP.cfg.refresh, client_id = SP.cfg.clientId})
		if not ok and code == "invalid_grant" then
			SP.cfg.refresh, SP.cfg.user = nil, nil
			SP.save()
			say("Spotify signed you out. Connect again in Settings, Music.")
		end
		return ok == true
	end
	function SP.finish(pasted)
		pasted = tostring(pasted or "")
		local denied = pasted:match("[?&]error=([^&#%s]+)")
		if denied then return nil, denied == "access_denied" and "You pressed Cancel on the Spotify page. Try again and press Agree." or ("Spotify said " .. denied) end
		local code = pasted:match("[?&]code=([^&#%s]+)")
		if not code then return nil, "That address has no sign-in code. Copy the whole address from the browser after you press Agree." end
		local state = pasted:match("[?&]state=([^&#%s]+)")
		if not (SP.cfg.verifier and SP.cfg.clientId) or (state and state ~= SP.cfg.state) then return nil, "That address is from an older sign-in. Copy a new sign-in link and try again." end
		local ok, err = tokenCall({grant_type = "authorization_code", code = code, redirect_uri = SPOTIFY_REDIRECT, client_id = SP.cfg.clientId, code_verifier = SP.cfg.verifier})
		if not ok then return nil, err end
		SP.cfg.verifier, SP.cfg.state = nil, nil
		local me = SP.call("GET", "/me")
		SP.cfg.user = type(me) == "table" and (me.display_name or me.id) or nil
		SP.cfg.userId = type(me) == "table" and me.id or nil
		SP.lists, SP.liked = {}, {}
		SP.save()
		task.spawn(pcall, SP.poll)
		return true
	end
	function SP.disconnect()
		SP.cfg = {clientId = SP.cfg.clientId}
		SP.token, SP.st, SP.queueList, SP.lists, SP.liked = nil, {}, {}, {}, {}
		SP.listRev += 1
		SP.save()
		if _G._nv_musicSpotify then SP.setSource(false) end
	end
	function SP.call(method, path, body)
		if not SP.token or os.clock() > (SP.tokenUntil or 0) then
			if not SP.refresh() then return nil, 0 end
		end
		local function go()
			return SP.send({
				Url = "https://api.spotify.com/v1" .. path, Method = method,
				Headers = {Authorization = "Bearer " .. SP.token, ["Content-Type"] = "application/json"},
				Body = body and hs:JSONEncode(body) or (method ~= "GET" and "{}" or nil),
			})
		end
		local res = go()
		if res and res.StatusCode == 401 and SP.refresh() then res = go() end
		if not res then return nil, 0 end
		if res.StatusCode == 429 then
			local h = res.Headers or {}
			SP.waitUntil = os.clock() + (tonumber(h["Retry-After"] or h["retry-after"]) or 5)
		end
		return decode(res.Body), res.StatusCode
	end
	function SP.poll()
		if os.clock() < (SP.waitUntil or 0) or os.clock() < (SP.holdUntil or 0) then return end
		local data, code = SP.call("GET", "/me/player?additional_types=episode")
		if SP.frozen then return end
		if code == 204 or (code == 200 and type(data) ~= "table") then
			SP.st = {idle = true, at = os.clock()}
			return
		end
		if code ~= 200 or type(data) ~= "table" then return end
		local s = {at = os.clock(), playing = data.is_playing == true, progress = (tonumber(data.progress_ms) or 0) / 1000, shuffle = data.shuffle_state == true}
		local dev = type(data.device) == "table" and data.device or {}
		s.volume, s.device, s.deviceKind = tonumber(dev.volume_percent), dev.name, dev.type
		local item = type(data.item) == "table" and data.item or nil
		if item then
			local names = {}
			for _, a in item.artists or {} do names[#names + 1] = a.name end
			s.id, s.title, s.uri, s.explicit = item.id, tostring(item.name or ""), item.uri, item.explicit == true
			s.artist = #names > 0 and table.concat(names, ", ") or (type(item.show) == "table" and item.show.name) or ""
			s.duration = (tonumber(item.duration_ms) or 0) / 1000
			local imgs = (type(item.album) == "table" and item.album.images) or item.images or {}
			local pick = imgs[1]
			s.image = type(pick) == "table" and pick.url or nil
			s.artKey = tostring((type(item.album) == "table" and item.album.id) or item.id or "") .. "_l"
		end
		SP.st = s
		if s.artKey and s.artKey ~= "" and s.image then SP.fetchArt(s.artKey, s.image) end
		if s.uri and SP.liked[s.uri] == nil and not SP.needsReconnect() then
			SP.liked[s.uri] = false
			task.spawn(SP.checkLiked, s.uri)
		end
	end
	local function bump()
		if SP.bumpQueued then return end
		SP.bumpQueued = true
		task.delay(0.6, function()
			SP.bumpQueued = false
			SP.listRev += 1
		end)
	end
	local function track(t)
		if type(t) ~= "table" or not t.uri then return nil end
		local names = {}
		for _, a in t.artists or {} do names[#names + 1] = a.name end
		local imgs = type(t.album) == "table" and t.album.images or t.images or {}
		local pick = imgs[#imgs] or imgs[1]
		return {
			title = tostring(t.name or ""), artist = table.concat(names, ", "), uri = t.uri, id = t.id,
			explicit = t.explicit == true, duration = (tonumber(t.duration_ms) or 0) / 1000,
			image = type(pick) == "table" and pick.url or nil, artKey = tostring((type(t.album) == "table" and t.album.id) or t.id or "") .. "_s",
		}
	end
	SP.track = track
	local function collection(c, sub)
		if type(c) ~= "table" or not c.uri then return nil end
		local imgs = c.images or {}
		local pick = imgs[#imgs] or imgs[1]
		local count = type(c.items) == "table" and c.items.total or type(c.tracks) == "table" and c.tracks.total or nil
		local owner = type(c.owner) == "table" and c.owner or nil
		return {
			title = tostring(c.name or ""), sub = sub, uri = c.uri, id = c.id, count = tonumber(count),
			own = owner ~= nil and SP.cfg.userId ~= nil and owner.id == SP.cfg.userId,
			ownerName = owner and (owner.display_name or owner.id) or nil,
			image = type(pick) == "table" and pick.url or nil, artKey = tostring(c.id or "") .. "_s",
		}
	end
	local SOURCES = {
		liked = {"/me/tracks?limit=50", function(d) local out = {} for _, e in d.items or {} do out[#out + 1] = track(e.track) end return out end},
		recent = {"/me/player/recently-played?limit=30", function(d)
			local out, seen = {}, {}
			for _, e in d.items or {} do
				local t = track(e.track)
				if t and not seen[t.uri] then seen[t.uri] = true out[#out + 1] = t end
			end
			return out
		end},
		playlists = {"/me/playlists?limit=50", function(d) local out = {} for _, c in d.items or {} do out[#out + 1] = collection(c, "playlist") end return out end},
		albums = {"/me/albums?limit=50", function(d)
			local out = {}
			for _, e in d.items or {} do
				local a = type(e) == "table" and e.album
				local item = collection(a, "album")
				if item then
					local names = {}
					for _, ar in a.artists or {} do names[#names + 1] = ar.name end
					item.ownerName = table.concat(names, ", ")
					out[#out + 1] = item
				end
			end
			return out
		end},
	}
	function SP.list(key)
		local l = SP.lists[key]
		if l and (l.busy or os.clock() - l.at < 60) then return l end
		l = l or {items = {}}
		l.busy, l.at = true, os.clock()
		SP.lists[key] = l
		task.spawn(function()
			local path, shape
			local src = SOURCES[key]
			if src then
				path, shape = src[1], src[2]
			elseif key:sub(1, 9) == "playlist:" then
				path = "/playlists/" .. key:sub(10) .. "/items?limit=100"
				shape = function(d)
					local out = {}
					for _, e in d.items or {} do out[#out + 1] = track(type(e) == "table" and (e.item or e.track) or nil) end
					return out
				end
			elseif key:sub(1, 7) == "search:" then
				path = "/search?type=track&limit=10&q=" .. game:GetService("HttpService"):UrlEncode(key:sub(8))
				shape = function(d)
					local out = {}
					for _, t in type(d.tracks) == "table" and d.tracks.items or {} do out[#out + 1] = track(t) end
					return out
				end
			end
			local data, code
			if path then data, code = SP.call("GET", path) end
			l.busy, l.at = false, os.clock()
			if code == 200 and type(data) == "table" then
				l.items, l.err = shape(data), nil
				for _, it in l.items do
					if it.image and it.artKey ~= "" then SP.fetchArt(it.artKey, it.image) end
				end
			else
				l.err = code == 403 and "Spotify did not allow this. Try reconnecting." or (code == 404 and "Spotify can only show songs from playlists you made." or "Could not load this from Spotify.")
			end
			SP.listRev += 1
		end)
		return l
	end
	function SP.forget(key) SP.lists[key] = nil end
	function SP.play(body)
		SP.holdUntil = os.clock() + 1.2
		task.spawn(function()
			local _, code = SP.call("PUT", "/me/player/play", body)
			if code == 403 then
				if _nvL.notify then pcall(_nvL.notify, "Spotify", "Playing songs needs Spotify Premium.", 4) end
			elseif code == 404 then
				if _nvL.notify then pcall(_nvL.notify, "Spotify", "Open Spotify on your PC or phone first.", 4) end
			end
			task.wait(1.3)
			pcall(SP.poll)
		end)
	end
	function SP.playIn(items, uri)
		local uris = {}
		for _, t in items do if t.uri then uris[#uris + 1] = t.uri end end
		if #uris == 0 then return end
		SP.play({uris = uris, offset = uri and {uri = uri} or nil})
	end
	function SP.playContext(ctx, uri)
		SP.play({context_uri = ctx, offset = uri and {uri = uri} or nil})
	end
	function SP.likedSongsContext()
		return SP.cfg.userId and ("spotify:user:" .. SP.cfg.userId .. ":collection") or nil
	end
	function SP.checkLiked(uri)
		local data, code = SP.call("GET", "/me/library/contains?uris=" .. game:GetService("HttpService"):UrlEncode(uri))
		if code ~= 200 and uri:match("^spotify:track:") then
			data, code = SP.call("GET", "/me/tracks/contains?ids=" .. uri:sub(15))
		end
		if code == 200 and type(data) == "table" then SP.liked[uri] = data[1] == true end
	end
	function SP.isLiked(uri)
		uri = uri or SP.st.uri
		return uri ~= nil and SP.liked[uri] == true
	end
	function SP.toggleLike(uri)
		uri = uri or SP.st.uri
		if not uri then return end
		local want = not SP.isLiked(uri)
		SP.liked[uri] = want
		SP.forget("liked")
		task.spawn(function()
			local hs = game:GetService("HttpService")
			local method = want and "PUT" or "DELETE"
			local _, code = SP.call(method, "/me/library?uris=" .. hs:UrlEncode(uri))
			if (code < 200 or code >= 300) and uri:match("^spotify:track:") then
				_, code = SP.call(method, "/me/tracks?ids=" .. uri:sub(15))
			end
			if code < 200 or code >= 300 then
				SP.liked[uri] = not want
				if _nvL.notify then pcall(_nvL.notify, "Spotify", code == 403 and "Reconnect Spotify to save songs." or "Could not update Liked Songs.", 4) end
			end
			SP.listRev += 1
		end)
	end
	function SP.devices(cb)
		task.spawn(function()
			local data, code = SP.call("GET", "/me/player/devices")
			local out = {}
			if code == 200 and type(data) == "table" then
				for _, d in data.devices or {} do
					if type(d) == "table" and d.id then out[#out + 1] = {id = d.id, name = tostring(d.name or "Device"), kind = tostring(d.type or ""), active = d.is_active == true} end
				end
			end
			cb(out, code)
		end)
	end
	function SP.transfer(id)
		SP.holdUntil = os.clock() + 1.5
		task.spawn(function()
			SP.call("PUT", "/me/player", {device_ids = {id}, play = SP.st.playing == true})
			task.wait(1.5)
			pcall(SP.poll)
		end)
	end
	function SP.pollQueue()
		local data, code = SP.call("GET", "/me/player/queue")
		if SP.frozen or code ~= 200 or type(data) ~= "table" then return end
		local list = {}
		local first = type(data.queue) == "table" and data.queue[1]
		local album = type(first) == "table" and type(first.album) == "table" and first.album or nil
		if album and album.id and type(album.images) == "table" and type(album.images[1]) == "table" then
			SP.fetchArt(tostring(album.id) .. "_l", album.images[1].url)
		end
		for _, item in data.queue or {} do
			if type(item) == "table" then
				local names = {}
				for _, a in item.artists or {} do names[#names + 1] = a.name end
				list[#list + 1] = {title = tostring(item.name or ""), artist = table.concat(names, ", ")}
			end
			if #list >= 30 then break end
		end
		local sig = {}
		for _, t in list do sig[#sig + 1] = t.title end
		sig = table.concat(sig, "|")
		if sig ~= SP.queueSig then SP.queueSig, SP.queueList, SP.queueRev = sig, list, SP.queueRev + 1 end
	end
	function SP.fetchArt(key, url)
		if SP.art[key] ~= nil then return end
		SP.art[key] = false
		task.spawn(function()
			local path = "Yunk/spotify/art/" .. key:gsub("[^%w_]", "") .. ".jpg"
			pcall(function()
				if isfile(path) then return end
				local res = SP.send({Url = url, Method = "GET"})
				if not (res and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 200) then return end
				for _, dir in {"Yunk", "Yunk/spotify", "Yunk/spotify/art"} do
					if not isfolder(dir) then makefolder(dir) end
				end
				writefile(path, res.Body)
			end)
			local ok, asset = pcall(getcustomasset, path)
			if ok and type(asset) == "string" and asset ~= "" then
				SP.art[key] = asset
				bump()
			else
				task.delay(20, function() if SP.art[key] == false then SP.art[key] = nil end end)
			end
		end)
	end
	function SP.artNow()
		local k = SP.st.artKey
		local a = k and SP.art[k]
		return type(a) == "string" and a or nil
	end
	function SP.position()
		local s = SP.st
		if not s.duration then return 0 end
		return math.clamp(s.progress + (s.playing and os.clock() - s.at or 0), 0, s.duration)
	end
	local function act(method, path)
		SP.holdUntil = os.clock() + 1.2
		task.spawn(function()
			local data, code = SP.call(method, path)
			if code == 403 then
				say("Controlling playback needs Spotify Premium.")
			elseif code == 404 then
				say("Open Spotify on your PC or phone first.")
			elseif code == 0 or code >= 400 then
				say("Spotify did not take that. Try again in a moment.")
			end
			task.wait(1.3)
			pcall(SP.poll)
		end)
	end
	function SP.toggle()
		local s = SP.st
		if s.playing then
			s.progress, s.at, s.playing = SP.position(), os.clock(), false
			act("PUT", "/me/player/pause")
		else
			s.at, s.playing = os.clock(), s.title ~= nil
			act("PUT", "/me/player/play")
		end
	end
	function SP.next() act("POST", "/me/player/next") end
	function SP.prev() act("POST", "/me/player/previous") end
	function SP.seek(sec)
		local s = SP.st
		if not s.duration then return end
		s.progress, s.at = math.clamp(tonumber(sec) or 0, 0, s.duration), os.clock()
		act("PUT", "/me/player/seek?position_ms=" .. math.floor(s.progress * 1000))
	end
	function SP.setShuffle(on)
		SP.st.shuffle = on and true or false
		act("PUT", "/me/player/shuffle?state=" .. tostring(SP.st.shuffle))
	end
	function SP.setVolume(rel)
		rel = math.clamp(tonumber(rel) or 0, 0, 1)
		SP.st.volume, SP.volWant = rel * 100, rel
		SP.holdUntil = os.clock() + 1.2
		if SP.volBusy then return end
		SP.volBusy = true
		task.delay(0.3, function()
			SP.volBusy = false
			SP.call("PUT", "/me/player/volume?volume_percent=" .. math.floor(SP.volWant * 100 + 0.5))
		end)
	end
	function SP.setSource(on)
		on = on and true or false
		if (_G._nv_musicSpotify == true) == on then return end
		_G._nv_musicSpotify = on
		if on and _G._nv_appleMusic then pcall(_G._nv_appleMusic.setSource, false) end
		if on and _G._nv_mp3LocalPause then pcall(_G._nv_mp3LocalPause) end
		if _G._nv_saveSettings then pcall(_G._nv_saveSettings) end
		if on then task.spawn(pcall, SP.poll) end
		if _G._nv_deckRefresh and _G._nv_deckRefresh[4] then pcall(_G._nv_deckRefresh[4]) end
	end
	function SP.leave()
		if SP.st.playing then SP.toggle() end
		SP.setSource(false)
		say("Playing from SoundCloud now.")
	end
	function SP.wrap(base)
		if base.spotify then return base end
		local fake = setmetatable({}, {
			__index = function(_, k)
				if k == "TimePosition" then return SP.position() end
				if k == "TimeLength" then return SP.st.duration or 0 end
				if k == "IsPlaying" or k == "Playing" then return SP.st.playing == true end
				if k == "Volume" then return (SP.st.volume or 50) / 100 end
				if k == "PlaybackLoudness" then return 0 end
				return nil
			end,
			__newindex = function(_, k, v)
				if k == "Volume" then SP.setVolume(v) elseif k == "TimePosition" then SP.seek(v) end
			end,
		})
		local function now() return SP.st.title and {name = SP.nameOf(SP.st), spotify = true} or nil end
		local over = {
			sound = function() return fake end,
			tracks = function()
				local list = table.clone(base.tracks())
				local e = now()
				if e then list[#list + 1] = e end
				return list
			end,
			index = function() return SP.st.title and #base.tracks() + 1 or 0 end,
			play = function(i)
				if i == #base.tracks() + 1 then
					if not SP.st.playing then SP.toggle() end
				else
					SP.leave()
					base.play(i)
				end
			end,
			queue = function() return {} end,
			shuffle = function(on)
				if on ~= nil then SP.setShuffle(on) end
				return SP.st.shuffle == true
			end,
			seek = function(sec) SP.seek(sec) end,
			spotify = function() return true end,
		}
		base.library = base.library or base.tracks
		base.spotify = function() return false end
		local baseArt, baseEnsure = _G._nv_musicTrackArt, _G._nv_mp3EnsureArt
		_G._nv_musicTrackArt = function(i)
			if SP.on() and i == #base.tracks() + 1 then return SP.artNow() end
			if baseArt then return baseArt(i) end
			return nil
		end
		_G._nv_mp3EnsureArt = function(name, cb)
			if SP.on() and SP.st.title and name == SP.nameOf(SP.st) then
				task.spawn(function()
					for _ = 1, 40 do
						local a = SP.artNow()
						if a then if cb then cb(a) end return end
						task.wait(0.25)
					end
					if cb then cb(nil) end
				end)
				return
			end
			if baseEnsure then return baseEnsure(name, cb) end
		end
		return setmetatable({}, {__index = function(_, k)
			if over[k] and SP.on() then return over[k] end
			return base[k]
		end})
	end
	SP.load()
	local gen = (_G._nv_spotifyGen or 0) + 1
	_G._nv_spotifyGen = gen
	task.spawn(function()
		local n = 0
		while _G._nv_spotifyGen == gen do
			if SP.on() then
				n += 1
				pcall(SP.poll)
				if n % 5 == 1 then pcall(SP.pollQueue) end
				local s = SP.st
				local left = s.playing and s.duration and (s.duration - SP.position()) or 99
				task.wait(left < 1.2 and math.max(left, 0.3) + 0.2 or 1.2)
			else
				n = 0
				task.wait(1)
			end
		end
	end)
end
