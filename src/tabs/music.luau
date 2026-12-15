return function(env, panel)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local _request = env._request
local createInstance = env.createInstance
local font = env.font
local hideMusicCover = env.hideMusicCover
local musicIslandCover = env.musicIslandCover
local runService = env.runService
local tween = env.tween
local userInputService = env.userInputService
	local function fmt(s)
		s = math.floor(s or 0)
		return string.format("%d:%02d", math.floor(s / 60), s % 60)
	end


	local _H_PAD=18
 local _HDR_H=66
 local hdr,hdrSub=_G._nv_pageHeader(panel,"Music","Your soundtrack")
 panel:SetAttribute("ContentRevision","Album player 2")


	local tokenSec, mp3Sec
	local mp3Panel, mp3PanelToggle
    local libraryNavigation
	local showMp3Player
	local musicPlayerBtn
	local mp3Sound, mp3Tracks, mp3Index, mp3Playing
	local mp3TitleLbl, mp3ArtistLbl, mp3ProgFill, mp3TimeL, mp3TimeR, mp3PlayBtn
    local mp3SeekSlider
	local mp3DurSec, mp3PosSec, _mp3LastTick
	local mp3ScrollList
	local tabArtImg, tabTitleLbl, tabArtistLbl, tabPlayBtn, tabTimeL, tabTimeR
	local tabProgFill, _tabStarBtn, _refreshTabStar
	local _mp3StarBtn, _refreshMp3PanelStar
	local refreshAllMp3Stars
	local syncMusicTabUI
	local artBloom
 local musicImmersive=false
 local lastCoverColor
	local musicCoverGlows = {}
	local coverSampleTok = 0
	local T_COVER_GLOW = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

	local function addMusicCoverGlow(parent, radius, zIndex, rotation, idleBt)
		if not parent then return end
		local glow = createInstance("Frame", {
			Name = "CoverGlow",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = zIndex or parent.ZIndex,
			Active = false,
		})
		pcall(function() glow.Interactable = false end)
		glow.Parent = parent
		createInstance("UICorner", { Parent = glow, CornerRadius = UDim.new(0, radius or 14) })
		local g = createInstance("UIGradient", {
			Rotation = rotation or -35,
			Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.22),
			NumberSequenceKeypoint.new(0.24, 0.58),
			NumberSequenceKeypoint.new(0.52, 0.90),
			NumberSequenceKeypoint.new(1, 1),
		}),
			Parent = glow,
		})
		musicCoverGlows[#musicCoverGlows + 1] = { frame = glow, bt = idleBt or 0.55 }
		return glow
	end

	addMusicCoverGlow(panel, 14, 9, 0, 0.48)
	addMusicCoverGlow(panel, 14, 9, 145, 0.7)

	local function punchCoverColor(c)
		local h, s, v = c:ToHSV()
		s = math.clamp(s * 1.28, 0.42, 1)
		v = math.clamp(math.max(v, 0.34) * 1.12, 0.4, 0.95)
		return Color3.fromHSV(h, s, v)
	end

	local function scoreCoverPixel(c)
		if not c then return -1 end
		local mx = math.max(c.R, c.G, c.B)
		local mn = math.min(c.R, c.G, c.B)
		local sat = (mx <= 0.001) and 0 or ((mx - mn) / mx)
		local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
		if sat < 0.14 or lum < 0.1 or lum > 0.9 then return -1 end
		return sat * (1 - math.abs(lum - 0.5)) * mx
	end

	local function pickFromEditable(ei)
		if not ei then return nil end
		local best, bestScore
		pcall(function()
			local sz = ei.Size
			if not sz or sz.X < 2 or sz.Y < 2 then return end
			local stepX = math.max(1, math.floor(sz.X / 14))
			local stepY = math.max(1, math.floor(sz.Y / 14))
			local function pixelAt(x, y)
				local col
				pcall(function()
					local buf = ei:ReadPixelsBuffer(Vector2.new(x, y), Vector2.new(1, 1))
					col = Color3.fromRGB(buffer.readu8(buf, 0), buffer.readu8(buf, 1), buffer.readu8(buf, 2))
				end)
				if col then return col end
				pcall(function()
					local t = ei:ReadPixels(Vector2.new(x, y), Vector2.new(1, 1))
					if type(t) ~= "table" then return end
					local r, g, b = t[1], t[2], t[3]
					if not (type(r) == "number" and type(g) == "number" and type(b) == "number") then return end
					if r > 1 or g > 1 or b > 1 then
						col = Color3.fromRGB(r, g, b)
					else
						col = Color3.new(r, g, b)
					end
				end)
				return col
			end
			for y = 0, sz.Y - 1, stepY do
				for x = 0, sz.X - 1, stepX do
					local c = pixelAt(x, y)
					local score = scoreCoverPixel(c)
					if score > (bestScore or -1) then
						bestScore = score
						best = c
					end
				end
			end
		end)
		pcall(function() ei:Destroy() end)
		return best
	end

	local function openEditableImage(asset)
		if type(asset) ~= "string" or asset == "" then return nil end
		local AS = game:GetService("AssetService")
		local ei
		pcall(function() ei = AS:CreateEditableImageAsync(asset) end)
		if ei then return ei end
		pcall(function()
			if tabArtImg and tabArtImg.ImageContent then
				ei = AS:CreateEditableImageAsync(tabArtImg.ImageContent)
			end
		end)
		if ei then return ei end
		pcall(function()
			if Content and Content.fromUri then
				ei = AS:CreateEditableImageAsync(Content.fromUri(asset))
			end
		end)
		return ei
	end

	local function openEditableFromBytes(body)
		if type(body) ~= "string" or #body < 64 then return nil end
		local AS = game:GetService("AssetService")
		local ei
		pcall(function()
			if Content and Content.fromBinary and buffer and buffer.fromstring then
				ei = AS:CreateEditableImageAsync(Content.fromBinary(buffer.fromstring(body)))
			end
		end)
		if ei then return ei end
		pcall(function()
			if Content and Content.fromBinary then
				ei = AS:CreateEditableImageAsync(Content.fromBinary(body))
			end
		end)
		return ei
	end

	local sampleCoverFromDisk

	local function sampleCoverColor(asset)
		local best = pickFromEditable(openEditableImage(asset))
		if not best and sampleCoverFromDisk then
			best = sampleCoverFromDisk()
		end
		return best and punchCoverColor(best) or nil
	end

	local function paintCoverEmit(col)
  lastCoverColor=col
  if not musicImmersive then col=nil end
		for _, item in musicCoverGlows do
			local glow = item.frame
			if glow and glow.Parent then
				if col then
					local dark = col:Lerp(Color3.fromRGB(12, 12, 14), 0.45)
					glow.BackgroundColor3 = col
					local g = glow:FindFirstChildOfClass("UIGradient")
					if g then g.Color = ColorSequence.new(col, dark) end
					tween(glow, T_COVER_GLOW, { BackgroundTransparency = item.bt })
				else
					tween(glow, T_COVER_GLOW, { BackgroundTransparency = 1 })
				end
			end
		end
		if artBloom and artBloom.Parent then
			if col then
				artBloom.ImageColor3 = col
				tween(artBloom, T_COVER_GLOW, { ImageTransparency = 0.18 })
			else
				tween(artBloom, T_COVER_GLOW, { ImageTransparency = 1 })
			end
		end
	end
	local _tabProgRatio = -1
	local function updateTabProgBar()
		if not tabProgFill then return end
		local ratio = 0
		if mp3DurSec and mp3DurSec > 0 then
			ratio = math.clamp((mp3PosSec or 0) / mp3DurSec, 0, 1)
		end
		if ratio == _tabProgRatio then return end
		_tabProgRatio = ratio
		tabProgFill.Size = UDim2.new(ratio, 0, 1, 0)
	end
	local function setMp3PlayingFlag(on)
		mp3Playing = on and true or false
		_G._nv_mp3IsPlaying = mp3Playing
	end
	_G._nv_mp3IsPlaying = false

	local MP3_FOLDER = "Yunk/songs"

	local mp3HsFav = game:GetService("HttpService")






	local function currentMp3Track()
		local tracks = mp3Tracks or {}
		local idx = tonumber(mp3Index) or 0
		if idx > 0 and tracks[idx] then return tracks[idx] end
		return nil
	end


	local refreshShuffleBtns
	refreshAllMp3Stars = function()
		if refreshShuffleBtns then refreshShuffleBtns() end
	end




	local MP3_PLAYLISTS_FILE = MP3_FOLDER .. "/playlists.json"
	local MP3_PLAYLIST_NAME_MAX = 20
	local mp3Playlists = {}
	local mp3SelectedPl = {}
	local mp3ShuffleOn = false
	local mp3ShuffleHist = {}

	local function clampPlaylistName(name)
		name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if utf8 and utf8.len then
			local len = utf8.len(name)
			if type(len) == "number" and len > MP3_PLAYLIST_NAME_MAX then
				local off = utf8.offset(name, MP3_PLAYLIST_NAME_MAX + 1)
				if type(off) == "number" and off > 1 then
					name = name:sub(1, off - 1)
				end
			elseif not len and #name > MP3_PLAYLIST_NAME_MAX then
				name = name:sub(1, MP3_PLAYLIST_NAME_MAX)
			end
		elseif #name > MP3_PLAYLIST_NAME_MAX then
			name = name:sub(1, MP3_PLAYLIST_NAME_MAX)
		end
		return name
	end

	local function newPlaylistId()
		local id
		pcall(function()
			id = game:GetService("HttpService"):GenerateGUID(false)
		end)
		if type(id) ~= "string" or id == "" then
			id = tostring(os.clock()) .. tostring(math.random(1000, 9999))
		end
		return id
	end

	local function saveMp3Playlists()
		pcall(function()
			if type(writefile) ~= "function" then return end
			if isfolder and not isfolder("Yunk") and makefolder then makefolder("Yunk") end
			if isfolder and not isfolder(MP3_FOLDER) and makefolder then makefolder(MP3_FOLDER) end
			local selected = {}
			for id, on in mp3SelectedPl do
				if on then selected[#selected + 1] = id end
			end
			local payload = {
				playlists = mp3Playlists,
				selected = selected,
				shuffle = mp3ShuffleOn and true or false,
			}
			writefile(MP3_PLAYLISTS_FILE, mp3HsFav:JSONEncode(payload))
		end)
	end

	local function loadMp3Playlists()
		mp3Playlists = {}
		mp3SelectedPl = {}
		mp3ShuffleOn = false
		pcall(function()
			if type(isfile) ~= "function" or not isfile(MP3_PLAYLISTS_FILE) then return end
			if type(readfile) ~= "function" then return end
			local raw = readfile(MP3_PLAYLISTS_FILE)
			local ok, data = pcall(mp3HsFav.JSONDecode, mp3HsFav, raw)
			if not ok or type(data) ~= "table" then return end
			local list = data.playlists or data
			if type(list) ~= "table" then return end
			for _, pl in list do
				if type(pl) == "table" then
					local songs = {}
					if type(pl.songs) == "table" then
						for _, s in pl.songs do
							if type(s) == "string" and s ~= "" then
								songs[#songs + 1] = s
							end
						end
					end
					mp3Playlists[#mp3Playlists + 1] = {
						id = (type(pl.id) == "string" and pl.id ~= "") and pl.id or newPlaylistId(),
						name = clampPlaylistName(pl.name or "Playlist"),
						songs = songs,
					}
				end
			end
			if type(data.selected) == "table" then
				local picked = nil
				for _, id in data.selected do
					if type(id) == "string" then
						for _, pl in mp3Playlists do
							if pl.id == id then
								picked = id
								break
							end
						end
					end
					if picked then break end
				end
				if picked then mp3SelectedPl[picked] = true end
			end
			if data.shuffle == true then mp3ShuffleOn = true end
		end)
	end

	local function playlistHasSong(pl, name)
		if not (pl and type(name) == "string") then return false end
		for _, s in pl.songs or {} do
			if s == name then return true end
		end
		return false
	end

	local function playlistById(id)
		for _, pl in mp3Playlists do
			if pl.id == id then return pl end
		end
		return nil
	end

	local function selectedPlaylistList()
		local out = {}
		for _, pl in mp3Playlists do
			if mp3SelectedPl[pl.id] then out[#out + 1] = pl end
		end
		return out
	end

	local function setPlaybackPlaylist(plId)
		local nextSel = {}
		if type(plId) == "string" and plId ~= "" and playlistById(plId) then
			nextSel[plId] = true
		end
		local same = true
		for id in mp3SelectedPl do
			if not nextSel[id] then same = false break end
		end
		if same then
			for id in nextSel do
				if not mp3SelectedPl[id] then same = false break end
			end
		end
		if same then return end
		mp3SelectedPl = nextSel
		mp3ShuffleHist = {}
		saveMp3Playlists()
	end

	local function playlistIdContainingTrack(trackName)
		if type(trackName) ~= "string" or trackName == "" then return nil end
		local selected = selectedPlaylistList()
		for _, pl in selected do
			if playlistHasSong(pl, trackName) then return pl.id end
		end
		for _, pl in mp3Playlists do
			if playlistHasSong(pl, trackName) then return pl.id end
		end
		return nil
	end

	local function playlistNameForTrack(trackName)
		if type(trackName) ~= "string" or trackName == "" then return nil end
		local selected = selectedPlaylistList()
		if #selected == 0 then return nil end
		for _, pl in selected do
			for _, s in pl.songs or {} do
				if s == trackName then return pl.name end
			end
		end
		return nil
	end

	local function uniquePlaylistName(base, ignoreId)
		base = clampPlaylistName(base)
		if base == "" then base = "Playlist" end
		local taken = {}
		for _, pl in mp3Playlists do
			if pl.id ~= ignoreId and type(pl.name) == "string" then taken[pl.name] = true end
		end
		if not taken[base] then return base end
		for i = 2, 99 do
			local suffix = " " .. tostring(i)
			local room = math.max(1, MP3_PLAYLIST_NAME_MAX - #suffix)
			local n = clampPlaylistName(base:sub(1, room) .. suffix)
			if n ~= "" and not taken[n] then return n end
		end
		return clampPlaylistName(base)
	end

	local function removeSongFromAllPlaylists(name)
		if type(name) ~= "string" or name == "" then return end
		local changed = false
		for _, pl in mp3Playlists do
			local songs = pl.songs or {}
			local nextSongs = {}
			for _, s in songs do
				if s ~= name then nextSongs[#nextSongs + 1] = s end
			end
			if #nextSongs ~= #songs then
				pl.songs = nextSongs
				changed = true
			end
		end
		if changed then saveMp3Playlists() end
	end

	local function mp3NowPlayingSubtitle(track)
		if track and type(track.name) == "string" then
			local plName = playlistNameForTrack(track.name)
			if plName and plName ~= "" then return plName end
			local name = tostring(track.name)
			local artist, title = name:match("^%s*(.-)%s+%-%s+(.+)%s*$")
			if artist and title and #artist > 0 and #title > 0 then
				return artist
			end
			return "SoundCloud"
		end
		return "Use Music settings to add songs"
	end

	loadMp3Playlists()
	local TAB_ART_FALLBACK = "note"
	local PLACEHOLDER_TINT = Color3.fromRGB(180,180,180)

	local function mp3SplitName(name)
		name = tostring(name or "No Track")
		local artist, title = name:match("^%s*(.-)%s+%-%s+(.+)%s*$")
		if artist and title and #artist > 0 and #title > 0 then
			return title, artist
		end
		return name, "SoundCloud"
	end

	local function mp3TabHttpGet(url)
		if type(url) ~= "string" or url == "" then return nil end
		local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request) or _request
		if type(req) == "function" then
			local ok, res = pcall(req, {
				Url = url,
				Method = "GET",
				Headers = {
					["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
					["Accept"] = "image/avif,image/webp,image/apng,image/*,*/*;q=0.8",
					["Referer"] = "https://soundcloud.com/",
				},
			})
			if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 64 then
				local code = tonumber(res.StatusCode) or 0
				if res.Success == true or code == 0 or code < 400 then
					return res.Body
				end
			end
		end
		local ok, data = pcall(function() return game:HttpGet(url, true) end)
		if ok and type(data) == "string" and #data > 64 then return data end
		return nil
	end

	local function applyArtTo(img, asset, dim)
		if not (img and img.Parent and asset) then return end
		if asset == TAB_ART_FALLBACK then
			_G._nv_setIcon(img, asset)
		else
			_G._nv_setIcon(img, "")
			img.Image = asset
		end
		img.ImageTransparency = dim and 0.08 or 0
		img.ImageColor3 = dim and PLACEHOLDER_TINT or Color3.new(1, 1, 1)
		pcall(function()
			img.ScaleType = asset==TAB_ART_FALLBACK and Enum.ScaleType.Fit or Enum.ScaleType.Crop
		end)
		if img ~= tabArtImg then return end
		local isPlaceholder = dim
			or asset == TAB_ART_FALLBACK
		coverSampleTok = coverSampleTok + 1
		local tok = coverSampleTok
		if isPlaceholder then
			paintCoverEmit(nil)
			return
		end
		task.spawn(function()
			local col = sampleCoverColor(asset)
			if tok ~= coverSampleTok then return end
			paintCoverEmit(col)
		end)
	end

	local function tabArtPaths(trackName)
		return {
			MP3_FOLDER .. "/" .. trackName .. ".art.jpg",
			MP3_FOLDER .. "/" .. trackName .. ".art.png",
			MP3_FOLDER .. "/" .. trackName .. ".png",
			MP3_FOLDER .. "/" .. trackName .. ".jpg",
			MP3_FOLDER .. "/" .. trackName .. ".jpeg",
		}
	end

	sampleCoverFromDisk = function()
		local names = {}
		local cur = currentMp3Track()
		if cur and type(cur.name) == "string" then names[#names + 1] = cur.name end
		if tabArtImg then
			local attr = tabArtImg:GetAttribute("TrackName")
			if type(attr) == "string" and attr ~= "" then names[#names + 1] = attr end
		end
		if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
		for _, name in names do
			for _, path in tabArtPaths(name) do
				if isfile(path) then
					local ok, body = pcall(readfile, path)
					if ok and type(body) == "string" then
						local fromBytes = pickFromEditable(openEditableFromBytes(body))
						if fromBytes then return fromBytes end
						local asset
						if type(getcustomasset) == "function" then
							local okA, out = pcall(getcustomasset, path)
							if okA then asset = out end
						end
						if type(asset) == "string" and asset ~= "" then
							local fromAsset = pickFromEditable(openEditableImage(asset))
							if fromAsset then return fromAsset end
						end
					end
				end
			end
		end
		return nil
	end


	local function tabLoadLocalArt(trackName)
		if type(getcustomasset) ~= "function" or type(isfile) ~= "function" then return nil end
		for _, p in tabArtPaths(trackName) do
			if isfile(p) then
				local ok, out = pcall(getcustomasset, p)
				if ok and type(out) == "string" and out ~= "" then return out end
			end
		end
		return nil
	end

	local function setTabArtForTrack(track)
		if not tabArtImg then return end
		if not track then applyArtTo(tabArtImg,TAB_ART_FALLBACK,true)return end

		if not tabArtImg.Image or tabArtImg.Image == "" then
			applyArtTo(tabArtImg, TAB_ART_FALLBACK, true)
		end
		if track and type(track.name) == "string" then
			local localArt = tabLoadLocalArt(track.name)
			if localArt then
				applyArtTo(tabArtImg, localArt)
				pcall(function() tabArtImg:SetAttribute("TrackName", track.name) end)
				return
			end

			if type(_G._nv_mp3EnsureArt) == "function" then
				_G._nv_mp3EnsureArt(track.name, function(asset)
					if asset and tabArtImg and tabArtImg.Parent then
						applyArtTo(tabArtImg, asset)
						pcall(function() tabArtImg:SetAttribute("TrackName", track.name) end)
					end
				end)
			end
		end
	end

	local function buildTokenSec()
		tokenSec = createInstance("Frame", {
			Parent = panel,
			Name = "TokenSec",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 78),
			Size = UDim2.new(1, 0, 1, -78),
			Visible = true,
			ZIndex = 11,
		})

		local PAD = 2
		local EDGE_TOP = 0
		local EDGE_BOT = 0


		local left = createInstance("Frame", {
			Parent = tokenSec,
			Name = "NowPlaying",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, PAD, 0, EDGE_TOP),
			Size = UDim2.new(1, -(PAD * 2), 1, -(EDGE_TOP + EDGE_BOT)),
			ZIndex = 12,
			ClipsDescendants = false,
		})



		local ART_CORNER = 16
		local ART_INSET = 0
		local TIME_W = 32
		local PROG_GAP = 6

		local mediaStack = createInstance("Frame", {
			Parent = left,
			Name = "MediaStack",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 200),
			ZIndex = 12,
		})

		artBloom = createInstance("ImageLabel", {
			Parent = mediaStack,
			Name = "CoverBloom",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, 86, 0, 114),
			Size = UDim2.new(0, 320, 0, 320),
			Image = "rbxassetid://3523728077",
			ImageColor3 = Color3.new(1, 1, 1),
			ImageTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 12,
		})
		pcall(function() artBloom.Interactable = false end)

		local artRing = createInstance("Frame", {
			Parent = mediaStack,
			Name = "ArtRing",
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 28),
			Size = UDim2.new(0, 172, 0, 172),
			ZIndex = 13,
		})
		createInstance("UICorner", { Parent = artRing, CornerRadius = UDim.new(0, ART_CORNER) })
		local artStroke = createInstance("UIStroke", { Parent = artRing, Color = C.STROKE, Thickness = 1.5, Transparency = 0.88 })

		tabArtImg = createInstance("ImageLabel", {
			Parent = artRing,
			Name = "AlbumArt",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, -(ART_INSET * 2), 1, -(ART_INSET * 2)),
			Icon = TAB_ART_FALLBACK,
			ImageTransparency = 0.08,
			ImageColor3 = PLACEHOLDER_TINT,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 14,
		})
		createInstance("UICorner", { Parent = tabArtImg, CornerRadius = UDim.new(0, math.max(4, ART_CORNER - 2)) })

  _G._nv_mountMusicImmersion(panel,artRing,tabArtImg,function(on)
   musicImmersive=on;paintCoverEmit(lastCoverColor)
  end,function(asset)return asset==TAB_ART_FALLBACK end)

		tabTitleLbl = createInstance("TextLabel", {
			Parent = mediaStack,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 198, 0, 68),
			Size = UDim2.new(1, -206, 0, 36),
			Font = Enum.Font.GothamBold,
			TextSize = 28,
			TextColor3 = C.TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = "Nothing playing",
			ZIndex = 13,
			TextScaled = false,
		})
		local titleSizeCon = createInstance("UITextSizeConstraint", { Parent = tabTitleLbl, MinTextSize = 16, MaxTextSize = 28 })

		tabArtistLbl = createInstance("TextLabel", {
			Parent = mediaStack,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 198, 0, 108),
			Size = UDim2.new(1, -206, 0, 26),
			Font = Enum.Font.GothamMedium,
			TextSize = 20,
			TextColor3 = C.SUB,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = "Use Music settings to add songs",
			ZIndex = 13,
			TextScaled = false,
		})
		local artistSizeCon = createInstance("UITextSizeConstraint", { Parent = tabArtistLbl, MinTextSize = 12, MaxTextSize = 20 })

		tabTimeL = createInstance("TextLabel", {
			Parent = mediaStack,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 164, 0, 120),
			Size = UDim2.new(0, TIME_W, 0, 16),
			Font = font,
			TextSize = 12,
			TextColor3 = C.DIM,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Text = "0:00",
			ZIndex = 13,
		})

		tabTimeR = createInstance("TextLabel", {
			Parent = mediaStack,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 120),
			Size = UDim2.new(0, TIME_W, 0, 16),
			Font = font,
			TextSize = 12,
			TextColor3 = C.DIM,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			Text = "0:00",
			ZIndex = 13,
		})

		local tabProgTrack = createInstance("Frame", {
			Parent = mediaStack,
			Name = "ProgTrack",
			BackgroundColor3 = C.ELEVATED,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 198 + TIME_W + PROG_GAP, 0, 145),
			Size = UDim2.new(0, 140, 0, 5),
			ZIndex = 13,
		})
		createInstance("UICorner", { Parent = tabProgTrack, CornerRadius = UDim.new(1, 0) })

		tabProgFill = createInstance("Frame", {
			Parent = tabProgTrack,
			Name = "Fill",
			BackgroundColor3 = C.SHINE,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(0, 0, 1, 0),
			ZIndex = 14,
		})
		createInstance("UICorner", { Parent = tabProgFill, CornerRadius = UDim.new(1, 0) })


		local function makeTabCtrl(iconId, sz, fn, opts)
			opts = type(opts) == "table" and opts or {}
			local b = createInstance("ImageButton", {
				Parent = left,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0, 0),
				Size = UDim2.new(0, sz, 0, sz),
				Icon = iconId,
				ImageColor3 = opts.color or C.TEXT,
				ImageTransparency = opts.transparency ~= nil and opts.transparency or 0.12,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 14,
			})
			b.MouseButton1Click:Connect(function()
				if type(fn) == "function" then task.spawn(fn) end
			end)
			if not opts.skipHover then
				local restT = opts.transparency ~= nil and opts.transparency or 0.12
				b.MouseEnter:Connect(function()
					tween(b, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 0})
				end)
				b.MouseLeave:Connect(function()
					tween(b, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = restT})
				end)
			end
			return b
		end


		local CTRL_ICO = Color3.fromRGB(255, 255, 255)
		local CTRL_HOVER = C.ACCENT

		local tabShuffleBtn = makeTabCtrl("", 26, function()
			mp3ShuffleOn = not mp3ShuffleOn
			saveMp3Playlists()
			if refreshShuffleBtns then refreshShuffleBtns() end
		end, { color = CTRL_ICO, transparency = 0.12, skipHover = true })
		tabShuffleBtn.Name = "ShuffleBtn"
		_G._nv_setIcon(tabShuffleBtn, "shuffle")
		local function paintShuffleBtn(btn)
			if not btn then return end
			local on = mp3ShuffleOn
			btn.ImageColor3 = on and C.ACCENT or CTRL_ICO
			btn.ImageTransparency = on and 0 or 0.12
		end
		tabShuffleBtn.MouseEnter:Connect(function()
			tween(tabShuffleBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
				ImageColor3 = CTRL_HOVER, ImageTransparency = 0,
			})
		end)
		tabShuffleBtn.MouseLeave:Connect(function()
			paintShuffleBtn(tabShuffleBtn)
		end)
		paintShuffleBtn(tabShuffleBtn)
		refreshShuffleBtns = function()
			paintShuffleBtn(tabShuffleBtn)
		end

		local tabPrevBtn = makeTabCtrl("previous", 30, function()
			if type(_G._nv_mp3Prev) == "function" then _G._nv_mp3Prev() end
		end)

		local playWrap = createInstance("Frame", {
			Parent = left,
			Name = "PlayWrap",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.new(0, 62, 0, 62),
			BackgroundColor3 = Color3.new(1,1,1),
			BackgroundTransparency = .88,
			BorderSizePixel = 0,
			ZIndex = 14,
		})
		createInstance("UICorner", { Parent = playWrap, CornerRadius = UDim.new(1, 0) })

		tabPlayBtn = createInstance("ImageButton", {
			Parent = playWrap,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 31, 0, 31),
			Icon = "play",
			ImageColor3 = C.TEXT,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 15,
		})
		tabPlayBtn.MouseButton1Click:Connect(function()
			if type(_G._nv_mp3Toggle) == "function" then _G._nv_mp3Toggle() end
		end)

		local tabNextBtn = makeTabCtrl("next", 30, function()
			if type(_G._nv_mp3Next) == "function" then _G._nv_mp3Next() end
		end)

		musicPlayerBtn = makeTabCtrl("", 26, function()
			if showMp3Player then showMp3Player() end
		end, { color = CTRL_ICO, transparency = 0.12, skipHover = true })
		musicPlayerBtn.Name = "SearchBtn"
		_G._nv_setIcon(musicPlayerBtn, "search")
		musicPlayerBtn.Visible = true
		musicPlayerBtn.ImageTransparency = 0.12
		musicPlayerBtn.ZIndex = 14
		musicPlayerBtn.MouseEnter:Connect(function()
			tween(musicPlayerBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
				ImageColor3 = CTRL_HOVER, ImageTransparency = 0,
			})
		end)
		musicPlayerBtn.MouseLeave:Connect(function()
			tween(musicPlayerBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
				ImageColor3 = CTRL_ICO, ImageTransparency = 0.12,
			})
		end)

  musicPlayerBtn.Visible=false
  local WHITE, INK = Color3.new(1, 1, 1), Color3.fromRGB(18, 18, 18)
  local fluent = _G._nv_fluentIcon or function() return "" end
  local SETTLE = TweenInfo.new(.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  local SLIDE = TweenInfo.new(.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  local vinylBuilt, volumeBuilt, upNextBuilt
  local ART, SLEEVE_X, SLEEVE_Y, DISC_OUT = 150, 16, 10, 56

  _G._nv_musicTrackArt = function(i)
   local track = mp3Tracks and mp3Tracks[i]
   return track and tabLoadLocalArt(track.name) or nil
  end
  local function splitName(name)
   name = tostring(name or ""):gsub("%.%w+$", "")
   local artist, title = name:match("^(.-)%s+%-%s+(.+)$")
   if artist and artist ~= "" then return title, artist end
   return name, ""
  end

  local function buildVolume()
   local holder = createInstance("Frame", { Parent = left, Name = "Volume", BackgroundTransparency = 1, ZIndex = 14, AnchorPoint = Vector2.new(1, .5), Size = UDim2.fromOffset(96, 24) })
   local icon = createInstance("ImageLabel", {
   	Parent = holder,
   	BackgroundTransparency = 1,
   	ImageColor3 = C.DIM,
   	AnchorPoint = Vector2.new(0, .5),
   	Position = UDim2.new(0, 0, .5, 0),
   	Size = UDim2.fromOffset(15, 15),
   	ZIndex = 15,
   })
   _G._nv_setIcon(icon, "speaker")
   local track = createInstance("Frame", {
   	Parent = holder,
   	Name = "Track",
   	AnchorPoint = Vector2.new(0, .5),
   	Position = UDim2.new(0, 24, .5, 0),
   	Size = UDim2.new(1, -24, 0, 4),
   	BackgroundColor3 = Color3.fromRGB(48, 48, 48),
   	BorderSizePixel = 0,
   	ZIndex = 15,
   })
   createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
   local fill = createInstance("Frame", { Parent = track, BackgroundColor3 = Color3.fromRGB(200, 200, 200), BorderSizePixel = 0, Size = UDim2.fromScale(.5, 1), ZIndex = 16 })
   createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
   local knob = createInstance("Frame", {
   	Parent = track,
   	AnchorPoint = Vector2.new(.5, .5),
   	Position = UDim2.fromScale(.5, .5),
   	Size = UDim2.fromOffset(10, 10),
   	BackgroundColor3 = WHITE,
   	BorderSizePixel = 0,
   	ZIndex = 17,
   	BackgroundTransparency = 1,
   })
   createInstance("UICorner", { Parent = knob, CornerRadius = UDim.new(1, 0) })
   local hit = createInstance("TextButton", {
   	Parent = holder,
   	Text = "",
   	BackgroundTransparency = 1,
   	AutoButtonColor = false,
   	Position = UDim2.fromOffset(20, -6),
   	Size = UDim2.new(1, -16, 1, 12),
   	ZIndex = 18,
   })
   local function show(rel)
    fill.Size = UDim2.fromScale(rel, 1) knob.Position = UDim2.fromScale(rel, .5)
    icon.ImageTransparency = rel <= 0 and .6 or 0
   end
   local function current() return (_cs and type(_cs._mp3Vol) == "number") and _cs._mp3Vol or (mp3Sound and mp3Sound.Volume) or .5 end
   local function apply(rel)
    rel = math.clamp(rel, 0, 1)
    if mp3Sound then mp3Sound.Volume = rel end
    if _cs then _cs._mp3Vol = rel end
    if _G._nv_mp3VolSlider then pcall(_G._nv_mp3VolSlider.setValue, math.floor(rel * 100 + .5)) end
    show(rel)
   end
   local dragging = false
   local function at(x) if track.AbsoluteSize.X > 0 then apply((x - track.AbsolutePosition.X) / track.AbsoluteSize.X) end end
   hit.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; at(input.Position.X) end
   end)
   userInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then at(input.Position.X) end
   end)
   userInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
   end)
   hit.MouseEnter:Connect(function() tween(knob, SETTLE, {BackgroundTransparency = 0}) end)
   hit.MouseLeave:Connect(function() if not dragging then tween(knob, SETTLE, {BackgroundTransparency = 1}) end end)
   show(current())
   tokenSec:GetPropertyChangedSignal("Visible"):Connect(function() if tokenSec.Visible then show(current()) end end)
   return holder
  end

  local function buildVinyl()
   local disc = createInstance("Frame", {
   	Parent = left,
   	Name = "Vinyl",
   	AnchorPoint = Vector2.new(.5, .5),
   	Size = UDim2.fromOffset(ART - 6, ART - 6),
   	Position = UDim2.fromOffset(SLEEVE_X + ART / 2, SLEEVE_Y + ART / 2),
   	BackgroundColor3 = Color3.fromRGB(22, 22, 25),
   	BorderSizePixel = 0,
   	ZIndex = 12,
   })
   createInstance("UICorner", { Parent = disc, CornerRadius = UDim.new(1, 0) })
   local rim = createInstance("UIStroke", { Parent = disc, Color = WHITE, Transparency = .9, Thickness = 1 })
   for k = 1, 7 do
    local ring = createInstance("Frame", { Parent = disc, Name = "Groove", AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5) })
    local scale = .92 - (k - 1) * .065
    ring.Size = UDim2.fromScale(scale, scale) ring.BackgroundTransparency = 1 ring.ZIndex = 12
    createInstance("UICorner", { Parent = ring, CornerRadius = UDim.new(1, 0) })
    local line = createInstance("UIStroke", { Parent = ring, Color = WHITE, Transparency = k % 2 == 0 and .95 or .92, Thickness = 1 })
   end
   local label = createInstance("ImageLabel", {
   	Parent = disc,
   	Name = "Label",
   	AnchorPoint = Vector2.new(.5, .5),
   	Position = UDim2.fromScale(.5, .5),
   	Size = UDim2.fromScale(.36, .36),
   	BackgroundColor3 = Color3.fromRGB(60, 60, 66),
   	BorderSizePixel = 0,
   	ScaleType = Enum.ScaleType.Crop,
   	ZIndex = 13,
   })
   createInstance("UICorner", { Parent = label, CornerRadius = UDim.new(1, 0) })
   local hole = createInstance("Frame", {
   	Parent = disc,
   	AnchorPoint = Vector2.new(.5, .5),
   	Position = UDim2.fromScale(.5, .5),
   	Size = UDim2.fromOffset(6, 6),
   	BackgroundColor3 = Color3.fromRGB(14, 14, 16),
   	BorderSizePixel = 0,
   	ZIndex = 14,
   })
   createInstance("UICorner", { Parent = hole, CornerRadius = UDim.new(1, 0) })
   local sheen = createInstance("Frame", {
   	Parent = left,
   	Name = "VinylSheen",
   	AnchorPoint = Vector2.new(.5, .5),
   	Size = disc.Size,
   	BackgroundColor3 = WHITE,
   	BackgroundTransparency = .5,
   	BorderSizePixel = 0,
   	ZIndex = 12,
   })
   createInstance("UICorner", { Parent = sheen, CornerRadius = UDim.new(1, 0) })
   local gloss = createInstance("UIGradient", {
   	Parent = sheen,
   	Rotation = 35,
   	Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.38, 1), NumberSequenceKeypoint.new(.5, .86),
    NumberSequenceKeypoint.new(.62, 1), NumberSequenceKeypoint.new(1, 1),
   }),
   })
   local function mirror()
    local img = tabArtImg.Image
    label.Image = (img ~= TAB_ART_FALLBACK) and img or ""
   end
   tabArtImg:GetPropertyChangedSignal("Image"):Connect(mirror) mirror()
   local out = false
   local function slide(show)
    if show == out then return end
    out = show
    local home = UDim2.fromOffset(SLEEVE_X + ART / 2 + (show and DISC_OUT or 0), SLEEVE_Y + ART / 2)
    tween(disc, SLIDE, {Position = home}) tween(sheen, SLIDE, {Position = home})
   end
   sheen.Position = disc.Position
   local spin, conn = 0, nil
   local function step(dt)
    if not disc.Parent then
     if conn then conn:Disconnect(); conn = nil end
     return
    end
    local show = (tonumber(mp3Index) or 0) > 0
    if show ~= out then slide(show) end
    if mp3Playing then
     spin = (spin + dt * 120) % 360
     disc.Rotation = spin
    end
   end
   local function arm(on)
    if on then
     if not conn then conn = runService.RenderStepped:Connect(step) end
     step(0)
    elseif conn then
     conn:Disconnect()
     conn = nil
    end
   end
   tokenSec:GetPropertyChangedSignal("Visible"):Connect(function() arm(tokenSec.Visible) end)
   arm(tokenSec.Visible)
   return disc
  end

  local function buildUpNext()
   local holder = createInstance("Frame", { Parent = left, Name = "UpNext", BackgroundTransparency = 1, ZIndex = 13, Position = UDim2.fromOffset(12, 176), Size = UDim2.new(1, -24, 0, 66) })
   local caption = createInstance("TextLabel", {
   	Parent = holder,
   	Name = "Caption",
   	BackgroundTransparency = 1,
   	Position = UDim2.fromOffset(4, 0),
   	Size = UDim2.new(1, -8, 0, 14),
   	Font = Enum.Font.GothamMedium,
   	TextSize = 11,
   	TextColor3 = C.DIM,
   	TextXAlignment = Enum.TextXAlignment.Left,
   	Text = "Up next",
   	ZIndex = 14,
   })
   local empty = createInstance("TextLabel", {
   	Parent = holder,
   	BackgroundTransparency = 1,
   	Position = UDim2.fromOffset(4, 20),
   	Size = UDim2.new(1, -8, 0, 40),
   	Font = Enum.Font.GothamMedium,
   	TextSize = 12,
   	TextColor3 = C.SUB,
   	TextWrapped = true,
   	TextXAlignment = Enum.TextXAlignment.Left,
   	TextYAlignment = Enum.TextYAlignment.Top,
   	ZIndex = 14,
   	Visible = false,
   	Text = "Nothing queued yet. Open your library to search SoundCloud or add files.",
   })
   local cards = {}
   for c = 1, 3 do
    local card = createInstance("TextButton", {
    	Parent = holder,
    	Name = "Card_" .. c,
    	Text = "",
    	AutoButtonColor = false,
    	BorderSizePixel = 0,
    	Position = UDim2.new((c - 1) / 3, c > 1 and 4 or 0, 0, 20),
    	Size = UDim2.new(1 / 3, -5, 0, 46),
    	BackgroundColor3 = WHITE,
    	BackgroundTransparency = .955,
    	ZIndex = 14,
    })
    createInstance("UICorner", { Parent = card, CornerRadius = UDim.new(0, 12) })
    local edge = createInstance("UIStroke", { Parent = card, Color = WHITE, Transparency = .93, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    local thumb = createInstance("Frame", {
    	Parent = card,
    	BackgroundColor3 = Color3.fromRGB(44, 44, 48),
    	BorderSizePixel = 0,
    	AnchorPoint = Vector2.new(0, .5),
    	Position = UDim2.new(0, 7, .5, 0),
    	Size = UDim2.fromOffset(32, 32),
    	ZIndex = 15,
    })
    createInstance("UICorner", { Parent = thumb, CornerRadius = UDim.new(0, 8) })
    local note = createInstance("ImageLabel", {
    	Parent = thumb,
    	BackgroundTransparency = 1,
    	ImageColor3 = WHITE,
    	ImageTransparency = .45,
    	AnchorPoint = Vector2.new(.5, .5),
    	Position = UDim2.fromScale(.5, .5),
    	Size = UDim2.fromOffset(15, 15),
    	ZIndex = 16,
    })
    _G._nv_setIcon(note, "note")
    local img = createInstance("ImageLabel", { Parent = thumb, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 17 })
    createInstance("UICorner", { Parent = img, CornerRadius = UDim.new(0, 8) })
    local title = createInstance("TextLabel", {
    	Parent = card,
    	BackgroundTransparency = 1,
    	Position = UDim2.fromOffset(47, 7),
    	Size = UDim2.new(1, -55, 0, 16),
    	Font = Enum.Font.GothamBold,
    	TextSize = 12,
    	TextColor3 = C.TEXT,
    	TextXAlignment = Enum.TextXAlignment.Left,
    	TextTruncate = Enum.TextTruncate.AtEnd,
    	ZIndex = 15,
    })
    local artist = createInstance("TextLabel", {
    	Parent = card,
    	BackgroundTransparency = 1,
    	Position = UDim2.fromOffset(47, 24),
    	Size = UDim2.new(1, -55, 0, 14),
    	Font = Enum.Font.GothamMedium,
    	TextSize = 11,
    	TextColor3 = C.DIM,
    	TextXAlignment = Enum.TextXAlignment.Left,
    	TextTruncate = Enum.TextTruncate.AtEnd,
    	ZIndex = 15,
    })
    local entry = {card = card, img = img, title = title, artist = artist}
    cards[c] = entry
    if _G._nv_pressable then _G._nv_pressable(card, .96) end
    card.MouseEnter:Connect(function() tween(card, SETTLE, {BackgroundTransparency = .92}) end)
    card.MouseLeave:Connect(function() tween(card, SETTLE, {BackgroundTransparency = .955}) end)
    card.Activated:Connect(function()
     if entry.index and type(_G._nv_mp3PlayAt) == "function" then task.spawn(_G._nv_mp3PlayAt, entry.index) end
    end)
   end
   local shownKey
   local function render()
    local tracks = mp3Tracks or {}
    local current = tonumber(mp3Index) or 0
    local key = #tracks .. ":" .. current .. ":" .. tostring(tracks[1] and tracks[1].name)
    if key == shownKey then return end
    local first = shownKey == nil
    shownKey = key
    caption.Text = mp3ShuffleOn and "From your library" or "Up next"
    empty.Visible = #tracks == 0
    for c, entry in cards do
     local idx = #tracks > 0 and ((math.max(current, 0) + c - 1) % #tracks) + 1 or nil
     local show = idx ~= nil and #tracks > (current > 0 and c or c - 1)
     entry.card.Visible = show
     entry.index = show and idx or nil
     if show then
      local t, a = splitName(tracks[idx].name)
      entry.title.Text = t entry.artist.Text = a ~= "" and a or "Your library"
      entry.img.Image = _G._nv_musicTrackArt(idx) or ""
      if not first and _G._nv_reveal then _G._nv_reveal(entry.card, (c - 1) * .05, 6) end
     end
    end
   end
   local conn
   conn = runService.Heartbeat:Connect(function()
    if not holder.Parent then conn:Disconnect(); return end
    if tokenSec.Visible then pcall(render) end
   end)
   return holder
  end

  local function layoutNowPlaying()
   if not vinylBuilt then vinylBuilt = buildVinyl() end
   if not volumeBuilt then volumeBuilt = buildVolume() end
   if not upNextBuilt then upNextBuilt = buildUpNext() end
   local function useIcon(button, name)
    if fluent(name) == "" or button:GetAttribute("_nvIcon") == name then return end
    local sheet
    local function apply() _G._nv_setIcon(button, name) if button.Image ~= "" then sheet = button.Image end end
    button:SetAttribute("_nvIcon", name) apply()
    button:GetPropertyChangedSignal("Image"):Connect(function() local cur = button.Image if button:GetAttribute("NvIcon") == name and (cur == sheet or (cur == "" and not sheet)) then return end apply() end)
   end
   if not tabPlayBtn:GetAttribute("_nvIcons") then
    tabPlayBtn:SetAttribute("_nvIcons", true)
    tabPlayBtn:GetPropertyChangedSignal("ImageColor3"):Connect(function() if tabPlayBtn.ImageColor3 ~= INK then tabPlayBtn.ImageColor3 = INK end end)
    local press = playWrap:FindFirstChildOfClass("UIScale") or createInstance("UIScale", { Parent = playWrap })
    tabPlayBtn.MouseButton1Down:Connect(function() tween(press, TweenInfo.new(.08), {Scale = .9}) end)
    tabPlayBtn.MouseButton1Up:Connect(function() tween(press, TweenInfo.new(.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}) end)
    tabPlayBtn.MouseLeave:Connect(function() tween(press, TweenInfo.new(.2), {Scale = 1}) end)
    for _, b in {tabPrevBtn, tabNextBtn, tabShuffleBtn} do if _G._nv_pressable then _G._nv_pressable(b, .86) end end
   end
   useIcon(tabPrevBtn, "previous") useIcon(tabNextBtn, "next") useIcon(tabShuffleBtn, "shuffle")
   tabPlayBtn.ImageColor3 = INK
   tokenSec.Position = UDim2.fromOffset(0, 78) tokenSec.Size = UDim2.new(1, 0, 1, -78)
   for _, name in {"TracksCard", "CoverWheel"} do local old = left:FindFirstChild(name) if old then old.Visible = false end end
   local eyebrow = mediaStack:FindFirstChild("Eyebrow") if eyebrow then eyebrow.Visible = false end
   local X = SLEEVE_X + ART + DISC_OUT + 22
   mediaStack.Size = UDim2.new(1, 0, 1, 0) mediaStack.ZIndex = 13
   artRing.Position = UDim2.fromOffset(SLEEVE_X, SLEEVE_Y) artRing.Size = UDim2.fromOffset(ART, ART) artRing.ZIndex = 16
   local ringCorner = artRing:FindFirstChildOfClass("UICorner") if ringCorner then ringCorner.CornerRadius = UDim.new(0, 12) end
   local artCorner = tabArtImg:FindFirstChildOfClass("UICorner") if artCorner then artCorner.CornerRadius = UDim.new(0, 11) end
   tabArtImg.ScaleType = Enum.ScaleType.Crop tabArtImg.ZIndex = 17
   artBloom.Visible = false
   tabTitleLbl.Position = UDim2.fromOffset(X, 14) tabTitleLbl.Size = UDim2.new(1, -(X + 16), 0, 28)
   tabTitleLbl.Font = Enum.Font.GothamBlack tabTitleLbl.TextWrapped = false
   tabTitleLbl.TextScaled = false tabTitleLbl.TextYAlignment = Enum.TextYAlignment.Center tabTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
   _G._nvFitText(tabTitleLbl, 24, 15)
   tabArtistLbl.Position = UDim2.fromOffset(X, 44) tabArtistLbl.Size = UDim2.new(1, -(X + 16), 0, 18) tabArtistLbl.TextSize = 13 tabArtistLbl.TextColor3 = C.SUB
   local fitA = tabArtistLbl:FindFirstChildOfClass("UITextSizeConstraint") if fitA then fitA.MaxTextSize = 13 fitA.MinTextSize = 11 end
   tabProgTrack.AnchorPoint = Vector2.zero tabProgTrack.Position = UDim2.fromOffset(X, 76) tabProgTrack.Size = UDim2.new(1, -(X + 16), 0, 4)
   tabProgTrack.BackgroundColor3 = Color3.fromRGB(48, 48, 48) tabProgTrack.BackgroundTransparency = 0
   tabProgFill.BackgroundColor3 = Color3.fromRGB(224, 224, 224) tabProgFill.BackgroundTransparency = 0
   tabTimeL.Position = UDim2.fromOffset(X, 85) tabTimeL.Size = UDim2.fromOffset(40, 14) tabTimeL.TextSize = 11 tabTimeL.TextXAlignment = Enum.TextXAlignment.Left
   tabTimeR.AnchorPoint = Vector2.new(1, 0) tabTimeR.Position = UDim2.new(1, -16, 0, 85) tabTimeR.Size = UDim2.fromOffset(40, 14) tabTimeR.TextSize = 11
   local cy = 128
   local function at(x) return UDim2.new(.5, x - 268, 0, cy) end
   tabShuffleBtn.AnchorPoint = Vector2.new(.5, .5) tabShuffleBtn.Position = at(X + 8) tabShuffleBtn.Size = UDim2.fromOffset(16, 16)
   tabPrevBtn.Position = at(X + 42) tabPrevBtn.Size = UDim2.fromOffset(22, 22) tabPrevBtn.ImageTransparency = 0
   playWrap.Position = at(X + 84) playWrap.Size = UDim2.fromOffset(42, 42)
   playWrap.BackgroundColor3 = C.TEXT playWrap.BackgroundTransparency = 0
   tabPlayBtn.Size = UDim2.fromOffset(19, 19)
   tabNextBtn.Position = at(X + 126) tabNextBtn.Size = UDim2.fromOffset(22, 22) tabNextBtn.ImageTransparency = 0
   volumeBuilt.Position = UDim2.new(1, -16, 0, cy)
  end

		layoutNowPlaying()
		left:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutNowPlaying)
		panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutNowPlaying)

		setTabArtForTrack(nil)

		syncMusicTabUI = function()
			local tracks = mp3Tracks or {}
			local idx = tonumber(mp3Index) or 0
			local cur = (idx > 0 and tracks[idx]) or nil
			if cur then
				local title = select(1, mp3SplitName(cur.name))
				if tabTitleLbl then tabTitleLbl.Text = title end
				if tabArtistLbl then tabArtistLbl.Text = mp3NowPlayingSubtitle(cur) end
				setTabArtForTrack(cur)
			else
				if tabTitleLbl then tabTitleLbl.Text = "Nothing playing" end
				if tabArtistLbl then tabArtistLbl.Text = "Use Music settings to add songs" end
				setTabArtForTrack(nil)
			end
			if refreshAllMp3Stars then refreshAllMp3Stars() end
			if tabPlayBtn then
				_G._nv_setIcon(tabPlayBtn, mp3Playing and "pause" or "play")
			end
			if tabTimeL and tabTimeR then
				local function fmtT(s)
					s = math.floor(s or 0)
					return string.format("%d:%02d", math.floor(s / 60), s % 60)
				end
				if mp3DurSec and mp3DurSec > 0 then
					tabTimeL.Text = fmtT(mp3PosSec)
					tabTimeR.Text = fmtT(mp3DurSec)
				else
					tabTimeL.Text = "0:00"
					tabTimeR.Text = "0:00"
				end
			end
			updateTabProgBar()
		end


		_G._nvRefreshMusicPlaceholder = function()
   if not (tabArtImg and tabArtImg.Parent) then return end
   local cur=tabArtImg.Image
   local placeholder=cur=="" or tabArtImg:GetAttribute("NvIcon")==TAB_ART_FALLBACK
   if placeholder then applyArtTo(tabArtImg,TAB_ART_FALLBACK,true)end
  end

	end

	buildTokenSec()

	mp3Tracks = {}
	mp3Index = 0
	setMp3PlayingFlag(false)
	mp3DurSec = 0
	mp3PosSec = 0
	_mp3LastTick = 0


	_nvL.aacBuild = function()
		local T = {
			sfCodes = {262120,262118,262119,262117,524277,524273,524269,524278,524270,524271,524272,524284,524285,524287,524286,524279,524280,524283,524281,262116,524282,262115,131055,131056,
				65525,131054,65522,65523,65524,65521,32758,32759,16377,16373,16375,16371,16374,16370,8183,8181,4089,4087,4086,2041,4084,2040,1017,1015,
				1013,504,503,250,248,246,121,58,56,26,11,4,0,10,12,27,57,59,120,122,247,249,502,505,
				1012,1014,1016,2037,2036,2038,2039,4085,4088,8180,8182,8184,16376,16372,65520,32756,65526,32757,262114,524249,524250,524251,524252,524253,
				524254,524248,524242,524243,524244,524245,524246,524274,524255,524263,524264,524265,524266,524267,524262,524256,524257,524258,524259,524260,524261,524247,524268,524276,
				524275},
			sfBits = {18,18,18,18,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,18,19,18,17,17,
				16,17,16,16,16,16,15,15,14,14,14,14,14,14,13,13,12,12,12,11,12,11,10,10,
				10,9,9,8,8,8,7,6,6,5,4,3,1,4,4,5,6,6,7,7,8,8,9,9,
				10,10,10,11,11,11,11,12,12,13,13,13,14,14,16,15,16,15,18,19,19,19,19,19,
				19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,19,
				19},
			codes1 = {2040,497,2045,1013,104,1008,2039,492,2037,1009,114,1012,116,17,118,491,108,1014,2044,481,2033,496,97,502,
				2034,490,2043,498,105,493,119,23,111,486,100,485,103,21,98,18,0,20,101,22,109,489,99,484,
				107,19,113,483,112,499,2046,487,2035,495,96,494,2032,482,2042,1011,106,488,117,16,115,500,110,1015,
				2038,480,2041,1010,102,501,2047,503,2036},
			bits1 = {11,9,11,10,7,10,11,9,11,10,7,10,7,5,7,9,7,10,11,9,11,9,7,9,
				11,9,11,9,7,9,7,5,7,9,7,9,7,5,7,5,1,5,7,5,7,9,7,9,
				7,5,7,9,7,9,11,9,11,9,7,9,11,9,11,10,7,9,7,5,7,9,7,10,
				11,9,11,10,7,9,11,9,11},
			codes2 = {499,111,509,235,35,234,503,232,506,242,45,112,32,6,43,110,40,233,505,102,248,231,27,241,
				500,107,501,236,42,108,44,10,39,103,26,245,36,8,31,9,0,7,29,11,48,239,28,100,
				30,12,41,243,47,240,508,113,498,244,33,230,247,104,504,238,34,101,49,2,38,237,37,106,
				507,114,510,105,46,246,511,109,502},
			bits2 = {9,7,9,8,6,8,9,8,9,8,6,7,6,5,6,7,6,8,9,7,8,8,6,8,
				9,7,9,8,6,7,6,5,6,7,6,8,6,5,6,5,3,5,6,5,6,8,6,7,
				6,5,6,8,6,8,9,7,9,8,6,8,8,7,9,8,6,7,6,4,6,8,6,7,
				9,7,9,7,6,8,9,7,9},
			codes3 = {0,9,239,11,25,240,491,486,1010,10,53,495,52,55,489,493,487,1011,494,1005,8186,492,498,2041,
				2040,1016,4088,8,56,1014,54,117,1009,1003,1004,4084,24,118,2036,57,116,1007,499,500,2038,488,1002,8188,
				242,497,4091,1013,2035,4092,238,1015,32766,496,2037,32765,8187,16378,65535,241,1008,16380,490,1006,16379,4086,4090,32764,
				2034,4085,65534,1012,2039,32763,4087,4089,32762},
			bits3 = {1,4,8,4,5,8,9,9,10,4,6,9,6,6,9,9,9,10,9,10,13,9,9,11,
				11,10,12,4,6,10,6,7,10,10,10,12,5,7,11,6,7,10,9,9,11,9,10,13,
				8,9,12,10,11,12,8,10,15,9,11,15,13,14,16,8,10,14,9,10,14,12,12,15,
				11,12,16,10,11,15,12,12,15},
			codes4 = {7,22,246,24,8,239,495,243,2040,25,23,237,21,1,226,240,112,1008,494,241,2042,238,228,1010,
				2038,1007,2045,5,20,242,9,4,229,244,232,1012,6,2,231,3,0,107,227,105,499,235,230,1014,
				110,106,500,1004,496,1017,245,236,2043,234,111,1015,2041,1011,4095,233,109,1016,108,104,501,1006,498,2036,
				2039,1009,4094,1005,497,2037,2046,1013,2044},
			bits4 = {4,5,8,5,4,8,9,8,11,5,5,8,5,4,8,8,7,10,9,8,11,8,8,10,
				11,10,11,4,5,8,4,4,8,8,8,10,4,4,8,4,4,7,8,7,9,8,8,10,
				7,7,9,10,9,10,8,8,11,8,7,10,11,10,12,8,7,10,7,7,9,10,9,11,
				11,10,12,10,9,11,11,10,11},
			codes5 = {8191,4087,2036,2024,1009,2030,2041,4088,8189,4093,2033,1000,488,240,492,1006,2034,4090,4084,1007,498,232,112,236,
				496,1002,2035,2027,491,234,26,8,25,238,495,2029,1008,242,115,11,0,10,113,243,2025,2031,494,239,
				24,9,27,235,489,2028,2038,1003,499,237,114,233,497,1005,2039,4086,2032,1001,493,241,490,1004,2040,4089,
				8188,4092,4085,2026,1011,1010,2037,4091,8190},
			bits5 = {13,12,11,11,10,11,11,12,13,12,11,10,9,8,9,10,11,12,12,10,9,8,7,8,
				9,10,11,11,9,8,5,4,5,8,9,11,10,8,7,4,1,4,7,8,11,11,9,8,
				5,4,5,8,9,11,11,10,9,8,7,8,9,10,11,12,11,10,9,8,9,10,11,12,
				13,12,12,11,10,10,11,12,13},
			codes6 = {2046,1021,497,491,500,490,496,1020,2045,1014,485,234,108,113,104,240,486,1015,499,239,50,39,40,38,
				49,235,503,488,111,46,8,4,6,41,107,494,495,114,45,2,0,3,47,115,506,487,110,43,
				7,1,5,44,109,492,505,238,48,36,42,37,51,236,498,1016,484,237,106,112,105,116,241,1018,
				2047,1017,502,493,504,489,501,1019,2044},
			bits6 = {11,10,9,9,9,9,9,10,11,10,9,8,7,7,7,8,9,10,9,8,6,6,6,6,
				6,8,9,9,7,6,4,4,4,6,7,9,9,7,6,4,4,4,6,7,9,9,7,6,
				4,4,4,6,7,9,9,8,6,6,6,6,6,8,9,10,9,8,7,7,7,7,8,10,
				11,10,9,9,9,9,9,10,11},
			codes7 = {0,5,55,116,242,491,1005,2039,4,12,53,113,236,238,494,501,54,52,114,234,241,489,499,1013,
				115,112,235,240,497,496,1004,1018,243,237,488,495,1007,1009,1017,2043,493,239,490,498,1011,1016,2041,2044,
				1006,492,500,1012,1015,2040,4093,4094,2038,1008,1010,1014,2042,2045,4092,4095},
			bits7 = {1,3,6,7,8,9,10,11,3,4,6,7,8,8,9,9,6,6,7,8,8,9,9,10,
				7,7,8,8,9,9,10,10,8,8,9,9,10,10,10,11,9,8,9,9,10,10,11,11,
				10,9,9,10,10,11,12,12,11,10,10,10,11,11,12,12},
			codes8 = {14,5,16,48,111,241,506,1022,3,0,4,18,44,106,117,248,15,2,6,20,46,105,114,245,
				47,17,19,42,50,108,236,250,113,43,45,49,109,112,242,505,239,104,51,107,110,238,249,1020,
				504,116,115,237,240,246,502,509,1021,243,244,247,503,507,508,1023},
			bits8 = {5,4,5,6,7,8,9,10,4,3,4,5,6,7,7,8,5,4,4,5,6,7,7,8,
				6,5,5,6,6,7,8,8,7,6,6,6,7,7,8,9,8,7,6,7,7,8,8,10,
				9,7,7,8,8,8,9,9,10,8,8,8,9,9,9,10},
			codes9 = {0,5,55,231,478,974,985,1992,1997,4040,4061,8164,8172,4,12,53,114,234,237,482,977,979,992,2008,
				4047,4053,54,52,113,232,236,481,975,989,987,2000,4039,4052,4068,230,112,233,477,483,978,988,1996,1994,
				2014,4056,4074,8155,479,235,476,486,981,990,1995,2013,2012,4045,4066,4071,8161,976,480,484,982,1989,2001,2011,
				4050,2016,4057,4075,8163,8169,1988,485,983,1990,1999,2010,4043,4058,4067,4073,8166,8179,8183,2003,984,993,2004,2009,
				4051,4062,8157,8153,8162,8170,8177,8182,2002,980,986,1991,2007,2018,4046,4059,8152,8174,16368,8180,16370,2017,991,1993,
				2006,4042,4048,4069,4070,8171,8175,16371,16372,16373,4064,1998,2005,4038,4049,4065,8160,8168,8176,16369,16376,16374,32764,4072,
				2015,4041,4055,4060,8156,8159,8173,8181,16377,16379,32765,32766,8167,4044,4054,4063,8158,8154,8165,8178,16378,16375,16380,16381,
				32767},
			bits9 = {1,3,6,8,9,10,10,11,11,12,12,13,13,3,4,6,7,8,8,9,10,10,10,11,
				12,12,6,6,7,8,8,9,10,10,10,11,12,12,12,8,7,8,9,9,10,10,11,11,
				11,12,12,13,9,8,9,9,10,10,11,11,11,12,12,12,13,10,9,9,10,11,11,11,
				12,11,12,12,13,13,11,9,10,11,11,11,12,12,12,12,13,13,13,11,10,10,11,11,
				12,12,13,13,13,13,13,13,11,10,10,11,11,11,12,12,13,13,14,13,14,11,10,11,
				11,12,12,12,12,13,13,14,14,14,12,11,11,12,12,12,13,13,13,14,14,14,15,12,
				11,12,12,12,13,13,13,13,14,14,15,15,13,12,12,12,13,13,13,13,14,14,14,14,
				15},
			codes10 = {34,8,29,38,95,211,463,976,983,1005,2032,2038,4093,7,0,1,9,32,84,96,213,220,468,973,
				990,2023,28,2,6,12,30,40,91,205,217,462,476,985,1009,37,11,10,13,36,87,97,204,221,
				460,478,979,999,93,33,31,35,39,89,100,216,223,466,482,989,1006,209,85,41,86,88,98,206,
				224,226,474,980,995,2027,457,94,90,92,99,202,218,455,458,480,987,1000,2028,483,210,203,208,215,
				219,454,469,472,970,986,2026,2033,481,212,207,214,222,225,464,470,977,981,1010,2030,2043,1001,461,456,
				459,465,471,479,975,992,1007,2022,2040,4090,1003,477,467,473,475,978,972,988,1002,2029,2035,2041,4089,2034,
				974,484,971,984,982,994,997,2024,2036,2037,2039,4091,2042,1004,991,993,996,998,1008,2025,2031,4088,4094,4092,
				4095},
			bits10 = {6,5,6,6,7,8,9,10,10,10,11,11,12,5,4,4,5,6,7,7,8,8,9,10,
				10,11,6,4,5,5,6,6,7,8,8,9,9,10,10,6,5,5,5,6,7,7,8,8,
				9,9,10,10,7,6,6,6,6,7,7,8,8,9,9,10,10,8,7,6,7,7,7,8,
				8,8,9,10,10,11,9,7,7,7,7,8,8,9,9,9,10,10,11,9,8,8,8,8,
				8,9,9,9,10,10,11,11,9,8,8,8,8,8,9,9,10,10,10,11,11,10,9,9,
				9,9,9,9,10,10,10,11,11,12,10,9,9,9,9,10,10,10,10,11,11,11,12,11,
				10,9,10,10,10,10,10,11,11,11,11,12,11,10,10,10,10,10,10,11,11,12,12,12,
				12},
			codes11 = {0,6,25,61,156,198,423,912,962,991,2022,2035,4091,2028,4090,4094,910,5,1,8,20,55,66,146,
				175,401,421,437,926,960,930,973,2006,174,23,7,9,24,57,64,142,163,184,409,428,449,945,918,
				958,970,157,60,21,22,26,59,68,145,165,190,406,430,441,929,913,933,981,148,154,54,56,58,
				65,140,155,176,195,414,427,444,927,911,937,975,147,191,62,63,67,69,158,167,185,404,418,442,
				451,934,935,955,980,159,416,143,141,144,152,166,182,196,415,431,447,921,959,948,969,999,168,438,
				171,164,170,178,194,197,408,420,440,908,932,964,966,989,1000,173,943,402,189,188,398,407,410,419,
				433,909,920,951,979,977,987,2013,180,990,425,411,412,417,426,429,435,907,946,952,974,993,992,2002,
				2021,183,2019,443,424,422,432,434,439,923,922,954,949,982,2007,996,2008,2026,186,2024,928,445,436,906,
				452,914,938,944,956,983,2004,2012,2011,2005,2032,193,2043,968,931,917,925,940,942,965,984,994,998,2020,
				2023,2016,2025,2039,400,2034,915,446,448,916,919,941,963,961,978,2010,2009,2015,2027,2036,2042,405,2040,957,
				924,939,936,947,953,976,995,997,2018,2014,2029,2033,2041,2044,403,4093,988,950,967,972,971,985,986,2003,
				2017,2030,2031,2037,2038,4092,4095,413,450,181,161,150,151,149,153,160,162,172,169,177,179,187,192,399,
				4},
			bits11 = {4,5,6,7,8,8,9,10,10,10,11,11,12,11,12,12,10,5,4,5,6,7,7,8,
				8,9,9,9,10,10,10,10,11,8,6,5,5,6,7,7,8,8,8,9,9,9,10,10,
				10,10,8,7,6,6,6,7,7,8,8,8,9,9,9,10,10,10,10,8,8,7,7,7,
				7,8,8,8,8,9,9,9,10,10,10,10,8,8,7,7,7,7,8,8,8,9,9,9,
				9,10,10,10,10,8,9,8,8,8,8,8,8,8,9,9,9,10,10,10,10,10,8,9,
				8,8,8,8,8,8,9,9,9,10,10,10,10,10,10,8,10,9,8,8,9,9,9,9,
				9,10,10,10,10,10,10,11,8,10,9,9,9,9,9,9,9,10,10,10,10,10,10,11,
				11,8,11,9,9,9,9,9,9,10,10,10,10,10,11,10,11,11,8,11,10,9,9,10,
				9,10,10,10,10,10,11,11,11,11,11,8,11,10,10,10,10,10,10,10,10,10,10,11,
				11,11,11,11,9,11,10,9,9,10,10,10,10,10,10,11,11,11,11,11,11,9,11,10,
				10,10,10,10,10,10,10,10,11,11,11,11,11,11,9,12,10,10,10,10,10,10,10,11,
				11,11,11,11,11,12,12,9,9,8,8,8,8,8,8,8,8,8,8,8,8,8,8,9,
				5},
			swb1024_96 = {0,4,8,12,16,20,24,28,32,36,40,44,48,52,56,64,72,80,88,96,108,120,132,144,
				156,172,188,212,240,276,320,384,448,512,576,640,704,768,832,896,960,1024},
			swb1024_64 = {0,4,8,12,16,20,24,28,32,36,40,44,48,52,56,64,72,80,88,100,112,124,140,156,
				172,192,216,240,268,304,344,384,424,464,504,544,584,624,664,704,744,784,824,864,904,944,984,1024},
			swb1024_48 = {0,4,8,12,16,20,24,28,32,36,40,48,56,64,72,80,88,96,108,120,132,144,160,176,
				196,216,240,264,292,320,352,384,416,448,480,512,544,576,608,640,672,704,736,768,800,832,864,896,
				928,1024},
			swb1024_32 = {0,4,8,12,16,20,24,28,32,36,40,48,56,64,72,80,88,96,108,120,132,144,160,176,
				196,216,240,264,292,320,352,384,416,448,480,512,544,576,608,640,672,704,736,768,800,832,864,896,
				928,960,992,1024},
			swb1024_24 = {0,4,8,12,16,20,24,28,32,36,40,44,52,60,68,76,84,92,100,108,116,124,136,148,
				160,172,188,204,220,240,260,284,308,336,364,396,432,468,508,552,600,652,704,768,832,896,960,1024},
			swb1024_16 = {0,8,16,24,32,40,48,56,64,72,80,88,100,112,124,136,148,160,172,184,196,212,228,244,
				260,280,300,320,344,368,396,424,456,492,532,572,616,664,716,772,832,896,960,1024},
			swb1024_8 = {0,12,24,36,48,60,72,84,96,108,120,132,144,156,172,188,204,220,236,252,268,288,308,328,
				348,372,396,420,448,476,508,544,580,620,664,712,764,820,880,944,1024},
			swb128_96 = {0,4,8,12,16,20,24,32,40,48,64,92,128},
			swb128_48 = {0,4,8,12,16,20,28,36,44,56,68,80,96,112,128},
			swb128_24 = {0,4,8,12,16,20,24,28,36,44,52,64,76,92,108,128},
			swb128_16 = {0,4,8,12,16,20,24,28,32,40,48,60,72,88,108,128},
			swb128_8 = {0,4,8,12,16,20,24,28,36,44,52,60,72,88,108,128},
			numSwb1024 = {41,41,47,49,49,51,47,47,43,43,43,40,40},
			numSwb128 = {12,12,12,14,14,14,15,15,15,15,15,15,15},
			tnsMax1024 = {31,31,34,40,42,51,46,46,42,42,42,39,39},
			tnsMax128 = {9,9,10,14,14,14,14,14,14,14,14,14,14},
			tns1_3 = {0.0,-0.43388373,0.64278758,0.34202015},
			tns0_3 = {0.0,-0.43388373,-0.7818315,-0.9749279,0.98480773,0.86602539,0.64278758,0.34202015},
			tns1_4 = {0.0,-0.2079117,-0.40673664,-0.58778524,0.67369562,0.52643216,0.36124167,0.18374951},
			tns0_4 = {0.0,-0.2079117,-0.40673664,-0.58778524,-0.74314481,-0.86602539,-0.95105654,-0.99452192,0.99573416,0.96182561,0.8951633,0.7980172,0.67369562,0.52643216,0.36124167,0.18374951},
		}
		local pi, cos, sin, sqrt, floor, abs = math.pi, math.cos, math.sin, math.sqrt, math.floor, math.abs
		local readu8 = buffer.readu8

		local P2 = table.create(34)
		for i = 0, 33 do P2[i + 1] = 2 ^ i end

		local function buildTree(codes, bits)
			local z, o, count = {0}, {0}, 1
			for sym = 1, #codes do
				local code, len, node = codes[sym], bits[sym], 1
				for i = len - 1, 0, -1 do
					local bit = (code // P2[i + 1]) % 2
					if i == 0 then
						if bit == 0 then z[node] = -sym else o[node] = -sym end
					else
						local child = bit == 0 and z[node] or o[node]
						if not child or child == 0 then
							count += 1
							z[count], o[count] = 0, 0
							if bit == 0 then z[node] = count else o[node] = count end
							child = count
						end
						node = child
					end
				end
			end
			return z, o
		end

		local sfZ, sfO = buildTree(T.sfCodes, T.sfBits)
		local cbZ, cbO, cbVals = {}, {}, {}
		local CB_DIM = {4, 4, 4, 4, 2, 2, 2, 2, 2, 2, 2}
		local CB_UNSIGNED = {false, false, true, true, false, false, true, true, true, true, true}
		local CB_MOD = {3, 3, 3, 3, 9, 9, 8, 8, 13, 13, 17}
		for cb = 1, 11 do
			cbZ[cb], cbO[cb] = buildTree(T["codes" .. cb], T["bits" .. cb])
			local dim, mod, off = CB_DIM[cb], CB_MOD[cb], CB_UNSIGNED[cb] and 0 or (CB_MOD[cb] - 1) // 2
			local vals, n = {}, #T["codes" .. cb]
			for idx = 0, n - 1 do
				if dim == 4 then
					vals[idx * 4 + 1] = idx // 27 - off
					vals[idx * 4 + 2] = (idx // 9) % 3 - off
					vals[idx * 4 + 3] = (idx // 3) % 3 - off
					vals[idx * 4 + 4] = idx % 3 - off
				else
					vals[idx * 2 + 1] = idx // mod - off
					vals[idx * 2 + 2] = idx % mod - off
				end
			end
			cbVals[cb] = vals
		end

		local POW43 = table.create(8192)
		for i = 0, 8191 do POW43[i + 1] = i ^ (4 / 3) end
		local GAIN = table.create(256)
		for i = 0, 255 do GAIN[i + 1] = 2 ^ (0.25 * (i - 100)) end

		local SWB_LONG = {T.swb1024_96, T.swb1024_96, T.swb1024_64, T.swb1024_48, T.swb1024_48, T.swb1024_32, T.swb1024_24, T.swb1024_24, T.swb1024_16, T.swb1024_16, T.swb1024_16, T.swb1024_8, T.swb1024_8}
		local SWB_SHORT = {T.swb128_96, T.swb128_96, T.swb128_96, T.swb128_48, T.swb128_48, T.swb128_48, T.swb128_24, T.swb128_24, T.swb128_16, T.swb128_16, T.swb128_16, T.swb128_8, T.swb128_8}
		local TNS_MAP = {T.tns0_3, T.tns0_4, T.tns1_3, T.tns1_4}
		local SAMPLE_RATES = {96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350}

		local function sineWindow(n)
			local w = table.create(n)
			for i = 0, n - 1 do w[i + 1] = sin(pi / n * (i + 0.5)) end
			return w
		end
		local function kbdWindow(n, alpha)
			local half = n // 2
			local function bessel(x)
				local sum, term, k = 1, 1, 1
				while k < 60 do
					term *= (x / (2 * k)) ^ 2
					sum += term
					if term < sum * 1e-15 then break end
					k += 1
				end
				return sum
			end
			local raw, total = table.create(half + 1), 0
			for i = 0, half do
				local t = (i - n / 4) / (n / 4)
				raw[i + 1] = bessel(pi * alpha * sqrt(math.max(0, 1 - t * t)))
				total += raw[i + 1]
			end
			local w, acc = table.create(n), 0
			for i = 0, half - 1 do
				acc += raw[i + 1]
				local v = sqrt(acc / total)
				w[i + 1] = v
				w[n - i] = v
			end
			return w
		end
		local LONG_WIN = {[0] = sineWindow(2048), [1] = kbdWindow(2048, 4)}
		local SHORT_WIN = {[0] = sineWindow(256), [1] = kbdWindow(256, 6)}

		local function makeFFT(n)
			local rev, bits = table.create(n), 0
			while P2[bits + 1] < n do bits += 1 end
			for i = 0, n - 1 do
				local r, x = 0, i
				for _ = 1, bits do r = r * 2 + x % 2; x //= 2 end
				rev[i + 1] = r + 1
			end
			local twr, twi = table.create(n // 2), table.create(n // 2)
			for k = 0, n // 2 - 1 do twr[k + 1] = cos(-2 * pi * k / n); twi[k + 1] = sin(-2 * pi * k / n) end
			return function(re, im)
				for i = 1, n do
					local j = rev[i]
					if j > i then re[i], re[j] = re[j], re[i]; im[i], im[j] = im[j], im[i] end
				end
				local size = 2
				while size <= n do
					local half, step = size // 2, n // size
					for start = 1, n, size do
						local t = 1
						for k = start, start + half - 1 do
							local wr, wi = twr[t], twi[t]
							local l = k + half
							local lr, li = re[l], im[l]
							local xr, xi = lr * wr - li * wi, lr * wi + li * wr
							local kr, ki = re[k], im[k]
							re[l], im[l] = kr - xr, ki - xi
							re[k], im[k] = kr + xr, ki + xi
							t += step
						end
					end
					size *= 2
				end
			end
		end

		local function makeIMDCT(N)
			local M, h = N // 2, N // 4
			local fft = makeFFT(h)
			local pr, pim, qr, qi = table.create(h), table.create(h), table.create(h), table.create(h)
			for k = 0, h - 1 do
				pr[k + 1], pim[k + 1] = cos(-pi * (k + 0.25) / M), sin(-pi * (k + 0.25) / M)
				qr[k + 1], qi[k + 1] = cos(-pi * k / M), sin(-pi * k / M)
			end
			local re, im, u = table.create(h, 0), table.create(h, 0), table.create(M, 0)
			local scale = 2 / N
			local half, threeHalf = M // 2, 3 * M // 2
			return function(X, base, out)
				for k = 0, h - 1 do
					local a, b = X[base + 2 * k + 1], X[base + M - 2 * k]
					local c, s = pr[k + 1], pim[k + 1]
					re[k + 1] = a * c - b * s
					im[k + 1] = a * s + b * c
				end
				fft(re, im)
				for j = 0, h - 1 do
					local c, s = qr[j + 1], qi[j + 1]
					local r, i = re[j + 1], im[j + 1]
					u[2 * j + 1] = (r * c - i * s) * scale
					u[M - 2 * j] = -(r * s + i * c) * scale
				end
				for n = 0, half - 1 do out[n + 1] = u[n + half + 1] end
				for n = half, threeHalf - 1 do out[n + 1] = -u[threeHalf - n] end
				for n = threeHalf, N - 1 do out[n + 1] = -u[n - threeHalf + 1] end
			end
		end
		local imdctLong, imdctShort = makeIMDCT(2048), makeIMDCT(256)

		local function u32(s, p) return string.unpack(">I4", s, p) end

		local function eachBox(s, from, to, fn)
			local p = from
			while p + 7 <= to do
				local size = u32(s, p)
				local kind = string.sub(s, p + 4, p + 7)
				local header = 8
				if size == 1 then
					size = u32(s, p + 8) * 4294967296 + u32(s, p + 12)
					header = 16
				elseif size == 0 then
					size = to - p + 1
				end
				if size < header then return end
				if fn(kind, p, p + size - 1, p + header) == false then return end
				p += size
			end
		end

		local function findBox(s, from, to, path, i)
			i = i or 1
			local found
			eachBox(s, from, to, function(kind, a, b, payload)
				if kind == path[i] then
					found = i == #path and {a, b, payload} or findBox(s, payload, b, path, i + 1)
					return found == nil
				end
				return true
			end)
			return found
		end

		local function parseInit(s)
			local cfg = {objectType = 2, srIndex = 4, channels = 2}
			local stsd = findBox(s, 1, #s, {"moov", "trak", "mdia", "minf", "stbl", "stsd"})
			if not stsd then return cfg end
			local entries = stsd[3] + 8
			local mp4a = findBox(s, entries, stsd[2], {"mp4a"})
			if not mp4a then return cfg end
			local esds = findBox(s, mp4a[1] + 36, mp4a[2], {"esds"})
			if not esds then return cfg end
			local p, e = esds[3] + 4, esds[2]
			local function descriptor()
				local tag = string.byte(s, p)
				p += 1
				local len = 0
				for _ = 1, 4 do
					local b = string.byte(s, p)
					p += 1
					len = len * 128 + b % 128
					if b < 128 then break end
				end
				return tag, len
			end
			while p <= e do
				local tag, len = descriptor()
				if tag == 3 then
					local flags = string.byte(s, p + 2)
					p += 3
					if flags >= 128 then p += 2 end
					if (flags // 64) % 2 == 1 then p += 1 + string.byte(s, p) end
					if (flags // 32) % 2 == 1 then p += 2 end
				elseif tag == 4 then
					p += 13
				elseif tag == 5 then
					local b0, b1 = string.byte(s, p, p + 1)
					local aot = b0 // 8
					local sri = (b0 % 8) * 2 + b1 // 128
					local ch = (b1 // 8) % 16
					if aot ~= 31 and sri ~= 15 then
						cfg.objectType, cfg.srIndex, cfg.channels = aot, sri, ch
					end
					break
				else
					p += len
				end
			end
			return cfg
		end

		local function segmentFrames(s)
			local frames = {}
			eachBox(s, 1, #s, function(kind, a, b, payload)
				if kind ~= "moof" then return true end
				local moofStart = a
				eachBox(s, payload, b, function(k2, a2, b2, p2)
					if k2 ~= "traf" then return true end
					local base, defaultSize = moofStart, 0
					local tfhd = findBox(s, p2, b2, {"tfhd"})
					if tfhd then
						local q = tfhd[3]
						local flags = u32(s, q) % 16777216
						q += 8
						if flags % 2 == 1 then base = u32(s, q) * 4294967296 + u32(s, q + 4) + 1; q += 8 end
						if (flags // 2) % 2 == 1 then q += 4 end
						if (flags // 8) % 2 == 1 then q += 4 end
						if (flags // 16) % 2 == 1 then defaultSize = u32(s, q) end
					end
					eachBox(s, p2, b2, function(k3, _, _, p3)
						if k3 ~= "trun" then return true end
						local flags = u32(s, p3) % 16777216
						local count = u32(s, p3 + 4)
						local q, offset = p3 + 8, 0
						if flags % 2 == 1 then
							offset = string.unpack(">i4", s, q)
							q += 4
						end
						if (flags // 4) % 2 == 1 then q += 4 end
						local pos = base + offset
						for _ = 1, count do
							local size = defaultSize
							if (flags // 256) % 2 == 1 then q += 4 end
							if (flags // 512) % 2 == 1 then size = u32(s, q); q += 4 end
							if (flags // 1024) % 2 == 1 then q += 4 end
							if (flags // 2048) % 2 == 1 then q += 4 end
							frames[#frames + 1] = {pos, size}
							pos += size
						end
						return true
					end)
					return true
				end)
				return true
			end)
			return frames
		end

		local function newDecoder(cfg)
			if cfg.objectType ~= 2 then return nil, "Unsupported AAC profile " .. tostring(cfg.objectType) end
			local sri = cfg.srIndex + 1
			local swbLong, swbShort = SWB_LONG[sri], SWB_SHORT[sri]
			local numSwbLong, numSwbShort = T.numSwb1024[sri], T.numSwb128[sri]
			local tnsLong, tnsShort = T.tnsMax1024[sri], T.tnsMax128[sri]
			if not swbLong then return nil, "Unsupported sample rate" end

			local buf, bitPos = nil, 0
			local function bits(n)
				if n == 0 then return 0 end
				local byte = bitPos // 8
				local off = bitPos % 8
				local word = readu8(buf, byte) * 16777216 + readu8(buf, byte + 1) * 65536 + readu8(buf, byte + 2) * 256 + readu8(buf, byte + 3)
				bitPos += n
				return (word // P2[33 - off - n]) % P2[n + 1]
			end
			local function bit()
				local v = (readu8(buf, bitPos // 8) // P2[8 - bitPos % 8]) % 2
				bitPos += 1
				return v
			end
			local function huff(z, o)
				local node = 1
				repeat
					local v = (readu8(buf, bitPos // 8) // P2[8 - bitPos % 8]) % 2
					bitPos += 1
					if v == 0 then node = z[node] else node = o[node] end
				until node < 0
				return -node - 1
			end

			local function newChannel()
				return {
					overlap = table.create(1024, 0), lastShape = 0, seq = 0, shape = 0,
					bandType = {}, sf = {}, q = table.create(1024, 0), coef = table.create(1024, 0),
					groups = {1}, numGroups = 1, numWindows = 1, maxSfb = 0, swb = swbLong, numSwb = numSwbLong,
					tnsN = {}, tnsLen = {}, tnsOrder = {}, tnsDir = {}, tnsCoef = {}, tnsOn = false,
					pulses = nil, z = table.create(2048, 0), tmp = table.create(2048, 0),
				}
			end
			local chans = {newChannel(), newChannel()}
			local rnd = 0x1f2e3d4c

			local function icsInfo(c)
				bits(1)
				c.seq = bits(2)
				c.shape = bits(1)
				local groups = c.groups
				table.clear(groups)
				groups[1] = 1
				if c.seq == 2 then
					c.maxSfb = bits(4)
					for _ = 1, 7 do
						if bit() == 1 then groups[#groups] += 1 else groups[#groups + 1] = 1 end
					end
					c.numWindows, c.swb, c.numSwb, c.tnsMax = 8, swbShort, numSwbShort, tnsShort
				else
					c.maxSfb = bits(6)
					if bit() == 1 then error("AAC prediction is not LC") end
					c.numWindows, c.swb, c.numSwb, c.tnsMax = 1, swbLong, numSwbLong, tnsLong
				end
				c.numGroups = #groups
			end
			local function copyInfo(from, to)
				to.seq, to.shape, to.maxSfb = from.seq, from.shape, from.maxSfb
				table.clear(to.groups)
				for i, g in from.groups do to.groups[i] = g end
				to.numGroups, to.numWindows, to.swb, to.numSwb, to.tnsMax = from.numGroups, from.numWindows, from.swb, from.numSwb, from.tnsMax
			end

			local function ics(c, common)
				local globalGain = bits(8)
				if not common then icsInfo(c) end
				local short = c.seq == 2
				local maxSfb, bandType, sf = c.maxSfb, c.bandType, c.sf
				local sectBits, esc = short and 3 or 5, short and 7 or 31
				for g = 0, c.numGroups - 1 do
					local k = 0
					while k < maxSfb do
						local cb = bits(4)
						local len, incr = 0, 0
						repeat
							incr = bits(sectBits)
							len += incr
						until incr ~= esc
						local stop = k + len
						if stop > maxSfb then error("bad section") end
						for sfb = k, stop - 1 do bandType[g * maxSfb + sfb + 1] = cb end
						k = stop
					end
				end
				local off0, off1, off2, firstNoise = globalGain, globalGain - 90, 0, true
				for g = 0, c.numGroups - 1 do
					for sfb = 0, maxSfb - 1 do
						local i = g * maxSfb + sfb + 1
						local cb = bandType[i]
						if cb == 0 then
							sf[i] = 0
						elseif cb == 14 or cb == 15 then
							off2 += huff(sfZ, sfO) - 60
							sf[i] = math.clamp(off2, -155, 100)
						elseif cb == 13 then
							if firstNoise then
								firstNoise = false
								off1 += bits(9) - 256
							else
								off1 += huff(sfZ, sfO) - 60
							end
							sf[i] = math.clamp(off1, -100, 155)
						else
							off0 += huff(sfZ, sfO) - 60
							if off0 < 0 or off0 > 255 then error("scalefactor out of range") end
							sf[i] = off0
						end
					end
				end
				c.pulses = nil
				if bit() == 1 then
					if short then error("pulse in short window") end
					local n = bits(2) + 1
					local pos = c.swb[bits(6) + 1]
					local list = {}
					for _ = 1, n do
						pos += bits(5)
						list[#list + 1] = {pos, bits(4)}
					end
					c.pulses = list
				end
				c.tnsOn = bit() == 1
				if c.tnsOn then
					for w = 1, c.numWindows do
						local nf = bits(short and 1 or 2)
						c.tnsN[w] = nf
						if nf > 0 then
							local res = bit()
							c.tnsLen[w], c.tnsOrder[w], c.tnsDir[w], c.tnsCoef[w] = c.tnsLen[w] or {}, c.tnsOrder[w] or {}, c.tnsDir[w] or {}, c.tnsCoef[w] or {}
							for f = 1, nf do
								c.tnsLen[w][f] = bits(short and 4 or 6)
								local order = bits(short and 3 or 5)
								c.tnsOrder[w][f] = order
								if order > 0 then
									c.tnsDir[w][f] = bit()
									local compress = bit()
									local len = res + 3 - compress
									local map = TNS_MAP[2 * compress + res + 1]
									local co = c.tnsCoef[w][f] or {}
									c.tnsCoef[w][f] = co
									for i = 1, order do co[i] = map[bits(len) + 1] end
								end
							end
						end
					end
				end
				if bit() == 1 then error("gain control is not LC") end
				local q, swb = c.q, c.swb
				table.clear(q)
				local win = 0
				for g = 0, c.numGroups - 1 do
					local glen = c.groups[g + 1]
					for sfb = 0, maxSfb - 1 do
						local cb = bandType[g * maxSfb + sfb + 1]
						if cb >= 1 and cb <= 11 then
							local z, o, vals = cbZ[cb], cbO[cb], cbVals[cb]
							local dim, unsigned = CB_DIM[cb], CB_UNSIGNED[cb]
							local lo, hi = swb[sfb + 1], swb[sfb + 2]
							for w = 0, glen - 1 do
								local base = (win + w) * 128
								local k = lo
								while k < hi do
									local idx = huff(z, o)
									if dim == 4 then
										local p = idx * 4
										for j = 1, 4 do
											local v = vals[p + j]
											if unsigned and v ~= 0 and bit() == 1 then v = -v end
											q[base + k + j] = v
										end
										k += 4
									else
										local y, x = vals[idx * 2 + 1], vals[idx * 2 + 2]
										if unsigned then
											if y ~= 0 and bit() == 1 then y = -y end
											if x ~= 0 and bit() == 1 then x = -x end
											if cb == 11 then
												for pass = 1, 2 do
													local v = pass == 1 and y or x
													if v == 16 or v == -16 then
														local n = 4
														while bit() == 1 do n += 1 end
														if n > 12 then error("bad escape") end
														local mag = P2[n + 1] + bits(n)
														if pass == 1 then y = v < 0 and -mag or mag else x = v < 0 and -mag or mag end
													end
												end
											end
										end
										q[base + k + 1], q[base + k + 2] = y, x
										k += 2
									end
								end
							end
						end
					end
					win += glen
				end
				if c.pulses then
					for _, pl in c.pulses do
						local i = pl[1] + 1
						local v = q[i] or 0
						q[i] = v > 0 and v + pl[2] or v - pl[2]
					end
				end
				local coef = c.coef
				win = 0
				for w = 0, c.numWindows - 1 do
					local base = w * 128
					for k = base + swb[maxSfb + 1] + 1, base + (c.numWindows == 8 and 128 or 1024) do coef[k] = 0 end
				end
				for g = 0, c.numGroups - 1 do
					local glen = c.groups[g + 1]
					for sfb = 0, maxSfb - 1 do
						local i = g * maxSfb + sfb + 1
						local cb, s = bandType[i], sf[i]
						local lo, hi = swb[sfb + 1], swb[sfb + 2]
						for w = 0, glen - 1 do
							local base = (win + w) * 128
							if cb == 0 or cb >= 14 then
								for k = base + lo + 1, base + hi do coef[k] = 0 end
							elseif cb == 13 then
								local energy = 0
								for k = base + lo + 1, base + hi do
									rnd = (rnd * 1664525 + 1013904223) % 4294967296
									local v = rnd >= 2147483648 and rnd - 4294967296 or rnd
									coef[k] = v
									energy += v * v
								end
								local scale = 2 ^ (0.25 * s) / sqrt(energy)
								for k = base + lo + 1, base + hi do coef[k] *= scale end
							else
								local gain = GAIN[s + 1]
								for k = base + lo + 1, base + hi do
									local v = q[k] or 0
									if v == 0 then
										coef[k] = 0
									elseif v > 0 then
										coef[k] = (v < 8192 and POW43[v + 1] or v ^ (4 / 3)) * gain
									else
										coef[k] = -(-v < 8192 and POW43[-v + 1] or (-v) ^ (4 / 3)) * gain
									end
								end
							end
						end
					end
					win += glen
				end
			end

			local function applyTns(c)
				local mmm = math.min(c.tnsMax, c.maxSfb)
				if mmm == 0 then return end
				local coef, swb, lpc = c.coef, c.swb, c.tmp
				for w = 1, c.numWindows do
					local bottom = c.numSwb
					for f = 1, c.tnsN[w] or 0 do
						local top = bottom
						bottom = math.max(0, top - c.tnsLen[w][f])
						local order = c.tnsOrder[w][f]
						if order > 0 then
							local rc = c.tnsCoef[w][f]
							for i = 0, order - 1 do
								local r = -rc[i + 1]
								lpc[i + 1] = r
								for j = 0, ((i + 1) // 2) - 1 do
									local fj, bj = lpc[j + 1], lpc[i - j]
									lpc[j + 1] = fj + r * bj
									lpc[i - j] = bj + r * fj
								end
							end
							local start = swb[math.min(bottom, mmm) + 1]
							local stop = swb[math.min(top, mmm) + 1]
							local size = stop - start
							if size > 0 then
								local inc = 1
								if c.tnsDir[w][f] == 1 then inc = -1; start = stop - 1 end
								start += (w - 1) * 128 + 1
								for m = 0, size - 1 do
									local acc = coef[start]
									for i = 1, math.min(m, order) do acc -= coef[start - i * inc] * lpc[i] end
									coef[start] = acc
									start += inc
								end
							end
						end
					end
				end
			end

			local function synth(c, out)
				local z, x, coef = c.z, c.tmp, c.coef
				local seq, prev, cur = c.seq, c.lastShape, c.shape
				if seq == 2 then
					for n = 1, 2048 do z[n] = 0 end
					for j = 0, 7 do
						imdctShort(coef, j * 128, x)
						local lw, rw = SHORT_WIN[j == 0 and prev or cur], SHORT_WIN[cur]
						local o = 448 + j * 128
						for n = 1, 128 do z[o + n] += x[n] * lw[n] end
						for n = 129, 256 do z[o + n] += x[n] * rw[n] end
					end
				else
					imdctLong(coef, 0, z)
					local lw, rw = LONG_WIN[prev], LONG_WIN[cur]
					if seq == 3 then
						local sw = SHORT_WIN[prev]
						for n = 1, 448 do z[n] = 0 end
						for n = 449, 576 do z[n] *= sw[n - 448] end
					else
						for n = 1, 1024 do z[n] *= lw[n] end
					end
					if seq == 1 then
						local sw = SHORT_WIN[cur]
						for n = 1473, 1600 do z[n] *= sw[n - 1472 + 128] end
						for n = 1601, 2048 do z[n] = 0 end
					else
						for n = 1025, 2048 do z[n] *= rw[n] end
					end
				end
				local ov = c.overlap
				for n = 1, 1024 do
					out[n] = z[n] + ov[n]
					ov[n] = z[n + 1024]
				end
				c.lastShape = cur
			end

			local dec = {channels = cfg.channels, sampleRate = SAMPLE_RATES[sri]}
			function dec.frame(b, offset, outL, outR)
				buf, bitPos = b, offset * 8
				local used = 0
				while true do
					local id = bits(3)
					if id == 7 then break end
					if id == 0 or id == 3 then
						bits(4)
						used += 1
						local c = chans[used] or chans[1]
						ics(c, false)
						if c.tnsOn then applyTns(c) end
						synth(c, used == 1 and outL or outR)
					elseif id == 1 then
						bits(4)
						local a, b2 = chans[1], chans[2]
						local common = bit() == 1
						local msPresent, ms = 0, nil
						if common then
							icsInfo(a)
							copyInfo(a, b2)
							msPresent = bits(2)
							if msPresent == 1 then
								ms = {}
								for i = 1, a.numGroups * a.maxSfb do ms[i] = bit() end
							end
						end
						ics(a, common)
						ics(b2, common)
						local maxSfb, swb = b2.maxSfb, b2.swb
						if common and msPresent > 0 then
							local win = 0
							for g = 0, a.numGroups - 1 do
								local glen = a.groups[g + 1]
								for sfb = 0, maxSfb - 1 do
									local i = g * maxSfb + sfb + 1
									if (msPresent == 2 or ms[i] == 1) and a.bandType[i] < 13 and b2.bandType[i] < 13 then
										for w = 0, glen - 1 do
											local base = (win + w) * 128
											for k = base + swb[sfb + 1] + 1, base + swb[sfb + 2] do
												local m, s = a.coef[k], b2.coef[k]
												a.coef[k], b2.coef[k] = m + s, m - s
											end
										end
									end
								end
								win += glen
							end
						end
						local win = 0
						for g = 0, b2.numGroups - 1 do
							local glen = b2.groups[g + 1]
							for sfb = 0, maxSfb - 1 do
								local i = g * maxSfb + sfb + 1
								local cb = b2.bandType[i]
								if cb == 14 or cb == 15 then
									local sign = cb == 15 and 1 or -1
									if msPresent == 1 then sign *= 1 - 2 * ms[i] elseif msPresent == 2 then sign = -sign end
									local scale = sign * 2 ^ (-0.25 * b2.sf[i])
									for w = 0, glen - 1 do
										local base = (win + w) * 128
										for k = base + swb[sfb + 1] + 1, base + swb[sfb + 2] do b2.coef[k] = a.coef[k] * scale end
									end
								end
							end
							win += glen
						end
						if a.tnsOn then applyTns(a) end
						if b2.tnsOn then applyTns(b2) end
						synth(a, outL)
						synth(b2, outR)
						used += 2
					elseif id == 4 then
						bits(4)
						local align = bit()
						local cnt = bits(8)
						if cnt == 255 then cnt += bits(8) end
						if align == 1 then bitPos = (bitPos + 7) // 8 * 8 end
						bitPos += cnt * 8
					elseif id == 6 then
						local cnt = bits(4)
						if cnt == 15 then cnt += bits(8) - 1 end
						bitPos += cnt * 8
					else
						error("unsupported AAC element " .. id)
					end
				end
				if used == 1 then
					for n = 1, 1024 do outR[n] = outL[n] end
				end
			end
			return dec
		end

		local function hlsToWav(initStr, segments, opts)
			opts = opts or {}
			local cfg = parseInit(initStr)
			local dec, err = newDecoder(cfg)
			if not dec then return nil, err end
			local plans, total = {}, 0
			for i, seg in segments do
				local okSeg, fr = pcall(segmentFrames, seg)
				plans[i] = okSeg and fr or {}
				total += #plans[i]
			end
			if total == 0 then return nil, "No audio frames in stream" end
			local ch = cfg.channels == 1 and 1 or 2
			local dataBytes = total * 1024 * ch * 2
			local out = buffer.create(44 + dataBytes)
			buffer.writestring(out, 0, "RIFF")
			buffer.writeu32(out, 4, 36 + dataBytes)
			buffer.writestring(out, 8, "WAVEfmt ")
			buffer.writeu32(out, 16, 16)
			buffer.writeu16(out, 20, 1)
			buffer.writeu16(out, 22, ch)
			buffer.writeu32(out, 24, dec.sampleRate)
			buffer.writeu32(out, 28, dec.sampleRate * ch * 2)
			buffer.writeu16(out, 32, ch * 2)
			buffer.writeu16(out, 34, 16)
			buffer.writestring(out, 36, "data")
			buffer.writeu32(out, 40, dataBytes)
			local L, R = table.create(1024, 0), table.create(1024, 0)
			local writei16 = buffer.writei16
			local w, done, budget, lastYield = 44, 0, opts.budget or 0.012, os.clock()
			for i, seg in segments do
				local b = buffer.create(#seg + 8)
				buffer.writestring(b, 0, seg)
				for _, fr in plans[i] do
					if not pcall(dec.frame, b, fr[1] - 1, L, R) then
						for n = 1, 1024 do L[n], R[n] = 0, 0 end
					end
					for n = 1, 1024 do
						local l = floor(L[n] + 0.5)
						if l > 32767 then l = 32767 elseif l < -32768 then l = -32768 end
						writei16(out, w, l)
						w += 2
						if ch == 2 then
							local r = floor(R[n] + 0.5)
							if r > 32767 then r = 32767 elseif r < -32768 then r = -32768 end
							writei16(out, w, r)
							w += 2
						end
					end
					done += 1
					if opts.onProgress and done % 64 == 0 then pcall(opts.onProgress, done / total) end
					if opts.yield and os.clock() - lastYield >= budget then
						opts.yield()
						lastYield = os.clock()
					end
				end
			end
			return buffer.tostring(out)
		end

		return {parseInit = parseInit, segmentFrames = segmentFrames, newDecoder = newDecoder, hlsToWav = hlsToWav}
	end

	_nvL.scAacToWav = function(playlistUrl, httpGet, progress)
		local function join(base, rel)
			if rel:find("^https?://") then return rel end
			if rel:sub(1, 1) == "/" then return (base:match("^(https?://[^/]+)") or "") .. rel end
			return (base:match("^(https?://.*/)") or "") .. rel
		end
		local playlist = httpGet(playlistUrl)
		if type(playlist) ~= "string" or not playlist:find("#EXTM3U", 1, true) then return nil, "SoundCloud playlist request failed" end
		if playlist:find("#EXT-X-STREAM-INF", 1, true) then
			for line in playlist:gmatch("[^\r\n]+") do
				if line:sub(1, 1) ~= "#" and line:match("%S") then
					playlistUrl = join(playlistUrl, line:match("^%s*(.-)%s*$"))
					playlist = httpGet(playlistUrl)
					break
				end
			end
			if type(playlist) ~= "string" then return nil, "SoundCloud playlist request failed" end
		end
		if playlist:find("#EXT-X-KEY", 1, true) then return nil, "This track is DRM-protected, so it can't be saved" end
		local initUrl = playlist:match('#EXT%-X%-MAP:[^\r\n]*URI="([^"]+)"')
		local urls = {}
		for line in playlist:gmatch("[^\r\n]+") do
			line = line:match("^%s*(.-)%s*$")
			if line ~= "" and line:sub(1, 1) ~= "#" then urls[#urls + 1] = join(playlistUrl, line) end
		end
		if not initUrl or #urls == 0 then return nil, "Unexpected SoundCloud stream format" end
		local init = httpGet(join(playlistUrl, initUrl))
		if type(init) ~= "string" or #init < 16 then return nil, "SoundCloud stream request failed" end
		local segs, nextIdx, active, failed, got = {}, 1, 0, false, 0
		while (nextIdx <= #urls or active > 0) and not failed do
			while active < 4 and nextIdx <= #urls do
				local i = nextIdx
				nextIdx += 1
				active += 1
				task.spawn(function()
					local body
					for _ = 1, 3 do
						body = httpGet(urls[i])
						if type(body) == "string" and #body > 0 then break end
						task.wait(0.4)
					end
					if type(body) == "string" and #body > 0 then segs[i] = body else failed = true end
					got += 1
					active -= 1
					if progress then pcall(progress, "Downloading", got / #urls) end
				end)
			end
			task.wait()
		end
		if failed then return nil, "A SoundCloud stream segment failed to download" end
		_nvL.aac = _nvL.aac or _nvL.aacBuild()
		return _nvL.aac.hlsToWav(init, segs, {
			yield = task.wait,
			onProgress = progress and function(f) progress("Converting", f) end,
		})
	end

	local setSrcTab

	local function buildMp3Sec()
        mp3Panel = createInstance('Frame', { Parent = panel, Name = 'MusicLibrary', BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1,1), Visible = false, ZIndex = 18 })

		mp3Sec = createInstance("Frame", {
			Parent = mp3Panel,
			Name = "Mp3Sec",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, 44),
			Size = UDim2.new(1, 0, 1, -104),
			Visible = true,
			ZIndex = 151,
		})

		pcall(function()
			if isfolder and not isfolder("Yunk") then
				if makefolder then makefolder("Yunk") end
			end
			if isfolder and not isfolder(MP3_FOLDER) then
				if makefolder then makefolder(MP3_FOLDER) end
			end
		end)

		mp3Sound = createInstance("Sound", { Name = "NovMp3", Volume = 0.5, Parent = game:GetService("SoundService") })

		local mp3Hs = game:GetService("HttpService")
		local mp3ListMode = "library"
		local mp3ScResults = {}
		local mp3ScSearching = false
		local mp3ScDownloading = false
		local mp3ScClientId, mp3ScClientAt = nil, 0
		local mp3SrcTab = "soundcloud"
		local _mp3PlaySource = "mp3"
		local mp3PlView = "list"
		local mp3OpenPlId = nil
		local buildTrackRows, showLibraryRows, showSearchRows
		local showPlaylistList, showPlaylistDetail, showPlaylistAdd

		local function mp3HttpGet(url)
			if type(url) ~= "string" or url == "" then return nil end
			local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request) or _request
			if type(req) == "function" then
				local ok, res = pcall(req, {
					Url = url,
					Method = "GET",
					Headers = {
						["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
						["Accept"] = "*/*",
						["Origin"] = "https://soundcloud.com",
						["Referer"] = "https://soundcloud.com/",
					},
				})
				if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
					local code = tonumber(res.StatusCode) or 0
					if res.Success == true or code == 0 or code < 400 then
						return res.Body
					end
				end
			end
			local ok, data = pcall(function() return game:HttpGet(url, true) end)
			if ok and type(data) == "string" and #data > 0 then return data end
			return nil
		end

		local function mp3SafeFileName(name)
			name = tostring(name or "track")
			name = name:gsub('[<>:"/\\|%?%*]', "")
			name = name:gsub("%s+", " ")
			name = name:match("^%s*(.-)%s*$") or name
			if #name > 80 then name = name:sub(1, 80) end
			if name == "" then name = "track" end
			return name
		end

		local function mp3FetchScClientId()
			if mp3ScClientId and (tick() - mp3ScClientAt) < 3600 then
				return mp3ScClientId
			end
			local html = mp3HttpGet("https://soundcloud.com")
			if type(html) ~= "string" then return nil end
			local scripts = {}
			for src in html:gmatch('src="(https://a%-v2%.sndcdn%.com/assets/[^"]+%.js)"') do
				scripts[#scripts + 1] = src
			end
			if #scripts == 0 then
				for src in html:gmatch("src='(https://a%-v2%.sndcdn%.com/assets/[^']+%.js)'") do
					scripts[#scripts + 1] = src
				end
			end
			table.sort(scripts, function(a, b)
				local as = (a:find("48%-", 1, true) or a:find("client", 1, true)) and 0 or 1
				local bs = (b:find("48%-", 1, true) or b:find("client", 1, true)) and 0 or 1
				return as < bs
			end)
			local maxCheck = math.min(#scripts, 12)
			for i = 1, maxCheck do
				local js = mp3HttpGet(scripts[i])
				if type(js) == "string" then
					local id = js:match('client_id%s*[:=]%s*"([%w%-_]+)"')
						or js:match("client_id%s*[:=]%s*'([%w%-_]+)'")
						or js:match(',client_id:"([%w%-_]+)"')
						or js:match('clientId%s*[:=]%s*"([%w%-_]+)"')
					if id and #id >= 16 then
						mp3ScClientId = id
						mp3ScClientAt = tick()
						return id
					end
				end
			end
			return mp3ScClientId
		end

		local function mp3ScSearchTracks(query)
			local ok, tracks, err = pcall(function()
			local cid = mp3FetchScClientId()
			if not cid then return nil, "Could not get SoundCloud client id" end
			local url = "https://api-v2.soundcloud.com/search/tracks?q="
				.. mp3Hs:UrlEncode(query)
				.. "&client_id=" .. tostring(cid)
				.. "&limit=20&offset=0&linked_partitioning=1&app_locale=en"
			local body = mp3HttpGet(url)
			if not body then
				mp3ScClientId = nil
				cid = mp3FetchScClientId()
				if not cid then return nil, "Could not get SoundCloud client id" end
				body = mp3HttpGet(url:gsub("client_id=[%w%-_]+", "client_id=" .. cid))
			end
			if not body then return nil, "Search request failed" end
			local ok, data = pcall(mp3Hs.JSONDecode, mp3Hs, body)
			if not ok or type(data) ~= "table" then return nil, "Bad search response" end
			local collection = data.collection
			if type(collection) ~= "table" then return nil, "No results" end
			local out = {}
			for _, tr in collection do
				local isProtected = false
				local trans = type(tr) == "table" and type(tr.media) == "table" and tr.media.transcodings
				if type(trans) == "table" and #trans > 0 then
					isProtected = true
					for _, t in trans do
						local proto = type(t) == "table" and type(t.format) == "table" and t.format.protocol
						if proto == "progressive" or proto == "hls" then isProtected = false break end
					end
				end
				local hide = isProtected and _nvL.scHideProtected ~= false
				if not hide and type(tr) == "table" and (tr.kind == "track" or (tr.id and tr.title)) then
					local user = tr.user or {}
					out[#out + 1] = {
						id = tr.id,
						title = tostring(tr.title or "Untitled"),
						artist = tostring(user.username or user.full_name or "SoundCloud"),
						permalink = tostring(tr.permalink_url or ""),
						duration = tonumber(tr.duration) or 0,
						streamable = tr.streamable ~= false,
						policy = tostring(tr.policy or ""),
						media = tr.media,
						artwork = tostring(tr.artwork_url or user.avatar_url or ""),
						protected = isProtected,
						raw = tr,
					}
				end
			end
			return out, nil
			end)
			if not ok then return nil, "SoundCloud search failed" end
			return tracks, err
		end

		local function mp3ScStreamFailReason(track)
			local raw = (track and track.raw) or {}
			local policy = tostring((track and track.policy) or raw.policy or "")
			if policy == "BLOCK" then
				return "SoundCloud blocked this track"
			end
			if policy == "SNIP" then
				return "SoundCloud only offers a preview for this track"
			end
			if track and track.streamable == false then
				return "This track is not streamable"
			end
			return "SoundCloud did not provide a playable stream"
		end

		local function mp3ScJoinUrl(base, rel)
			rel = tostring(rel or "")
			if rel:find("^https?://") then return rel end
			base = tostring(base or "")
			if rel:sub(1, 1) == "/" then
				local host = base:match("^(https?://[^/]+)")
				if host then return host .. rel end
			end
			local dir = base:match("^(https?://.+)/[^%s?]*")
			if dir then return dir .. "/" .. rel end
			return rel
		end

		local function mp3ScConcatHls(playlistUrl, playlistBody, depth, onPart)
			depth = tonumber(depth) or 0
			if depth > 2 then return nil end
			if type(playlistBody) ~= "string" or playlistBody == "" then
				playlistBody = mp3HttpGet(playlistUrl)
			end
			if type(playlistBody) ~= "string" or not playlistBody:find("#EXTM3U", 1, true) then
				return nil
			end
			local refs = {}
			for line in playlistBody:gmatch("[^\r\n]+") do
				line = line:match("^%s*(.-)%s*$") or line
				if line ~= "" and line:sub(1, 1) ~= "#" then
					refs[#refs + 1] = mp3ScJoinUrl(playlistUrl, line)
				end
			end
			if #refs == 0 then return nil end
			if refs[1]:find("%.m3u8") or refs[1]:find("playlist", 1, true) then
				return mp3ScConcatHls(refs[1], nil, depth + 1, onPart)
			end
			local chunks = {}
			local maxSeg = math.min(#refs, 180)
			for i = 1, maxSeg do
				local part = mp3HttpGet(refs[i])
				if type(part) == "string" and #part > 0 then
					chunks[#chunks + 1] = part
				end
				if onPart then pcall(onPart, i, maxSeg) end
			end
			if #chunks == 0 then return nil end
			local okJoin, joined = pcall(table.concat, chunks)
			if okJoin then return joined end
			return nil
		end

		local function mp3ScResolveTranscodingUrl(t, cid)
			if type(t) ~= "table" or type(t.url) ~= "string" or t.url == "" then return nil end
			local url = t.url
			if not url:find("client_id=", 1, true) then
				local sep = url:find("?", 1, true) and "&" or "?"
				url = url .. sep .. "client_id=" .. tostring(cid)
			end
			local infoBody = mp3HttpGet(url)
			if not infoBody then return nil end
			local ok, info = pcall(mp3Hs.JSONDecode, mp3Hs, infoBody)
			if ok and type(info) == "table" and type(info.url) == "string" then
				return info.url
			end
			return nil
		end

		local function mp3ScResolveStreamUrl(track)
			local ok, url, err, kind = pcall(function()
			local cid = mp3FetchScClientId()
			if not cid then return nil, "No client id" end
			local media = track and track.media
			local trans = media and media.transcodings
			if type(trans) ~= "table" then
				if track and track.id then
					local body = mp3HttpGet("https://api-v2.soundcloud.com/tracks/" .. tostring(track.id) .. "?client_id=" .. tostring(cid))
					if not body and type(track.permalink) == "string" and track.permalink ~= "" then
						body = mp3HttpGet("https://api-v2.soundcloud.com/resolve?url=" .. mp3Hs:UrlEncode(track.permalink) .. "&client_id=" .. tostring(cid))
					end
					if body then
						local ok, full = pcall(mp3Hs.JSONDecode, mp3Hs, body)
						if ok and type(full) == "table" then
							media = full.media
							trans = media and media.transcodings
							track.media = media
							if full.policy then track.policy = tostring(full.policy) end
							if full.streamable ~= nil then track.streamable = full.streamable ~= false end
							if type(full) == "table" then track.raw = full end
						end
					end
				end
			end
			local progressiveUrl, hlsMp3Url, aacUrl, aacRank, onlyProtected = nil, nil, nil, 0, false
			if type(trans) == "table" then
				onlyProtected = #trans > 0
				for _, t in trans do
					if type(t) == "table" and type(t.url) == "string" then
						local fmt = t.format or {}
						local proto = tostring(fmt.protocol or "")
						local mime = tostring(fmt.mime_type or ""):lower()
						local isMp3 = mime:find("audio/mpeg", 1, true) ~= nil and not mime:find("mpegurl", 1, true)
						if proto == "progressive" or proto == "hls" then onlyProtected = false end
						if proto == "progressive" and isMp3 then
							progressiveUrl = progressiveUrl or t.url
						elseif proto == "hls" and isMp3 then
							hlsMp3Url = hlsMp3Url or t.url
						elseif proto == "hls" and mime:find("mp4a", 1, true) then
							local rank = tostring(t.preset or ""):find("160", 1, true) and 2 or 1
							if rank > aacRank then aacUrl, aacRank = t.url, rank end
						end
					end
				end
			end
			for _, pick in {{progressiveUrl, "mp3"}, {hlsMp3Url, "hls-mp3"}, {aacUrl, "aac"}} do
				if pick[1] then
					local direct = mp3ScResolveTranscodingUrl({ url = pick[1] }, cid)
					if type(direct) == "string" and #direct > 0 then
						return direct, nil, pick[2]
					end
				end
			end
			if onlyProtected then
				return nil, "This track is DRM-protected, so it can't be saved"
			end
			return nil, mp3ScStreamFailReason(track)
			end)
			if not ok then return nil, "SoundCloud request failed" end
			return url, err, kind
		end


		local function mp3ExtFromPath(path)
			local lower = tostring(path or ""):lower()
			if lower:sub(-4) == ".mp3" then return ".mp3" end
			if lower:sub(-4) == ".ogg" then return ".ogg" end
			if lower:sub(-4) == ".wav" then return ".wav" end
			if lower:sub(-5) == ".wave" then return ".wav" end
			return nil
		end

		local function mp3ExtFromBody(data)
			if type(data) ~= "string" or #data < 12 then return nil end
			if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WAVE" then return ".wav" end
			if data:sub(1, 4) == "OggS" then return ".ogg" end
			if data:sub(1, 3) == "ID3" then return ".mp3" end
			local b1, b2 = string.byte(data, 1, 2)
			if b1 == 0xFF and b2 ~= nil and b2 >= 0xE0 then return ".mp3" end
			return nil
		end

		local function mp3IsPlayableBody(data)
			return mp3ExtFromBody(data) ~= nil
		end

		local function mp3ScTryOriginal(track)
			local ok, body, ext = pcall(function()
			local cid = mp3FetchScClientId()
			if not cid then return nil end
			local raw = (track and track.raw) or track or {}
			local id = track and track.id or raw.id
			if not id then return nil end
			local fmt = tostring(raw.original_format or "")
			local wantsOrig = raw.downloadable == true or raw.has_downloads_left == true
				or (fmt ~= "" and fmt ~= "mp3" and fmt ~= "mpeg")
			if not wantsOrig then return nil end
			local urls = {}
			if type(raw.download_url) == "string" and raw.download_url ~= "" then
				urls[#urls + 1] = raw.download_url
			end
			urls[#urls + 1] = "https://api-v2.soundcloud.com/tracks/" .. tostring(id) .. "/download"
			for _, u in urls do
				local url = u
				if not url:find("client_id=", 1, true) then
					local sep = url:find("?", 1, true) and "&" or "?"
					url = url .. sep .. "client_id=" .. tostring(cid)
				end
				local body = mp3HttpGet(url)
				if mp3IsPlayableBody(body) then
					return body, mp3ExtFromBody(body)
				end
			end
			return nil
			end)
			if not ok then return nil end
			return body, ext
		end

		local function scanTracks()
			mp3Tracks = {}
			pcall(function()
				if isfolder and isfolder(MP3_FOLDER) and listfiles then
					local files = listfiles(MP3_FOLDER)
					for _, path in files do
						local ext = mp3ExtFromPath(path)
						if ext then
							local name = path:match("([^/\\]+)$") or path
							name = name:gsub("%.[^%.]+$", "")
							mp3Tracks[#mp3Tracks + 1] = { name = name, path = path, ext = ext }
						end
					end
				end
			end)
		end


		local function canSaveNewLibraryTrack()
			return true
		end

		local function notifyMp3SongLimit()
			pcall(function()
				if setclipboard then setclipboard("https://novoline.pro/purchase") end
			end)
			if _nvL.notify then
				_nvL.notify("Yunk Plus", "Song limit reached (3). Get Yunk Plus for unlimited.", 4)
			end
		end


		local mp3PlayGen = 0
		local mp3SuppressEnded = false
		local mp3WasActivelyPlaying = false
		local mp3FinishArmed = false

		local function findTrackIdxByName(name)
			if type(name) ~= "string" or name == "" then return nil end
			for i, t in mp3Tracks do
				if t.name == name then return i end
			end
			return nil
		end

		local function getPlaybackQueue()
			local selected = selectedPlaylistList()
			local names = {}
			local seen = {}
			if #selected > 0 then
				for _, pl in selected do
					for _, s in pl.songs or {} do
						if type(s) == "string" and s ~= "" and not seen[s] then
							seen[s] = true
							names[#names + 1] = s
						end
					end
				end
			else
				for _, t in mp3Tracks do
					if t and type(t.name) == "string" then
						names[#names + 1] = t.name
					end
				end
			end
			local q = {}
			for _, name in names do
				local idx = findTrackIdxByName(name)
				if idx then q[#q + 1] = idx end
			end
			if #q == 0 and #selected == 0 then
				for i = 1, #mp3Tracks do
					q[#q + 1] = i
				end
			end
			return q
		end

		local function pickShuffledNext(fromIdx)
			local q = getPlaybackQueue()
			if #q == 0 then return nil end
			if #q == 1 then return q[1] end
			local histSet = {}
			local avoidN = math.min(3, #q - 1)
			for i = math.max(1, #mp3ShuffleHist - avoidN + 1), #mp3ShuffleHist do
				histSet[mp3ShuffleHist[i]] = true
			end
			local pool = {}
			for _, qi in q do
				if qi ~= fromIdx and not histSet[qi] then
					pool[#pool + 1] = qi
				end
			end
			if #pool == 0 then
				for _, qi in q do
					if qi ~= fromIdx then pool[#pool + 1] = qi end
				end
			end
			if #pool == 0 then return q[1] end
			return pool[math.random(1, #pool)]
		end

		local nextTrack, prevTrack

		local function playTrack(idx)
			if idx < 1 or idx > #mp3Tracks then return end
			_mp3PlaySource = "mp3"
			mp3WasActivelyPlaying = false
			mp3FinishArmed = false
			mp3Index = idx
			mp3PlayGen = mp3PlayGen + 1
			local myGen = mp3PlayGen
			mp3WasActivelyPlaying = false
			mp3FinishArmed = false
			setMp3PlayingFlag(false)
			mp3SuppressEnded = true
			pcall(function() mp3Sound:Stop() end)
			mp3SuppressEnded = false
			local track = mp3Tracks[idx]
			task.spawn(function()
			pcall(function()
				local function loadAsset(p)
					if type(p) ~= "string" or p == "" then return nil end
					local ok, asset = pcall(getcustomasset, p)
					if ok and type(asset) == "string" and asset ~= "" then return asset end
					return nil
				end
				local asset = loadAsset(track.path)
				if not asset then
					asset = loadAsset(MP3_FOLDER .. "/" .. track.name .. (track.ext or ".mp3"))
				end
				if not asset then return end
				if myGen ~= mp3PlayGen then return end

				if mp3Sound.SoundId == asset then
					mp3Sound.SoundId = ""
				end
				mp3Sound.SoundId = asset
				if not mp3Sound.IsLoaded then
					mp3Sound.Loaded:Wait()
				end
				if myGen ~= mp3PlayGen then return end
				if (mp3Sound.TimeLength or 0) <= 0 and track.ext == ".wav" then
					if mp3ArtistLbl then
						mp3ArtistLbl.Text = "WAV must be 16-bit PCM"
					end
					if _nvL.notify then
						_nvL.notify("Music Player", "Roblox only plays 16-bit PCM WAV, not 24-bit or float masters.", 4)
					end
					return
				end
				mp3Sound.TimePosition = 0
				mp3Sound:Play()
				mp3FinishArmed = true
				setMp3PlayingFlag(true)
			end)
			end)
			mp3DurSec = 0
			mp3PosSec = 0
			_mp3LastTick = tick()
			if mp3TitleLbl then mp3TitleLbl.Text = track.name end
			if mp3ArtistLbl then mp3ArtistLbl.Text = mp3NowPlayingSubtitle(track) end
			if mp3PlayBtn then
				_G._nv_setIcon(mp3PlayBtn, mp3Playing and "pause" or "play")
			end
			if mp3SeekSlider and mp3SeekSlider.setValue then
				mp3SeekSlider.setValue(0, true)
			elseif mp3ProgFill then
				mp3ProgFill.Size = UDim2.new(0, 0, 1, 0)
			end
			if mp3TimeL then mp3TimeL.Text = "0:00" end
			if mp3TimeR then mp3TimeR.Text = "0:00" end
			if mp3ScrollList then
				for _, row in mp3ScrollList:GetChildren() do
					if row:IsA("TextButton") then
						local rowIdx = row:GetAttribute("TrackIdx")
						if rowIdx then
							row.BackgroundTransparency = (rowIdx == idx) and 0.85 or 1
						end
					end
				end
			end
			musicIslandCover.Image = ""
			hideMusicCover()
			if syncMusicTabUI then syncMusicTabUI() end
		end

		local function onTrackFinished()
			if not mp3FinishArmed then return end
			if not mp3Playing or mp3Index < 1 or #mp3Tracks == 0 then return end
			mp3FinishArmed = false
			mp3WasActivelyPlaying = false
			nextTrack()
		end

		local function togglePause()
			if #mp3Tracks == 0 then
				if showMp3Player then showMp3Player() end
				return
			end
			if mp3Index == 0 then
				local t = mp3Tracks[1]
				setPlaybackPlaylist(t and playlistIdContainingTrack(t.name) or nil)
				playTrack(1)
				return
			end
			if mp3Playing then
				mp3WasActivelyPlaying = false
				mp3FinishArmed = false
				mp3Sound:Pause()
				setMp3PlayingFlag(false)
				if mp3PlayBtn then _G._nv_setIcon(mp3PlayBtn, "play") end
			else
				mp3Sound:Resume()
				mp3FinishArmed = true
				setMp3PlayingFlag(true)
				_mp3LastTick = tick()
				if mp3PlayBtn then _G._nv_setIcon(mp3PlayBtn, "pause") end
			end
			if syncMusicTabUI then syncMusicTabUI() end
		end

		nextTrack = function()
			if #mp3Tracks == 0 then return end
			local q = getPlaybackQueue()
			if mp3ShuffleOn then
				local ni = pickShuffledNext(mp3Index)
				if ni then
					if mp3Index > 0 then
						mp3ShuffleHist[#mp3ShuffleHist + 1] = mp3Index
						if #mp3ShuffleHist > 24 then table.remove(mp3ShuffleHist, 1) end
					end
					playTrack(ni)
				end
				return
			end
			if #q == 0 then return end
			local pos
			for i, qi in q do
				if qi == mp3Index then pos = i break end
			end
			local ni = pos and q[(pos % #q) + 1] or q[1]
			if ni then playTrack(ni) end
		end

		prevTrack = function()
			if #mp3Tracks == 0 then return end
			if mp3Sound.TimePosition > 3 then
				mp3Sound.TimePosition = 0
				mp3PosSec = 0
				_mp3LastTick = tick()
				if syncMusicTabUI then syncMusicTabUI() end
				return
			end
			if mp3ShuffleOn and #mp3ShuffleHist > 0 then
				local prev = table.remove(mp3ShuffleHist)
				if prev and mp3Tracks[prev] then
					playTrack(prev)
					return
				end
			end
			local q = getPlaybackQueue()
			if #q == 0 then return end
			local pos
			for i, qi in q do
				if qi == mp3Index then pos = i break end
			end
			local ni
			if pos then
				ni = q[pos == 1 and #q or (pos - 1)]
			else
				ni = q[#q]
			end
			if ni then playTrack(ni) end
		end

		local function spotifyOn()
			local am = _G._nv_appleMusic
			if am and am.on() then return am end
			local sp = _G._nv_spotify
			return sp and sp.on() and sp or nil
		end
		_G._nv_mp3PlayAt = function(i)
			local sp = spotifyOn()
			if sp then sp.leave() end
			playTrack(i)
		end
		_G._nv_mp3Toggle = function()
			local sp = spotifyOn()
			if sp then sp.toggle() else togglePause() end
		end
		_G._nv_mp3Next = function()
			local sp = spotifyOn()
			if sp then sp.next() else nextTrack() end
		end
		_G._nv_mp3Prev = function()
			local sp = spotifyOn()
			if sp then sp.prev() else prevTrack() end
		end
		_G._nv_mp3LocalPause = function()
			if mp3Playing then togglePause() end
		end


		local artEnsureBusy = {}
		local artEnsureCooldown = {} 
		local artEnsureQueue = {}
		local artEnsureActive = 0
		local ART_ENSURE_MAX = 1

		local function artLocalPaths(trackName)
			return {
				MP3_FOLDER .. "/" .. trackName .. ".art.jpg",
				MP3_FOLDER .. "/" .. trackName .. ".art.png",
				MP3_FOLDER .. "/" .. trackName .. ".png",
				MP3_FOLDER .. "/" .. trackName .. ".jpg",
				MP3_FOLDER .. "/" .. trackName .. ".jpeg",
			}
		end

		local function artTryLocal(trackName)
			if type(getcustomasset) ~= "function" or type(isfile) ~= "function" then return nil end
			for _, artPath in artLocalPaths(trackName) do
				if isfile(artPath) then
					local ok, out = pcall(getcustomasset, artPath)
					if ok and type(out) == "string" and out ~= "" then return out end
				end
			end
			return nil
		end

		local function artUpgradeUrl(url)
			url = tostring(url or "")
			if url == "" or url == "nil" then return {} end
			local variants = {
				url:gsub("%-large%.", "-t500x500.")
					:gsub("%-small%.", "-t500x500.")
					:gsub("%-tiny%.", "-t500x500.")
					:gsub("%-badge%.", "-t500x500.")
					:gsub("%-t50x50%.", "-t500x500.")
					:gsub("%-t67x67%.", "-t500x500.")
					:gsub("%-t120x120%.", "-t500x500.")
					:gsub("%-t200x200%.", "-t500x500.")
					:gsub("%-t300x300%.", "-t500x500."),
				url:gsub("%-large%.", "-t300x300."),
				url,
			}

			variants[#variants + 1] = url:gsub("100x100bb", "600x600bb"):gsub("100x100", "600x600")
			local seen, out = {}, {}
			for _, u in variants do
				if type(u) == "string" and u ~= "" and not seen[u] then
					seen[u] = true
					out[#out + 1] = u
				end
			end
			return out
		end

		local function artDownloadAndCache(trackName, urls)
			if type(writefile) ~= "function" then return nil end
			pcall(function()
				if isfolder and not isfolder(MP3_FOLDER) and makefolder then makefolder(MP3_FOLDER) end
			end)
			for _, url in urls do
				local artBody = mp3HttpGet(url)
				if type(artBody) ~= "string" or #artBody < 256 then
					artBody = mp3TabHttpGet(url)
				end
				local isPng = type(artBody) == "string" and artBody:sub(1, 8) == "\137PNG\r\n\26\n"
				local isJpg = type(artBody) == "string" and artBody:sub(1, 2) == "\255\216"

				if isPng or isJpg then
					local already = artTryLocal(trackName)
					if already then return already end
					local artPath = MP3_FOLDER .. "/" .. trackName .. (isPng and ".art.png" or ".art.jpg")
					if pcall(writefile, artPath, artBody) then
						task.wait(0.05)
						local asset = artTryLocal(trackName)
						if asset then return asset end
					end
				end
			end
			return nil
		end

		local function artResolveFromSoundCloud(trackName)
			local title, artist = mp3SplitName(trackName)
			local queries = { trackName, title }
			if artist and artist ~= "SoundCloud" and title then
				queries[#queries + 1] = title .. " " .. artist
			end
			for _, q in queries do
				local results = mp3ScSearchTracks(q)
				if type(results) == "table" and #results > 0 then
					local want = trackName:lower()
					local wantTitle = tostring(title or ""):lower()
					local pick = results[1]
					for _, r in results do
						local full = (tostring(r.artist or "") .. " - " .. tostring(r.title or "")):lower()
						local rTitle = tostring(r.title or ""):lower()
						if full == want or rTitle == want or rTitle == wantTitle then
							pick = r
							break
						end
					end
					local artUrl = tostring(pick and pick.artwork or "")

					if (artUrl == "" or artUrl == "nil") and pick and pick.id then
						local cid = mp3FetchScClientId()
						if cid then
							local body = mp3HttpGet("https://api-v2.soundcloud.com/tracks/" .. tostring(pick.id) .. "?client_id=" .. tostring(cid))
							if body then
								local ok, full = pcall(mp3Hs.JSONDecode, mp3Hs, body)
								if ok and type(full) == "table" then
									local user = full.user or {}
									artUrl = tostring(full.artwork_url or user.avatar_url or "")
								end
							end
						end
					end
					if artUrl ~= "" and artUrl ~= "nil" then
						local asset = artDownloadAndCache(trackName, artUpgradeUrl(artUrl))
						if asset then return asset end
					end
				end
			end
			return nil
		end

		local function artResolveFromITunes(trackName)
			local title, artist = mp3SplitName(trackName)
			local q = title
			if artist and artist ~= "SoundCloud" then q = title .. " " .. artist end
			local url = "https://itunes.apple.com/search?term="
				.. mp3Hs:UrlEncode(q)
				.. "&media=music&entity=song&limit=5"
			local body = mp3HttpGet(url)
			if type(body) ~= "string" then return nil end
			local ok, data = pcall(mp3Hs.JSONDecode, mp3Hs, body)
			if not ok or type(data) ~= "table" or type(data.results) ~= "table" then return nil end
			for _, r in data.results do
				local art = tostring(r.artworkUrl100 or r.artworkUrl60 or "")
				if art ~= "" then
					local asset = artDownloadAndCache(trackName, artUpgradeUrl(art))
					if asset then return asset end
				end
			end
			return nil
		end

		local artNoEmbed = {}
		local function artFromEmbedded(trackName)
			if artNoEmbed[trackName] then return nil end
			if type(readfile) ~= "function" or type(writefile) ~= "function" or type(isfile) ~= "function" then return nil end
			local path
			for _, t in mp3Tracks or {} do
				if t.name == trackName then
					path = t.path or (MP3_FOLDER .. "/" .. t.name .. (t.ext or ".mp3"))
					break
				end
			end
			path = path or (MP3_FOLDER .. "/" .. trackName .. ".mp3")
			local okHas, has = pcall(isfile, path)
			local okRead, data = false, nil
			if okHas and has then okRead, data = pcall(readfile, path) end
			artNoEmbed[trackName] = true
			if not okRead or type(data) ~= "string" or data:sub(1, 3) ~= "ID3" then return nil end
			local ver, flags = data:byte(4), data:byte(6) or 0
			if ver ~= 3 and ver ~= 4 then return nil end
			if ver == 3 and bit32.band(flags, 0x80) ~= 0 then return nil end
			local function safe(at)
				local a, b, c, d = data:byte(at, at + 3)
				return (a or 0) % 128 * 2097152 + (b or 0) % 128 * 16384 + (c or 0) % 128 * 128 + (d or 0) % 128
			end
			local function plain(at)
				local a, b, c, d = data:byte(at, at + 3)
				return (a or 0) * 16777216 + (b or 0) * 65536 + (c or 0) * 256 + (d or 0)
			end
			local stop = 10 + safe(7)
			local pos = 11
			if bit32.band(flags, 0x40) ~= 0 then
				pos = pos + (ver == 4 and safe(11) or plain(11) + 4)
			end
			local img
			while pos + 10 <= stop do
				local id = data:sub(pos, pos + 3)
				if not id:match("^[A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9]$") then break end
				local size = ver == 4 and safe(pos + 4) or plain(pos + 4)
				local fflags = data:byte(pos + 9) or 0
				local first, last = pos + 10, pos + 9 + size
				if id == "APIC" then
					if ver == 3 and bit32.band(fflags, 0xC0) ~= 0 then return nil end
					if ver == 4 and bit32.band(fflags, 0x0C) ~= 0 then return nil end
					if ver == 4 and bit32.band(fflags, 0x01) ~= 0 then first = first + 4 end
					local frame = data:sub(first, last)
					if ver == 4 and bit32.band(fflags, 0x02) ~= 0 then frame = frame:gsub("\255\0", "\255") end
					local enc = frame:byte(1)
					local mimeEnd = frame:find("\0", 2, true)
					if not mimeEnd then return nil end
					local at = mimeEnd + 2
					if enc == 1 or enc == 2 then
						local i = at
						while i < #frame and not (frame:byte(i) == 0 and frame:byte(i + 1) == 0) do i = i + 2 end
						at = i + 2
					else
						local z = frame:find("\0", at, true)
						at = z and z + 1 or #frame + 1
					end
					img = frame:sub(at)
					break
				end
				pos = last + 1
			end
			if not img or #img < 64 then return nil end
			local ext
			if img:sub(1, 4) == "\137PNG" then ext = ".art.png"
			elseif img:sub(1, 2) == "\255\216" then ext = ".art.jpg"
			else return nil end
			local already = artTryLocal(trackName)
			if already then artNoEmbed[trackName] = nil; return already end
			local artPath = MP3_FOLDER .. "/" .. trackName .. ext
			if not pcall(writefile, artPath, img) then return nil end
			artNoEmbed[trackName] = nil
			return artTryLocal(trackName)
		end

		local function artEnsurePump()
			while artEnsureActive < ART_ENSURE_MAX and #artEnsureQueue > 0 do
				local job = table.remove(artEnsureQueue, 1)
				if job then
					artEnsureActive = artEnsureActive + 1
					task.spawn(function()
						local asset = artTryLocal(job.name)
						if not asset then
							local okEmbed, embedded = pcall(artFromEmbedded, job.name)
							if okEmbed and embedded then asset = embedded end
						end
						if not asset then
							local okRun = pcall(function()
								asset = artResolveFromSoundCloud(job.name)
								if not asset then
									asset = artResolveFromITunes(job.name)
								end
							end)
							if not okRun or not asset then
								artEnsureCooldown[job.name] = tick() + 45
							end
						end
						artEnsureBusy[job.name] = nil
						artEnsureActive = math.max(0, artEnsureActive - 1)
						for _, cb in job.cbs do
							pcall(cb, asset)
						end
						artEnsurePump()
					end)
				end
			end
		end

		_G._nv_mp3EnsureArt = function(trackName, onDone)
			trackName = tostring(trackName or "")
			local function done(asset)
				if onDone then onDone(asset) end
			end
			if trackName == "" then done(nil) return end
			local existing = artTryLocal(trackName)
			if existing then done(existing) return end
			local cool = artEnsureCooldown[trackName]
			if cool and tick() < cool then done(nil) return end
			if artEnsureBusy[trackName] then

				for _, job in artEnsureQueue do
					if job.name == trackName then
						job.cbs[#job.cbs + 1] = done
						return
					end
				end

				task.spawn(function()
					local t0 = tick()
					while artEnsureBusy[trackName] and tick() - t0 < 20 do task.wait(0.2) end
					done(artTryLocal(trackName))
				end)
				return
			end
			artEnsureBusy[trackName] = true
			artEnsureQueue[#artEnsureQueue + 1] = { name = trackName, cbs = { done } }
			artEnsurePump()
		end

		local MP3_TAB_Y = 12
		local MP3_TAB_H = 36
		local MP3_SEARCH_Y = MP3_TAB_Y + MP3_TAB_H + 12
		local MP3_LIST_Y = MP3_SEARCH_Y + 40 + 12

		local tabBar = createInstance("Frame", {
			Parent = mp3Sec,
			Name = "SrcTabBar",
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 16, 0, MP3_TAB_Y),
			Size = UDim2.new(1, -32, 0, MP3_TAB_H),
			ZIndex = 16,
			ClipsDescendants = true,
		})
		createInstance("UICorner", { Parent = tabBar, CornerRadius = UDim.new(0, 10) })
		
		local tabStroke = createInstance("UIStroke", { Parent = tabBar, Color = C.DIV, Thickness = 1, Transparency = 1 })

		local tabPill = createInstance("Frame", {
			Parent = tabBar,
			BackgroundColor3 = C.DIV,
			BackgroundTransparency = .2,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 2, 0, 2),
			Size = UDim2.new(1, -4, 1, -4),
			ZIndex = 17,
		})
		createInstance("UICorner", { Parent = tabPill, CornerRadius = UDim.new(0, 10) })
		local tabPillStroke = createInstance("UIStroke", { Parent = tabPill, Color = C.DIV, Thickness = 1, Transparency = .85 })

		local mp3TabIconRefs = {}
		local mp3TabBtns = {}
		local MP3_TAB_LABEL_W = { SoundCloud = 86, Playlists = 66 }
		do
			local ICONS_MAP = {
				SoundCloud = "globe",
				Playlists = "note",
			}
			local function makeSrcTab(label)
				local btn = createInstance("TextButton", { Parent = tabBar, Name = label, BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, Text = "", AutoButtonColor = false, ZIndex = 18 })
				local row = createInstance("Frame", {
					Parent = btn,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(1, -4, 1, 0),
					ZIndex = 19,
					Active = false,
				})
				local rl = createInstance("UIListLayout", {
					Parent = row,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 4),
				})
				local img = createInstance("ImageLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 16, 0, 16),
					Icon = ICONS_MAP[label] or "",
					ImageColor3 = Color3.fromRGB(255, 255, 255),
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 20,
				})
				local lbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Size = UDim2.new(0, MP3_TAB_LABEL_W[label] or 72, 1, 0),
					Text = label,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextTransparency = 0,
					TextSize = 13,
					Font = Enum.Font.GothamBold,
					ClipsDescendants = true,
					ZIndex = 20,
				})
				mp3TabIconRefs[btn] = { icon = img, label = lbl, labelW = MP3_TAB_LABEL_W[label] or 54 }
				return btn
			end
			mp3TabBtns[1] = makeSrcTab("SoundCloud")
			mp3TabBtns[2] = makeSrcTab("Playlists")
			for i, btn in mp3TabBtns do
				btn.Position = UDim2.new((i - 1) * 0.5, 0, 0, 0)
				btn.Size = UDim2.new(0.5, 0, 1, 0)
			end
		end
		tabPill.Size = UDim2.new(0.5, -4, 1, -4)

		local searchCard = createInstance("CanvasGroup", {
			Parent = mp3Sec,
			Name = "ScSearchCard",
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 16, 0, MP3_SEARCH_Y),
			Size = UDim2.new(1, -32, 0, 40),
			GroupTransparency = 0,
			ZIndex = 15,
		})
		createInstance("UICorner", { Parent = searchCard, CornerRadius = UDim.new(0, 8) })
		
		local searchStroke = createInstance("UIStroke", { Parent = searchCard, Color = C.STROKE, Thickness = 1, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })

		local scSearchBox = createInstance("TextBox", {
			Parent = searchCard,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -54, 1, 0),
			Font = font,
			TextSize = 14,
			TextColor3 = C.TEXT,
			PlaceholderColor3 = C.SUB,
			PlaceholderText = "Search SoundCloud...",
			Text = "",
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.None,
			ZIndex = 16,
		})

		local scSearchBtn = createInstance("ImageButton", {
			Parent = searchCard,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0, 22, 0, 22),
			Image = "",
			ImageColor3 = C.TEXT,
			ImageTransparency = 0.15,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 16,
		})
		_G._nv_setIcon(scSearchBtn, "search")
		scSearchBtn.MouseEnter:Connect(function()
			tween(scSearchBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 0})
		end)
		scSearchBtn.MouseLeave:Connect(function()
			if not mp3ScSearching then
				tween(scSearchBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 0.15})
			end
		end)

		local plHeaderCard = createInstance("CanvasGroup", {
			Parent = mp3Sec,
			Name = "PlHeaderCard",
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 16, 0, MP3_SEARCH_Y),
			Size = UDim2.new(1, -32, 0, 40),
			GroupTransparency = 1,
			ZIndex = 15,
			Visible = false,
		})
		createInstance("UICorner", { Parent = plHeaderCard, CornerRadius = UDim.new(0, 8) })
		
		local plHeaderStroke = createInstance("UIStroke", { Parent = plHeaderCard, Color = C.STROKE, Thickness = 1, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })

		local plBackBtn = createInstance("TextButton", {
			Parent = plHeaderCard,
			Name = "PlBackBtn",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.new(0, 22, 0, 22),
			Visible = false,
			ZIndex = 16,
		})
		local plBackIcon = createInstance("ImageLabel", {
			Parent = plBackBtn,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 13, 0, 13),
			Icon = "dismiss",
			ImageColor3 = Color3.new(1, 1, 1),
			ImageTransparency = 0.45,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 17,
		})

		local plNameBox = createInstance("TextBox", {
			Parent = plHeaderCard,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -74, 1, 0),
			Font = font,
			TextSize = 12,
			TextColor3 = C.TEXT,
			PlaceholderColor3 = C.SUB,
			PlaceholderText = "Playlist name",
			Text = "",
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 16,
		})

		local plActionBtn = createInstance("TextButton", {
			Parent = plHeaderCard,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.new(0, 50, 0, 22),
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = C.DIM,
			Text = "Create",
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 16,
		})

		local function limitPlaylistBox()
			local t = tostring(plNameBox.Text or "")
			local clamped = t
			if utf8 and utf8.len then
				local len = utf8.len(t)
				if type(len) == "number" and len > MP3_PLAYLIST_NAME_MAX then
					local off = utf8.offset(t, MP3_PLAYLIST_NAME_MAX + 1)
					if type(off) == "number" and off > 1 then
						clamped = t:sub(1, off - 1)
					end
				elseif not len and #t > MP3_PLAYLIST_NAME_MAX then
					clamped = t:sub(1, MP3_PLAYLIST_NAME_MAX)
				end
			elseif #t > MP3_PLAYLIST_NAME_MAX then
				clamped = t:sub(1, MP3_PLAYLIST_NAME_MAX)
			end
			if clamped ~= t then plNameBox.Text = clamped end
		end
		plNameBox:GetPropertyChangedSignal("Text"):Connect(limitPlaylistBox)
		plNameBox.Focused:Connect(function()
			tween(plHeaderStroke, TweenInfo.new(0.15), {Color = C.TEXT, Transparency = .7})
		end)
		plNameBox.FocusLost:Connect(function()
			tween(plHeaderStroke, TweenInfo.new(0.2), {Color = C.TEXT, Transparency = .94})
		end)
		plActionBtn.MouseEnter:Connect(function()
			tween(plActionBtn, TweenInfo.new(0.15), {TextColor3 = C.TEXT})
		end)
		plActionBtn.MouseLeave:Connect(function()
			tween(plActionBtn, TweenInfo.new(0.15), {TextColor3 = C.DIM})
		end)
		plBackBtn.MouseEnter:Connect(function()
			tween(plBackIcon, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 0})
		end)
		plBackBtn.MouseLeave:Connect(function()
			tween(plBackIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {ImageTransparency = 0.45})
		end)

		scSearchBox.Focused:Connect(function()
			tween(searchStroke, TweenInfo.new(0.15), {Color = C.TEXT, Transparency = .7})
		end)

		local emptyLbl = createInstance("TextLabel", {
			Parent = mp3Sec,
			Name = "EmptyLbl",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, MP3_LIST_Y + 24),
			Size = UDim2.new(1, -32, 0, 40),
			Font = font,
			TextSize = 11,
			TextColor3 = C.DIM,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = true,
			Text = "Drop .mp3, .ogg, or .wav files into\n" .. MP3_FOLDER .. " folder",
			ZIndex = 12,
		})

		mp3ScrollList = createInstance("ScrollingFrame", {
			Parent = mp3Sec,
			Name = "TrackList",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 16, 0, MP3_LIST_Y),
			Size = UDim2.new(1, -32, 1, -(MP3_LIST_Y + 164)),
			ScrollBarThickness = 0,
			ScrollBarImageColor3 = C.DIM,
			ScrollBarImageTransparency = 0.5,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		})
		local endPadding = createInstance("UIPadding", { Parent = mp3ScrollList, PaddingBottom = UDim.new(0, 8) })
		mp3ScrollList.ZIndex = 12
		mp3ScrollList.ClipsDescendants = true
		local listLayout = createInstance("UIListLayout", { Parent = mp3ScrollList, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })

		local MP3_LIST_IN = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local MP3_LIST_OUT = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		local mp3ListAnimTok = 0
		local mp3NavTok = 0
		local mp3HdrSwapTok = 0
		local mp3BackAnimTok = 0

		local function mp3UiLive()
			return mp3Panel and mp3Panel.Parent and mp3Panel.Visible
		end

		local function mp3CollectFadeTargets(root)
			local targets = {}
			local function consider(obj)
				if obj:IsA("CanvasGroup") then
					targets[#targets + 1] = { obj = obj, prop = "GroupTransparency", rest = obj.GroupTransparency }
					return true
				end
				if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
					if obj.Text ~= "" or obj:IsA("TextBox") then
						targets[#targets + 1] = { obj = obj, prop = "TextTransparency", rest = obj:GetAttribute("MusicRestTextTransparency") or obj.TextTransparency }
					end
				end
				if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
					targets[#targets + 1] = { obj = obj, prop = "ImageTransparency", rest = obj.ImageTransparency }
				end
				return false
			end
			if consider(root) then return targets end
			local function walk(parent)
				for _, ch in parent:GetChildren() do
					if not consider(ch) then walk(ch) end
				end
			end
			walk(root)
			return targets
		end

        local function mp3FadeInList(tok)
            for _,row in mp3ScrollList:GetChildren() do
                if row:IsA('GuiObject')then
                    for _,t in mp3CollectFadeTargets(row) do
                        t.obj[t.prop]=t.rest
                    end
                end
            end
            emptyLbl.TextTransparency=0
        end
        local function mp3FadeOutListThen(thenFn)
            mp3NavTok+=1
            if thenFn then thenFn()end
        end

		local function mp3CollapseRow(row, thenFn)
			if not row or not row.Parent then
				if thenFn then thenFn() end
				return
			end
			row.Active = false
			row.ClipsDescendants = true
			local targets = mp3CollectFadeTargets(row)
			for _, t in targets do
				tween(t.obj, MP3_LIST_OUT, { [t.prop] = 1 })
			end
			tween(row, MP3_LIST_OUT, {
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
			})
			task.delay(0.22, function()
				if thenFn then thenFn() end
			end)
		end

        local function mp3CrossfadeHeaders(toPlaylists)
            mp3HdrSwapTok+=1
            searchCard.Visible=not toPlaylists;searchCard.GroupTransparency=0
            plHeaderCard.Visible=toPlaylists;plHeaderCard.GroupTransparency=0
            mp3ScrollList.CanvasPosition=Vector2.zero
        end

		local function clearScrollRows()
			mp3ListAnimTok = mp3ListAnimTok + 1
			mp3NavTok = mp3NavTok + 1
			for _, ch in mp3ScrollList:GetChildren() do
				if ch:IsA("GuiObject") then ch:Destroy() end
			end
			if emptyLbl then emptyLbl.TextTransparency = 0 end
		end

		local function mp3FinishList(skipFade)
			if skipFade or not mp3UiLive() then return end
			mp3FadeInList(mp3ListAnimTok)
		end

		local function playDownloadedByName(fileBase)
			scanTracks()
			for i, t in mp3Tracks do
				if t.name == fileBase then
					setPlaybackPlaylist(playlistIdContainingTrack(t.name))
					playTrack(i)
					return true
				end
			end
			return false
		end

		local function downloadScTrack(entry)
			if mp3ScDownloading then return end
			local pendingBase = mp3SafeFileName(entry and entry.title)
			if not canSaveNewLibraryTrack(pendingBase) then
				notifyMp3SongLimit()
				return
			end
			mp3ScDownloading = true
			local prog = _nvL.progressNotify and _nvL.progressNotify(tostring(entry and entry.title or "SoundCloud"), "Finding stream", {reserve = "Downloading 100%"})
			local function stop()
				mp3ScDownloading = false
				if prog then prog.finish(false) end
			end
			task.spawn(function()
				local ok, _err = pcall(function()
				if mp3ArtistLbl then mp3ArtistLbl.Text = "Downloading..." end
				local body, saveExt
				local origBody, origExt = mp3ScTryOriginal(entry)
				if origBody then
					body, saveExt = origBody, origExt
				else
					local streamUrl, err, kind = mp3ScResolveStreamUrl(entry)
					if not streamUrl then
						stop()
						if mp3ArtistLbl then mp3ArtistLbl.Text = err or "Download failed" end
						if _nvL.notify then _nvL.notify("Music Player", err or "Download failed", 4) end
						return
					end
					if prog then prog.set("Downloading") end
					if kind == "aac" then
						local lastPct, lastAll = -1, -1
						body, err = _nvL.scAacToWav(streamUrl, mp3HttpGet, function(stage, frac)
							local pct = math.floor(frac * 100)
							if pct ~= lastPct and mp3ArtistLbl then
								lastPct = pct
								mp3ArtistLbl.Text = stage .. " " .. pct .. "%"
							end
							local all = stage == "Converting" and 0.4 + frac * 0.6 or frac * 0.4
							local allPct = math.floor(all * 100)
							if prog and allPct ~= lastAll then
								lastAll = allPct
								prog.set(stage .. " " .. allPct .. "%", all)
							end
						end)
						if not body then
							stop()
							if mp3ArtistLbl then mp3ArtistLbl.Text = err or "Download failed" end
							if _nvL.notify then _nvL.notify("Music Player", err or "Download failed", 4) end
							return
						end
						saveExt = ".wav"
					else
						body = mp3HttpGet(streamUrl)
						if type(body) == "string" and body:find("#EXTM3U", 1, true) then
							body = mp3ScConcatHls(streamUrl, body, nil, prog and function(got, total)
								prog.set("Downloading " .. math.floor(got / total * 100) .. "%", got / total)
							end)
						end
					end
				end
				if type(body) ~= "string" or #body < 64 then
					stop()
					if _nvL.notify then _nvL.notify("Music Player", "Empty audio response", 4) end
					return
				end
				saveExt = saveExt or mp3ExtFromBody(body)
				if not saveExt then
					stop()
					if _nvL.notify then _nvL.notify("Music Player", "Not a playable audio file", 4) end
					return
				end
				pcall(function()
					if isfolder and not isfolder("Yunk") and makefolder then makefolder("Yunk") end
					if isfolder and not isfolder(MP3_FOLDER) and makefolder then makefolder(MP3_FOLDER) end
				end)
				if type(writefile) ~= "function" then
					stop()
					if _nvL.notify then _nvL.notify("Music Player", "writefile unavailable", 4) end
					return
				end
				local base = mp3SafeFileName(entry.title)
				if not canSaveNewLibraryTrack(base) then
					stop()
					notifyMp3SongLimit()
					return
				end
				if prog then prog.set("Saving", 1) end
				local path = MP3_FOLDER .. "/" .. base .. saveExt
				local okWrite = pcall(writefile, path, body)
				mp3ScDownloading = false
				if not okWrite then
					if prog then prog.finish(false) end
					if _nvL.notify then _nvL.notify("Music Player", "Failed to save file", 4) end
					return
				end
				if prog then prog.finish(true, "Saved to library") end

				local artUrl = tostring(entry.artwork or "")
				if artUrl ~= "" and artUrl ~= "nil" then
					task.spawn(function()
						local urls = {
							artUrl:gsub("%-large%.", "-t500x500."):gsub("%-small%.", "-t500x500."):gsub("%-t50x50%.", "-t500x500."),
							artUrl,
						}
						for _, u in urls do
							local artBody = mp3HttpGet(u)
							if type(artBody) ~= "string" or #artBody < 256 then
								artBody = mp3TabHttpGet(u)
							end
							local isPng = type(artBody) == "string" and artBody:sub(1, 8) == "\137PNG\r\n\26\n"
							local isJpg = type(artBody) == "string" and artBody:sub(1, 2) == "\255\216"
							if (isPng or isJpg) and type(writefile) == "function" then
								local ext = isPng and ".art.png" or ".art.jpg"
								pcall(writefile, MP3_FOLDER .. "/" .. base .. ext, artBody)
								if syncMusicTabUI then syncMusicTabUI() end
								return
							end
						end

						if type(_G._nv_mp3EnsureArt) == "function" then
							_G._nv_mp3EnsureArt(base, function()
								if syncMusicTabUI then syncMusicTabUI() end
							end)
						end
					end)
				elseif type(_G._nv_mp3EnsureArt) == "function" then
					_G._nv_mp3EnsureArt(base, function()
						if syncMusicTabUI then syncMusicTabUI() end
					end)
				end
				if not prog then
					if _nvL.notify then _nvL.notify("Music Player", "Saved " .. base .. saveExt, 3) end
				end
				mp3ListMode = "library"
				scSearchBox.Text = ""
				if buildTrackRows then buildTrackRows() end
				playDownloadedByName(base)
				end)
				mp3ScDownloading = false
				if not ok then
					if prog then prog.finish(false) end
					if mp3ArtistLbl then mp3ArtistLbl.Text = "Download failed" end
					if _nvL.notify then _nvL.notify("Music Player", "SoundCloud download failed", 4) end
				end
			end)
		end

		showSearchRows = function(skipFade)
			clearScrollRows()
			mp3ListMode = "search"
			emptyLbl.Visible = (#mp3ScResults == 0)
			if #mp3ScResults == 0 then
				emptyLbl.Text = mp3ScSearching and "Searching SoundCloud..." or "No SoundCloud results"
				mp3ScrollList.Visible = false
				mp3ScrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
				mp3FinishList(skipFade)
				return
			end
			emptyLbl.Visible = false
			mp3ScrollList.Visible = true
			for i, entry in mp3ScResults do
				local row = createInstance("TextButton", {
					Parent = mp3ScrollList,
					Name = "Sc_" .. i,
					BackgroundColor3 = C.CARD,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 42),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 13,
					LayoutOrder = i,
				})
				createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 6) })

				local titleLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 4),
					Size = UDim2.new(1, -48, 0, 18),
					Font = font,
					TextSize = 12,
					TextColor3 = C.TEXT,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = entry.title,
					ZIndex = 14,
				})

				local artistLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 22),
					Size = UDim2.new(1, -48, 0, 14),
					Font = font,
					TextSize = 10,
					TextColor3 = C.DIM,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = entry.artist,
					ZIndex = 14,
				})

				local playIcon = createInstance("ImageLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.new(0, 22, 0, 22),
					Icon = "play",
					ImageColor3 = C.TEXT,
					ImageTransparency = 0.15,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 14,
				})

				row.MouseEnter:Connect(function()
					tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.88})
				end)
				row.MouseLeave:Connect(function()
					tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 1})
				end)
				row.MouseButton1Click:Connect(function()
					pcall(downloadScTrack, entry)
				end)
			end
			mp3ScrollList.CanvasSize = UDim2.fromOffset(0, 0)
			mp3FinishList(skipFade)
		end

		showLibraryRows = function(skipFade)
			clearScrollRows()
			mp3ListMode = "library"
			scanTracks()
			local display = {}
			for i, track in mp3Tracks do
				display[#display + 1] = { track = track, idx = i }
			end
			emptyLbl.Text = "Drop .mp3, .ogg, or .wav files into\n" .. MP3_FOLDER .. " folder\nor search SoundCloud above"
			emptyLbl.Visible = (#display == 0)
			mp3ScrollList.Visible = (#display > 0)
			for rowOrder, entry in display do
				local track = entry.track
				local i = entry.idx
				local row = createInstance("TextButton", {
					Parent = mp3ScrollList,
					Name = "Track_" .. i,
					BackgroundColor3 = C.CARD,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 44),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 13,
					LayoutOrder = rowOrder,
				})
				row:SetAttribute("TrackIdx", i)
				createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 6) })

				local numLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 0),
					Size = UDim2.new(0, 20, 1, 0),
					Font = font,
					TextSize = 11,
					TextColor3 = C.DIM,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = tostring(i),
					ZIndex = 14,
				})

				local nameLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 32, 0, 0),
					Size = UDim2.new(1, -48, 1, 0),
					Font = font,
					TextSize = 14,
					TextColor3 = C.TEXT,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = track.name,
					ZIndex = 14,
				})
				row:SetAttribute("TrackName", track.name)

				if i == mp3Index then
					row.BackgroundTransparency = 0.85
				end

				local rowDeleted = false
				local holder

				local function deleteTrackFile()
					local paths = {}
					if type(track.path) == "string" and track.path ~= "" then
						paths[#paths + 1] = track.path
					end
					local clean = MP3_FOLDER .. "/" .. tostring(track.name) .. (track.ext or ".mp3")
					paths[#paths + 1] = clean
					for _, p in paths do
						pcall(function()
							if delfile and isfile and isfile(p) then
								delfile(p)
							elseif delfile then
								delfile(p)
							end
						end)
					end
				end

				row.MouseEnter:Connect(function()
					if rowDeleted or holder.engaged() then return end
					if i ~= mp3Index then
						tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.9})
					end
				end)
				row.MouseLeave:Connect(function()
					if rowDeleted then return end
					if i ~= mp3Index then
						tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 1})
					end
				end)
				holder = _G._nv_micro.hold(row, {
					time = 2,
					grace = 0.3,
					alpha = 0.12,
					z = 13,
					label = nameLbl,
					done = "Deleted",
					after = 0.35,
					enabled = function() return not rowDeleted end,
					onHold = function()
						if rowDeleted then return end
						rowDeleted = true

						local wasPlaying = (mp3Index == i)
						local playingAfter = mp3Index
						if wasPlaying then
							setMp3PlayingFlag(false)
							pcall(function()
								mp3Sound:Stop()
								mp3Sound.SoundId = ""
							end)
							mp3Index = 0
							mp3DurSec = 0
							mp3PosSec = 0
							if mp3TitleLbl then mp3TitleLbl.Text = "No Track" end
							if mp3ArtistLbl then mp3ArtistLbl.Text = "" end
							if mp3PlayBtn then _G._nv_setIcon(mp3PlayBtn, "play") end
							if mp3SeekSlider and mp3SeekSlider.setValue then
								mp3SeekSlider.setValue(0, true)
							end
							if mp3TimeL then mp3TimeL.Text = "0:00" end
							if mp3TimeR then mp3TimeR.Text = "0:00" end
						elseif playingAfter > i then
							mp3Index = playingAfter - 1
						end

						deleteTrackFile()
						removeSongFromAllPlaylists(track.name)
						_nvL.notify("Music Player", "Deleted: " .. tostring(track.name):sub(1, 32), 3)
						showLibraryRows()
						if syncMusicTabUI then syncMusicTabUI() end
					end,
				})
				row.MouseButton1Click:Connect(function()
					if rowDeleted or holder.engaged() then return end
					local track = mp3Tracks[i]
					setPlaybackPlaylist(track and playlistIdContainingTrack(track.name) or nil)
					pcall(playTrack, i)
				end)
			end
			mp3ScrollList.CanvasSize = UDim2.fromOffset(0, 0)
			mp3FinishList(skipFade)
		end

		local function fillMp3PlaylistCover(host, pl)
			if not host then return end
			for _, ch in host:GetChildren() do
				if ch:IsA("ImageLabel") then ch:Destroy() end
			end
			local gen = (tonumber(host:GetAttribute("CoverGen")) or 0) + 1
			host:SetAttribute("CoverGen", gen)

			local function paint(assets)
				if not host.Parent or host:GetAttribute("CoverGen") ~= gen then return end
				for _, ch in host:GetChildren() do
					if ch:IsA("ImageLabel") then ch:Destroy() end
				end
				if #assets <= 1 then
					local img = createInstance("ImageLabel", {
						Parent = host,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 1, 0),
						ScaleType = Enum.ScaleType.Crop,
						Image = assets[1] or "",
						ZIndex = (host.ZIndex or 14) + 1,
					})
					createInstance("UICorner", { Parent = img, CornerRadius = UDim.new(0, 8) })
					if not assets[1] then
						_G._nv_setIcon(img, TAB_ART_FALLBACK)
						img.ImageColor3 = PLACEHOLDER_TINT
					end
					return
				end
				local slots = {
					UDim2.new(0, 0, 0, 0), UDim2.new(0.5, 0, 0, 0),
					UDim2.new(0, 0, 0.5, 0), UDim2.new(0.5, 0, 0.5, 0),
				}
				for i = 1, 4 do
					local img = createInstance("ImageLabel", {
						Parent = host,
						BackgroundColor3 = C.ELEVATED,
						BackgroundTransparency = assets[i] and 1 or 0.35,
						BorderSizePixel = 0,
						Position = slots[i],
						Size = UDim2.new(0.5, 0, 0.5, 0),
						ScaleType = Enum.ScaleType.Crop,
						Image = assets[i] or "",
						ZIndex = (host.ZIndex or 14) + 1,
					})
				end
			end

			local assets = {}
			local pending = {}
			for _, name in (pl and pl.songs) or {} do
				local a = tabLoadLocalArt(name)
				if a then
					assets[#assets + 1] = a
					if #assets >= 4 then break end
				else
					pending[#pending + 1] = name
				end
			end
			paint(assets)
			if #assets >= 4 or #pending == 0 then return end
			if type(_G._nv_mp3EnsureArt) ~= "function" then return end
			for _, name in pending do
				_G._nv_mp3EnsureArt(name, function()
					if not host.Parent or host:GetAttribute("CoverGen") ~= gen then return end
					local nextAssets = {}
					for _, n2 in (pl and pl.songs) or {} do
						local a2 = tabLoadLocalArt(n2)
						if a2 then
							nextAssets[#nextAssets + 1] = a2
							if #nextAssets >= 4 then break end
						end
					end
					paint(nextAssets)
				end)
			end
		end

		local function applyPlHeader(mode, pl, animate)
			animate = animate ~= false and mp3UiLive()
			local showBack = (mode ~= "list")
			local namePos = showBack and UDim2.new(0, 36, .5, 0) or UDim2.new(0, 12, .5, 0)
			local nameSize = showBack and UDim2.new(1, -98, 0, 22) or UDim2.new(1, -74, 0, 22)
			pcall(function()
				plNameBox.TextEditable = (mode ~= "add")
			end)
			if mode == "list" then
				plNameBox.PlaceholderText = "Playlist name"
				plNameBox.Text = ""
				plActionBtn.Text = "Create"
			elseif mode == "detail" then
				plNameBox.PlaceholderText = "Playlist name"
				plNameBox.Text = (pl and pl.name) or ""
				plActionBtn.Text = "Add"
			else
				plNameBox.PlaceholderText = ""
				plNameBox.Text = (pl and pl.name) or "Add songs"
				plActionBtn.Text = "Done"
			end
			local TI = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			if animate then
				tween(plNameBox, TI, { Position = namePos, Size = nameSize })
				mp3BackAnimTok = mp3BackAnimTok + 1
				local btok = mp3BackAnimTok
				if showBack then
					plBackBtn.Visible = true
					if not plBackBtn:GetAttribute("_nvShown") then
						plBackIcon.ImageTransparency = 1
						tween(plBackIcon, TI, { ImageTransparency = 0.45 })
					end
					plBackBtn:SetAttribute("_nvShown", true)
				else
					plBackBtn:SetAttribute("_nvShown", nil)
					tween(plBackIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { ImageTransparency = 1 })
					task.delay(0.22, function()
						if btok ~= mp3BackAnimTok then return end
						plBackBtn.Visible = false
						plBackIcon.ImageTransparency = 0.45
					end)
				end
			else
				plBackBtn.Visible = showBack
				plBackIcon.ImageTransparency = 0.45
				plNameBox.Position = namePos
				plNameBox.Size = nameSize
				if showBack then
					plBackBtn:SetAttribute("_nvShown", true)
				else
					plBackBtn:SetAttribute("_nvShown", nil)
				end
			end
		end

		showPlaylistList = function(skipFade)
			clearScrollRows()
			mp3ListMode = "playlists"
			mp3PlView = "list"
			mp3OpenPlId = nil
			applyPlHeader("list", nil, not skipFade)
			emptyLbl.Text = "Create a playlist above"
			emptyLbl.Visible = (#mp3Playlists == 0)
			mp3ScrollList.Visible = (#mp3Playlists > 0)
			for i, pl in mp3Playlists do
				local row = createInstance("TextButton", {
					Parent = mp3ScrollList,
					Name = "Pl_" .. tostring(pl.id),
					BackgroundColor3 = C.CARD,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 42),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 13,
					LayoutOrder = i,
				})
				createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 6) })

				local cover = createInstance("CanvasGroup", {
					Parent = row,
					BackgroundColor3 = C.ELEVATED,
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 10, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					Size = UDim2.new(0, 28, 0, 28),
					ZIndex = 14,
					ClipsDescendants = true,
				})
				createInstance("UICorner", { Parent = cover, CornerRadius = UDim.new(0, 8) })
				fillMp3PlaylistCover(cover, pl)

				local nSongs = #(pl.songs or {})
				local nameLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 46, 0, 4),
					Size = UDim2.new(1, -56, 0, 18),
					Font = font,
					TextSize = 14,
					TextColor3 = C.TEXT,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = pl.name or "Playlist",
					ZIndex = 14,
				})

				local subLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 46, 0, 22),
					Size = UDim2.new(1, -56, 0, 14),
					Font = font,
					TextSize = 10,
					TextColor3 = C.DIM,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = nSongs == 1 and "1 song" or (tostring(nSongs) .. " songs"),
					ZIndex = 14,
				})

				local rowDeleted = false
				local holder

				row.MouseEnter:Connect(function()
					if rowDeleted or holder.engaged() then return end
					tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.88})
				end)
				row.MouseLeave:Connect(function()
					if rowDeleted then return end
					tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 1})
				end)
				holder = _G._nv_micro.hold(row, {
					time = 2,
					grace = 0.3,
					alpha = 0.12,
					z = 13,
					label = subLbl,
					done = "Deleted",
					after = 0.35,
					enabled = function() return not rowDeleted end,
					onHold = function()
						if rowDeleted then return end
						rowDeleted = true
						for idx, other in mp3Playlists do
							if other.id == pl.id then
								table.remove(mp3Playlists, idx)
								break
							end
						end
						mp3SelectedPl[pl.id] = nil
						saveMp3Playlists()
						_nvL.notify("Music Player", "Deleted playlist", 3)
						showPlaylistList()
						if syncMusicTabUI then syncMusicTabUI() end
					end,
				})
				row.MouseButton1Click:Connect(function()
					if rowDeleted or holder.engaged() then return end
					applyPlHeader("detail", pl, true)
					mp3PlView = "detail"
					mp3OpenPlId = pl.id
					mp3FadeOutListThen(function()
						if mp3OpenPlId ~= pl.id or mp3SrcTab ~= "playlists" then return end
						showPlaylistDetail(pl)
					end)
				end)
			end
			mp3ScrollList.CanvasSize = UDim2.fromOffset(0, 0)
			mp3FinishList(skipFade)
		end

		showPlaylistDetail = function(pl, skipFade)
			if not pl then showPlaylistList(skipFade) return end
			clearScrollRows()
			mp3ListMode = "playlists"
			mp3PlView = "detail"
			mp3OpenPlId = pl.id
			applyPlHeader("detail", pl, not skipFade)
			scanTracks()
			local songs = pl.songs or {}
			emptyLbl.Text = "Add songs to this playlist"
			emptyLbl.Visible = (#songs == 0)
			mp3ScrollList.Visible = (#songs > 0)
			for i, name in songs do
				local idx = findTrackIdxByName(name)
				local row = createInstance("TextButton", {
					Parent = mp3ScrollList,
					Name = "PlSong_" .. i,
					BackgroundColor3 = C.CARD,
					BackgroundTransparency = (idx and idx == mp3Index) and 0.85 or 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 44),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 13,
					LayoutOrder = i,
				})
				if idx then row:SetAttribute("TrackIdx", idx) end
				row:SetAttribute("TrackName", name)
				createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 6) })

				local numLbl = createInstance("TextLabel", {
					Parent = row,
					Name = "Num",
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 10, 0, 0),
					Size = UDim2.new(0, 20, 1, 0),
					Font = font,
					TextSize = 11,
					TextColor3 = C.DIM,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = tostring(i),
					ZIndex = 14,
				})

				local nameLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 32, 0, 0),
					Size = UDim2.new(1, -72, 1, 0),
					Font = font,
					TextSize = 14,
					TextColor3 = idx and C.TEXT or C.DIM,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = name,
					ZIndex = 14,
				})

				local rm = createInstance("TextButton", {
					Parent = row,
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.new(0, 22, 0, 22),
					Text = "",
					ZIndex = 15,
				})
				local rmIcon = createInstance("ImageLabel", {
					Parent = rm,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(0, 13, 0, 13),
					Icon = "dismiss",
					ImageColor3 = Color3.new(1, 1, 1),
					ImageTransparency = 0.45,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 16,
				})
				rm.MouseButton1Click:Connect(function()
					local nextSongs = {}
					for _, s in pl.songs or {} do
						if s ~= name then nextSongs[#nextSongs + 1] = s end
					end
					pl.songs = nextSongs
					saveMp3Playlists()
					local expectPl = pl.id
					mp3CollapseRow(row, function()
						if mp3SrcTab ~= "playlists" or mp3PlView ~= "detail" or mp3OpenPlId ~= expectPl then return end
						if row.Parent then row:Destroy() end
						local n = 0
						for _, ch in mp3ScrollList:GetChildren() do
							if ch:IsA("GuiObject") and not ch:IsA("UIListLayout") then
								n = n + 1
								ch.LayoutOrder = n
								local num = ch:FindFirstChild("Num")
								if num and num:IsA("TextLabel") then
									num.Text = tostring(n)
								end
							end
						end
						mp3ScrollList.CanvasSize = UDim2.fromOffset(0, 0)
						if n == 0 then
							emptyLbl.Text = "Add songs to this playlist"
							emptyLbl.Visible = true
							emptyLbl.TextTransparency = 1
							mp3ScrollList.Visible = false
							if mp3UiLive() then
								tween(emptyLbl, MP3_LIST_IN, { TextTransparency = 0 })
							else
								emptyLbl.TextTransparency = 0
							end
						end
						if syncMusicTabUI then syncMusicTabUI() end
					end)
				end)
				rm.MouseEnter:Connect(function()
					tween(rmIcon, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
						ImageTransparency = 0,
						ImageColor3 = Color3.fromRGB(210, 80, 80),
					})
				end)
				rm.MouseLeave:Connect(function()
					tween(rmIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
						ImageTransparency = 0.45,
						ImageColor3 = Color3.new(1, 1, 1),
					})
				end)

				row.MouseEnter:Connect(function()
					if idx ~= mp3Index then
						tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.9})
					end
				end)
				row.MouseLeave:Connect(function()
					if idx ~= mp3Index then
						tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 1})
					end
				end)
				row.MouseButton1Click:Connect(function()
					if not idx then return end
					setPlaybackPlaylist(pl.id)
					playTrack(idx)
				end)
			end
			mp3ScrollList.CanvasSize = UDim2.fromOffset(0, 0)
			mp3FinishList(skipFade)
		end

		showPlaylistAdd = function(pl, skipFade)
			if not pl then showPlaylistList(skipFade) return end
			clearScrollRows()
			mp3ListMode = "playlists"
			mp3PlView = "add"
			mp3OpenPlId = pl.id
			applyPlHeader("add", pl, not skipFade)
			scanTracks()
			local display = {}
			for i, track in mp3Tracks do
				if not playlistHasSong(pl, track.name) then
					display[#display + 1] = { track = track, idx = i }
				end
			end
			emptyLbl.Text = (#mp3Tracks == 0)
				and ("Drop .mp3, .ogg, or .wav files into\n" .. MP3_FOLDER .. " folder")
				or "All songs are in this playlist"
			emptyLbl.Visible = (#display == 0)
			mp3ScrollList.Visible = (#display > 0)
			for rowOrder, entry in display do
				local track = entry.track
				local row = createInstance("TextButton", {
					Parent = mp3ScrollList,
					BackgroundColor3 = C.CARD,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 44),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 13,
					LayoutOrder = rowOrder,
				})
				createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 6) })

				local nameLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 12, 0, 0),
					Size = UDim2.new(1, -48, 1, 0),
					Font = font,
					TextSize = 14,
					TextColor3 = C.TEXT,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Text = track.name,
					ZIndex = 14,
				})

				local addLbl = createInstance("TextLabel", {
					Parent = row,
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.new(0, 18, 0, 18),
					Font = Enum.Font.GothamBold,
					TextSize = 16,
					TextColor3 = C.ACCENT,
					Text = "+",
					ZIndex = 14,
				})

				row.MouseEnter:Connect(function()
					tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.88})
				end)
				row.MouseLeave:Connect(function()
					tween(row, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {BackgroundTransparency = 1})
				end)
				row.MouseButton1Click:Connect(function()
					if playlistHasSong(pl, track.name) then return end
					pl.songs = pl.songs or {}
					pl.songs[#pl.songs + 1] = track.name
					saveMp3Playlists()
					local expectPl = pl.id
					mp3CollapseRow(row, function()
						if mp3SrcTab ~= "playlists" or mp3PlView ~= "add" or mp3OpenPlId ~= expectPl then return end
						if row.Parent then row:Destroy() end
						local n = 0
						for _, ch in mp3ScrollList:GetChildren() do
							if ch:IsA("GuiObject") and not ch:IsA("UIListLayout") then
								n = n + 1
							end
						end
						mp3ScrollList.CanvasSize = UDim2.fromOffset(0, 0)
						if n == 0 then
							emptyLbl.Text = "All songs are in this playlist"
							emptyLbl.Visible = true
							emptyLbl.TextTransparency = 1
							mp3ScrollList.Visible = false
							if mp3UiLive() then
								tween(emptyLbl, MP3_LIST_IN, { TextTransparency = 0 })
							else
								emptyLbl.TextTransparency = 0
							end
						end
					end)
				end)
			end
			mp3ScrollList.CanvasSize = UDim2.fromOffset(0, 0)
			mp3FinishList(skipFade)
		end

		plActionBtn.MouseButton1Click:Connect(function()
			if mp3PlView == "list" then
				local pl = {
					id = newPlaylistId(),
					name = uniquePlaylistName(plNameBox.Text),
					songs = {},
				}
				mp3Playlists[#mp3Playlists + 1] = pl
				saveMp3Playlists()
				plNameBox.Text = ""
				showPlaylistList()
			elseif mp3PlView == "detail" then
				local pl = playlistById(mp3OpenPlId)
				if not pl then return end
				applyPlHeader("add", pl, true)
				mp3PlView = "add"
				mp3FadeOutListThen(function()
					if mp3SrcTab ~= "playlists" or mp3PlView ~= "add" or mp3OpenPlId ~= pl.id then return end
					showPlaylistAdd(pl)
				end)
			else
				local pl = playlistById(mp3OpenPlId)
				if pl then
					applyPlHeader("detail", pl, true)
					mp3PlView = "detail"
					mp3FadeOutListThen(function()
						if mp3SrcTab ~= "playlists" or mp3OpenPlId ~= pl.id then return end
						showPlaylistDetail(pl)
					end)
				else
					mp3FadeOutListThen(function()
						if mp3SrcTab ~= "playlists" then return end
						showPlaylistList()
					end)
				end
			end
		end)
		plBackBtn.MouseButton1Click:Connect(function()
			if mp3PlView == "add" then
				local pl = playlistById(mp3OpenPlId)
				if pl then
					applyPlHeader("detail", pl, true)
					mp3PlView = "detail"
					mp3FadeOutListThen(function()
						if mp3SrcTab ~= "playlists" or mp3OpenPlId ~= pl.id then return end
						showPlaylistDetail(pl)
					end)
				else
					mp3FadeOutListThen(function()
						if mp3SrcTab ~= "playlists" then return end
						showPlaylistList()
					end)
				end
			else
				applyPlHeader("list", nil, true)
				mp3FadeOutListThen(function()
					if mp3SrcTab ~= "playlists" then return end
					showPlaylistList()
				end)
			end
		end)
		plNameBox.FocusLost:Connect(function(enter)
			if mp3PlView == "list" then
				if enter then
					local name = tostring(plNameBox.Text or "")
					if name:match("%S") then
						local pl = {
							id = newPlaylistId(),
							name = uniquePlaylistName(name),
							songs = {},
						}
						mp3Playlists[#mp3Playlists + 1] = pl
						saveMp3Playlists()
						plNameBox.Text = ""
						showPlaylistList()
					end
				end
				return
			end
			if mp3PlView == "detail" and mp3OpenPlId then
				local pl = playlistById(mp3OpenPlId)
				if not pl then return end
				local n = uniquePlaylistName(plNameBox.Text, pl.id)
				if n == "" then n = pl.name end
				if n ~= pl.name then
					pl.name = n
					saveMp3Playlists()
					if syncMusicTabUI then syncMusicTabUI() end
				end
				plNameBox.Text = pl.name
			end
		end)

		buildTrackRows = function()
			if mp3SrcTab == "playlists" then
				if mp3PlView == "detail" then
					local pl = playlistById(mp3OpenPlId)
					if pl then showPlaylistDetail(pl, true) else showPlaylistList(true) end
				elseif mp3PlView == "add" then
					local pl = playlistById(mp3OpenPlId)
					if pl then showPlaylistAdd(pl, true) else showPlaylistList(true) end
				else
					showPlaylistList(true)
				end
				return
			end
			if mp3ListMode == "search" and #mp3ScResults > 0 then
				showSearchRows(true)
			else
				showLibraryRows(true)
			end
		end

		local function runScSearch()
			local q = tostring(scSearchBox.Text or ""):match("^%s*(.-)%s*$") or ""
			if q == "" then
				mp3ScResults = {}
				mp3ListMode = "library"
				showLibraryRows()
				return
			end
			if mp3ScSearching then return end
			mp3ScSearching = true
			mp3ScResults = {}
			showSearchRows()
			scSearchBtn.ImageTransparency = 0.55
			task.spawn(function()
				local ok, pack = pcall(function()
					return { mp3ScSearchTracks(q) }
				end)
				mp3ScSearching = false
				scSearchBtn.ImageTransparency = 0.15
				if not ok then
					mp3ScResults = {}
					emptyLbl.Visible = true
					emptyLbl.Text = "Search failed"
					mp3ScrollList.Visible = false
					if _nvL.notify then _nvL.notify("Music Player", "SoundCloud search failed", 4) end
					return
				end
				local results, err = pack[1], pack[2]
				if not results then
					mp3ScResults = {}
					emptyLbl.Visible = true
					emptyLbl.Text = err or "Search failed"
					mp3ScrollList.Visible = false
					if _nvL.notify then _nvL.notify("Music Player", err or "SoundCloud search failed", 4) end
					return
				end
				mp3ScResults = results
				pcall(showSearchRows)
			end)
		end

		local function runMusicSearch()
			runScSearch()
		end

		setSrcTab = function(tab)
			if tab ~= "soundcloud" and tab ~= "playlists" then return end
			local prev = mp3SrcTab
			mp3SrcTab = tab
			_nvL.musicSource = "mp3"

			local idx = (tab == "playlists") and 2 or 1
			local TI_TAB = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			for i, btn in mp3TabBtns do
				local ref = mp3TabIconRefs[btn]
				if ref then
					local on = (i == idx)
					tween(ref.icon, TI_TAB, { ImageColor3 = Color3.fromRGB(255, 255, 255) })
					tween(ref.label, TI_TAB, {
						Size = UDim2.new(0, ref.labelW, 1, 0),
						TextTransparency = on and 0 or 0.25,
						TextColor3 = Color3.fromRGB(255, 255, 255),
					})
				end
			end
			tween(tabPill, TI_TAB, {
				Position = UDim2.new((idx - 1) * 0.5, 2, 0, 2),
				Size = UDim2.new(0.5, -4, 1, -4),
			})

			local function showTabLists(skipFade)
				if tab == "playlists" then
					if mp3PlView == "detail" then
						local pl = playlistById(mp3OpenPlId)
						if pl then showPlaylistDetail(pl, skipFade) else showPlaylistList(skipFade) end
					elseif mp3PlView == "add" then
						local pl = playlistById(mp3OpenPlId)
						if pl then showPlaylistAdd(pl, skipFade) else showPlaylistList(skipFade) end
					else
						showPlaylistList(skipFade)
					end
				else
					scSearchBox.PlaceholderText = "Search SoundCloud..."
					if mp3ListMode == "search" and #mp3ScResults > 0 then
						showSearchRows(skipFade)
					else
						showLibraryRows(skipFade)
					end
				end
			end

			if prev ~= tab then
				mp3CrossfadeHeaders(tab == "playlists")
				if mp3UiLive() then
					mp3FadeOutListThen(function()
						if mp3SrcTab ~= tab then return end
						showTabLists(false)
					end)
				else
					searchCard.Visible = (tab == "soundcloud")
					searchCard.GroupTransparency = (tab == "soundcloud") and 0 or 1
					plHeaderCard.Visible = (tab == "playlists")
					plHeaderCard.GroupTransparency = (tab == "playlists") and 0 or 1
					showTabLists(true)
				end
			else
				searchCard.Visible = (tab == "soundcloud")
				searchCard.GroupTransparency = (tab == "soundcloud") and 0 or 1
				plHeaderCard.Visible = (tab == "playlists")
				plHeaderCard.GroupTransparency = (tab == "playlists") and 0 or 1
				showTabLists(not mp3UiLive())
			end

			if tab == "playlists" and prev ~= tab and mp3UiLive() then
				if _nvL.xnotify then
					_nvL.xnotify("Music Player", "Hold down on a playlist to delete it.", {
						persistKey = "music_playlist_hold_delete",
					})
				end
			end
		end

		mp3TabBtns[1].MouseButton1Click:Connect(function() setSrcTab("soundcloud") end)
		mp3TabBtns[2].MouseButton1Click:Connect(function() setSrcTab("playlists") end)
		setSrcTab("soundcloud")

		scSearchBtn.MouseButton1Click:Connect(function() runMusicSearch() end)
		scSearchBox.FocusLost:Connect(function(enter)
			tween(searchStroke, TweenInfo.new(0.2), {Color = C.TEXT, Transparency = .94})
			if enter then runMusicSearch() end
		end)
		scSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = tostring(scSearchBox.Text or "")
			if q ~= "" then return end
			if mp3ListMode == "search" then
				mp3ScResults = {}
				if mp3SrcTab ~= "playlists" then
					showLibraryRows()
				end
			end
		end)

		local playerFrame = createInstance("Frame", {
			Parent = mp3Sec,
			Name = "Mp3Player",
			BackgroundColor3 = C.CARD,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -8),
			Size = UDim2.new(1, -32, 0, 144),
			ZIndex = 13,
			ClipsDescendants = false,
			Active = true,
		})
		createInstance("UICorner", { Parent = playerFrame, CornerRadius = UDim.new(0, 10) })
		local pfStroke = createInstance("UIStroke", { Parent = playerFrame, Color = C.STROKE, Thickness = 1, Transparency = 1 })

		mp3TitleLbl = createInstance("TextLabel", {
			Parent = playerFrame,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 10),
			Size = UDim2.new(1, -24, 0, 20),
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = C.TEXT,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = "No Track",
			ZIndex = 14,
		})


		local function makeCompactTrackSlider(parent)
			local TRACK_BG = Color3.fromRGB(47, 47, 47)
			local TRACK_HOVER = Color3.fromRGB(60, 60, 60)
			local accent = C.ACCENT
			local THUMB_W, THUMB_H = 12, 12
			local value = 0
			local dragging = false
			local pointer = nil
			local connections = {}
			local TI_DRAG = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

			local wrap = createInstance("Frame", {
				Parent = parent,
				Name = "TrackSlider",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 10, 0, 52),
				Size = UDim2.new(1, -32, 0, 24),
				ZIndex = 14,
				ClipsDescendants = false,
			})

			local track = createInstance("Frame", {
				Parent = wrap,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(1, 0, 0, 4),
				BackgroundColor3 = TRACK_BG,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				ZIndex = 14,
			})
			createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })

			local progress = createInstance("Frame", {
				Parent = track,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(0, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				ZIndex = 15,
			})
			createInstance("UICorner", { Parent = progress, CornerRadius = UDim.new(1, 0) })
			local progGrad = createInstance("UIGradient", {
				Parent = progress,
				Offset = Vector2.new(0, 0.5),
				Rotation = 2,
				Transparency = NumberSequence.new(0),
				Color = ColorSequence.new(accent, Color3.new(accent.R * 0.78, accent.G * 0.78, accent.B * 0.78)),
			})

			local thumb = createInstance("Frame", {
				Parent = track,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(THUMB_W, THUMB_H),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 50,
			})
			createInstance("UICorner", { Parent = thumb, CornerRadius = UDim.new(1, 0) })

			local interact = createInstance("TextButton", {
				Parent = track,
				Text = "",
				TextTransparency = 1,
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 28),
				Position = UDim2.new(0, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				ZIndex = 16,
				Active = true,
			})

			local function renderProgress(animated)
				local pct = math.clamp(value / 100, 0, 1)
				thumb.Position = UDim2.new(pct, 0, .5, 0)
				local goal = UDim2.fromScale(pct, 1)
				if animated then tween(progress, TI_DRAG, {Size = goal})else progress.Size = goal end
			end

			local pendingSeek = nil
			local function applyFromPointer(x)
				local w = track.AbsoluteSize.X
				if w <= 0 then return end
				local rel = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
				local nextVal = math.floor(rel * 100 + 0.5)
				if nextVal == value then return end
				value = nextVal
				renderProgress(true)
				pcall(function()
					if mp3DurSec > 0 and mp3Sound then
						pendingSeek = (value / 100) * mp3DurSec
						if mp3TimeL then mp3TimeL.Text = fmt(pendingSeek) end
						if mp3TimeR then mp3TimeR.Text = "-" .. fmt(math.max(0, mp3DurSec - pendingSeek)) end
					end
				end)
			end

			track:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				renderProgress(false)
			end)
			task.defer(function()
				renderProgress(false)
			end)

			wrap.MouseEnter:Connect(function()
				if dragging then return end
				tween(track, TweenInfo.new(0.2), {BackgroundColor3 = TRACK_HOVER})
			end)
			wrap.MouseLeave:Connect(function()
				tween(track, TweenInfo.new(0.25), {BackgroundColor3 = TRACK_BG})
			end)

			local function stopSeeking()
				if not dragging then return end
				dragging=false;pointer=nil
				if pendingSeek then
					local target = pendingSeek
					pendingSeek = nil
					pcall(function()
						if mp3Sound then
							mp3PosSec = target
							mp3Sound.TimePosition = target
						end
					end)
				end
				if _cs and _cs._nvDragOwner==interact then _cs._nvDragOwner=nil end
				tween(thumb,TweenInfo.new(.15),{Size=UDim2.fromOffset(THUMB_W,THUMB_H),BackgroundTransparency=0})
			end
			interact.InputBegan:Connect(function(input)
				if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
				if _cs and _cs._nvDragOwner and _cs._nvDragOwner~=interact then return end
				dragging=true;pointer=input
				if _cs then _cs._nvDragOwner=interact end
				tween(thumb,TweenInfo.new(.15),{Size=UDim2.fromOffset(THUMB_W+4,THUMB_H+2),BackgroundTransparency=.25})
				applyFromPointer(input.Position.X)
			end)
			connections[#connections+1]=userInputService.InputChanged:Connect(function(input)
				if not dragging or not pointer then return end
				if input==pointer or(pointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)then
					applyFromPointer(input.Position.X)
				end
			end)
			connections[#connections+1]=userInputService.InputEnded:Connect(function(input)
				if input==pointer or(pointer and pointer.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1)then stopSeeking()end
			end)
			connections[#connections+1]=userInputService.WindowFocusReleased:Connect(stopSeeking)
			for _,view in {mp3Panel,panel} do
				connections[#connections+1]=view:GetPropertyChangedSignal('Visible'):Connect(function()if not view.Visible then stopSeeking()end end)
			end
			wrap.Destroying:Connect(function()
				stopSeeking();for _,connection in connections do connection:Disconnect()end
			end)

			return {
				progress = progress,
				thumb = thumb,
				progGrad = progGrad,
				isDragging = function() return dragging end,
				setValue = function(v, silent)
					value = math.clamp(math.floor((tonumber(v) or 0) + 0.5), 0, 100)
					renderProgress(not silent)
				end,
			}
		end

		mp3SeekSlider = makeCompactTrackSlider(playerFrame)
		mp3ProgFill = mp3SeekSlider.progress

		mp3ArtistLbl = createInstance("TextLabel", {
			Parent = playerFrame,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 32),
			Size = UDim2.new(1, -24, 0, 16),
			Font = font,
			TextSize = 12,
			TextColor3 = C.DIM,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = "",
			ZIndex = 14,
		})

		mp3TimeL = createInstance("TextLabel", {
			Parent = playerFrame,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 74),
			Size = UDim2.new(0, 40, 0, 12),
			Font = font,
			TextSize = 10,
			TextColor3 = C.SUB,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "0:00",
			ZIndex = 14,
		})

		mp3TimeR = createInstance("TextLabel", {
			Parent = playerFrame,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 74),
			Size = UDim2.new(0, 40, 0, 12),
			Font = font,
			TextSize = 10,
			TextColor3 = C.SUB,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "0:00",
			ZIndex = 14,
		})

		local MP3_CTRL_CY = 112
		local MP3_PREV_X, MP3_PREV_SZ = -58, 26
		local MP3_NEXT_X, MP3_NEXT_SZ = 58, 26
		local MP3_SHUFFLE_SZ = 22
		local MP3_SHUFFLE_X = MP3_PREV_X - (math.floor(MP3_PREV_SZ / 2) + 12 + math.floor(MP3_SHUFFLE_SZ / 2))
		local MP3_SYNC_SZ = 22
		local MP3_SYNC_X = MP3_NEXT_X + (math.floor(MP3_NEXT_SZ / 2) + 12 + math.floor(MP3_SYNC_SZ / 2))

		local function makeMp3Ctrl(iconId, xOff, sz, fn, opts)
			opts = type(opts) == "table" and opts or {}
			local b = createInstance("ImageButton", {
				Parent = playerFrame,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, xOff, 0, MP3_CTRL_CY),
				Size = UDim2.new(0, sz, 0, sz),
				Icon = iconId,
				ImageColor3 = opts.color or C.TEXT,
				ImageTransparency = opts.transparency ~= nil and opts.transparency or 0.15,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 15,
			})
			b.MouseButton1Click:Connect(function()
				task.spawn(function()
					pcall(fn)
				end)
			end)
			if not opts.skipHover then
				local restT = opts.transparency ~= nil and opts.transparency or 0.15
				b.MouseEnter:Connect(function() tween(b, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = 0}) end)
				b.MouseLeave:Connect(function() tween(b, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {ImageTransparency = restT}) end)
			end
			return b
		end


		local panelShuffleBtn = makeMp3Ctrl("", MP3_SHUFFLE_X, MP3_SHUFFLE_SZ, function()
			mp3ShuffleOn = not mp3ShuffleOn
			saveMp3Playlists()
			if refreshShuffleBtns then refreshShuffleBtns() end
		end, { color = C.TEXT, transparency = 0.15, skipHover = true })
		panelShuffleBtn.Name = "Mp3ShuffleBtn"
		_G._nv_setIcon(panelShuffleBtn, "shuffle")
		local function paintPanelShuffle()
			if not panelShuffleBtn then return end
			local on = mp3ShuffleOn
			panelShuffleBtn.ImageColor3 = on and C.ACCENT or C.TEXT
			panelShuffleBtn.ImageTransparency = on and 0 or 0.15
		end
		panelShuffleBtn.MouseEnter:Connect(function()
			tween(panelShuffleBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quint), {
				ImageColor3 = C.ACCENT, ImageTransparency = 0,
			})
		end)
		panelShuffleBtn.MouseLeave:Connect(function()
			paintPanelShuffle()
		end)
		paintPanelShuffle()
		do
			local prevRefresh = refreshShuffleBtns
			refreshShuffleBtns = function()
				if prevRefresh then prevRefresh() end
				paintPanelShuffle()
			end
		end

		makeMp3Ctrl("previous", MP3_PREV_X, MP3_PREV_SZ, prevTrack)
		mp3PlayBtn = makeMp3Ctrl("play", 0, 34, togglePause)
		makeMp3Ctrl("next", MP3_NEXT_X, MP3_NEXT_SZ, nextTrack)

		local refreshBtn = makeMp3Ctrl("", MP3_SYNC_X, MP3_SYNC_SZ, function()
			if mp3SrcTab == "playlists" then
				buildTrackRows()
				return
			end
			mp3ListMode = "library"
			mp3ScResults = {}
			if scSearchBox then scSearchBox.Text = "" end
			showLibraryRows()
		end)
		refreshBtn.Name = "Mp3RefreshBtn"
		_G._nv_setIcon(refreshBtn, "rejoin")




        local mp3SliderPanel = createInstance('Frame', {
        	Parent = mp3Panel,
        	Name = 'Mp3SliderPanel',
        	BackgroundTransparency = 1,
        	AnchorPoint = Vector2.new(0,1),
        	Position = UDim2.fromScale(0,1),
        	Size = UDim2.new(1,0,0,60),
        	ZIndex = 160,
        })
        local rule = createInstance('Frame', {
        	Parent = mp3SliderPanel,
        	Name = 'Divider',
        	Position = UDim2.fromOffset(16,0),
        	Size = UDim2.new(1,-32,0,1),
        	BackgroundColor3 = Color3.new(1,1,1),
        	BackgroundTransparency = .93,
        	BorderSizePixel = 0,
        	ZIndex = 160,
        })
        local initVol=50
        if _cs and type(_cs._mp3Vol)=='number' then initVol=math.clamp(math.floor(_cs._mp3Vol*100+.5),0,100)end
        local mp3VolSlider=_G._nv_utilitySlider(mp3SliderPanel,'Volume',initVol,0,100,function(v)
            local rel=math.clamp(v/100,0,1)
            if mp3Sound then mp3Sound.Volume=rel end
            if _cs then _cs._mp3Vol=rel end
        end,function(v)return tostring(v)..'%'end)
        if mp3Sound then mp3Sound.Volume=initVol/100 end
        _G._nv_mp3VolSlider=mp3VolSlider
        _G._nvRefreshMusicTheme=function()
            if tabPlayBtn and tabPlayBtn.Parent then tabPlayBtn.ImageColor3=C.TEXT end
            if mp3SeekSlider and mp3SeekSlider.progGrad then mp3SeekSlider.progGrad.Color=ColorSequence.new(C.TEXT)end
            if mp3Panel and mp3Panel.Parent then pcall(_nvL.applyThemeTo,mp3Panel)end
        end

		local function sampleMp3()
			if not (mp3Playing and mp3Sound) then
				mp3WasActivelyPlaying = false
				return
			end
			if mp3Sound.IsPlaying then
				mp3DurSec = mp3Sound.TimeLength
				mp3PosSec = mp3Sound.TimePosition
				mp3WasActivelyPlaying = true
			elseif mp3WasActivelyPlaying then
				mp3WasActivelyPlaying = false
				onTrackFinished()
			end
		end

		local _mp3DispRatio = 0
		local mp3RenderConn
		mp3RenderConn = runService.RenderStepped:Connect(function(dt)
			local sp = _G._nv_spotify
			local am = _G._nv_appleMusic
			if am and am.on() then sp = am end
			if sp and sp.on() then
				_G._nv_mp3IsPlaying = sp.st.playing == true
				_G._nv_mp3NowIndex = sp.st.title and #(mp3Tracks or {}) + 1 or 0
				_G._nv_mp3NowName = sp.nameOf(sp.st)
			else
				_G._nv_mp3IsPlaying = mp3Playing == true
				_G._nv_mp3NowIndex = mp3Index
				_G._nv_mp3NowName = (mp3Index and mp3Index > 0 and mp3Tracks and mp3Tracks[mp3Index]) and mp3Tracks[mp3Index].name or nil
			end
			local panelOpen = mp3Panel and mp3Panel.Visible
			local seeking = mp3SeekSlider and mp3SeekSlider.isDragging and mp3SeekSlider.isDragging()

			pcall(sampleMp3)
			if panelOpen and not seeking then
				if mp3Playing and mp3Sound and mp3Sound.IsPlaying and mp3DurSec > 0 then
					local ratio = math.clamp(mp3PosSec / mp3DurSec, 0, 1)
					_mp3DispRatio = ratio
					if mp3SeekSlider and mp3SeekSlider.setValue then
						mp3SeekSlider.setValue(math.floor(ratio * 100 + 0.5), true)
					end
					local left, right = fmt(mp3PosSec), "-" .. fmt(mp3DurSec - mp3PosSec)
					if mp3TimeL and mp3TimeL.Text ~= left then mp3TimeL.Text = left end
					if mp3TimeR and mp3TimeR.Text ~= right then mp3TimeR.Text = right end
				end
			end
			if tabTimeL and tabTimeR and mp3DurSec and mp3DurSec > 0 then
				local left, right = fmt(mp3PosSec), fmt(mp3DurSec)
				if tabTimeL.Text ~= left then tabTimeL.Text = left end
				if tabTimeR.Text ~= right then tabTimeR.Text = right end
			end
			updateTabProgBar()
		end)

		panel.AncestryChanged:Connect(function()
			if not panel:IsDescendantOf(game) then
				if _G._nv_mp3IsPlaying or (mp3Sound and mp3Sound.IsPlaying) then
					return
				end
				if _G._nv_mp3PlayerOpen and mp3Panel and mp3Panel.Parent then
					return
				end
				if mp3RenderConn then mp3RenderConn:Disconnect() end
				if mp3Sound then mp3Sound:Destroy() end
				_G._nv_mp3IsPlaying = false
			end
		end)

		mp3Sound.Ended:Connect(function()
			if mp3SuppressEnded then return end
			onTrackFinished()
		end)

		mp3PanelToggle = function(show)
			if show == nil then show = not mp3Panel.Visible end
			if show then
				if libraryNavigation then libraryNavigation.setOpen(true)else mp3Panel.Visible=true end
				_G._nv_mp3PlayerOpen = true
				if mp3Sound and mp3Sound.IsPlaying then
					setMp3PlayingFlag(true)
					if mp3PlayBtn then _G._nv_setIcon(mp3PlayBtn, "pause") end
				elseif mp3Playing and mp3Sound and not mp3Sound.IsPlaying then
					setMp3PlayingFlag(false)
					if mp3PlayBtn then _G._nv_setIcon(mp3PlayBtn, "play") end
				end
				if refreshAllMp3Stars then refreshAllMp3Stars() end
			else
				mp3NavTok = mp3NavTok + 1
				mp3ListAnimTok = mp3ListAnimTok + 1
                if libraryNavigation then libraryNavigation.setOpen(false)else mp3Panel.Visible=false end
                _G._nv_mp3PlayerOpen=false
			end
		end

		local localApi = {
			sound = function()
				return mp3Sound
			end,
			tracks = function()
				return mp3Tracks or {}
			end,
			library = function()
				return mp3Tracks or {}
			end,
			index = function()
				return tonumber(mp3Index) or 0
			end,
			play = function(i) playTrack(i) end,
			scan = scanTracks,
			queue = getPlaybackQueue,
			shuffle = function(on)
				if on ~= nil then
					mp3ShuffleOn = on and true or false
					saveMp3Playlists()
					if refreshShuffleBtns then refreshShuffleBtns() end
				end
				return mp3ShuffleOn
			end,
			seek = function(sec)
				if not (mp3Sound and (mp3Sound.TimeLength or 0) > 0) then return end
				mp3PosSec = math.clamp(tonumber(sec) or 0, 0, mp3Sound.TimeLength)
				mp3Sound.TimePosition = mp3PosSec
				_mp3LastTick = tick()
			end,
			playlists = function()
				return mp3Playlists
			end,
			playlistById = playlistById,
			activePlaylist = function()
				return selectedPlaylistList()[1]
			end,
			usePlaylist = setPlaybackPlaylist,
			playlistFor = playlistIdContainingTrack,
			savePlaylists = saveMp3Playlists,
			newPlaylist = function(name)
				local pl = { id = newPlaylistId(), name = uniquePlaylistName(name), songs = {} }
				mp3Playlists[#mp3Playlists + 1] = pl
				saveMp3Playlists()
				return pl
			end,
			renamePlaylist = function(pl, name)
				local n = uniquePlaylistName(name, pl.id)
				if n ~= "" and n ~= pl.name then pl.name = n; saveMp3Playlists() end
				return pl.name
			end,
			deletePlaylist = function(pl)
				for i, other in mp3Playlists do
					if other.id == pl.id then table.remove(mp3Playlists, i); break end
				end
				mp3SelectedPl[pl.id] = nil
				saveMp3Playlists()
			end,
			search = mp3ScSearchTracks,
			download = downloadScTrack,
			downloading = function() return mp3ScDownloading end,
			deleteTrack = function(i)
				local track = mp3Tracks[i]
				if not track then return end
				if mp3Index == i then
					setMp3PlayingFlag(false)
					pcall(function() mp3Sound:Stop(); mp3Sound.SoundId = "" end)
					mp3Index = 0
					mp3DurSec = 0
					mp3PosSec = 0
				elseif mp3Index > i then
					mp3Index = mp3Index - 1
				end
				local paths = { track.path, MP3_FOLDER .. "/" .. tostring(track.name) .. (track.ext or ".mp3") }
				if type(track.path) == "string" then paths[#paths + 1] = (string.gsub(track.path, "\\", "/")) end
				for _, p in paths do
					if type(p) == "string" and p ~= "" then pcall(delfile, p) end
				end
				for _, ext in { ".art.jpg", ".art.png", ".png", ".jpg", ".jpeg" } do
					pcall(delfile, MP3_FOLDER .. "/" .. tostring(track.name) .. ext)
				end
				local gone = true
				if type(isfile) == "function" then
					for _, p in paths do
						if type(p) == "string" and p ~= "" then
							local okF, exists = pcall(isfile, p)
							if okF and exists then gone = false end
						end
					end
				end
				removeSongFromAllPlaylists(track.name)
				scanTracks()
				if buildTrackRows then pcall(buildTrackRows) end
				if syncMusicTabUI then pcall(syncMusicTabUI) end
				return gone
			end,
			changed = function()
				if buildTrackRows then pcall(buildTrackRows) end
				if syncMusicTabUI then pcall(syncMusicTabUI) end
			end,
		}
		_G._nv_mp3Api = _G._nv_spotify and _G._nv_spotify.wrap(localApi) or localApi
		if _G._nv_appleMusic then _G._nv_mp3Api = _G._nv_appleMusic.wrap(_G._nv_mp3Api) end
		buildTrackRows()
		_G._nv_mp3PlayerOpen = false
		_G._nv_mp3IsPlaying = false
		if syncMusicTabUI then syncMusicTabUI() end

		task.defer(function()
			local cur = mp3Tracks and mp3Tracks[mp3Index or 0]
			if cur and type(cur.name) == "string" and type(_G._nv_mp3EnsureArt) == "function" then
				_G._nv_mp3EnsureArt(cur.name, function(asset)
					if asset and syncMusicTabUI then syncMusicTabUI() end
				end)
			end
		end)
	end

	buildMp3Sec()
    libraryNavigation=_G._nv_mountInlineMusic(panel,mp3Panel,tokenSec,hdr,hdrSub,function()if mp3PanelToggle then mp3PanelToggle(true)end end)

	showMp3Player = function()
		tokenSec.Visible = true
		if hdrSub then
			hdrSub.Text = "Now playing"
			hdrSub.TextColor3 = Color3.fromRGB(180, 180, 190)
		end
		if mp3PanelToggle then mp3PanelToggle(true) end
	end
end
