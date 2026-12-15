return function(env)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local tween = env.tween
 local kit = _G._nv_kit
 if not (kit and _G._nv_decks) then return end
 local function build()
 local Players = game:GetService("Players")
 local tweenService = game:GetService("TweenService")
 local lp = Players.LocalPlayer
 local Cx = type(C) == "table" and C or {TEXT = Color3.fromRGB(244, 244, 244)}
 local tw = type(tween) == "function" and tween or function(o, i, g) local t = tweenService:Create(o, i, g); t:Play(); return t end
 local function toast(title, text, d) if type(_nvL.notify) == "function" then pcall(_nvL.notify, title, text, d or 3) end end
 local SUBTLE, TEXT = kit.SUBTLE, Cx.TEXT
 local K = {
  PILL = Color3.fromRGB(242, 242, 244), INK = Color3.fromRGB(18, 18, 20), WHITE = Color3.new(1, 1, 1),
  BLUE = Color3.fromRGB(13, 40, 51), BLUE_ON = Color3.fromRGB(64, 186, 255),
  ORANGE = Color3.fromRGB(62, 36, 16), ORANGE_ON = Color3.fromRGB(255, 150, 50),
  TEAL = Color3.fromRGB(14, 46, 40), TEAL_ON = Color3.fromRGB(56, 224, 186),
  NEAR = 100,
  quick = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
  fade = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
 }
 local SP = type(_G._nv_spot) == "table" and _G._nv_spot or {states = {}, actions = function() return {} end}
 local spec = _G._nv_spec
 if type(spec) ~= "table" then
  spec = {target = nil}
  spec.lock = function()
   local t = spec.target
   if not (t and t.Character) then return end
   workspace.CurrentCamera.CameraSubject = t.Character:FindFirstChildOfClass("Humanoid") or t.Character
  end
  spec.stop = function()
   if spec.charConn then spec.charConn:Disconnect(); spec.charConn = nil end
   if spec.camConn then spec.camConn:Disconnect(); spec.camConn = nil end
   spec.target = nil
   pcall(function()
    workspace.CurrentCamera.CameraSubject = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") or lp.Character
   end)
  end
 end
 local S = {sel = nil, filter = "All", query = "", rows = {}, friend = {}, asked = {}, avIdx = 1}
 local W = {}
 local U = {}
 local deck = {}
 _G._nv_decks[3] = deck
 local _, subtitle = kit.title(deck, "Players", "")
 W.subtitle = subtitle

 function U.text(parent, value, font, size, color, x, y, w, h, align)
  local l = kit.text(parent, value, font, size, color, x, y, w, h, align)
  l.ZIndex = 22
  return l
 end
 function U.icon(parent, name, size, x, y, color)
  local i = kit.icon(parent, name, size, x, y, color)
  i.ZIndex = 22
  return i
 end
 function U.round(o, r) local c = createInstance("UICorner", { Parent = o, CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) }) end
 function U.root(p)
  local c = p and p.Character
  return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart) or nil
 end
 function U.dist(p)
  local a, b = U.root(lp), U.root(p)
  if a and b then return (a.Position - b.Position).Magnitude end
  return nil
 end
 function U.age(p)
  local s
  if type(SP.age) == "function" then
   local ok, v = pcall(SP.age, p)
   if ok and type(v) == "string" then s = v end
  end
  if not s then
   local days = tonumber(p.AccountAge) or 0
   s = days >= 365 and (math.floor(days / 365) .. " yr account") or (days .. " days account")
  end
  if s == "New account" then return "New account" end
  return (s:gsub(" account$", "")) .. " account"
 end
 function U.handle(p)
  if p == lp then return "@" .. p.Name .. ", you" end
  return "@" .. p.Name .. (S.friend[p.UserId] == true and ", your friend" or "")
 end
 function U.state(p)
  if not p then return nil end
  if not SP.states[p] then
   local ok, st = pcall(SP.actions, p)
   SP.states[p] = ok and type(st) == "table" and st or {}
  end
  return SP.states[p]
 end
 function U.checkFriend(p)
  if p == lp or S.asked[p.UserId] then return end
  S.asked[p.UserId] = true
  task.spawn(function()
   local ok, f = pcall(function() return lp:IsFriendsWith(p.UserId) end)
   S.friend[p.UserId] = ok and f == true
   if not p.Parent then return end
   local r = S.rows[p]
   if r then U.paintRow(r) end
   if S.sel == p then W.handle.Text = U.handle(p) end
   if S.filter == "Friends" then U.rebuild() end
  end)
 end

 ;(function()
  local seg = kit.card(deck, "Filter", "tr", 272, 0, 208, 44)
  W.chips = {}
  for n, name in {"All", "Friends", "Nearby"} do
   local b = kit.softButton(seg, 6 + (n - 1) * 66, 6, 64, 32, function()
    if S.filter == name then return end
    S.filter = name
    U.paintChips()
    W.list.CanvasPosition = Vector2.zero
    U.rebuild()
   end, nil, 16)
   local label = U.text(b, name, Enum.Font.GothamBold, 12, TEXT, 0, 0, 64, 32, Enum.TextXAlignment.Center)
   W.chips[name] = {b = b, label = label, grad = b:FindFirstChildOfClass("UIGradient")}
  end

  local search = kit.card(deck, "Search", "tr", 0, 0, 260, 44)
  kit.icon(search, "search", 16, 16, 14, SUBTLE)
  local box = createInstance("TextBox", {
    Parent = search,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = TEXT,
    PlaceholderColor3 = Color3.fromRGB(118, 118, 124),
    PlaceholderText = "Search players",
    Text = "",
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.fromOffset(42, 0),
    Size = UDim2.fromOffset(170, 44),
    ZIndex = 20,
  })
  W.box = box
  local clear = kit.softButton(search, 260 - 6 - 32, 6, 32, 32, function() box.Text = "" end, nil, 16)
  U.icon(clear, "clear", 14, 9, 9, TEXT)
  clear.Visible = false
  box:GetPropertyChangedSignal("Text"):Connect(function()
   clear.Visible = box.Text ~= ""
   S.query = box.Text:lower():match("^%s*(.-)%s*$"):gsub("^@", "")
   U.rebuild()
  end)
 end)()

 function U.paintChips()
  for name, c in W.chips do
   local on = S.filter == name
   if c.grad then c.grad.Enabled = not on end
   c.b.BackgroundColor3 = on and K.PILL or K.WHITE
   c.label.TextColor3 = on and K.INK or TEXT
  end
 end

 ;(function()
  local stage = kit.card(deck, "Selected", "bl", 0, 0, 520, 360, false, true)
  for i = 1, 3 do
   local s = createInstance("Frame", {
     Parent = stage,
     Name = "FloorShadow",
     AnchorPoint = Vector2.new(0.5, 0.5),
     BorderSizePixel = 0,
     Position = UDim2.fromOffset(134, 334),
     Size = UDim2.fromOffset(160 - (i - 1) * 44, 18 - (i - 1) * 5),
     BackgroundColor3 = Color3.new(0, 0, 0),
     BackgroundTransparency = 0.88,
     ZIndex = 18,
   })
   U.round(s)
   local g = createInstance("UIGradient", {
     Parent = s,
     Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)}),
   })
  end
  W.av = {}
  for i = 1, 2 do
   local a = createInstance("ImageLabel", {
     Parent = stage,
     Name = "Avatar" .. i,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     ScaleType = Enum.ScaleType.Fit,
     AnchorPoint = Vector2.new(0.5, 1),
     Position = UDim2.fromOffset(134, 342),
     Size = UDim2.fromOffset(232, 300),
     ImageColor3 = Color3.new(1, 1, 1),
     ImageTransparency = 1,
     ZIndex = 20,
   })
   a:SetAttribute("NvNoTone", true)
   a:SetAttribute("NvFadeLock", true)
   W.av[i] = {img = a, scale = createInstance("UIScale", { Parent = a })}
  end
  local X0, CW = 262, 240
  W.name = kit.text(stage, "", Enum.Font.GothamBlack, 24, TEXT, X0, 18, CW, 30)
  W.handle = kit.text(stage, "", Enum.Font.GothamMedium, 12, SUBTLE, X0 + 1, 50, CW, 16)

  local function run(fn) local p = S.sel; local st = U.state(p); if p and st then fn(p, st) end; U.paintActions() end
  local defs = {
   {key = "goto", label = "Go to", icon = "goto", tint = K.BLUE, ink = K.BLUE_ON,
    fn = function(p, st) if type(st.goto) == "function" then task.spawn(st.goto) end end},
   {key = "esp", label = "ESP", icon = "esp", tint = K.ORANGE, ink = K.ORANGE_ON, state = "esp",
    fn = function(p, st) if type(st.toggleEsp) == "function" then st.toggleEsp() end end},
   {key = "spectate", label = "Spectate", icon = "spectate", tint = K.TEAL, ink = K.TEAL_ON, state = "spectate",
    fn = function(p)
     if p == lp or spec.target == p then pcall(spec.stop) else U.spectate(p) end
    end},
   {key = "hide", label = "Hide", icon = "eyeoff", state = "hidden",
    fn = function(p, st) if type(st.toggleHide) == "function" then st.toggleHide() end end},
   {key = "mute", label = "Mute", icon = "mute", state = "muted",
    fn = function(p, st) if type(st.toggleMute) == "function" then st.toggleMute() end end},
   {key = "copy", label = "Copy name", icon = "copy",
    fn = function(p)
     local copy = setclipboard or toclipboard
     local ok = copy and pcall(copy, p.Name)
     toast("Players", ok and ("Copied @" .. p.Name) or "Clipboard is not available")
    end},
  }
  local TW, TH = 114, 70
  W.tiles = {}
  for n, d in defs do
   local col, row = (n - 1) % 2, (n - 1) // 2
   local t = {def = d}
   t.btn = kit.softButton(stage, X0 + col * (TW + 12), 80 + row * (TH + 12), TW, TH, function()
    if t.enabled then run(d.fn) end
   end, d.tint, 18)
   t.fill = createInstance("Frame", {
     Parent = t.btn,
     Size = UDim2.fromScale(1, 1),
     BorderSizePixel = 0,
     BackgroundColor3 = K.WHITE,
     BackgroundTransparency = 1,
     ZIndex = 21,
   })
   U.round(t.fill, 18)
   t.icon = U.icon(t.btn, d.icon, 18, 12, 12, d.ink or TEXT)
   t.label = U.text(t.btn, d.label, Enum.Font.GothamBold, 12, TEXT, 12, TH - 26, d.state and (TW - 58) or (TW - 24), 16)
   t.status = U.text(t.btn, "", Enum.Font.GothamBold, 11, SUBTLE, TW - 12 - 36, TH - 26, 36, 16, Enum.TextXAlignment.Right)
   t.status.Visible = d.state ~= nil
   W.tiles[n] = t
  end

  W.about = kit.text(stage, "", Enum.Font.GothamMedium, 12, SUBTLE, X0 + 1, 324, CW, 18)
 end)()

 function U.stage(p)
  local out = W.av[S.avIdx]
  S.avIdx = S.avIdx == 1 and 2 or 1
  local inc = W.av[S.avIdx]
  _G._nv_setThumb(inc.img, p.UserId, "Avatar", 420)
  inc.img.ZIndex, out.img.ZIndex = 21, 20
  local host = inc.img:FindFirstAncestor("Selected") or inc.img.Parent
  if _G._nv_frameFadeRest then
   _G._nv_frameFadeRest(host, inc.img, "ImageTransparency", 0)
   _G._nv_frameFadeRest(host, out.img, "ImageTransparency", 1)
  end
  W.name.Text = p.DisplayName
  W.handle.Text = U.handle(p)
  local covered = _G._nv_frameFadeOf and _G._nv_frameFadeOf(host) > 0.02
  if covered then
   inc.scale.Scale = 1
   for _, l in {W.name, W.handle} do
    l.Position = UDim2.fromOffset(l.Position.X.Offset, l == W.name and 18 or 50)
   end
   return
  end
  inc.img.ImageTransparency = 1; inc.scale.Scale = 0.96
  tw(inc.img, K.fade, {ImageTransparency = 0}); tw(inc.scale, K.fade, {Scale = 1})
  tw(out.img, K.fade, {ImageTransparency = 1})
  for _, l in {W.name, W.handle} do
   local x, y = l.Position.X.Offset, l == W.name and 18 or 50
   l.TextTransparency = 1; l.Position = UDim2.fromOffset(x, y + 6)
   tw(l, K.fade, {TextTransparency = 0, Position = UDim2.fromOffset(x, y)})
  end
 end

 function U.paintAbout()
  local p = S.sel
  if not p then return end
  local parts = {U.age(p), p.Team and (p.Team.Name .. " team") or nil}
  if p == lp then
   local here = 0
   for _, q in Players:GetPlayers() do if q ~= lp and S.friend[q.UserId] == true then here += 1 end end
   parts[#parts + 1] = #Players:GetPlayers() .. " of " .. Players.MaxPlayers .. " players"
   if here > 0 then parts[#parts + 1] = here == 1 and "1 friend here" or (here .. " friends here") end
  else
   local d = U.dist(p)
   parts[#parts + 1] = d and (math.floor(d + 0.5) .. " studs away") or "Distance unknown"
  end
  W.about.Text = table.concat(parts, ", ")
 end

 function U.spectate(p)
  pcall(spec.stop)
  spec.target = p
  pcall(spec.lock)
  spec.charConn = p.CharacterAdded:Connect(function() task.wait(); pcall(spec.lock) end)
  spec.camConn = workspace.CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
   if spec.target then pcall(spec.lock) end
  end)
  if not p.Character then toast("Spectate", p.DisplayName .. " has no character yet, waiting for a respawn") end
 end

 function U.paintActions()
  local p = S.sel
  if not p then return end
  local st = U.state(p) or {}
  local mine = p == lp
  for _, t in W.tiles do
   local d = t.def
   local on = false
   if d.key == "spectate" then on = spec.target ~= nil and (mine or spec.target == p)
   elseif d.state and not mine then on = st[d.state] == true end
   t.enabled = (not mine) or d.key == "copy" or (d.key == "spectate" and spec.target ~= nil)
   if d.state then
    t.status.Text = on and "On" or "Off"
    t.status.TextColor3 = on and (d.ink or TEXT) or SUBTLE
   end
   if not d.tint then t.fill.BackgroundTransparency = on and 0.93 or 1 end
   local a = t.enabled and 0 or 0.6
   t.icon.ImageTransparency = a; t.label.TextTransparency = a; t.status.TextTransparency = a
  end
 end

 ;(function()
  local card = kit.card(deck, "PlayerList", "br", 0, 0, 330, 360)
  W.listTitle = kit.text(card, "Everyone", Enum.Font.GothamBold, 14, TEXT, 18, 16, 180, 18)
  W.count = kit.text(card, "", Enum.Font.GothamBold, 14, SUBTLE, 200, 16, 112, 18, Enum.TextXAlignment.Right)
  local list = createInstance("ScrollingFrame", {
    Parent = card,
    Name = "PlayerRows",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(6, 44),
    Size = UDim2.fromOffset(318, 310),
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ZIndex = 20,
  })
  local layout = createInstance("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
  local pad = createInstance("UIPadding", {
    Parent = list,
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
    PaddingTop = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 8),
  })
  W.list = list
  if _G._nv_scrollFade then pcall(_G._nv_scrollFade, list) end
  W.empty = kit.text(card, "", Enum.Font.GothamMedium, 12, SUBTLE, 18, 150, 294, 18, Enum.TextXAlignment.Center)
  W.empty.Visible = false
 end)()

 function U.makeRow(p)
  local r = {p = p}
  r.btn = kit.softButton(W.list, 0, 0, 306, 48, function() U.select(p) end, K.WHITE, 12)
  r.btn.Size = UDim2.new(1, 0, 0, 48); r.btn.BackgroundTransparency = 1; r.btn.Name = "Player_" .. p.UserId
  r.rim = r.btn:FindFirstChildOfClass("UIStroke")
  if r.rim then r.rim.Enabled = false end
  local face = createInstance("ImageLabel", {
    Parent = r.btn,
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.fromOffset(32, 32),
    BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(40, 40, 44),
    ImageColor3 = Color3.new(1, 1, 1),
    ZIndex = 22,
  })
  face:SetAttribute("NvNoTone", true)
  _G._nv_setThumb(face, p.UserId, "AvatarHeadShot", 150)
  U.round(face)
  r.team = createInstance("Frame", {
    Parent = r.btn,
    Name = "Team",
    Position = UDim2.fromOffset(30, 30),
    Size = UDim2.fromOffset(11, 11),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 23,
  })
  r.team:SetAttribute("NvNoTone", true)
  U.round(r.team)
  createInstance("UIStroke", { Parent = r.team, Color = Color3.fromRGB(18, 18, 20), Thickness = 2 })
  r.name = U.text(r.btn, p.DisplayName, Enum.Font.GothamBold, 13, TEXT, 50, 8, 220, 16)
  r.name.Size = UDim2.new(1, -150, 0, 16)
  r.user = U.text(r.btn, "@" .. p.Name, Enum.Font.GothamMedium, 11, SUBTLE, 50, 25, 220, 14)
  r.user.Size = UDim2.new(1, -150, 0, 14)
  r.away = U.text(r.btn, "", Enum.Font.GothamMedium, 11, SUBTLE, 0, 17, 84, 14, Enum.TextXAlignment.Right)
  r.away.AnchorPoint = Vector2.new(1, 0)
  r.friend = U.icon(r.btn, "personheart", 14, 306 - 10 - 14, 17, SUBTLE)
  r.friend.Visible = false
  S.rows[p] = r
  U.checkFriend(p)
  return r
 end

 function U.paintRow(r)
  local p = r.p
  local on = S.sel == p
  tw(r.btn, K.quick, {BackgroundTransparency = on and 0.9 or 1})
  if r.rim then r.rim.Enabled = on end
  r.friend.Visible = S.friend[p.UserId] == true
  r.user.Text = p == lp and ("@" .. p.Name .. ", you") or ("@" .. p.Name)
  r.away.Position = UDim2.new(1, r.friend.Visible and -32 or -12, 0, 17)
  U.paintAway(r)
 end
 function U.paintAway(r)
  local p = r.p
  local d = p ~= lp and U.dist(p) or nil
  r.away.Text = d and (math.floor(d + 0.5) .. " studs") or ""
  r.team.Visible = p.Team ~= nil
  if p.Team then r.team.BackgroundColor3 = p.TeamColor.Color end
 end

 function U.default()
  local best
  for _, p in Players:GetPlayers() do
   if p ~= lp and S.rows[p] and (not best or p.DisplayName:lower() < best.DisplayName:lower()) then best = p end
  end
  return best or lp
 end

 function U.rebuild()
  local q = S.query
  local items = {}
  for _, p in Players:GetPlayers() do
   local r = S.rows[p]
   if r then
    local ok = q == "" or p.Name:lower():find(q, 1, true) ~= nil or p.DisplayName:lower():find(q, 1, true) ~= nil
    if ok and S.filter == "Friends" then ok = S.friend[p.UserId] == true end
    r.d = nil
    if ok and S.filter == "Nearby" then
     r.d = p ~= lp and U.dist(p) or nil
     ok = r.d ~= nil and r.d <= K.NEAR
    end
    r.btn.Visible = ok
    if ok then items[#items + 1] = r end
   end
  end
  table.sort(items, function(a, b)
   if S.filter == "Nearby" then return a.d < b.d end
   if a.p == lp then return b.p ~= lp end
   if b.p == lp then return false end
   local an, bn = a.p.DisplayName:lower(), b.p.DisplayName:lower()
   if an == bn then return a.p.Name:lower() < b.p.Name:lower() end
   return an < bn
  end)
  for i, r in items do r.btn.LayoutOrder = i; U.paintRow(r) end
  local n = #Players:GetPlayers()
  W.subtitle.Text = n .. (n == 1 and " player in this server" or " in this server")
  W.listTitle.Text = S.filter == "All" and "Everyone" or (S.filter == "Friends" and "Friends here" or "Nearby")
  W.count.Text = S.filter == "All" and (n .. " of " .. Players.MaxPlayers) or tostring(#items)
  W.empty.Visible = #items == 0
  if q ~= "" then W.empty.Text = "No players match"
  elseif S.filter == "Friends" then W.empty.Text = "No friends in this server"
  else W.empty.Text = "Nobody within " .. K.NEAR .. " studs" end
  if not (S.sel and S.sel.Parent and S.rows[S.sel]) then S.sel = nil; U.select(U.default()) end
 end

 function U.select(p)
  if not p then return end
  local changed = S.sel ~= p
  S.sel = p
  U.state(p)
  for _, r in S.rows do U.paintRow(r) end
  if changed then U.stage(p) end
  U.paintAbout()
  U.paintActions()
 end

 function U.add(p)
  if S.rows[p] then return end
  U.makeRow(p)
 end

 for _, p in Players:GetPlayers() do U.add(p) end
 U.paintChips()
 U.rebuild()
 Players.PlayerAdded:Connect(function(p) U.add(p); U.rebuild() end)
 Players.PlayerRemoving:Connect(function(p)
  if spec.target == p then pcall(spec.stop) end
  local r = S.rows[p]
  S.rows[p] = nil
  if r then r.btn:Destroy() end
  if S.sel == p then S.sel = nil end
  task.defer(U.rebuild)
 end)

 _G._nv_deckRefresh[3] = function()
  U.rebuild()
  U.paintAbout()
  U.paintActions()
 end

 task.spawn(function()
  local tick = 0
  while _G._nv_stageGui and _G._nv_stageGui.Parent do
   local dt = task.wait(0.25)
   if _G._nv_deckMode and _G._nv_deckMode() == 3 then
    tick += dt
    pcall(U.paintAbout)
    if tick >= 1 then
     tick = 0
     if S.filter == "Nearby" then pcall(U.rebuild) end
     for _, r in S.rows do pcall(U.paintAway, r) end
     pcall(U.paintActions)
    end
   end
  end
 end)
 end
 _G._nv_queueTab(3, build)
end
