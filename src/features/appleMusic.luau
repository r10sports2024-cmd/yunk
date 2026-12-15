return function(env)
local _nvL = env._nvL
	local AM = {dir = "Yunk/AppleMusic", st = {}, art = {}, queue = {}, seq = 0, ack = 0, seenT = nil, seenAt = 0, VERSION = 2, GUIDE = "https://novoline.pro/applemusic"}
	_G._nv_appleMusic = AM
	local hs = game:GetService("HttpService")
	AM.BRIDGE = [==[#!/bin/sh
DIR="$(cd "$(dirname "$0")" && pwd)"
printf '\n  Yunk is linked to Apple Music.\n  Keep this window open while you play. Close it to stop.\n\n'
trap 'rm -f "$DIR/state.json"; exit 0' INT TERM HUP
while :; do
osascript -l JavaScript - "$DIR" <<'JXA'
ObjC.import('Foundation')
ObjC.import('stdlib')
function run(argv) {
  var dir = argv[0]
  var fm = $.NSFileManager.defaultManager
  var artDir = dir + '/art'
  fm.createDirectoryAtPathWithIntermediateDirectoriesAttributesError(artDir, true, $(), null)
  var sys = Application.currentApplication()
  sys.includeStandardAdditions = true
  var music = Application('Music')
  function read(p) {
    var s = $.NSString.stringWithContentsOfFileEncodingError(p, $.NSUTF8StringEncoding, null)
    return s.isNil() ? '' : ObjC.unwrap(s)
  }
  function write(p, text) {
    $(text).writeToFileAtomicallyEncodingError(p, true, $.NSUTF8StringEncoding, null)
  }
  function lines() {
    return read(dir + '/cmd.txt').split('\n').map(function (l) { return l.trim().split(' ') }).filter(function (p) { return p.length >= 2 && /^\d+$/.test(p[0]) })
  }
  function q(f, d) {
    try { var v = f(); return v === undefined || v === null ? d : v } catch (e) { return d }
  }
  function quoted(s) { return "'" + s.replace(/'/g, "'\\''") + "'" }
  function key(s) {
    var h = 5381
    for (var i = 0; i < s.length; i++) h = (h * 33 + s.charCodeAt(i)) % 4294967296
    return 'k' + h.toString(16)
  }
  var ack = 0
  lines().forEach(function (p) { ack = Math.max(ack, Number(p[0])) })
  var lastId = null, artFile = '', lastPoll = 0, started = Date.now()
  var artPending = false, artTries = 0, artNext = 0, shownData = null, shownAlbum = null
  var selfPath = dir + '/bridge.txt', selfText = read(selfPath), selfCheck = Date.now()
  function exportArt(id) {
    var old = ObjC.deepUnwrap(fm.contentsOfDirectoryAtPathError(artDir, null)) || []
    old.forEach(function (f) { fm.removeItemAtPathError(artDir + '/' + f, null) })
    var out = artDir + '/' + id + '.dat'
    try {
      sys.doShellScript("osascript -e 'on run argv' -e 'tell application \"Music\" to set d to raw data of artwork 1 of current track' -e 'set f to open for access (POSIX file (item 1 of argv)) with write permission' -e 'set eof f to 0' -e 'write d to f' -e 'close access f' -e 'end run' " + quoted(out))
      var data = $.NSData.dataWithContentsOfFile(out)
      if (data.isNil() || data.length < 64) { fm.removeItemAtPathError(out, null); return null }
      var head = ObjC.unwrap(data.base64EncodedStringWithOptions(0)).slice(0, 4)
      var jpg = artDir + '/' + id + '.jpg'
      if (head === '/9j/') {
        fm.moveItemAtPathToPathError(out, jpg, null)
        return {file: 'art/' + id + '.jpg', data: data}
      }
      try { sys.doShellScript('sips -s format jpeg -s formatOptions 90 ' + quoted(out) + ' --out ' + quoted(jpg) + ' >/dev/null 2>&1') } catch (e) {}
      fm.removeItemAtPathError(out, null)
      var conv = $.NSData.dataWithContentsOfFile(jpg)
      if (conv.isNil() || conv.length < 64) return null
      return {file: 'art/' + id + '.jpg', data: data}
    } catch (e) {
      return null
    }
  }
  function settleArt(s) {
    if (!artPending || Date.now() < artNext) return
    artTries++
    var got = exportArt(s.id)
    var stale = got && shownData && got.data.isEqualToData(shownData) && s.album !== shownAlbum
    if (got && !stale) {
      artFile = got.file
      shownData = got.data
      shownAlbum = s.album
      artPending = false
    } else if ((!got && artTries >= 2) || artTries >= 6) {
      artFile = ''
      artPending = false
    } else {
      artNext = Date.now() + 700
    }
  }
  function poll() {
    var s = {v: 2, t: Date.now(), ack: ack, running: false}
    s.running = q(function () { return music.running() }, false)
    if (s.running) {
      try {
        s.state = music.playerState()
        s.volume = q(function () { return music.soundVolume() }, 50)
        s.shuffle = q(function () { return music.shuffleEnabled() }, false)
        var t = music.currentTrack
        var name = q(function () { return t.name() }, '')
        if (name !== '') {
          s.name = name
          s.artist = q(function () { return t.artist() }, '')
          s.album = q(function () { return t.album() }, '')
          s.duration = q(function () { return t.duration() }, 0)
          s.position = q(function () { return music.playerPosition() }, 0)
          s.pt = Date.now()
          s.fav = q(function () { return t.favorited() }, null)
          if (s.fav === null) s.fav = q(function () { return t.loved() }, false)
          var id = q(function () { return t.persistentID() }, '')
          s.id = /^[A-Za-z0-9]+$/.test(id) ? id : key(name + '|' + s.artist + '|' + s.album)
          if (s.id !== lastId) {
            lastId = s.id
            artFile = ''
            artPending = true
            artTries = 0
            artNext = Date.now() + 500
          }
          settleArt(s)
          s.art = artFile
          s.artPending = artPending
        }
      } catch (e) {
        if (String(e).indexOf('-1743') >= 0) s.error = 'permission'
      }
    }
    write(dir + '/state.json', JSON.stringify(s))
  }
  function act(cmd, arg) {
    try {
      if (cmd === 'toggle') music.playpause()
      else if (cmd === 'play') music.play()
      else if (cmd === 'pause') music.pause()
      else if (cmd === 'next') music.nextTrack()
      else if (cmd === 'prev') music.backTrack()
      else if (cmd === 'seek') music.playerPosition = Math.max(0, Number(arg) || 0)
      else if (cmd === 'volume') music.soundVolume = Math.max(0, Math.min(100, Math.round(Number(arg) || 0)))
      else if (cmd === 'fav') {
        var on = arg === '1'
        try { music.currentTrack.favorited = on } catch (e) { music.currentTrack.loved = on }
      }
      else if (cmd === 'shuffle') music.shuffleEnabled = arg === '1'
    } catch (e) {}
  }
  while (Date.now() - started < 1800000) {
    var did = false
    lines().forEach(function (p) {
      var seq = Number(p[0])
      if (seq > ack) { ack = seq; act(p[1], p[2]); did = true }
    })
    var now = Date.now()
    if (did || now - lastPoll > 450) { lastPoll = now; poll() }
    if (now - selfCheck > 2000) {
      selfCheck = now
      var text = read(selfPath)
      if (text !== '' && text !== selfText) $.exit(3)
    }
    delay(0.1)
  }
}
JXA
[ $? -eq 3 ] && exec sh "$0"
sleep 1
done
]==]

	local function say(text, dur)
		if _nvL.notify then pcall(_nvL.notify, "Apple Music", text, dur or 5) end
	end
	local function clip(text)
		local ok = false
		pcall(function()
			local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
			if type(fn) == "function" then fn(text); ok = true end
		end)
		return ok
	end
	local function decode(body)
		if type(body) ~= "string" or body == "" then return nil end
		local ok, data = pcall(hs.JSONDecode, hs, body)
		return ok and data or nil
	end
	local function ensureDir(path)
		pcall(function()
			local cur = ""
			for part in path:gmatch("[^/]+") do
				cur = cur == "" and part or (cur .. "/" .. part)
				if not isfolder(cur) then makefolder(cur) end
			end
		end)
	end
	local function now()
		local ok, ms = pcall(function() return DateTime.now().UnixTimestampMillis end)
		return ok and ms or math.floor(os.time() * 1000)
	end

	function AM.on() return _G._nv_musicApple == true end
	function AM.alive() return AM.seenT ~= nil and os.clock() - AM.seenAt < 3 end
	function AM.status()
		if not AM.alive() then return "off" end
		if (AM.version or 0) < AM.VERSION then return "outdated" end
		if AM.blocked then return "permission" end
		if not AM.running then return "closed" end
		return AM.st.title and "playing" or "idle"
	end
	function AM.nameOf(s)
		if not (s and s.title) then return nil end
		return (s.artist and s.artist ~= "") and (s.artist .. " - " .. s.title) or s.title
	end
	function AM.command()
		return [[sh "$(find ~ -maxdepth 6 \( -path ~/Library -o -path ~/.Trash \) -prune -o -path '*/Yunk/AppleMusic/bridge.txt' -print -quit 2>/dev/null)"]]
	end
	function AM.install()
		ensureDir(AM.dir)
		local ok = pcall(writefile, AM.dir .. "/bridge.txt", AM.BRIDGE)
		return ok
	end
	function AM.setup()
		if not AM.install() then
			say("Your executor could not save the helper file.")
			return false
		end
		if clip(AM.command()) then
			say("Command copied. Paste it into Terminal and press Return. Guide at yunk.pro/applemusic", 9)
		else
			say("Open yunk.pro/applemusic in your browser to finish setting it up.", 8)
		end
		return true
	end
	function AM.copyGuide()
		if clip(AM.GUIDE) then
			say("Link copied. Open yunk.pro/applemusic in your browser to set it up.", 8)
		else
			say("Open yunk.pro/applemusic in your browser to set it up.", 8)
		end
	end

	function AM.send(cmd, arg)
		local seq = math.max(AM.seq + 1, now())
		AM.seq = seq
		for i = #AM.queue, 1, -1 do
			local e = AM.queue[i]
			if e.seq <= AM.ack or ((cmd == "seek" or cmd == "volume") and e.cmd == cmd) then table.remove(AM.queue, i) end
		end
		AM.queue[#AM.queue + 1] = {seq = seq, cmd = cmd, arg = arg}
		while #AM.queue > 12 do table.remove(AM.queue, 1) end
		AM.holdUntil = os.clock() + 2
		local out = {}
		for _, e in AM.queue do out[#out + 1] = tostring(e.seq) .. " " .. e.cmd .. (e.arg ~= nil and (" " .. tostring(e.arg)) or "") end
		ensureDir(AM.dir)
		pcall(writefile, AM.dir .. "/cmd.txt", table.concat(out, "\n") .. "\n")
		if not AM.alive() then say("Start the Apple Music helper first. Steps at yunk.pro/applemusic.") end
	end
	function AM.position()
		local s = AM.st
		if not s.duration then return 0 end
		return math.clamp((s.progress or 0) + (s.playing and os.clock() - (s.at or os.clock()) or 0), 0, s.duration)
	end
	function AM.toggle()
		local s = AM.st
		s.progress, s.at = AM.position(), os.clock()
		s.playing = not s.playing and s.title ~= nil
		AM.send("toggle")
	end
	function AM.next() AM.send("next") end
	function AM.prev() AM.send("prev") end
	function AM.seek(sec)
		local s = AM.st
		if not s.duration then return end
		s.progress, s.at = math.clamp(tonumber(sec) or 0, 0, s.duration), os.clock()
		AM.send("seek", string.format("%.2f", s.progress))
	end
	function AM.setVolume(rel)
		rel = math.clamp(tonumber(rel) or 0, 0, 1)
		AM.st.volume = rel * 100
		AM.send("volume", math.floor(rel * 100 + 0.5))
	end
	function AM.setShuffle(on)
		AM.st.shuffle = on and true or false
		AM.shufWant = {on = AM.st.shuffle, at = os.clock()}
		AM.send("shuffle", AM.st.shuffle and 1 or 0)
	end
	function AM.isLiked() return AM.st.fav == true end
	function AM.toggleLike()
		if not AM.st.title then return end
		AM.st.fav = not AM.st.fav
		AM.favWant = {key = (AM.st.id and AM.st.id ~= "") and AM.st.id or AM.st.title, fav = AM.st.fav, at = os.clock()}
		AM.send("fav", AM.st.fav and 1 or 0)
	end

	function AM.coverPath(id)
		local a = id and AM.art[id]
		return type(a) == "table" and a.path or nil
	end
	function AM.artNow()
		local a = AM.st.id and AM.art[AM.st.id]
		return type(a) == "table" and a.asset or nil
	end
	local function kind(body)
		if type(body) ~= "string" or #body < 64 then return nil end
		if body:sub(1, 8) == "\137PNG\r\n\26\n" then return ".png" end
		if body:sub(1, 2) == "\255\216" then return ".jpg" end
		return nil
	end
	local function store(id, body)
		local ext = kind(body)
		if not ext then return nil end
		ensureDir(AM.dir .. "/covers")
		local path = AM.dir .. "/covers/" .. id .. "_" .. #body .. ext
		if not pcall(writefile, path, body) then return nil end
		local ok, asset = pcall(getcustomasset, path)
		if ok and type(asset) == "string" and asset ~= "" then return {asset = asset, path = path} end
		return nil
	end
	local function httpGet(url)
		local send = _G._nv_httpSend
		local res = send and send({Url = url, Method = "GET"})
		if res and res.StatusCode == 200 then return res.Body end
		local ok, body = pcall(function() return game:HttpGet(url) end)
		return ok and body or nil
	end
	local function norm(x) return (tostring(x or ""):lower():gsub("%W", "")) end
	local function trimAlbum(x) return (tostring(x or ""):gsub("%s*%-%s*Single$", ""):gsub("%s*%-%s*EP$", "")) end
	function AM.findCover(s)
		local title, artist, album = norm(s.title), norm(s.artist), norm(trimAlbum(s.album))
		local function artistMatch(name)
			local n = norm(name)
			return n ~= "" and (n == artist or (#n >= 3 and artist:find(n, 1, true) ~= nil))
		end
		local term = hs:UrlEncode(((s.artist or "") .. " " .. (s.title or "")):gsub("%s+", " "))
		local dz = decode(httpGet("https://api.deezer.com/search?limit=10&q=" .. term))
		local pick, top = nil, 3
		for _, r in type(dz) == "table" and type(dz.data) == "table" and dz.data or {} do
			if type(r) == "table" and type(r.album) == "table" and type(r.artist) == "table" then
				local url = r.album.cover_xl or r.album.cover_big
				local score = ((norm(r.title) == title or norm(r.title_short) == title) and 2 or 0) + (artistMatch(r.artist.name) and 2 or 0) + (norm(trimAlbum(r.album.title)) == album and 1 or 0)
				if type(url) == "string" and score > top then pick, top = url, score end
			end
		end
		if pick then return httpGet(pick) end
		local data = decode(httpGet("https://itunes.apple.com/search?media=music&entity=song&limit=25&explicit=Yes&term=" .. term))
		local best
		top = 3
		for _, r in type(data) == "table" and data.results or {} do
			if type(r) == "table" and type(r.artworkUrl100) == "string" then
				local score = (norm(r.trackName) == title and 2 or 0) + (artistMatch(r.artistName) and 2 or 0) + (norm(trimAlbum(r.collectionName)) == album and 1 or 0)
				if score > top then best, top = r, score end
			end
		end
		if not best then return nil end
		return httpGet((best.artworkUrl100:gsub("100x100bb", "600x600bb")))
	end
	function AM.fetchArt(s)
		local id = s.id
		if not id or AM.art[id] ~= nil then return end
		if (AM.version or 0) < AM.VERSION and type(s.art) == "string" and s.art ~= "" then s = table.clone(s); s.art = "" end
		if s.artPending then
			AM.waitArt = AM.waitArt or {}
			AM.waitArt[id] = AM.waitArt[id] or os.clock()
			if os.clock() - AM.waitArt[id] < 6 then return end
		end
		AM.art[id] = false
		local rel = s.art
		task.spawn(function()
			local got
			if type(rel) == "string" and rel ~= "" then
				for _ = 1, 4 do
					local ok, body = pcall(readfile, AM.dir .. "/" .. rel)
					got = ok and store(id, body) or nil
					if got then break end
					task.wait(0.25)
				end
			end
			if not got then got = store(id, AM.findCover(s)) end
			if got then
				AM.art[id] = got
				AM.artRev = (AM.artRev or 0) + 1
			else
				task.delay(30, function() if AM.art[id] == false then AM.art[id] = nil end end)
			end
		end)
	end

	function AM.read()
		local ok, body = pcall(readfile, AM.dir .. "/state.json")
		local data = ok and decode(body) or nil
		if type(data) ~= "table" or tonumber(data.t) == nil then return end
		local fresh = data.t ~= AM.seenT
		if fresh then AM.seenT, AM.seenAt = data.t, os.clock() end
		AM.ack = math.max(AM.ack, tonumber(data.ack) or 0)
		AM.running = data.running == true
		AM.blocked = data.error == "permission"
		AM.version = tonumber(data.v) or 0
		if AM.version < AM.VERSION and not AM.toldOld and AM.on() then
			AM.toldOld = true
			AM.install()
			local copied = clip(AM.command())
			say("Your helper is out of date, so covers are off. In its Terminal window press Ctrl+C, then "
				.. (copied and "paste and run the command again. It is copied." or "run the command from yunk.pro/applemusic again."), 12)
		end
		local hold = AM.ack < AM.seq and os.clock() < (AM.holdUntil or 0)
		local s = {at = os.clock()}
		if AM.running and type(data.name) == "string" and data.name ~= "" then
			s.title, s.artist, s.album = data.name, tostring(data.artist or ""), tostring(data.album or "")
			s.id, s.art = tostring(data.id or ""), data.art
			s.artPending = data.artPending == true
			s.duration = tonumber(data.duration) or 0
			s.progress = tonumber(data.position) or 0
			s.playing = data.state == "playing"
			if s.playing then s.progress += math.clamp((now() - (tonumber(data.pt) or tonumber(data.t))) / 1000, 0, 1.5) end
			s.fav = data.fav == true
		end
		s.volume = tonumber(data.volume) or AM.st.volume
		s.shuffle = data.shuffle == true
		local reported = s.fav
		local old = AM.st
		if hold and old.title and s.title == old.title then
			s.playing, s.progress, s.at, s.fav, s.volume = old.playing, AM.position(), os.clock(), old.fav, old.volume
		elseif old.title and s.title == old.title and s.playing and old.playing then
			local cur = AM.position()
			local d = s.progress - cur
			if not fresh then
				s.progress = cur
			elseif math.abs(d) < 1.2 then
				s.progress = cur + d * 0.2
			end
		end
		local shuf = AM.shufWant
		if shuf then
			if s.shuffle == shuf.on or os.clock() - shuf.at > 10 then
				AM.shufWant = nil
			else
				s.shuffle = shuf.on
			end
		end
		local want = AM.favWant
		if want then
			local key = (s.id and s.id ~= "") and s.id or s.title
			if key ~= want.key or reported == want.fav or os.clock() - want.at > 10 then
				AM.favWant = nil
			else
				s.fav = want.fav
			end
		end
		AM.st = s
		if s.id and s.id ~= "" then AM.fetchArt(s) end
	end

	function AM.setSource(on)
		on = on and true or false
		if (_G._nv_musicApple == true) == on then return end
		_G._nv_musicApple = on
		if on then
			local sp = _G._nv_spotify
			if sp and sp.setSource then pcall(sp.setSource, false) end
			if _G._nv_mp3LocalPause then pcall(_G._nv_mp3LocalPause) end
			if not AM.alive() then
				AM.install()
				AM.copyGuide()
			end
		end
		if _G._nv_saveSettings then pcall(_G._nv_saveSettings) end
		if _G._nv_deckRefresh and _G._nv_deckRefresh[4] then pcall(_G._nv_deckRefresh[4]) end
	end
	function AM.leave()
		if AM.st.playing then
			AM.st.playing = false
			AM.send("pause")
		end
		AM.setSource(false)
		say("Playing from SoundCloud now.")
	end
	function AM.wrap(base)
		if base.apple then return base end
		local fake = setmetatable({}, {
			__index = function(_, k)
				if k == "TimePosition" then return AM.position() end
				if k == "TimeLength" then return AM.st.duration or 0 end
				if k == "IsPlaying" or k == "Playing" then return AM.st.playing == true end
				if k == "Volume" then return (AM.st.volume or 50) / 100 end
				if k == "PlaybackLoudness" then return 0 end
				return nil
			end,
			__newindex = function(_, k, v)
				if k == "Volume" then AM.setVolume(v) elseif k == "TimePosition" then AM.seek(v) end
			end,
		})
		local function entry() return AM.st.title and {name = AM.nameOf(AM.st), apple = true} or nil end
		local over = {
			sound = function() return fake end,
			tracks = function()
				local list = table.clone(base.tracks())
				local e = entry()
				if e then list[#list + 1] = e end
				return list
			end,
			index = function() return AM.st.title and #base.tracks() + 1 or 0 end,
			play = function(i)
				if i == #base.tracks() + 1 then
					if not AM.st.playing then AM.toggle() end
				else
					AM.leave()
					base.play(i)
				end
			end,
			queue = function() return {} end,
			shuffle = function(on)
				if on ~= nil then AM.setShuffle(on) end
				return AM.st.shuffle == true
			end,
			seek = function(sec) AM.seek(sec) end,
			spotify = function() return false end,
			apple = function() return true end,
		}
		base.library = base.library or base.tracks
		local baseArt, baseEnsure = _G._nv_musicTrackArt, _G._nv_mp3EnsureArt
		_G._nv_musicTrackArt = function(i)
			if AM.on() and i == #base.tracks() + 1 then return AM.artNow() end
			if baseArt then return baseArt(i) end
			return nil
		end
		_G._nv_mp3EnsureArt = function(name, cb)
			if AM.on() and AM.st.title and name == AM.nameOf(AM.st) then
				task.spawn(function()
					for _ = 1, 40 do
						local a = AM.artNow()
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
			if over[k] and AM.on() then return over[k] end
			if k == "apple" then return nil end
			return base[k]
		end})
	end

	pcall(function()
		local path = AM.dir .. "/bridge.txt"
		if isfile(path) and readfile(path) ~= AM.BRIDGE then writefile(path, AM.BRIDGE) end
	end)
	local gen = (_G._nv_appleGen or 0) + 1
	_G._nv_appleGen = gen
	task.spawn(function()
		while _G._nv_appleGen == gen do
			pcall(AM.read)
			task.wait(AM.on() and 0.25 or 1.5)
		end
	end)
end
