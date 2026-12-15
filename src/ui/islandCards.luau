return function(env)
 local FX, isl, conns, spring, ease = env.FX, env.isl, env.conns, env.spring, env.ease
 local createInstance = env.createInstance
 local SUBTLE, WHITE = env.SUBTLE, env.WHITE
 local uis = game:GetService("UserInputService")
 local ts = game:GetService("TextService")
 local CORAL = Color3.fromRGB(255, 96, 96)
 local BLACK = Color3.new(0, 0, 0)
 local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
 local NK = NumberSequenceKeypoint.new
 local WHEEL = Enum.UserInputType.MouseWheel
 local TOUCH = Enum.UserInputType.Touch
 local MOUSE1 = Enum.UserInputType.MouseButton1

 local function lerp(a, b, k) return a + (b - a) * k end
 local function unit(t) return math.clamp(t, 0, 1) end
 local function quart(t) t = unit(t); return 1 - (1 - t) ^ 4 end
 local function even(v) return 2 * math.ceil(v / 2) end
 local function str(v) return v ~= nil and tostring(v) or "" end
 local function set(o, prop, v)
  if math.abs(o[prop] - v) > 0.004 then o[prop] = v end
 end
 local function widthOf(s, size, font)
  if s == "" then return 0 end
  local ok, v = pcall(function() return ts:GetTextSize(s, size, font, Vector2.new(4000, 400)).X end)
  return ok and math.ceil(v) or math.ceil(#s * size * 0.55)
 end
 local function heightOf(s, size, font, w)
  local ok, v = pcall(function() return ts:GetTextSize(s, size, font, Vector2.new(w, 4000)).Y end)
  return ok and math.ceil(v) or size + 3
 end
 local function escape(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
 end
 local function fluent(img, name)
  if _G._nv_lazyFluent and name then pcall(_G._nv_lazyFluent, img, name) end
 end
 local function thumbnail(img, id)
  if _G._nv_setThumb and id then pcall(_G._nv_setThumb, img, id, "AvatarHeadShot", 150) end
 end

 local S = {
  phase = "off", a = 0, rows = {}, rowBy = {}, m = {}, open = false, p = 0, doneK = 0, glowK = 0, faceA = 1, bound = false,
  w = {x = 120, v = 0, g = 120}, h = {x = 36, v = 0, g = 36}, y = {x = 10, v = 0, g = 10},
  sc = {x = 0, v = 0, g = 0}, ts = {x = 1, v = 0, g = 1}, ck = {x = 0, v = 0, g = 0}, mk = {x = 0, v = 0, g = 0},
  cx = 0, shownAt = 0, openAt = 0, closedAt = -9, idleAt = 0, scrolledAt = -9, barA = 0, bindRetry = 0,
  fg = Color3.new(1, 1, 1), bg = Color3.fromRGB(60, 60, 62), geo = "",
  TOP = 10, GAP = 8, MAXW = 460, MAXROWS = 5, HEAD = 50, ROW = 28, STEP = 30, CHROME = 79,
  cards = {}, seq = 0, steps = {}, stops = {}, stages = {}, fillK = 0,
 }
 local Cards = {
  PRIORITY = {bind = 95, alert = 90, value = 80, autoexec = 70, friend = 60, target = 50, voice = 40, toggles = 30},
 }
 local Card = {}
 Card.__index = Card

 local function fire(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, res = pcall(fn, ...)
  if ok then return res end
  if not S.warned then S.warned = true; warn("Yunk island card: " .. tostring(res)) end
  return nil
 end
 local function label(parent, font, size, color)
  local l = isl.label(parent, font, size, color, 0, 0, 0, 0)
  l.TextTruncate = Enum.TextTruncate.None
  return l
 end
 local function rim(parent, seq)
  local s = createInstance("UIStroke", {
    Parent = parent,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = WHITE,
    Thickness = 1,
  })
  pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  createInstance("UIGradient", { Parent = s, Rotation = 90, Transparency = seq })
  return s
 end

 function S.tint()
  local view = S.card and S.card.view
  local over = view and view.tint
  local c = typeof(over) == "Color3" and over or isl.themeFg()
  local h, s, v = c:ToHSV()
  return Color3.fromHSV(h, math.min(s, 0.72), math.max(v, 0.9)), Color3.fromHSV(h, math.min(s, 0.75), 0.24)
 end
 function S.paint(force)
  local fg, bg = S.tint()
  if not force and (S.fg.R - fg.R) ^ 2 + (S.fg.G - fg.G) ^ 2 + (S.fg.B - fg.B) ^ 2 < 0.00002 then return end
  S.fg = force and fg or S.fg:Lerp(fg, 0.12)
  S.bg = force and bg or S.bg:Lerp(bg, 0.12)
  S.tile.BackgroundColor3 = S.bg
  S.tileIcon.ImageColor3 = S.fg
  S.tileRim.Color = S.fg
  S.wash.BackgroundColor3 = S.fg
  if S.glow then S.glow.Color = S.fg end
  for _, b in S.bars do b.BackgroundColor3 = S.fg end
  if S.status ~= "dismiss" then S.check.ImageColor3 = S.fg end
  for _, r in S.rows do S.paintRow(r) end
 end

 function S.build()
  local sg = isl.sg
  local root = createInstance("Frame", {
    Parent = sg,
    Name = "IslandCard",
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    Size = UDim2.fromOffset(120, 36),
    ZIndex = 0,
  })
  S.root = root
  S.fx = FX.group(root, nil, 0)
  FX.claim(root)
  S.corner = createInstance("UICorner", { Parent = root, CornerRadius = UDim.new(0, 18) })
  pcall(function()
   S.shadow = createInstance("UIShadow", {
     Parent = root,
     Name = "DarkGlow",
     Color = BLACK,
     BlurRadius = UDim.new(0, 30),
     Offset = UDim2.fromOffset(0, 12),
     Transparency = 1,
     ZIndex = -2,
   })
   S.shadow:SetAttribute("NvFxSkip", true)
  end)
  S.wash = createInstance("Frame", {
    Parent = root,
    Name = "Wash",
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 1,
  })
  S.wash:SetAttribute("NvNoTone", true)
  S.washCorner = createInstance("UICorner", { Parent = S.wash, CornerRadius = UDim.new(0, 18) })
  S.washSeq = NumberSequence.new({NK(0, 0.8), NK(0.3, 0.93), NK(0.62, 1), NK(1, 1)})
  S.washGrad = createInstance("UIGradient", { Parent = S.wash, Transparency = S.washSeq })
  local outline = createInstance("Frame", {
    Parent = root,
    Name = "Outline",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 30,
  })
  S.outlineCorner = createInstance("UICorner", { Parent = outline, CornerRadius = UDim.new(0, 18) })
  rim(outline, NumberSequence.new({NK(0, 0.8), NK(0.5, 0.93), NK(1, 0.89)}))
  S.hit = createInstance("TextButton", {
    Parent = root,
    Name = "Hit",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 3,
  })
  local face = createInstance("Frame", {
    Parent = root,
    Name = "Face",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
    ZIndex = 6,
  })
  S.faceFrame = face
  S.fxFace = FX.group(face, S.fx, 1)
  local tile = createInstance("Frame", {
    Parent = face,
    Name = "Tile",
    AnchorPoint = Vector2.new(0.5, 0.5),
    BorderSizePixel = 0,
    ZIndex = 6,
  })
  tile:SetAttribute("NvNoTone", true)
  S.tile = tile
  S.tileCorner = createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(0, 9) })
  S.tileRim = createInstance("UIStroke", {
    Parent = tile,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Thickness = 1,
    Transparency = 0.72,
  })
  pcall(function() S.tileRim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  pcall(function()
   S.glow = createInstance("UIShadow", {
     Parent = tile,
     Name = "Glow",
     BlurRadius = UDim.new(0, 14),
     Transparency = 1,
     ZIndex = -1,
   })
   S.glow:SetAttribute("NvFxSkip", true)
  end)
  S.tileIcon = isl.icon(tile, "code", 16, WHITE, 8)
  S.tileIcon.Size = UDim2.fromScale(0.58, 0.58)
  S.tileThumb = createInstance("ImageLabel", {
    Parent = tile,
    Name = "Thumb",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
    ZIndex = 9,
  })
  S.tileThumb:SetAttribute("NvNoTone", true)
  S.thumbCorner = createInstance("UICorner", { Parent = S.tileThumb, CornerRadius = UDim.new(0, 9) })
  S.lead = label(face, MEDIUM, 13, SUBTLE)
  S.names = label(face, BOLD, 13, WHITE)
  S.sub = label(face, MEDIUM, 12, WHITE)
  S.sub.TextYAlignment = Enum.TextYAlignment.Top
  S.chev = isl.icon(face, "chevrondown", 11, SUBTLE, 8)
  S.chev.AnchorPoint = Vector2.new(0, 0)
  S.right = label(face, BOLD, 13, SUBTLE)
  S.right.TextXAlignment = Enum.TextXAlignment.Right
  S.count = label(face, MEDIUM, 12, SUBTLE)
  S.count.TextXAlignment = Enum.TextXAlignment.Right
  S.bars = {}
  for i = 1, 3 do
   local b = createInstance("Frame", {
     Parent = face,
     AnchorPoint = Vector2.new(0.5, 0.5),
     Size = UDim2.fromOffset(2, 4),
     BorderSizePixel = 0,
     ZIndex = 8,
   })
   b:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
   S.bars[i] = b
  end
  S.check = isl.icon(face, "check", 14, WHITE, 8)
  S.meter = createInstance("Frame", {
    Parent = face,
    Name = "Meter",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 8,
  })
  S.meter:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = S.meter, CornerRadius = UDim.new(1, 0) })
  S.meterFill = createInstance("Frame", {
    Parent = S.meter,
    Name = "Fill",
    BorderSizePixel = 0,
    Size = UDim2.fromScale(0, 1),
    ZIndex = 9,
  })
  S.meterFill:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = S.meterFill, CornerRadius = UDim.new(1, 0) })
  local well = createInstance("Frame", {
    Parent = root,
    Name = "Well",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.955,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Position = UDim2.fromOffset(8, S.HEAD),
    Visible = false,
    ZIndex = 4,
  })
  well:SetAttribute("NvNoTone", true)
  S.well = well
  S.fxWell = FX.group(well, S.fx, 0)
  createInstance("UICorner", { Parent = well, CornerRadius = UDim.new(0, 16) })
  rim(well, NumberSequence.new({NK(0, 0.84), NK(0.5, 0.95), NK(1, 0.9)}))
  S.bar = createInstance("Frame", {
    Parent = well,
    Name = "Bar",
    AnchorPoint = Vector2.new(1, 0),
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 9,
  })
  S.bar:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = S.bar, CornerRadius = UDim.new(1, 0) })
 end

 function S.paintRow(r)
  local c = r.tintC or S.fg
  r.icon.ImageColor3 = c
  r.status.ImageColor3 = c
  if r.levelFill then r.levelFill.BackgroundColor3 = c end
  if r.barsF then
   for _, b in r.barsF do b.BackgroundColor3 = c end
  end
 end
 function S.clearRows()
  for _, r in S.rows do r.f:Destroy() end
  table.clear(S.rows)
  table.clear(S.rowBy)
 end
 function S.addRow(key, i)
  local f = createInstance("Frame", {
    Parent = S.well,
    Name = "Row",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, S.ROW),
    ZIndex = 5,
  })
  local tile = createInstance("Frame", {
    Parent = f,
    Name = "Tile",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.93,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(6, 4),
    Size = UDim2.fromOffset(20, 20),
    ZIndex = 6,
  })
  tile:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(0, 6) })
  local icon = isl.icon(tile, "code", 12, S.fg, 7)
  local text = label(f, BOLD, 13, WHITE)
  text.RichText = true
  text.TextYAlignment = Enum.TextYAlignment.Top
  local detail = label(f, MEDIUM, 11, CORAL)
  detail.TextWrapped = true
  detail.TextYAlignment = Enum.TextYAlignment.Top
  detail.Visible = false
  local status = isl.icon(f, "check", 13, S.fg, 7)
  status.AnchorPoint = Vector2.new(1, 0.5)
  status.Position = UDim2.new(1, -8, 0, 14)
  status.ImageTransparency = 1
  local r = {
    f = f, tile = tile, icon = icon, text = text, detail = detail, status = status,
    k = 0, k0 = 0, y = 0, h = S.ROW, textX = 34, delay = 0.04 + math.min(i - 1, 6) * 0.035,
    pop = {x = 0, v = 0, g = 0}, fresh = true,
  }
  S.rowBy[key] = r
  return r
 end
 function S.writeRow(r, d, i)
  r.d = d
  r.delay = 0.04 + math.min(i - 1, 6) * 0.035
  local name, args = str(d.name), str(d.args)
  if name ~= r.name or args ~= r.args then
   r.name, r.args = name, args
   r.cmd = args ~= "" and (name .. " " .. args) or name
   r.text.Text = escape(name) .. (args ~= "" and ('<font color="#96969C" weight="500"> ' .. escape(args) .. "</font>") or "")
   r.textW = widthOf(name, 13, BOLD) + (args ~= "" and widthOf(" " .. args, 13, MEDIUM) or 0) + 3
  end
  if d.icon ~= r.iconName then
   r.iconName = d.icon
   fluent(r.icon, d.icon)
  end
  if d.thumb ~= r.thumbId then
   r.thumbId = d.thumb
   if d.thumb and not r.thumb then
    r.thumb = createInstance("ImageLabel", {
      Parent = r.tile,
      Name = "Thumb",
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      ScaleType = Enum.ScaleType.Crop,
      Size = UDim2.fromScale(1, 1),
      ZIndex = 8,
    })
    r.thumb:SetAttribute("NvNoTone", true)
    createInstance("UICorner", { Parent = r.thumb, CornerRadius = UDim.new(0, 6) })
   end
   if r.thumb then
    r.thumb.Visible = d.thumb ~= nil
    thumbnail(r.thumb, d.thumb)
   end
  end
  local hasTile = d.icon ~= nil or d.thumb ~= nil
  r.textX = hasTile and 34 or 10
  if r.tile.Visible ~= hasTile then r.tile.Visible = hasTile end
  r.icon.Visible = d.thumb == nil
  r.text.Position = UDim2.fromOffset(r.textX, 6)
  if d.status ~= r.st then
   r.st = d.status
   if d.status == "check" or d.status == "dismiss" then
    fluent(r.status, d.status)
    if r.fresh then r.pop.x, r.pop.v, r.pop.g = 1, 0, 1 else r.pop.x, r.pop.v, r.pop.g = 0.4, 0, 1 end
    r.lp = nil
   else
    r.pop.x, r.pop.v, r.pop.g = 0, 0, 0
    r.status.ImageTransparency = 1
   end
   if d.status == "bars" and not r.barsF then
    r.barsF = {}
    for b = 1, 3 do
     local bar = createInstance("Frame", {
       Parent = r.f,
       AnchorPoint = Vector2.new(0.5, 0.5),
       BorderSizePixel = 0,
       Size = UDim2.fromOffset(2, 4),
       ZIndex = 7,
     })
     bar:SetAttribute("NvNoTone", true)
     createInstance("UICorner", { Parent = bar, CornerRadius = UDim.new(1, 0) })
     r.barsF[b] = bar
    end
   end
   if r.barsF then
    for _, b in r.barsF do b.Visible = d.status == "bars" end
   end
  end
  r.tintC = typeof(d.tint) == "Color3" and d.tint or (d.status == "dismiss" and CORAL or nil)
  r.said = d.detail ~= nil and d.detail ~= "" and tostring(d.detail) or nil
  if not r.said and r.detail.Visible then r.detail.Visible = false end
  local level = type(d.level) == "number" and unit(d.level) or nil
  if level and not r.level then
   r.level = createInstance("Frame", {
     Parent = r.f,
     Name = "Level",
     BackgroundColor3 = WHITE,
     BackgroundTransparency = 0.88,
     BorderSizePixel = 0,
     ClipsDescendants = true,
     Position = UDim2.new(0, r.textX, 1, -4),
     Size = UDim2.new(1, -r.textX - 12, 0, 2),
     ZIndex = 6,
   })
   r.level:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = r.level, CornerRadius = UDim.new(1, 0) })
   r.levelFill = createInstance("Frame", {
     Parent = r.level,
     BorderSizePixel = 0,
     Size = UDim2.fromScale(0, 1),
     ZIndex = 7,
   })
   r.levelFill:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = r.levelFill, CornerRadius = UDim.new(1, 0) })
  end
  if r.level then
   r.level.Visible = level ~= nil
   if level then r.levelFill.Size = UDim2.fromScale(level, 1) end
  end
  if type(d.onTap) == "function" and not r.tap then
   r.tap = createInstance("TextButton", {
     Parent = r.f,
     Name = "Tap",
     Text = "",
     AutoButtonColor = false,
     BackgroundTransparency = 1,
     Size = UDim2.fromScale(1, 1),
     ZIndex = 12,
   })
   r.tap.Activated:Connect(function()
    if S.moved then S.moved = false; return end
    if not S.interactive() then return end
    S.idleAt = os.clock()
    fire(r.d and r.d.onTap, r.d)
   end)
   r.tap.InputChanged:Connect(S.hitChanged)
   r.tap.InputBegan:Connect(S.hitBegan)
  end
  if r.tap then r.tap.Visible = type(d.onTap) == "function" end
  r.fresh = false
  S.paintRow(r)
 end
 function S.syncRows()
  local view = S.card and S.card.view
  local list = view and type(view.rows) == "table" and view.rows or {}
  local ordered, keep = {}, {}
  for i, d in list do
   local key = type(d) == "table" and d.key ~= nil and tostring(d.key) or tostring(i)
   if type(d) == "table" and not keep[key] then
    local r = S.rowBy[key] or S.addRow(key, i)
    keep[key] = true
    S.writeRow(r, d, i)
    ordered[#ordered + 1] = r
   end
  end
  for key, r in S.rowBy do
   if not keep[key] then
    r.f:Destroy()
    S.rowBy[key] = nil
   end
  end
  S.rows = ordered
 end

 function S.hintText()
  if uis.MouseEnabled == false then return "Tap to see more" end
  return "Scroll to see more"
 end
 function S.measure()
  local card = S.card
  local v = card and card.view
  if not v then return end
  local rows, m = S.rows, S.m
  local vw = isl.sg.AbsoluteSize.X
  S.vw = vw
  local maxW = math.min(S.MAXW, math.max(220, vw - 24))
  local hasRows = #rows > 0
  local hint = v.hint == true and hasRows
  local lead, title, short, right = str(v.lead), str(v.title), str(v.titleShort), str(v.right)
  local sub = hint and S.hintText() or str(v.sub)
  local hasMeter = type(v.meter) == "table"
  local noTile = v.icon == nil and v.thumb == nil
  local rightW = widthOf(right, 13, BOLD)
  local space = (v.status ~= nil and 30 or 16) + (rightW > 0 and rightW + 8 or 0)
  local leadW = widthOf(lead, 13, MEDIUM)
  local gap = lead ~= "" and title ~= "" and 9 or 0
  local tall = sub ~= "" or hasMeter
  local function textX() return noTile and 16 or (tall and 52 or 44) end
  local avail = maxW - textX() - space
  if short ~= "" and leadW + gap + widthOf(title, 13, BOLD) + 3 > avail then title = short end
  local namesW = title ~= "" and widthOf(title, 13, BOLD) + 3 or 0
  local inline = leadW + gap + namesW <= avail
  if not inline and not tall then
   tall = true
   avail = maxW - textX() - space
  end
  local leadH = leadW > avail and heightOf(lead, 13, MEDIUM, avail) or 16
  local namesH, lineW, body = 16, leadW + gap + namesW, 16
  if not inline then
   namesH = title ~= "" and heightOf(title, 13, BOLD, avail) or 0
   lineW = math.max(math.min(leadW, avail), math.min(namesW, avail))
   body = (lead ~= "" and leadH + 1 or 0) + namesH
  end
  local subW, subH = 0, 0
  if sub ~= "" then
   subW = hint and widthOf(sub, 12, MEDIUM) + 19 or math.min(widthOf(sub, 12, MEDIUM) + 3, avail)
   subH = hint and 15 or heightOf(sub, 12, MEDIUM, avail)
  end
  local afterSub = body + (sub ~= "" and 2 + subH or 0)
  local textH = afterSub + (hasMeter and 9 or 0)
  local closedH = tall and math.max(52, textH + 20) or 40
  local closedW = math.max(textX() + math.max(lineW, subW) + space, hasMeter and 230 or 150)
  closedW = math.min(maxW, even(closedW))
  local stage = type(v.stage) == "table" and v.stage or nil
  if stage then
   closedW = math.min(maxW, even(tonumber(stage.w) or 40))
   closedH = math.max(20, tonumber(stage.h) or 40)
  end
  local top = math.floor((closedH - textH) / 2)
  m.closedW, m.closedH, m.rightW, m.leadW, m.namesW, m.namesH, m.subW, m.subH = closedW, closedH, rightW, leadW, namesW, namesH, subW, subH
  m.textX, m.tile, m.tileX, m.tileY = textX(), tall and 32 or 28, tall and 10 or 6, tall and 10 or 6
  m.leadY, m.inline, m.namesY, m.subY, m.meterY = top, inline, inline and top or top + (lead ~= "" and leadH + 1 or 0), top + body + 2, top + afterSub + 5
  m.avail, m.hint, m.leadH, m.gap, m.noTile, m.hasRows, m.hasMeter = avail, hint, leadH, gap, noTile, hasRows, hasMeter
  m.stage = stage ~= nil
  m.radius = stage and tonumber(stage.radius) or nil
  m.rightY = hasMeter and top + math.floor(afterSub / 2) - 8 or nil
  m.titleKeep, m.headX, m.hasStatus = lead == "", noTile and 18 or 52, v.status ~= nil
  m.head = lead == "" and math.max(S.HEAD, namesH + 34) or math.max(S.HEAD, leadH + 34)
  S.lead.Text, S.names.Text, S.right.Text, S.sub.Text = lead, title, right, sub
  local countText = str(v.count)
  local countLow, titleLow, leadLow = countText:lower(), title:lower(), lead:lower()
  if countLow ~= "" and (titleLow:find(countLow, 1, true) or leadLow:find(countLow, 1, true) or (titleLow ~= "" and countLow:find(titleLow, 1, true))) then countText = "" end
  S.count.Text = countText
  S.count.TextColor3 = typeof(v.countTint) == "Color3" and v.countTint or SUBTLE
  m.countW = widthOf(countText, 12, MEDIUM)
  S.sub.TextColor3 = typeof(v.subTint) == "Color3" and v.subTint or SUBTLE
  S.lead.TextWrapped = leadW > avail
  S.names.TextWrapped = not inline
  S.names.TextYAlignment = inline and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top
  S.sub.TextWrapped = not hint
  local wrapW = maxW - S.CHROME
  local widest = 0
  for _, r in rows do
   widest = math.max(widest, math.min(r.textW, wrapW))
   if r.said then widest = math.max(widest, math.min(widthOf(r.said, 11, MEDIUM), wrapW)) end
  end
  if not hasRows then
   m.openW, m.fullOpenH, m.openH, m.wellH, m.contentH, m.maxScroll = closedW, closedH, closedH, 0, 0, 0
   S.sc.g = 0
   return
  end
  local headW = m.headX + (lead ~= "" and math.min(leadW, avail) or math.min(namesW, avail)) + 16 + m.countW + 16
  local openW = even(math.min(maxW, math.max(closedW + 14, widest + S.CHROME, headW)))
  local textW = openW - S.CHROME
  local y, seen = 5, 5
  for i, r in rows do
   local oneLine = r.textW <= textW
   local th = oneLine and 16 or heightOf(r.cmd, 13, BOLD, textW)
   r.text.TextWrapped = not oneLine
   local h = oneLine and S.ROW or math.max(S.ROW, th + 12)
   r.text.Size = UDim2.fromOffset(textW, th)
   if r.said then
    local dh = heightOf(r.said, 11, MEDIUM, textW)
    r.detail.Text = r.said
    r.detail.Visible = true
    r.detail.Position = UDim2.fromOffset(r.textX, 6 + th + 1)
    r.detail.Size = UDim2.fromOffset(textW, dh)
    h += dh + 2
   end
   if r.level and r.level.Visible then h += 4 end
   r.h, r.y = h, y
   r.f.Size = UDim2.new(1, 0, 0, h)
   y += h
   if i <= S.MAXROWS then seen = y end
  end
  local contentH = y + 5
  local wellH = #rows > S.MAXROWS and seen + 14 or contentH
  m.openW, m.fullOpenH, m.contentH = openW, m.head + wellH + 8, contentH
  S.well.Position = UDim2.fromOffset(8, m.head)
  S.fit()
 end
 function S.fit()
  local m = S.m
  if not m.hasRows then return end
  local room = isl.dock == "left" and isl.sg.AbsoluteSize.Y - 24 or isl.sg.AbsoluteSize.Y - S.y.g - 12
  m.openH = math.min(m.fullOpenH, math.max(m.head + 8 + 44, room))
  m.wellH = m.openH - m.head - 8
  m.maxScroll = math.max(0, m.contentH - m.wellH)
  if S.sc.g > m.maxScroll then S.sc.g = m.maxScroll end
 end
 function S.applyStatus(status)
  if status == S.status then return end
  S.status = status
  if status == "check" or status == "dismiss" then
   S.ck.x, S.ck.v, S.ck.g = 0.4, 0, 1
   fluent(S.check, status)
   S.check.ImageColor3 = status == "dismiss" and CORAL or S.fg
  end
 end
 function S.showStage(frame)
  for _, f in S.stages do
   local vis = f == frame
   if f.Visible ~= vis then f.Visible = vis end
  end
 end
 function S.setFill(k)
  k = unit(k)
  if k == S.fillK then return end
  S.fillK = k
  if k <= 0.002 then
   S.washGrad.Transparency = S.washSeq
   return
  end
  local soft, t, points = 0.3, 0.58, {}
  local hi = k * (1 + soft)
  local lo = hi - soft
  for i = 0, 16 do
   local x = i / 16
   local e = unit((x - lo) / soft)
   local fill = lerp(t, 1, e * e * (3 - 2 * e))
   local base = x < 0.3 and lerp(0.8, 0.93, x / 0.3) or (x < 0.62 and lerp(0.93, 1, (x - 0.3) / 0.32) or 1)
   points[i + 1] = NK(x, math.min(fill, base))
  end
  S.washGrad.Transparency = NumberSequence.new(points)
 end
 function S.sync()
  local card = S.card
  local v = card and card.view
  if not v then return end
  S.syncRows()
  S.applyStatus(v.status)
  S.showStage(type(v.stage) == "table" and card.stage or nil)
  if v.icon ~= S.iconName then
   S.iconName = v.icon
   fluent(S.tileIcon, v.icon)
  end
  if v.thumb ~= S.thumbId then
   S.thumbId = v.thumb
   S.tileThumb.Image = ""
   thumbnail(S.tileThumb, v.thumb)
  end
  S.tileThumb.Visible = v.thumb ~= nil
  S.tileIcon.Visible = v.thumb == nil
  local noTile = v.icon == nil and v.thumb == nil
  if S.tile.Visible == noTile then S.tile.Visible = not noTile end
  if type(v.meter) == "table" then
   S.mk.g = unit(tonumber(v.meter.k) or 0)
   S.meterTint = typeof(v.meter.tint) == "Color3" and v.meter.tint or nil
  end
  S.measure()
  if S.open and not S.m.hasRows then S.setOpen(false) end
 end
 function S.interactive()
  local c = S.card
  return S.phase == "in" and c and c.alive and not S.swapTo
 end

 function S.setOpen(on)
  if on == S.open or (on and not S.m.hasRows) then return end
  local now = os.clock()
  S.open = on
  S.idleAt = now
  local c = S.card
  if on then
   S.openAt = now
   S.pLive = true
   for _, r in S.rows do r.k0 = r.k end
   if _G._nv_haptic then _G._nv_haptic("tick") end
  else
   S.closedAt = now
   S.sc.g = 0
   if c and c.holdLeft then c.holdLeft = math.max(c.holdLeft, 1.8) end
   if _G._nv_haptic then _G._nv_haptic("tap") end
  end
  if c then fire(c.opts.rowsOpen, on) end
 end
 function S.wheel(z)
  if S.wheeled then return S.wheelRes end
  S.wheeled, S.wheelRes = true, false
  if not S.interactive() then return false end
  local now = os.clock()
  if fire(S.card.opts.wheel, z) == true then
   S.idleAt = now
   S.wheelRes = true
   return true
  end
  if not S.m.hasRows then
   if type(Cards.swipe) == "function" and not S.card.opts.noSwipe then
    S.wheelRes = fire(Cards.swipe, z) == true
   end
   return S.wheelRes
  end
  S.wheelRes = true
  S.idleAt = now
  if not S.open then
   if now - S.closedAt > 0.3 then S.setOpen(true) end
  elseif z < 0 then
   if S.m.maxScroll > 0 then
    S.sc.g = math.min(S.sc.g + S.STEP, S.m.maxScroll)
    S.scrolledAt = now
   end
  elseif S.sc.g > 0 then
   S.sc.g = math.max(0, S.sc.g - S.STEP)
   S.scrolledAt = now
  elseif now - S.openAt > 0.35 then
   S.setOpen(false)
  end
  return true
 end
 function S.bindWheel(on)
  if on == S.bound then return end
  local now = os.clock()
  if now < S.bindRetry then return end
  local ok = pcall(function()
   local cas = game:GetService("ContextActionService")
   if on then
    cas:BindActionAtPriority("NVIslandWheel", function(_, state, input)
     if input.UserInputType ~= WHEEL or state ~= Enum.UserInputState.Change then return Enum.ContextActionResult.Pass end
     return S.wheel(input.Position.Z) and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
    end, false, 3000, WHEEL)
   else
    cas:UnbindAction("NVIslandWheel")
   end
  end)
  if ok then S.bound = on else S.bindRetry = now + 1 end
 end
 function S.pointer(margin)
  local m = uis:GetMouseLocation() + isl.sg.AbsolutePosition
  local p, s = S.root.AbsolutePosition, S.root.AbsoluteSize
  if m.X < p.X - margin or m.X > p.X + s.X + margin or m.Y < p.Y - margin or m.Y > p.Y + s.Y + margin then return false end
  local r = isl.root
  if isl.on and r.Visible then
   local rp, rs = r.AbsolutePosition, r.AbsoluteSize
   if m.X >= rp.X and m.X <= rp.X + rs.X and m.Y >= rp.Y and m.Y <= rp.Y + rs.Y then return false end
  end
  return true
 end
 function S.hitChanged(input)
  if input.UserInputType == WHEEL and S.pointer(0) then S.wheel(input.Position.Z) end
 end
 function S.hitBegan(input)
  local kind = input.UserInputType
  if kind == TOUCH or kind == MOUSE1 then S.pressCard = S.card end
  if (kind == TOUCH or kind == MOUSE1) and S.interactive() then fire(S.card.opts.press, input) end
  if input.UserInputType == TOUCH then
   S.touch, S.touchY, S.touchLast, S.moved = input, input.Position.Y, input.Position.Y, false
   S.touchOpen = true
  end
 end
 function S.wire()
  S.hit.Activated:Connect(function()
   local pressed = S.pressCard
   S.pressCard = nil
   if S.moved then S.moved = false; return end
   if not S.interactive() then return end
   local c = S.card
   if pressed and pressed ~= c then return end
   if type(c.opts.tap) == "function" then
    fire(c.opts.tap)
   elseif S.m.hasRows then
    S.setOpen(not S.open)
   elseif not c.live then
    c:close()
   end
  end)
  S.hit.InputChanged:Connect(S.hitChanged)
  S.hit.InputBegan:Connect(S.hitBegan)
  conns[#conns + 1] = uis.InputChanged:Connect(function(input)
   if input ~= S.touch then return end
   local y = input.Position.Y
   local dy = y - S.touchLast
   S.touchLast = y
   if math.abs(y - S.touchY) > 8 then S.moved = true end
   if not S.moved then return end
   S.idleAt = os.clock()
   if not S.m.hasRows then
    local c = S.card
    if y - S.touchY > 22 and c and not c.opts.noSwipe and Cards.swipe then fire(Cards.swipe, 1) end
    return
   end
   if not S.open then
    if y - S.touchY > 12 then S.setOpen(true) end
   elseif S.m.maxScroll > 0 then
    S.sc.g = math.clamp(S.sc.g - dy, 0, S.m.maxScroll)
    S.scrolledAt = os.clock()
   end
  end)
  conns[#conns + 1] = uis.InputEnded:Connect(function(input)
   if input == S.touch then S.touch = nil end
  end)
 end

 function Cards.isHidden(c)
  local bar = _G._nv_islandBar
  if bar and bar.covers and bar.covers() and c.kind ~= "bind" then return true end
  return Cards.rowHides ~= nil and Cards.rowHides(c)
 end
 function S.pick()
  local best
  for _, c in S.cards do
   if c.view and not Cards.isHidden(c) and (not best or c.priority > best.priority or (c.priority == best.priority and c.seq > best.seq)) then best = c end
  end
  return best
 end
 function S.install(card, now)
  S.card, S.swapTo = card, nil
  S.clearRows()
  S.open, S.pLive, S.touchOpen, S.p = false, false, false, 0
  S.dirty = false
  S.status = nil
  S.sc.x, S.sc.v, S.sc.g = 0, 0, 0
  S.ck.x, S.ck.v, S.ck.g = 0, 0, 0
  S.doneK, S.barA, S.glowK, S.geo = 0, 0, 1, ""
  S.setFill(0)
  S.nudgeAt, S.shownAt, S.idleAt = now - 1.4, now, now
  fluent(S.check, "check")
  S.mk.x, S.mk.v = type(card.view.meter) == "table" and unit(tonumber(card.view.meter.k) or 0) or 0, 0
  S.sync()
 end
 function S.spawn(card, now)
  S.phase = "in"
  S.install(card, now)
  S.faceA = 1
  S.paint(true)
  local m = S.m
  local docked, cx, bottom = S.anchor()
  S.cx, S.dock = cx, isl.dock
  local parked = S.parked
  S.parked = nil
  if parked and parked.card == card then
   S.w.x, S.w.v, S.h.x, S.h.v = m.closedW, 0, m.closedH, 0
   S.y.x, S.y.v = docked and bottom + S.GAP or S.TOP, 0
   S.ts.x, S.ts.v, S.ts.g = 1, 0, 1
   S.a, S.closedAt = 1, -9
   S.shownAt = now - 1
   S.root.Visible, S.faceFrame.Visible = true, true
   return
  end
  if isl.dock == "left" then
   S.w.x, S.w.v = docked and 28 or 36, 0
   S.h.x, S.h.v = docked and math.min(m.closedH, 180) or 120, 0
  else
   S.w.x, S.w.v = docked and math.min(m.closedW, 180) or 120, 0
   S.h.x, S.h.v = docked and 28 or 36, 0
  end
  S.y.x, S.y.v = docked and bottom - 30 or S.TOP, 0
  S.ts.x, S.ts.v, S.ts.g = 0.5, 0, 1
  S.a, S.closedAt = 0, -9
  S.root.Visible, S.faceFrame.Visible = true, true
 end
 function S.schedule(now, dt)
  local want = S.pick()
  if S.phase == "off" then
   if want then S.spawn(want, now) end
   return
  end
  if not want then
   S.swapTo = nil
   local bar = _G._nv_islandBar
   if S.phase == "in" and S.card and S.card.alive and bar and bar.covers and bar.covers() and not S.docked then
    S.parked = {card = S.card, w = S.root.Size.X.Offset, h = S.root.Size.Y.Offset, along = S.along()}
    S.kill()
    return
   end
   if S.phase == "in" then S.leave() end
   return
  end
  if S.phase == "out" then S.phase = "in" end
  if want == S.card then
   S.swapTo = nil
  elseif S.card and S.card.alive and want.priority < Cards.PRIORITY.alert and fire(S.card.opts.busy) then
   S.swapTo = nil
  else
   if not S.swapTo and S.open then S.setOpen(false) end
   S.swapTo = want
  end
  if S.swapTo then
   S.faceA = math.max(0, S.faceA - dt / 0.1)
   if S.faceA <= 0 then
    S.install(S.swapTo, now)
    S.ts.x, S.ts.v, S.ts.g = 0.7, 0, 1
    S.shownAt = now + 0.08
   end
  else
   S.faceA = math.min(1, S.faceA + dt / 0.14)
  end
 end
 function S.along()
  local r = S.root
  if isl.dock == "left" then return r.Position.Y.Offset + r.Size.Y.Offset / 2 end
  return r.Position.X.Offset + r.Size.X.Offset / 2
 end
 function S.leave()
  if S.phase ~= "in" then return end
  if S.open then S.setOpen(false) end
  S.phase, S.open = "out", false
  S.outAt, S.outFrom, S.outW, S.outH, S.outY = os.clock(), S.a, S.w.x, S.h.x, S.y.x
  S.bindWheel(false)
 end
 function S.kill()
  S.bindWheel(false)
  S.clearRows()
  S.phase, S.open, S.a, S.p, S.geo, S.card, S.swapTo = "off", false, 0, 0, "", nil, nil
  S.touch, S.moved, S.pLive, S.status = nil, false, false, nil
  S.root.Visible, S.well.Visible, S.faceFrame.Visible = false, false, false
  S.showStage(nil)
  S.setFill(0)
  S.faceA = 1
  FX.set(S.fx, 0)
  FX.set(S.fxFace, 1)
  FX.set(S.fxWell, 0)
 end
 function S.anchor()
  local r = isl.root
  if isl.dock == "left" then
   if isl.rowOn then return true, isl.mid(), 50 end
   if isl.on and isl.state ~= "hidden" and r.Visible then
    return true, r.Position.Y.Offset + r.Size.Y.Offset / 2, r.Position.X.Offset + r.Size.X.Offset
   end
   return false, isl.mid(), 0
  end
  if isl.rowOn then return true, isl.sg.AbsoluteSize.X / 2, 50 end
  if isl.on and isl.state ~= "hidden" and r.Visible then
   return true, r.AbsolutePosition.X - isl.sg.AbsolutePosition.X + r.AbsoluteSize.X / 2, r.Position.Y.Offset + r.Size.Y.Offset
  end
  return false, isl.sg.AbsoluteSize.X / 2, 0
 end

 function S.goals(now, over)
  local m = S.m
  local gw, gh = m.closedW, m.closedH
  local om, ze, omH, zeH = 15, 0.74, 15, 0.74
  if S.phase == "out" then
   local t = unit((now - S.outAt) / 0.36)
   local e = t * t * (3 - 2 * t)
   if isl.dock == "left" then
    gw, gh = lerp(S.outW, 28, e), lerp(S.outH, S.outH * 0.8, e)
   else
    gw, gh = lerp(S.outW, S.outW * 0.8, e), lerp(S.outH, S.outH * 0.72, e)
   end
   om, ze, omH, zeH = 40, 1, 40, 1
  elseif S.open then
   gw, gh = m.openW, m.openH
   om, ze, omH, zeH = 15, 0.76, 14, 0.72
  elseif now - S.closedAt < 0.8 then
   om, ze, omH, zeH = 18, 0.9, 18, 0.9
  elseif over and not S.touchOpen and not m.stage then
   gw, gh = gw + 10, gh + (m.hasRows and 6 or 2)
   om, ze, omH, zeH = 18, 0.62, 18, 0.62
  end
  S.w.g, S.h.g = gw, gh
  return om, ze, omH, zeH
 end
 function S.face(now, w, dt)
  local m, p = S.m, S.p
  local head = m.head
  local since = now - S.shownAt
  local leadK, namesK, subK = quart((since - 0.05) / 0.38), quart((since - 0.12) / 0.38), quart((since - 0.2) / 0.4)
  local gone = unit(1 - p * 2.6)
  if not m.noTile then
   local size = lerp(m.tile, 32, p)
   local tx, ty = lerp(m.tileX, 10, p), lerp(m.tileY, (head - 32) / 2, p)
   local shown = math.floor(size * S.ts.x + 0.5)
   S.tile.Size = UDim2.fromOffset(shown, shown)
   S.tile.Position = UDim2.fromOffset(math.floor(tx + size / 2 + 0.5), math.floor(ty + size / 2 + 0.5))
   local radius = UDim.new(0, math.floor(math.min(shown / 2, math.max(4, S.corner.CornerRadius.Offset - tx)) + 0.5))
   S.tileCorner.CornerRadius = radius
   if S.tileThumb.Visible then S.thumbCorner.CornerRadius = radius end
  end
  local lx = lerp(m.textX, m.headX, p)
  local ly = lerp(m.leadY, (head - m.leadH) / 2, p) + math.floor(5 * (1 - leadK))
  S.lead.Position = UDim2.fromOffset(math.floor(lx + 0.5), math.floor(ly + 0.5))
  S.lead.Size = UDim2.fromOffset(math.min(m.leadW, m.avail) + 2, m.leadH)
  S.lead.TextTransparency = 1 - leadK
  S.lead.TextColor3 = SUBTLE:Lerp(WHITE, p)
  if m.titleKeep then
   local ny = lerp(m.namesY, (head - m.namesH) / 2, p)
   S.names.Position = UDim2.fromOffset(math.floor(lx - 6 * (1 - namesK) + 0.5), math.floor(ny + 0.5))
   S.names.TextTransparency = 1 - namesK
  else
   local nx = m.textX + (m.inline and m.leadW + m.gap or 0) + p * 10 - 6 * (1 - namesK)
   S.names.Position = UDim2.fromOffset(math.floor(nx + 0.5), m.namesY)
   S.names.TextTransparency = 1 - namesK * gone
  end
  S.names.Size = UDim2.fromOffset(m.inline and m.namesW + 2 or m.avail, m.namesH)
  local hasSub = S.sub.Text ~= ""
  if S.sub.Visible ~= hasSub then S.sub.Visible = hasSub end
  if hasSub then
   local sy = m.subY + math.floor(4 * (1 - subK)) + math.floor(p * 6)
   S.sub.Position = UDim2.fromOffset(m.textX, sy)
   S.sub.Size = UDim2.fromOffset(m.hint and m.subW - 15 or m.avail, m.subH)
   S.sub.TextTransparency = 1 - subK * gone
  end
  local chevShow = m.hint and gone > 0.01
  if S.chev.Visible ~= chevShow then S.chev.Visible = chevShow end
  if chevShow then
   local bob = 3 * math.sin(unit((now - S.nudgeAt) / 0.5) * math.pi)
   S.chev.Position = UDim2.fromOffset(m.textX + m.subW - 12, m.subY + 2 + math.floor(bob + 0.5))
   S.chev.ImageTransparency = 1 - subK * gone
  end
  local statusX = w - 21
  local cy = math.floor(lerp(m.closedH / 2, head / 2, p) + 0.5)
  local rightShow = m.rightW > 0
  if S.right.Visible ~= rightShow then S.right.Visible = rightShow end
  if rightShow then
   local rx = m.hasStatus and statusX - 15 - m.rightW or w - 16 - m.rightW
   S.right.Position = UDim2.fromOffset(rx, m.rightY or cy - 8)
   S.right.Size = UDim2.fromOffset(m.rightW + 2, 16)
   S.right.TextTransparency = 1 - namesK * gone
  end
  local countA = m.countW > 0 and unit((p - 0.35) / 0.45) or 0
  S.count.Visible = countA > 0.01
  S.count.Position = UDim2.new(1, -18 - m.countW, 0, math.floor((head - 16) / 2))
  S.count.Size = UDim2.fromOffset(m.countW + 2, 16)
  S.count.TextTransparency = 1 - countA
  local hide = unit(1 - p * 2.2)
  local status = S.status
  S.doneK = ease(S.doneK, (status == "check" or status == "dismiss") and 1 or 0, 14, dt)
  local wantBars = status == "bars"
  S.barA = ease(S.barA, wantBars and 1 or 0, wantBars and 10 or 18, dt)
  for i, b in S.bars do
   local level = 0.5 + 0.5 * math.sin(now * 11 + i * 1.5)
   b.Size = UDim2.fromOffset(2, math.floor(4 + 8 * level + 0.5))
   b.Position = UDim2.fromOffset(statusX + (i - 2) * 4, cy)
   b.BackgroundTransparency = 1 - S.barA * hide
   local vis = S.barA * hide > 0.01
   if b.Visible ~= vis then b.Visible = vis end
  end
  local checkA = S.doneK * hide
  local cs = math.floor(15 * math.max(S.ck.x, 0) + 0.5)
  S.check.Size = UDim2.fromOffset(cs, cs)
  S.check.Position = UDim2.fromOffset(statusX, cy)
  S.check.ImageTransparency = 1 - checkA
  if S.meter.Visible ~= m.hasMeter then S.meter.Visible = m.hasMeter end
  if m.hasMeter then
   spring(S.mk, dt, 22, 1)
   local mw = math.max(0, w - m.textX - (m.hasStatus and 34 or 16))
   S.meter.Position = UDim2.fromOffset(m.textX, m.meterY)
   S.meter.Size = UDim2.fromOffset(mw, 3)
   S.meterFill.Size = UDim2.fromScale(unit(S.mk.x), 1)
   S.meterFill.BackgroundColor3 = S.meterTint or S.fg
   S.meter.BackgroundTransparency = 1 - 0.14 * subK * gone
   S.meterFill.BackgroundTransparency = 1 - subK * gone
  end
 end
 function S.list(now, w, h, dt)
  local m, p = S.m, S.p
  local show = p > 0.005 and m.hasRows
  if S.well.Visible ~= show then S.well.Visible = show end
  FX.set(S.fxWell, unit(p * 1.7) * S.faceA)
  if not show then
   for _, r in S.rows do r.k = 0 end
   return
  end
  S.well.Size = UDim2.fromOffset(w - 16, math.max(0, h - m.head - 8))
  spring(S.sc, dt, 24, 1)
  local scroll = math.floor(S.sc.x + 0.5)
  for _, r in S.rows do
   local k
   if S.open then
    k = r.k0 + (1 - r.k0) * quart((now - S.openAt - r.delay) / 0.34)
   else
    k = math.min(r.k, unit(p * 1.4))
   end
   r.k = k
   local y = r.y - scroll + math.floor(9 * (1 - k) + 0.5)
   if y ~= r.ly then r.ly = y; r.f.Position = UDim2.fromOffset(0, y) end
   local alpha = k * unit((y + r.h) / 34) * unit((m.wellH - y) / 34)
   local vis = alpha > 0.01
   if r.f.Visible ~= vis then r.f.Visible = vis end
   if vis then
    set(r.text, "TextTransparency", 1 - alpha)
    set(r.tile, "BackgroundTransparency", 1 - 0.07 * alpha)
    set(r.icon, "ImageTransparency", 1 - alpha)
    if r.thumb then set(r.thumb, "ImageTransparency", 1 - alpha) end
    if r.detail.Visible then set(r.detail, "TextTransparency", 1 - alpha) end
    if r.pop.g == 1 then
     spring(r.pop, dt, 22, 0.55)
     local ps = math.floor(13 * math.max(r.pop.x, 0) + 0.5)
     if ps ~= r.lp then r.lp = ps; r.status.Size = UDim2.fromOffset(ps, ps) end
     set(r.status, "ImageTransparency", 1 - alpha)
    end
    if r.st == "bars" and r.barsF then
     local bx = w - 16 - 15
     for i, b in r.barsF do
      local level = 0.5 + 0.5 * math.sin(now * 11 + i * 1.5)
      b.Size = UDim2.fromOffset(2, math.floor(3 + 6 * level + 0.5))
      b.Position = UDim2.fromOffset(bx + (i - 2) * 4, 14)
      set(b, "BackgroundTransparency", 1 - alpha)
     end
    end
    if r.level and r.level.Visible then
     set(r.level, "BackgroundTransparency", 1 - 0.12 * alpha)
     set(r.levelFill, "BackgroundTransparency", 1 - alpha)
    end
   end
  end
  local barOn = m.maxScroll > 0 and S.open and now - S.scrolledAt < 1.2
  S.barK = ease(S.barK or 0, barOn and 1 or 0, barOn and 16 or 6, dt)
  if m.maxScroll > 0 then
   local wh = S.well.Size.Y.Offset
   local bh = math.max(16, math.floor(wh * m.wellH / m.contentH))
   S.bar.Size = UDim2.fromOffset(2, bh)
   S.bar.Position = UDim2.new(1, -3, 0, math.floor(3 + (wh - bh - 6) * unit(S.sc.x / m.maxScroll) + 0.5))
   set(S.bar, "BackgroundTransparency", 1 - 0.4 * S.barK)
  else
   set(S.bar, "BackgroundTransparency", 1)
  end
 end
 function S.step(dt)
  S.wheeled = false
  for i = #S.steps, 1, -1 do
   local ok, err = pcall(S.steps[i], dt)
   if not ok and not S.warnedStep then S.warnedStep = true; warn("Yunk island card step: " .. tostring(err)) end
  end
  if S.phase == "off" and #S.cards == 0 then return end
  local now = os.clock()
  S.schedule(now, dt)
  if S.phase == "off" then return end
  if S.dirty then S.dirty = false; S.sync() end
  if isl.sg.AbsoluteSize.X ~= S.vw then S.measure() end
  local docked, cx, bottom = S.anchor()
  S.docked = docked
  if isl.dock ~= S.dock then
   S.dock = isl.dock
   local r = isl.root
   if docked and not isl.rowOn and isl.on then
    cx = isl.dock == "left" and r.Position.Y.Offset + r.Size.Y.Offset / 2 or r.Position.X.Offset + r.Size.X.Offset / 2
   end
   S.cx, S.geo = cx, ""
   S.y.x, S.y.v = docked and bottom + S.GAP or S.TOP, 0
  end
  if S.phase == "out" then
   local t = unit((now - S.outAt) / 0.36)
   S.y.g = lerp(S.outY, docked and bottom - 30 or S.TOP, t * t * (3 - 2 * t))
  else
   S.y.g = docked and bottom + S.GAP or S.TOP
  end
  S.fit()
  local c = S.card
  local active = S.interactive()
  local over = uis.MouseEnabled ~= false and S.pointer(S.open and 16 or 4)
  if active then
   if over or S.touch then
    S.idleAt = now
    if c.holdLeft then c.holdLeft = math.max(c.holdLeft, 1.2) end
   elseif S.open then
    if now - S.idleAt > (S.touchOpen and 4.5 or 1.4) then S.setOpen(false) end
   elseif c.holdLeft then
    c.holdLeft -= dt
    if c.holdLeft <= 0 then c:close() end
   end
  end
  local hovered = (active and over) and c or nil
  if hovered ~= S.hoverCard then
   if S.hoverCard then fire(S.hoverCard.opts.hover, false) end
   S.hoverCard = hovered
   if hovered then fire(hovered.opts.hover, true) end
  end
  S.bindWheel(active and over and (S.m.hasRows or c.opts.wheel ~= nil or (Cards.swipe ~= nil and not c.opts.noSwipe)) and true or false)
  if active and S.m.hint and not S.open and not over and not S.touch and now - S.closedAt > 1 and now - S.nudgeAt > 2.4 then
   S.nudgeAt = now
   S.h.v += 120; S.w.v += 70
  end
  local om, ze, omH, zeH = S.goals(now, over)
  spring(S.w, dt, om, ze); spring(S.h, dt, omH, zeH)
  S.cx = ease(S.cx, cx, 16, dt)
  if S.phase == "out" then spring(S.y, dt, 40, 1) else spring(S.y, dt, 17, 0.72) end
  spring(S.ts, dt, 19, 0.55)
  spring(S.ck, dt, 22, 0.55)
  if S.phase == "out" then
   local t = unit((now - S.outAt) / 0.36)
   S.a = S.outFrom * (1 - t * t * (3 - 2 * t))
  else
   S.a = ease(S.a, 1, 13, dt)
  end
  if S.phase == "out" and S.a < 0.01 then S.kill(); return end
  FX.set(S.fx, S.a)
  FX.set(S.fxFace, S.faceA)
  if S.shadow then pcall(function() S.shadow.Transparency = _G._nv_glowT(S.shadow, 1 - 0.5 * S.a) end) end
  S.glowK = math.max(0, S.glowK - dt * 2.2)
  if S.glow then pcall(function() S.glow.Transparency = _G._nv_glowT(S.glow, 1 - (0.3 + 0.4 * S.glowK) * S.a) end) end
  S.paint()
  local w = math.max(40, 2 * math.floor(S.w.x / 2 + 0.5))
  local h = math.max(20, math.floor(S.h.x + 0.5))
  local x, y = math.floor(S.cx - w / 2 + 0.5), math.floor(S.y.x + 0.5)
  if isl.dock == "left" then
   local vh = isl.sg.AbsoluteSize.Y
   local low = isl.inset() + 8
   x, y = y, math.floor(math.clamp(S.cx - h / 2, low, math.max(low, vh - 12 - h)) + 0.5)
  end
  local m = S.m
  if m.hasRows and S.pLive then
   S.p = unit((h - m.closedH - 8) / math.max(1, m.openH - m.closedH - 8))
   if S.p <= 0 and not S.open then S.pLive = false end
  else
   S.p = 0
  end
  local key = w .. "," .. h .. "," .. x .. "," .. y .. "," .. math.floor(S.p * 100)
  if key ~= S.geo then
   S.geo = key
   S.root.Size = UDim2.fromOffset(w, h)
   S.root.Position = UDim2.fromOffset(x, y)
   local r = UDim.new(0, math.floor(math.min(h / 2, m.radius or lerp(m.closedH / 2, 26, S.p)) + 0.5))
   S.corner.CornerRadius, S.outlineCorner.CornerRadius, S.washCorner.CornerRadius = r, r, r
  end
  S.face(now, w, dt)
  S.list(now, w, h, dt)
  if m.stage and c then fire(c.opts.frame, w, h, dt, now) end
 end

 function Card:set(view)
  if not self.alive or type(view) ~= "table" then return end
  self.view = view
  if S.card == self then S.dirty = true end
 end
 function Card:setHold(seconds)
  if not self.alive then return end
  if type(seconds) == "number" then
   self.live, self.holdFor, self.holdLeft = false, seconds, seconds
  else
   self.live, self.holdFor, self.holdLeft = true, nil, nil
  end
 end
 function Card:bump(wv, hv)
  if not self.alive or S.card ~= self or S.phase ~= "in" then return end
  S.w.v += wv or 0
  S.h.v += hv or 0
  S.glowK = 1
 end
 function Card:close()
  if not self.alive then return end
  if S.card == self and S.open then S.setOpen(false) end
  self.alive = false
  self.holdLeft = nil
  local i = table.find(S.cards, self)
  if i then table.remove(S.cards, i) end
  fire(self.opts.closed)
 end

 function Cards.open(kind, opts)
  opts = opts or {}
  kind = tostring(kind)
  if S.stopped then
   return setmetatable({kind = kind, opts = opts, alive = false, priority = 0, seq = 0}, Card)
  end
  S.seq += 1
  if opts.key ~= nil then
   for _, c in S.cards do
    if c.kind == kind and c.key == opts.key then
     c.opts = opts
     c.seq = S.seq
     if opts.priority then c.priority = opts.priority end
     if c.holdFor then
      c.holdFor = opts.hold or c.holdFor
      c.holdLeft = c.holdFor
     end
     if type(opts.view) == "table" then c:set(opts.view) end
     return c
    end
   end
  end
  local live = opts.live == true
  local hold = not live and (tonumber(opts.hold) or 4) or nil
  local card = setmetatable({
    kind = kind, key = opts.key, opts = opts, alive = true, live = live, seq = S.seq,
    priority = tonumber(opts.priority) or Cards.PRIORITY[kind] or 50, holdFor = hold, holdLeft = hold,
    view = type(opts.view) == "table" and opts.view or nil,
  }, Card)
  if opts.stage == true then
   local frame = S.stages[kind]
   if not frame then
    frame = createInstance("Frame", {
      Parent = S.faceFrame,
      Name = "Stage",
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Size = UDim2.fromScale(1, 1),
      Visible = false,
      ZIndex = 7,
    })
    S.stages[kind] = frame
   end
   card.stage = frame
  end
  S.cards[#S.cards + 1] = card
  return card
 end
 function Cards.onStep(fn)
  S.steps[#S.steps + 1] = fn
  return function()
   local i = table.find(S.steps, fn)
   if i then table.remove(S.steps, i) end
  end
 end
 function Cards.onStop(fn)
  S.stops[#S.stops + 1] = fn
 end
 function Cards.dimMain(k)
  env.FX.set(isl.fxRoot, (isl.a or 0) * k)
  local g = 1 - 0.8 * (isl.glassK or 0)
  if isl.shadow then pcall(function() isl.shadow.Transparency = _G._nv_glowT(isl.shadow, 1 - 0.5 * (isl.a or 0) * g * k) end) end
  if isl.contact then pcall(function() isl.contact.Transparency = _G._nv_glowT(isl.contact, 1 - 0.38 * (isl.a or 0) * g * k) end) end
 end
 function Cards.all()
  return S.cards
 end
 function Cards.pointerOver(margin)
  return S.phase ~= "off" and S.pointer(margin or 0)
 end
 function Cards.pointerAt()
  local m = uis:GetMouseLocation() + isl.sg.AbsolutePosition
  return m - S.root.AbsolutePosition
 end
 function Cards.toLocal(pos)
  return Vector2.new(pos.X, pos.Y) + isl.sg.AbsolutePosition - S.root.AbsolutePosition
 end
 function Cards.sinceShown()
  return os.clock() - S.shownAt
 end
 function Cards.setFill(card, k)
  if S.card == card and card.alive then S.setFill(k) end
 end
 function Cards.accent()
  return isl.themeFg()
 end
 function Cards.maxWidth()
  return math.min(S.MAXW, math.max(220, isl.sg.AbsoluteSize.X - 24))
 end
 function Cards.hostRect()
  local pk = S.parked
  if pk then
   if pk.card and pk.card.alive then return pk.w, pk.h, pk.along end
   S.parked = nil
   return nil
  end
  if S.phase == "in" and S.card and S.card.alive and S.root.Visible and not S.docked and S.a > 0.9 then
   return S.root.Size.X.Offset, S.root.Size.Y.Offset, S.along()
  end
  return nil
 end
 function Cards.current()
  local c = S.card
  return (S.phase == "in" and c and c.alive) and c or nil
 end
 function Cards.ping()
  if _G._nv_haptic then _G._nv_haptic("notify") end
  pcall(function()
   local snd = createInstance("Sound", {
     Name = "YunkNotify",
     SoundId = "rbxassetid://255881176",
     Volume = 0.6,
     RollOffMaxDistance = 0,
   })
   snd.Parent = game:GetService("SoundService")
   snd:Play()
   game:GetService("Debris"):AddItem(snd, 4)
  end)
 end
 Cards.step = S.step
 function Cards.stop()
  S.stopped = true
  pcall(function() game:GetService("ContextActionService"):UnbindAction("NVIslandWheel") end)
  S.bound = false
  for _, fn in S.stops do fire(fn) end
  table.clear(S.stops)
  table.clear(S.steps)
  for _, c in table.clone(S.cards) do c.alive = false end
  table.clear(S.cards)
  if _G._nv_islandCards == Cards then _G._nv_islandCards = nil end
  isl.aeBottom, isl.aeOver = nil, nil
  S.phase = "off"
 end

 S.build()
 S.wire()
 isl.aeBottom = function()
  if isl.dock == "left" then return nil end
  if S.phase == "off" or S.a < 0.1 then return isl.rowOn and 50 or nil end
  return S.root.Position.Y.Offset + S.root.Size.Y.Offset
 end
 isl.aeOver = function() return S.phase ~= "off" and S.pointer(0) end
 _G._nv_islandCards = Cards
 return Cards
end
