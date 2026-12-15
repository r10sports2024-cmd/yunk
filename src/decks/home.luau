return function(env)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local pill = env.pill
local players = env.players
local wrapSg = env.wrapSg
 local kit, lp = pill.kit, players.LocalPlayer
 local SUBTLE = kit.SUBTLE
 local deck = {}
 pill.decks[1] = deck
 local hello, daySub = kit.title(deck, "Welcome back, " .. lp.DisplayName, "")
 _G._nv_micro.gradientText(hello)
 local function dayLine()
  local h = tonumber(os.date("%H")) or 12
  if h >= 5 and h < 7 then return "It's sunrise, the day is just getting started" end
  if h < 5 then return "It's the middle of the night, night owl" end
  if h < 11 then return "Good morning, have a good one" end
  if h < 14 then return "It's midday, sun's at the top" end
  if h < 17 then return "Good afternoon, hope it's going well" end
  if h < 19 then return "It's golden hour" end
  if h < 21 then return "It's sunset, wind down a little" end
  return "Good evening, the night is yours"
 end
 daySub.Text = dayLine()
 task.spawn(function()
  while daySub.Parent do
   task.wait(30)
   local line = dayLine()
   if daySub.Text ~= line then daySub.Text = line end
  end
 end)

 local clock = kit.card(deck, "Clock", "tr", 0, 0, 158, 44)
 kit.icon(clock, "clock", 16, 16, 14)
 local clockText = kit.text(clock, "", Enum.Font.GothamBold, 15, C.TEXT, 42, 0, 50, 44)
 local dateText = kit.text(clock, "", Enum.Font.GothamMedium, 13, SUBTLE, 94, 0, 56, 44)
 task.spawn(function()
  while clock.Parent do
   clockText.Text = os.date("%H:%M")
   dateText.Text = os.date("%a %d"):gsub(" 0", " ")
   task.wait(1)
  end
 end)
 local execName = "Executor"
 pcall(function()
  local name = (identifyexecutor or getexecutorname)()
  if type(name) == "string" and name ~= "" then execName = name end
 end)
 local textService = game:GetService("TextService")
 local execW = math.min(textService:GetTextSize(execName, 13, Enum.Font.GothamBold, Vector2.new(400, 44)).X, 160) + 58
 local exec = kit.card(deck, "Executor", "tr", 158 + 10, 0, execW, 44)
 kit.icon(exec, "shield", 16, 16, 14)
 kit.text(exec, execName, Enum.Font.GothamBold, 13, C.TEXT, 40, 0, execW - 54, 44)

 local cmdW, cmdH = 260, 118
 local cmdCard = kit.card(deck, "QuickCommands", "bl", 244, 360 + 14, cmdW, cmdH)
 cmdCard:SetAttribute("LayoutRev", 1)
 kit.text(cmdCard, "Quick Commands", Enum.Font.GothamBold, 13, C.TEXT, 16, 12, 190, 16)
 kit.icon(cmdCard, "flash", 14, cmdW - 30, 13, SUBTLE)
 local cmdPad, cmdGap, cmdTileH = 14, 10, 70
 local cmdTileW = math.floor((cmdW - cmdPad * 2 - cmdGap) / 2)
 local cmdTiles = {
  {label = "Bypasser", bg = Color3.fromRGB(52, 30, 12), tint = Color3.fromRGB(255, 156, 64), mic = true, run = function() kit.run("vcbypasser") end},
  {label = "Chatedit", bg = Color3.fromRGB(52, 18, 22), tint = Color3.fromRGB(255, 96, 102), icon = "code", run = function() kit.run("chatedit") end},
 }
 for n, t in cmdTiles do
  local b = kit.softButton(cmdCard, cmdPad + (n - 1) * (cmdTileW + cmdGap), 36, cmdTileW, cmdTileH, t.run, t.bg, 16)
  local iconSize = t.mic and 34 or 22
  local icon
  if t.mic then
   icon = createInstance("ImageLabel", {
    Parent = b,
    BackgroundTransparency = 1,
    Image = "rbxasset://textures/ui/VoiceChat/MicLight/Unmuted0.png",
    ImageColor3 = Color3.new(1, 1, 1),
    ScaleType = Enum.ScaleType.Fit,
   })
  else
   icon = kit.icon(b, t.icon, iconSize, 0, 0, t.tint)
  end
  icon.AnchorPoint = Vector2.new(0.5, 0.5)
  icon.Position = UDim2.new(0.5, 0, 0, 24)
  icon.Size = UDim2.fromOffset(iconSize, iconSize)
  icon.ZIndex = 22
  icon:SetAttribute("NoFlex", true)
  kit.text(b, t.label, Enum.Font.GothamBold, 12, C.TEXT, 0, cmdTileH - 8 - 14, cmdTileW, 14, Enum.TextXAlignment.Center).ZIndex = 22
 end

 local profile = kit.card(deck, "Profile", "bl", 0, 0, 230, 360)
 local banner = createInstance("Frame", {
   Parent = profile,
   Name = "Banner",
   Size = UDim2.fromOffset(230, 110),
   BorderSizePixel = 0,
   ZIndex = 3,
   BackgroundColor3 = Color3.new(1, 1, 1),
 })
 local bannerFade = createInstance("UIGradient", {
   Parent = banner,
   Rotation = 90,
   Color = ColorSequence.new(Color3.fromRGB(46, 46, 50), Color3.fromRGB(16, 16, 18)),
   Transparency = NumberSequence.new(0, 1),
 })
 bannerFade:SetAttribute("NvTintFull", true)
 if _G._nv_glassParts then
  _G._nv_glassParts[bannerFade] = false
  if _G._nv_paintGlass then _G._nv_paintGlass(bannerFade, false) end
 end
 local face = createInstance("ImageLabel", {
   Parent = profile,
   Position = UDim2.fromOffset(18, 70),
   Size = UDim2.fromOffset(76, 76),
   BackgroundColor3 = Color3.fromRGB(40, 40, 44),
   BorderSizePixel = 0,
   ZIndex = 21,
 })
 _G._nv_setThumb(face, lp.UserId, "AvatarHeadShot", 150)
 createInstance("UICorner", { Parent = face, CornerRadius = UDim.new(1, 0) })
 local faceRing = createInstance("UIStroke", { Parent = face, Color = Color3.fromRGB(12, 12, 14), Thickness = 4 })
 local function ringLayer(size, z, see)
  local f = createInstance("Frame", {
    Parent = profile,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(18 + 38, 70 + 38),
    Size = UDim2.fromOffset(size, size),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = see,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = z,
  })
  f:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(1, 0) })
  return f, createInstance("UIGradient", { Parent = f })
 end
 local ring, ringGrad = ringLayer(86, 20, 0)
 local ringKey, spin = nil, 0
 local function paintRing()
  local p, c = _G._nv_themeActive, _G._nv_themeColor
  local seq = (p and p.scene and p.scene.sky) or (p and p.look and p.look.rim)
  if not seq and typeof(c) == "Color3" then seq = ColorSequence.new(c, c:Lerp(Color3.new(1, 1, 1), 0.4)) end
  ring.Visible = seq ~= nil
  faceRing.Thickness = seq and 2 or 4
  if seq then ringGrad.Color = seq end
 end
 local ringConn
 ringConn = game:GetService("RunService").Heartbeat:Connect(function(dt)
  if not ring.Parent then ringConn:Disconnect() return end
  local key = tostring(_G._nv_themeActive and _G._nv_themeActive.name) .. tostring(_G._nv_themeColor)
  if key ~= ringKey then ringKey = key paintRing() end
  if ring.Visible and ring.AbsoluteSize.X > 0 then
   spin = (spin + dt * 40) % 360
   ringGrad.Rotation = spin
  end
 end)
 kit.text(profile, lp.DisplayName, Enum.Font.GothamBold, 18, C.TEXT, 18, 158, 194, 22)
 kit.text(profile, "@" .. lp.Name, Enum.Font.GothamMedium, 12, SUBTLE, 18, 182, 194, 16)
 local stat = {}
 for n, key in {"Friends", "Account", "Online"} do
  local x = 18 + (n - 1) * 68
  stat[key] = kit.text(profile, "", Enum.Font.GothamBold, 16, C.TEXT, x, 232, 64, 20)
  kit.text(profile, key, Enum.Font.GothamMedium, 11, SUBTLE, x, 254, 64, 14)
 end
 local ageDays = tonumber(lp.AccountAge) or 0
 stat.Account.Text = ageDays >= 365 and (math.floor(ageDays / 365) .. "y") or (ageDays .. "d")
 stat.Friends.Text = "..."; stat.Online.Text = "..."
 local rule = createInstance("Frame", {
   Parent = profile,
   Position = UDim2.fromOffset(18, 288),
   Size = UDim2.fromOffset(194, 1),
   BorderSizePixel = 0,
   BackgroundColor3 = Color3.new(1, 1, 1),
   BackgroundTransparency = 0.93,
   ZIndex = 20,
 })
 kit.text(profile, os.date("Joined Roblox in %B %Y", os.time() - ageDays * 86400), Enum.Font.GothamMedium, 11, SUBTLE, 18, 304, 194, 14)
 kit.text(profile, "Account " .. (ageDays >= 365 and (math.floor(ageDays / 365) .. " years") or (ageDays .. " days")) .. " old", Enum.Font.GothamMedium, 11, SUBTLE, 18, 324, 194, 14)

 local quick = kit.card(deck, "Quick", "bl", 244, 0, 260, 173)
 kit.text(quick, "Quick actions", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 200, 18)
 kit.icon(quick, "flash", 16, 260 - 18 - 16, 17, SUBTLE)
 local tiles = {
  {"Cmds", "apps", Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255), function() _nvL.setActiveTab(2, true) end},
  {"Scripts", "code", Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255), function() _nvL.setActiveTab(5, true) end},
  {"Discord", "discord", Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186), function()
   pcall(function() (setclipboard or toclipboard)("https://discord.gg/prismsoftworks") end)
   if _nvL.notify then _nvL.notify("Discord", "Invite link copied", 4) end
  end},
 }
 for n, t in tiles do
  local b = kit.softButton(quick, 18 + (n - 1) * 78, 46, 68, 109, t[5], t[3], 18)
  kit.icon(b, t[2], 20, 12, 14, t[4]).ZIndex = 22
  kit.text(b, t[1], Enum.Font.GothamBold, 13, C.TEXT, 12, 109 - 14 - 16, 52, 16).ZIndex = 22
 end

 local music = kit.card(deck, "NowPlaying", "bl", 244, 187, 260, 173)
 kit.text(music, "Now playing", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 200, 18)
 kit.icon(music, "note", 16, 260 - 18 - 16, 17, SUBTLE)
 local cover = createInstance("ImageLabel", {
   Parent = music,
   Position = UDim2.fromOffset(18, 46),
   Size = UDim2.fromOffset(56, 56),
   ScaleType = Enum.ScaleType.Crop,
   BackgroundColor3 = Color3.fromRGB(40, 40, 44),
   BorderSizePixel = 0,
   ZIndex = 20,
 })
 createInstance("UICorner", { Parent = cover, CornerRadius = UDim.new(0, 12) })
 local coverMark = kit.icon(cover, "note", 22, 17, 17, SUBTLE)
 local songTitle = kit.text(music, "Nothing playing", Enum.Font.GothamBold, 14, C.TEXT, 86, 54, 156, 18)
 local songArtist = kit.text(music, "Pick a song from your library", Enum.Font.GothamMedium, 12, SUBTLE, 86, 73, 156, 16)
 local playIcon
 local controls = {}
 for n, spec in {{"previous", function() if _G._nv_mp3Prev then pcall(_G._nv_mp3Prev) end end},
   {"play", function()
    if _G._nv_mp3Toggle and (tonumber(_G._nv_mp3NowIndex) or 0) > 0 then pcall(_G._nv_mp3Toggle) else _nvL.setActiveTab(4, true) end
   end},
   {"next", function() if _G._nv_mp3Next then pcall(_G._nv_mp3Next) end end}} do
  local main = n == 2
  local size = main and 40 or 34
  local x = ({64, 110, 162})[n]
  local b = kit.softButton(music, x, 173 - 18 - 20 - size / 2, size, size, spec[2],
   main and Color3.fromRGB(242, 242, 244) or nil, size / 2)
  local isz = main and 16 or 14
  local i = kit.icon(b, spec[1], isz, (size - isz) / 2, (size - isz) / 2, main and Color3.fromRGB(18, 18, 20) or C.TEXT)
  i.ZIndex = 22
  if main then playIcon = i end
  controls[n] = b
 end
 local function splitName(name)
  name = tostring(name or ""):gsub("%.%w+$", "")
  local artist, song = name:match("^(.-)%s+%-%s+(.+)$")
  if artist and artist ~= "" then return song, artist end
  return name, ""
 end
 local function refreshMusic()
  local idx = tonumber(_G._nv_mp3NowIndex) or 0
  local name = idx > 0 and _G._nv_mp3NowName or nil
  local playing = _G._nv_mp3IsPlaying == true
  if name then
   local song, artist = splitName(name)
   songTitle.Text = song
   songArtist.Text = artist ~= "" and artist or (playing and "Playing" or "Paused")
   local art
   if type(_G._nv_musicTrackArt) == "function" then
    local ok, out = pcall(_G._nv_musicTrackArt, idx)
    if ok and type(out) == "string" and out ~= "" then art = out end
   end
   cover.Image = art or ""; coverMark.Visible = art == nil
  else
   songTitle.Text = "Nothing playing"; songArtist.Text = "Pick a song from your library"
   cover.Image = ""; coverMark.Visible = true
  end
  _G._nv_lazyFluent(playIcon, playing and "pause" or "play")
  controls[1].Visible = name ~= nil; controls[3].Visible = name ~= nil
 end

 local gameCard = kit.card(deck, "Game", "br", 314, 0, 230, 360)
 local shot = createInstance("ImageLabel", {
   Parent = gameCard,
   Name = "Thumbnail",
   Position = UDim2.fromScale(0, 0),
   Size = UDim2.fromScale(1, 128 / 360),
   BorderSizePixel = 0,
   ZIndex = 3,
   BackgroundColor3 = Color3.fromRGB(30, 30, 33),
   ScaleType = Enum.ScaleType.Crop,
   Image = "rbxthumb://type=Asset&id=" .. game.PlaceId .. "&w=768&h=432",
 })
 shot:SetAttribute("NoFlex", true)
 local shotFade = createInstance("UIGradient", {
   Parent = shot,
   Rotation = 90,
   Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.15), NumberSequenceKeypoint.new(1, 1)}),
 })
 local gameIcon = createInstance("ImageLabel", {
   Parent = gameCard,
   Position = UDim2.fromScale(18 / 230, 96 / 360),
   Size = UDim2.fromOffset(52, 52),
   ZIndex = 21,
   BackgroundColor3 = Color3.fromRGB(40, 40, 44),
   BorderSizePixel = 0,
   Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150",
 })
 createInstance("UICorner", { Parent = gameIcon, CornerRadius = UDim.new(0, 14) })
 local iconRing = createInstance("UIStroke", { Parent = gameIcon, Color = Color3.fromRGB(12, 12, 14), Thickness = 3 })
 local gameName = kit.text(gameCard, "This game", Enum.Font.GothamBold, 16, C.TEXT, 18, 158, 194, 20)
 local gameBy = kit.text(gameCard, "", Enum.Font.GothamMedium, 12, SUBTLE, 18, 180, 194, 16)
 gameName.Position = UDim2.fromScale(18 / 230, 158 / 360)
 gameBy.Position = UDim2.fromScale(18 / 230, 180 / 360)
 task.spawn(function()
  local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
  if ok and type(info) == "table" then
   gameName.Text = tostring(info.Name or "This game")
   local creator = type(info.Creator) == "table" and info.Creator.Name
   gameBy.Text = creator and ("By " .. tostring(creator)) or ""
  end
 end)
 local function copyButton(label, iconName, x, w, value)
  local b = kit.softButton(gameCard, x, 252, w, 32, function()
   pcall(function() (setclipboard or toclipboard)(value()) end)
   if _nvL.notify then _nvL.notify(label, "Copied", 3) end
  end)
  b.Position = UDim2.fromScale(x / 230, 252 / 360)
  kit.icon(b, iconName, 14, 12, 9, C.TEXT).ZIndex = 22
  kit.text(b, label, Enum.Font.GothamBold, 12, C.TEXT, 32, 0, w - 38, 32).ZIndex = 22
 end
 local placeLine = kit.text(gameCard, "Place " .. game.PlaceId, Enum.Font.GothamMedium, 12, C.SUB, 18, 214, 194, 16)
 placeLine.Position = UDim2.fromScale(18 / 230, 214 / 360)
 copyButton("Copy link", "link", 18, 94, function() return "https://www.roblox.com/games/" .. game.PlaceId end)
 copyButton("Job ID", "copy", 118, 94, function() return game.JobId end)

 local server = kit.card(deck, "Server", "br", 0, 187, 300, 173)
 kit.header(server, "This server", "server")
 local sv = {}
 for n, key in {"Players", "Ping", "Uptime"} do
  local x = 18 + (n - 1) * 94
  sv[key] = kit.text(server, "", Enum.Font.GothamBold, 20, C.TEXT, x, 44, 90, 24)
  kit.text(server, key, Enum.Font.GothamMedium, 11, SUBTLE, x, 68, 90, 14)
 end
 local function chip(parent, label, iconName, x, w, onClick)
  local b = kit.softButton(parent, x, 97, w, 30, onClick)
  kit.icon(b, iconName, 14, 12, 8, C.TEXT).ZIndex = 22
  kit.text(b, label, Enum.Font.GothamBold, 12, C.TEXT, 32, 0, w - 38, 30).ZIndex = 22
 end
 chip(server, "Rejoin", "rejoin", 18, 124, function() kit.run("rejoin") end)
 chip(server, "Server hop", "hop", 150, 132, function() kit.run("serverhop") end)

 local friends = kit.card(deck, "Friends", "br", 0, 0, 300, 173)
 kit.text(friends, "Friends online", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 200, 18)
 local friendCount = kit.text(friends, "", Enum.Font.GothamBold, 14, SUBTLE, 200, 16, 82, 18, Enum.TextXAlignment.Right)
 local faces = {}
 for n = 1, 6 do
  local f = createInstance("ImageLabel", {
    Parent = friends,
    Position = UDim2.fromOffset(18 + (n - 1) * 27, 48),
    Size = UDim2.fromOffset(36, 36),
    BackgroundColor3 = Color3.fromRGB(40, 40, 44),
    BorderSizePixel = 0,
    ZIndex = 20 + (7 - n),
    Visible = false,
  })
  createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(1, 0) })
  local ring = createInstance("UIStroke", { Parent = f, Color = Color3.fromRGB(14, 14, 16), Thickness = 3 })
  faces[n] = f
 end
 local more = kit.text(friends, "", Enum.Font.GothamBold, 12, SUBTLE, 0, 48, 70, 36)
 local friendLine = kit.text(friends, "Looking for your friends", Enum.Font.GothamMedium, 12, C.SUB, 18, 104, 264, 16)

 local function uptime(sec)
  sec = math.floor(sec or 0)
  if sec >= 3600 then return string.format("%dh %dm", sec // 3600, (sec % 3600) // 60) end
  return string.format("%dm", math.max(1, sec // 60))
 end
 local function ping()
  local ok, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
  if ok and tonumber(v) then return math.floor(v + 0.5) end
  local ok2, p = pcall(function() return lp:GetNetworkPing() end)
  return ok2 and math.floor(p * 1000 + 0.5) or 0
 end
 local friendsAt, totalAsked = -1e9, false
 local function loadFriends()
  if os.clock() - friendsAt < 30 then return end
  friendsAt = os.clock()
  task.spawn(function()
   local ok, list = pcall(function() return lp:GetFriendsOnline(50) end)
   if not ok or type(list) ~= "table" then friendLine.Text = "Friends could not be loaded"; return end
   local here = 0
   for _, f in list do if f.PlaceId == game.PlaceId then here += 1 end end
   for n, f in faces do
    local friend = list[n]
    f.Visible = friend ~= nil
    if friend then f.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(friend.VisitorId) .. "&w=48&h=48" end
   end
   local shown = math.min(#list, #faces)
   more.Position = UDim2.fromOffset(18 + math.max(shown - 1, 0) * 27 + 36 + 10, 48)
   more.Text = #list > #faces and ("+" .. (#list - #faces)) or ""
   friendCount.Text = tostring(#list)
   stat.Online.Text = tostring(#list)
   if #list == 0 then friendLine.Text = "No friends online right now"
   elseif here == 0 then friendLine.Text = "None of them are in this game"
   else friendLine.Text = here .. (here == 1 and " of them is" or " of them are") .. " playing this game" end
  end)
  if totalAsked then return end
  totalAsked = true
  task.spawn(function()
   local count = 0
   local ok = pcall(function()
    local pages = players:GetFriendsAsync(lp.UserId)
    while true do
     count += #pages:GetCurrentPage()
     if pages.IsFinished then break end
     pages:AdvanceToNextPageAsync()
    end
   end)
   stat.Friends.Text = ok and tostring(count) or "0"
  end)
 end
 local function tick()
  sv.Players.Text = #players:GetPlayers() .. "/" .. players.MaxPlayers
  sv.Ping.Text = ping() .. "ms"
  sv.Uptime.Text = uptime(workspace.DistributedGameTime)
 end
 pill.deckRefresh[1] = function() pcall(tick); pcall(refreshMusic); loadFriends() end
 task.spawn(function()
  while wrapSg.Parent do
   if pill.deckMode == 1 then pcall(tick); pcall(refreshMusic) end
   task.wait(0.5)
  end
 end)
end
