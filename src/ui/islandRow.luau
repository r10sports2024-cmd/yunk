return function(Cards, env)
 local isl, spring, ease, createInstance, Q, an = env.isl, env.spring, env.ease, env.createInstance, env.Q, env.an
 local WHITE = env.WHITE
 local NK = NumberSequenceKeypoint.new
 local ORDER = {"music", "anim", "target", "voice", "toggles"}
 local LIVE = {target = true, voice = true, toggles = true}
 local D, GAP, MID_W, MID_H, Y = 40, 8, 88, 40, 10
 local sg = isl.sg
 local R = {wasLeft = false, DWELL = 2.4, k = 0, bubbles = {}, mid = {x = 120, v = 0, g = MID_W}, off = {x = 0, v = 0, g = 0}, active = {}, artSign = 1, waveA = 0, wave = {}, cx = 0}

 local function new(class, parent, props)
  props = props or {}
  props.Parent = parent
  return createInstance(class, props)
 end
 local function plain(f)
  f:SetAttribute("NvNoTone", true)
  return f
 end
 local function unit(v) return math.clamp(v, 0, 1) end
 local TOP_A, LEFT_A = Vector2.new(0.5, 0), Vector2.new(0, 0.5)
 function R.anchor(f)
  local a = isl.dock == "left" and LEFT_A or TOP_A
  if f.AnchorPoint ~= a then f.AnchorPoint = a end
 end
 local function long(f) return isl.dock == "left" and f.Size.Y.Offset or f.Size.X.Offset end
 local function along(f) return isl.dock == "left" and f.Position.Y.Offset or f.Position.X.Offset end

 local function shell(parent, name, z)
  local f = plain(new("TextButton", parent, {
    Name = name, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = z,
  }))
  new("UICorner", f, {CornerRadius = UDim.new(1, 0)})
  local rim = new("UIStroke", f, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = WHITE, Thickness = 1, Transparency = 1})
  pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  new("UIGradient", rim, {Rotation = 90, Transparency = NumberSequence.new({NK(0, 0.8), NK(0.5, 0.93), NK(1, 0.89)})})
  local shadow
  pcall(function()
   shadow = new("UIShadow", f, {Name = "DarkGlow", Color = Color3.new(0, 0, 0), BlurRadius = UDim.new(0, 22), Offset = UDim2.fromOffset(0, 8), Transparency = 1, ZIndex = -1})
  end)
  return f, rim, shadow
 end
 R.midFrame, R.midRim, R.midShadow = shell(sg, "RowCenter", 0)
 isl.rowMid = R.midFrame

 function R.bubble(key)
  local b = R.bubbles[key]
  if b then return b end
  local f, rim, shadow = shell(sg, "RowBubble", 2)
  if _G._nv_islandSkin then pcall(_G._nv_islandSkin, f) end
  local art = plain(new("ImageLabel", f, {
    Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.5),
    ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, ZIndex = 3,
  }))
  local artCorner = new("UICorner", art, {CornerRadius = UDim.new(1, 0)})
  local wash = plain(new("Frame", f, {Name = "Wash", BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 2}))
  new("UICorner", wash, {CornerRadius = UDim.new(1, 0)})
  local washGrad = new("UIGradient", wash, {Rotation = 45})
  local glyph = isl.icon(f, "note", 20, WHITE, 4)
  glyph.ImageTransparency = 1
  local rig
  if isl.blurRig and isl.blurs then
   rig = isl.blurRig(art, artCorner)
   rig.leftOnly = true
   isl.blurs[#isl.blurs + 1] = rig
  end
  b = {f = f, rim = rim, shadow = shadow, art = art, glyph = glyph, wash = wash, washGrad = washGrad, level = 0,
   x = {x = 0, v = 0, g = 0}, a = 0, s = {x = 0.4, v = 0, g = 1}, rig = rig, soft = 0}
  f.Activated:Connect(function() R.tap(key) end)
  f.InputChanged:Connect(function(input)
   if input.UserInputType == Enum.UserInputType.MouseWheel and _G._nv_islandBar then _G._nv_islandBar.swipe(input.Position.Z) end
  end)
  R.bubbles[key] = b
  return b
 end
 function R.accent()
  return isl.themeFg()
 end
 function R.card(kind)
  for _, c in Cards.all() do
   if c.kind == kind and c.alive and c.view and LIVE[kind] then return c end
  end
  return nil
 end
 function R.info(key)
  if key == "music" then
   local a = _G._nv_mp3Api
   local s = type(a) == "table" and a.sound and a.sound() or nil
   local pos, len = 0, 0
   pcall(function() pos, len = s.TimePosition or 0, s.TimeLength or 0 end)
   return {image = Q.asset, icon = "note", level = len > 0 and pos / len or 0}
  elseif key == "anim" then
   return {icon = an.pair and not an.live and "people" or "walk", level = (an.len or 0) > 0 and (an.pos or 0) / an.len or 0}
  end
  local c = R.card(key)
  if not c then return {} end
  local v = c.view
  if type(c.opts.rowInfo) == "function" then
   local ok, info = pcall(c.opts.rowInfo)
   if ok and type(info) == "table" then return info end
  end
  return {thumb = v.thumb, icon = v.icon or (key == "voice" and "mic") or (key == "target" and "target") or "toggle", level = type(v.meter) == "table" and v.meter.k or nil, tint = v.tint}
 end
 function R.collect()
  local list = {}
  local music = Q.active()
  for _, key in ORDER do
   if key == "music" then
    if music then list[#list + 1] = key end
   elseif key == "anim" then
    if an.live or an.pair then list[#list + 1] = key end
   elseif R.card(key) then
    list[#list + 1] = key
   end
  end
  return list
 end
 function R.midShift(n)
  return n % 2 == 0 and -(D + GAP) / 2 or 0
 end
 function R.slots(list)
  local out, n = {}, #list
  local step = D + GAP
  local shift = R.midShift(n)
  out[list[1]] = shift + R.artSign * (MID_W - D) / 2
  for i = 2, n do
   local nth = i - 2
   local ring = math.floor(nth / 2)
   local side = nth % 2 == 0 and 1 or -1
   out[list[i]] = shift + side * (MID_W / 2 + GAP + D / 2 + ring * step)
  end
  return out
 end
 function R.tap(key)
  if not isl.rowOn then return end
  if _G._nv_haptic then _G._nv_haptic("tap") end
  if key == "music" or key == "anim" then
   isl.pin = key
   isl.expand()
   return
  end
  local c = R.card(key)
  if not c then return end
  local now = os.clock()
  c.focusUntil = (c.focusUntil or 0) > now and 0 or now + 6
 end
 R.midFrame.Activated:Connect(function()
  local first = R.active[1]
  if first then R.tap(first) end
 end)
 R.midFrame.InputChanged:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseWheel and _G._nv_islandBar then _G._nv_islandBar.swipe(input.Position.Z) end
 end)
 function Cards.rowHides(c)
  local multi = R.multi
  if isl.dock == "left" and LIVE[c.kind] and not multi then multi = #R.collect() >= 2 end
  if not (multi and LIVE[c.kind]) then return false end
  if isl.state == "expanded" then return true end
  local now = os.clock()
  if (c.focusUntil or 0) > now then
   if Cards.pointerOver(8) and Cards.current() == c then c.focusUntil = now + 2 end
   return false
  end
  return true
 end
 function isl.rowOver()
  local m = game:GetService("UserInputService"):GetMouseLocation() + sg.AbsolutePosition
  local function within(f)
   if not f.Visible then return false end
   local p, s = f.AbsolutePosition, f.AbsoluteSize
   return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
  end
  if within(R.midFrame) then return true end
  for _, b in R.bubbles do
   if within(b.f) then return true end
  end
  return false
 end
 function R.paintCycle(b, info, a, tint, gs, dt)
  local names, seen = {}, {}
  for _, name in info.cycle do
   if not seen[name] then
    seen[name] = true
    names[#names + 1] = name
   end
  end
  local cy = b.cy
  if not cy then
   cy = {i = 1, t = 0, items = {}}
   b.cy = cy
  end
  local n = #names
  if cy.i > math.max(n, 1) then cy.i, cy.t = 1, 0 end
  if n > 1 then
   cy.t += dt
   if cy.t >= R.DWELL then
    cy.t = 0
    cy.i = cy.i % n + 1
   end
  else
   cy.i, cy.t = 1, 0
  end
  local cur = names[cy.i]
  if cur and not cy.items[cur] then
   local img = isl.icon(b.f, cur, gs, WHITE, 4)
   img.ImageTransparency = 1
   cy.items[cur] = {img = img, y = 9, a = 0}
  end
  for name, item in cy.items do
   local on = name == cur
   item.y = ease(item.y, on and 0 or -9, 12, dt)
   item.a = ease(item.a, on and 1 or 0, on and 12 or 16, dt)
   if not on and item.a < 0.01 then
    item.img:Destroy()
    cy.items[name] = nil
   else
    item.img.Size = UDim2.fromOffset(gs, gs)
    item.img.Position = UDim2.new(0.5, 0, 0.5, math.floor(item.y + 0.5))
    item.img.ImageColor3 = tint
    item.img.ImageTransparency = 1 - a * item.a
   end
  end
 end
 function R.paintWash(b, level, tint, a, dt)
  local show = level ~= nil
  if b.wash.Visible ~= show then b.wash.Visible = show end
  if not show then return end
  b.level = ease(b.level, unit(tonumber(level) or 0), 6, dt)
  local step = math.floor(b.level * 30 + 0.5)
  if step ~= b.washStep then
   b.washStep = step
   local edge = 0.22 + 0.68 * step / 30
   b.washGrad.Transparency = NumberSequence.new({NK(0, 0.72), NK(edge, 1), NK(1, 1)})
  end
  b.wash.BackgroundColor3 = tint
  b.wash.BackgroundTransparency = 1 - a
 end
 function R.paintBubble(b, info, a, centered, dt)
  local f = b.f
  local blob = b.blob == true
  local z = centered and 4 or (blob and 7 or (isl.dock == "left" and -1 or 2))
  if f.ZIndex ~= z then f.ZIndex = z end
  local ca = blob and 0 or a
  local size = math.max(1, math.floor(D * b.s.x / 2 + 0.5) * 2)
  local across, along = size, size
  if isl.dock == "left" then
   local warp = math.clamp(math.abs(b.x.v) / 1100, 0, 0.4)
   across, along = math.max(1, math.floor(size * (1 - 0.35 * warp) + 0.5)), math.max(1, math.floor(size * (1 + warp) + 0.5))
  end
  f.Size = UDim2.fromOffset(isl.flip(along, across))
  R.anchor(f)
  f.Position = isl.at(math.floor(R.cx + b.x.x + 0.5), Y + math.floor((D - across) / 2 + 0.5))
  f.BackgroundTransparency = centered and 1 or 1 - math.min(a * 2.5, 1)
  local split = (centered or blob) and 0 or unit(1 + (math.abs(b.x.x - R.off.x) - R.mid.x / 2 - D / 2) / (D / 2))
  b.rim.Enabled = split > 0
  b.rim.Transparency = 1 - a * split
  if b.shadow then b.shadow.Transparency = 1 - 0.45 * a * split end
  local inner = math.max(1, size - 7)
  local thumb = info.image
  if info.thumb and _G._nv_thumbFor then thumb = _G._nv_thumbFor(info.thumb, "AvatarHeadShot", 150) end
  local showArt = type(thumb) == "string" and thumb ~= ""
  if showArt and b.art.Image ~= thumb then b.art.Image = thumb end
  if isl.dock == "left" then
   b.art.Size = UDim2.fromOffset(isl.flip(math.max(1, along - 7), math.max(1, across - 7)))
  else
   b.art.Size = UDim2.fromOffset(inner, inner)
  end
  b.art.ImageTransparency = showArt and 1 - ca or 1
  local name = (not showArt and not info.cycle) and info.icon or nil
  if name ~= b.iconName then
   b.iconName = name
   if name and _G._nv_lazyFluent then _G._nv_lazyFluent(b.glyph, name) end
  end
  local tint = info.tint or R.accent()
  b.glyph.ImageColor3 = tint
  b.glyph.ImageTransparency = name and 1 - ca or 1
  local gs = math.floor(size * 0.46 + 0.5)
  b.glyph.Size = UDim2.fromOffset(gs, gs)
  if info.cycle then R.paintCycle(b, info, ca, tint, gs, dt) end
  R.paintWash(b, not centered and info.level or nil, tint, ca, dt)
 end
 function R.neck(b, live)
  local nk = b.neck
  local show = false
  if live then
   local midC = R.cx + R.off.x
   local half = R.mid.x / 2
   local bc = R.cx + b.x.x
   local bh = b.f.Size.Y.Offset / 2
   local dir = bc >= midC and 1 or -1
   local edge = midC + dir * half
   local gap = (bc - dir * bh - edge) * dir
   local k = unit((6 - gap) / 6)
   if k > 0.02 and (b.blob or math.abs(b.x.v) > 30) then
    if not nk then
     nk = plain(new("Frame", sg, {Name = "RowNeck", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Visible = false}))
     if _G._nv_islandSkin then pcall(_G._nv_islandSkin, nk) end
     b.neck = nk
    end
    show = true
    local nw = math.max(2, math.floor(D * 0.62 * math.min(k, 1) * math.clamp(b.s.x, 0.5, 1) / 2 + 0.5) * 2)
    local a1, a2 = edge - dir * 6, bc
    local top = math.floor(math.min(a1, a2) + 0.5)
    local len = math.max(1, math.floor(math.abs(a2 - a1) + 0.5))
    nk.ZIndex = b.blob and 7 or -1
    nk.Size = UDim2.fromOffset(nw, len)
    nk.Position = UDim2.fromOffset(Y + math.floor((D - nw) / 2 + 0.5), top)
    nk.BackgroundTransparency = 1 - math.min(b.a * 2.5, 1)
   end
  end
  if nk and nk.Visible ~= show then nk.Visible = show end
 end
 function R.waveBuild()
  for i = 1, 6 do
   local bar = plain(new("Frame", R.midFrame, {
     Name = "Bar", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0,
     Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(2, 3), ZIndex = 5,
   }))
   new("UICorner", bar, {CornerRadius = UDim.new(1, 0)})
   R.wave[i] = {f = bar, x = 0, h = 3}
  end
 end
 function R.waveGoal(i)
  if isl.dock == "left" then return -R.artSign * (MID_W - D) / 2 end
  return -R.artSign * (D / 2) + (i - 3.5) * 4
 end
 function R.waveStep(dt, on, list)
  local anim = list[1] == "anim"
  local show = on and (list[1] == "music" or anim)
  R.waveA = ease(R.waveA, show and 1 or 0, show and 14 or 22, dt)
  local rel = (an.len or 0) > 0 and unit((an.pos or 0) / an.len) or 0
  if anim then
   R.waveAcc = (R.waveAcc or 0) + dt
   if R.waveAcc >= 0.16 then
    R.waveAcc = 0
    for _, bar in R.wave do bar.goal = an.paused and 0.1 or 0.2 + 0.8 * math.random() end
   end
  end
  if R.waveA < 0.01 and not show then R.waveA = 0 end
  local tint = R.accent()
  local src = isl.bars
  for i, bar in R.wave do
   local goal = R.waveGoal(i)
   if R.waveA <= 0 or R.snapFlip then bar.x = goal else bar.x = ease(bar.x, goal, 16, dt) end
   local level = src[i] and src[i].cur or 0
   local lit = 1
   if anim then
    bar.level = ease(bar.level or 0, bar.goal or 0.1, 14, dt)
    level = bar.level
    lit = (i - 0.5) / #R.wave <= rel and 1 or 0.4
   end
   local h = math.floor(3 + 15 * level + 0.5)
   local vert = isl.dock == "left"
   if bar.h ~= h then
    bar.h = h
    bar.f.Size = UDim2.fromOffset(2, h)
   end
   local bx = math.floor(bar.x + 0.5)
   bar.f.Position = vert and UDim2.new(0.5, math.floor((i - 3.5) * 4 + 0.5), 0.5, bx) or UDim2.new(0.5, bx, 0.5, 0)
   bar.f.BackgroundColor3 = tint
   bar.f.BackgroundTransparency = 1 - R.waveA * lit
  end
 end
 R.waveBuild()
 function isl.onExpand()
  if not (isl.rowOn and isl.on) then return end
  local mw, mh = isl.flip(R.mid.x, MID_H)
  isl.w.x, isl.w.v = mw, 0
  isl.h.x, isl.h.v = mh, 0
  R.k, R.wasK = 0, true
  isl.dx = math.floor(R.off.x + 0.5)
  isl.waveHide, isl.noWave = 1, true
  for key, b in R.bubbles do
   if key == R.center then
    isl.coverDx = b.x.x - R.off.x + (MID_W / 2 - 20)
    b.a, b.shown, b.f.Visible = 0, false, false
   else
    b.a = math.min(b.a, 0.35)
   end
  end
 end
 function R.step(dt)
  local list = R.collect()
  local bar = _G._nv_islandBar
  local barOpen = bar and bar.want
  local barCovers = bar and bar.covers and bar.covers()
  if R.wasCover and not barCovers and isl.dock == "left" then R.waveA = math.max(R.waveA, 0.85) end
  R.wasCover = barCovers and true or false
  local expanded = isl.state == "expanded"
  local hasMain = isl.on
  local left = isl.dock == "left"
  local thick = left and isl.root.Size.X.Offset or isl.root.Size.Y.Offset
  local settled = not hasMain or (thick <= isl.HC + 2 and isl.ex.a < 0.05)
  local span = isl.span()
  local mid = isl.mid()
  if left ~= R.wasLeft then
   R.wasLeft = left
   R.cx = mid
   R.artSign = left and -1 or 1
   R.snapFlip = true
  end
  local on = #list >= 2 and not expanded and (isl.rowOn or settled)
  R.multi = #list >= 2
  if not expanded then isl.noWave = false end
  if isl.coverDx and isl.coverDx ~= 0 then
   isl.coverDx = ease(isl.coverDx, 0, 13, dt)
   if math.abs(isl.coverDx) < 0.5 then isl.coverDx = 0 end
  end
  local mainW = hasMain and long(isl.root) or 120
  local mainC = hasMain and along(isl.root) + mainW / 2 - (isl.dx or 0) - mid or 0
  local glide = left and hasMain and not expanded and #list >= 2
  if on and not isl.rowOn and R.k <= 0 then
   R.mid.x, R.mid.v = mainW, 0
   if not glide then R.off.x, R.off.v = mainC, 0 end
   R.cx = mid
  end
  isl.rowOn = on
  if on then
   R.k = ease(R.k, 1, 28, dt)
  elseif not hasMain or expanded or (math.abs(R.mid.x - mainW) < 4 and math.abs(R.off.x - mainC) < 1) then
   R.k = ease(R.k, 0, 22, dt)
   if R.k < 0.01 then R.k = 0 end
  end
  local barHides = bar and bar.hidesHost and bar.hidesHost()
  if barOpen then
   for _, c in Cards.all() do
    if LIVE[c.kind] then c.focusUntil = 0 end
   end
  end
  R.active = on and list or {}
  if hasMain then
   local main = R.k <= 0.99 and not barHides
   if isl.root.Visible ~= main then isl.root.Visible = main end
   if R.k > 0 or R.wasK then Cards.dimMain(1 - R.k) end
  end
  R.wasK = R.k > 0
  R.cx = ease(R.cx, mid, 16, dt)
  local ready = not hasMain or R.k > 0.97
  local show = R.k > 0.005 and not barHides
  if R.midFrame.Visible ~= show then R.midFrame.Visible = show end
  if on and not ready then
   R.mid.x, R.mid.v = mainW, 0
   if not glide then R.off.x, R.off.v = mainC, 0 end
  end
  R.off.g = (glide or (on and ready)) and R.midShift(#list) or mainC
  spring(R.off, dt, 18, 0.8)
  isl.dx = (on and not left) and 0 or math.floor(R.off.x - mainC + 0.5)
  if R.k > 0.005 then
   R.mid.g = (on and ready) and MID_W or mainW
   spring(R.mid, dt, 18, 0.8)
   local w = math.max(40, math.floor(R.mid.x / 2 + 0.5) * 2)
   R.midFrame.Size = UDim2.fromOffset(isl.flip(w, MID_H))
   R.anchor(R.midFrame)
   R.midFrame.Position = isl.at(math.floor(R.cx + R.off.x + 0.5), Y)
   local merging = isl.dock == "left" and not on and hasMain and not expanded and R.k > 0.3
   R.waveStep(dt, (on or merging) and R.k > 0.6 and not barCovers, list)
   local alpha = math.max(R.k, (hasMain and not expanded) and (isl.a or 0) or 0)
   R.midFrame.BackgroundTransparency = 1 - alpha
   R.midRim.Transparency = 1 - alpha
   if R.midShadow then R.midShadow.Transparency = 1 - 0.5 * alpha end
  end
  local parked = (on and (not hasMain or R.k > 0.6)) and R.slots(list) or {}
  if glide and on and not parked[list[1]] then parked = {[list[1]] = R.slots(list)[list[1]]} end
  local slots = barCovers and {} or parked
  if on then R.center = list[1] end
  local center = R.center
  for _, key in ORDER do
   local goal = slots[key]
   local b = R.bubbles[key]
   if goal or b then
    b = R.bubble(key)
    local want = goal ~= nil
    local hold = barCovers and parked[key]
    local pull = left and hold and b.shown and true or false
    if left and hold then hold = nil end
    if pull then b.pulled = true end
    if want and not b.shown then
     b.shown = true
     if left and b.pulled then
      b.pulled = false
      if key == center then
       b.x.x, b.x.v, b.s.x, b.s.v, b.a = goal, 0, 1, 0, 1
      else
       b.x.x, b.x.v, b.s.x, b.s.v, b.a = R.off.x, 0, 0.6, 0, 1
      end
     elseif b.held then
      b.x.x, b.x.v, b.s.x, b.s.v, b.a = goal, 0, 1, 0, (left and key == center) and 0.85 or 0
     elseif glide and key == center then
      b.x.x, b.x.v, b.s.x, b.s.v, b.a, b.soft = R.off.x + R.artSign * (R.mid.x - D) / 2, 0, 0.85, 0, 0.35, 1
     else
      b.x.x, b.x.v, b.s.x, b.s.v, b.a = key == center and goal or 0, 0, 0.5, 0, 0
     end
    end
    b.held = hold and true or false
    if hold then
     b.x.x, b.x.v, b.s.x, b.s.v = hold, 0, 1, 0
    end
    b.x.g = goal or hold or 0
    if pull then b.x.g = R.off.x end
    local ride = glide and want and key == center and not pull
    local merge = not want and not hold and not barCovers and left and key == center and hasMain and not expanded
    if ride then b.x.g = R.off.x + R.artSign * (R.mid.x - D) / 2 end
    if merge then b.x.g = R.off.x + R.artSign * (MID_W - D) / 2 end
    if R.snapFlip and b.x.g ~= 0 then b.x.x, b.x.v = b.x.g, 0 end
    b.s.g = (want or hold) and 1 or 0.5
    if pull then b.s.g = 0.55 end
    if merge then b.s.g = 1 end
    spring(b.x, dt, want and 17 or (pull and 30 or 24), want and 0.72 or 1)
    spring(b.s, dt, 20, want and 0.7 or 1)
    if ride or merge then b.x.x, b.x.v = b.x.g, 0 end
    if merge and not b.merged and b.f.Visible then b.soft = 1 end
    b.merged = merge
    b.a = ease(b.a, want and 1 or 0, want and 16 or 24, dt)
    if pull then b.a = unit((math.abs(b.x.x - R.off.x) - 16) / 16) end
    if merge then b.a = math.max(b.a, math.min(1, R.k * 1.2)) end
    local vis = b.a > 0.01
    if b.f.Visible ~= vis then b.f.Visible = vis end
    if not want and not vis then b.shown = false end
    b.blob = pull and key ~= center
    if vis then R.paintBubble(b, R.info(key), unit(b.a) * (on and math.max(R.k, 0) or 1), key == center, dt) end
    if b.rig then
     b.soft = b.soft > 0.01 and ease(b.soft, 0, 6, dt) or 0
     b.rig.hold = vis and b.soft or 0
    end
    R.neck(b, key ~= center and left and vis)
   end
  end
  R.snapFlip = false
 end
 Cards.onStep(function(dt) R.step(dt) end)
 Cards.onStop(function()
  isl.rowOn, isl.rowOver, isl.rowMid, isl.onExpand = false, nil, nil, nil
  Cards.rowHides = nil
 end)
end
