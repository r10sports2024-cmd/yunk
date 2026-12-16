return function(env)
local C = env.C
local _nvClear = env._nvClear
local _nvL = env._nvL
local createInstance = env.createInstance
local pill = env.pill
local players = env.players
local tween = env.tween
local tweenService = env.tweenService
local userInputService = env.userInputService
local wrapSg = env.wrapSg
 local function build()
 local kit, lp = pill.kit, players.LocalPlayer
 local SUBTLE = kit.SUBTLE
 local deck = {}
 pill.decks[2] = deck
 local _, subtitle = kit.title(deck, "Commands", "Loading your commands")
 local function registry() return type(_G._nv_cmdReg) == "table" and _G._nv_cmdReg or {} end
 local CAT_ICON = {character = "person", movement = "walk", troll = "laugh", exploit = "flash", misc = "apps", custom = "code", plugins = "puzzle"}
 local CAT_TINT = {
  character = {Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
  movement = {Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
  troll = {Color3.fromRGB(62, 36, 16), Color3.fromRGB(255, 150, 50)},
  exploit = {Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
 }
 local TILE_GRAY = Color3.fromRGB(36, 36, 39)
 local function lookup(word)
  for _, c in registry() do
   if c.name == word then return c end
  end
  for _, c in registry() do
   for _, a in c.aliases or {} do
    if tostring(a):lower() == word then return c end
   end
  end
  return nil
 end

 local function humanoid()
  local ch = lp.Character
  return ch and ch:FindFirstChildOfClass("Humanoid")
 end
 local steppers = {
  {"Speed", function() local h = humanoid(); return h and h.WalkSpeed end,
   function(v) local h = humanoid(); if h then h.WalkSpeed = v end end, 4, 0, 500},
  {"Jump", function() local h = humanoid(); return h and (h.UseJumpPower and h.JumpPower or h.JumpHeight) end,
   function(v) local h = humanoid(); if h then if h.UseJumpPower then h.JumpPower = v else h.JumpHeight = v end end end, 5, 0, 1000},
  {"FOV", function() local cam = workspace.CurrentCamera; return cam and cam.FieldOfView end,
   function(v) local cam = workspace.CurrentCamera; if cam then cam.FieldOfView = v end end, 5, 30, 120},
 }
 local stepValues = {}
 for n, s in steppers do
  local c = kit.card(deck, s[1], "tr", (3 - n) * 158, 0, 148, 46)
  kit.text(c, s[1], Enum.Font.GothamMedium, 10, SUBTLE, 18, 7, 60, 12)
  local value = kit.text(c, "", Enum.Font.GothamBold, 16, C.TEXT, 18, 19, 60, 20)
  stepValues[n] = value
  for k, dir in {-1, 1} do
   local b = kit.softButton(c, 148 - 6 - 70 + (k - 1) * 36, 6, 34, 34, function()
    local v = tonumber(s[2]())
    if not v then return end
    s[3](math.clamp(math.floor(v + dir * s[4] + 0.5), s[5], s[6]))
    value.Text = tostring(math.floor((tonumber(s[2]()) or 0) + 0.5))
   end, nil, 17)
   local i = kit.icon(b, dir < 0 and "subtract" or "add", 14, 10, 10, C.TEXT); i.ZIndex = 22
  end
 end

 local S = {}
 function S.active(name)
  local prof = _G._nv_profileRuntime
  return (prof and type(prof.activeArgs) == "table" and prof.activeArgs[name] ~= nil) and true or false
 end
 function S.isToggle(cOrName)
  if type(_G._nvCmdIsToggle) ~= "function" then return false end
  local ok, res = pcall(_G._nvCmdIsToggle, cOrName)
  return (ok and res) and true or false
 end
 S.sets = setmetatable({}, {__mode = "k"})
 function S.make(parent, right, clickable)
  local set, track, knob = _G._nv_switch(parent, false, {clickable = clickable, position = UDim2.new(1, -right, 0.5, 0), z = 21})
  track:SetAttribute("NoFlex", true)
  S.sets[track] = set
  return track, knob
 end
 function S.paint(track, on, animate)
  if track:GetAttribute("On") == on then return end
  track:SetAttribute("On", on)
  local set = S.sets[track]
  if set then set(on, animate) end
 end
 function S.flip(name, offName, track, knob)
  local was = S.active(name)
  if track then S.paint(track, not was, true) end
  if S.isToggle(name) and type(_G._nvToggleCmd) == "function" then
   task.spawn(pcall, _G._nvToggleCmd, name)
  else
   kit.run(was and (offName or ("un" .. name)) or name)
  end
  task.delay(0.35, function()
   pcall(S.sync)
  end)
  task.delay(1.2, function()
   pcall(S.sync)
  end)
 end

 local toggles = kit.card(deck, "Toggles", "bl", 0, 70, 300, 290)
 kit.text(toggles, "Quick toggles", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 200, 18)
 kit.icon(toggles, "star", 16, 264, 17, Color3.fromRGB(245, 197, 66))
 local TOGGLES = {
  {"fly", "unfly", "Fly", "Fly around freely", "flash", "character"},
  {"noclip", "clip", "Noclip", "Walk through walls", "walk", "movement"},
  {"esp", "unesp", "ESP", "See everyone through walls", "esp", "exploit"},
  {"float", "unfloat", "Float", "Hover where you stand", "sparkle", "movement"},
  {"infjump", "uninfjump", "Infinite jump", "Jump again in mid air", "run", "troll"},
 }
 local quickSw = {}
 for n, t in TOGGLES do
  local y = 46 + (n - 1) * 44
  local row = createInstance("TextButton", {
    Parent = toggles,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(10, y),
    Size = UDim2.fromOffset(280, 42),
    ZIndex = 20,
  })
  row:SetAttribute("NoPress", true)
  local tile = kit.softButton(row, 6, 6, 30, 30, nil, CAT_TINT[t[6]][1], 10)
  kit.icon(tile, t[5], 14, 8, 8, CAT_TINT[t[6]][2]).ZIndex = 22
  kit.text(row, t[3], Enum.Font.GothamBold, 13, C.TEXT, 46, 5, 170, 16):SetAttribute("FlexX", "stretch")
  kit.text(row, t[4], Enum.Font.GothamMedium, 11, SUBTLE, 46, 22, 170, 14):SetAttribute("FlexX", "stretch")
  local track, knob = S.make(row, 8, false)
  if n < #TOGGLES then
   createInstance("Frame", {
     Parent = row,
     Position = UDim2.fromOffset(46, 41),
     Size = UDim2.fromOffset(226, 1),
     BorderSizePixel = 0,
     BackgroundColor3 = Color3.new(1, 1, 1),
     BackgroundTransparency = 0.94,
     ZIndex = 20,
   })
  end
  local function flip()
   S.flip(t[1], t[2], track, knob)
  end
  row.Activated:Connect(flip)
  tile.Activated:Connect(flip)
  quickSw[n] = {t[1], track, knob}
 end

 local recent = kit.card(deck, "Recent", "bl", 314, 70, 206, 290)
 kit.header(recent, "Recent", "clock")
 local recentEmpty = {
  kit.icon(recent, "clock", 26, 90, 112, SUBTLE),
  kit.text(recent, "Nothing yet", Enum.Font.GothamBold, 13, C.TEXT, 18, 148, 170, 18, Enum.TextXAlignment.Center),
  kit.text(recent, "Commands you run show up here", Enum.Font.GothamMedium, 12, SUBTLE, 28, 168, 150, 32, Enum.TextXAlignment.Center),
 }
 recentEmpty[3].TextWrapped = true; recentEmpty[3].TextYAlignment = Enum.TextYAlignment.Top
 local recentRows = {}
 for n = 1, 6 do
  local b = kit.softButton(recent, 12, 44 + (n - 1) * 38, 182, 32, nil, nil, 12)
  local mark = kit.icon(b, "apps", 14, 10, 9, SUBTLE); mark.ZIndex = 22
  local l = kit.text(b, "", Enum.Font.GothamBold, 12, C.TEXT, 32, 0, 116, 32); l.ZIndex = 22
  l:SetAttribute("FlexX", "stretch")
  local i = kit.icon(b, "play", 12, 182 - 24, 10, SUBTLE); i.ZIndex = 22
  b.Visible = false
  b.Activated:Connect(function() if l.Text ~= "" then kit.run(l.Text, true) end end)
  recentRows[n] = {button = b, label = l, mark = mark}
 end
 kit.onRecent = function()
  for n, row in recentRows do
   local text = kit.recent[n]
   row.button.Visible = text ~= nil
   row.label.Text = text or ""
   if text then
    local c = lookup((text:match("^(%S+)") or ""):lower())
    local tint = c and CAT_TINT[c.cat]
    _G._nv_lazyFluent(row.mark, c and CAT_ICON[c.cat] or "apps")
    row.mark.ImageColor3 = tint and tint[2] or SUBTLE
   end
  end
  for _, o in recentEmpty do o.Visible = #kit.recent == 0 end
 end

 local bar = kit.card(deck, "RunBar", "bl", 0, 0, 520, 56)
 local box = createInstance("TextBox", {
   Parent = bar,
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Font = Enum.Font.GothamMedium,
   TextSize = 14,
   TextColor3 = C.TEXT,
   PlaceholderText = "",
   Text = "",
   ClearTextOnFocus = false,
   TextXAlignment = Enum.TextXAlignment.Left,
   TextTruncate = Enum.TextTruncate.AtEnd,
   Position = UDim2.fromOffset(22, 0),
   Size = UDim2.fromOffset(260, 56),
   ZIndex = 24,
 })
 box:SetAttribute("NoFlex", true)
 local textService = game:GetService("TextService")

 local library = kit.card(deck, "Library", "br", 0, 0, 330, 360)
 local CATS = {{"all", "All"}, {"favs", "Favorites"}, {"toggles", "Toggles"}, {"character", "Character"}, {"movement", "Movement"},
  {"troll", "Troll"}, {"exploit", "Exploit"}, {"misc", "Misc"}, {"custom", "Custom"}}
 local catBar = createInstance("ScrollingFrame", {
   Parent = library,
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Position = UDim2.fromOffset(4, 8),
   Size = UDim2.fromOffset(322, 38),
   ScrollingDirection = Enum.ScrollingDirection.X,
   ScrollBarThickness = 0,
   CanvasSize = UDim2.new(),
   AutomaticCanvasSize = Enum.AutomaticSize.X,
   ZIndex = 20,
 })
 createInstance("UIPadding", {
   Parent = catBar,
   PaddingLeft = UDim.new(0, 8),
   PaddingRight = UDim.new(0, 8),
   PaddingTop = UDim.new(0, 5),
   PaddingBottom = UDim.new(0, 5),
 })
 createInstance("UIListLayout", {
   Parent = catBar,
   FillDirection = Enum.FillDirection.Horizontal,
   Padding = UDim.new(0, 6),
   SortOrder = Enum.SortOrder.LayoutOrder,
 })
 local list = createInstance("ScrollingFrame", {
   Parent = library,
   Name = "CommandList",
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Position = UDim2.fromOffset(6, 50),
   Size = UDim2.fromOffset(318, 304),
   ScrollBarThickness = 0,
   CanvasSize = UDim2.new(),
   ZIndex = 20,
 })
 task.spawn(function()
  for _ = 1, 300 do
   if _G._nv_scrollFade then break end
   task.wait(0.1)
  end
  if _G._nv_scrollFade then
   pcall(_G._nv_scrollFade, catBar)
   pcall(_G._nv_scrollFade, list)
  end
 end)

 local category, built = "all", false
 local catButtons = {}
 local CHIP_FADE = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local CHIP_DOWN = TweenInfo.new(0.1, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local CHIP_UP = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local function paintCats(animate)
  for key, b in catButtons do
   local on = key == category
   local fill = on and 0 or 1
   local ink = on and Color3.fromRGB(18, 18, 20) or C.TEXT
   if animate then
    tween(b.paper, CHIP_FADE, {BackgroundTransparency = fill})
    tween(b.label, CHIP_FADE, {TextColor3 = ink})
   else
    b.paper.BackgroundTransparency = fill
    b.label.TextColor3 = ink
   end
  end
 end
 local function pressGlow(b)
  local lift = b:FindFirstChild("Lift")
  if not lift then return end
  local down = false
  b.MouseButton1Down:Connect(function()
   down = true
   tween(lift, CHIP_DOWN, {BackgroundTransparency = 0.88})
  end)
  b.MouseButton1Up:Connect(function()
   if not down then return end
   down = false
   tween(lift, CHIP_UP, {BackgroundTransparency = 0.95})
  end)
  b.MouseLeave:Connect(function() down = false end)
 end
 local refreshList
 for n, cat in CATS do
  local catLabel = cat[2]
  local catTranslated = (_G._nv_i18n and _G._nv_i18n.t(catLabel)) or catLabel
  local w = math.max(
   textService:GetTextSize(catLabel, 12, Enum.Font.GothamBold, Vector2.new(300, 30)).X,
   textService:GetTextSize(catTranslated, 12, Enum.Font.GothamBold, Vector2.new(300, 30)).X
  ) + 24
  local b = kit.softButton(catBar, 0, 0, w, 28, function() category = cat[1]; paintCats(true); refreshList() end, nil, 14, true)
  b.LayoutOrder = n
  local paper = createInstance("Frame", {
    Parent = b,
    Name = "Paper",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(242, 242, 244),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 21,
  })
  createInstance("UICorner", { Parent = paper, CornerRadius = UDim.new(0, 14) })
  pressGlow(b)
  local l = kit.text(b, cat[2], Enum.Font.GothamBold, 12, C.TEXT, 0, 0, w, 28, Enum.TextXAlignment.Center); l.ZIndex = 22
  catButtons[cat[1]] = {button = b, label = l, paper = paper}
 end
 paintCats(false)

 local function query() return (box.Text:match("^%s*(%S*)") or ""):lower() end

 local P = {path = "Yunk/pinned_cmds.json"}
 P.set = type(_G._nv_pinnedCmds) == "table" and _G._nv_pinnedCmds or {}
 _G._nv_pinnedCmds = P.set
 function P.load()
  pcall(function()
   if not (isfile and isfile(P.path)) then return end
   local hs = game:GetService("HttpService")
   local ok, data = pcall(hs.JSONDecode, hs, readfile(P.path))
   if ok and type(data) == "table" then
    _nvClear(P.set)
    for _, v in data do if type(v) == "string" then P.set[v] = true end end
   end
  end)
 end
 function P.save()
  pcall(function()
   local hs = game:GetService("HttpService")
   if not isfolder("Yunk") then makefolder("Yunk") end
   local arr = {}
   for k, on in P.set do if on then arr[#arr + 1] = k end end
   table.sort(arr)
   writefile(P.path, hs:JSONEncode(arr))
  end)
 end
 P.load()

 local L = {rows = {}, tog = {}, togAt = 0, ROW_H = 46, POOL = 18, away = true, found = {}, first = 1}
 local B = {SHORT = {RightAlt = "RAlt", LeftAlt = "LAlt", RightControl = "RCtrl", LeftControl = "LCtrl", RightShift = "RShift",
  LeftShift = "LShift", Return = "Enter", CapsLock = "Caps", PageUp = "PgUp", PageDown = "PgDn", Insert = "Ins", Delete = "Del"}}
 function B.short(k)
  if k:find("+", 1, true) and _G._nv_keyLabel then return _G._nv_keyLabel(k) end
  return B.SHORT[k] or (#k <= 6 and k or k:sub(1, 5))
 end
 function B.keyFor(name)
  for k, v in _nvL._nv_binds do if v == name then return k end end
  return nil
 end
 function B.save()
  pcall(function()
   local hs = game:GetService("HttpService")
   if not isfolder("Yunk") then makefolder("Yunk") end
   writefile("Yunk/binds.json", hs:JSONEncode(_nvL._nv_binds))
  end)
 end
 function B.listen(r)
  local name = r.cmd
  if not name or _nvL.keybindListening or B.busy then return end
  B.busy = true; _nvL.keybindListening = true
  B.token = (B.token or 0) + 1
  local token = B.token
  r.listenFor = name
  L.layout(r)
  if _G._nv_bindPrompt then
   local function back()
    if B.token ~= token then return end
    B.busy = false
    r.listenFor = nil
    L.layout(r)
   end
   local shown = _G._nv_bindPrompt(name, {
     current = B.keyFor(name),
     saved = function() B.save(); back() end,
     closed = back,
   })
   if shown then return end
  end
  local conn
  local function done(msg)
   if conn then conn:Disconnect(); conn = nil end
   if not B.busy then return end
   B.busy = false; _nvL.keybindListening = false
   r.listenFor = nil
   L.layout(r)
   if msg and _nvL.notify then pcall(_nvL.notify, "Binds", msg) end
  end
  conn = userInputService.InputBegan:Connect(function(input, gp)
   if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
   local k = input.KeyCode.Name
   if k == "Escape" then done(); return end
   if gp then return end
   if k == "Backspace" or k == "Delete" then
    for key, v in _nvL._nv_binds do if v == name then _nvL._nv_binds[key] = nil end end
    B.save(); done("Cleared " .. name); return
   end
   for key, v in _nvL._nv_binds do if v == name then _nvL._nv_binds[key] = nil end end
   _nvL._nv_binds[k] = name
   if _G._nv_haptic then _G._nv_haptic("success") end
   B.save(); done(k .. " runs " .. name)
  end)
  task.delay(8, function() if B.token == token and B.busy then done() end end)
 end

 function L.isToggle(c)
  local now = os.clock()
  if now - L.togAt > 3 then L.tog = {}; L.togAt = now end
  local v = L.tog[c.name]
  if v == nil then v = S.isToggle(c); L.tog[c.name] = v end
  return v
 end
 function L.visible(c)
  if c.name ~= "unlockcam" and c.name:sub(1, 2) == "un" then return false end
  if category == "all" then return true end
  if category == "favs" then return P.set[c.name] == true end
  if category == "toggles" then return L.isToggle(c) end
  return c.cat == category
 end
 function L.hit(c, q)
  if q == "" or c.name:lower():find(q, 1, true) then return 0 end
  for _, a in c.aliases or {} do if tostring(a):lower():find(q, 1, true) then return 1 end end
  if type(c.desc) == "string" and c.desc:lower():find(q, 1, true) then return 1 end
  return nil
 end
 function L.paintStar(r, animate)
  local on = r.cmd ~= nil and P.set[r.cmd] == true
  local color = on and Color3.fromRGB(245, 197, 66) or SUBTLE
  if animate then tween(r.starIcon, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {ImageColor3 = color})
  else r.starIcon.ImageColor3 = color end
 end
 function L.layout(r)
  local right = 40
  r.track.Visible = r.toggle == true
  if r.toggle then right += 56 end
  local hasPanel = r.cmd ~= nil and _G._nvCmdPanels ~= nil and _G._nvCmdPanels[r.cmd] ~= nil
  r.gear.Visible = hasPanel
  if hasPanel then
   r.gear.Position = UDim2.new(1, -(right - 4), 0.5, 0)
   right += 32
  end
  local key = r.cmd and B.keyFor(r.cmd)
  local listening = r.listenFor ~= nil and r.listenFor == r.cmd
  local show = listening or key ~= nil or r.hover or r.pillHover
  r.pill.Visible = show and true or false
  if show then
   local text = listening and "Press a key" or (key and B.short(key) or "Bind")
   local w = math.clamp(textService:GetTextSize(text, 11, Enum.Font.GothamBold, Vector2.new(200, 22)).X + 18, 40, 84)
   r.pill.Size = UDim2.fromOffset(w, 22); r.pill.Position = UDim2.new(1, -right, 0.5, 0)
   r.pillLabel.Text = text
   r.pillLabel.TextColor3 = (listening or key) and C.TEXT or SUBTLE
   right += w + 8
  end
  r.name.Size = UDim2.new(1, -(48 + right), 0, 16)
  r.desc.Size = UDim2.new(1, -(48 + right), 0, 14)
 end
 function L.make(i)
  local r = {}
  local row = createInstance("TextButton", {
    Parent = list,
    Text = "",
    AutoButtonColor = false,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, L.ROW_H),
    ZIndex = 20,
    Visible = false,
  })
  row:SetAttribute("NoPress", true)
  createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 12) })
  r.btn = row
  r.tile = createInstance("Frame", {
    Parent = row,
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = TILE_GRAY,
    BorderSizePixel = 0,
    ZIndex = 20,
  })
  createInstance("UICorner", { Parent = r.tile, CornerRadius = UDim.new(0, 10) })
  r.icon = kit.icon(r.tile, "apps", 14, 8, 8, SUBTLE)
  r.name = kit.text(row, "", Enum.Font.GothamBold, 13, C.TEXT, 48, 7, 200, 16)
  r.desc = kit.text(row, "", Enum.Font.GothamMedium, 11, SUBTLE, 48, 24, 200, 14)
  r.name:SetAttribute("NoFlex", true); r.desc:SetAttribute("NoFlex", true)
  local star = createInstance("TextButton", {
    Parent = row,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -8, 0.5, 0),
    Size = UDim2.fromOffset(28, 28),
    ZIndex = 22,
  })
  star:SetAttribute("NoFlex", true)
  r.starIcon = kit.icon(star, "star", 16, 6, 6, SUBTLE); r.starIcon.ZIndex = 23
  r.track, r.knob = S.make(row, 40, true)
  r.track.ZIndex = 22; r.knob.ZIndex = 23
  r.gear = createInstance("TextButton", {
    Parent = row,
    Name = "OpenPanel",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Size = UDim2.fromOffset(28, 28),
    Visible = false,
    ZIndex = 22,
  })
  r.gear:SetAttribute("NoFlex", true)
  r.gearIcon = kit.icon(r.gear, "settings", 16, 6, 6, C.TEXT); r.gearIcon.ZIndex = 23
  r.gear.Activated:Connect(function()
   local open = r.cmd and _G._nvCmdPanels and _G._nvCmdPanels[r.cmd]
   if open then
    if _G._nvPlayCmdClick then _G._nvPlayCmdClick() end
    pcall(open)
   end
  end)
  r.pill = kit.softButton(row, 0, 0, 40, 22, nil, nil, 11)
  r.pill.AnchorPoint = Vector2.new(1, 0.5); r.pill.Visible = false; r.pill.ZIndex = 22
  r.pill:SetAttribute("NoFlex", true)
  r.pillLabel = kit.text(r.pill, "", Enum.Font.GothamBold, 11, SUBTLE, 0, 0, 40, 22, Enum.TextXAlignment.Center)
  r.pillLabel.Size = UDim2.fromScale(1, 1); r.pillLabel.ZIndex = 23
  row.MouseEnter:Connect(function()
   r.hover = true
   tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 0.95})
   L.layout(r)
  end)
  row.MouseLeave:Connect(function()
   r.hover = false
   tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 1})
   task.delay(0.06, function() if not r.hover then L.layout(r) end end)
  end)
  r.pill.MouseEnter:Connect(function() r.pillHover = true end)
  r.pill.MouseLeave:Connect(function()
   r.pillHover = false
   task.delay(0.06, function() if not r.hover then L.layout(r) end end)
  end)
  r.pill.Activated:Connect(function() B.listen(r) end)
  star.Activated:Connect(function()
   local name = r.cmd
   if not name then return end
   P.set[name] = (not P.set[name]) or nil
   P.save()
   L.paintStar(r, true)
   if category == "favs" then refreshList() end
  end)
  r.track.Activated:Connect(function()
   if not r.cmd then return end
   if _G._nvPlayCmdClick then _G._nvPlayCmdClick() end
   S.flip(r.cmd, nil, r.track, r.knob)
  end)
  row.Activated:Connect(function()
   local c = r.c
   if not c then return end
   if _G._nvPlayCmdClick then _G._nvPlayCmdClick() end
   if r.toggle then
    S.flip(c.name, nil, r.track, r.knob)
   elseif type(c.args) == "string" and c.args ~= "" then
    box.Text = c.name .. " "
    box:CaptureFocus()
    box.CursorPosition = #box.Text + 1
   else
    kit.run(c.name, true)
   end
  end)
  L.rows[i] = r
  return r
 end
 function L.fill(r, c, order)
  local same = r.cmd == c.name
  r.c, r.cmd = c, c.name
  r.toggle = L.isToggle(c)
  r.index = order
  r.btn.Position = UDim2.fromOffset(0, (order - 1) * L.ROW_H)
  r.btn.Visible = true
  r.name.Text = c.name
  r.desc.Text = (type(c.desc) == "string" and c.desc ~= "") and c.desc or "No description"
  local iconName = CAT_ICON[c.cat] or "apps"
  if r.iconName ~= iconName then r.iconName = iconName; _G._nv_lazyFluent(r.icon, iconName) end
  local tint = CAT_TINT[c.cat]
  r.tile.BackgroundColor3 = tint and tint[1] or TILE_GRAY
  r.icon.ImageColor3 = tint and tint[2] or SUBTLE
  L.paintStar(r, false)
  if r.toggle then S.paint(r.track, S.active(c.name), same) end
  L.layout(r)
 end
 function L.topIndex()
  local r = L.rows[1]
  if not (r and r.index and r.btn.Visible) then return 1 end
  local px = r.btn.AbsoluteSize.Y
  if px <= 0 then return L.first end
  return r.index - (r.btn.AbsolutePosition.Y - list.AbsolutePosition.Y) / px
 end
 function L.place(first, force)
  local total = #L.found
  first = math.clamp(first, 1, math.max(1, total - L.POOL + 1))
  if first == L.first and not force then return end
  L.first = first
  L.moved = true
  for n = 1, L.POOL do
   L.rows[n] = L.rows[n] or L.make(n)
  end
  local last = math.min(total, first + L.POOL - 1)
  for i = first, last do
   local r = L.rows[(i - 1) % L.POOL + 1]
   if force or r.index ~= i then
    if r.hover or r.pillHover then
     r.hover, r.pillHover = false, false
     r.btn.BackgroundTransparency = 1
    end
    L.fill(r, L.found[i].c, i)
   end
  end
  for n = 1, L.POOL do
   local r = L.rows[n]
   local i = r.index
   if not i or i < first or i > last or total == 0 then
    r.btn.Visible = false
    r.c, r.cmd, r.index, r.hover, r.pillHover = nil, nil, nil, false, false
   end
  end
 end
 function L.follow()
  if #L.found <= L.POOL then return end
  L.place(math.floor(1 + list.CanvasPosition.Y / (L.unit or 1) / L.ROW_H) - 5)
 end
 function L.track()
  local y = list.CanvasPosition.Y
  if y == L.lastY and not L.moved and y > L.ROW_H then
   local scrolled = (L.topIndex() - 1) * L.ROW_H
   if scrolled > 0 then L.unit = math.clamp(y / scrolled, 0.25, 4) end
  end
  L.lastY, L.moved = y, false
  L.follow()
 end
 list:GetPropertyChangedSignal("CanvasPosition"):Connect(L.follow)
 L.empty = kit.text(list, "", Enum.Font.GothamMedium, 12, SUBTLE, 0, 0, 318, 60, Enum.TextXAlignment.Center)
 L.empty.Size = UDim2.new(1, 0, 0, 60); L.empty.TextWrapped = true; L.empty.Visible = false

 refreshList = function()
  local q, found = query(), {}
  for _, c in registry() do
   if type(c) == "table" and type(c.name) == "string" and L.visible(c) then
    local hit = L.hit(c, q)
    if hit then found[#found + 1] = {c = c, rank = (P.set[c.name] and 0 or 2) + hit} end
   end
  end
  table.sort(found, function(a, b)
   if a.rank ~= b.rank then return a.rank < b.rank end
   return a.c.name < b.c.name
  end)
  local shown = #found
  L.found = found
  list.CanvasPosition = Vector2.new()
  list.CanvasSize = UDim2.fromOffset(0, shown * L.ROW_H)
  L.place(1, true)
  L.empty.Visible = shown == 0
  if shown == 0 then
   L.empty.Text = #registry() == 0 and "Commands are loading"
    or (category == "favs" and q == "" and "Tap the star on a command to keep it here")
    or "Nothing matches that"
  end
 end

 S.sync = function(animate)
  if animate == nil then animate = true end
  for _, q in quickSw do S.paint(q[2], S.active(q[1]), animate) end
  for _, r in L.rows do
   if r.toggle and r.cmd and r.btn.Visible then S.paint(r.track, S.active(r.cmd), animate) end
  end
 end
 local G = {}
 G.wrapper = function(...)
  if G.busy then return end
  G.busy = true
  if type(G.prev) == "function" then pcall(G.prev, ...) end
  pcall(S.sync)
  G.busy = false
 end
 function G.hook()
  local cur = _G._nv_syncCmdRowToggles
  if cur ~= G.wrapper then G.prev = cur; _G._nv_syncCmdRowToggles = G.wrapper end
 end
 G.hook()

 do (function()
  local RB = {FIELD_X = 22, H = 56, fieldW = 260, hist = 0, draft = "", ex = 1, phToken = 0, phAt = 0, runTok = 0}
  RB.WHITE, RB.INK = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20)
  RB.TEAL_BG, RB.TEAL = Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)
  RB.smooth = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  RB.fast = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  RB.TINT = CAT_TINT
  RB.GRAY = {Color3.fromRGB(48, 48, 52), C.TEXT}
  RB.IDLE = {Color3.fromRGB(36, 36, 39), SUBTLE}
  RB.FOCUS = {RB.WHITE, RB.INK}
  RB.HINT = {p = "player", n = "number", s = "text", t = "text", id = "id"}
  RB.EXAMPLES = {"fly", "speed 50", "esp", "goto &lt;player&gt;", "noclip", "fov 90", "infjump", "spin 20"}
  RB.SOFT = '<font color="rgb(176,176,182)">'

  local tile = createInstance("TextButton", {
    Parent = bar,
    Name = "RunTile",
    Text = "",
    AutoButtonColor = false,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(36, 36),
    Position = UDim2.fromOffset(10, 10),
    ZIndex = 21,
    BackgroundColor3 = RB.IDLE[1],
  })
  tile:SetAttribute("NoFlex", true)
  createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(0, 10) })
  local tileGrad = createInstance("UIGradient", {
    Parent = tile,
    Rotation = 90,
    Color = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35)),
    Enabled = false,
  })
  local tileRim = createInstance("UIStroke", {
    Parent = tile,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = Color3.new(1, 1, 1),
    Thickness = 1,
    Transparency = 0.9,
  })
  pcall(function() tileRim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  if _G._nv_tone then pcall(_G._nv_tone, tileGrad, tileRim) end
  RB.icons = {kit.icon(tile, "search", 18, 9, 9, SUBTLE), kit.icon(tile, "search", 18, 9, 9, SUBTLE)}
  RB.icons[1].ZIndex = 22; RB.icons[2].ZIndex = 22; RB.icons[2].ImageTransparency = 1
  RB.iconName, RB.front, RB.pair = "search", 1, RB.IDLE
  tile.Visible = false
  tile.Activated:Connect(function() box:CaptureFocus() end)
  local ph = kit.text(bar, "", Enum.Font.GothamMedium, 14, Color3.fromRGB(168, 168, 176), RB.FIELD_X, 18, 300, 20)
  ph.RichText = true; ph.ZIndex = 22; ph.TextTransparency = 1; ph:SetAttribute("NoFlex", true)
  local ranBadge = createInstance("CanvasGroup", {
    Parent = bar,
    Name = "RanBubble",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(72, 32),
    Position = UDim2.fromOffset(RB.FIELD_X, 12),
    GroupTransparency = 1,
    Visible = false,
    ZIndex = 23,
  })
  ranBadge:SetAttribute("NoFlex", true)
  local ranBtn = kit.softButton(ranBadge, 0, 0, 72, 32, nil, nil, 16)
  ranBtn.Size = UDim2.fromScale(1, 1); ranBtn.ZIndex = 24; ranBtn.Active = false
  local res = kit.text(ranBtn, "", Enum.Font.GothamBold, 12, C.TEXT, 0, 0, 72, 32, Enum.TextXAlignment.Center)
  res.Size = UDim2.fromScale(1, 1); res.ZIndex = 25; res.Active = false; res:SetAttribute("NoFlex", true)
  local ghost = kit.text(bar, "", Enum.Font.GothamMedium, 14, Color3.fromRGB(98, 98, 104), RB.FIELD_X, 0, 10, 56)
  ghost.TextTruncate = Enum.TextTruncate.None; ghost.ZIndex = 23; ghost.Visible = false; ghost:SetAttribute("NoFlex", true)
  local hint = createInstance("Frame", {
    Parent = bar,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(60, 22),
    Position = UDim2.fromOffset(RB.FIELD_X, 17),
    ZIndex = 22,
  })
  hint:SetAttribute("NoFlex", true)
  createInstance("UICorner", { Parent = hint, CornerRadius = UDim.new(0, 11) })
  local hintLabel = kit.text(hint, "", Enum.Font.GothamBold, 11, SUBTLE, 0, 0, 60, 22, Enum.TextXAlignment.Center)
  hintLabel.Size = UDim2.fromScale(1, 1); hintLabel.ZIndex = 23; hintLabel.TextTransparency = 1

  local runBtn = kit.softButton(bar, 520 - 14 - 32, 12, 32, 32, nil, nil, 16)
  runBtn:SetAttribute("NoFlex", true)
  local runArrow = kit.icon(runBtn, "arrowup", 16, 8, 8, SUBTLE)
  runArrow.ZIndex = 22
  local runCmd = kit.icon(runBtn, "apps", 16, 8, 8, Color3.fromRGB(220, 220, 226))
  runCmd.ZIndex = 22
  runCmd.ImageTransparency = 1
  local runCheck = kit.icon(runBtn, "check", 16, 8, 8, RB.TEAL)
  runCheck.ZIndex = 23; runCheck.ImageTransparency = 1

  RB.chips = {}
  for n = 1, 2 do
   local g = createInstance("CanvasGroup", {
     Parent = bar,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.fromOffset(60, 32),
     Position = UDim2.fromOffset(300, 12),
     GroupTransparency = 1,
     Visible = false,
     ZIndex = 30,
   })
   g:SetAttribute("NoFlex", true)
   local b = kit.softButton(g, 0, 0, 60, 32, nil, nil, 16)
   b.Size = UDim2.fromScale(1, 1); b.ZIndex = 31; b.Active = true
   local l = kit.text(b, "", Enum.Font.GothamBold, 12, C.TEXT, 0, 0, 60, 32, Enum.TextXAlignment.Center)
   l.Size = UDim2.fromScale(1, 1); l.ZIndex = 32; l.Active = false
   local chip = {group = g, label = l, token = 0, button = b}
   b.MouseEnter:Connect(function() chip.hot = true end)
   b.MouseLeave:Connect(function() chip.hot = false end)
   b.InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
    if chip.name then RB.fill(chip.name .. " ") else RB.holdOpen() end
   end)
   b.MouseButton1Down:Connect(function()
    if chip.name then RB.fill(chip.name .. " ") else RB.holdOpen() end
   end)
   b.Activated:Connect(function()
    if chip.name then RB.fill(chip.name .. " ") end
   end)
   RB.chips[n] = chip
  end

  RB.rim = bar:FindFirstChild("Surface") and bar.Surface:FindFirstChild("Rim")
  RB.rimLight = RB.rim and RB.rim:FindFirstChildOfClass("UIGradient")
  RB.k = createInstance("NumberValue", { Parent = bar, Name = "FocusLight" })
  local function rimOf(v)
   if not RB.rimLight then return end
   RB.rimLight.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.84 - 0.24 * v),
    NumberSequenceKeypoint.new(0.5, 0.92 - 0.14 * v),
    NumberSequenceKeypoint.new(1, 0.78 - 0.18 * v),
   })
  end
  RB.k.Changed:Connect(rimOf)
  rimOf(0)
  function RB.focusLook(on)
   tween(RB.k, RB.smooth, {Value = on and 1 or 0})
   local glow = bar:FindFirstChild("DarkGlow")
   if glow then pcall(tween, glow, RB.smooth, {Offset = UDim2.fromOffset(0, on and 15 or 10)}) end
   if pill.deckMode ~= 2 then return end
   pcall(pill.shadowTo, bar, on and 0.28 or 0.45, RB.smooth)
   task.spawn(function()
    for _ = 1, 120 do
     if not userInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then break end
     task.wait(0.05)
    end
    if pill.deckMode ~= 2 or not bar.Visible or box:IsFocused() ~= on then return end
    tween(bar, RB.smooth, {Position = pill.restOf(bar) + UDim2.fromOffset(0, on and -3 or 0)})
   end)
  end

  function RB.themeOn()
   local name = _G._nv_themeName
   if type(name) == "string" and name ~= "" and name ~= "Default" then return true end
   return typeof(_G._nv_themeColor) == "Color3"
  end
  function RB.iconInk(fallback)
   if RB.themeOn() then return C.TEXT end
   return fallback
  end
  function RB.holdOpen()
   RB.picking = true
   RB.pickTok = (RB.pickTok or 0) + 1
   local token = RB.pickTok
   task.delay(0.45, function()
    if RB.pickTok == token then RB.picking = false end
   end)
  end
  function RB.pointer()
   return userInputService:GetMouseLocation()
  end
  function RB.chipAt(point)
   if typeof(point) ~= "Vector2" then return nil end
   local inset = game:GetService("GuiService"):GetGuiInset()
   local spots = {point, point - inset, point + inset}
   for _, chip in RB.chips do
    local g = chip.group
    if chip.name and g.Visible and g.AbsoluteSize.X > 1 then
     local p, s = g.AbsolutePosition, g.AbsoluteSize
     for _, pt in spots do
      if pt.X >= p.X - 6 and pt.Y >= p.Y - 6 and pt.X <= p.X + s.X + 6 and pt.Y <= p.Y + s.Y + 6 then
       return chip
      end
     end
    end
   end
  end
  function RB.aimedChip()
   for _, chip in RB.chips do
    if chip.hot and chip.name and chip.group.Visible then return chip end
   end
   local fresh = RB.downPoint and os.clock() - (RB.downAt or 0) < 0.12
   return RB.chipAt(fresh and RB.downPoint or nil) or RB.chipAt(RB.pointer())
  end
  function RB.set(text)
   RB.expect = text
   box.Text = text
  end
  function RB.refocus()
   task.defer(function()
    if not box:IsFocused() then box:CaptureFocus() end
    RB.caretEnd()
   end)
  end
  function RB.fill(text)
   RB.holdOpen()
   RB.closeTok = (RB.closeTok or 0) + 1
   if RB.filled == text and os.clock() - (RB.filledAt or 0) < 0.3 then
    RB.refocus()
    return
   end
   RB.filled, RB.filledAt = text, os.clock()
   RB.set(text)
   box.TextTransparency = 0.45
   box.Position = UDim2.fromOffset(RB.FIELD_X + 8, 0)
   tween(box, RB.fast, {TextTransparency = 0, Position = UDim2.fromOffset(RB.FIELD_X, 0)})
   RB.refocus()
  end
  function RB.caretEnd()
   box.CursorPosition = #box.Text + 1
   task.defer(function() box.CursorPosition = #box.Text + 1 end)
  end
  function RB.width(s, trailing)
   if s == "" then return 0 end
   local f, size = Enum.Font.GothamMedium, Vector2.new(4000, 100)
   if not trailing then return textService:GetTextSize(s, 14, f, size).X end
   return textService:GetTextSize(s .. "|", 14, f, size).X - textService:GetTextSize("|", 14, f, size).X
  end

  function RB.setTile(pair, iconName)
   local themed = RB.themeOn()
   local ink = RB.iconInk(pair[2])
   if themed ~= RB.themed or (themed and pair ~= RB.pair) then
    RB.themed = themed
    tileGrad.Enabled = themed
    if themed then
     tile.BackgroundColor3 = Color3.new(1, 1, 1)
     tileRim.Transparency = 0.9
    else
     tween(tile, RB.smooth, {BackgroundColor3 = pair[1]})
     tileRim.Transparency = pair == RB.FOCUS and 1 or 0.9
    end
   elseif not themed and pair ~= RB.pair then
    tween(tile, RB.smooth, {BackgroundColor3 = pair[1]})
    tileRim.Transparency = pair == RB.FOCUS and 1 or 0.9
   end
   RB.pair = pair
   if iconName == RB.iconName then
    tween(RB.icons[RB.front], RB.smooth, {ImageColor3 = ink})
    return
   end
   RB.iconName = iconName
   local old, new = RB.icons[RB.front], RB.icons[3 - RB.front]
   RB.front = 3 - RB.front
   tween(old, RB.fast, {ImageTransparency = 1, Position = UDim2.fromOffset(9, 14)})
   _G._nv_lazyFluent(new, iconName)
   new.ImageColor3 = ink; new.ImageTransparency = 1; new.Position = UDim2.fromOffset(9, 4)
   tween(new, RB.smooth, {ImageTransparency = 0, Position = UDim2.fromOffset(9, 9)})
  end

  function RB.example() return "Try " .. RB.SOFT .. RB.EXAMPLES[RB.ex] .. "</font>" end
  function RB.focusText()
   if #kit.recent > 0 then return "Type a command, " .. RB.SOFT .. "Up</font> for history" end
   return "Type a command"
  end
  function RB.phShow(rich, typeOn)
   if RB.holdPh then return end
   RB.phToken += 1
   local tok = RB.phToken
   RB.phAt = os.clock()
   task.spawn(function()
    if ph.Text ~= "" and ph.TextTransparency < 0.99 then
     tween(ph, RB.fast, {TextTransparency = 1, Position = RB.phPos - UDim2.fromOffset(0, 5)})
     task.wait(0.2)
     if RB.phToken ~= tok then return end
    end
    ph.Text = rich
    local plain = rich:gsub("<[^>]+>", ""):gsub("&%a+;", "x")
    if typeOn then
     ph.Position = RB.phPos
     ph.MaxVisibleGraphemes = math.min(4, #plain)
     tween(ph, RB.fast, {TextTransparency = 0})
     for n = 5, #plain do
      task.wait(0.045)
      if RB.phToken ~= tok then return end
      ph.MaxVisibleGraphemes = n
     end
     ph.MaxVisibleGraphemes = -1
    else
     ph.MaxVisibleGraphemes = -1
     ph.Position = RB.phPos + UDim2.fromOffset(0, 5)
     tween(ph, RB.smooth, {Position = RB.phPos, TextTransparency = 0})
    end
   end)
  end
  function RB.placeText(animate)
   local cy = math.floor(RB.H / 2)
   RB.phPos = UDim2.fromOffset(RB.FIELD_X, cy - 10)
   if animate then tween(ph, RB.smooth, {Position = RB.phPos}) else ph.Position = RB.phPos end
   ranBadge.Position = UDim2.fromOffset(RB.FIELD_X, cy - 16)
  end

  function RB.match()
   local text = box.Text:gsub("\t", "")
   local first = (text:match("^%s*(%S*)") or ""):lower()
   if first == "" then return nil, nil end
   local reg = registry()
   for _, c in reg do
    if type(c) == "table" and type(c.name) == "string" and c.name:lower() == first then return c, nil end
   end
   for _, c in reg do
    if type(c) == "table" and type(c.aliases) == "table" then
     for _, a in c.aliases do if tostring(a):lower() == first then return c, nil end end
    end
   end
   if not text:match("^%S+$") then return nil, nil end
   local best
   for _, c in reg do
    if type(c) == "table" and type(c.name) == "string" then
     local n = c.name:lower()
     if #n > #first and n:sub(1, #first) == first and (first:sub(1, 2) == "un" or n:sub(1, 2) ~= "un")
      and (not best or #c.name < #best.name) then best = c end
    end
   end
   return best, best and best.name:sub(#first + 1):lower() or nil
  end
  function RB.argHint(c, text)
   if type(c.args) ~= "string" then return nil end
   local tokens, words = {}, {}
   for tok in c.args:gmatch("<([^>]+)>") do tokens[#tokens + 1] = tok end
   for w in text:gmatch("%S+") do words[#words + 1] = w end
   local idx = text:match("%s$") and #words or (#words <= 1 and 1 or nil)
   local tok = idx and tokens[idx]
   if not tok then return nil end
   local label = RB.HINT[tok] or tok:gsub("|", " or ")
   return #label > 16 and "value" or label
  end

  function RB.inline()
   local text = box.Text:gsub("\t", "")
   local c, rest = RB.match()
   local focused = box:IsFocused()
   RB.cmd = c
   local cy = math.floor(RB.H / 2)
   local typedW = RB.width(text, text:match("%s$") ~= nil)
   local showGhost = focused and rest ~= nil and rest ~= "" and text:match("^%S+$") ~= nil
   local ghostW = showGhost and RB.width(rest) or 0
   if showGhost and typedW + ghostW > RB.fieldW - 4 then showGhost, ghostW = false, 0 end
   RB.ghost = showGhost and rest or nil
   ghost.Visible = showGhost
   if showGhost then
    ghost.Text = rest
    ghost.Position = UDim2.fromOffset(RB.FIELD_X + typedW, 0)
    ghost.Size = UDim2.fromOffset(ghostW + 4, RB.H)
   end
   local label = focused and c and RB.argHint(c, text) or nil
   local w = label and (textService:GetTextSize(label, 11, Enum.Font.GothamBold, Vector2.new(300, 22)).X + 16) or 0
   local x = RB.FIELD_X + typedW + ghostW + (text:match("%s$") and 2 or 8)
   if label and x + w > RB.FIELD_X + RB.fieldW then label = nil end
   if label then
    hintLabel.Text = label
    hint.Size = UDim2.fromOffset(w, 22)
    local pos = UDim2.fromOffset(x, cy - 11)
    if RB.hintText ~= label then
     hint.Position = pos - UDim2.fromOffset(6, 0); hint.BackgroundTransparency = 1; hintLabel.TextTransparency = 1
     tween(hint, RB.smooth, {Position = pos, BackgroundTransparency = 0.91})
     tween(hintLabel, RB.smooth, {TextTransparency = 0})
    else
     tween(hint, RB.fast, {Position = pos})
    end
    RB.hintText = label
   elseif RB.hintText then
    RB.hintText = nil
    tween(hint, RB.fast, {BackgroundTransparency = 1})
    tween(hintLabel, RB.fast, {TextTransparency = 1})
   end
   if c then RB.setTile(RB.TINT[c.cat] or RB.GRAY, CAT_ICON[c.cat] or "apps")
   elseif focused then RB.setTile(RB.FOCUS, "chevronright")
   else RB.setTile(RB.IDLE, "search") end
   RB.paintRun()
   RB.paintMark()
  end
  function RB.paintRun()
   if RB.ranBusy then return end
   local armed = box.Text:match("%S") ~= nil
   if armed == RB.armed then return end
   RB.armed = armed
   local ink = armed and C.TEXT or SUBTLE
   tween(runArrow, RB.smooth, {ImageColor3 = ink, ImageTransparency = RB.cmd and 1 or 0})
   tween(runCmd, RB.smooth, {ImageColor3 = ink})
  end
  function RB.paintMark()
   local c = RB.cmd
   local name = c and (CAT_ICON[c.cat] or "apps") or nil
   if name then
    if RB.markName ~= name then
     RB.markName = name
     _G._nv_lazyFluent(runCmd, name)
    end
    tween(runArrow, RB.fast, {ImageTransparency = 1})
    tween(runCmd, RB.fast, {ImageTransparency = 0})
   else
    RB.markName = nil
    tween(runCmd, RB.fast, {ImageTransparency = 1})
    if not RB.ranBusy then tween(runArrow, RB.fast, {ImageTransparency = 0}) end
   end
  end

  function RB.chipTo(chip, name, x, y, w)
   local g = chip.group
   if not name or x < RB.FIELD_X then
    if chip.name then
     chip.name = nil
     chip.token += 1
     local tok = chip.token
     tween(g, RB.fast, {GroupTransparency = 1})
     task.delay(0.2, function() if chip.token == tok then g.Visible = false end end)
    end
    return
   end
   local pos, size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, 32)
   if chip.name == name and g.Visible then
    tween(g, RB.smooth, {Position = pos, Size = size, GroupTransparency = 0})
    return
   end
   chip.token += 1
   chip.name = name
   chip.label.Text = name
   g.Visible = true
   g.Size = size
   g.Position = pos - UDim2.fromOffset(6, 0)
   g.GroupTransparency = 1
   tween(g, RB.smooth, {Position = pos, Size = size, GroupTransparency = 0})
  end
  function RB.layout()
   local W, H = bar:GetAttribute("RestW") or bar.Size.X.Offset, bar:GetAttribute("RestH") or bar.Size.Y.Offset
   RB.H = H
   local cy = math.floor(H / 2)
   tile.Position = UDim2.fromOffset(10, cy - 18)
   runBtn.Position = UDim2.fromOffset(W - 14 - 32, cy - 16)
   local q, found = query(), {}
   if q ~= "" and not box.Text:find("%s") then
    for _, c in registry() do
     if c.name:lower():sub(1, #q) == q and c.name:lower() ~= q then found[#found + 1] = c.name end
     if #found == 2 then break end
    end
   end
   local right = runBtn.Position.X.Offset - 8
   for n, chip in RB.chips do
    local name = found[n]
    local w = name and math.min(textService:GetTextSize(name, 12, Enum.Font.GothamBold, Vector2.new(300, 30)).X + 24, 96)
    if w and right - w >= RB.FIELD_X then
     right -= w
     RB.chipTo(chip, name, right, cy - 16, w)
     right -= 6
    else
     RB.chipTo(chip, nil)
    end
   end
   RB.fieldW = math.max(right - RB.FIELD_X - 4, 120)
   box.Size = UDim2.fromOffset(math.max(RB.fieldW - (RB.lead or 0), 40), H)
   local full = W - 10 - 64 - 8 - RB.FIELD_X - 4
   ph.Size = UDim2.fromOffset(full, 20)
   RB.placeText(false)
   RB.inline()
  end

  local OUT = 0.28
  local calm = TweenInfo.new(OUT, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
  local arrive = TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
  function RB.flyOut(text)
   RB.flyTok = (RB.flyTok or 0) + 1
   local tok = RB.flyTok
   if RB.flyLabel and RB.flyLabel.Parent then RB.flyLabel:Destroy() end
   local l = kit.text(bar, text, Enum.Font.GothamMedium, 14, C.TEXT, RB.FIELD_X, 0, RB.fieldW, RB.H)
   l.ZIndex = 23; l:SetAttribute("NoFlex", true)
   RB.flyLabel = l
   tween(l, calm, {TextTransparency = 1})
   task.delay(OUT, function()
    if RB.flyTok ~= tok then return end
    _nvL.discard(l)
    if RB.flyLabel == l then RB.flyLabel = nil end
   end)
  end
  function RB.setLead(px)
   if RB.lead == px then return end
   RB.lead = px
   tween(box, arrive, {Position = UDim2.fromOffset(RB.FIELD_X + px, 0), Size = UDim2.fromOffset(math.max(RB.fieldW - px, 40), RB.H)})
  end
  function RB.showResult(text, resTok)
   if RB.resTok ~= resTok then return end
   local cy = math.floor(RB.H / 2)
   local label = "Ran " .. text
   local tw = textService:GetTextSize(label, 12, Enum.Font.GothamBold, Vector2.new(300, 30)).X
   local bw = math.clamp(math.ceil(tw) + 24, 48, math.max(RB.fieldW, 80))
   ranBadge.Size = UDim2.fromOffset(bw, 32)
   ranBadge.Position = UDim2.fromOffset(RB.FIELD_X, cy - 16)
   ranBadge.Visible = true
   ranBadge.GroupTransparency = 1
   res.Text = label
   res.TextColor3 = C.TEXT
   res.TextTransparency = 0
   tween(ranBadge, arrive, {GroupTransparency = 0})
   RB.setLead(bw + 8)
  end
  function RB.hideResult(done)
   tween(ranBadge, arrive, {GroupTransparency = 1})
   RB.setLead(0)
   task.delay(0.22, function()
    ranBadge.Visible = false
    if done then done() end
   end)
  end
  function RB.releasePh()
   RB.holdPh = false
   RB.resultOn = false
   if box.Text == "" then
    ph.Visible = true
    RB.phShow(box:IsFocused() and RB.focusText() or RB.example(), false)
   end
  end
  function RB.ran(text)
   RB.runTok += 1
   local tok = RB.runTok
   RB.ranBusy = true
   RB.resultOn = true
   RB.resTok = (RB.resTok or 0) + 1
   local resTok = RB.resTok
   task.delay(OUT, function()
    if RB.runTok ~= tok or RB.resTok ~= resTok then return end
    RB.showResult(text, resTok)
    RB.ranBusy = false
    RB.armed = nil
    RB.paintRun()
    RB.paintMark()
   end)
   task.delay(2.5, function()
    if RB.resTok ~= resTok then return end
    RB.hideResult(function()
     if RB.resTok ~= resTok then return end
     RB.releasePh()
    end)
   end)
  end
  function RB.dropResult()
   if not RB.resultOn and not RB.holdPh and not (RB.flyLabel and RB.flyLabel.Parent) then return end
   RB.resTok = (RB.resTok or 0) + 1
   RB.flyTok = (RB.flyTok or 0) + 1
   RB.resultOn = false
   RB.ranBusy = false
   if RB.flyLabel and RB.flyLabel.Parent then RB.flyLabel:Destroy() end
   RB.flyLabel = nil
   local snap = TweenInfo.new(0)
   tween(ranBadge, snap, {GroupTransparency = 1})
   ranBadge.Visible = false
   RB.setLead(0)
   RB.releasePh()
  end
  box:GetPropertyChangedSignal("Text"):Connect(function()
   if box.Text ~= "" and (RB.resultOn or RB.holdPh or (RB.flyLabel and RB.flyLabel.Parent)) then RB.dropResult() end
  end)
  function RB.submit()
   local shown = box.Text
   local text = shown:gsub("\t", ""):match("^%s*(.-)%s*$")
   if text == "" then return end
   kit.run(text, true)
   RB.dropResult()
   RB.holdPh = true
   RB.phToken += 1
   ph.Visible = false
   ph.TextTransparency = 1
   RB.hist, RB.draft = 0, ""
   RB.set("")
   RB.flyOut(shown)
   RB.ran(text)
  end
  function RB.accept()
   RB.inline()
   if not (RB.ghost and RB.cmd) then return end
   local wantsArgs = type(RB.cmd.args) == "string" and RB.cmd.args:find("<") ~= nil
   RB.set(RB.cmd.name .. (wantsArgs and " " or ""))
   RB.caretEnd()
  end
  function RB.clear()
   RB.hist, RB.draft = 0, ""
   if box.Text ~= "" then RB.set("") end
  end
  function RB.walk(dir)
   local list = kit.recent
   if #list == 0 then return end
   if RB.hist == 0 and dir > 0 then RB.draft = box.Text end
   local n = math.clamp(RB.hist + dir, 0, #list)
   if n == RB.hist then return end
   RB.hist = n
   RB.set(n == 0 and RB.draft or list[n])
   RB.caretEnd()
   box.Position = UDim2.fromOffset(RB.FIELD_X, dir > 0 and -8 or 8); box.TextTransparency = 0.7
   tween(box, RB.fast, {Position = UDim2.fromOffset(RB.FIELD_X, 0), TextTransparency = 0})
  end

  runBtn.Activated:Connect(RB.submit)
  box.Focused:Connect(function()
   RB.hist, RB.draft = 0, box.Text
   RB.focusLook(true)
   RB.phShow(RB.focusText(), false)
   RB.inline()
  end)
  box.FocusLost:Connect(function(enter, input)
   if not enter then
    local chip = RB.aimedChip()
    if chip and chip.name then RB.fill(chip.name .. " "); return end
    if RB.picking then RB.holdOpen(); return end
   end
   if RB.picking then return end
   RB.lostAt = os.clock()
   RB.focusLook(false)
   if input and input.KeyCode == Enum.KeyCode.Escape then RB.clear() end
   if enter then RB.submit() end
   RB.phShow(RB.example(), true)
   RB.inline()
  end)
  userInputService.InputBegan:Connect(function(input)
   if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
   local key = input.KeyCode
   if key == Enum.KeyCode.Escape then
    if box:IsFocused() or os.clock() - (RB.lostAt or 0) < 0.15 then
     RB.clear()
     if box:IsFocused() then box:ReleaseFocus() end
    end
    return
   end
   if not box:IsFocused() then return end
   if key == Enum.KeyCode.Tab then
    RB.accept()
   elseif key == Enum.KeyCode.Right then
    if box.CursorPosition >= #box.Text + 1 then RB.accept() end
   elseif key == Enum.KeyCode.Up then
    RB.walk(1)
   elseif key == Enum.KeyCode.Down then
    RB.walk(-1)
   end
  end)
  local function settleLeft()
   local since = math.min(os.clock() - (_G._nv_toggleAt or 0), os.clock() - (pill.tabAt or 0))
   return math.max(0, 0.5 - since)
  end
  userInputService.InputEnded:Connect(function(input, gp)
   if gp or _nvL.keybindListening then return end
   if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
   if pill.deckMode ~= 2 or not pill.expanded or not bar.Visible or box:IsFocused() then return end
   local ok, kc = pcall(function() return Enum.KeyCode[tostring(_nvL.cmdBarKeybind)] end)
   if not (ok and kc and input.KeyCode == kc) then return end
   local left = settleLeft()
   if left > 0 then
    task.delay(left, function()
     if pill.deckMode == 2 and pill.expanded and bar.Visible and not userInputService:GetFocusedTextBox() then box:CaptureFocus() end
    end)
    return
   end
   box:CaptureFocus()
  end)
  userInputService.InputBegan:Connect(function(input)
   local point
   if input.UserInputType == Enum.UserInputType.MouseButton1 then
    point = userInputService:GetMouseLocation()
   elseif input.UserInputType == Enum.UserInputType.Touch then
    local inset = game:GetService("GuiService"):GetGuiInset()
    point = Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
   else
    return
   end
   RB.downPoint, RB.downAt = point, os.clock()
  end)
  local opened = 0
  userInputService.InputEnded:Connect(function(input, gp)
   if gp or _nvL.keybindListening then return end
   if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
   if userInputService:GetFocusedTextBox() then return end
   local ok, kc = pcall(function() return Enum.KeyCode[tostring(_nvL.cmdBarKeybind)] end)
   if not (ok and kc and input.KeyCode == kc) then return end
   if (pill.expanded and pill.deckMode == 2) or os.clock() - opened < 0.3 or not _G._nv_islandBar then return end
   opened = os.clock()
   task.delay(settleLeft(), function()
    if not userInputService:GetFocusedTextBox() and not (pill.expanded and pill.deckMode == 2) then _G._nv_islandBar.show() end
   end)
  end)
  box:GetPropertyChangedSignal("Text"):Connect(function()
   local t = box.Text
   if t:find("\t") then
    RB.set((t:gsub("\t", "")))
    RB.accept()
    return
   end
   if RB.expect ~= t then RB.hist = 0 end
   RB.expect = nil
   local empty = t == ""
   if empty and not RB.holdPh and not ph.Visible then
    ph.TextTransparency = 1
    tween(ph, RB.smooth, {TextTransparency = 0})
   end
   ph.Visible = empty and not RB.holdPh
   RB.layout()
   refreshList()
  end)
  if kit.onResize then kit.onResize(bar, function() RB.layout() end) end
  RB.layout()
  RB.phShow(RB.example(), true)

  task.spawn(function()
   while wrapSg.Parent do
    task.wait(0.25)
    if RB.themed ~= RB.themeOn() then RB.iconName = nil; RB.pair = nil; RB.armed = nil; RB.inline() end
    if pill.deckMode == 2 and box.Text == "" and not box:IsFocused() and not RB.resultOn and os.clock() - RB.phAt > 3.2 then
     RB.ex = RB.ex % #RB.EXAMPLES + 1
     RB.phShow(RB.example(), true)
    end
   end
  end)
 end)() end

 pill.deckRefresh[2] = function()
  local count = #registry()
  subtitle.Text = count > 0 and (count .. " commands ready") or "Loading your commands"
  for n, s in steppers do
   local v = tonumber(s[2]())
   stepValues[n].Text = v and tostring(math.floor(v + 0.5)) or "-"
  end
  if L.away then L.away = false; P.load(); L.togAt = 0; built = false end
  if not built or count ~= built then built = count; refreshList() end
  pcall(S.sync, false)
 end
 task.spawn(function()
  while wrapSg.Parent do
   G.hook()
   if pill.deckMode == 2 then pcall(pill.deckRefresh[2]) else L.away = true end
   task.wait(0.5)
  end
 end)
 task.spawn(function()
  local run = game:GetService("RunService")
  while wrapSg.Parent do
   run.RenderStepped:Wait()
   if pill.deckMode == 2 then pcall(L.track) end
  end
 end)
 end
 _G._nv_queueTab(2, build)
end
