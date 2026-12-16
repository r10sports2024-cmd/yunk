return function(env)
local C = env.C
local _isMobile = env._isMobile
local _nvL = env._nvL
local createInstance = env.createInstance
local pill = env.pill
local runService = env.runService
local saveSettings = env.saveSettings
local tween = env.tween
local userInputService = env.userInputService
local wrapSg = env.wrapSg
 local SUBTLE = Color3.fromRGB(150, 150, 156)
 local kit = {SUBTLE = SUBTLE}
 pill.kit = kit
 pill.decks, pill.deckRefresh = {}, {}
 _G._nv_kit, _G._nv_decks, _G._nv_deckRefresh = kit, pill.decks, pill.deckRefresh
 _G._nv_deckMode = function()
	return pill.deckMode
end
 _G._nv_stageGui = wrapSg

 local shade = createInstance("Frame", {
   Parent = wrapSg,
   Name = "Shade",
   Size = UDim2.fromScale(1, 1),
   BackgroundColor3 = Color3.new(0, 0, 0),
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Active = false,
   ZIndex = 1,
 })
 local shadeFade = createInstance("UIGradient", {
   Parent = shade,
   Rotation = 90,
   Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(0.16, 0.48), NumberSequenceKeypoint.new(0.45, 0.6), NumberSequenceKeypoint.new(1, 0.2)}),
 })
 pill.shade = shade

 local menuWall = createInstance("ImageLabel", {
   Parent = wrapSg,
   Name = "MenuWallpaper",
   Size = UDim2.fromScale(1, 1),
   Position = UDim2.fromScale(0, 0),
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Active = false,
   ZIndex = 2,
   ScaleType = Enum.ScaleType.Crop,
   Image = "",
   ImageTransparency = 1,
 })
 pill.menuWall = menuWall
 local menuWallDim = createInstance("Frame", {
   Parent = menuWall,
   Name = "Dim",
   Size = UDim2.fromScale(1, 1),
   BackgroundColor3 = Color3.new(0, 0, 0),
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   ZIndex = 3,
 })
 pill.menuWallDim = menuWallDim

 pill.resolveWallpaper = function(value)
  value = tostring(value or ""):match("^%s*(.-)%s*$")
  if value == "" then return "" end
  if value:match("^%d+$") then return "rbxassetid://" .. value end
  if value:match("^rbxassetid://") or value:match("^rbxthumb://") or value:match("^rbxasset://") then return value end
  if value:match("^https?://") then
   local ok, asset = false, nil
   pcall(function()
    if isfolder and not isfolder("Yunk") and makefolder then makefolder("Yunk") end
    local ext = value:lower():match("%.(%a+)$") or "png"
    ext = (ext == "jpg" or ext == "jpeg" or ext == "png" or ext == "webp") and ext or "png"
    local h = 5381
    for i = 1, #value do h = (h * 33 + value:byte(i)) % 4294967296 end
    local file = "Yunk/wallpaper_" .. string.format("%08x", h) .. "." .. ext
    if not (isfile and isfile(file)) then
     local body = _nvL._nvHttpGet and _nvL._nvHttpGet(value, { minLen = 64, retries = 2, retryDelay = 0.6 })
     if type(body) ~= "string" or #body < 64 then
      pcall(function() if type(game.HttpGet) == "function" then body = game:HttpGet(value) end end)
     end
     if type(body) == "string" and #body > 64 and writefile then writefile(file, body) end
    end
    if isfile and isfile(file) and getcustomasset then ok, asset = pcall(getcustomasset, file) end
   end)
   if ok and type(asset) == "string" and asset ~= "" then return asset end
   return nil
  end
  return value
 end

 pill.paintMenuWall = function()
  local on = menuWall.Image ~= "" and pill.expanded
  local opa = math.clamp(_nvL.menuWallpaperOpacity, 0, 1)
  local info = TweenInfo.new(pill.expanded and 0.4 or 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
  tween(menuWall, info, { ImageTransparency = on and opa or 1 })
  tween(menuWallDim, info, { BackgroundTransparency = 1 })
 end

 _G._nv_setMenuWallpaper = function(value, skipSave)
  _nvL.menuWallpaper = tostring(value or "")
  task.spawn(function()
   local asset = pill.resolveWallpaper(_nvL.menuWallpaper)
   if asset == nil then
    if _nvL.notify then pcall(_nvL.notify, "Wallpaper", "Could not load that image. Check the id or link.", 4) end
    return
   end
   if menuWall.Image ~= asset then menuWall.Image = asset end
   pill.paintMenuWall()
  end)
  if not skipSave and type(saveSettings) == "function" then pcall(saveSettings) end
 end
 _G._nv_clearMenuWallpaper = function()
  _nvL.menuWallpaper = ""; menuWall.Image = ""; pill.paintMenuWall()
  if type(saveSettings) == "function" then pcall(saveSettings) end
 end
 _G._nv_setMenuWallpaperOpacity = function(n, skipSave)
  _nvL.menuWallpaperOpacity = math.clamp(tonumber(n) or 0.5, 0, 1)
  pill.paintMenuWall()
  if not skipSave and type(saveSettings) == "function" then pcall(saveSettings) end
 end
 _G._nv_getMenuWallpaper = function() return _nvL.menuWallpaper, _nvL.menuWallpaperOpacity end
 if _nvL.menuWallpaper ~= "" then task.defer(_G._nv_setMenuWallpaper, _nvL.menuWallpaper, true) end

 local MARGIN, TOP, BOTTOM = 40, 34, 90
 local corners = {}
 for key, anchor in {tl = Vector2.new(0, 0), tr = Vector2.new(1, 0), bl = Vector2.new(0, 1), br = Vector2.new(1, 1)} do
  local f = key == "bl" and pill.deck or createInstance("Frame", { Parent = wrapSg })
  f.Name = "Corner_" .. key; f.AnchorPoint = anchor; f.Size = UDim2.fromOffset(1000, 600)
  f.BackgroundTransparency = 1; f.BorderSizePixel = 0; f.ZIndex = 12
  local scale = f:FindFirstChildOfClass("UIScale") or createInstance("UIScale", { Parent = f })
  corners[key] = {frame = f, scale = scale, anchor = anchor}
 end
 pill.corners = corners
 local FULL_W, FULL_H = 1040 + 2 * MARGIN + 160, TOP + 72 + 24 + (360 + 14 + 118) + BOTTOM
 pill.onScale = function(s)
  local cam = workspace.CurrentCamera
  local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
  s = math.max(0.1, math.min(s, vp.X / FULL_W, vp.Y / FULL_H))
  for key, c in corners do
   c.scale.Scale = s
   local right, bottom = c.anchor.X == 1, c.anchor.Y == 1
   c.frame.Position = UDim2.new(c.anchor.X, (right and -MARGIN or MARGIN) * s, c.anchor.Y, (bottom and -BOTTOM or TOP) * s)
  end
 end
 pill.onScale(_G._getScale())

 function kit.text(parent, value, font, size, color, x, y, w, h, align)
  local l = createInstance("TextLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = font,
    TextSize = size,
    TextColor3 = color,
    Text = value,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    ZIndex = 20,
    TextXAlignment = align or Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
  })
  return l
 end
 function kit.icon(parent, name, size, x, y, color)
  local i = createInstance("ImageLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(size, size),
    Position = UDim2.fromOffset(x, y),
    ImageColor3 = color or SUBTLE,
    ScaleType = Enum.ScaleType.Fit,
    ZIndex = 21,
  })
  _G._nv_lazyFluent(i, name)
  return i
 end
 function kit.card(deck, name, corner, x, y, w, h, bare, asFrame)
  local c = createInstance((bare or asFrame) and "Frame" or "CanvasGroup", { Parent = corners[corner].frame })
  c:SetAttribute("NvFade", true)
  if asFrame then c.ClipsDescendants = true end
  local right, bottom = corner == "tr" or corner == "br", corner == "bl" or corner == "br"
  c.Name = name; c.AnchorPoint = corners[corner].anchor; c.Size = UDim2.fromOffset(w, h)
  c:SetAttribute("RestXS", right and 1 or 0); c:SetAttribute("RestX", right and -x or x)
  c:SetAttribute("RestYS", bottom and 1 or 0); c:SetAttribute("RestY", bottom and -y or y)
  c.Position = pill.restOf(c); c.Visible = false; c.ZIndex = 14
  c:SetAttribute("RestW", w); c:SetAttribute("RestH", h); c:SetAttribute("Bare", bare and true or false)
  c.BackgroundTransparency = 1; c.BorderSizePixel = 0
  if not asFrame then pill.setFade(c, 1) end
  if not bare then
   local radius = h <= 60 and math.floor(h / 2) or 28
   _G._nv_glass(c, radius)
   if kit.makeDraggable and h > 48 then kit.makeDraggable(c) end
   if _G._nv_fx then pcall(_G._nv_fx.attach, c, radius, { waves = h >= 80, line = h >= 80 }) end
  end
  if asFrame then pill.setFade(c, 1) end
  table.insert(deck, c)
  return c
 end
 local LAYOUT_FILE = "Yunk/layout.json"
 local hs = game:GetService("HttpService")
 local saved = {}
 pcall(function() if isfile and isfile(LAYOUT_FILE) then saved = hs:JSONDecode(readfile(LAYOUT_FILE)) or {} end end)
 local function cardKey(c)
  local wid = c:GetAttribute("WidgetId")
  if type(wid) == "string" then return "w/" .. wid end
  for idx, deck in pill.decks do
   for n, other in deck do if other == c then return tostring(idx) .. "/" .. n .. "/" .. c.Name end end
  end
 return end
 local function saveLayout()
  pcall(function()
   if isfolder and not isfolder("Yunk") then makefolder("Yunk") end
   writefile(LAYOUT_FILE, hs:JSONEncode(saved))
  end)
 end
 local function remember(c)
  local key = cardKey(c)
  if not key then return end
  saved[key] = {c:GetAttribute("DragDX") or 0, c:GetAttribute("DragDY") or 0, c:GetAttribute("Zoom") or 1, c:GetAttribute("RestW"), c:GetAttribute("RestH"), c:GetAttribute("LayoutRev")}
  saveLayout()
 end
 kit.saveCard = remember
 local prepared = {}
 pill.prepareCard = function(c)
  local key = cardKey(c) or ""
  local off = saved[key]
  local rev = c:GetAttribute("LayoutRev")
  if type(off) == "table" and rev and off[6] ~= rev then saved[key] = nil; saveLayout(); off = nil end
  if type(off) == "table" then
   c:SetAttribute("DragDX", tonumber(off[1]) or 0); c:SetAttribute("DragDY", tonumber(off[2]) or 0)
   if tonumber(off[4]) and tonumber(off[5]) then
    local z = math.clamp(tonumber(off[3]) or 1, 1, 2)
    kit.applySize(c, tonumber(off[4]) * z, tonumber(off[5]) * z)
   end
  end
  for _, d in c:GetDescendants() do
   if d:IsA("GuiButton") and d.Name ~= "DragHandle" and not d:GetAttribute("NoPress") and not d:FindFirstChildOfClass("UIScale") and _G._nv_pressable then pcall(_G._nv_pressable, d) end
  end
 end
 pill.deckPrepared = function(idx) return prepared[idx] == true end
 pill.prepareDeck = function(idx)
  if prepared[idx] or not pill.decks[idx] then return end
  prepared[idx] = true
  for _, c in pill.decks[idx] do pill.prepareCard(c) end
 end
 function kit.removeCard(c, keepLayout)
  if pill.releaseReveal then pill.releaseReveal(c) end
  if not keepLayout then
   local key = cardKey(c)
   if key then saved[key] = nil; saveLayout() end
  end
  for _, deck in pill.decks do
   for n = #deck, 1, -1 do if deck[n] == c then table.remove(deck, n) end end
  end
  c:Destroy()
 end
 local held
 function kit.cursor(name)
  pcall(function() userInputService.MouseIcon = name and ("rbxasset://SystemCursors/" .. name) or "" end)
 end
 local SKIP = {Surface = true, DragHandle = true, ResizeCorner = true, ResizeSide = true, ResizeTop = true, CornerGlint = true, NvPlate = true}
 local recs = setmetatable({}, {__mode = "k"})
 local resizeHooks = setmetatable({}, {__mode = "k"})
 function kit.onResize(c, fn) resizeHooks[c] = fn end
 local FLEX = {fixed = {0, 0}, move = {1, 0}, center = {0.5, 0}}
 local function isPicture(k) return k:IsA("ImageLabel") or k:IsA("ImageButton") end
 local function measure(k, W, H)
  if not k:IsA("GuiObject") or SKIP[k.Name] or k:GetAttribute("NoFlex") then return nil end
  local p, sz, an = k.Position, k.Size, k.AnchorPoint
  local e = {k = k, x = p.X.Offset, y = p.Y.Offset, w = sz.X.Offset, h = sz.Y.Offset, sw = sz.X.Scale, sh = sz.Y.Scale,
   bw = sz.X.Scale * W + sz.X.Offset, bh = sz.Y.Scale * H + sz.Y.Offset,
   pureX = p.X.Scale == 0 and sz.X.Scale == 0, pureY = p.Y.Scale == 0 and sz.Y.Scale == 0,
   ax = 0, aw = 0, ay = 0, ah = 0}
  e.lo = e.x - an.X * e.w; e.hi = e.lo + e.w
  e.top = e.y - an.Y * e.h; e.bot = e.top + e.h
  e.square = math.abs(e.bw - e.bh) <= 0.15 * math.max(e.bw, e.bh, 1)
  local fx, fy = k:GetAttribute("FlexX"), k:GetAttribute("FlexY")
  if e.pureX then
   if fx == "stretch" or (not FLEX[fx] and e.w >= W * 0.5 and e.hi >= W - 30) then e.ax, e.aw = an.X, 1
   elseif FLEX[fx] then e.ax = FLEX[fx][1]
   elseif math.abs(e.lo + e.w / 2 - W / 2) <= 3 then e.ax = 0.5
   elseif e.hi >= W - 30 and e.lo > W * 0.4 then e.ax = 1 end
  end
  if e.pureY then
   if fy == "stretch" or (not FLEX[fy] and e.h >= H * 0.45 and e.bot >= H - 30) then e.ay, e.ah = an.Y, 1
   elseif FLEX[fy] then e.ay = FLEX[fy][1]
   elseif math.abs(e.top + e.h / 2 - H / 2) <= 3 and e.h < H * 0.45 then e.ay = 0.5
   elseif e.bot >= H - 30 and e.top > H * 0.5 then e.ay = 1 end
  end
  if isPicture(k) and e.square and (e.aw == 1) ~= (e.ah == 1) and not (fx or fy) then
   if e.aw == 1 then e.ax, e.aw = 0, 0 else e.ay, e.ah = 0, 0 end
  end
  return e
 end
 local function rowsOf(list, W, H)
  local rows, used = {}, {}
  table.sort(list, function(a, b) return a.top < b.top end)
  for i, a in list do
   if not used[a] then
    local row = {a}; used[a] = true
    for j = i + 1, #list do
     local b = list[j]
     if not used[b] then
      local overlap = math.min(a.bot, b.bot) - math.max(a.top, b.top)
      if overlap >= 0.5 * math.min(a.h, b.h) then row[#row + 1] = b; used[b] = true end
     end
    end
    rows[#rows + 1] = row
   end
  end
  for _, row in rows do
   if #row >= 2 then
    table.sort(row, function(a, b) return a.lo < b.lo end)
    local lo, hi, wide, small, buttons = math.huge, -math.huge, false, true, true
    for _, e in row do
     lo = math.min(lo, e.lo); hi = math.max(hi, e.hi)
     if e.aw == 1 or e.k:GetAttribute("FlexX") then wide = true end
     if not (e.w <= 64 and math.abs(e.w - e.h) <= 10) then small = false end
     if not e.k:IsA("GuiButton") then buttons = false end
    end
    if not wide then
     local edgeToEdge = lo <= 30 and hi >= W - 30
     local centred = math.abs((lo + hi) / 2 - W / 2) <= 20
     local n, first, last = #row, row[1], row[#row]
     for i, e in row do
      e.ax, e.aw = 0, 0
      if buttons and not small and edgeToEdge then
       e.aw = 1 / n; e.ax = (i - 1) / n + e.k.AnchorPoint.X / n
      elseif edgeToEdge then
       local span = last.lo - first.lo
       e.ax = span > 0 and (e.lo - first.lo) / span or 0
      elseif centred then
       e.ax = 0.5
      elseif hi >= W - 30 and lo > W * 0.4 then
       e.ax = 1
      end
     end
    end
    local down = false
    for _, e in row do if e.ay == 1 and e.ah == 0 then down = true end end
    if down then for _, e in row do if e.ah == 0 and e.pureY then e.ay = 1 end end end
   end
  end
  table.sort(list, function(a, b) return a.top < b.top end)
  for i, e in list do
   if e.ay == 1 and e.ah == 0 then
    local near
    for j = i - 1, 1, -1 do
     local f = list[j]
     if f.bot <= e.top + 2 and math.min(f.hi, e.hi) - math.max(f.lo, e.lo) > 0 then
      if not near or f.bot > near.bot then near = f end
     end
    end
    if near and e.top - near.bot < 14 and not (near.ay == 1 and near.ah == 0) then e.ay = 0 end
   end
  end
  for _, e in list do
   local k = e.k
   if e.pureX and e.aw == 0 and k:IsA("TextLabel") and k.TextXAlignment == Enum.TextXAlignment.Left and not k:GetAttribute("FlexX") then
    local beside
    for _, f in list do
     if f ~= e and f.pureX and f.lo > e.lo and f.top < e.bot and f.bot > e.top and (not beside or f.lo < beside.lo) then beside = f end
    end
    if beside and beside.ax > e.ax then e.aw = beside.ax - e.ax end
   end
  end
 end
 local reflow
 local function place(e, dw, dh, depth)
  local k = e.k
  if not k.Parent then return end
  local p, sz = k.Position, k.Size
  local x, w = e.x, e.w
  if e.pureX then x = e.x + e.ax * dw; w = e.w + e.aw * dw end
  local y, h = e.y, e.h
  if e.pureY then y = e.y + e.ay * dh; h = e.h + e.ah * dh end
  local np = UDim2.new(p.X.Scale, x, p.Y.Scale, y)
  local ns = UDim2.new(sz.X.Scale, w, sz.Y.Scale, h)
  if np ~= p then k.Position = np end
  if ns ~= sz then k.Size = ns end
  if (e.aw > 0 or e.ah > 0) and isPicture(k) and k.ScaleType == Enum.ScaleType.Stretch and (dw ~= 0 or dh ~= 0) then k.ScaleType = Enum.ScaleType.Crop end
  local cdw = (e.pureX and e.aw * dw or 0) + e.sw * dw
  local cdh = (e.pureY and e.ah * dh or 0) + e.sh * dh
  if depth < 6 and (cdw ~= 0 or cdh ~= 0 or recs[k]) then reflow(k, e.bw, e.bh, cdw, cdh, depth + 1) end
 end
 reflow = function(container, W, H, dw, dh, depth)
  if container:IsA("ScrollingFrame") then dh = 0 end
  local rec = recs[container]
  if not rec then
   rec = {kids = {}, dw = 0, dh = 0}
   recs[container] = rec
   for _, k in container:GetChildren() do
    local e = measure(k, W, H)
    if e then rec.kids[#rec.kids + 1] = e end
   end
   if not container:FindFirstChildWhichIsA("UIGridStyleLayout") then
    local list = {}
    for _, e in rec.kids do if e.pureX or e.pureY then list[#list + 1] = e end end
    rowsOf(list, W, H)
   end
   container.ChildAdded:Connect(function(k)
    task.defer(function()
     if k.Parent ~= container then return end
     local e = measure(k, W, H)
     if not e then return end
     rec.kids[#rec.kids + 1] = e
     if rec.dw ~= 0 or rec.dh ~= 0 then place(e, rec.dw, rec.dh, depth) end
    end)
   end)
  end
  if rec.dw == dw and rec.dh == dh then return end
  rec.dw, rec.dh = dw, dh
  local live = {}
  for _, e in rec.kids do
   if e.k.Parent == container then
    live[#live + 1] = e
    place(e, dw, dh, depth)
   end
  end
  rec.kids = live
 end
 function kit.forgetReflow(c)
  recs[c] = nil
 end
 function kit.adoptReflow(from, to)
  if recs[from] and not recs[to] then recs[to] = recs[from] end
  recs[from] = nil
 end
 function kit.captureBase(c)
  if c:GetAttribute("BaseW") then return end
  c:SetAttribute("BaseW", c:GetAttribute("RestW") or c.Size.X.Offset)
  c:SetAttribute("BaseH", c:GetAttribute("RestH") or c.Size.Y.Offset)
 end
 function kit.baseSize(c)
  return Vector2.new(c:GetAttribute("BaseW") or c.Size.X.Offset, c:GetAttribute("BaseH") or c.Size.Y.Offset)
 end
 function kit.zooms(c)
  return not resizeHooks[c] and not c:FindFirstChildWhichIsA("ScrollingFrame", true) and not c:GetAttribute("NoZoom")
 end
 function kit.shownSize(c)
  local s = c:GetAttribute("Zoom") or 1
  return (c:GetAttribute("RestW") or c.Size.X.Offset) * s, (c:GetAttribute("RestH") or c.Size.Y.Offset) * s
 end
 local ZONES = {
  ResizeCorner = function(s) return UDim2.fromOffset(26 / s, 26 / s) end,
  ResizeSide = function(s) return UDim2.new(0, 10 / s, 1, -40 / s) end,
  ResizeTop = function(s) return UDim2.new(1, -40 / s, 0, 10 / s) end,
 }
 local function paintZoom(c, s)
  local zoom = c:FindFirstChild("Zoom")
  if zoom and zoom:IsA("UIScale") and zoom.Scale ~= s then zoom.Scale = s end
  local corner = c:FindFirstChildOfClass("UICorner")
  local surface = c:FindFirstChild("Surface")
  if corner and not c:GetAttribute("BaseRadius") then c:SetAttribute("BaseRadius", corner.CornerRadius.Offset) end
  local r = (c:GetAttribute("BaseRadius") or 0) / s
  if corner then corner.CornerRadius = UDim.new(0, r) end
  if surface then
   local sc = surface:FindFirstChildOfClass("UICorner")
   if sc then sc.CornerRadius = UDim.new(0, r) end
   local rim = surface:FindFirstChild("Rim")
   if rim then rim.Thickness = 1 / s end
  end
  local plate = pill.revealPlate[c]
  local kids = c:GetChildren()
  if plate and plate.Parent == c then
   for _, k in plate:GetChildren() do kids[#kids + 1] = k end
  end
  for _, k in kids do
   if k:GetAttribute("NvRim") then
    local kc = k:FindFirstChildOfClass("UICorner")
    if kc then kc.CornerRadius = UDim.new(0, r) end
    local ks = k:FindFirstChildOfClass("UIStroke")
    if ks then ks.Thickness = (tonumber(k:GetAttribute("NvRim")) or 1) / s end
   end
  end
  for name, size in ZONES do
   local z = c:FindFirstChild(name)
   if z then z.Size = size(s) end
  end
 end
 function kit.applySize(c, w, h)
  kit.captureBase(c)
  local bw, bh = c:GetAttribute("BaseW"), c:GetAttribute("BaseH")
  w, h = math.max(w, bw), math.max(h, bh)
  local s = 1
  if kit.zooms(c) then s = math.clamp(math.min(w / bw, h / bh), 1, 2) end
  local lw, lh = w / s, h / s
  c.Size = UDim2.fromOffset(lw, lh)
  c:SetAttribute("RestW", lw); c:SetAttribute("RestH", lh)
  c:SetAttribute("Zoom", s ~= 1 and s or nil)
  paintZoom(c, s)
  local plate = pill.revealPlate[c]
  reflow((plate and plate.Parent == c) and plate or c, bw, bh, lw - bw, lh - bh, 0)
  local hook = resizeHooks[c]
  if hook then pcall(hook, lw, lh) end
 end
 function kit.rebase(c, w, h)
  local z = c:GetAttribute("Zoom") or 1
  local bw, bh = c:GetAttribute("BaseW"), c:GetAttribute("BaseH")
  local ew = bw and math.max(0, (c:GetAttribute("RestW") or bw) - bw) or 0
  local eh = bh and math.max(0, (c:GetAttribute("RestH") or bh) - bh) or 0
  c:SetAttribute("BaseW", w); c:SetAttribute("BaseH", h)
  kit.applySize(c, (w + ew) * z, (h + eh) * z)
 end
 function kit.makeDraggable(c)
  local handle = createInstance("TextButton", {
    Parent = c,
    Name = "DragHandle",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 3,
  })
  local lift = createInstance("UIScale", { Parent = c, Name = "Zoom" })
  local lastClick = 0
  local ax, ay = c.AnchorPoint.X, c.AnchorPoint.Y
  local cx, cy = 1 - ax, 1 - ay
  local function zoneFor(kind)
   local z = createInstance("TextButton", {
     Parent = c,
     Name = "Resize" .. kind,
     Text = "",
     AutoButtonColor = false,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     ZIndex = 60,
   })
   if kind == "Corner" then
    z.Size = UDim2.fromOffset(26, 26); z.AnchorPoint = Vector2.new(cx, cy); z.Position = UDim2.fromScale(cx, cy)
   elseif kind == "Side" then
    z.Size = UDim2.new(0, 10, 1, -40); z.AnchorPoint = Vector2.new(cx, 0.5); z.Position = UDim2.fromScale(cx, 0.5)
   else
    z.Size = UDim2.new(1, -40, 0, 10); z.AnchorPoint = Vector2.new(0.5, cy); z.Position = UDim2.fromScale(0.5, cy)
   end
   local cursor = kind == "Corner" and ((cx == cy) and "SizeNWSE" or "SizeNESW") or (kind == "Side" and "SizeEW" or "SizeNS")
   z.MouseEnter:Connect(function() kit.cursor(cursor) end)
   z.MouseLeave:Connect(function() if not held then kit.cursor(nil) end end)
   z.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if pill.deckMode == nil then return end
    if pill.releaseReveal then pill.releaseReveal(c) end
    kit.captureBase(c)
    local w0, h0 = kit.shownSize(c)
    held = {resize = true, card = c, cursor = cursor, start = Vector2.new(input.Position.X, input.Position.Y),
     w0 = w0, h0 = h0, cw = w0, ch = h0,
     sx = kind ~= "Top" and (cx == 1 and 1 or -1) or 0, sy = kind ~= "Side" and (cy == 1 and 1 or -1) or 0,
     moving = true, z = c.ZIndex}
    c.ZIndex = 40
    pill.shadowTo(c, 0.2, TweenInfo.new(0.2))
   end)
  end
  if not _isMobile then zoneFor("Corner"); zoneFor("Side"); zoneFor("Top") end
  handle.MouseEnter:Connect(function() if not held then kit.cursor("OpenHand") end end)
  handle.MouseLeave:Connect(function() if not held then kit.cursor(nil) end end)
  handle.InputBegan:Connect(function(input)
   if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
   if pill.deckMode == nil then return end
   if pill.releaseReveal then pill.releaseReveal(c) end
   local touch = input.UserInputType == Enum.UserInputType.Touch
   if touch then
    held = {card = c, lift = lift, start = Vector2.new(input.Position.X, input.Position.Y), touch = true, at = os.clock(),
     dx = c:GetAttribute("DragDX") or 0, dy = c:GetAttribute("DragDY") or 0, moving = false, z = c.ZIndex}
    return
   end
   if os.clock() - lastClick < 0.32 then
    lastClick = 0
    if kit.resetCard and kit.resetCard(c) then return end
    c:SetAttribute("DragDX", 0); c:SetAttribute("DragDY", 0)
    local key = cardKey(c); if key then saved[key] = nil; saveLayout() end
    tween(c, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = pill.restOf(c)})
    local bw, bh = c:GetAttribute("BaseW"), c:GetAttribute("BaseH")
    if bw and bh then kit.applySize(c, bw, bh) end
    if pill.paintReset then task.delay(0.05, pill.paintReset) end
    return
   end
   lastClick = os.clock()
   held = {card = c, lift = lift, start = Vector2.new(input.Position.X, input.Position.Y),
    dx = c:GetAttribute("DragDX") or 0, dy = c:GetAttribute("DragDY") or 0, moving = false, z = c.ZIndex}
  end)
 end
 do
  function kit.snapCard(c, sc)
   local deck = pill.decks[pill.deckMode] or {}
   local goal = pill.restOf(c)
   local pos = c.AbsolutePosition + (Vector2.new(goal.X.Offset, goal.Y.Offset) - Vector2.new(c.Position.X.Offset, c.Position.Y.Offset)) * sc
   local size = c.AbsoluteSize
   local T, GAP = 18, 14 * sc
   local xs, ys = {}, {}
   for _, o in deck do
    if o ~= c and o.Parent and o.Visible then
     local p, s2 = o.AbsolutePosition, o.AbsoluteSize
     for _, v in {p.X, p.X + s2.X / 2, p.X + s2.X, p.X + s2.X + GAP, p.X - GAP} do xs[#xs + 1] = v end
     for _, v in {p.Y, p.Y + s2.Y / 2, p.Y + s2.Y, p.Y + s2.Y + GAP, p.Y - GAP} do ys[#ys + 1] = v end
    end
   end
   local cam = workspace.CurrentCamera
   if cam then xs[#xs + 1] = cam.ViewportSize.X / 2 end
   local function best(mine, lines)
    local d = nil
    for _, m in mine do
     for _, t in lines do
      local diff = t - m
      if math.abs(diff) <= T and (not d or math.abs(diff) < math.abs(d)) then d = diff end
     end
    end
    return d
   end
   local dx = best({pos.X, pos.X + size.X / 2, pos.X + size.X}, xs)
   local dy = best({pos.Y, pos.Y + size.Y / 2, pos.Y + size.Y}, ys)
   if dx then c:SetAttribute("DragDX", (c:GetAttribute("DragDX") or 0) + dx / sc) end
   if dy then c:SetAttribute("DragDY", (c:GetAttribute("DragDY") or 0) + dy / sc) end
  end
 end
 userInputService.InputChanged:Connect(function(input)
  if not held then return end
  if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
  if held.resize then
   local ui = held.card.Parent:FindFirstChildOfClass("UIScale")
   local sc = ui and ui.Scale or 1
   local d = (Vector2.new(input.Position.X, input.Position.Y) - held.start) / sc
   local base = kit.baseSize(held.card)
   held.tw = math.clamp(held.w0 + d.X * held.sx, base.X, base.X * 2)
   held.th = math.clamp(held.h0 + d.Y * held.sy, base.Y, base.Y * 2)
   return
  end
  local delta = Vector2.new(input.Position.X, input.Position.Y) - held.start
  if not held.moving then
   if held.touch and os.clock() - held.at < 0.28 then
    if delta.Magnitude > 14 then held = nil end
    return
   end
   if delta.Magnitude < 6 then return end
   held.moving = true
   kit.cursor("ClosedHand")
   held.card.ZIndex = 40
   pill.shadowTo(held.card, 0.2, TweenInfo.new(0.22))
  end
  local ui = held.card.Parent:FindFirstChildOfClass("UIScale")
  local sc = ui and ui.Scale or 1
  held.card:SetAttribute("DragDX", held.dx + delta.X / sc)
  held.card:SetAttribute("DragDY", held.dy + delta.Y / sc)
 end)
 runService.RenderStepped:Connect(function(dt)
  if not (held and held.moving) then return end
  if held.resize then
   if held.tw and (math.abs(held.tw - held.cw) > 0.01 or math.abs(held.th - held.ch) > 0.01) then
    local a = 1 - math.exp(-dt * 26)
    held.cw = held.cw + (held.tw - held.cw) * a
    held.ch = held.ch + (held.th - held.ch) * a
    kit.applySize(held.card, held.cw, held.ch)
   end
   return
  end
  local c = held.card
  local goal = pill.restOf(c)
  local a = 1 - math.exp(-dt * 22)
  local p = c.Position
  c.Position = UDim2.new(goal.X.Scale, p.X.Offset + (goal.X.Offset - p.X.Offset) * a, goal.Y.Scale, p.Y.Offset + (goal.Y.Offset - p.Y.Offset) * a)
 end)
 userInputService.InputEnded:Connect(function(input)
  if not held then return end
  if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
  local h = held
  held = nil
  if not h.moving then return end
  local c = h.card
  kit.cursor(nil)
  if h.resize then
   if h.tw then kit.applySize(c, math.floor(h.tw + 0.5), math.floor(h.th + 0.5)) end
   pill.shadowTo(c, 0.45, TweenInfo.new(0.3))
   task.delay(0.3, function() c.ZIndex = h.z end)
   remember(c)
   if pill.paintReset then pill.paintReset() end
   return
  end

  local ui = c.Parent:FindFirstChildOfClass("UIScale")
  local sc = ui and ui.Scale or 1
  if _G._nv_snapCards ~= false then pcall(kit.snapCard, c, sc) end
  local cam = workspace.CurrentCamera
  local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
  local inset = game:GetService("GuiService"):GetGuiInset()
  local goal = pill.restOf(c)
  local p = c.AbsolutePosition + (Vector2.new(goal.X.Offset, goal.Y.Offset) - Vector2.new(c.Position.X.Offset, c.Position.Y.Offset)) * sc
  local sz = c.AbsoluteSize
  local fixX = math.max(0, 8 - p.X) - math.max(0, p.X + sz.X - (vp.X - 8))
  local fixY = math.max(0, 8 - inset.Y - p.Y) - math.max(0, p.Y + sz.Y - (vp.Y - inset.Y - 8))
  c:SetAttribute("DragDX", (c:GetAttribute("DragDX") or 0) + fixX / sc)
  c:SetAttribute("DragDY", (c:GetAttribute("DragDY") or 0) + fixY / sc)
  tween(c, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = pill.restOf(c)})
  pill.shadowTo(c, 0.45, TweenInfo.new(0.3))
  task.delay(0.4, function() c.ZIndex = h.z end)
  remember(c)
  if pill.paintReset then pill.paintReset() end
 end)
 pill.deckIsCustom = function(idx)
  for _, c in pill.decks[idx] or {} do
   local bw, bh = c:GetAttribute("BaseW"), c:GetAttribute("BaseH")
   local resized = bw and (math.abs((c:GetAttribute("RestW") or bw) - bw) > 0.5 or math.abs((c:GetAttribute("RestH") or bh) - bh) > 0.5)
   resized = resized or (c:GetAttribute("Zoom") or 1) > 1.002
   if math.abs(c:GetAttribute("DragDX") or 0) > 0.5 or math.abs(c:GetAttribute("DragDY") or 0) > 0.5 or resized then return true end
  end
  return false
 end
 pill.resetDeck = function(idx)
  for n, c in pill.decks[idx] or {} do
   c:SetAttribute("DragDX", 0); c:SetAttribute("DragDY", 0)
   local key = cardKey(c); if key then saved[key] = nil end
   local info = TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, (n - 1) * 0.02)
   tween(c, info, {Position = pill.restOf(c)})
   local bw, bh = c:GetAttribute("BaseW"), c:GetAttribute("BaseH")
   if bw and bh and ((c:GetAttribute("RestW") or bw) ~= bw or (c:GetAttribute("RestH") or bh) ~= bh or c:GetAttribute("Zoom")) then
    local w0, h0 = kit.shownSize(c)
    local t0 = os.clock()
    local conn
    conn = runService.RenderStepped:Connect(function()
     local k = math.clamp((os.clock() - t0) / 0.45, 0, 1)
     k = 1 - (1 - k) ^ 4
     kit.applySize(c, w0 + (bw - w0) * k, h0 + (bh - h0) * k)
     if k >= 1 then conn:Disconnect() end
    end)
   end
  end
  saveLayout()
  if pill.paintReset then task.delay(0.05, pill.paintReset) end
 end
 local LY = {}
 LY.MAX = 10
 function LY.cleanName(s)
  if type(s) ~= "string" then return "" end
  s = s:match("^%s*(.-)%s*$")
  local n = utf8.len(s)
  if n and n > 24 then return s:sub(1, utf8.offset(s, 25) - 1) end
  if not n and #s > 24 then return s:sub(1, 24) end
  return s
 end
 function LY.reserved(name)
  return LY.cleanName(name):lower() == "default"
 end
 function LY.find(list, name)
  local key = LY.cleanName(name):lower()
  if key == "" then return nil end
  for i, l in list do
   if type(l) == "table" and type(l.name) == "string" and l.name:lower() == key then return i end
  end
  return nil
 end
 function LY.copySpots(t)
  local out = {}
  if type(t) ~= "table" then return out end
  for k, v in t do
   if type(k) == "string" and type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number" then
    local e = {}
    for i = 1, 5 do
     if type(v[i]) ~= "number" then break end
     e[i] = v[i]
    end
    out[k] = e
   end
  end
  return out
 end
 function LY.sanitize(raw)
  local out = {list = {}, last = nil}
  local list = type(raw) == "table" and raw.list
  if type(list) ~= "table" then return out end
  for _, l in list do
   if #out.list >= LY.MAX then break end
   if type(l) == "table" then
    local name = LY.cleanName(l.name)
    if name ~= "" and not LY.find(out.list, name) then
     out.list[#out.list + 1] = {name = name, at = type(l.at) == "number" and l.at or 0, spots = LY.copySpots(l.spots)}
    end
   end
  end
  local i = type(raw.last) == "string" and LY.find(out.list, raw.last)
  out.last = i and out.list[i].name or nil
  return out
 end
 function LY.dateText(at)
  return "Saved " .. (os.date("%b %d", tonumber(at) or 0):gsub(" 0", " "))
 end
 function LY.target(e, bw, bh)
  if type(e) ~= "table" then return 0, 0, bw, bh end
  local z = tonumber(e[3]) or 1
  local w, h = tonumber(e[4]), tonumber(e[5])
  if not (w and h) then return e[1] or 0, e[2] or 0, bw, bh end
  return e[1] or 0, e[2] or 0, w * z, h * z
 end
 function LY.matches(e, dx, dy, w, h, bw, bh)
  local tx, ty, tw, th = LY.target(e, bw, bh)
  return math.abs(dx - tx) <= 0.5 and math.abs(dy - ty) <= 0.5 and math.abs(w - tw) <= 0.5 and math.abs(h - th) <= 0.5
 end
 local layoutStore = {}
 local LAYOUTS_FILE = "Yunk/layouts.json"
 layoutStore.data = {list = {}, last = nil}
 function layoutStore.load()
  local raw
  pcall(function() if isfile and isfile(LAYOUTS_FILE) then raw = hs:JSONDecode(readfile(LAYOUTS_FILE)) end end)
  layoutStore.data = LY.sanitize(raw)
 end
 function layoutStore.save()
  pcall(function()
   if isfolder and not isfolder("Yunk") then makefolder("Yunk") end
   writefile(LAYOUTS_FILE, hs:JSONEncode({v = 1, last = layoutStore.data.last, list = layoutStore.data.list}))
  end)
 end
 layoutStore.load()
 local function glideCard(c, dx, dy, w, h, delay, instant)
  c:SetAttribute("DragDX", dx); c:SetAttribute("DragDY", dy)
  if instant then
   kit.applySize(c, w, h)
   c.Position = pill.restOf(c)
   return
  end
  tween(c, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, delay), {Position = pill.restOf(c)})
  local w0, h0 = kit.shownSize(c)
  if math.abs(w0 - w) < 0.5 and math.abs(h0 - h) < 0.5 then return end
  local t0 = os.clock()
  local conn
  conn = runService.RenderStepped:Connect(function()
   local k = math.clamp((os.clock() - t0) / 0.45, 0, 1)
   k = 1 - (1 - k) ^ 4
   if c.Parent then kit.applySize(c, w0 + (w - w0) * k, h0 + (h - h0) * k) end
   if k >= 1 or not c.Parent then conn:Disconnect() end
  end)
 end
 function kit.applySpots(spots)
  saved = LY.copySpots(spots)
  saveLayout()
  for idx, deck in pill.decks do
   if prepared[idx] then
    local shown = pill.deckMode == idx
    for n, c in deck do
     if c:FindFirstChild("DragHandle") then
      local bw = c:GetAttribute("BaseW") or c:GetAttribute("RestW") or c.Size.X.Offset
      local bh = c:GetAttribute("BaseH") or c:GetAttribute("RestH") or c.Size.Y.Offset
      local dx, dy, w, h = LY.target(saved[cardKey(c) or ""], bw, bh)
      glideCard(c, dx, dy, w, h, (n - 1) * 0.02, not shown)
     end
    end
   end
  end
  if pill.paintReset then task.delay(0.5, pill.paintReset) end
 end
 _G._nv_layouts = {
  max = LY.MAX,
  dateText = LY.dateText,
  list = function() return layoutStore.data.list end,
  last = function() return layoutStore.data.last end,
  has = function(name) return LY.find(layoutStore.data.list, name) ~= nil end,
  reserved = LY.reserved,
  save = function(name)
   name = LY.cleanName(name)
   if name == "" or LY.reserved(name) then return false end
   local list = layoutStore.data.list
   local i = LY.find(list, name)
   local entry = {name = name, at = os.time(), spots = LY.copySpots(saved)}
   if i then
    list[i] = entry
   elseif #list >= LY.MAX then
    return false
   else
    table.insert(list, 1, entry)
   end
   layoutStore.data.last = name
   layoutStore.save()
   if pill.paintReset then task.defer(pill.paintReset) end
   return true
  end,
  apply = function(name)
   local i = LY.find(layoutStore.data.list, name)
   if not i then return false end
   local layout = layoutStore.data.list[i]
   kit.applySpots(layout.spots)
   layoutStore.data.last = layout.name
   layoutStore.save()
   if _nvL.notify then pcall(_nvL.notify, "Layouts", "Layout applied: " .. layout.name, 3) end
   return true
  end,
  reset = function()
   kit.applySpots({})
   layoutStore.data.last = nil
   layoutStore.save()
   if _nvL.notify then pcall(_nvL.notify, "Layouts", "Layout applied: Default", 3) end
  end,
  remove = function(name)
   local i = LY.find(layoutStore.data.list, name)
   if not i then return end
   local gone = table.remove(layoutStore.data.list, i)
   if layoutStore.data.last == gone.name then layoutStore.data.last = nil end
   layoutStore.save()
   if pill.paintReset then task.defer(pill.paintReset) end
  end,
 }
 local function activeSpots()
  local last = layoutStore.data.last
  local i = last and LY.find(layoutStore.data.list, last)
  return i and layoutStore.data.list[i].spots or nil
 end
 local function baseOf(c)
  return c:GetAttribute("BaseW") or c:GetAttribute("RestW") or c.Size.X.Offset, c:GetAttribute("BaseH") or c:GetAttribute("RestH") or c.Size.Y.Offset
 end
 local function placeFromSpots(c, spots, delay, instant)
  local key = cardKey(c)
  local e = key and spots[key] or nil
  if key then saved[key] = e and LY.copySpots({[key] = e})[key] or nil end
  local bw, bh = baseOf(c)
  local dx, dy, w, h = LY.target(e, bw, bh)
  glideCard(c, dx, dy, w, h, delay, instant)
 end
 local baseReset = pill.resetDeck
 pill.resetDeck = function(idx)
  local spots = activeSpots()
  if not spots then return baseReset(idx) end
  for n, c in pill.decks[idx] or {} do
   if c:FindFirstChild("DragHandle") then placeFromSpots(c, spots, (n - 1) * 0.02, pill.deckMode ~= idx) end
  end
  saveLayout()
  if pill.paintReset then task.delay(0.5, pill.paintReset) end
 end
 function kit.resetCard(c)
  local spots = activeSpots()
  if not spots then return false end
  placeFromSpots(c, spots, 0, false)
  saveLayout()
  if pill.paintReset then task.delay(0.5, pill.paintReset) end
  return true
 end
 local baseCustom = pill.deckIsCustom
 pill.deckIsCustom = function(idx)
  local spots = activeSpots()
  if not spots then return baseCustom(idx) end
  for _, c in pill.decks[idx] or {} do
   if c:FindFirstChild("DragHandle") then
    local key = cardKey(c)
    local bw, bh = baseOf(c)
    local sw, sh = kit.shownSize(c)
    if not LY.matches(key and spots[key], c:GetAttribute("DragDX") or 0, c:GetAttribute("DragDY") or 0, sw, sh, bw, bh) then return true end
   end
  end
  return false
 end
 do
  local tl = corners.tl.frame
  local island = createInstance("Frame", {
    Parent = tl,
    Name = "ResetLayout",
    ZIndex = 60,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(0, 0),
    Size = UDim2.fromOffset(140, 36),
    Position = UDim2.fromOffset(0, 92),
    Visible = false,
  })
  island:SetAttribute("NvFade", true)
  _G._nv_glass(island, 18, true)
  if _G._nv_fx then pcall(_G._nv_fx.attach, island, 18, { waves = false, line = false, strength = 0.9 }) end
  local btn = createInstance("TextButton", {
    Parent = island,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 61,
  })
  kit.icon(island, "reset", 16, 14, 10, C.TEXT).ZIndex = 62
  kit.text(island, "Reset layout", Enum.Font.GothamBold, 13, C.TEXT, 38, 0, 96, 36).ZIndex = 62
  local hoverLift = createInstance("Frame", {
    Parent = island,
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 59,
  })
  createInstance("UICorner", { Parent = hoverLift, CornerRadius = UDim.new(0, 18) })
  local shown = false
  pill.paintReset = function()
   local want = pill.expanded and _nvL.wrap and _nvL.wrap.Visible and type(pill.deckMode) == "number" and pill.deckIsCustom and pill.deckIsCustom(pill.deckMode) or false
   local x = pill.deckMode == 1 and 128 or 0
   if want == shown then
    if shown and island.Position.X.Offset ~= x then
     tween(island, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(x, 92)})
    end
    return
   end
   shown = want
   if want then
    island.Visible = true
    island.Position = UDim2.fromOffset(x, 100); pill.setFade(island, 1)
    tween(island, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(x, 92), GroupTransparency = 0})
   else
    tween(island, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(island.Position.X.Offset, 98), GroupTransparency = 1})
    task.delay(0.22, function() if not shown then island.Visible = false end end)
   end
  end
  btn.MouseEnter:Connect(function() tween(hoverLift, TweenInfo.new(0.15), {BackgroundTransparency = 0.93}) end)
  btn.MouseLeave:Connect(function() tween(hoverLift, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end)
  if _G._nv_pressable then pcall(_G._nv_pressable, btn, 0.95) end
  btn.Activated:Connect(function()
   if type(pill.deckMode) == "number" and pill.resetDeck then pill.resetDeck(pill.deckMode) end
  end)
 end
 function kit.header(c, title, iconName)
  kit.text(c, title, Enum.Font.GothamBold, 14, C.TEXT, 18, 16, c.Size.X.Offset - 70, 18)
  if iconName then kit.icon(c, iconName, 18, c.Size.X.Offset - 36, 16) end
 end
 function kit.title(deck, title, subtitle)
  local g = kit.card(deck, "Title", "tl", 0, 0, 760, 72, true)
  local t = kit.text(g, title, Enum.Font.GothamBlack, 30, C.TEXT, 0, 0, 760, 36)
  local s = kit.text(g, subtitle or "", Enum.Font.GothamMedium, 13, C.SUB, 1, 40, 760, 18)
  kit.inks[#kit.inks + 1] = createInstance("UIGradient", { Parent = t, Rotation = 90, Enabled = false })
  task.defer(kit.paintInk)
  return t, s
 end
 kit.inks = {}
 function kit.paintInk()
  local look = _G._nv_themeLook
  for _, ink in kit.inks do
   if look and look.ink then ink.Color = look.ink end
   ink.Enabled = look ~= nil and look.ink ~= nil and not ink.Parent:FindFirstChild("LiveGradient")
  end
 end
 function kit.softButton(parent, x, y, w, h, onClick, tint, radius, noPress)
  local b = createInstance("TextButton", {
    Parent = parent,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    ZIndex = 20,
  })
  radius = radius or math.min(math.floor(h / 2), 18)
  createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(0, radius) })
  local g
  if tint then
   b.BackgroundColor3 = tint
  else
   b.BackgroundColor3 = Color3.new(1, 1, 1)
   g = createInstance("UIGradient", {
     Parent = b,
     Rotation = 90,
     Color = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35)),
   })
  end
  local rim = createInstance("UIStroke", {
    Parent = b,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = Color3.new(1, 1, 1),
    Thickness = 1,
  })
  if g and _G._nv_tone then pcall(_G._nv_tone, g, rim) end
  pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  local rimLight = createInstance("UIGradient", {
    Parent = rim,
    Rotation = 90,
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.4, 0.96), NumberSequenceKeypoint.new(1, 0.97)}),
  })
  local lift = createInstance("Frame", {
    Parent = b,
    Name = "Lift",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 21,
  })
  createInstance("UICorner", { Parent = lift, CornerRadius = UDim.new(0, radius) })
  local fill = tint or Color3.fromRGB(46, 46, 49)
  local peak = math.max(fill.R, fill.G, fill.B)
  local glowColor, glowRest, glowHover = Color3.new(1, 1, 1), 0.1, 0.18
  if 0.2126 * fill.R + 0.7152 * fill.G + 0.0722 * fill.B > 0.6 then
   glowColor, glowRest, glowHover = fill, 0.18, 0.28
  elseif tint and peak > 0.12 and peak - math.min(fill.R, fill.G, fill.B) > 0.06 then
   glowColor, glowRest, glowHover = Color3.new(fill.R / peak, fill.G / peak, fill.B / peak), 0.12, 0.2
  end
  local reach = math.clamp(h / 44, 0.6, 1)
  glowRest, glowHover = 1 - glowRest * reach, 1 - glowHover * reach
  local glow
  pcall(function()
   glow = createInstance("UIShadow", {
     Parent = b,
     Name = "ButtonGlow",
     Color = glowColor,
     BlurRadius = UDim.new(0, math.clamp(math.floor(h * 0.28 + 0.5), 6, 12)),
     Offset = UDim2.fromOffset(0, 1),
     Transparency = glowRest,
     ZIndex = -1,
   })
  end)
  if glow then
   b:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
    local rv, rb = _G._nv_fadeRestValue, _G._nv_revealBase and _G._nv_revealBase[b]
    local on = (rb and rb.BackgroundTransparency or rv and rv(b, "BackgroundTransparency") or b.BackgroundTransparency) < 0.6
    if glow.Enabled ~= on then glow.Enabled = on end
   end)
  end
  local function glowTo(v)
   if not glow then return end
   local p, faded = b.Parent, _G._nv_frameFadeOf
   while faded and p do
    if faded(p) > 0 then
     if _G._nv_fadeRestSet then _G._nv_fadeRestSet(glow, "Transparency", v) end
     return
    end
    p = p.Parent
   end
   tween(glow, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {Transparency = v})
  end
  local function closing()
   local p = b.Parent
   while p do
    if p.GetAttribute and p:GetAttribute("_nvClosing") then return true end
    p = p.Parent
   end
   return false
  end
  b.MouseEnter:Connect(function()
   if closing() then return end
   tween(lift, TweenInfo.new(0.18), {BackgroundTransparency = 0.95})
   glowTo(glowHover)
  end)
  b.MouseLeave:Connect(function()
   glowTo(glowRest)
   if closing() then return end
   tween(lift, TweenInfo.new(0.18), {BackgroundTransparency = 1})
  end)
  if noPress or parent:GetAttribute("NoPress") then b:SetAttribute("NoPress", true) end
  if _G._nv_pressable and not b:GetAttribute("NoPress") then pcall(_G._nv_pressable, b, 0.95) end
  if onClick then b.Activated:Connect(onClick) end
  return b
 end
 kit.recent, kit.onRecent = {}, nil
 function kit.remember(text)
  for n = #kit.recent, 1, -1 do if kit.recent[n] == text then table.remove(kit.recent, n) end end
  table.insert(kit.recent, 1, text)
  while #kit.recent > 6 do table.remove(kit.recent) end
  if kit.onRecent then pcall(kit.onRecent) end
 end
 function kit.run(text, remember)
  if remember then kit.remember(text) end
  task.spawn(function()
   local t = 0
   while not _G._nv_execCmd and t < 8 do task.wait(0.1); t += 0.1 end
   if _G._nv_execCmd then pcall(_G._nv_execCmd, text, false) end
  end)
 end
end
