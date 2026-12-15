return function(env)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local players = env.players
local tween = env.tween
 local kit = _G._nv_kit
 if type(kit) ~= "table" or type(_G._nv_decks) ~= "table" then return end
 local function build()
 local SUBTLE = kit.SUBTLE
 local WHITE, INK = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20)
 local quick = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local textService = game:GetService("TextService")
 local lp = players.LocalPlayer
 local deck = {}
 _G._nv_decks[7] = deck
 _G._nv_micro.gradientText((kit.title(deck, "Plus", "Commands that work on other Yunk users")))

 local function P() return type(_G._nv_plus) == "table" and _G._nv_plus or nil end
 local function client() local p = P(); return p and p.client() or nil end
 local function cmdList() local p = P(); return p and p.cmds or {} end
 local function cdLeft(name) local p = P(); return p and p.cdLeft(name) or 0 end
 local function fmtCd(sec) local p = P(); return p and p.fmtCd(sec) or string.format("%.1fs", tonumber(sec) or 0) end
 local function hasPerm()
  local cl = client()
  if type(cl) ~= "table" or type(cl.can_use_commands) ~= "function" then return false end
  local ok, v = pcall(cl.can_use_commands)
  return ok and v == true
 end

 local S = {users = {}, selected = nil, perm = _G._nv_plus_perms == true, here = 0}
 local paintTarget, paintStatus

 local status = kit.card(deck, "PlusStatus", "tr", 0, 0, 300, 44)
 local statusIcon = kit.icon(status, "sparkle", 16, 16, 14)
 local statusText = kit.text(status, "Connecting", Enum.Font.GothamBold, 15, C.TEXT, 40, 0, 120, 44)
 local hereText = kit.text(status, "0 users here", Enum.Font.GothamMedium, 12, SUBTLE, 150, 1, 132, 44, Enum.TextXAlignment.Right)

 local actions = kit.card(deck, "PlusActions", "bl", 0, 0, 520, 360)
 local T = {}
 ;(function()
  T.faceBg = createInstance("Frame", {
    Parent = actions,
    Name = "FaceBack",
    Position = UDim2.fromOffset(18, 18),
    Size = UDim2.fromOffset(44, 44),
    BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(40, 40, 44),
    ZIndex = 19,
  })
  createInstance("UICorner", { Parent = T.faceBg, CornerRadius = UDim.new(0, 14) })
  if _G._nv_toneFill then _G._nv_toneFill(T.faceBg, 0.4) end
  T.face = createInstance("ImageLabel", {
    Parent = actions,
    Position = UDim2.fromOffset(18, 18),
    Size = UDim2.fromOffset(44, 44),
    BorderSizePixel = 0,
    BackgroundTransparency = 1,
    ZIndex = 20,
    Image = "",
  })
  createInstance("UICorner", { Parent = T.face, CornerRadius = UDim.new(0, 14) })
  T.placeholder = kit.icon(T.face, "person", 20, 12, 12, Color3.fromRGB(96, 96, 102))
  T.name = kit.text(actions, "Choose a user", Enum.Font.GothamBold, 16, C.TEXT, 74, 17, 230, 20)
  T.user = kit.text(actions, "Pick someone from the list", Enum.Font.GothamMedium, 12, SUBTLE, 74, 40, 230, 16)
  T.linkIcon = kit.icon(actions, "verified", 12, 74, 42, SUBTLE)
  T.link = kit.text(actions, "Connected through Yunk", Enum.Font.GothamMedium, 12, SUBTLE, 90, 40, 214, 16)
  T.cd = kit.text(actions, "", Enum.Font.GothamBold, 14, SUBTLE, 302, 18, 200, 44, Enum.TextXAlignment.Right)
  T.buy = kit.softButton(actions, 520 - 18 - 112, 22, 112, 36, function()
   local copy = type(setclipboard) == "function" and setclipboard or type(toclipboard) == "function" and toclipboard
   local copied = copy and pcall(copy, "https://novoline.pro/purchase")
   _nvL.notify("Yunk Plus", copied and "Purchase link copied, yunk.pro/purchase" or "Visit yunk.pro/purchase", 4)
  end, WHITE, 18)
  kit.icon(T.buy, "sparkle", 14, 14, 11, INK).ZIndex = 22
  kit.text(T.buy, "Get Plus", Enum.Font.GothamBold, 13, INK, 34, 0, 70, 36).ZIndex = 22
 end)()

 local TILE = {
  freeze = {"snowflake", Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
  bring = {"personleft", Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
  fakeban = {"prohibited", Color3.fromRGB(62, 20, 24), Color3.fromRGB(255, 96, 96)},
  flashbang = {"flash", Color3.fromRGB(62, 36, 16), Color3.fromRGB(255, 150, 50)},
  weed = {"leaf", Color3.fromRGB(20, 48, 24), Color3.fromRGB(110, 220, 120)},
  drunk = {"beer", Color3.fromRGB(56, 46, 12), Color3.fromRGB(245, 197, 66)},
  flip = {"rotate", Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
  spasm = {"pulse", Color3.fromRGB(58, 22, 46), Color3.fromRGB(255, 110, 180)},
 }
 local tiles = {}
 ;(function()
  local TW, TH, GAP = 113, 128, 12
  for n, cmd in cmdList() do
   local col, row = (n - 1) % 4, (n - 1) // 4
   if row > 1 then break end
   local spec = TILE[cmd.name] or {"flash"}
   local t = {cmd = cmd, sentUntil = 0, tinted = spec[2] ~= nil}
   t.button = kit.softButton(actions, 16 + col * (TW + GAP), 76 + row * (TH + GAP), TW, TH, function()
    if not S.perm then
     _nvL.notify("Yunk Plus", "Plus commands need Yunk Plus. Get it at yunk.pro/purchase", 4)
     return
    end
    if not t.ok or not S.selected then return end
    local p = P()
    if not p then return end
    local payload = {}
    for k, v in cmd.payload or {} do payload[k] = v end
    p.fire(S.selected, cmd.name, payload)
    t.sentUntil = os.clock() + 1.2
    local lift = t.button:FindFirstChild("Lift")
    if lift then lift.BackgroundTransparency = 0.8; tween(lift, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}) end
   end, spec[2], 18)
   t.icon = kit.icon(t.button, spec[1], 22, 16, 16, spec[3] or C.TEXT); t.icon.ZIndex = 22
   t.label = kit.text(t.button, cmd.label, Enum.Font.GothamBold, 14, C.TEXT, 16, TH - 46, TW - 28, 18); t.label.ZIndex = 22
   t.state = kit.text(t.button, "", Enum.Font.GothamMedium, 11, t.tinted and C.SUB or SUBTLE, 16, TH - 26, TW - 28, 14); t.state.ZIndex = 22
   tiles[#tiles + 1] = t
  end
 end)()

 local usersCard = kit.card(deck, "PlusUsers", "br", 0, 0, 330, 360)
 kit.text(usersCard, "Yunk users", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 200, 18)
 local countText = kit.text(usersCard, "", Enum.Font.GothamBold, 14, SUBTLE, 220, 16, 92, 18, Enum.TextXAlignment.Right)

 local search = createInstance("Frame", {
   Parent = usersCard,
   Position = UDim2.fromOffset(12, 44),
   Size = UDim2.fromOffset(306, 36),
   BorderSizePixel = 0,
   BackgroundColor3 = Color3.new(1, 1, 1),
   BackgroundTransparency = 0.95,
   ZIndex = 20,
 })
 createInstance("UICorner", { Parent = search, CornerRadius = UDim.new(0, 18) })
 kit.icon(search, "search", 14, 14, 11, SUBTLE)
 local box = createInstance("TextBox", {
   Parent = search,
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Font = Enum.Font.GothamMedium,
   TextSize = 13,
   TextColor3 = C.TEXT,
   PlaceholderColor3 = Color3.fromRGB(118, 118, 124),
   PlaceholderText = "Search display name or @username",
   Text = "",
   ClearTextOnFocus = false,
   TextXAlignment = Enum.TextXAlignment.Left,
   TextTruncate = Enum.TextTruncate.AtEnd,
   Position = UDim2.fromOffset(36, 0),
   Size = UDim2.fromOffset(258, 36),
   ZIndex = 21,
 })

 local list = createInstance("ScrollingFrame", {
   Parent = usersCard,
   Name = "PlusUserList",
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Position = UDim2.fromOffset(6, 90),
   Size = UDim2.fromOffset(318, 264),
   ScrollBarThickness = 0,
   CanvasSize = UDim2.new(),
   AutomaticCanvasSize = Enum.AutomaticSize.Y,
   ZIndex = 20,
 })
 local layout = createInstance("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
 if _G._nv_scrollFade then pcall(_G._nv_scrollFade, list) end

 local empty = createInstance("Frame", {
   Parent = usersCard,
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Position = UDim2.fromOffset(18, 140),
   Size = UDim2.fromOffset(294, 150),
   ZIndex = 20,
   Visible = false,
 })
 local emptyTile = kit.softButton(empty, 123, 0, 48, 48, nil, nil, 15)
 kit.icon(emptyTile, "people", 22, 13, 13, C.TEXT).ZIndex = 22
 local emptyTitle = kit.text(empty, "Nobody here yet", Enum.Font.GothamBold, 14, C.TEXT, 0, 62, 294, 18, Enum.TextXAlignment.Center)
 local emptyBody = kit.text(empty, "", Enum.Font.GothamMedium, 12, SUBTLE, 17, 84, 260, 48, Enum.TextXAlignment.Center)
 emptyBody.TextWrapped = true; emptyBody.TextTruncate = Enum.TextTruncate.None; emptyBody.TextYAlignment = Enum.TextYAlignment.Top

 local function paintPerm()
  T.buy.Visible = not S.perm
  T.cd.Visible = S.perm
 end
 paintPerm()

 paintStatus = function()
  local p = P()
  local state = p and p.state() or "connecting"
  local cl = client()
  local word
  if S.perm then word = "Plus active"
  elseif not cl and state == "missing" then word = "Offline"
  elseif not cl then word = "Connecting"
  else word = "No Plus" end
  if statusText.Text ~= word then statusText.Text = word end
  statusIcon.ImageColor3 = S.perm and WHITE or SUBTLE
  hereText.Text = S.here .. (S.here == 1 and " user here" or " users here")
  local gCD = cdLeft("global")
  T.cd.Text = (S.perm and gCD > 0) and ("Cooldown " .. fmtCd(gCD)) or (#cmdList() .. " commands")
 end

 local U = {}
 function U.paintRow(u)
  local on = S.selected == u.uid
  tween(u.row, quick, {BackgroundTransparency = on and 0 or 1})
  local rim = u.row:FindFirstChildOfClass("UIStroke"); if rim then rim.Enabled = on end
  u.check.Visible = on
 end
 function U.select(uid)
  S.selected = (S.selected ~= uid) and uid or nil
  for _, u in S.users do U.paintRow(u) end
  paintTarget()
 end
 function U.make(uid)
  local u = {uid = uid, display = tostring(uid), name = tostring(uid)}
  local inGame = players:GetPlayerByUserId(uid)
  if inGame then u.display, u.name = inGame.DisplayName, inGame.Name end
  u.row = kit.softButton(list, 0, 0, 318, 52, function() U.select(uid) end, nil, 12)
  u.row.BackgroundTransparency = 1
  local rim = u.row:FindFirstChildOfClass("UIStroke"); if rim then rim.Enabled = false end
  local face = createInstance("ImageLabel", {
    Parent = u.row,
    Position = UDim2.fromOffset(10, 8),
    Size = UDim2.fromOffset(36, 36),
    BorderSizePixel = 0,
    BackgroundColor3 = Color3.fromRGB(40, 40, 44),
    ZIndex = 22,
  })
  _G._nv_setThumb(face, uid, "AvatarHeadShot", 150)
  createInstance("UICorner", { Parent = face, CornerRadius = UDim.new(1, 0) })
  u.nameLbl = kit.text(u.row, u.display, Enum.Font.GothamBold, 13, C.TEXT, 58, 10, 220, 16); u.nameLbl.ZIndex = 22
  u.userLbl = kit.text(u.row, "@" .. u.name, Enum.Font.GothamMedium, 11, SUBTLE, 58, 28, 220, 14); u.userLbl.ZIndex = 22
  u.check = kit.icon(u.row, "check", 14, 290, 19, C.TEXT); u.check.ZIndex = 22; u.check.Visible = false
  if not inGame then
   task.spawn(function()
    local ok, n = pcall(function() return players:GetNameFromUserIdAsync(uid) end)
    if ok and n and u.row.Parent then
     u.display, u.name = n, n
     u.nameLbl.Text = n; u.userLbl.Text = "@" .. n
     U.layout()
     if S.selected == uid then paintTarget() end
    end
   end)
  end
  S.users[uid] = u
  return u
 end
 function U.layout()
  local q = box.Text:lower():match("^%s*(.-)%s*$"):gsub("^@", "")
  local sorted = {}
  for _, u in S.users do sorted[#sorted + 1] = u end
  table.sort(sorted, function(a, b)
   local av, bv = a.display:lower(), b.display:lower()
   if av == bv then return a.uid < b.uid end
   return av < bv
  end)
  local shown = 0
  for n, u in sorted do
   local match = q == "" or u.display:lower():find(q, 1, true) ~= nil or u.name:lower():find(q, 1, true) ~= nil
    or tostring(u.uid):find(q, 1, true) ~= nil
   u.row.Visible = match
   u.row.LayoutOrder = n
   if match then shown += 1 end
  end
  S.here = #sorted
  countText.Text = q == "" and tostring(#sorted) or (shown .. " found")
  empty.Visible = shown == 0
  emptyTitle.Text = q ~= "" and "No matching users" or "Nobody here yet"
  emptyBody.Text = q ~= "" and "Try a display name or username."
   or "Other players running Yunk in this server will show up here automatically."
  paintStatus()
 end
 function U.refresh()
  local cl = client()
  local live = nil
  if cl and type(cl.get_active_users) == "function" then
   local ok, v = pcall(cl.get_active_users, true)
   if ok then live = v end
  end
  local seen = {}
  if type(live) == "table" then
   for _, row in live do
    if type(row) == "table" and tostring(row.job_id or "") == tostring(game.JobId) then
     local uid = tonumber(row.user_id or row.userid)
     if uid and uid > 0 and uid ~= lp.UserId then
      seen[uid] = true
      if not S.users[uid] then U.make(uid) end
     end
    end
   end
  end
  for uid, u in S.users do
   if not seen[uid] then
    S.users[uid] = nil
    u.row:Destroy()
    if S.selected == uid then S.selected = nil; paintTarget() end
   end
  end
  U.layout()
 end
 box:GetPropertyChangedSignal("Text"):Connect(function()
  list.CanvasPosition = Vector2.zero
  U.layout()
 end)

 paintTarget = function()
  local u = S.selected and S.users[S.selected]
  if u then
   _G._nv_setThumb(T.face, u.uid, "AvatarHeadShot", 150)
   T.placeholder.Visible = false
   T.name.Text = u.display
   T.user.Text = "@" .. u.name
   local w = textService:GetTextSize(T.user.Text, 12, Enum.Font.GothamMedium, Vector2.new(400, 16)).X
   w = math.min(w, 120)
   T.user.Size = UDim2.fromOffset(w, 16)
   T.linkIcon.Position = UDim2.fromOffset(74 + w + 8, 42)
   T.link.Position = UDim2.fromOffset(74 + w + 24, 40)
   T.link.Size = UDim2.fromOffset(230 - w - 24, 16)
   T.link.Visible = true; T.linkIcon.Visible = true
  else
   T.face.Image = ""
   T.placeholder.Visible = true
   T.name.Text = "Choose a user"
   T.user.Text = "Pick someone from the list"
   T.user.Size = UDim2.fromOffset(230, 16)
   T.link.Visible = false; T.linkIcon.Visible = false
  end
 end
 paintTarget()

 local function paintCooldowns()
  local gCD = cdLeft("global")
  local now = os.clock()
  for _, t in tiles do
   local left = math.max(gCD, cdLeft(t.cmd.name))
   local ok = S.perm and left <= 0
   t.ok = ok
   local text
   if not S.perm then text = "Plus only"
   elseif left > 0 then text = fmtCd(left)
   elseif not S.selected then text = "Pick a user"
   elseif now < t.sentUntil then text = "Sent"
   else text = "Ready" end
   if t.state.Text ~= text then t.state.Text = text end
   local dim = (ok and S.selected) and 0 or 0.45
   if t.label.TextTransparency ~= dim then
    t.label.TextTransparency = dim; t.icon.ImageTransparency = dim
   end
  end
  paintStatus()
 end

 local function checkPerm()
  local p = hasPerm()
  if p ~= (_G._nv_plus_perms == true) then _G._nv_plus_perms = p end
  if p ~= S.perm then S.perm = p; paintPerm() end
 end

 _G._nv_deckRefresh[7] = function()
  checkPerm()
  U.refresh()
  paintCooldowns()
 end

 task.spawn(function()
  local acc, permAcc = 2, 0
  while _G._nv_stageGui and _G._nv_stageGui.Parent do
   local dt = task.wait(0.1)
   permAcc += dt
   if permAcc >= 0.75 then permAcc = 0; pcall(checkPerm) end
   if _G._nv_deckMode() == 7 then
    acc += dt
    if acc >= 2 then acc = 0; pcall(U.refresh) end
    pcall(paintCooldowns)
   end
  end
 end)
 end
 _G._nv_queueTab(7, build)
end
