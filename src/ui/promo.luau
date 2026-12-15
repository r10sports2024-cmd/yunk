return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
 local gui = _G._nv_stageGui
 if not gui then return end
 local kit = _G._nv_kit
 local SUBTLE = (kit and kit.SUBTLE) or Color3.fromRGB(150, 150, 156)
 local WHITE, INK = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20)
 local BOLD, MED = Enum.Font.GothamBold, Enum.Font.GothamMedium
 local uis = game:GetService("UserInputService")
 local tweenService = game:GetService("TweenService")
 local textService = game:GetService("TextService")
 local hs = game:GetService("HttpService")
 local DISCORD, INVITE = "https://discord.gg/prismsoftworks", "prismsoftworks"
 local PURCHASE = "https://novoline.pro/purchase"
 local STATE_FILE = "Yunk/promo.txt"
 local DUR, HC, HE = 6.5, 74, 118
 local gatedRun = _G._nvDiscordHoldUi == true
 local P = {
  i = 0, t = 0, state = "wait", open = false, a = 0, rowA = 0, geo = "", hold = 0,
  segs = {}, chips = {}, rowW = 0,
  w = {x = 120, v = 0, g = 120}, h = {x = 36, v = 0, g = 36}, y = {x = -44, v = 0, g = 10},
 }
 local M = {}
 local slides = {}

 local function ease(cur, goal, rate, dt) return cur + (goal - cur) * (1 - math.exp(-rate * dt)) end
 local function lerp(a, b, k) return a + (b - a) * k end
 local function tw(o, t, goals, style)
  local ok, tn = pcall(function()
   return tweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goals)
  end)
  if ok and tn then tn:Play() end
 end
 local function textW(s, font, size)
  local ok, v = pcall(function() return textService:GetTextSize(s, size, font, Vector2.new(1000, 40)) end)
  return ok and math.ceil(v.X) or #s * 7
 end
 local function label(parent, text, font, size, color, x, y, w, h)
  local l = createInstance("TextLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    Font = font,
    TextSize = size,
    TextColor3 = color,
    Text = text,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    ZIndex = 7,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
  })
  return l
 end
 local function icon(parent, name, size, x, y, color)
  local i = createInstance("ImageLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(size, size),
    ScaleType = Enum.ScaleType.Fit,
    ImageColor3 = color,
    ZIndex = 7,
  })
  if x then i.Position = UDim2.fromOffset(x, y)
  else i.AnchorPoint = Vector2.new(0.5, 0.5); i.Position = UDim2.fromScale(0.5, 0.5) end
  if _G._nv_lazyFluent then _G._nv_lazyFluent(i, name) end
  return i
 end
 local function copy(s)
  local f = setclipboard or toclipboard
  if f then pcall(f, s) end
 end
 local function copiedBefore()
  local ok, v = pcall(function() return isfile(STATE_FILE) and readfile(STATE_FILE) or "" end)
  return ok and type(v) == "string" and v:find("discord=1", 1, true) ~= nil
 end
 local function rememberCopied()
  pcall(function()
   if not isfolder("Yunk") then makefolder("Yunk") end
   writefile(STATE_FILE, "discord=1")
  end)
 end
 local function openInApp()
  task.spawn(function()
   pcall(function()
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if type(req) ~= "function" then return end
    req({
     Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
     Headers = {["Content-Type"] = "application/json", ["Origin"] = "https://discord.com"},
     Body = hs:JSONEncode({cmd = "INVITE_BROWSER", args = {code = INVITE}, nonce = hs:GenerateGUID(false)}),
    })
   end)
  end)
 end
 local function openPlus()
  if _G._nv_setWrapVisible then pcall(_G._nv_setWrapVisible, true) end
  task.delay(0.08, function() if type(_nvL.setActiveTab) == "function" then pcall(_nvL.setActiveTab, 7, true) end end)
 end

 local SPEC = {
  {key = "discord", icon = "discord", btnIcon = "copy", chip = "Discord",
   bg = Color3.fromRGB(26, 30, 66), fg = Color3.fromRGB(122, 138, 255),
   title = "Join our Discord", sub = "Giveaways, early updates and help", btn = "Copy invite", doneBtn = "Copied",
   doneSub = "Invite copied, paste it in Discord"},
  {key = "plus", icon = "sparkle", btnIcon = "sparkle", chip = "Plus",
   bg = Color3.fromRGB(38, 28, 62), fg = Color3.fromRGB(168, 120, 255),
   title = "Yunk Plus", sub = "Exclusive commands, perks and early features", btn = "Get Plus", doneBtn = "Link copied",
   doneSub = "Open yunk.pro/purchase"},
  {key = "tags", icon = "verified", btnIcon = "link", chip = "Nametags",
   bg = Color3.fromRGB(56, 46, 12), fg = Color3.fromRGB(245, 197, 66),
   title = "Custom nametags", sub = "Stand out in every server with your own tag", btn = "Get a tag", doneBtn = "Link copied",
   doneSub = "Open yunk.pro/purchase"},
 }

 function M.bottom()
  local f = _G._nv_islandBottom
  if type(f) ~= "function" then return nil end
  local ok, v = pcall(f)
  return ok and tonumber(v) or nil
 end

 function P.build()
  local sg = createInstance("ScreenGui", {
    Name = "NV_Promo",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 58,
  })
  if _G._nv_stealthParent then pcall(_G._nv_stealthParent, sg) end
  if not sg.Parent then
   pcall(function() sg.Parent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui") end)
  end
  if not sg.Parent then pcall(function() sg.Parent = game:GetService("CoreGui") end) end
  P.sg = sg
  local root = createInstance("CanvasGroup", {
    Name = "Promo",
    Size = UDim2.fromOffset(120, 36),
    Position = UDim2.new(0.5, -60, 0, -44),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    GroupTransparency = 1,
    ZIndex = 1,
    Parent = sg,
  })
  P.root = root
  P.corner = createInstance("UICorner", { Parent = root, CornerRadius = UDim.new(0, 28) })
  if _G._nv_glass then pcall(_G._nv_glass, root, 28) end
  if _nvL.popRoots then _nvL.popRoots[root] = true end
  if _G._nv_applyUiOpacity then _G._nv_applyUiOpacity() end
  local surface = root:FindFirstChild("Surface")
  if surface then P.surfCorner = surface:FindFirstChildOfClass("UICorner")
  else root.BackgroundColor3 = Color3.fromRGB(16, 16, 18); root.BackgroundTransparency = 0 end
  P.shadow = root:FindFirstChild("DarkGlow")
  local sheen = createInstance("Frame", {
    Parent = root,
    Name = "Sheen",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    ZIndex = 3,
    Visible = false,
  })
  P.sheenCorner = createInstance("UICorner", { Parent = sheen })
  local g = createInstance("UIGradient", {
    Parent = sheen,
    Rotation = 18,
    Offset = Vector2.new(-1, 0),
    Transparency = NumberSequence.new({
   NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.86),
   NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1),
  }),
  })
  P.sheen, P.sheenGrad = sheen, g
  local hit = createInstance("TextButton", {
    Parent = root,
    Name = "Hit",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 3,
  })
  P.hit = hit
  local bar = createInstance("Frame", {
    Parent = root,
    Name = "Progress",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, HC - 12),
    Size = UDim2.new(1, -56, 0, 2),
    ZIndex = 5,
  })
  local list = createInstance("UIListLayout", {
    Parent = bar,
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
  })
  local n = #slides
  for k = 1, n do
   local seg = createInstance("Frame", {
     Parent = bar,
     LayoutOrder = k,
     Size = UDim2.new(1 / n, -4 * (n - 1) / n, 1, 0),
     BorderSizePixel = 0,
     BackgroundColor3 = Color3.new(1, 1, 1),
     BackgroundTransparency = 0.86,
     ZIndex = 5,
   })
   createInstance("UICorner", { Parent = seg, CornerRadius = UDim.new(1, 0) })
   local fill = createInstance("Frame", {
     Parent = seg,
     Size = UDim2.fromScale(0, 1),
     BorderSizePixel = 0,
     BackgroundColor3 = WHITE,
     BackgroundTransparency = 0.2,
     ZIndex = 6,
   })
   createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
   P.segs[k] = {fill = fill, k = -1}
  end
  local row = createInstance("CanvasGroup", {
    Parent = root,
    Name = "Row",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, HC - 2),
    Size = UDim2.new(1, 0, 0, HE - HC + 2),
    GroupTransparency = 1,
    Visible = false,
    ZIndex = 6,
  })
  P.row = row
 end

 function P.buildSlide(s)
  local L = createInstance("CanvasGroup", {
    Parent = P.root,
    Name = "Slide_" .. s.key,
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, HC),
    ZIndex = 4,
    Visible = false,
    GroupTransparency = 1,
  })
  s.layer, s.subNow = L, s.sub
  local tile = kit.softButton(L, 14, 12, 40, 40, nil, nil, 13, true)
  tile.ZIndex = 5
  tile.Active = false
  s.tile = tile
  s.pop = createInstance("UIScale", { Parent = tile })
  s.glyph = icon(tile, s.icon, 22, nil, nil, WHITE)
  s.glyph.ZIndex = 22
  s.titleL = label(L, s.title, BOLD, 14, WHITE, 66, 14, 200, 18)
  s.subL = label(L, s.sub, MED, 12, SUBTLE, 66, 33, 200, 16)
  local pill = createInstance("TextButton", {
    Parent = L,
    Name = "Action",
    Text = "",
    AutoButtonColor = false,
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -14, 0, 32),
    Size = UDim2.fromOffset(100, 32),
    ZIndex = 6,
  })
  createInstance("UICorner", { Parent = pill, CornerRadius = UDim.new(1, 0) })
  s.pill = pill
  s.pillIcon = icon(pill, s.btnIcon, 14, 12, 9, INK)
  s.pillText = label(pill, s.btn, BOLD, 13, INK, 32, 0, 60, 32)
  pill.MouseEnter:Connect(function() tw(pill, 0.15, {BackgroundTransparency = 0.12}) end)
  pill.MouseLeave:Connect(function() tw(pill, 0.15, {BackgroundTransparency = 0}) end)
  pill.Activated:Connect(function() P.act(s) end)
  if _G._nv_pressable then pcall(_G._nv_pressable, pill, 0.94) end
 end

 function P.buildRow()
  local x = 12
  for k, s in slides do
   local w = textW(s.chip, BOLD, 12) + 26
   local b = createInstance("TextButton", {
     Parent = P.row,
     AutoButtonColor = false,
     BorderSizePixel = 0,
     Font = BOLD,
     TextSize = 12,
     Text = s.chip,
     Position = UDim2.fromOffset(x, 8),
     Size = UDim2.fromOffset(w, 28),
     ZIndex = 7,
     BackgroundColor3 = WHITE,
   })
   createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
   b.Activated:Connect(function()
    if P.touchOpen then P.touchOpen = os.clock() end
    P.show(k)
   end)
   if _G._nv_pressable then pcall(_G._nv_pressable, b, 0.94) end
   P.chips[k] = b
   x += w + 6
  end
  local nw = textW("Not now", MED, 12) + 24
  local no = createInstance("TextButton", {
    Parent = P.row,
    AutoButtonColor = false,
    BorderSizePixel = 0,
    Font = MED,
    TextSize = 12,
    Text = "Not now",
    TextColor3 = SUBTLE,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 8),
    Size = UDim2.fromOffset(nw, 28),
    ZIndex = 7,
  })
  createInstance("UICorner", { Parent = no, CornerRadius = UDim.new(1, 0) })
  no.MouseEnter:Connect(function() tw(no, 0.15, {BackgroundTransparency = 0.92}) end)
  no.MouseLeave:Connect(function() tw(no, 0.15, {BackgroundTransparency = 1}) end)
  no.Activated:Connect(function() P.leave() end)
  P.rowW = x - 6 + 16 + nw + 12
 end
 function P.paintChips()
  for k, b in P.chips do
   local on = k == P.i
   b.BackgroundTransparency = on and 0 or 0.92
   b.TextColor3 = on and INK or SUBTLE
  end
 end

 function P.layout(s)
  local text = s.done and s.doneBtn or s.btn
  local pw = 32 + textW(text, BOLD, 13) + 15
  local cw = math.max(textW(s.title, BOLD, 14), textW(s.subNow, MED, 12))
  local vw = P.sg and P.sg.AbsoluteSize.X or 0
  if vw < 200 then vw = 1280 end
  local w = math.clamp(66 + cw + 18 + pw + 14, 300, math.min(480, vw - 24))
  w = 2 * math.floor(w / 2 + 0.5)
  s.w = w
  local room = math.max(40, w - 66 - 18 - pw - 14)
  s.titleL.Size = UDim2.fromOffset(room, 18); s.subL.Size = UDim2.fromOffset(room, 16)
  s.pillText.Text = text; s.pillText.Size = UDim2.fromOffset(pw - 32, 32)
  return pw
 end
 function P.act(s)
  P.hold = os.clock() + 3
  if s.key == "discord" then
   copy(DISCORD); openInApp(); rememberCopied()
  else
   copy(PURCHASE)
  end
  if s.done then return end
  s.done, s.subNow = true, s.doneSub
  s.subL.Text = s.doneSub
  if _G._nv_lazyFluent then _G._nv_lazyFluent(s.pillIcon, "check") end
  tw(s.pill, 0.35, {Size = UDim2.fromOffset(P.layout(s), 32)})
 end
 function P.body(s)
  if s.key == "plus" then P.hold = os.clock() + 3; openPlus() else P.act(s) end
 end
 function P.show(k)
  local old, s = slides[P.i], slides[k]
  if not s or old == s then return end
  P.i, P.t = k, 0
  if old then
   local L = old.layer
   tw(L, 0.18, {GroupTransparency = 1, Position = UDim2.fromOffset(0, -6)}, Enum.EasingStyle.Quad)
   task.delay(0.2, function() if slides[P.i] ~= old then L.Visible = false end end)
  end
  s.pill.Size = UDim2.fromOffset(P.layout(s), 32)
  local L = s.layer
  L.Visible = true; L.GroupTransparency = 1; L.Position = UDim2.fromOffset(0, 8)
  task.delay(old and 0.1 or 0.18, function()
   if slides[P.i] == s and P.state == "live" then tw(L, 0.45, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)}) end
  end)
  s.pop.Scale = 0.55
  tw(s.pop, 0.6, {Scale = 1}, Enum.EasingStyle.Back)
  P.sheenT = old and 0 or -0.25
  P.paintChips()
 end
 function P.nextIndex(from)
  for j = from + 1, #slides do
   if not (slides[j].key == "plus" and _G._nv_plus_perms == true) then return j end
  end
  return nil
 end
 function P.leave()
  if P.state ~= "live" then return end
  P.state, P.open, P.touchOpen = "leaving", false, nil
  local s = slides[P.i]
  if s then tw(s.layer, 0.2, {GroupTransparency = 1}, Enum.EasingStyle.Quad) end
 end
 function P.over()
  if uis.TouchEnabled and not uis.MouseEnabled then return false end
  local m = uis:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset()
  local p, sz = P.root.AbsolutePosition, P.root.AbsoluteSize
  return m.X >= p.X - 8 and m.X <= p.X + sz.X + 8 and m.Y >= p.Y - 8 and m.Y <= p.Y + sz.Y + 8
 end
 function P.wire()
  P.hit.Activated:Connect(function(input)
   if P.state ~= "live" then return end
   local touch = typeof(input) == "Instance" and input.UserInputType == Enum.UserInputType.Touch
   if touch and not P.open then P.open, P.touchOpen = true, os.clock(); return end
   local s = slides[P.i]
   if s then P.body(s) end
  end)
 end

 local function spring(s, dt, omega, zeta)
  dt = math.min(dt, 0.1)
  local n = math.clamp(math.ceil(dt * 240), 1, 24)
  local h = dt / n
  for _ = 1, n do
   s.v += (-omega * omega * (s.x - s.g) - 2 * zeta * omega * s.v) * h
   s.x += s.v * h
  end
  if math.abs(s.x - s.g) < 0.05 and math.abs(s.v) < 0.5 then s.x, s.v = s.g, 0 end
 end
 function P.hoverStep(now)
  if P.state ~= "live" then return end
  if P.touchOpen then
   if now - P.touchOpen > 6 then P.touchOpen, P.open = nil, false end
   return
  end
  if P.over() then
   P.leftAt = nil; P.overAt = P.overAt or now
   if not P.open and now - P.overAt > 0.2 then P.open = true end
  else
   P.overAt = nil
   if P.open then
    P.leftAt = P.leftAt or now
    if now - P.leftAt > 0.6 then P.open = false end
   end
  end
 end
 function P.timer(dt, now)
  if P.state ~= "live" then return end
  if not (P.tucked or P.open or P.overAt or P.touchOpen or now < P.hold) then P.t += dt end
  if P.t >= DUR then
   local j = P.nextIndex(P.i)
   if j then P.show(j) else P.leave() end
  end
  for k, seg in P.segs do
   local f = k < P.i and 1 or (k == P.i and math.clamp(P.t / DUR, 0, 1) or 0)
   f = math.floor(f * 200 + 0.5) / 200
   if seg.k ~= f then seg.k = f; seg.fill.Size = UDim2.fromScale(f, 1) end
  end
 end
 function P.shape(dt)
  local s = slides[P.i]
  local leaving = P.state == "leaving"
  P.w.g = leaving and 120 or math.max(s and s.w or 300, P.open and P.rowW or 0)
  P.h.g = leaving and 36 or (P.open and HE or HC)
  local mb = M.bottom()
  P.y.g = leaving and -44 or (mb and math.max(10, mb + 8) or 10)
  local om, ze = 16, 0.78
  if leaving then om, ze = 14, 1 end
  spring(P.w, dt, om, ze); spring(P.h, dt, om, ze); spring(P.y, dt, 13, 0.8)
  local w = math.max(40, 2 * math.floor(P.w.x / 2 + 0.5))
  local h = math.max(20, math.floor(P.h.x + 0.5))
  local y = math.floor(P.y.x + 0.5)
  local vw = P.sg.AbsoluteSize.X
  local key = w .. "," .. h .. "," .. y .. "," .. vw
  if key == P.geo then return end
  P.geo = key
  P.root.Size = UDim2.fromOffset(w, h)
  P.root.Position = vw > 0 and UDim2.fromOffset(math.floor((vw - w) / 2), y) or UDim2.new(0.5, -w / 2, 0, y)
  local r = UDim.new(0, math.floor(math.min(h / 2, 28) + 0.5))
  P.corner.CornerRadius = r; P.sheenCorner.CornerRadius = r
  if P.surfCorner then P.surfCorner.CornerRadius = r end
 end
 function P.fades(dt)
  local goal = (P.state == "leaving" or P.tucked) and 0 or 1
  local a = ease(P.a, goal, goal == 1 and 9 or (P.tucked and 60 or 10), dt)
  local shown = goal == 1 or a > 0.01
  if P.root.Visible ~= shown then P.root.Visible = shown end
  if goal == 1 and a > 0.995 then a = 1 end
  if a ~= P.a then
   P.a = a
   P.root.GroupTransparency = 1 - a
   if P.shadow then pcall(function() P.shadow.Transparency = _G._nv_glowT(P.shadow, 1 - 0.55 * a) end) end
  end
  local rg = (P.open and P.h.x > HC + 24) and 1 or 0
  local ra = ease(P.rowA, rg, rg == 1 and 12 or 26, dt)
  if math.abs(ra - rg) < 0.01 then ra = rg end
  if ra ~= P.rowA then
   P.rowA = ra
   P.row.Visible = ra > 0
   P.row.GroupTransparency = 1 - ra
  end
  if P.sheenT then
   P.sheenT += dt
   local k = P.sheenT / 1.1
   if k >= 1 then P.sheenT = nil; P.sheen.Visible = false
   elseif k > 0 then
    P.sheen.Visible = true
    local e = k < 0.5 and 2 * k * k or 1 - (-2 * k + 2) ^ 2 / 2
    P.sheenGrad.Offset = Vector2.new(lerp(-1, 1, e), 0)
   end
  end
 end
 function P.stop()
  if P.conn then P.conn:Disconnect(); P.conn = nil end
  if P.sg then pcall(function() P.sg:Destroy() end); P.sg = nil end
  P.state = "done"
 end
 local function frame(dt)
  local now = os.clock()
  local bar = _G._nv_islandBar
  P.tucked = P.state == "live" and bar ~= nil and bar.covers ~= nil and bar.covers()
  if P.tucked then
   P.open, P.touchOpen, P.overAt = false, nil, nil
  else
   P.hoverStep(now)
  end
  P.timer(dt, now)
  P.shape(dt)
  P.fades(dt)
  if P.state == "leaving" and P.a < 0.01 then P.stop() end
 end

 function P.start()
  local discordLast = gatedRun or copiedBefore()
  local tail = nil
  for _, s in SPEC do
   if s.key == "plus" and _G._nv_plus_perms == true then continue end
   if s.key == "discord" and discordLast then tail = s else slides[#slides + 1] = s end
  end
  if tail then slides[#slides + 1] = tail end
  P.build()
  for _, s in slides do P.buildSlide(s) end
  P.buildRow(); P.wire()
  P.state = "live"
  P.show(1)
  P.conn = game:GetService("RunService").RenderStepped:Connect(function(dt)
   if not gui.Parent then P.stop(); return end
   local ok, err = pcall(frame, dt)
   if not ok and not P.warned then P.warned = true; warn("Yunk promo: " .. tostring(err)) end
  end)
 end

 task.spawn(function()
  local t0 = os.clock()
  while gui.Parent and not (type(_G._nvBoot) == "table" and _G._nvBoot.welcomeDone) and os.clock() - t0 < 50 do task.wait(0.25) end
  task.wait(1)
  local t1 = os.clock()
  while gui.Parent and os.clock() - t1 < 300
   and (_G._nvDiscordHoldUi == true or (type(_G._nvBoot) == "table" and _G._nvBoot.tutorialOpen == true)) do
   task.wait(0.25)
  end
  task.wait(gatedRun and 2.5 or 1.2)
  if not gui.Parent then return end
  local suggest = _G._nv_suggest
  if suggest and suggest.hasCard then
   local ok, has = pcall(suggest.hasCard)
   if ok and has then return end
  end
  local ok, err = pcall(P.start)
  if not ok then warn("Yunk promo: " .. tostring(err)); pcall(P.stop) end
 end)
 gui.Destroying:Connect(function() pcall(P.stop) end)
end
