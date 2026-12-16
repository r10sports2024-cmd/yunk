return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local tween = env.tween
 local kit = _G._nv_kit
 if not (kit and _G._nv_decks) then return end
 local function build()
 local SUBTLE = kit.SUBTLE
 local WHITE, INK, PLAIN = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20), Color3.new(1, 1, 1)
 local TEAL, TEAL_INK = Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)
 local BLUE, BLUE_INK = Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)
 local PURPLE, PURPLE_INK = Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)
local SP_GREEN, SP_GREEN_INK = Color3.fromRGB(12, 48, 28), Color3.fromRGB(46, 214, 120)
 local quick = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local slideInfo = TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local textService = game:GetService("TextService")
 local uis = game:GetService("UserInputService")
 local deck = {}
 _G._nv_decks[4] = deck
 local _, subtitle = kit.title(deck, "Music", "Loading your music")
 local ui = {}
 local st = {seg = "library", view = "list", query = "", art = {}, miss = {}, asked = {}, dirty = true}

 local function api()
  local a = _G._nv_mp3Api
  return type(a) == "table" and a or nil
 end
 local function setIcon(img, name)
  if img:GetAttribute("Icon") == name then return end
  img:SetAttribute("Icon", name)
  _G._nv_lazyFluent(img, name)
 end
 local function say(text) if _nvL.notify then pcall(_nvL.notify, "Music", text, 3) end end
 local function splitName(name)
  name = tostring(name or "")
  local artist, title = name:match("^%s*(.-)%s+%-%s+(.+)%s*$")
  if artist and artist ~= "" and title ~= "" then return title, artist end
  return name, ""
 end
 local function fmt(s)
  s = math.max(0, math.floor(tonumber(s) or 0))
  return string.format("%d:%02d", s // 60, s % 60)
 end
 local function artFor(name, idx)
  if type(name) ~= "string" then return nil end
  local hit = st.art[name]
  if hit then return hit end
  local miss = st.miss[name]
  if miss and os.clock() - miss < 8 then return nil end
  local a = api()
  local list = a and a.tracks() or {}
  if not (idx and list[idx] and list[idx].name == name) then
   idx = nil
   for i, t in list do if t.name == name then idx = i; break end end
  end
  local ok, asset = false, nil
  if idx and _G._nv_musicTrackArt then ok, asset = pcall(_G._nv_musicTrackArt, idx) end
  if ok and type(asset) == "string" and asset ~= "" then st.art[name] = asset; return asset end
  st.miss[name] = os.clock()
  return nil
 end
 local function fetchArt(name)
  if type(name) ~= "string" or st.asked[name] or type(_G._nv_mp3EnsureArt) ~= "function" then return end
  st.asked[name] = true
  pcall(_G._nv_mp3EnsureArt, name, function(asset)
   if type(asset) == "string" and asset ~= "" then st.art[name] = asset end
   st.miss[name] = nil; st.dirty = true
  end)
 end
 local function iconButton(parent, name, size, x, y, box, onClick)
  local b = createInstance("TextButton", {
    Parent = parent,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(box, box),
    ZIndex = 21,
  })
  b:SetAttribute("Rest", C.SUB)
  local i = kit.icon(b, name, size, (box - size) / 2, (box - size) / 2, C.SUB); i.ZIndex = 22
  b.MouseEnter:Connect(function() tween(i, quick, {ImageColor3 = PLAIN}) end)
  b.MouseLeave:Connect(function() tween(i, quick, {ImageColor3 = b:GetAttribute("Rest") or C.SUB}) end)
  if _G._nv_pressable then pcall(_G._nv_pressable, b, 0.86) end
  if onClick then b.Activated:Connect(onClick) end
  return b, i
 end
 local function round(obj, r) createInstance("UICorner", { Parent = obj, CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) }) end

 do
  local W = 214
  local card = kit.card(deck, "Volume", "tr", 0, 0, W, 46)
  local icon = kit.icon(card, "speaker", 18, 16, 14, C.TEXT)
  local muteBtn = createInstance("TextButton", {
    Parent = card,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(6, 6),
    Size = UDim2.fromOffset(36, 34),
    ZIndex = 23,
  })
  local percent = kit.text(card, "50%", Enum.Font.GothamBold, 12, SUBTLE, W - 16 - 38, 0, 38, 46, Enum.TextXAlignment.Right)
  local TX, TW = 48, W - 48 - 38 - 16 - 12
  local track = createInstance("Frame", {
    Parent = card,
    Position = UDim2.fromOffset(TX, 21),
    Size = UDim2.fromOffset(TW, 4),
    BackgroundColor3 = Color3.fromRGB(64, 64, 68),
    BorderSizePixel = 0,
    ZIndex = 20,
  }); round(track)
  local fill = createInstance("Frame", {
    Parent = track,
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(0.5, 1),
    ZIndex = 21,
  }); round(fill)
  local knob = createInstance("Frame", {
    Parent = track,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(12, 12),
    BackgroundColor3 = PLAIN,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 22,
  }); round(knob)
  local hit = createInstance("TextButton", {
    Parent = card,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(TX - 6, 0),
    Size = UDim2.fromOffset(TW + 12, 46),
    ZIndex = 23,
  })
  local dragging, hovering, lastOn = false, false, 0.5
  local function current()
   local a = api()
   local spot = a and ((a.spotify and a.spotify()) or (a.apple and a.apple()))
   if not spot and _cs and type(_cs._mp3Vol) == "number" then return math.clamp(_cs._mp3Vol, 0, 1) end
   local s = a and a.sound()
   return s and s.Volume or 0.5
  end
  local function show(rel)
   fill.Size = UDim2.fromScale(rel, 1); knob.Position = UDim2.fromScale(rel, 0.5)
   local p = tostring(math.floor(rel * 100 + 0.5)) .. "%"
   if percent.Text ~= p then percent.Text = p end
   setIcon(icon, rel <= 0.001 and "mute" or "speaker")
  end
  local function apply(rel)
   rel = math.clamp(rel, 0, 1)
   local a = api()
   local s = a and a.sound()
   if s then s.Volume = rel end
   if not (a and ((a.spotify and a.spotify()) or (a.apple and a.apple()))) then
    if _cs then _cs._mp3Vol = rel end
    if _G._nv_mp3VolSlider then pcall(_G._nv_mp3VolSlider.setValue, math.floor(rel * 100 + 0.5)) end
   end
   if rel > 0.001 then lastOn = rel end
   show(rel)
  end
  local function at(x) if track.AbsoluteSize.X > 0 then apply((x - track.AbsolutePosition.X) / track.AbsoluteSize.X) end end
  local function knobShown() tween(knob, quick, {BackgroundTransparency = (dragging or hovering) and 0 or 1}) end
  hit.InputBegan:Connect(function(input)
   if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    dragging = true; at(input.Position.X); knobShown()
   end
  end)
  uis.InputChanged:Connect(function(input)
   if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then at(input.Position.X) end
  end)
  uis.InputEnded:Connect(function(input)
   if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then dragging = false; knobShown() end
  end)
  hit.MouseEnter:Connect(function() hovering = true; knobShown() end)
  hit.MouseLeave:Connect(function() hovering = false; knobShown() end)
  muteBtn.MouseEnter:Connect(function() tween(icon, quick, {ImageColor3 = PLAIN}) end)
  muteBtn.MouseLeave:Connect(function() tween(icon, quick, {ImageColor3 = C.TEXT}) end)
  ui.toggleMute = function()
   if current() > 0.001 then apply(0) else apply(lastOn > 0.001 and lastOn or 0.5) end
  end
  muteBtn.Activated:Connect(ui.toggleMute)
  ui.syncVolume = function()
   if not dragging then show(current()) end
  end
  show(current())
 end

 do
  local W, H = 520, 360
  local card = kit.card(deck, "NowPlaying", "bl", 0, 0, W, H, false, true)
  local SL, SX, SY, DISC, OUT = 200, 18, 18, 190, 68
  local home = UDim2.fromOffset(SX + SL / 2, SY + SL / 2)
  local disc = createInstance("Frame", { Parent = card })
  disc:SetAttribute("NoFlex", true)
  disc.Name = "Vinyl"; disc.AnchorPoint = Vector2.new(0.5, 0.5); disc.Position = home; disc.Size = UDim2.fromOffset(DISC, DISC)
  disc.BackgroundColor3 = Color3.fromRGB(17, 17, 19); disc.BorderSizePixel = 0; disc.ZIndex = 16; round(disc)
  local rim = createInstance("UIStroke", {
    Parent = disc,
    Color = PLAIN,
    Transparency = 0.88,
    Thickness = 1,
  })
  for k = 1, 5 do
   local ring = createInstance("Frame", { Parent = disc })
   local s = 0.88 - (k - 1) * 0.09
   ring.Name = "Groove"; ring.AnchorPoint = Vector2.new(0.5, 0.5); ring.Position = UDim2.fromScale(0.5, 0.5)
   ring.Size = UDim2.fromScale(s, s); ring.BackgroundTransparency = 1; ring.ZIndex = 16; round(ring)
   local line = createInstance("UIStroke", {
     Parent = ring,
     Color = PLAIN,
     Thickness = 1,
     Transparency = k % 2 == 0 and 0.95 or 0.92,
   })
  end
  local label = createInstance("ImageLabel", {
    Parent = disc,
    Name = "Label",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.36, 0.36),
    BackgroundColor3 = Color3.fromRGB(58, 58, 64),
    BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop,
    Image = "",
    ZIndex = 17,
  }); round(label)
  local hole = createInstance("Frame", {
    Parent = disc,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(8, 8),
    BackgroundColor3 = Color3.fromRGB(12, 12, 14),
    BorderSizePixel = 0,
    ZIndex = 18,
  }); round(hole)
  local sheen = createInstance("Frame", { Parent = card })
  sheen:SetAttribute("NoFlex", true)
  sheen.Name = "VinylSheen"; sheen.AnchorPoint = Vector2.new(0.5, 0.5); sheen.Position = home; sheen.Size = disc.Size
  sheen.BackgroundColor3 = PLAIN; sheen.BackgroundTransparency = 0.5; sheen.BorderSizePixel = 0; sheen.ZIndex = 17; round(sheen)
  local gloss = createInstance("UIGradient", {
    Parent = sheen,
    Rotation = 35,
    Transparency = NumberSequence.new({
   NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.38, 1), NumberSequenceKeypoint.new(0.5, 0.88),
   NumberSequenceKeypoint.new(0.62, 1), NumberSequenceKeypoint.new(1, 1),
  }),
  })
  local sleeve = createInstance("Frame", { Parent = card })
  sleeve:SetAttribute("NoFlex", true)
  sleeve.Name = "Sleeve"; sleeve.Position = UDim2.fromOffset(SX, SY); sleeve.Size = UDim2.fromOffset(SL, SL)
  sleeve.BackgroundColor3 = Color3.fromRGB(38, 38, 42); sleeve.BorderSizePixel = 0; sleeve.ZIndex = 19; round(sleeve, 16)
  local edge = createInstance("UIStroke", {
    Parent = sleeve,
    Color = PLAIN,
    Transparency = 0.9,
    Thickness = 1,
  })
  local noteIcon = kit.icon(sleeve, "note", 44, (SL - 44) / 2, (SL - 44) / 2, SUBTLE); noteIcon.ZIndex = 20
  local cover = createInstance("ImageLabel", {
    Parent = sleeve,
    Name = "Cover",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ScaleType = Enum.ScaleType.Crop,
    Image = "",
    ZIndex = 21,
  }); round(cover, 16)

  local X = SX + SL / 2 + OUT + DISC / 2 + 16
  local CW = W - X - 18
  local title = kit.text(card, "Nothing playing", Enum.Font.GothamBold, 18, C.TEXT, X, 22, CW, 24)
  local artist = kit.text(card, "", Enum.Font.GothamMedium, 12, SUBTLE, X, 48, CW, 16)
  local bar = createInstance("Frame", {
    Parent = card,
    Position = UDim2.fromOffset(X, 96),
    Size = UDim2.fromOffset(CW, 4),
    BackgroundColor3 = Color3.fromRGB(58, 58, 62),
    BorderSizePixel = 0,
    ZIndex = 20,
  }); round(bar)
  local fill = createInstance("Frame", {
    Parent = bar,
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(0, 1),
    ZIndex = 21,
  }); round(fill)
  local knob = createInstance("Frame", {
    Parent = bar,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0, 0.5),
    Size = UDim2.fromOffset(12, 12),
    BackgroundColor3 = PLAIN,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 22,
  }); round(knob)
  local hit = createInstance("TextButton", {
    Parent = card,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(X - 6, 82),
    Size = UDim2.fromOffset(CW + 12, 32),
    ZIndex = 23,
  })
  local elapsed = kit.text(card, "0:00", Enum.Font.GothamMedium, 11, SUBTLE, X, 106, 60, 14)
  local total = kit.text(card, "0:00", Enum.Font.GothamMedium, 11, SUBTLE, X + CW - 60, 106, 60, 14, Enum.TextXAlignment.Right)

  iconButton(card, "previous", 22, X - 8, 146, 36, function()
   if type(_G._nv_mp3Prev) == "function" then task.spawn(_G._nv_mp3Prev) end
  end)
  local play, playIcon = iconButton(card, "play", 30, X + 36, 140, 48, function()
   local a = api()
   if not a then return end
   if #a.tracks() == 0 and not (a.spotify and a.spotify()) then ui.setSeg("library"); ui.focusSearch(); return end
   if type(_G._nv_mp3Toggle) == "function" then task.spawn(_G._nv_mp3Toggle) end
  end)
  play:SetAttribute("Rest", PLAIN); playIcon.ImageColor3 = PLAIN
  iconButton(card, "next", 22, X + 92, 146, 36, function()
   if type(_G._nv_mp3Next) == "function" then task.spawn(_G._nv_mp3Next) end
  end)
  iconButton(card, "popout", 18, X + 133, 146, 36, function()
   if _G._nv_openPlayer then _G._nv_openPlayer() end
  end)
  local lyricsBtn = iconButton(card, "lyrics", 18, X + CW - 36, 146, 36, function()
   if ui.setSeg then ui.setSeg("lyrics") end
  end)
  lyricsBtn.Visible = false

  local TW, TH, TY = 113, 100, H - 18 - 100
  local function tile(n, iconName, label, onClick, tint, ink)
   local b = kit.softButton(card, 18 + (n - 1) * (TW + 10), TY, TW, TH, onClick, tint, 18)
   local i = kit.icon(b, iconName, 22, 16, 16, ink or C.TEXT); i.ZIndex = 22
   kit.text(b, label, Enum.Font.GothamBold, 14, C.TEXT, 16, TH - 52, TW - 32, 18).ZIndex = 22
   local s = kit.text(b, "", Enum.Font.GothamMedium, 11, SUBTLE, 16, TH - 30, TW - 32, 14); s.ZIndex = 22
   return b, i, s
  end
  local shuffleTile, shuffleIcon, shuffleSub = tile(1, "shuffle", "Shuffle", function()
   local a = api()
   if a then a.shuffle(not a.shuffle()); st.dirty = true; ui.paintNow() end
  end)
  local shuffleGrad = shuffleTile:FindFirstChildOfClass("UIGradient")
  local _, _, librarySub = tile(2, "search", "Library", function() ui.setSeg("library"); ui.focusSearch() end, BLUE, BLUE_INK)
  local _, _, playlistSub = tile(3, "library", "Playlists", function() ui.setSeg("playlists") end, PURPLE, PURPLE_INK)
  local _, _, spotifySub = tile(4, "headphones", "Spotify", function()
   if _G._nv_openSpotify then pcall(_G._nv_openSpotify) end
  end, SP_GREEN, SP_GREEN_INK)

  local dragging, hovering, dragRel = false, false, 0
  local function relAt(x) return math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1) end
  local function seekTo(rel)
   local a = api()
   local s = a and a.sound()
   if s and a.index() > 0 and (s.TimeLength or 0) > 0 then a.seek(rel * s.TimeLength) end
  end
  local function knobShown() tween(knob, quick, {BackgroundTransparency = (dragging or hovering) and 0 or 1}) end
  hit.InputBegan:Connect(function(input)
   if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    dragging = true; dragRel = relAt(input.Position.X); knobShown()
   end
  end)
  uis.InputChanged:Connect(function(input)
   if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
    dragRel = relAt(input.Position.X)
   end
  end)
  uis.InputEnded:Connect(function(input)
   if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
    seekTo(dragRel)
    dragging = false; knobShown()
   end
  end)
  hit.MouseEnter:Connect(function() hovering = true; knobShown() end)
  hit.MouseLeave:Connect(function() hovering = false; knobShown() end)

  local spin, out = 0, false
  ui._vinylRel = -1
  ui.frameNow = function(dt)
   local a = api()
   if _G._nv_mp3IsPlaying == true then
    spin = (spin + dt * 90) % 360
    disc.Rotation = spin
   end
   local s = a and a.sound()
   local pos, len = 0, 0
   if s and a.index() > 0 then len = s.TimeLength or 0; pos = s.TimePosition or 0 end
   local rel = len > 0 and math.clamp(pos / len, 0, 1) or 0
   if dragging then rel = dragRel; pos = rel * len end
   if rel ~= ui._vinylRel then
    ui._vinylRel = rel
    fill.Size = UDim2.fromScale(rel, 1); knob.Position = UDim2.fromScale(rel, 0.5)
   end
   local e, t = fmt(pos), fmt(len)
   if elapsed.Text ~= e then elapsed.Text = e end
   if total.Text ~= t then total.Text = t end
  end
  ui.paintNow = function()
   local a = api()
   local list = a and a.tracks() or {}
   local idx = a and a.index() or 0
   local cur = idx > 0 and list[idx] or nil
   local spot = a and a.spotify and a.spotify()
   local apple = a and a.apple and a.apple()
   lyricsBtn.Visible = cur ~= nil or spot == true or apple == true
   if cur then
    local t, ar = splitName(cur.name)
    title.Text = t; artist.Text = ar ~= "" and ar or ((spot and "Spotify") or (apple and "Apple Music") or "Your library")
   elseif spot then
    title.Text = "Nothing playing"; artist.Text = "Play something in Spotify to see it here"
   elseif apple then
    title.Text = "Nothing playing"; artist.Text = "Play something in Apple Music to see it here"
   elseif not a then
    title.Text = "Nothing playing"; artist.Text = "Getting the player ready"
   elseif #list == 0 then
    title.Text = "No songs yet"; artist.Text = "Search SoundCloud in Library to add some"
   else
    title.Text = "Nothing playing"; artist.Text = "Press play to start your library"
   end
   setIcon(playIcon, _G._nv_mp3IsPlaying == true and "pause" or "play")
   local shuffled = a and a.shuffle() or false
   if shuffleTile:GetAttribute("On") ~= shuffled then
    shuffleTile:SetAttribute("On", shuffled)
    shuffleTile.BackgroundColor3 = shuffled and TEAL or PLAIN
    if shuffleGrad then shuffleGrad.Enabled = not shuffled end
    shuffleIcon.ImageColor3 = shuffled and TEAL_INK or C.TEXT
    shuffleSub.Text = shuffled and "On" or "Off"
   end
   local songs, pls = a and #a.library() or 0, a and #a.playlists() or 0
   local l = a and (songs == 1 and "1 song" or (songs .. " songs")) or "Loading"
   local p = a and (pls == 1 and "1 playlist" or (pls .. " playlists")) or "Loading"
   if librarySub.Text ~= l then librarySub.Text = l end
   if playlistSub.Text ~= p then playlistSub.Text = p end
   local sp = _G._nv_spotify
   local spOn = sp and sp.connected() and not sp.needsReconnect()
   local spSub = spOn and ((_G._nv_musicSpotify == true) and "Active" or "Connected") or "Connect"
   if spotifySub.Text ~= spSub then spotifySub.Text = spSub end
   local asset = cur and artFor(cur.name, idx) or nil
   if cur and not asset then fetchArt(cur.name) end
   if cover.Image ~= (asset or "") then cover.Image = asset or ""; label.Image = asset or "" end
   noteIcon.Visible = asset == nil
   local want = cur ~= nil
   if want ~= out then
    out = want
    local goal = UDim2.fromOffset(SX + SL / 2 + (want and OUT or 0), SY + SL / 2)
    tween(disc, slideInfo, {Position = goal}); tween(sheen, slideInfo, {Position = goal})
   end
  end
 end

 do
  local W, H = 330, 360
  local card = kit.card(deck, "Queue", "br", 0, 0, W, H)
  local chips, chipOrder = {}, {}
  do
   for _, s in {{"next", "Up next"}, {"library", "Library"}, {"playlists", "Playlists"}, {"lyrics", "Lyrics"}} do
    local w = textService:GetTextSize(s[2], 12, Enum.Font.GothamBold, Vector2.new(200, 30)).X + 22
    local b = kit.softButton(card, 0, 14, w, 30, function() ui.setSeg(s[1]) end, nil, 15, true)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b:SetAttribute("NoFlex", true)
    local l = kit.text(b, s[2], Enum.Font.GothamBold, 12, C.TEXT, 0, 0, w, 30, Enum.TextXAlignment.Center); l.ZIndex = 22
    l.Size = UDim2.fromScale(1, 1)
    local held = false
    b.MouseButton1Down:Connect(function()
     held = true
     tween(b, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(w - 4, 28)})
    end)
    local function release()
     if not held then return end
     held = false
     tween(b, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(w, 30)})
    end
    b.MouseButton1Up:Connect(release)
    b.MouseLeave:Connect(release)
    chips[s[1]] = {button = b, label = l, w = w}
    chipOrder[#chipOrder + 1] = s[1]
   end
  end
  local function layoutChips()
   local shown, total = {}, 0
   for _, key in chipOrder do
    local c = chips[key]
    if c.button.Visible then
     total += c.w + (#shown > 0 and 6 or 0)
     shown[#shown + 1] = c
    end
   end
   local x = math.floor(((st.cw or W) - total) / 2 + 0.5)
   for _, c in shown do
    local p = UDim2.fromOffset(x + c.w / 2, 29)
    if c.button.Position ~= p then c.button.Position = p end
    x += c.w + 6
   end
  end
  local function spMode()
   local a = api()
   return a ~= nil and a.spotify ~= nil and a.spotify() == true
  end
  ui.spMode = spMode
  local function lyricsMode()
   local a = api()
   return a ~= nil
  end
  ui.paintChips = function()
   local spot = lyricsMode()
   chips.lyrics.button.Visible = spot
   if not spot and st.seg == "lyrics" then st.seg = "next" end
   for key, c in chips do
    local on = key == st.seg
    c.button.BackgroundColor3 = on and WHITE or PLAIN
    local g = c.button:FindFirstChildOfClass("UIGradient"); if g then g.Enabled = not on end
    c.label.TextColor3 = on and INK or C.TEXT
   end
   layoutChips()
  end

  local FW = W - 28
  local field = kit.softButton(card, 14, 56, FW, 34, nil, nil, 17, true)
  field.Name = "Field"
  local fieldIcon = kit.icon(field, "search", 14, 13, 10, SUBTLE)
  local back = iconButton(field, "back", 14, 4, 3, 28, function()
   if spMode() and st.seg == "playlists" then
    st.spPl = nil
    ui.applyField(); st.dirty = true
    return
   end
   st.view = st.view == "add" and "detail" or "list"
   ui.applyField(); st.dirty = true
  end)
  local box = createInstance("TextBox", {
    Parent = field,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = C.TEXT,
    PlaceholderColor3 = Color3.fromRGB(118, 118, 124),
    Text = "",
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.fromOffset(34, 0),
    Size = UDim2.fromOffset(FW - 46, 34),
    ZIndex = 21,
  })
  local fieldLabel = kit.text(field, "", Enum.Font.GothamBold, 12, C.TEXT, 34, 0, FW - 70, 34)
  local act1 = kit.softButton(field, FW - 3 - 28 - 32, 3, 28, 28, nil, nil, 14)
  local act1Icon = kit.icon(act1, "play", 12, 8, 8, C.TEXT); act1Icon.ZIndex = 22
  local act2 = kit.softButton(field, FW - 3 - 28, 3, 28, 28, nil, nil, 14)
  local act2Icon = kit.icon(act2, "add", 12, 8, 8, C.TEXT); act2Icon.ZIndex = 22

  local list = createInstance("ScrollingFrame", {
    Parent = card,
    Name = "QueueList",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(6, 98),
    Size = UDim2.fromOffset(W - 12, H - 98 - 6),
    ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 20,
  })
  local layout = createInstance("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder })
  local listPad = createInstance("UIPadding", { Parent = list, PaddingBottom = UDim.new(0, 6) })
  local empty = kit.text(card, "", Enum.Font.GothamMedium, 12, SUBTLE, 20, 108, W - 40, 80)
  empty.TextWrapped = true; empty.TextTruncate = Enum.TextTruncate.None; empty.TextYAlignment = Enum.TextYAlignment.Top
  if _G._nv_scrollFade then pcall(_G._nv_scrollFade, list) end
  local lyrBox = createInstance("ScrollingFrame", {
    Parent = card,
    Name = "LyricsView",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(6, 54),
    Size = UDim2.fromOffset(W - 12, H - 60),
    ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Visible = false,
    ZIndex = 20,
  })
  createInstance("UIListLayout", { Parent = lyrBox, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) })
  local lyrPad = createInstance("UIPadding", { Parent = lyrBox, PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
  local lyrNote = kit.text(card, "", Enum.Font.GothamMedium, 12, SUBTLE, 20, 64, W - 40, 40)
  lyrNote.TextWrapped = true; lyrNote.TextTruncate = Enum.TextTruncate.None; lyrNote.TextYAlignment = Enum.TextYAlignment.Top; lyrNote.Visible = false
  if _G._nv_scrollFade then pcall(_G._nv_scrollFade, lyrBox) end
  local flowBox = createInstance("CanvasGroup", {
    Parent = card,
    Name = "LyricsFlow",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = true,
    Position = UDim2.fromOffset(6, 54),
    Size = UDim2.fromOffset(W - 12, H - 60),
    Visible = false,
    ZIndex = 20,
  })
  createInstance("UIGradient", {
    Parent = flowBox,
    Rotation = 90,
    Transparency = NumberSequence.new({
     NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0),
     NumberSequenceKeypoint.new(0.86, 0), NumberSequenceKeypoint.new(1, 1),
    }),
  })
  local flow = _G._nv_lyricFlow.new(flowBox, {
    font = Enum.Font.GothamBold,
    size = 18,
    color = C.TEXT,
    align = Enum.TextXAlignment.Left,
    pad = 14,
    gap = 14,
    anchor = 0.3,
    z = 21,
    scale = function() return card.AbsoluteSize.X / math.max(1, card.Size.X.Offset) end,
    onSeek = function(t)
     local a = api()
     if a then pcall(a.seek, t) end
    end,
  })
  local lyr = {labels = {}}
  local function lyrVis()
   local on = st.seg == "lyrics"
   lyrBox.Visible = on and not lyr.synced
   flowBox.Visible = on and lyr.synced == true
  end
  local function lyricsClear()
   for _, b in lyr.labels do b:Destroy() end
   lyr.labels, lyr.data, lyr.synced = {}, nil, false
   flow.set(nil)
   lyrBox.CanvasPosition = Vector2.zero
   lyrVis()
  end
  local function lyricsShow(data)
   lyricsClear()
   lyr.data = data
   if not data or #data.lines == 0 then
    lyrNote.Text = data and data.instrumental and "This song is instrumental." or "No lyrics found for this song."
    return
   end
   lyrNote.Text = ""
   if data.synced then
    flow.set(data)
    lyr.synced = true
    lyrVis()
    return
   end
   lyrPad.PaddingTop = UDim.new(0, 12)
   lyrPad.PaddingBottom = UDim.new(0, 16)
   for i, line in data.lines do
    lyr.labels[i] = createInstance("TextButton", {
      Parent = lyrBox,
      Name = "Line",
      Text = line.text ~= "" and line.text or "...",
      AutoButtonColor = false,
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Font = Enum.Font.GothamBold,
      TextSize = 14,
      TextColor3 = C.TEXT,
      TextTransparency = 0.12,
      TextWrapped = true,
      TextXAlignment = Enum.TextXAlignment.Left,
      Size = UDim2.new(1, 0, 0, 0),
      AutomaticSize = Enum.AutomaticSize.Y,
      LayoutOrder = i,
      ZIndex = 21,
    })
   end
  end
  ui.lyricsStep = function(dt)
   if st.seg ~= "lyrics" then return end
   local a = api()
   local list = a and a.tracks() or {}
   local idx = a and a.index() or 0
   local cur = idx > 0 and list[idx] or nil
   local name = cur and cur.name or nil
   if name ~= lyr.name then
    lyr.name = name
    lyricsClear()
    if not name then lyrNote.Text = "Play a song to see its lyrics here." return end
    local ly = _G._nv_lyrics
    if not ly then lyrNote.Text = "Lyrics are not available right now." return end
    lyrNote.Text = "Finding lyrics"
    local t, ar = splitName(name)
    local s = a.sound()
    ly.get(ar, t, s and s.TimeLength or 0, function(data)
     if lyr.name == name then lyricsShow(data) end
    end)
    return
   end
   if not lyr.synced then return end
   local s = a.sound()
   flow.step(dt, s and s.TimePosition or 0)
  end

  local function currentPlaylist()
   local a = api()
   return a and st.plId and a.playlistById(st.plId) or nil
  end
  local suppress = false
  local cw, ch = W, H
  for _, o in {list.Parent ~= card and list.Parent or list, lyrBox.Parent ~= card and lyrBox.Parent or lyrBox, flowBox, empty, lyrNote, box, fieldLabel, act1, act2} do
   o:SetAttribute("NoFlex", true)
  end
  local function place(top)
   st.cw = cw
   list.Position = UDim2.fromOffset(6, top); list.Size = UDim2.fromOffset(cw - 12, ch - top - 6)
   empty.Position = UDim2.fromOffset(20, top + 10); empty.Size = UDim2.fromOffset(cw - 40, 80)
   lyrBox.Position = UDim2.fromOffset(6, 54); lyrBox.Size = UDim2.fromOffset(cw - 12, ch - 60)
   flowBox.Position = lyrBox.Position; flowBox.Size = lyrBox.Size
   lyrNote.Position = UDim2.fromOffset(20, 64); lyrNote.Size = UDim2.fromOffset(cw - 40, 40)
   local fw = cw - 28
   act2.Position = UDim2.fromOffset(fw - 3 - 28, 3)
   return fw
  end
  ui.applyField = function()
   local seg, view = st.seg, st.view
   if spMode() and (seg == "library" or seg == "playlists") then
    field.Visible, list.Visible, lyrNote.Visible = true, true, false
    lyrVis()
    local FW = place(98)
    local inPl = seg == "playlists"
    back.Visible = inPl and st.spPl ~= nil
    fieldIcon.Visible = not back.Visible
    setIcon(fieldIcon, inPl and "library" or "search")
    fieldLabel.Visible = inPl
    box.Visible = not inPl
    act1.Visible = inPl and st.spPl ~= nil
    act2.Visible = false
    act1.Position = UDim2.fromOffset(FW - 3 - 28, 3)
    local right = act1.Visible and 38 or 12
    box.Size = UDim2.fromOffset(FW - 34 - right, 34); fieldLabel.Size = box.Size
    suppress = true
    if box:IsFocused() then box:ReleaseFocus() end
    if inPl then
     fieldLabel.Text = st.spPl and st.spPl.title or "Your Spotify library"
    else
     box.PlaceholderText = "Search Spotify"; box.Text = st.query
    end
    suppress = false
    return
   end
   local pl = currentPlaylist()
   if seg == "playlists" and view ~= "list" and not pl then st.view = "list"; view = "list" end
   field.Visible = seg ~= "next" and seg ~= "lyrics"
   list.Visible = seg ~= "lyrics"
   lyrVis()
   lyrNote.Visible = seg == "lyrics"
   local FW = place((seg == "next" or seg == "lyrics") and 54 or 98)
   local inPl = seg == "playlists"
   act1.Position = UDim2.fromOffset(FW - 3 - 28 - 32, 3)
   back.Visible = inPl and view ~= "list"
   fieldIcon.Visible = not back.Visible
   setIcon(fieldIcon, inPl and "library" or "search")
   fieldLabel.Visible = inPl and view == "add"
   box.Visible = not fieldLabel.Visible
   act1.Visible = inPl and view == "detail"
   act2.Visible = inPl
   setIcon(act2Icon, (view == "add" or view == "rename") and "check" or "add")
   local right = act1.Visible and 70 or (act2.Visible and 38 or 12)
   box.Size = UDim2.fromOffset(FW - 34 - right, 34); fieldLabel.Size = box.Size
   suppress = true
   if box:IsFocused() then box:ReleaseFocus() end
   if not inPl then
    box.PlaceholderText = "Search songs or SoundCloud"; box.Text = st.query
   elseif view == "list" then
    box.PlaceholderText = "New playlist name"; box.Text = ""
   elseif view == "detail" then
    box.PlaceholderText = "Playlist name"; box.Text = pl.name or ""
   elseif view == "rename" then
    box.PlaceholderText = "Rename " .. tostring(pl.name or "playlist"); box.Text = pl.name or ""
   else
    fieldLabel.Text = "Add to " .. tostring(pl.name or "playlist")
   end
   suppress = false
  end

  kit.onResize(card, function(lw, lh)
   if lw == cw and lh == ch then return end
   cw, ch = lw, lh
   ui.applyField()
   layoutChips()
   st.dirty = true
  end)
  local function runSoundCloud()
   local a = api()
   local q = st.query:match("^%s*(.-)%s*$") or ""
   if not a or q == "" or st.scBusy then return end
   st.sc, st.scBusy, st.scErr, st.dirty = {}, true, nil, true
   task.spawn(function()
    local ok, res, err = pcall(a.search, q)
    st.scBusy = false
    if ok and type(res) == "table" then st.sc = res else st.sc = {}; st.scErr = (ok and err) or "SoundCloud search failed" end
    st.dirty = true
   end)
  end
  local function createPlaylist()
   local a = api()
   if not a then return end
   local pl = a.newPlaylist(box.Text)
   st.plId, st.view = pl.id, "add"
   a.changed(); ui.applyField(); st.dirty = true
  end
  local function playPlaylist()
   if spMode() then
    if st.spPl then _G._nv_spotify.playContext(st.spPl.uri) end
    return
   end
   local a, pl = api(), currentPlaylist()
   if not (a and pl) then return end
   local found = {}
   local byName = {}
   for i, t in a.library() do byName[t.name] = byName[t.name] or i end
   for _, name in pl.songs or {} do if byName[name] then found[#found + 1] = byName[name] end end
   if #found == 0 then say("This playlist has no songs in your library yet"); return end
   a.usePlaylist(pl.id)
   local pick = a.shuffle() and found[math.random(1, #found)] or found[1]
   task.spawn(a.play, pick)
   st.dirty = true
  end
  local function beginRename(p)
   st.plId, st.view = p.id, "rename"
   ui.applyField(); st.dirty = true
   task.defer(function()
    if st.view ~= "rename" or not box.Visible then return end
    box:CaptureFocus()
    box.CursorPosition = #box.Text + 1
    box.SelectionStart = 1
   end)
  end
  st.beginRename = beginRename
  local function commitRename()
   local a, pl = api(), currentPlaylist()
   if a and pl and box.Text:match("%S") then
    local before = pl.name
    a.renamePlaylist(pl, box.Text)
    if pl.name ~= before then a.changed(); say("Renamed to " .. tostring(pl.name)) end
   end
   st.view = "list"
   ui.applyField(); st.dirty = true
  end
  act1.Activated:Connect(playPlaylist)
  act2.Activated:Connect(function()
   if st.view == "list" then createPlaylist()
   elseif st.view == "rename" then commitRename()
   else st.view = st.view == "add" and "detail" or "add"; ui.applyField(); st.dirty = true end
  end)
  box:GetPropertyChangedSignal("Text"):Connect(function()
   if suppress or st.seg ~= "library" then return end
   st.query = box.Text
   if not st.query:match("%S") then st.sc, st.scErr, st.spSearch = nil, nil, nil end
   st.dirty = true
  end)
  box.FocusLost:Connect(function(enter)
   if suppress then return end
   if st.seg == "library" then
    if enter and spMode() then
     local q = st.query:match("^%s*(.-)%s*$") or ""
     st.spSearch = q ~= "" and q or nil
     st.dirty = true
    elseif enter then
     runSoundCloud()
    end
   elseif st.seg == "playlists" and st.view == "list" then
    if enter and box.Text:match("%S") then createPlaylist() end
   elseif st.seg == "playlists" and st.view == "rename" then
    if enter then commitRename() end
   elseif st.seg == "playlists" and st.view == "detail" then
    local a, pl = api(), currentPlaylist()
    if a and pl then
     local before = pl.name
     box.Text = a.renamePlaylist(pl, box.Text)
     if pl.name ~= before then a.changed(); st.dirty = true end
    end
   end
  end)
  ui.setSeg = function(seg)
   local a = api()
   if seg == "lyrics" and not lyricsMode() then seg = "next" end
   st.seg = seg
   if st.view == "rename" then st.view = "list" end
   if seg == "library" and a then
    pcall(a.scan)
   end
   ui.paintChips(); ui.applyField(); st.dirty = true
  end
  ui.focusSearch = function()
   task.defer(function() if st.seg == "library" and box.Visible then box:CaptureFocus() end end)
  end

  local rowN = 0
  local function caption(text, trail, onTrail)
   rowN += 1
   local f = createInstance("Frame", {
     Parent = list,
     BackgroundTransparency = 1,
     Size = UDim2.fromOffset((st.cw or W) - 12, 28),
     LayoutOrder = rowN,
     ZIndex = 20,
   })
   kit.text(f, text, Enum.Font.GothamMedium, 11, SUBTLE, 10, 7, (st.cw or W) - 12 - (trail and 50 or 20), 14)
   if trail then iconButton(f, trail, 12, (st.cw or W) - 12 - 34, 2, 24, onTrail) end
  end
  local function note(text)
   rowN += 1
   local f = createInstance("Frame", {
     Parent = list,
     BackgroundTransparency = 1,
     Size = UDim2.fromOffset((st.cw or W) - 12, 28),
     LayoutOrder = rowN,
     ZIndex = 20,
   })
   local l = kit.text(f, text, Enum.Font.GothamMedium, 12, SUBTLE, 10, 4, W - 32, 20)
   l.TextWrapped = true; l.TextTruncate = Enum.TextTruncate.None; l.TextYAlignment = Enum.TextYAlignment.Top
  end
  local function row(o)
   rowN += 1
   local RW = (st.cw or W) - 12
   local r = createInstance("TextButton", {
     Parent = list,
     Text = "",
     AutoButtonColor = false,
     BorderSizePixel = 0,
     Size = UDim2.fromOffset(RW, 46),
     LayoutOrder = rowN,
     ZIndex = 20,
     BackgroundColor3 = PLAIN,
   })
   local rest = o.active and 0.93 or 1
   r.BackgroundTransparency = rest; round(r, 12)
   local thumb = createInstance("Frame", {
     Parent = r,
     Position = UDim2.fromOffset(8, 6),
     Size = UDim2.fromOffset(34, 34),
     BackgroundColor3 = Color3.fromRGB(44, 44, 48),
     BorderSizePixel = 0,
     ZIndex = 21,
   }); round(thumb, 9)
   local ic = kit.icon(thumb, o.icon or "note", 16, 9, 9, PLAIN); ic.ImageTransparency = 0.5; ic.ZIndex = 22
   if o.art then
    local img = createInstance("ImageLabel", {
      Parent = thumb,
      BackgroundTransparency = 1,
      Size = UDim2.fromScale(1, 1),
      ScaleType = Enum.ScaleType.Crop,
      Image = o.art,
      ZIndex = 23,
    }); round(img, 9)
   end
   local textW = RW - 52 - ((o.trail or o.active) and 42 or 12) - ((o.onDelete or o.onEdit) and 32 or 0)
   kit.text(r, o.title or "", Enum.Font.GothamBold, 13, o.dim and SUBTLE or C.TEXT, 52, 7, textW, 16)
   local sub = kit.text(r, o.sub or "", Enum.Font.GothamMedium, 11, SUBTLE, 52, 24, textW, 14)
   if o.trail then
    iconButton(r, o.trail, 16, RW - 40, 7, 32, function() if o.onTrail then o.onTrail(sub) end end)
   elseif o.active then
    kit.icon(r, "speaker", 14, RW - 30, 16, PLAIN)
   end
   local glyph, holder
   local pen, penHot
   if o.onEdit then
    local edit = createInstance("ImageButton", {
      Parent = r,
      Name = "Edit",
      AutoButtonColor = false,
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Size = UDim2.fromOffset(30, 30),
      Position = UDim2.fromOffset(RW - ((o.trail or o.active) and 66 or 38), 8),
      ZIndex = 24,
    })
    pen = createInstance("ImageLabel", {
      Parent = edit,
      BackgroundTransparency = 1,
      Position = UDim2.fromOffset(8, 8),
      Size = UDim2.fromOffset(14, 14),
      ScaleType = Enum.ScaleType.Fit,
      ImageColor3 = o.editing and PLAIN or C.SUB,
      ZIndex = 25,
    })
    _G._nv_setIcon(pen, "edit")
    penHot = o.editing
    edit.MouseEnter:Connect(function() tween(pen, quick, {ImageColor3 = PLAIN}) end)
    edit.MouseLeave:Connect(function() if not penHot then tween(pen, quick, {ImageColor3 = C.SUB}) end end)
    if _G._nv_pressable then pcall(_G._nv_pressable, edit, 0.86) end
    edit.Activated:Connect(function() o.onEdit() end)
   end
   local RED = Color3.fromRGB(235, 87, 87)
   if o.onDelete then
    local trash = createInstance("ImageButton", {
      Parent = r,
      Name = "Delete",
      AutoButtonColor = false,
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Size = UDim2.fromOffset(30, 30),
      Position = UDim2.fromOffset(RW - ((o.trail or o.active) and 74 or 40), 8),
      ZIndex = 24,
    })
    glyph = kit.icon(trash, "delete", 16, 7, 7, PLAIN); glyph.ZIndex = 25; glyph.ImageTransparency = 1
    local was, hint = sub.Text, nil
    trash.MouseEnter:Connect(function() tween(glyph, quick, {ImageColor3 = RED, ImageTransparency = 0}) end)
    trash.MouseLeave:Connect(function() tween(glyph, quick, {ImageColor3 = PLAIN, ImageTransparency = 0.45}) end)
    _G._nv_micro.hold(trash, {
     host = r,
     time = 2,
     alpha = 0.12,
     z = 20,
     label = sub,
     done = "Deleted",
     after = 0.35,
     onTap = function()
      local mine = {}
      hint = mine
      sub.TextColor3 = RED
      _G._nv_micro.crossfade(sub, "Hold to delete")
      task.delay(1.6, function()
       if hint ~= mine or not sub.Parent then return end
       sub.TextColor3 = SUBTLE
       _G._nv_micro.crossfade(sub, was)
      end)
     end,
     onHold = function()
      o.onDelete()
      st.dirty = true
     end,
    })
   end
   local function settle() tween(r, quick, {BackgroundColor3 = PLAIN, BackgroundTransparency = rest}) end
   r.MouseEnter:Connect(function()
    if not (holder and holder.engaged()) then tween(r, quick, {BackgroundTransparency = rest < 1 and 0.9 or 0.95}) end
    if glyph then tween(glyph, quick, {ImageTransparency = 0.45}) end
   end)
   r.MouseLeave:Connect(function()
    settle()
    if glyph then tween(glyph, quick, {ImageTransparency = 1}) end
   end)
   if o.onHold then
    holder = _G._nv_micro.hold(r, {
     time = 2,
     grace = 0.3,
     alpha = 0.12,
     z = 20,
     label = sub,
     done = "Deleted",
     after = 0.35,
     onHold = function()
      o.onHold()
      st.dirty = true
     end,
    })
   end
   r.Activated:Connect(function()
    if holder and holder.engaged() then return end
    if o.onClick then o.onClick(sub) end
   end)
   if _G._nv_pressable then pcall(_G._nv_pressable, r, 0.98) end
   return r
  end

  local function trackRow(a, t, i, extra)
   local title, artistName = splitName(t.name)
   local o = {title = title, sub = artistName ~= "" and artistName or "Your library", art = artFor(t.name, i), active = i == a.index()}
   for k, v in extra or {} do o[k] = v end
   return row(o)
  end

  local function renderNext(a)
   if a.spotify and a.spotify() then
    local q = _G._nv_spotify.queueList or {}
    caption("Up next on Spotify")
    for k = 1, math.min(#q, 30) do row({title = q[k].title, sub = q[k].artist ~= "" and q[k].artist or "Spotify"}) end
    if #q == 0 then note("Spotify has nothing queued right now.") end
    return
   end
   local tracks = a.library()
   if #tracks == 0 then
    empty.Text = "Nothing to play yet. Open Library to search SoundCloud, or drop .mp3, .ogg or .wav files into Yunk/songs."
    return
   end
   local q, idx = a.queue(), a.index()
   local pl = a.activePlaylist()
   local from = pl and tostring(pl.name) or "your library"
   caption(a.shuffle() and ("Shuffling " .. from) or ("Next from " .. from))
   local pos
   for k, v in q do if v == idx then pos = k; break end end
   local count = pos and #q - 1 or #q
   for k = 1, math.min(count, 60) do
    local qi = pos and q[((pos + k - 1) % #q) + 1] or q[k]
    local t = tracks[qi]
    if t then trackRow(a, t, qi, {onClick = function() task.spawn(a.play, qi) end}) end
   end
   if count <= 0 then note("Nothing else is queued. Pick something from Library.") end
  end

  local function renderLibrary(a)
   local tracks = a.library()
   if st.sc then
    caption("SoundCloud results", "clear", function() st.query = ""; st.sc = nil; ui.applyField(); st.dirty = true end)
    if st.scBusy then note("Searching SoundCloud"); return end
    if st.scErr then note(tostring(st.scErr)); return end
    if #st.sc == 0 then note("No results on SoundCloud"); return end
    for _, entry in st.sc do
     local secs = (tonumber(entry.duration) or 0) / 1000
     local sub = tostring(entry.artist or "SoundCloud") .. (secs > 0 and (", " .. fmt(secs)) or "")
     local function save(subLabel)
      if a.downloading() then say("Another song is still saving"); return end
      if subLabel then subLabel.Text = "Saving to your library" end
      task.spawn(a.download, entry)
     end
     row({title = tostring(entry.title or "Untitled"), sub = sub, trail = "download", onClick = save, onTrail = save})
    end
    return
   end
   local q = (st.query:match("^%s*(.-)%s*$") or ""):lower()
   if q ~= "" then
    row({title = "Search SoundCloud", sub = "For \"" .. st.query:match("^%s*(.-)%s*$") .. "\", or press Enter", icon = "search", onClick = runSoundCloud})
   end
   if #tracks == 0 then
    if q == "" then empty.Text = "No songs yet. Search SoundCloud above, or drop .mp3, .ogg or .wav files into Yunk/songs." end
    return
   end
   local shown = 0
   for i, t in tracks do
    if q == "" or tostring(t.name):lower():find(q, 1, true) then
     shown += 1
     local name = t.name
     trackRow(a, t, i, {
      onClick = function()
       a.usePlaylist(a.playlistFor(name))
       task.spawn(a.play, i)
      end,
      onDelete = function()
       for k, other in a.library() do
        if other.name == name then
         local gone = a.deleteTrack(k)
         st.art[name] = nil
         say(gone == false and ("Could not delete " .. name) or ("Deleted " .. name))
         break
        end
       end
      end,
     })
    end
   end
   if shown == 0 and q ~= "" then caption("No songs in your library match") end
  end

  local function renderPlaylists(a)
   local pls = a.playlists()
   local tracks = a.library()
   local byName = {}
   for i, t in tracks do byName[t.name] = byName[t.name] or i end
   local active = a.activePlaylist()
   local pl = currentPlaylist()
   if st.view == "list" or st.view == "rename" or not pl then
    if #pls == 0 then empty.Text = "No playlists yet. Name one above and press Enter to create it."; return end
    for _, p in pls do
     local n = #(p.songs or {})
     local art
     for k, name in p.songs or {} do
      if k > 4 then break end
      art = byName[name] and artFor(name, byName[name])
      if art then break end
     end
     local playing = active and active.id == p.id
     row({title = tostring(p.name), sub = (n == 1 and "1 song" or (n .. " songs")) .. (playing and ", playing" or ""),
      icon = "library", art = art, active = playing,
      onClick = function() st.plId, st.view = p.id, "detail"; ui.applyField(); st.dirty = true end,
      editing = st.view == "rename" and st.plId == p.id,
      onEdit = function() st.beginRename(p) end,
      onHold = function() a.deletePlaylist(p); a.changed(); say("Deleted " .. tostring(p.name)) end})
    end
    caption(st.view == "rename" and "Type a new name and press Enter" or "Hold a playlist to delete it")
    return
   end
   if st.view == "detail" then
    local songs = pl.songs or {}
    if #songs == 0 then empty.Text = "This playlist is empty. Use + above to add songs."; return end
    for _, name in songs do
     local idx = byName[name]
     local title, artistName = splitName(name)
     row({title = title, sub = idx and (artistName ~= "" and artistName or "Your library") or "Not in your library",
      dim = not idx, art = idx and artFor(name, idx) or nil, active = idx ~= nil and idx == a.index(), trail = "clear",
      onTrail = function()
       local keep = {}
       for _, s in pl.songs or {} do if s ~= name then keep[#keep + 1] = s end end
       pl.songs = keep
       a.savePlaylists(); a.changed(); st.dirty = true
      end,
      onClick = function()
       if not idx then return end
       a.usePlaylist(pl.id)
       task.spawn(a.play, idx)
      end})
    end
    return
   end
   local inPl = {}
   for _, s in pl.songs or {} do inPl[s] = true end
   local shown = 0
   for i, t in tracks do
    if not inPl[t.name] then
     shown += 1
     local function add()
      pl.songs = pl.songs or {}
      for _, s in pl.songs do if s == t.name then return end end
      pl.songs[#pl.songs + 1] = t.name
      a.savePlaylists(); a.changed(); st.dirty = true
     end
     local title, artistName = splitName(t.name)
     row({title = title, sub = artistName ~= "" and artistName or "Your library", art = artFor(t.name, i), trail = "add", onTrail = add, onClick = add})
    end
   end
   if shown == 0 then empty.Text = #tracks == 0 and "Your library is empty." or "Every song is already in this playlist." end
  end

  local function spArt(it)
   local art = it.artKey and _G._nv_spotify.art[it.artKey]
   return type(art) == "string" and art or nil
  end
  local function spTrackRows(items, onPlay, max)
   local curUri = _G._nv_spotify.st.uri
   for k = 1, math.min(#items, max or 50) do
    local t = items[k]
    row({title = t.title, sub = t.artist ~= "" and t.artist or "Spotify", art = spArt(t), active = t.uri == curUri, onClick = function() onPlay(t) end})
   end
  end
  local function renderSpotify()
   local sp = _G._nv_spotify
   if sp.needsReconnect() then
    note("Reconnect Spotify in Settings, Music to load your library.")
    return
   end
   if st.seg == "library" then
    local q = st.spSearch
    if q then
     local l = sp.list("search:" .. q)
     caption("Spotify results")
     if #l.items == 0 then note(l.busy and "Searching Spotify" or (l.err or "Nothing found on Spotify.")) end
     spTrackRows(l.items, function(t) sp.playIn(l.items, t.uri) end)
     return
    end
    local liked = sp.list("liked")
    caption("Liked Songs")
    if #liked.items == 0 then note(liked.busy and "Loading your Liked Songs" or (liked.err or "No liked songs yet.")) end
    local ctx = sp.likedSongsContext()
    spTrackRows(liked.items, function(t)
     if ctx then sp.playContext(ctx, t.uri) else sp.playIn(liked.items, t.uri) end
    end, 50)
    local recent = sp.list("recent")
    if #recent.items > 0 then
     caption("Recently played")
     spTrackRows(recent.items, function(t) sp.playIn(recent.items, t.uri) end, 20)
    end
    return
   end
   if st.spPl then
    local pl = st.spPl
    local l = sp.list("playlist:" .. pl.id)
    caption(pl.count and (pl.count == 1 and "1 song" or (pl.count .. " songs")) or "Songs")
    if #l.items == 0 then note(l.busy and "Loading songs" or (l.err or "This playlist is empty.")) end
    spTrackRows(l.items, function(t) sp.playContext(pl.uri, t.uri) end, 100)
    return
   end
   local pls = sp.list("playlists")
   caption("Playlists")
   if #pls.items == 0 then note(pls.busy and "Loading your playlists" or (pls.err or "No playlists yet.")) end
   for _, c in pls.items do
    local count = c.count and (c.count == 1 and "1 song" or (c.count .. " songs")) or "Playlist"
    row({title = c.title, sub = count .. ((not c.own and c.ownerName) and (", by " .. c.ownerName) or ""), art = spArt(c), icon = "library", onClick = function()
     if c.own then
      st.spPl = c
      ui.applyField(); st.dirty = true
     else
      sp.playContext(c.uri)
     end
    end})
   end
   local albums = sp.list("albums")
   if #albums.items > 0 then
    caption("Albums")
    for _, c in albums.items do
     row({title = c.title, sub = c.ownerName ~= "" and c.ownerName or "Album", art = spArt(c), icon = "library", onClick = function() sp.playContext(c.uri) end})
    end
   end
  end
  ui.render = function()
   local view = st.view == "rename" and "list" or st.view
   local key = st.seg .. "|" .. view .. "|" .. (view == "list" and "-" or tostring(st.plId)) .. "|" .. st.query .. "|" .. tostring(st.sc ~= nil) .. "|" .. tostring(st.spPl and st.spPl.id) .. "|" .. tostring(st.spSearch)
   local keepScroll = key == st.listKey and list.CanvasPosition or Vector2.zero
   st.listKey = key
   for _, ch in list:GetChildren() do if ch:IsA("GuiObject") then ch:Destroy() end end
   rowN = 0
   empty.Text = ""
   local a = api()
   if not a then empty.Text = "Getting your music ready"; return end
   if st.seg == "lyrics" then return end
   if spMode() and st.seg ~= "next" then renderSpotify()
   elseif st.seg == "next" then renderNext(a)
   elseif st.seg == "library" then renderLibrary(a)
   else renderPlaylists(a) end
   task.defer(function() if list.Parent then list.CanvasPosition = keepScroll end end)
  end
 end

 local function signature()
  local a = api()
  if not a then return "none" end
  local list = a.tracks()
  local parts = {#list, tostring(list[1] and list[1].name), tostring(list[#list] and list[#list].name), a.index(), tostring(a.shuffle()), a.spotify and a.spotify() and (_G._nv_spotify.queueRev .. "/" .. _G._nv_spotify.listRev .. "/" .. tostring(_G._nv_spotify.st.uri)) or 0}
  local pl = a.activePlaylist()
  parts[#parts + 1] = pl and pl.id or "-"
  for _, p in a.playlists() do parts[#parts + 1] = tostring(p.id) .. tostring(p.name) .. #(p.songs or {}) end
  return table.concat(parts, "|")
 end
 local function slow()
  local a = api()
  if a and not st.ready then
   st.ready = true
   if st.seg == "library" then ui.setSeg("library") else ui.applyField() end
  end
  ui.paintNow()
  ui.syncVolume()
  if a then
   local n = #a.library()
   local songs = n == 1 and "1 song" or (n .. " songs")
   local text = _G._nv_mp3IsPlaying == true and ("Now playing, " .. songs .. " in your library")
    or (a.index() > 0 and ("Paused, " .. songs .. " in your library") or (songs .. " in your library"))
   if a.spotify and a.spotify() then
    local sp = _G._nv_spotify.st
    text = sp.playing and ("Playing from Spotify" .. (sp.device and (" on " .. sp.device) or "")) or (sp.title and "Spotify is paused" or "Spotify is connected")
   elseif a.apple and a.apple() then
    local am = _G._nv_appleMusic
    local s = am.status()
    text = (s == "off" and "Set up the helper at yunk.pro/applemusic") or (s == "outdated" and "Restart the Apple Music helper in Terminal")
     or (s == "permission" and "Allow Terminal to control Music in System Settings")
     or (s == "closed" and "Apple Music is closed") or (am.st.playing and "Playing from Apple Music") or (am.st.title and "Apple Music is paused") or "Apple Music is linked"
   end
   if subtitle.Text ~= text then subtitle.Text = text end
  elseif subtitle.Text ~= "Loading your music" then
   subtitle.Text = "Loading your music"
  end
  local sig = signature()
  if sig ~= st.sig or st.dirty then
   st.sig, st.dirty = sig, false
   ui.render()
  end
 end

 _G._nv_deckRefresh[4] = function()
  st.dirty = true
  ui.paintChips()
  if api() and st.seg == "library" then ui.setSeg("library") else ui.applyField() end
  pcall(slow)
 end
 ui.paintChips(); ui.applyField()

 local acc, seen = 0, false
 local conn
 conn = game:GetService("RunService").RenderStepped:Connect(function(dt)
  local gui = _G._nv_stageGui
  if gui and gui.Parent then seen = true elseif seen then conn:Disconnect(); return end
  if not (_G._nv_deckMode and _G._nv_deckMode() == 4) then return end
  pcall(ui.frameNow, dt)
  if ui.lyricsStep then pcall(ui.lyricsStep, dt) end
  acc += dt
  if acc >= 0.2 then acc = 0; pcall(slow) end
 end)
 end
 _G._nv_queueTab(4, build)
end
