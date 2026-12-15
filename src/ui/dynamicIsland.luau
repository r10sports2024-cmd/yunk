return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
local tween = env.tween
 local gui = _G._nv_stageGui
 if not gui then return end
 local dock = gui:FindFirstChild("Wrap") or _nvL.wrap
 if not dock then return end
 local kit = _G._nv_kit
 local SUBTLE = (kit and kit.SUBTLE) or Color3.fromRGB(150, 150, 156)
 local WHITE = Color3.fromRGB(242, 242, 244)
 local uis = game:GetService("UserInputService")
 local Q = {menuA = 0, want = 0, acc = 1, idx = 0, name = nil, asset = nil, playing = false, lastPlay = 0, art = {}, dims = {}, t = 0}
 local beat = {fast = 0, slow = 0, peak = 80, level = 0, value = 0}
 local conns = {}

 Q.beatFn = function() return beat.value end
 Q.coverFn = function() return Q.asset end
 _G._nv_beat, _G._nv_coverAsset = Q.beatFn, Q.coverFn

 local function api()
  local a = _G._nv_mp3Api
  return type(a) == "table" and a or nil
 end
 local function ease(cur, goal, rate, dt)
  return cur + (goal - cur) * (1 - math.exp(-rate * dt))
 end
 local function splitName(name)
  name = tostring(name or ""):gsub("%.%w+$", "")
  local artist, song = name:match("^%s*(.-)%s+%-%s+(.+)%s*$")
  if artist and artist ~= "" and song ~= "" then return song, artist end
  return name, ""
 end
 local function fmt(s)
  s = math.max(0, math.floor(tonumber(s) or 0))
  return string.format("%d:%02d", s // 60, s % 60)
 end

 local px = {}
 function px.u16(s, i) local a, b = s:byte(i, i + 1); return (a or 0) * 256 + (b or 0) end
 function px.parse(data)
  if type(data) ~= "string" or #data < 24 then return nil end
  if data:sub(1, 8) == "\137PNG\r\n\26\n" then
   return px.u16(data, 17) * 65536 + px.u16(data, 19), px.u16(data, 21) * 65536 + px.u16(data, 23)
  end
  if data:sub(1, 4) == "GIF8" then
   local a, b, c, d = data:byte(7, 10)
   return a + b * 256, c + d * 256
  end
  if data:byte(1) ~= 0xFF or data:byte(2) ~= 0xD8 then return nil end
  local i, n = 3, #data
  while i + 8 <= n do
   if data:byte(i) ~= 0xFF then i += 1; continue end
   local m = data:byte(i + 1)
   if m == 0xFF then i += 1; continue end
   if m == 0x01 or m == 0xD8 or (m >= 0xD0 and m <= 0xD7) then i += 2; continue end
   if m == 0xD9 or m == 0xDA then return nil end
   if m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
    return px.u16(data, i + 7), px.u16(data, i + 5)
   end
   i += 2 + px.u16(data, i + 2)
  end
  return nil
 end
 function px.dims(asset, name)
  local hit = Q.dims[asset]
  if hit then return hit end
  local tries = {asset:match("(Yunk/.+)$"), asset:match("^rbxasset://textures/[^/]+/(.+)$"), (asset:gsub("^rbxasset://", ""))}
  if type(name) == "string" then
   tries[#tries + 1] = "Yunk/songs/" .. name .. ".art.jpg"
   tries[#tries + 1] = "Yunk/songs/" .. name .. ".art.png"
   tries[#tries + 1] = "Yunk/songs/" .. name .. ".png"
   tries[#tries + 1] = "Yunk/songs/" .. name .. ".jpg"
  end
  local w, h
  if type(readfile) == "function" then
   for _, p in tries do
    if type(p) == "string" and p ~= "" then
     local ok, data = pcall(readfile, p)
     if ok and type(data) == "string" and #data > 24 then
      local okP, a, b = pcall(px.parse, data)
      if okP and a and b and a > 2 and b > 2 then w, h = a, b; break end
     end
    end
   end
  end
  w, h = w or 64, h or 64
  local k = math.min(1, 1024 / math.max(w, h))
  hit = Vector2.new(math.max(4, math.floor(w * k)), math.max(4, math.floor(h * k)))
  Q.dims[asset] = hit
  return hit
 end

 function Q.poll()
  local a = api()
  local idx = (a and a.index()) or tonumber(_G._nv_mp3NowIndex) or 0
  local name = nil
  if idx > 0 then
   local list = a and a.tracks() or nil
   name = (list and list[idx] and list[idx].name) or _G._nv_mp3NowName
  end
  Q.idx, Q.name = idx, name
  if name then Q.nameAt, Q.lastName = os.clock(), name end
  Q.playing = name ~= nil and _G._nv_mp3IsPlaying == true
  if Q.playing then Q.lastPlay = os.clock() end
  local asset = nil
  if name then
   local c = Q.art[name]
   local wait = (a and ((a.spotify and a.spotify()) or (a.apple and a.apple()))) and 0.5 or 4
   if c and (c.asset or os.clock() - c.at < wait) then
    asset = c.asset
   else
    local ok, out = false, nil
    if type(_G._nv_musicTrackArt) == "function" then ok, out = pcall(_G._nv_musicTrackArt, idx) end
    asset = (ok and type(out) == "string" and out ~= "") and out or nil
    Q.art[name] = {asset = asset, at = os.clock()}
   end
  end
  Q.asset = asset
  Q.sound = a and a.sound() or nil
 end

 local function loudnessOf(s)
  return s.PlaybackLoudness
 end
 local function synthBeat(s, dt)
  local name = tostring(Q.name or "")
  if beat.synthFor ~= name then
   local h = 0
   for i = 1, #name do h = (h * 31 + string.byte(name, i)) % 1000003 end
   beat.synthFor, beat.bpm, beat.seed = name, 92 + h % 40, (h % 997) / 13
  end
  local ok, pos = pcall(function() return s.TimePosition end)
  local ph = (ok and tonumber(pos) or 0) * beat.bpm / 60
  local kick = math.exp(-(ph % 1) * 7)
  local off = math.exp(-((ph + 0.5) % 1) * 9) * 0.45
  local drift = (math.noise(ph * 0.37, beat.seed) + 1) / 2
  beat.lyricKick = math.max(0, (beat.lyricKick or 0) - dt * 2.5)
  return 160 + 250 * kick + 90 * off + 140 * drift + 220 * beat.lyricKick
 end
 function beat.step(dt)
  local s = Q.sound
  local raw = 0
  if Q.playing and typeof(s) == "Instance" then
   local ok, v = pcall(loudnessOf, s)
   raw = ok and tonumber(v) or 0
  elseif Q.playing and type(s) == "table" then
   raw = synthBeat(s, dt)
  end
  beat.fast = ease(beat.fast, raw, raw > beat.fast and 32 or 5, dt)
  beat.slow = ease(beat.slow, raw, 0.7, dt)
  if beat.fast > beat.peak then beat.peak = beat.fast
  else beat.peak = math.max(60, beat.peak * math.exp(-dt / 5)) end
  local floorV = beat.slow * 0.8
  local b = math.clamp((beat.fast - floorV) / math.max(beat.peak - floorV, 40), 0, 1)
  beat.level = math.clamp(beat.fast / beat.peak, 0, 1)
  beat.value = ease(beat.value, b, 22, dt)
 end

 local wash = {visible = false}
 function wash.setCover()
 end
 function wash.step()
 end

 function Q.active()
  local named = Q.name ~= nil or os.clock() - (Q.nameAt or 0) < 4
  return named and (Q.playing or os.clock() - Q.lastPlay < 10)
 end
 local acc = {key = nil, token = 0, target = nil, disp = WHITE, k = 0, settled = true, tinted = false}
 acc.palette = {
  Color3.fromRGB(64, 186, 255), Color3.fromRGB(168, 120, 255), Color3.fromRGB(56, 224, 186),
  Color3.fromRGB(255, 150, 50), Color3.fromRGB(255, 96, 96), Color3.fromRGB(245, 197, 66),
 }
 function acc.hashed(name)
  local h = 7
  for i = 1, #name do h = (h * 31 + name:byte(i)) % 1000003 end
  return acc.palette[h % 6 + 1]
 end
 function acc.vivid(c)
  local h, s, v = c:ToHSV()
  return Color3.fromHSV(h, s, math.max(v, 0.72))
 end
 acc.shade = gui:FindFirstChild("Shade")
 acc.shadeBase = acc.shade and acc.shade.BackgroundColor3 or Color3.new(0, 0, 0)
 function acc.apply(c)
  c = acc.vivid(c)
  if acc.target and (acc.target.R - c.R) ^ 2 + (acc.target.G - c.G) ^ 2 + (acc.target.B - c.B) ^ 2 < 0.0004 then return end
  acc.target, acc.settled, acc.tinted = c, false, true
  if _G._nv_setTint then pcall(_G._nv_setTint, c) end
 end
 function acc.clear()
  acc.key = nil; acc.token += 1
  if acc.target == nil and not acc.tinted then return end
  acc.target, acc.settled, acc.tinted = nil, false, false
  if _G._nv_setTint then pcall(_G._nv_setTint, nil) end
 end
 function acc.check()
  if not Q.active() then
   if acc.key then acc.clear() end
   return
  end
  if not Q.playing and os.clock() - Q.lastPlay > 0.6 then
   if acc.key then acc.clear() end
   return
  end
  if not Q.name then return end
  local key = tostring(Q.asset or "") .. "|" .. Q.name
  if key == acc.key and not (acc.retryAt and os.clock() >= acc.retryAt) then return end
  acc.tries = key == acc.key and (acc.tries or 0) + 1 or 0
  acc.key, acc.retryAt = key, nil; acc.token += 1
  local tok, fallback = acc.token, acc.hashed(tostring(Q.name))
  local fn = _G._nv_coverColor
  if type(fn) ~= "function" or not Q.asset then acc.apply(fallback); return end
  local got = false
  local ok = pcall(fn, Q.asset, function(res)
   if tok ~= acc.token then return end
   got = true
   local c = type(res) == "table" and res.accent
   if typeof(c) ~= "Color3" and acc.tries < 2 then acc.retryAt = os.clock() + 2 end
   acc.apply(typeof(c) == "Color3" and c or fallback)
  end)
  if not ok then acc.apply(fallback); return end
  task.delay(2.5, function() if tok == acc.token and not got then acc.apply(fallback) end end)
 end
 function acc.step(dt)
  if acc.settled then return end
  local goal, kGoal = acc.target or WHITE, acc.target and 1 or 0
  acc.disp = acc.disp:Lerp(goal, 1 - math.exp(-4 * dt))
  acc.k = ease(acc.k, kGoal, 4, dt)
  local d = math.abs(acc.disp.R - goal.R) + math.abs(acc.disp.G - goal.G) + math.abs(acc.disp.B - goal.B)
  if d < 0.004 and math.abs(acc.k - kGoal) < 0.004 then acc.disp, acc.k, acc.settled = goal, kGoal, true end
 end
 Q.accentFn = function() return acc.target end
 _G._nv_accent = Q.accentFn

 local isl = {
  on = false, state = "hidden", a = 0, bars = {}, barAcc = 0, ex = {a = 0, goal = 0, at = 0},
  w = {x = 120, v = 0, g = 120}, h = {x = 36, v = 0, g = 36},
  size = {hidden = {120, 36}, compact = {212, 40}, expanded = {476, 204}},
  geo = "", text = nil, playIcon = nil, drag = false, dragRel = 0, keepUntil = 0,
  HC = 40, HE = 204, W = 476, SW = 276, AW = 288, P = 14, mode = "music",
  page = "lyrics", glass = {}, born = os.clock(), p = 0, SX = 378, SWW = 360, artistShown = true, lk = 0,
  dock = "top", EDGE = 10, LCW = 272, HL = 212, SHL = 162, DY = 4, CL = 88,
 }
 function isl.span()
  local sg = isl.sg
  if not sg then return 0 end
  return isl.dock == "left" and sg.AbsoluteSize.Y or sg.AbsoluteSize.X
 end
 function isl.flip(along, across)
  if isl.dock == "left" then return across, along end
  return along, across
 end
 function isl.at(along, across)
  return UDim2.fromOffset(isl.flip(along, across))
 end
 function isl.leftW()
  return isl.LCW + 68
 end
 function isl.inset()
  if isl.dock ~= "left" then return 0 end
  local ok, v = pcall(function() return game:GetService("GuiService"):GetGuiInset().Y end)
  return ok and tonumber(v) or 0
 end
 function isl.mid()
  local sg = isl.sg
  if not sg then return 0 end
  if isl.dock == "left" then
   local top = isl.inset()
   return top + (sg.AbsoluteSize.Y - top) / 2
  end
  return sg.AbsoluteSize.X / 2
 end
 local an = {k = 0, live = false, ready = false, key = nil, name = "", pos = 0, len = 0, speed = 10, drag = false, dragRel = 0, sep = 0}
 local FX = {groups = {}, byFrame = {}, owner = {}}
 FX.PROPS = {
  TextLabel = {"TextTransparency", "BackgroundTransparency"},
  TextButton = {"TextTransparency", "BackgroundTransparency"},
  ImageLabel = {"ImageTransparency", "BackgroundTransparency"},
  ImageButton = {"ImageTransparency", "BackgroundTransparency"},
  Frame = {"BackgroundTransparency"},
  UIStroke = {"Transparency"},
  UIShadow = {"Transparency"},
 }
 function FX.group(frame, parent, a)
  local g = {
   frame = frame, parent = parent, a = a or 1, live = false,
   items = {}, base = {}, wrote = {},
  }
  FX.groups[#FX.groups + 1] = g
  FX.byFrame[frame] = g
  return g
 end
 function FX.set(g, a)
  if g then g.a = a end
 end
 function FX.claim(inst)
  if not FX.PROPS[inst.ClassName] or inst.Name == "NvGlyph" or inst:GetAttribute("NvFxSkip") then return end
  local p = inst
  while p do
   local g = FX.byFrame[p]
   if g then
    local old = FX.owner[inst]
    if old and old ~= g then old.items[inst], old.base[inst], old.wrote[inst] = nil, nil, nil end
    FX.owner[inst] = g
    g.items[inst] = true
    return
   end
   p = p.Parent
  end
 end
 function FX.step()
  for _, g in FX.groups do
   local eff, p = g.a, g.parent
   while p do eff *= p.a; p = p.parent end
   if eff >= 0.999 then
    if g.live then
     g.live = false
     for inst, w in g.wrote do
      local b = g.base[inst]
      if b and inst.Parent then
       for prop, v in w do
        if b[prop] ~= nil and math.abs(inst[prop] - v) < 1e-4 then inst[prop] = b[prop] end
       end
      end
     end
     table.clear(g.wrote)
     table.clear(g.base)
    end
   elseif g.frame.Visible then
    g.live = true
    for inst in g.items do
     if not inst.Parent then
      g.items[inst], g.base[inst], g.wrote[inst], FX.owner[inst] = nil, nil, nil, nil
     else
      local w, b = g.wrote[inst], g.base[inst]
      if not w then
       w, b = {}, {}
       g.wrote[inst], g.base[inst] = w, b
      end
      for _, prop in FX.PROPS[inst.ClassName] do
       local cur = inst[prop]
       local last = w[prop]
       if last == nil or math.abs(cur - last) > 1e-4 then b[prop] = cur end
       local v = 1 - (1 - b[prop]) * eff
       if math.abs(v - cur) > 1e-4 then inst[prop] = v end
       w[prop] = v
      end
     end
    end
   end
  end
 end
 function isl.blurRig(img, corner)
  local rig = {src = img, corner = corner, list = {}, k = 0}
  for _, o in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
   local g = createInstance("ImageLabel", {
     Parent = img,
     Name = "Blur",
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     ScaleType = Enum.ScaleType.Crop,
     Size = UDim2.fromScale(1, 1),
     Image = "",
     ImageTransparency = 1,
     Visible = false,
     ZIndex = img.ZIndex,
   })
   g:SetAttribute("NvNoTone", true)
   rig.list[#rig.list + 1] = {img = g, corner = createInstance("UICorner", { Parent = g, CornerRadius = corner.CornerRadius }), dx = o[1], dy = o[2]}
  end
  return rig
 end
 function isl.blurStep(dt)
  for _, rig in isl.blurs or {} do
   local src = rig.src
   local pos, size = src.AbsolutePosition, src.AbsoluteSize
   local speed = rig.pos and dt > 0 and ((pos - rig.pos).Magnitude + (size - rig.size).Magnitude) / dt or 0
   rig.pos, rig.size = pos, size
   local goal = (src.Visible and src.Image ~= "" and (not rig.leftOnly or isl.dock == "left")) and math.max(math.clamp((speed - 60) / 520, 0, 1), rig.hold or 0) or 0
   rig.k = ease(rig.k, goal, goal > rig.k and 30 or 9, dt)
   if rig.k < 0.01 then rig.k = 0 end
   local alpha = 0.3 * rig.k * (1 - src.ImageTransparency)
   for _, g in rig.list do
    local show = alpha > 0.005
    if show then
     if g.img.Image ~= src.Image then g.img.Image = src.Image end
     g.img.Position = UDim2.fromOffset(g.dx * 2 * rig.k, g.dy * 2 * rig.k)
     g.img.ImageTransparency = 1 - alpha
     if g.corner.CornerRadius ~= rig.corner.CornerRadius then g.corner.CornerRadius = rig.corner.CornerRadius end
    end
    if g.img.Visible ~= show then g.img.Visible = show end
   end
  end
 end
 function isl.build()
  local sg = createInstance("ScreenGui", {
    Name = "NV_Island",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 59,
  })
  if _G._nv_stealthParent then pcall(_G._nv_stealthParent, sg) end
  if not sg.Parent then
   pcall(function() sg.Parent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui") end)
  end
  if not sg.Parent then pcall(function() sg.Parent = game:GetService("CoreGui") end) end
  isl.sg = sg
  local root = createInstance("Frame", {
    Name = "Island",
    Position = UDim2.new(0.5, -60, 0, 10),
    Size = UDim2.fromOffset(120, 36),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 1,
    Parent = sg,
  })
  isl.root = root
  _G._nv_islandRoot = root
  isl.fxRoot = FX.group(root, nil, 0)
  isl.corner = createInstance("UICorner", { Parent = root, CornerRadius = UDim.new(0, 18) })
  root.BackgroundColor3 = Color3.new(0, 0, 0)
  root.BackgroundTransparency = 0
  isl.glassGrad = createInstance("UIGradient", { Parent = root, Rotation = 90, Transparency = NumberSequence.new(0) })
  isl.glassK = 0
  if _G._nv_micro then
   _G._nv_micro.glass(root, {
     from = 0.55,
     inset = 2,
     radius = function() return isl.corner.CornerRadius.Offset end,
     enabled = function() return _G._nv_glassBlur ~= false and isl.ex ~= nil and isl.ex.a > 0.9 end,
   })
  end
  pcall(function()
   createInstance("UIShadow", {
     Name = "DarkGlow",
     Color = Color3.new(0, 0, 0),
     BlurRadius = UDim.new(0, 38),
     Offset = UDim2.fromOffset(0, 16),
     Transparency = 1,
     ZIndex = -2,
     Parent = root,
   })
   createInstance("UIShadow", {
     Name = "Contact",
     Color = Color3.new(0, 0, 0),
     BlurRadius = UDim.new(0, 9),
     Offset = UDim2.fromOffset(0, 3),
     Transparency = 1,
     ZIndex = -1,
     Parent = root,
   })
  end)
  isl.shadow = root:FindFirstChild("DarkGlow")
  isl.contact = root:FindFirstChild("Contact")
  for _, sh in {isl.shadow, isl.contact} do sh:SetAttribute("NvFxSkip", true) end
  local outline = createInstance("Frame", {
    Parent = root,
    Name = "Outline",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 30,
  })
  isl.outlineCorner = createInstance("UICorner", { Parent = outline, CornerRadius = UDim.new(0, 18) })
  local edge = createInstance("UIStroke", {
    Parent = outline,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = WHITE,
    Thickness = 1,
  })
  pcall(function() edge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  createInstance("UIGradient", {
    Parent = edge,
    Rotation = 90,
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(0.5, 0.93), NumberSequenceKeypoint.new(1, 0.89)}),
  })
  local hit = createInstance("TextButton", {
    Parent = root,
    Name = "Hit",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 3,
  })
  isl.hit = hit
  local cover = createInstance("ImageLabel", {
    Parent = root,
    Name = "Cover",
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop,
    Image = "",
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.fromOffset(6, 6),
    ZIndex = 4,
  })
  local g = createInstance("UIGradient", { Parent = cover, Rotation = 90 }); isl.coverGrad = g
  g.Color = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35))
  isl.coverCorner = createInstance("UICorner", { Parent = cover, CornerRadius = UDim.new(0, 9) })
  isl.cover = cover
  local mark = createInstance("ImageLabel", {
    Parent = cover,
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.46, 0.46),
    ImageColor3 = SUBTLE,
    ZIndex = 5,
    ScaleType = Enum.ScaleType.Fit,
  })
  if _G._nv_lazyFluent then _G._nv_lazyFluent(mark, "note") end
  isl.mark = mark
  local wave = createInstance("Frame", {
    Parent = root,
    Name = "Wave",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0.5),
    Size = UDim2.fromOffset(24, 18),
    Position = UDim2.new(1, -14, 0, 20),
    ZIndex = 4,
  })
  for i = 1, 6 do
   local b = createInstance("Frame", {
     Parent = wave,
     AnchorPoint = Vector2.new(0.5, 0.5),
     Position = UDim2.fromOffset((i - 1) * 4 + 2, 9),
     Size = UDim2.fromOffset(2, 3),
     BackgroundColor3 = WHITE,
     BorderSizePixel = 0,
     ZIndex = 5,
   })
   b:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
   isl.bars[i] = {f = b, cur = 0, goal = 0, h = 3, w = 0.55 + 0.45 * ((i * 37) % 10) / 10}
  end
  isl.wave = wave
  local lineGroup = createInstance("Frame", {
    Parent = root,
    Name = "LyricLine",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(44, 0),
    Size = UDim2.new(1, -60, 0, isl.HC),
    Visible = false,
    ZIndex = 4,
  })
  isl.lineGroup = lineGroup
  isl.fxLine = FX.group(lineGroup, isl.fxRoot, 0)
  isl.BAND = NumberSequence.new({
   NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0),
   NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1),
  })
  local bubble = createInstance("Frame", {
    Parent = sg,
    Name = "CoverBubble",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(40, 40),
    Visible = false,
    ZIndex = 0,
  })
  createInstance("UICorner", { Parent = bubble, CornerRadius = UDim.new(1, 0) })
  bubble.BackgroundColor3 = Color3.new(0, 0, 0)
  bubble.BackgroundTransparency = 1
  isl.bubble = bubble
  isl.art = createInstance("ImageLabel", {
    Parent = sg,
    Name = "CoverArt",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop,
    Image = "",
    Visible = false,
    ZIndex = 3,
  })
  isl.artCorner = createInstance("UICorner", { Parent = isl.art, CornerRadius = UDim.new(0, 9) })
  isl.blurs = {isl.blurRig(cover, isl.coverCorner), isl.blurRig(isl.art, isl.artCorner)}
  isl.sep = 0
  local ln = {words = {}, n = 0, shown = 0, scroll = 0, bars = {}, rowW = 0, dy = 0, v = 0, go = 0}
  isl.ln = ln
  local bars = createInstance("Frame", {
    Parent = lineGroup,
    Name = "Bars",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 0, 0.5, 0),
    Size = UDim2.fromOffset(14, 16),
    ZIndex = 5,
  })
  for i = 1, 3 do
   local b = createInstance("Frame", {
     Parent = bars,
     AnchorPoint = Vector2.new(0.5, 0.5),
     Position = UDim2.new(0, (i - 1) * 4 + 3, 0.5, 0),
     Size = UDim2.fromOffset(2, 4),
     BackgroundColor3 = WHITE,
     BorderSizePixel = 0,
     ZIndex = 5,
   })
   b:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
   ln.bars[i] = {f = b, cur = 0, goal = 0, h = 4}
  end
  local div = createInstance("Frame", {
    Parent = lineGroup,
    Name = "Divider",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 21, 0.5, 0),
    Size = UDim2.fromOffset(1, 14),
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.8,
    BorderSizePixel = 0,
    ZIndex = 5,
  })
  div:SetAttribute("NvNoTone", true)
  ln.clip = createInstance("Frame", {
    Parent = lineGroup,
    Name = "Clip",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(30, 0),
    Size = UDim2.new(1, -30, 1, 0),
    ClipsDescendants = true,
    ZIndex = 5,
  })
  ln.row = createInstance("Frame", {
    Parent = ln.clip,
    Name = "Row",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.fromScale(0, 0.5),
    Size = UDim2.fromOffset(0, isl.HC),
    ZIndex = 5,
  })
 end
 isl.LYR_FONT, isl.LYR_SIZE, isl.LYR_PAD = Enum.Font.GothamBold, 13, 58
 function isl.layoutLine(text)
  local ln, ts, font, size = isl.ln, game:GetService("TextService"), isl.LYR_FONT, isl.LYR_SIZE
  local vw = isl.sg and isl.span() or 800
  local maxW = math.max(180, math.min(460, vw - 120))
  for _, w in ln.words do w.l.Visible = false end
  local space = ts:GetTextSize("a a", size, font, Vector2.new(200, 40)).X - ts:GetTextSize("aa", size, font, Vector2.new(200, 40)).X
  local x, n, chars = 0, 0, 0
  for word in text:gmatch("%S+") do
   n += 1
   local w = ln.words[n]
   if not w then
    w = {l = createInstance("TextLabel", {
      Parent = ln.row,
      BackgroundTransparency = 1,
      Font = font,
      TextSize = size,
      TextColor3 = WHITE,
      TextTransparency = 1,
      AnchorPoint = Vector2.new(0.5, 0.5),
      ZIndex = 5,
    })}
    w.s = createInstance("UIScale", { Parent = w.l, Scale = 1 })
    w.band = createInstance("UIGradient", { Parent = w.l, Rotation = 90, Transparency = isl.BAND })
    ln.words[n] = w
   end
   local ww = ts:GetTextSize(word, size, font, Vector2.new(2000, 40)).X
   w.x, w.w, w.c0 = x + ww / 2, ww, chars
   chars += #word
   w.c1 = chars
   w.l.Text, w.l.Visible = word, true
   w.l.Size = UDim2.fromOffset(ww + 4, isl.HC)
   w.l.Position = UDim2.new(0, w.x, 0.5, 0)
   w.s.Scale, w.at, w.sc = 1, nil, 1
   x += ww + space
  end
  ln.n, ln.chars, ln.shown, ln.scroll, ln.space = n, chars, os.clock(), 0, space
  ln.rowW = math.max(0, x - space)
  ln.row.Size = UDim2.fromOffset(ln.rowW, isl.HC)
  ln.row.Position = UDim2.new(0, 0, 0.5, 0)
  local want = math.clamp(math.ceil(ln.rowW) + isl.LYR_PAD + 10, 160, maxW)
  local have = isl.size.compact[1]
  if want > have or want < have - 48 or not isl.lineKey then isl.size.compact[1] = want end
 end
 function isl.lyricColor(dt)
  local goal = typeof(_G._nv_themeColor) == "Color3" and _G._nv_themeColor or Color3.fromRGB(110, 220, 170)
  local mono = 0
  local song = _G._nv_immersiveMusic ~= false and acc.target or nil
  if song then
   local h, s, v = song:ToHSV()
   if s < 0.18 then
    goal, mono = WHITE, 1
   else
    goal = Color3.fromHSV(h, math.clamp(s * 1.5, 0.5, 0.82), math.max(v, 0.92))
   end
  end
  local lt = isl.lyricTone
  if not lt then
   lt = {col = goal, mono = mono}
   isl.lyricTone = lt
  end
  if lt.at == Q.t then return lt.col, lt.mono end
  lt.at = Q.t
  local k = 1 - math.exp(-5 * (dt or 1 / 60))
  lt.col = lt.col:Lerp(goal, k)
  lt.mono += (mono - lt.mono) * k
  return lt.col, lt.mono
 end
 function isl.lineOut()
  local ln = isl.ln
  local o = ln.out
  if not o then
   local function label(parent)
    return createInstance("TextLabel", {
      Parent = parent,
      Name = "Out",
      BackgroundTransparency = 1,
      Font = isl.LYR_FONT,
      TextSize = isl.LYR_SIZE,
      TextColor3 = WHITE,
      TextTransparency = 1,
      TextXAlignment = Enum.TextXAlignment.Left,
      ZIndex = 5,
    })
   end
   o = {l = label(ln.clip), g = {}, bands = {}}
   o.l.AnchorPoint = Vector2.new(0, 0.5)
   o.bands[1] = createInstance("UIGradient", { Parent = o.l, Rotation = 90, Transparency = isl.BAND })
   for k = 1, 8 do
    o.g[k] = label(o.l)
    o.g[k].Size = UDim2.fromScale(1, 1)
    o.bands[k + 1] = createInstance("UIGradient", { Parent = o.g[k], Rotation = 90, Transparency = isl.BAND })
   end
   ln.out = o
  end
  local words = {}
  for i = 1, ln.n do words[i] = ln.words[i].l.Text end
  local text = table.concat(words, " ")
  o.l.Text = text
  for _, gl in o.g do gl.Text = text end
  o.l.Size = UDim2.fromOffset(ln.rowW + 8, isl.HC)
  o.x, o.t0 = -math.floor(ln.scroll + 0.5), os.clock()
  o.a0 = 1 - 0.35 * (isl.lyricTone and isl.lyricTone.mono or 0)
  o.l.Visible = true
 end
 function isl.lineOutStep(now)
  local o = isl.ln.out
  if not (o and o.l.Visible) then return end
  local k = math.clamp((now - o.t0) / 0.34, 0, 1)
  local e = 1 - (1 - k) ^ 3
  local A = o.a0 * (1 - e)
  local oy = math.floor(-isl.HC * 0.42 * e * 2 + 0.5) / 2
  o.l.Position = UDim2.new(0, o.x, 0.5, oy)
  local off = Vector2.new(0, -oy / isl.HC)
  for _, band in o.bands do band.Offset = off end
  o.l.TextTransparency = 1 - A * (1 - 0.92 * e)
  local r = 2.2 * e
  for i, gl in o.g do
   local ang = (i - 1) / #o.g * math.pi * 2
   gl.Position = UDim2.fromOffset(math.cos(ang) * r, math.sin(ang) * r)
   gl.TextTransparency = 1 - A * e * 0.14
  end
  if k >= 1 then o.l.Visible = false end
 end
 function isl.compactLine(text, key, t0, t1, pos, dt)
  local g = isl.lineGroup
  local ln, now = isl.ln, os.clock()
  if text == nil then
   if g.Visible then g.Visible = false; isl.lineKey = nil; isl.size.compact[1] = 212 end
   if ln.out then ln.out.l.Visible = false end
   ln.dy, ln.v = 0, 0
   return
  end
  local was = g.Visible
  local show = isl.ex.a < 0.5
  if g.Visible ~= show then g.Visible = show end
  FX.set(isl.fxLine, 1 - math.clamp(isl.ex.a * 2, 0, 1))
  if key ~= isl.lineKey then
   local glide = was and isl.lineKey ~= nil and ln.n > 0
   if glide then isl.lineOut() end
   isl.lineKey = key
   isl.layoutLine(text:match("%S") and text or "...")
   ln.dy, ln.v, ln.go = glide and isl.HC * 0.4 or 0, 0, now + (glide and 0.04 or 0)
  end
  dt = dt or 1 / 60
  isl.lineOutStep(now)
  if ln.dy ~= 0 and now >= ln.go then
   local w = 12
   local ex = math.exp(-w * dt)
   local tmp = (ln.v + w * ln.dy) * dt
   ln.dy = (ln.dy + tmp) * ex
   ln.v = (ln.v - w * tmp) * ex
   if math.abs(ln.dy) < 0.05 and math.abs(ln.v) < 0.05 then ln.dy, ln.v = 0, 0 end
  end
  local e = 1 - (1 - math.clamp((now - ln.shown) / 0.35, 0, 1)) ^ 3
  local col, mono = isl.lyricColor(dt)
  local dur = (t0 and t1 and t1 > t0) and math.min(t1 - t0, 0.5 + ln.chars * 0.07) or 0
  local head = dur > 0 and math.clamp((pos - t0) / dur, 0, 1) * ln.chars or -1
  local cur
  local cx = 0
  for i = 1, ln.n do
   local w = ln.words[i]
   local state = (head >= w.c1 and 1) or (head >= w.c0 and 0) or -1
   if dur == 0 then state = 1 end
   if state == 0 then
    cur = w
    w.at = w.at or now
   else
    w.at = nil
   end
   local half = w.w / 2
   cx += half
   w.cx = cx
   cx += half + ln.space
   if w.s.Scale ~= 1 then w.s.Scale = 1 end
   w.l.Position = UDim2.new(0, math.floor(w.cx + 0.5), 0.5, 0)
   w.l.TextColor3 = state == 0 and col or WHITE
   w.l.TextTransparency = 1 - e * (state == -1 and 0.5 - 0.05 * mono or state == 1 and dur > 0 and 1 - 0.35 * mono or 1)
  end
  ln.rowW = math.max(0, cx - ln.space)
  local clipW = ln.clip.AbsoluteSize.X / math.max(isl.root.AbsoluteSize.X / math.max(1, isl.root.Size.X.Offset), 0.01)
  local target = 0
  if ln.rowW > clipW and cur then
   target = math.clamp(cur.cx - clipW * 0.45, 0, ln.rowW - clipW)
  end
  ln.scroll += (target - ln.scroll) * (1 - math.exp(-8 * dt))
  local dy = math.floor(ln.dy * 2 + 0.5) / 2
  ln.row.Position = UDim2.new(0, -math.floor(ln.scroll + 0.5), 0.5, dy)
  if dy ~= ln.bandDy then
   ln.bandDy = dy
   local off = Vector2.new(0, -dy / isl.HC)
   for i = 1, ln.n do ln.words[i].band.Offset = off end
  end
  isl.barAcc2 = (isl.barAcc2 or 0) + dt
  if isl.barAcc2 >= 0.09 then
   isl.barAcc2 = 0
   for i, b in ln.bars do
    local r = 0.35 + 0.65 * math.random()
    local weight = i == 2 and 1 or (i == 1 and 0.7 or 0.85)
    b.goal = Q.playing and math.clamp(0.08 + beat.level * 0.35 * r + beat.value * 0.5 * weight * r, 0, 1) or 0
   end
  end
  for _, b in ln.bars do
   b.cur += (b.goal - b.cur) * (1 - math.exp(-(b.goal > b.cur and 26 or 9) * dt))
   local h = math.floor(4 + 10 * b.cur + 0.5)
   if b.h ~= h then b.h = h; b.f.Size = UDim2.fromOffset(2, h) end
   if b.f.BackgroundColor3 ~= col then b.f.BackgroundColor3 = col end
  end
 end
 local NK = NumberSequenceKeypoint.new
 isl.TINT = {
  like = {Color3.fromRGB(62, 20, 24), Color3.fromRGB(255, 96, 96)},
  shuffle = {Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
  devices = {Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
  library = {Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
 }
 function isl.card(parent, name, x, y, w, h)
  local f = createInstance("Frame", {
    Parent = parent,
    Name = name,
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.955,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    ZIndex = 2,
  })
  f:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, 16) })
  local rim = createInstance("UIStroke", {
    Parent = f,
    Name = "Rim",
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = WHITE,
    Thickness = 1,
  })
  pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  createInstance("UIGradient", { Parent = rim, Rotation = 90, Transparency = NumberSequence.new({NK(0, 0.84), NK(0.5, 0.95), NK(1, 0.9)}) })
  return f, rim
 end
 function isl.wash(card, rotation, seq)
  local f = createInstance("Frame", {
    Parent = card,
    Name = "Wash",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 3,
  })
  f:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, 16) })
  createInstance("UIGradient", { Parent = f, Rotation = rotation, Transparency = seq })
  return f
 end
 function isl.section(name, x, y, w, h, delay)
  local g = createInstance("Frame", {
    Parent = isl.player,
    Name = name,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    ZIndex = 7,
  })
  local s = {g = g, x = x, y = y, delay = delay, k = 0, k0 = 0, rise = -1}
  isl.sections[#isl.sections + 1] = s
  return g, s
 end
 function isl.label(parent, font, size, color, x, y, w, h, align)
  return createInstance("TextLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    Font = font,
    TextSize = size,
    TextColor3 = color,
    Text = "",
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    ZIndex = 8,
    TextXAlignment = align or Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
  })
 end
 function isl.icon(parent, name, size, color, z)
  local i = createInstance("ImageLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(size, size),
    ScaleType = Enum.ScaleType.Fit,
    ImageColor3 = color or WHITE,
    ZIndex = z or 9,
  })
  i:SetAttribute("NvNoTone", true)
  if _G._nv_lazyFluent then _G._nv_lazyFluent(i, name) end
  return i
 end
 function isl.glassBtn(parent, x, y, size, iconName, iconSize, onClick)
  local holder = createInstance("Frame", {
    Parent = parent,
    Name = "Glass",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(size, size),
    ZIndex = 8,
  })
  local face = createInstance("TextButton", {
    Parent = holder,
    Name = "Face",
    Text = "",
    AutoButtonColor = false,
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.9,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(1, 1),
    ZIndex = 9,
  })
  face:SetAttribute("NvNoTone", true)
  face:SetAttribute("NoPress", true)
  createInstance("UICorner", { Parent = face, CornerRadius = UDim.new(1, 0) })
  createInstance("UIGradient", { Parent = face, Rotation = 90, Transparency = NumberSequence.new({NK(0, 0), NK(1, 0.3)}) })
  local rim = createInstance("UIStroke", {
    Parent = face,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = WHITE,
    Thickness = 1,
  })
  pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  createInstance("UIGradient", { Parent = rim, Rotation = 90, Transparency = NumberSequence.new({NK(0, 0.5), NK(0.5, 0.86), NK(1, 0.72)}) })
  pcall(function()
   createInstance("UIShadow", {
     Parent = face,
     Name = "Drop",
     Color = Color3.new(0, 0, 0),
     BlurRadius = UDim.new(0, 8),
     Offset = UDim2.fromOffset(0, 2),
     Transparency = 0.62,
     ZIndex = -1,
   })
  end)
  local g = {
   holder = holder, face = face, icon = isl.icon(face, iconName, iconSize, WHITE, 11), size = size, cb = onClick,
   scale = createInstance("UIScale", { Parent = holder }),
   ox = {x = 0, v = 0, g = 0}, oy = {x = 0, v = 0, g = 0}, s = {x = 100, v = 0, g = 100}, lit = 0, raw = Vector2.zero,
  }
  face.MouseEnter:Connect(function() g.over = true end)
  face.MouseLeave:Connect(function() g.over = false end)
  face.InputBegan:Connect(function(input)
   local t = input.UserInputType
   if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
   g.hold, g.raw, g.touch = true, Vector2.zero, t == Enum.UserInputType.Touch
   g.start = Vector2.new(input.Position.X, input.Position.Y)
   isl.glassHeld = g
   isl.keepUntil = math.max(isl.keepUntil, os.clock() + 4)
   if _G._nv_haptic then _G._nv_haptic("tap") end
  end)
  isl.glass[#isl.glass + 1] = g
  return g
 end
 function isl.chip(key, label, iconName, onClick)
  local t = isl.TINT[key]
  local holder = createInstance("Frame", {
    Parent = isl.grid,
    Name = "Chip",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(96, 68),
    Visible = false,
    ZIndex = 8,
  })
  local function fire()
   isl.keepUntil = math.max(isl.keepUntil, os.clock() + 4)
   pcall(onClick)
  end
  local b
  if kit and kit.softButton then
   b = kit.softButton(holder, 12, 12, 72, 44, fire, t[1], 14, true)
  else
   b = createInstance("TextButton", {
     Parent = holder,
     Text = "",
     AutoButtonColor = false,
     BackgroundColor3 = t[1],
     BorderSizePixel = 0,
     Position = UDim2.fromOffset(12, 12),
     Size = UDim2.fromOffset(72, 44),
     ZIndex = 20,
   })
   createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(0, 14) })
   b.Activated:Connect(fire)
  end
  b:SetAttribute("NvNoTone", true)
  local icon = isl.icon(b, iconName, 15, t[2], 22)
  icon.Position = UDim2.fromOffset(18, 16)
  local text = createInstance("TextLabel", {
    Parent = b,
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = WHITE,
    Text = label,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 11, 1, -7),
    Size = UDim2.new(1, -16, 0, 14),
    ZIndex = 22,
  })
  local c = {
   key = key, holder = holder, btn = b, icon = icon, text = text, tint = t, base = label, iconName = iconName,
   scale = createInstance("UIScale", { Parent = holder, Scale = 0.7 }),
   can = false, on = false, x = {x = 0, v = 0, g = 0}, y = {x = 0, v = 0, g = 0}, w = {x = 72, v = 0, g = 72}, h = {x = 44, v = 0, g = 44}, a = {x = 0, v = 0, g = 0},
   pr = {x = 0, v = 0, g = 0},
  }
  local function pressed(input)
   local t = input.UserInputType
   return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
  end
  b.InputBegan:Connect(function(input) if pressed(input) then c.pr.g = 100 end end)
  b.InputEnded:Connect(function(input) if pressed(input) then c.pr.g = 0 end end)
  b.MouseLeave:Connect(function() c.pr.g = 0 end)
  isl.chips[#isl.chips + 1] = c
  isl.chipBy[key] = c
  return c
 end
 function isl.buildPlayer()
  local P, W, SW, AW, HE = isl.P, isl.W, isl.SW, isl.AW, isl.HE
  local BW = W - P * 2
  isl.sections, isl.chips, isl.chipBy = {}, {}, {}
  local back = createInstance("Frame", {
    Parent = isl.root,
    Name = "Cards",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(W + SW, HE),
    Visible = false,
    ZIndex = 2,
  })
  isl.back = back
  isl.fxBack = FX.group(back, isl.fxRoot, 0)
  isl.cardA = isl.card(back, "NowPlaying", P, 36, AW, 96)
  isl.cardB = isl.card(back, "Progress", P, 140, BW, 50)
  isl.cardS, isl.cardSRim = isl.card(back, "Side", isl.SX, 36, isl.SWW, 154)
  isl.washA = isl.wash(isl.cardA, 0, NumberSequence.new({NK(0, 0.84), NK(0.42, 1), NK(1, 1)}))
  isl.washB = isl.wash(isl.cardB, 90, NumberSequence.new({NK(0, 1), NK(0.5, 0.94), NK(1, 0.8)}))
  pcall(function()
   isl.artGlow = createInstance("UIShadow", {
     Parent = isl.cover,
     Name = "ArtShade",
     Color = Color3.new(0, 0, 0),
     BlurRadius = UDim.new(0, 14),
     Offset = UDim2.fromOffset(0, 5),
     Transparency = 1,
     ZIndex = -1,
   })
  end)
  local ex = createInstance("Frame", {
    Parent = isl.root,
    Name = "Player",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, -6),
    Size = UDim2.fromOffset(W + SW, HE),
    ZIndex = 6,
    Visible = false,
  })
  isl.player = ex
  isl.fxPlayer = FX.group(ex, isl.fxRoot, 0)

  local top = isl.section("Top", 0, 0, W + SW, 36, 0.03)
  local tabs = createInstance("Frame", {
    Parent = top,
    Name = "Tabs",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.95,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Position = UDim2.fromOffset(P + 6, 9),
    Size = UDim2.fromOffset(32, 22),
    ZIndex = 8,
  })
  tabs:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = tabs, CornerRadius = UDim.new(1, 0) })
  local pill = createInstance("Frame", {
    Parent = tabs,
    Name = "Active",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.86,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(3, 3),
    Size = UDim2.fromOffset(26, 16),
    ZIndex = 9,
  })
  pill:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = pill, CornerRadius = UDim.new(1, 0) })
  isl.tabs = {frame = tabs, pill = pill, list = {}, wd = {x = 32, v = 0, g = 32}, px = {x = 0, v = 0, g = 0}}
  for i, def in {{"music", "note"}, {"anim", "run"}} do
   local b = createInstance("TextButton", {
     Parent = tabs,
     Name = def[1],
     Text = "",
     AutoButtonColor = false,
     BackgroundTransparency = 1,
     Position = UDim2.fromOffset(3 + (i - 1) * 28, 3),
     Size = UDim2.fromOffset(26, 16),
     ZIndex = 10,
   })
   local ic = isl.icon(b, def[2], 11, WHITE, 11)
   b.Activated:Connect(function()
    isl.keepUntil = math.max(isl.keepUntil, os.clock() + 4)
    if def[1] == "anim" and an.live then isl.pin = "anim" elseif def[1] == "music" then isl.pin = "music" end
    if _G._nv_haptic then _G._nv_haptic("tick") end
   end)
   isl.tabs.list[i] = {key = def[1], btn = b, icon = ic}
  end
  isl.srcLabel = isl.label(top, Enum.Font.GothamMedium, 11, SUBTLE, P + 46, 9, 140, 22)
  local status = createInstance("Frame", {
    Parent = top,
    Name = "Status",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.fromOffset(W - P - 6, 9),
    Size = UDim2.fromOffset(220, 22),
    ZIndex = 8,
  })
  createInstance("UIListLayout", {
    Parent = status,
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 5),
  })
  local function stat(order, iconName)
   local ic = createInstance("ImageLabel", {
     Parent = status,
     BackgroundTransparency = 1,
     Size = UDim2.fromOffset(11, 11),
     ScaleType = Enum.ScaleType.Fit,
     ImageColor3 = SUBTLE,
     LayoutOrder = order,
     ZIndex = 9,
   })
   if _G._nv_lazyFluent then _G._nv_lazyFluent(ic, iconName) end
   return createInstance("TextLabel", {
     Parent = status,
     BackgroundTransparency = 1,
     Font = Enum.Font.GothamMedium,
     TextSize = 11,
     TextColor3 = SUBTLE,
     Text = "",
     AutomaticSize = Enum.AutomaticSize.X,
     Size = UDim2.fromOffset(0, 22),
     LayoutOrder = order + 1,
     ZIndex = 9,
   })
  end
  isl.pingText = stat(1, "pulse")
  createInstance("Frame", { Parent = status, BackgroundTransparency = 1, Size = UDim2.fromOffset(4, 1), LayoutOrder = 3 })
  isl.upText = stat(4, "clock")
  isl.status = status

  local now = isl.section("Now", P, 36, AW, 96, 0.07)
  isl.nowSec = now
  isl.artist = isl.label(now, Enum.Font.GothamMedium, 11, SUBTLE, 98, 16, AW - 110, 14)
  isl.title = isl.label(now, Enum.Font.GothamBold, 15, Color3.new(1, 1, 1), 98, 33, AW - 132, 20)
  isl.titleW = AW - 132
  local lb = createInstance("TextButton", {
    Parent = now,
    Name = "LyricsToggle",
    Text = "L",
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    AutoButtonColor = false,
    TextColor3 = Color3.fromRGB(18, 18, 20),
    BackgroundColor3 = Color3.fromRGB(205, 205, 210),
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.fromOffset(98, 43),
    Size = UDim2.fromOffset(16, 16),
    Visible = false,
    ZIndex = 9,
  })
  lb:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = lb, CornerRadius = UDim.new(0, 4) })
  isl.lStroke = createInstance("UIStroke", {
    Parent = lb,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = WHITE,
    Thickness = 1,
    Transparency = 1,
  })
  pcall(function() isl.lStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  isl.lBadge = lb
  local stateIcon = isl.icon(now, "pause", 11, SUBTLE, 9)
  stateIcon.Position = UDim2.fromOffset(104, 70)
  isl.stateIcon = stateIcon
  isl.stateText = isl.label(now, Enum.Font.GothamMedium, 11, SUBTLE, 114, 63, AW - 126, 14)

  isl.grid, isl.gridRec = isl.section("Grid", P + AW - 4, 24, 176, 120, 0.1)
  isl.chip("like", "Like", "heartline", function()
   local am = _G._nv_appleMusic
   local sp = (am and am.on()) and am or _G._nv_spotify
   if sp then sp.toggleLike() end
  end)
  isl.chip("shuffle", "Shuffle", "shuffle", function()
   local a = api()
   if a and a.shuffle then a.shuffle(not a.shuffle()) end
  end)
  isl.chip("devices", "Devices", "laptop", function() isl.toggleDevices() end)
  isl.chip("library", "Library", "library", function() isl.openMusic() end)

  local M = 8
  local seek = isl.section("Seek", P - M, 140 - M, BW + M * 2, 50 + M * 2, 0.13)
  isl.seekSec = seek
  isl.trackW = BW - 150
  local track = createInstance("Frame", {
    Parent = seek,
    Name = "Track",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.fromOffset(M + 14, M + 18),
    Size = UDim2.fromOffset(isl.trackW, 5),
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.82,
    BorderSizePixel = 0,
    ZIndex = 8,
  })
  track:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = track, CornerRadius = UDim.new(1, 0) })
  local fill = createInstance("Frame", {
    Parent = track,
    Name = "Fill",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(0, 1),
    ZIndex = 9,
  })
  fill:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = fill, CornerRadius = UDim.new(1, 0) })
  isl.track, isl.fill = track, fill
  isl.elapsed = isl.label(seek, Enum.Font.GothamMedium, 12, SUBTLE, M + 14, M + 26, 60, 16)
  isl.remain = isl.label(seek, Enum.Font.GothamMedium, 12, SUBTLE, M + 14 + isl.trackW - 60, M + 26, 60, 16, Enum.TextXAlignment.Right)
  isl.seek = createInstance("TextButton", {
    Parent = seek,
    Name = "Seek",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(M + 10, M + 4),
    Size = UDim2.fromOffset(isl.trackW + 8, 28),
    ZIndex = 11,
  })
  local cx = M + BW - 14
  local prev = isl.glassBtn(seek, cx - 91, M + 25, 30, "previous", 13, function() if _G._nv_mp3Prev then _G._nv_mp3Prev() end end)
  local play = isl.glassBtn(seek, cx - 53, M + 25, 38, "play", 15, function()
   if _G._nv_mp3Toggle and Q.idx > 0 then
    _G._nv_mp3Toggle()
    Q.playing = not Q.playing
    isl.paintPlay()
   end
  end)
  isl.playIcon = play.icon
  local nxt = isl.glassBtn(seek, cx - 15, M + 25, 30, "next", 13, function() if _G._nv_mp3Next then _G._nv_mp3Next() end end)
  isl.tp = {{g = prev, dx = -91}, {g = play, dx = -53}, {g = nxt, dx = -15}}

  local side = createInstance("Frame", {
    Parent = ex,
    Name = "Side",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Position = UDim2.fromOffset(isl.SX, 36),
    Size = UDim2.fromOffset(isl.SWW, 154),
    ZIndex = 7,
  })
  isl.side = side
  isl.sideSec = {x = 0, y = 0, delay = 0.17, k = 0, k0 = 0}
  isl.sections[#isl.sections + 1] = isl.sideSec
  local host = createInstance("Frame", {
    Parent = side,
    Name = "Lyrics",
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Position = UDim2.fromOffset(12, 8),
    Size = UDim2.fromOffset(isl.SWW - 24, 138),
    Visible = false,
    ZIndex = 8,
  })
  local flow = _G._nv_lyricFlow.new(host, {
    font = Enum.Font.GothamBold,
    size = 15,
    color = Color3.new(1, 1, 1),
    align = Enum.TextXAlignment.Left,
    pad = 4,
    gap = 9,
    anchor = 0.34,
    z = 9,
    labels = true,
    scroll = false,
    sweep = true,
    measure = true,
    tint = function() return isl.lyricSeq end,
    scale = function() return host.AbsoluteSize.Y / math.max(1, host.Size.Y.Offset) end,
  })
  isl.lyr = {clip = host, flow = flow, cur = -1}
  isl.fxLyr = FX.group(host, isl.fxPlayer, 0)
  local devPage = createInstance("Frame", {
    Parent = side,
    Name = "DevicesPage",
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(isl.SWW, 154),
    Visible = false,
    ZIndex = 8,
  })
  isl.devPage = devPage
  isl.fxDev = FX.group(devPage, isl.fxPlayer, 0)
  isl.glassBtn(devPage, 26, 24, 28, "back", 13, function() isl.devOpen = false end)
  local head = isl.label(devPage, Enum.Font.GothamBold, 13, WHITE, 48, 14, isl.SWW - 62, 20)
  head.Text = "Devices"
  isl.devHead = head
  isl.devs = createInstance("Frame", {
    Parent = devPage,
    Name = "List",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(12, 46),
    Size = UDim2.fromOffset(isl.SWW - 24, 100),
    ZIndex = 9,
  })
  isl.sd = {x = 0, v = 0, g = 0}
  isl.pg = {x = 0, v = 0, g = 0}
 end
 local DEV_ICON = {Computer = "laptop", Smartphone = "phone", Speaker = "devspeaker", TV = "tv", CastVideo = "tv", CastAudio = "devspeaker", AVR = "devspeaker"}
 function isl.devNote(text)
  for _, c in isl.devs:GetChildren() do c:Destroy() end
  local note = createInstance("TextLabel", {
    Parent = isl.devs,
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = SUBTLE,
    TextTransparency = 1,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = text,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 9,
  })
  if tween then tween(note, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {TextTransparency = 0}) else note.TextTransparency = 0 end
 end
 function isl.toggleDevices()
  isl.devOpen = not isl.devOpen
  if not isl.devOpen then return end
  local sp = _G._nv_spotify
  if not sp then return end
  isl.devNote("Looking for your devices")
  local mine = (isl.devTok or 0) + 1
  isl.devTok = mine
  sp.devices(function(list)
   if isl.devTok ~= mine or not isl.devOpen then return end
   if #list == 0 then isl.devNote("No devices found. Open Spotify on your PC or phone.") return end
   for _, c in isl.devs:GetChildren() do c:Destroy() end
   for i = 1, math.min(#list, 3) do
    local d = list[i]
    local b = createInstance("TextButton", {
      Parent = isl.devs,
      Text = "",
      AutoButtonColor = false,
      BackgroundColor3 = Color3.new(1, 1, 1),
      BackgroundTransparency = d.active and 0.9 or 0.955,
      BorderSizePixel = 0,
      Position = UDim2.fromOffset(0, (i - 1) * 34),
      Size = UDim2.new(1, 0, 0, 30),
      ZIndex = 9,
    })
    createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(0, 10) })
    local ic = createInstance("ImageLabel", {
      Parent = b,
      BackgroundTransparency = 1,
      Position = UDim2.fromOffset(10, 7),
      Size = UDim2.fromOffset(16, 16),
      ImageColor3 = d.active and Color3.fromRGB(30, 215, 96) or Color3.new(1, 1, 1),
      ZIndex = 10,
    })
    if _G._nv_lazyFluent then _G._nv_lazyFluent(ic, DEV_ICON[d.kind] or "devices") end
    local lbl = createInstance("TextLabel", {
      Parent = b,
      BackgroundTransparency = 1,
      Font = Enum.Font.GothamBold,
      TextSize = 12,
      TextColor3 = d.active and Color3.fromRGB(30, 215, 96) or Color3.new(1, 1, 1),
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      Text = d.name .. (d.active and "  (playing here)" or ""),
      Position = UDim2.fromOffset(34, 0),
      Size = UDim2.new(1, -44, 1, 0),
      ZIndex = 10,
    })
    local rest, bg = b.Position, b.BackgroundTransparency
    b.Position = rest + UDim2.fromOffset(14, 0)
    b.BackgroundTransparency, ic.ImageTransparency, lbl.TextTransparency = 1, 1, 1
    if tween then
     local info = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.05 + (i - 1) * 0.05)
     tween(b, info, {Position = rest, BackgroundTransparency = bg})
     tween(ic, info, {ImageTransparency = 0})
     tween(lbl, info, {TextTransparency = 0})
    else
     b.Position, b.BackgroundTransparency, ic.ImageTransparency, lbl.TextTransparency = rest, bg, 0, 0
    end
    local hover = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    b.MouseEnter:Connect(function() if tween then tween(b, hover, {BackgroundTransparency = bg - 0.035}) end end)
    b.MouseLeave:Connect(function() if tween then tween(b, hover, {BackgroundTransparency = bg}) end end)
    b.Activated:Connect(function()
     isl.keepUntil = os.clock() + 4
     if not d.active then sp.transfer(d.id) end
     isl.devOpen = false
    end)
   end
  end)
 end
 function isl.lyricsFill(data)
  local L = isl.lyr
  L.cur = -1
  L.flow.set(data)
  L.data = L.flow.count() > 0 and data or nil
 end
 function isl.pop(icon)
  local s = icon:FindFirstChild("Pop") or createInstance("UIScale", { Parent = icon, Name = "Pop" })
  s.Scale = 0.72
  if tween then
   tween(s, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1})
  else
   s.Scale = 1
  end
 end
 function isl.paintPlay()
  local name = Q.playing and "pause" or "play"
  if isl.playName ~= name and isl.playIcon and _G._nv_lazyFluent then
   local first = isl.playName == nil
   isl.playName = name
   _G._nv_lazyFluent(isl.playIcon, name)
   if not first then isl.pop(isl.playIcon) end
  end
 end
 function isl.paintText()
  local name = Q.name or Q.lastName
  if not name then return end
  local song, artist = splitName(name)
  isl.title.Text = song
  isl.artist.Text = artist
  isl.artistShown = artist ~= ""
 end
 function isl.openMusic()
  if dock and not dock.Visible and _G._nv_setWrapVisible then pcall(_G._nv_setWrapVisible, true) end
  task.delay(0.08, function() if type(_nvL.setActiveTab) == "function" then pcall(_nvL.setActiveTab, 4, true) end end)
 end
 function isl.expand()
  if isl.state == "expanded" or isl.state == "hidden" then return end
  isl.state = "expanded"; isl.leftAt = nil
  if isl.onExpand then pcall(isl.onExpand) end
  isl.ex.goal, isl.ex.at = 1, os.clock()
  isl.paintText(); isl.paintPlay()
 end
 function isl.collapse(to)
  if isl.state == "expanded" and isl.mode == "anim" then an.closedAt = os.clock() end
  isl.state = to or "compact"
  isl.devOpen = false
  isl.ex.goal, isl.ex.at = 0, os.clock()
 end
 function isl.relAt(x)
  return math.clamp((x - isl.track.AbsolutePosition.X) / math.max(1, isl.track.AbsoluteSize.X), 0, 1)
 end
 function isl.seekTo(rel)
  local a = api()
  local s = a and a.sound()
  if s and a.index() > 0 and (s.TimeLength or 0) > 0 then pcall(a.seek, rel * s.TimeLength) end
  if isl.lyr then isl.lyr.t = nil end
 end
 function isl.wire()
  isl.hit.Activated:Connect(function()
   isl.pressing = false
   isl.peeking = false
   if isl.swipeAte then isl.swipeAte = false; return end
   if isl.mode == "anim" and an.pair and not an.live then
    an.openPanel()
   elseif isl.state == "expanded" and isl.mode == "anim" then
    isl.collapse()
   else
    isl.expand()
   end
  end)
  isl.hit.InputBegan:Connect(function(input)
   local t = input.UserInputType
   if t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseButton3 then
    if isl.mode == "anim" then an.openPanel() else isl.openMusic() end
   end
   if (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) and isl.state == "compact" then isl.pressing = true end
  end)
  isl.hit.MouseLeave:Connect(function() isl.pressing = false end)
  isl.seek.InputBegan:Connect(function(input)
   local t = input.UserInputType
   if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
    isl.drag = true; isl.dragRel = isl.relAt(input.Position.X)
   end
  end)
  isl.lBadge.Activated:Connect(function()
   _G._nv_islandLyricsPane = _G._nv_islandLyricsPane == false
   if _G._nv_islandLyricsPane then isl.devOpen = false end
   isl.keepUntil = math.max(isl.keepUntil, os.clock() + 4)
   if _G._nv_haptic then _G._nv_haptic("toggle") end
   if _G._nv_saveSettings then pcall(_G._nv_saveSettings) end
  end)
  conns[#conns + 1] = uis.InputBegan:Connect(function(input)
   local t = input.UserInputType
   if (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseWheel) and isl.state == "expanded" and isl.pointerOver(28) then
    isl.touchAt = os.clock()
   end
  end)
  conns[#conns + 1] = uis.InputChanged:Connect(function(input)
   local t = input.UserInputType
   if t == Enum.UserInputType.MouseWheel and isl.state == "expanded" and isl.pointerOver(28) then isl.touchAt = os.clock() end
   local moving = t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch
   if isl.drag and moving then
    isl.dragRel = isl.relAt(input.Position.X)
   end
   local g = isl.glassHeld
   if g and moving then g.raw = Vector2.new(input.Position.X, input.Position.Y) - g.start end
  end)
  conns[#conns + 1] = uis.InputEnded:Connect(function(input)
   local t = input.UserInputType
   local up = t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
   if up then isl.pressing = false end
   if isl.drag and up then
    isl.seekTo(isl.dragRel)
    isl.drag = false
   end
   local g = isl.glassHeld
   if g and up then
    isl.glassHeld = nil
    g.hold = false
    local d = g.raw.Magnitude
    if g.cb and ((g.touch and d < 36) or (not g.touch and g.over and d < 60)) then pcall(g.cb) end
   end
  end)
 end
 function an.call(name, ...)
  local I = _G._nv_reanimIsland
  local fn = type(I) == "table" and I[name]
  if type(fn) ~= "function" then return nil end
  local ok, out = pcall(fn, ...)
  if ok then return out end
  return nil
 end
 function an.pairing()
  local A, p = _G._reanimAPI, _G._reanimPanel
  if _G._nv_islandReanim == false or type(A) ~= "table" or type(A.pair_hosting) ~= "function" then return false end
  if typeof(p) ~= "Instance" or not p.Parent then return false end
  local ok, on = pcall(A.pair_hosting)
  if not (ok and on == true) then return false end
  return not p.Visible or (p:GetAttribute("_nvMinimized") == true and p:GetAttribute("_nvMinAnim") ~= true)
 end
 function an.poll(now)
  an.pair = an.pairing()
  local I = _G._nv_reanimIsland
  local key, title, pos, len
  if _G._nv_islandReanim ~= false and type(I) == "table" and type(I.now) == "function" then
   local ok, a, b, c, d = pcall(I.now)
   if ok then key, title, pos, len = a, b, tonumber(c), tonumber(d) end
  end
  if not key then an.live, an.loadKey = false, nil; return end
  local ready = pos ~= nil and len ~= nil and len > 0
  if ready then
   an.loadKey = nil
  elseif an.loadKey ~= key then
   an.loadKey, an.loadAt = key, now
  end
  if not ready and now - an.loadAt > 4 then an.live = false; return end
  an.live, an.ready, an.key, an.name = true, ready, key, tostring(title or key)
  an.pos, an.len = ready and pos or 0, ready and len or 0
  an.paused = an.call("paused") == true
  an.rev = an.call("reversed") == true
  an.speed = tonumber(an.call("speedStep")) or 10
 end
 function an.fmt(t, len)
  t = math.max(0, tonumber(t) or 0)
  if (len or 0) >= 60 then return fmt(t) end
  t = math.floor(t * 10 + 0.5) / 10
  return string.format("%d:%04.1f", t // 60, t % 60)
 end
 function an.speedText(n)
  n = math.clamp(math.round(tonumber(n) or 10), 1, 30)
  if n % 10 == 0 then return (n // 10) .. "x" end
  return string.format("%.1fx", n / 10)
 end
 function an.rel()
  if an.drag then return an.dragRel end
  return an.len > 0 and math.clamp(an.pos / an.len, 0, 1) or 0
 end
 function an.openPanel()
  local p = _G._reanimPanel
  if typeof(p) ~= "Instance" then return end
  if not p.Visible then p.Visible = true; return end
  if p:GetAttribute("_nvMinimized") ~= true or p:GetAttribute("_nvMinAnim") == true then return end
  local bar = p:FindFirstChild("TitleBar")
  local btn = bar and bar:FindFirstChild("MinimizeBtn")
  local ok, cs = false, nil
  if btn and getconnections then ok, cs = pcall(getconnections, btn.MouseButton1Click) end
  local fired = false
  if ok and type(cs) == "table" then
   for _, c in cs do
    if pcall(function() c:Fire() end) then fired = true end
   end
  end
  if fired and (p:GetAttribute("_nvMinAnim") == true or p:GetAttribute("_nvMinimized") ~= true) then return end
  p.Visible = false
  task.defer(function() if p.Parent then p.Visible = true end end)
 end
 function an.setSpeed(n)
  n = math.clamp(math.round(tonumber(n) or 10), 1, 30)
  an.lastTouch = os.clock()
  isl.keepUntil = math.max(isl.keepUntil, os.clock() + 2)
  if n == an.speed then
   if _G._nv_haptic then _G._nv_haptic("tick") end
   return
  end
  an.call("setSpeedStep", n)
  an.speed = n
 end
 function an.speedLabel()
  return (an.rev and "-" or "") .. an.speedText(an.speed)
 end
 function an.roll(text, dir)
  local old, new = an.rolls[1], an.rolls[2]
  an.rolls[1], an.rolls[2] = new, old
  new.Text = text
  new.Position = UDim2.new(0.5, 0, 0.5, 9 * dir)
  new.TextTransparency = 1
  local info = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
  if tween then
   tween(new, info, {Position = UDim2.fromScale(0.5, 0.5), TextTransparency = 0})
   tween(old, info, {Position = UDim2.new(0.5, 0, 0.5, -9 * dir), TextTransparency = 1})
  else
   new.Position, new.TextTransparency, old.TextTransparency = UDim2.fromScale(0.5, 0.5), 0, 1
  end
 end
 function an.togglePause()
  if not an.live then return end
  an.lastTouch = os.clock()
  an.call("togglePause"); an.paused = not an.paused; an.paintPlay()
 end
 an.DROP = {288, 78}
 an.SOFT = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35))
 an.softs = {}
 _G._nv_islandSoft = function(color)
  an.softColor = color
  for soft in an.softs do
   if soft.Parent then soft.Color = color or an.SOFT else an.softs[soft] = nil end
  end
 end
 function an.glass(parent, name, radius, z)
  local b = createInstance("TextButton", {
    Parent = parent,
    Name = name,
    Text = "",
    AutoButtonColor = false,
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    ZIndex = z,
  })
  b:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(0, radius) })
  local soft = createInstance("UIGradient", {
    Parent = b,
    Name = "Soft",
    Rotation = 90,
    Color = an.SOFT,
  })
  an.softs[soft] = true
  local active = _G._nv_themeActive
  local keys = an.softColor == nil and active and active.scene and active.scene.island and active.scene.island.Keypoints
  if keys then an.softColor = ColorSequence.new(keys[1].Value:Lerp(WHITE, 0.16), keys[#keys].Value:Lerp(WHITE, 0.1)) end
  if an.softColor then soft.Color = an.softColor end
  local rim = createInstance("UIStroke", {
    Parent = b,
    Name = "Rim",
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = WHITE,
    Thickness = 1,
  })
  pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  createInstance("UIGradient", {
    Parent = rim,
    Rotation = 90,
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.4, 0.96), NumberSequenceKeypoint.new(1, 0.97)}),
  })
  local lift = createInstance("Frame", {
    Parent = b,
    Name = "Lift",
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = z + 1,
  })
  lift:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = lift, CornerRadius = UDim.new(0, radius) })
  local over, down = false, false
  local function paint(t)
   local goal = down and 0.88 or (over and 0.95 or 1)
   if tween then tween(lift, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = goal}) else lift.BackgroundTransparency = goal end
  end
  b.MouseEnter:Connect(function() over = true; paint(0.18) end)
  b.MouseLeave:Connect(function() over, down = false, false; paint(0.18) end)
  b.MouseButton1Down:Connect(function() down = true; paint(0.08) end)
  b.MouseButton1Up:Connect(function() down = false; paint(0.2) end)
  return b
 end
 function an.eq(parent, bw, gap, z)
  local f = createInstance("Frame", {
    Parent = parent,
    Name = "Equalizer",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(bw * 3 + gap * 2, 14),
    ZIndex = z,
  })
  local bars = {}
  for i = 1, 3 do
   local b = createInstance("Frame", {
     Parent = f,
     AnchorPoint = Vector2.new(0, 1),
     Position = UDim2.new(0, (i - 1) * (bw + gap), 1, 0),
     Size = UDim2.fromOffset(bw, 2 + i * 2),
     BackgroundColor3 = WHITE,
     BorderSizePixel = 0,
     ZIndex = z,
   })
   b:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = b, CornerRadius = UDim.new(1, 0) })
   bars[i] = {f = b, cur = 2 + i * 2, goal = 2 + i * 2, h = 2 + i * 2, rest = 2 + i * 2}
  end
  return {frame = f, bars = bars, bw = bw, acc = 0}
 end
 function isl.buildAnim()
  local root = isl.root
  local mface = createInstance("Frame", {
    Parent = root,
    Name = "MusicFace",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 4,
  })
  for _, o in {isl.cover, isl.wave, isl.lineGroup} do o.Parent = mface end
  isl.musicFace = mface
  isl.fxMusic = FX.group(mface, isl.fxRoot, 1)
  isl.fxLine.parent = isl.fxMusic
  local face = createInstance("Frame", {
    Parent = root,
    Name = "AnimFace",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
    ZIndex = 4,
  })
  an.face = face
  an.fxFace = FX.group(face, isl.fxRoot, 0)
  local tile = createInstance("Frame", {
    Parent = face,
    Name = "Tile",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(20, 20),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    ZIndex = 5,
  })
  tile:SetAttribute("NvNoTone", true)
  an.tileCorner = createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(0, 14) })
  an.tileBody = createInstance("UIGradient", {
    Parent = tile,
    Name = "Body",
    Rotation = 90,
    Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.fromRGB(60, 60, 62)),
  })
  local trim = createInstance("UIStroke", {
    Parent = tile,
    Name = "Rim",
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = WHITE,
    Thickness = 1,
  })
  pcall(function() trim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  createInstance("UIGradient", {
    Parent = trim,
    Rotation = 90,
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(0.5, 0.92), NumberSequenceKeypoint.new(1, 0.76)}),
  })
  an.tile = tile
  an.tileScale = createInstance("UIScale", { Parent = tile, Scale = 1 })
  an.tileEq = an.eq(tile, 3, 2, 6)
  an.fxEq = FX.group(an.tileEq.frame, an.fxFace, 1)
  an.pairIcon = isl.icon(tile, "people", 15, WHITE, 6)
  an.pairIcon.ImageTransparency = 1
  an.tileHit = createInstance("TextButton", {
    Parent = tile,
    Name = "Open",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Visible = false,
    ZIndex = 7,
  })
  an.tileHit.Activated:Connect(function() an.openPanel() end)
  local bar = createInstance("Frame", {
    Parent = face,
    Name = "Scrubber",
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.fromOffset(170, 20),
    Size = UDim2.fromOffset(28, 4),
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.86,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 6,
  })
  bar:SetAttribute("NvNoTone", true)
  createInstance("UICorner", { Parent = bar, CornerRadius = UDim.new(1, 0) })
  an.fxBar = FX.group(bar, an.fxFace, 1)
  local function piece(name, z)
   local f = createInstance("Frame", {
     Parent = bar,
     Name = name,
     Size = UDim2.fromScale(0, 1),
     BackgroundColor3 = WHITE,
     BorderSizePixel = 0,
     ZIndex = z,
   })
   f:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(1, 0) })
   return f
  end
  an.bar, an.fill, an.ghost = bar, piece("Fill", 7), piece("Ghost", 7)
  an.ghost.Visible = false
  an.marker = piece("Marker", 8)
  an.marker.AnchorPoint, an.marker.Size, an.marker.BackgroundTransparency, an.marker.Visible = Vector2.new(0.5, 0), UDim2.new(0, 2, 1, 0), 0.65, false
  an.shimmer = piece("Shimmer", 7)
  an.shimmer.Size, an.shimmer.BackgroundTransparency, an.shimmer.Visible = UDim2.fromScale(0.4, 1), 0.86, false
  createInstance("UIGradient", {
    Parent = an.shimmer,
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)}),
  })
  local function text(font, size, color, align)
   return createInstance("TextLabel", {
     Parent = face,
     BackgroundTransparency = 1,
     Font = font,
     TextSize = size,
     TextColor3 = color,
     TextTransparency = 1,
     Text = "",
     TextXAlignment = align or Enum.TextXAlignment.Left,
     TextTruncate = Enum.TextTruncate.AtEnd,
     ZIndex = 6,
   })
  end
  an.title = text(Enum.Font.GothamBold, 13, WHITE)
  an.pairText = text(Enum.Font.GothamBold, 13, WHITE)
  local pw = math.ceil(game:GetService("TextService"):GetTextSize("Pair mode on", 13, Enum.Font.GothamBold, Vector2.new(400, 40)).X)
  an.pairText.Text, an.pairText.TextTruncate, an.pairText.Visible = "Pair mode on", Enum.TextTruncate.None, false
  an.pairText.Size = UDim2.fromOffset(pw + 6, 16)
  an.PILL = {2 * math.ceil((pw + 60) / 2), isl.HC}
  an.elapsed = text(Enum.Font.GothamMedium, 11, SUBTLE, Enum.TextXAlignment.Right)
  an.remain = text(Enum.Font.GothamMedium, 11, SUBTLE)
  for _, l in {an.elapsed, an.remain} do
   l.Size, l.TextTruncate = UDim2.fromOffset(38, 14), Enum.TextTruncate.None
  end
  local ctl = createInstance("Frame", {
    Parent = face,
    Name = "Controls",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -8, 0, 24),
    Size = UDim2.fromOffset(90, 36),
    Visible = false,
    ZIndex = 8,
  })
  an.ctl = ctl
  an.fxCtl = FX.group(ctl, an.fxFace, 0)
  local pb = an.glass(ctl, "PlayPause", 16, 9)
  pb.AnchorPoint, pb.Position, pb.Size = Vector2.new(0.5, 0.5), UDim2.new(1, -18, 0.5, 0), UDim2.fromOffset(32, 32)
  local pi = createInstance("ImageLabel", {
    Parent = pb,
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(14, 14),
    ScaleType = Enum.ScaleType.Fit,
    ImageColor3 = WHITE,
    ZIndex = 11,
  })
  pi:SetAttribute("NvNoTone", true)
  an.playScale = createInstance("UIScale", { Parent = pi, Scale = 0.7 })
  if _G._nv_lazyFluent then _G._nv_lazyFluent(pi, "pause") end
  pb.Activated:Connect(function() an.togglePause() end)
  if _G._nv_pressable then pcall(_G._nv_pressable, pb, 0.9) end
  an.playIcon = pi
  local sp = an.glass(ctl, "Speed", 12, 9)
  sp.AnchorPoint, sp.Position, sp.Size = Vector2.new(1, 0.5), UDim2.new(1, -40, 0.5, 0), UDim2.fromOffset(46, 24)
  sp:SetAttribute("NoPress", true)
  local clip = createInstance("Frame", {
    Parent = sp,
    Name = "Clip",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 11,
  })
  an.rolls = {}
  for i = 1, 2 do
   an.rolls[i] = createInstance("TextLabel", {
     Parent = clip,
     BackgroundTransparency = 1,
     AnchorPoint = Vector2.new(0.5, 0.5),
     Position = UDim2.fromScale(0.5, 0.5),
     Size = UDim2.fromScale(1, 1),
     Font = Enum.Font.GothamBold,
     TextSize = 11,
     TextColor3 = WHITE,
     TextTransparency = i == 1 and 0 or 1,
     Text = i == 1 and "1x" or "",
     ZIndex = 12,
   })
  end
  an.shownSpeed, an.shownStep = "1x", 10
  sp.Activated:Connect(function()
   if not an.ready then return end
   local cur, nxt = an.speed or 10, 5
   for _, n in {5, 10, 15, 20} do
    if n > cur then nxt = n; break end
   end
   an.setSpeed(nxt)
  end)
  sp.MouseWheelForward:Connect(function() if an.ready then an.setSpeed((an.speed or 10) + 1) end end)
  sp.MouseWheelBackward:Connect(function() if an.ready then an.setSpeed((an.speed or 10) - 1) end end)
  an.seek = createInstance("TextButton", {
    Parent = face,
    Name = "Seek",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 0, 1, -38),
    Size = UDim2.new(1, 0, 0, 38),
    Visible = false,
    ZIndex = 8,
  })
  local aux = createInstance("Frame", {
    Parent = isl.sg,
    Name = "Activity",
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(30, 30),
    Visible = false,
    ZIndex = 0,
  })
  createInstance("UICorner", { Parent = aux, CornerRadius = UDim.new(1, 0) })
  local art = createInstance("ImageLabel", {
    Parent = aux,
    Name = "Art",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, -8, 1, -8),
    Image = "",
    Visible = false,
    ZIndex = 1,
  })
  createInstance("UICorner", { Parent = art, CornerRadius = UDim.new(1, 0) })
  local glyph = createInstance("ImageLabel", {
    Parent = aux,
    Name = "Glyph",
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.48, 0.48),
    ScaleType = Enum.ScaleType.Fit,
    ImageColor3 = WHITE,
    Visible = false,
    ZIndex = 2,
  })
  glyph:SetAttribute("NvNoTone", true)
  if _G._nv_lazyFluent then _G._nv_lazyFluent(glyph, "note") end
  an.auxEq = an.eq(aux, 2, 2, 2)
  an.auxEq.frame.Visible = false
  local swap = createInstance("TextButton", {
    Parent = aux,
    Name = "Hit",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 3,
  })
  swap.Activated:Connect(function()
   if not an.auxFor then return end
   isl.pin = an.auxFor
   isl.keepUntil = math.max(isl.keepUntil, os.clock() + 2)
  end)
  an.aux, an.auxArt, an.auxGlyph = aux, art, glyph
  an.fxAux = FX.group(aux, nil, 0)
  an.ap = {x = 0, v = 0, g = 0}
  an.du = {x = 0, v = 0, g = 0}
  an.th = {x = 4, v = 0, g = 4}
  an.st = {x = 0, v = 0, g = 0}
  an.ps = {x = 0, v = 0, g = 0}
  an.dk, an.pz, an.ta, an.ca = 0, 0, 0, 0
 end
 function an.relAt(x)
  local L, R = an.absL or 0, an.absR or 1
  return math.clamp((x - L) / math.max(1, R - L), 0, 1)
 end
 function an.scrub(x)
  an.lastTouch = os.clock()
  an.dragRel = an.relAt(x)
  if an.ready and an.len > 0 then an.call("seek", an.dragRel * an.len) end
  local L, R, sc = an.absL or 0, an.absR or 1, an.sc or 1
  local over = x > R and (x - R) / sc or (x < L and (L - x) / sc or 0)
  an.st.g = (x > R and 1 or -1) * 12 * (1 - 1 / (1 + over / 60))
  local edge = (an.dragRel <= 0 and 0) or (an.dragRel >= 1 and 1) or nil
  if edge and edge ~= an.edge and _G._nv_haptic then _G._nv_haptic("tick") end
  an.edge = edge
 end
 function an.release()
  if not an.drag then return end
  an.drag = false
  an.st.g = 0
  an.holdUntil = os.clock() + 0.12
  an.call("hold", false)
 end
 function an.inside(input)
  local p = input.Position
  local at = Vector2.new(p.X, p.Y) + game:GetService("GuiService"):GetGuiInset()
  local rp, rs = isl.root.AbsolutePosition, isl.root.AbsoluteSize
  return at.X >= rp.X - 8 and at.X <= rp.X + rs.X + 8 and at.Y >= rp.Y - 8 and at.Y <= rp.Y + rs.Y + 8
 end
 function an.wire()
  an.touchOnly = uis.TouchEnabled == true and uis.MouseEnabled ~= true
  an.seek.InputBegan:Connect(function(input)
   local t = input.UserInputType
   if (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) and an.ready then
    an.jumpFrom, an.jumpAt = an.shown or an.rel(), os.clock()
    an.drag, an.edge = true, nil
    an.call("hold", true)
    an.scrub(input.Position.X)
   end
  end)
  an.seek.MouseEnter:Connect(function() an.hovered = true end)
  an.seek.MouseLeave:Connect(function() an.hovered = false end)
  conns[#conns + 1] = uis.InputBegan:Connect(function(input)
   local t = input.UserInputType
   if (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) and isl.state == "expanded" and not an.drag and not isl.drag and not isl.glassHeld then
    local inside = t == Enum.UserInputType.Touch and an.inside(input) or (t ~= Enum.UserInputType.Touch and isl.pointerOver())
    if not inside and os.clock() - isl.ex.at > 0.25 then isl.collapse() end
   end
  end)
  conns[#conns + 1] = uis.InputChanged:Connect(function(input)
   local t = input.UserInputType
   if an.drag and (t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch) then an.scrub(input.Position.X) end
  end)
  conns[#conns + 1] = uis.InputEnded:Connect(function(input)
   local t = input.UserInputType
   if an.drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then
    an.scrub(input.Position.X)
    an.release()
   end
  end)
 end
 isl.build(); isl.buildPlayer(); isl.buildAnim(); isl.wire(); an.wire()
 isl.bottomFn = function()
  if isl.dock == "left" then return nil end
  local root = isl.root
  local low = isl.aeBottom and isl.aeBottom() or nil
  if not (isl.on and root and root.Parent and root.Visible) or isl.a < 0.1 then return low end
  local bottom = root.Position.Y.Offset + root.Size.Y.Offset
  return low and math.max(bottom, low) or bottom
 end
 _G._nv_islandBottom = isl.bottomFn
 for _, d in isl.sg:GetDescendants() do FX.claim(d) end
 conns[#conns + 1] = isl.sg.DescendantAdded:Connect(FX.claim)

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
 local cards = require("./islandCards")({
  FX = FX,
  SUBTLE = SUBTLE,
  WHITE = WHITE,
  conns = conns,
  createInstance = createInstance,
  ease = ease,
  isl = isl,
  spring = spring,
 })
 do
  local kindEnv = {
   SUBTLE = SUBTLE,
   WHITE = WHITE,
   _nvL = _nvL,
   conns = conns,
   createInstance = createInstance,
   ease = ease,
   isl = isl,
   spring = spring,
   Q = Q,
   an = an,
  }
  for _, load in {
   function() return require("./islandKinds/autoexec") end,
   function() return require("./islandKinds/toggles") end,
   function() return require("./islandKinds/target") end,
   function() return require("./islandKinds/value") end,
   function() return require("./islandKinds/alert") end,
   function() return require("./islandKinds/voice") end,
   function() return require("./islandKinds/bind") end,
   function() return require("./islandKinds/friend") end,
   function() return require("./islandKinds/suggest") end,
   function() return require("./islandBar") end,
   function() return require("./islandRow") end,
  } do
   local ok, err = pcall(function() load()(cards, kindEnv) end)
   if not ok then warn("Yunk island kind: " .. tostring(err)) end
  end
 end
 local turned = {0, 0}
 function isl.goalSize()
  if isl.state == "expanded" and isl.mode == "anim" then return an.DROP end
  local g
  if isl.state == "compact" and isl.mode == "anim" and an.pair and not an.live then g = an.PILL else g = isl.size[isl.state] end
  if isl.dock ~= "left" then return g end
  if isl.state == "expanded" then
   turned[1], turned[2] = isl.leftW(), isl.HL + (isl.sideOn and isl.SHL or 0)
  else
   local len = g[1]
   if g == isl.size.compact then len = isl.CL elseif g == isl.size.hidden then len = isl.CL - 8 end
   turned[1], turned[2] = g[2], len
  end
  return turned
 end
 function isl.pointerOver(margin)
  margin = margin or 0
  local m = uis:GetMouseLocation()
  local p, s = isl.root.AbsolutePosition, isl.root.AbsoluteSize
  local goal = isl.goalSize()
  local gw, gh = math.max(s.X, goal[1]), math.max(s.Y, goal[2])
  if isl.dock == "left" then
   m += isl.sg.AbsolutePosition
   local cy = p.Y + s.Y / 2
   return m.X >= p.X - 14 - margin and m.X <= p.X + gw + 12 + margin and m.Y >= cy - gh / 2 - 10 - margin and m.Y <= cy + gh / 2 + 10 + margin
  end
  local cx = p.X + s.X / 2
  return m.X >= cx - gw / 2 - 10 - margin and m.X <= cx + gw / 2 + 10 + margin and m.Y >= p.Y - 14 - margin and m.Y <= p.Y + gh + 12 + margin
 end
 function isl.hover(now)
  if isl.state == "hidden" then return end
  local open = isl.state == "expanded"
  if isl.pointerOver(open and 28 or 0) and (open or not (isl.aeOver and isl.aeOver())) then
   isl.leftAt = nil
   isl.peeking = isl.state == "compact"
  else
   isl.peeking = false
   if open and not isl.drag and not an.drag and not isl.glassHeld then
    local busy = now - (isl.touchAt or -9) < 1.2 or now - isl.ex.at < 0.6 or math.abs(isl.w.v) > 40 or math.abs(isl.h.v) > 40
    if busy or not isl.leftAt then isl.leftAt = now end
    if now - isl.leftAt > (isl.mode == "anim" and 1.5 or 1) then isl.collapse() end
   end
  end
 end
 local function lerp(a, b, k) return a + (b - a) * k end
 function an.pick(now, dt)
  local music = Q.active()
  if an.live ~= an.was then
   an.was = an.live
   if not an.live then
    an.release()
    an.seen = nil
    if isl.mode == "anim" and not music then
     if isl.state == "expanded" then isl.collapse() end
     isl.keepUntil = math.min(isl.keepUntil, now + 0.6)
    end
   end
  end
  if an.pair ~= an.wasPair then
   an.wasPair = an.pair
   if an.pair and isl.on and isl.state ~= "hidden" then an.ps.v += 40 end
   if not (an.pair or an.live or music) then isl.keepUntil = math.min(isl.keepUntil, now) end
  end
  if an.live and an.key ~= an.seen then
   an.seen = an.key
   isl.pin = nil
   if isl.on and isl.state ~= "hidden" then
    isl.w.v += 220; isl.h.v += 30
    an.ps.v += 40
   end
  end
  local act = an.live or an.pair
  if not (act and music) then isl.pin = nil end
  local mode = isl.mode
  if act and music then
   mode = isl.pin or "anim"
  elseif act then
   mode = "anim"
  elseif music then
   mode = "music"
  end
  if mode ~= isl.mode then
   isl.mode = mode
   isl.devOpen = false
   if isl.on and isl.state ~= "hidden" then isl.w.v -= 120 end
  end
  if isl.state == "expanded" and isl.mode == "anim" and not an.live then isl.collapse() end
  local goal = isl.mode == "anim" and 1 or 0
  if not isl.on then
   an.k = goal
  else
   an.k = ease(an.k, goal, 10, dt)
   if math.abs(an.k - goal) < 0.01 then an.k = goal end
  end
 end
 function an.paintPlay()
  local name = an.paused and "play" or "pause"
  if an.playName ~= name and _G._nv_lazyFluent then
   local first = an.playName == nil
   an.playName = name
   _G._nv_lazyFluent(an.playIcon, name)
   if not first then isl.pop(an.playIcon) end
  end
 end
 function an.eqStep(e, dt, moving, col, maxH)
  e.acc += dt
  if e.acc >= 0.2 then
   e.acc = 0
   for _, b in e.bars do b.goal = moving and math.random(4, maxH) or b.rest end
  end
  for _, b in e.bars do
   b.cur = ease(b.cur, b.goal, 14, dt)
   local h = math.floor(b.cur + 0.5)
   if b.h ~= h then b.h = h; b.f.Size = UDim2.fromOffset(e.bw, h) end
   if b.f.BackgroundColor3 ~= col then b.f.BackgroundColor3 = col end
  end
 end
 function an.auxStep(dt, col)
  local both = (an.live or an.pair) and Q.active()
  local ap = an.ap
  ap.g = (both and isl.state == "compact" and not isl.rowOn) and 1 or 0
  spring(ap, dt, ap.g == 1 and 13 or 20, ap.g == 1 and 0.62 or 1)
  an.sep = math.max(0, ap.x)
  local vis = an.sep > 0.01
  if an.aux.Visible ~= vis then an.aux.Visible = vis end
  if not vis then an.auxFor = nil; return end
  FX.set(an.fxAux, math.clamp((an.sep - 0.2) / 0.4, 0, 1) * isl.a)
  local other = isl.mode == "anim" and "music" or "anim"
  an.auxFor = both and other or nil
  local art = other == "music" and Q.asset or nil
  local showArt = art ~= nil
  if an.auxArt.Visible ~= showArt then an.auxArt.Visible = showArt end
  if showArt and an.auxArt.Image ~= art then an.auxArt.Image = art end
  local pair = other == "anim" and an.pair
  local gv = (other == "music" and not showArt) or pair
  if an.auxGlyph.Visible ~= gv then an.auxGlyph.Visible = gv end
  local gn = pair and "people" or "note"
  if an.auxName ~= gn and _G._nv_lazyFluent then an.auxName = gn; _G._nv_lazyFluent(an.auxGlyph, gn) end
  local gc = pair and isl.themeFg() or WHITE
  if an.auxGlyph.ImageColor3 ~= gc then an.auxGlyph.ImageColor3 = gc end
  local eqOn = other == "anim" and not an.pair
  if an.auxEq.frame.Visible ~= eqOn then an.auxEq.frame.Visible = eqOn end
  if eqOn then an.eqStep(an.auxEq, dt, an.ready and not an.paused, col, 10) end
 end
 local function quart(t) t = math.clamp(t, 0, 1); return 1 - (1 - t) ^ 4 end
 local function quad(t) t = math.clamp(t, 0, 1); return 1 - (1 - t) * (1 - t) end
 function an.pulse()
  if an.ready and not an.paused then an.ps.v += 34 end
 end
 function an.barStep(dt, now, w, h, open)
  local du = an.du
  du.g = open and 100 or 0
  spring(du, dt, open and 13 or 22, open and 0.9 or 1)
  local u = math.clamp(du.x / 100, 0, 1)
  local vert = isl.dock == "left"
  local yc = lerp(math.min((vert and math.min(w, h) or h) / 2, 22), 24, u)
  local by = h - lerp(h / 2, 20, u)
  spring(an.ps, dt, 20, 0.5)
  local tx = lerp(20, 24, u)
  if vert then tx, yc = lerp(math.min(w / 2, 22), 24, u), lerp(20, 24, u) end
  an.tile.Position = UDim2.fromOffset(math.floor(tx + 0.5), math.floor(yc + 0.5))
  local tr = math.floor(lerp(14, 12, u) + 0.5)
  if an.tileCorner.CornerRadius.Offset ~= tr then an.tileCorner.CornerRadius = UDim.new(0, tr) end
  an.tileScale.Scale = 1 + an.ps.x / 28
  local left, right = lerp(w - 42, 56, u), lerp(w - 14, w - 56, u)
  local st = an.st
  spring(st, dt, 20, 0.6)
  if st.x > 0 then right += st.x else left += st.x end
  local stretching = math.abs(st.g) > 0.5
  local thGoal = lerp(4, 6, u)
  if an.drag or now < (an.holdUntil or 0) then
   thGoal = stretching and 7 or 9
  elseif isl.peeking then
   thGoal = 5
  end
  an.th.g = thGoal
  spring(an.th, dt, 22, 1)
  local th = math.max(2, math.floor(an.th.x + 0.5))
  if vert and u < 0.5 then
   local top, bot = h - 42, h - 14
   if st.x > 0 then bot += st.x else top += st.x end
   an.bar.AnchorPoint, an.bar.Rotation = Vector2.new(0.5, 0.5), 90
   an.bar.Size = UDim2.fromOffset(math.max(4, math.floor(bot - top + 0.5)), th)
   an.bar.Position = UDim2.fromOffset(math.floor(w / 2 + 0.5), math.floor((top + bot) / 2 + 0.5))
  else
   if an.bar.Rotation ~= 0 then an.bar.AnchorPoint, an.bar.Rotation = Vector2.new(0, 0.5), 0 end
   an.bar.Size = UDim2.fromOffset(math.max(4, math.floor(right - left + 0.5)), th)
   an.bar.Position = UDim2.fromOffset(math.floor(left + 0.5), math.floor(by + 0.5))
  end
  an.swapK = vert and math.clamp(math.abs(u - 0.5) * 5, 0, 1) or 1
  local sc = isl.root.AbsoluteSize.X / math.max(1, isl.root.Size.X.Offset)
  if sc <= 0 then sc = 1 end
  local rx = isl.root.AbsolutePosition.X
  local bl, br2 = lerp(w - 42, 56, u), lerp(w - 14, w - 56, u)
  an.sc, an.absL, an.absR = sc, rx + bl * sc, rx + br2 * sc
  return u, yc, by
 end
 function an.fillStep(now)
  local raw = an.rel()
  local prev = an.lastRel
  an.lastRel = raw
  local dur = an.len < 1.2 and 0.14 or 0.2
  if prev and an.ready and not an.drag and now - (an.jumpAt or -1) > 0.15 then
   if raw < prev - 0.5 then
    an.ghostAt, an.ghostFrom, an.ghostDur = now, prev, dur
    an.pulse()
   elseif raw > prev + 0.5 then
    an.wipeAt, an.ghostDur = now, dur
    an.pulse()
   end
  end
  local shown = raw
  if an.wipeAt then
   local t = (now - an.wipeAt) / an.ghostDur
   if t >= 1 then an.wipeAt = nil else shown = raw * quad(t) end
  end
  if an.jumpAt and now - an.jumpAt < 0.08 and an.jumpFrom then
   shown = lerp(an.jumpFrom, shown, quad((now - an.jumpAt) / 0.08))
  end
  if not an.ready then shown = 0 end
  an.shown = shown
  an.fill.Size = UDim2.fromScale(shown, 1)
  local ft = 0.12 + 0.43 * an.pz
  if an.fill.BackgroundTransparency ~= ft then an.fill.BackgroundTransparency = ft end
  local g = an.ghost
  if an.ghostAt then
   local t = (now - an.ghostAt) / an.ghostDur
   if t >= 1 then
    an.ghostAt = nil
   else
    local k = quad(t)
    local from = an.ghostFrom or 1
    g.Position = UDim2.fromScale(k * from, 0)
    g.Size = UDim2.fromScale(from * (1 - k), 1)
    local fade = math.clamp((now - an.ghostAt - (an.ghostDur - 0.06)) / 0.06, 0, 1)
    g.BackgroundTransparency = ft + (1 - ft) * fade
   end
  end
  local gv = an.ghostAt ~= nil
  if g.Visible ~= gv then g.Visible = gv end
  local sv = not an.ready and an.live and an.bar.Rotation == 0
  if an.shimmer.Visible ~= sv then an.shimmer.Visible = sv end
  if sv then an.shimmer.Position = UDim2.fromScale((now % 0.9) / 0.9 * 1.4 - 0.4, 0) end
 end
 function an.dropStep(dt, now, w, open, yc, by)
  if open ~= an.wasOpen then
   an.wasOpen, an.revealAt, an.fromT, an.fromC = open, now, an.ta, an.ca
   if open then an.lastTouch = now end
  end
  local t = now - (an.revealAt or now)
  if open then
   an.ta = math.max(quart((t - 0.09) / 0.2), math.min(an.fromT or 0, 1))
   an.ca = math.max(quart((t - 0.13) / 0.18), math.min(an.fromC or 0, 1))
  else
   local k = math.clamp(t / 0.09, 0, 1)
   k = 1 - k * k
   an.ta, an.ca = (an.fromT or 0) * k, (an.fromC or 0) * k
  end
  local ta, ca = an.ta, an.ca
  an.dk = ease(an.dk, an.drag and 1 or 0, 14, dt)
  if an.dk < 0.005 then an.dk = 0 elseif an.dk > 0.995 then an.dk = 1 end
  if an.title.Text ~= an.name then an.title.Text = an.name end
  an.title.Size = UDim2.fromOffset(math.max(40, w - 150), 16)
  an.title.Position = UDim2.fromOffset(math.floor(48 - 6 * (1 - ta) + 0.5), math.floor(yc - 8 + 0.5))
  an.title.TextTransparency = 1 - ta
  local label = an.speedLabel()
  if label ~= an.shownSpeed then
   local n = (an.rev and -1 or 1) * (an.speed or 10)
   an.roll(label, n >= an.shownStep and 1 or -1)
   an.shownSpeed, an.shownStep = label, n
  end
  local sc = (an.speed or 10) ~= 10 or an.rev
  local tcol = sc and WHITE or Color3.fromRGB(200, 200, 206)
  for _, l in an.rolls do if l.TextColor3 ~= tcol then l.TextColor3 = tcol end end
  local la = an.ready and ca or 0
  local pos = an.drag and an.dragRel * an.len or an.pos
  local e, r = an.fmt(pos, an.len), "-" .. an.fmt(math.max(0, an.len - pos), an.len)
  if an.elapsed.Text ~= e then an.elapsed.Text = e end
  if an.remain.Text ~= r then an.remain.Text = r end
  local ly = math.floor(by - 7 + 0.5)
  local slide = math.floor(4 * an.dk + 0.5)
  an.elapsed.Position = UDim2.fromOffset(12 - slide, ly)
  an.remain.Position = UDim2.new(1, -50 + slide, 0, ly)
  local lc = SUBTLE:Lerp(WHITE, an.dk)
  if an.elapsed.TextColor3 ~= lc then an.elapsed.TextColor3, an.remain.TextColor3 = lc, lc end
  an.elapsed.TextTransparency, an.remain.TextTransparency = 1 - la, 1 - la
  local pv = ca > 0.05
  if an.ctl.Visible ~= pv then an.ctl.Visible = pv end
  if pv then
   an.ctl.Position = UDim2.new(1, -8, 0, math.floor(yc + 0.5))
   FX.set(an.fxCtl, ca)
   an.playIcon.ImageTransparency = an.ready and 0 or 0.6
   an.playScale.Scale = 0.7 + 0.3 * ca
   an.paintPlay()
  end
  local sv = open and an.ready
  if an.seek.Visible ~= sv then an.seek.Visible = sv end
  if not sv then an.hovered = false end
  if an.tileHit.Visible ~= open then an.tileHit.Visible = open end
  local mv = open and an.hovered and not an.drag and an.ready and an.absR ~= nil
  if mv then
   local mx = uis:GetMouseLocation().X
   an.marker.Position = UDim2.fromScale(an.relAt(mx), 0)
  end
  if an.marker.Visible ~= mv then an.marker.Visible = mv end
  if open and an.touchOnly and not an.drag and now - (an.lastTouch or now) > 4 then isl.collapse() end
 end
 function an.pairStep(dt, u, yc, open)
  if an.live or an.pair then
   local pg, bg = (an.pair and not open and an.ta < 0.1) and 1 or 0, an.live and 1 or 0
   an.pk = an.pk and ease(an.pk, pg, pg > an.pk and 12 or 30, dt) or pg
   an.bk = an.bk and ease(an.bk, bg, 14, dt) or bg
   if math.abs(an.pk - pg) < 0.005 then an.pk = pg end
   if math.abs(an.bk - bg) < 0.005 then an.bk = bg end
  end
  local pk, bk = an.pk or 0, an.bk or 1
  FX.set(an.fxEq, 1 - pk)
  local bk2 = bk * (an.swapK or 1)
  FX.set(an.fxBar, bk2)
  local bv = bk2 > 0.001
  if an.bar.Visible ~= bv then an.bar.Visible = bv end
  an.pairIcon.ImageColor3 = isl.themeFg()
  an.pairIcon.ImageTransparency = 1 - pk
  local wash = isl.themeBg()
  if wash ~= an.pbg then
   an.pbg = wash
   an.tileBody.Color = ColorSequence.new(wash:Lerp(Color3.new(0, 0, 0), 0.28), wash:Lerp(WHITE, 0.05))
  end
  local tv = pk > 0.001
  if an.pairText.Visible ~= tv then an.pairText.Visible = tv end
  if tv then
   local pt = an.pairText
   local ta = pk
   if isl.dock == "left" then
    if pt.Rotation ~= 90 then pt.AnchorPoint, pt.Rotation = Vector2.new(0.5, 0.5), 90 end
    local half = math.floor(pt.Size.X.Offset / 2)
    pt.Position = UDim2.fromOffset(math.floor(isl.root.Size.X.Offset / 2 + 0.5), math.floor(44 + 4 * u + half + 0.5))
    ta = pk * (1 - math.clamp(bk2, 0, 1))
   else
    if pt.Rotation ~= 0 then pt.AnchorPoint, pt.Rotation = Vector2.zero, 0 end
    pt.Position = UDim2.fromOffset(math.floor(44 + 4 * u + 0.5), math.floor(yc - 8 + 0.5))
   end
   pt.TextTransparency = 1 - ta
  end
  return pk
 end
 function an.step(dt, now)
  local k = an.k
  local mf, af = isl.musicFace, an.face
  local mv, av = k < 0.999, k > 0.001
  if mf.Visible ~= mv then mf.Visible = mv end
  if af.Visible ~= av then af.Visible = av end
  FX.set(isl.fxMusic, 1 - k)
  FX.set(an.fxFace, k)
  an.pz = ease(an.pz, (an.paused or not an.ready) and 1 or 0, 10, dt)
  if math.abs(an.pz - math.round(an.pz)) < 0.005 then an.pz = math.round(an.pz) end
  local col = isl.themeFg():Lerp(SUBTLE, an.pz)
  an.auxStep(dt, col)
  if not av then return end
  local w, h = isl.root.Size.X.Offset, isl.root.Size.Y.Offset
  local open = isl.state == "expanded" and isl.mode == "anim"
  local u, yc, by = an.barStep(dt, now, w, h, open)
  local pk = an.pairStep(dt, u, yc, open)
  local tc = WHITE:Lerp(Color3.fromRGB(150, 150, 156), an.pz * (1 - pk))
  if an.tile.BackgroundColor3 ~= tc then an.tile.BackgroundColor3 = tc end
  an.eqStep(an.tileEq, dt, an.ready and not an.paused, col, 14)
  an.fillStep(now)
  an.dropStep(dt, now, w, open, yc, by)
 end
 local CK = ColorSequenceKeypoint.new
 function isl.swift(s, dt, response, damping)
  spring(s, dt, 2 * math.pi / response, damping)
 end
 local function band(d, limit, k)
  local a = math.abs(d)
  if a < 0.01 then return 0 end
  return math.sign(d) * limit * (1 - 1 / (a * k / limit + 1))
 end
 function isl.glassStep(dt)
  for _, g in isl.glass do
   local held = g.hold == true
   g.ox.g = held and band(g.raw.X, 7, 0.16) or 0
   g.oy.g = held and band(g.raw.Y, 7, 0.16) or 0
   g.s.g = held and 90 or (g.over and 105 or 100)
   if held then
    isl.swift(g.ox, dt, 0.12, 1); isl.swift(g.oy, dt, 0.12, 1); isl.swift(g.s, dt, 0.16, 0.86)
   else
    isl.swift(g.ox, dt, 0.45, 0.72); isl.swift(g.oy, dt, 0.45, 0.72); isl.swift(g.s, dt, 0.36, 0.66)
   end
   g.lit = ease(g.lit, held and 1 or (g.over and 0.5 or 0), held and 30 or 12, dt)
   local ox, oy = math.floor(g.ox.x * 2 + 0.5) / 2, math.floor(g.oy.x * 2 + 0.5) / 2
   if ox ~= g.lx or oy ~= g.ly then
    g.lx, g.ly = ox, oy
    g.face.Position = UDim2.new(0.5, ox, 0.5, oy)
   end
   local sc = math.floor(g.s.x * 5 + 0.5) / 500
   if sc ~= g.ls then g.ls = sc; g.scale.Scale = sc end
   local bt = math.floor((0.9 - 0.06 * g.lit) * 200 + 0.5) / 200
   if bt ~= g.lb then g.lb = bt; g.face.BackgroundTransparency = bt end
  end
 end
 function isl.chipLayout(list, strip)
  local n, out = #list, {}
  if strip then
   local y0 = math.floor((154 - (n * 30 + (n - 1) * 8)) / 2 + 0.5)
   for i = 1, n do out[i] = {28, y0 + (i - 1) * 38, 30, 30} end
  elseif n == 1 then
   out[1] = {0, 0, 152, 96}
  elseif n == 2 then
   out[1], out[2] = {0, 0, 152, 44}, {0, 52, 152, 44}
  elseif n == 3 then
   out[1], out[2], out[3] = {0, 0, 72, 44}, {80, 0, 72, 44}, {0, 52, 152, 44}
  else
   for i = 1, n do out[i] = {((i - 1) % 2) * 80, ((i - 1) // 2) * 52, 72, 44} end
  end
  return out
 end
 function isl.chipStep(dt)
  local strip = isl.sideOn or isl.dock == "left"
  local mask = (isl.sideOn and 16 or 0) + (isl.dock == "left" and 32 or 0)
  for i, c in isl.chips do if c.can then mask += 2 ^ (i - 1) end end
  if mask ~= isl.chipMask then
   isl.chipMask = mask
   local list = {}
   for _, c in isl.chips do if c.can then list[#list + 1] = c end end
   local L = isl.chipLayout(list, strip)
   for i, c in list do
    local t = L[i]
    c.x.g, c.y.g, c.w.g, c.h.g = t[1], t[2], t[3], t[4]
    if not c.placed then c.x.x, c.y.x, c.w.x, c.h.x, c.placed = t[1], t[2], t[3], t[4], true end
   end
  end
  for _, c in isl.chips do
   c.a.g = c.can and 100 or 0
   isl.swift(c.a, dt, c.can and 0.34 or 0.22, 1)
   local a = math.clamp(c.a.x / 100, 0, 1)
   local vis = a > 0.02
   if c.holder.Visible ~= vis then c.holder.Visible = vis end
   if vis then
    local sc = math.floor((0.7 + 0.3 * a) * 200 + 0.5) / 200
    if sc ~= c.ls then c.ls = sc; c.scale.Scale = sc end
    isl.swift(c.x, dt, 0.42, 0.82); isl.swift(c.y, dt, 0.42, 0.82)
    isl.swift(c.w, dt, 0.42, 0.82); isl.swift(c.h, dt, 0.42, 0.82)
    local x, y = math.floor(c.x.x + 0.5), math.floor(c.y.x + 0.5)
    local w, h = math.floor(c.w.x + 0.5), math.floor(c.h.x + 0.5)
    local lk = math.floor((isl.lk or 0) * 50 + 0.5) / 50
    if c.pr.g > 0 then isl.swift(c.pr, dt, 0.1, 1) else isl.swift(c.pr, dt, 0.32, 0.7) end
    local d = math.floor(math.max(0, c.pr.x) / 100 * 2.5 * 2 + 0.5) / 2
    if x ~= c.gx or y ~= c.gy or w ~= c.gw or h ~= c.gh or lk ~= c.lk or d ~= c.gd then
     c.gx, c.gy, c.gw, c.gh, c.lk, c.gd = x, y, w, h, lk, d
     c.holder.Position = UDim2.fromOffset(x + 12 + w / 2, y + 12 + h / 2)
     c.holder.Size = UDim2.fromOffset(w + 24, h + 24)
     c.btn.Position = UDim2.fromOffset(12 + d, 12 + d)
     c.btn.Size = UDim2.fromOffset(w - d * 2, h - d * 2)
     c.icon.Position = UDim2.fromOffset(math.floor(lerp(18, w / 2, lk) + 0.5), math.floor(lerp(16, h / 2, lk) + 0.5))
     c.text.TextTransparency = math.clamp(lk * 1.6, 0, 1)
    end
    if c.on ~= c.shownOn then
     local first = c.shownOn == nil
     c.shownOn = c.on
     local t = c.tint
     local bg = c.on and t[1]:Lerp(t[2], 0.24) or t[1]
     c.text.Text = c.key == "like" and (c.on and "Liked" or "Like") or c.base
     if c.key == "like" and _G._nv_lazyFluent then _G._nv_lazyFluent(c.icon, c.on and "heart" or "heartline") end
     if first or not tween then
      c.btn.BackgroundColor3 = bg
     else
      tween(c.btn, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = bg})
      isl.pop(c.icon)
     end
    end
   end
  end
 end
 function isl.sideStep(dt)
  local sd, pg = isl.sd, isl.pg
  sd.g = isl.sideOn and 100 or 0
  pg.g = isl.page == "devices" and 100 or 0
  isl.swift(sd, dt, sd.g > 0 and 0.5 or 0.3, 0.92)
  isl.swift(pg, dt, 0.44, 0.86)
  local s = math.clamp(sd.x / 100, 0, 1)
  local p = pg.x / 100
  local pc = math.clamp(p, 0, 1)
  local k = s * (isl.sideSec.k or 0)
  local slide = math.floor(18 * (1 - s) + 0.5)
  local host, dev = isl.lyr.clip, isl.devPage
  local la, da = k * (1 - pc), k * pc
  local lv, dv = la > 0.005, da > 0.005
  if host.Visible ~= lv then host.Visible = lv end
  if dev.Visible ~= dv then dev.Visible = dv end
  if lv then
   local t = 1 - la
   FX.set(isl.fxLyr, 1 - t)
   local x = 12 + slide - math.floor(40 * p + 0.5)
   if host.Position.X.Offset ~= x then host.Position = UDim2.fromOffset(x, 8) end
  end
  if dv then
   local t = 1 - da
   FX.set(isl.fxDev, 1 - t)
   local x = slide + math.floor(40 * (1 - p) + 0.5)
   if dev.Position.X.Offset ~= x then dev.Position = UDim2.fromOffset(x, 0) end
  end
  isl.lk = isl.dock == "left" and 1 or s
  local cs = isl.cardS
  local cv = s > 0.005
  if cs.Visible ~= cv then cs.Visible = cv end
  if cv then
   local ct = 1 - 0.045 * s
   if math.abs(cs.BackgroundTransparency - ct) > 0.0005 then
    cs.BackgroundTransparency = ct
    isl.cardSRim.Transparency = 1 - s
   end
  end
 end
 function isl.topStep(dt, w)
  local T = isl.tabs
  local two = an.live == true
  T.wd.g = two and 60 or 32
  T.px.g = isl.mode == "anim" and 28 or 0
  isl.swift(T.wd, dt, 0.4, 0.8); isl.swift(T.px, dt, 0.36, 0.76)
  local wd = math.floor(T.wd.x + 0.5)
  if wd ~= T.lw then
   T.lw = wd
   T.frame.Size = UDim2.fromOffset(wd, 22)
   isl.srcLabel.Position = UDim2.fromOffset(isl.P + 6 + wd + 8, 9)
  end
  local px = math.floor(T.px.x + 0.5)
  if px ~= T.lp then T.lp = px; T.pill.Position = UDim2.fromOffset(3 + px, 3) end
  local b2 = T.list[2].btn
  if b2.Visible ~= two then b2.Visible = two end
  for i, t in T.list do
   local it = ((i == 1) == (isl.mode ~= "anim")) and 0 or 0.45
   if t.icon.ImageTransparency ~= it then t.icon.ImageTransparency = it end
  end
  local sx = math.floor(w - isl.P - 6 + 0.5)
  if isl.status.Position.X.Offset ~= sx then isl.status.Position = UDim2.fromOffset(sx, 9) end
 end
 function isl.statusStep(now)
  if now - (isl.statAt or -9) < 1 then return end
  isl.statAt = now
  local ms
  local ok, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
  if ok and tonumber(v) then ms = math.floor(tonumber(v) + 0.5) end
  if not ms then
   ok, v = pcall(function() return game:GetService("Players").LocalPlayer:GetNetworkPing() end)
   if ok and tonumber(v) then ms = math.floor(tonumber(v) * 1000 + 0.5) end
  end
  local pt = ms and (ms .. " ms") or ""
  if isl.pingText.Text ~= pt then isl.pingText.Text = pt end
  local up = math.max(0, math.floor(now - (_nvL.bootAt or isl.born)))
  local ut = up < 60 and (up .. "s") or (up < 3600 and ((up // 60) .. "m") or string.format("%dh %02dm", up // 3600, (up % 3600) // 60))
  if isl.upText.Text ~= ut then isl.upText.Text = ut end
 end
 function isl.tintStep()
  local c, p = acc.disp, isl.p or 0
  if c == isl.tintC and p == isl.tintP then return end
  isl.tintC, isl.tintP = c, p
  local h, s = c:ToHSV()
  local k = math.clamp(s * 1.6, 0, 1)
  local glow = Color3.fromHSV(h, math.min(s, 0.75), 1)
  isl.washA.BackgroundColor3, isl.washA.BackgroundTransparency = glow, 1 - 0.9 * k
  isl.washB.BackgroundColor3, isl.washB.BackgroundTransparency = glow, 1 - k
  if isl.artGlow then isl.artGlow.Transparency = 1 - 0.5 * p end
 end
 function isl.lyricSeqStep(dt)
  local col, mono = isl.lyricColor(dt)
  local h, s = col:ToHSV()
  local key = math.floor(h * 120) * 1000 + math.floor(s * 40) * 10 + math.floor(mono * 9)
  if key == isl.seqKey then return end
  isl.seqKey = key
  if mono > 0.5 or s < 0.12 then
   isl.lyricSeq = ColorSequence.new({CK(0, WHITE), CK(0.5, Color3.fromRGB(190, 190, 202)), CK(1, WHITE)})
  else
   isl.lyricSeq = ColorSequence.new({
    CK(0, Color3.fromHSV(h, math.min(s, 0.62), 1)),
    CK(0.5, Color3.fromHSV((h + 0.07) % 1, math.min(s, 0.3), 1)),
    CK(1, Color3.fromHSV((h + 0.93) % 1, math.min(s, 0.52), 1)),
   })
  end
 end
 function isl.extraStep(dt)
  local a = api()
  local sp, am = _G._nv_spotify, _G._nv_appleMusic
  local spot = a ~= nil and a.spotify ~= nil and a.spotify() == true and sp ~= nil
  local apple = a ~= nil and a.apple ~= nil and a.apple() == true and am ~= nil
  local liker = (spot and sp) or (apple and am) or nil
  if isl.dock == "left" then
   local vh = isl.sg and isl.sg.AbsoluteSize.Y or 0
   isl.fits = vh <= 0 or vh - isl.inset() >= isl.HL + isl.SHL + 28
  else
   local vw = isl.sg and isl.sg.AbsoluteSize.X or 0
   isl.fits = vw <= 0 or vw >= isl.W + isl.SW + 28
  end
  if not (spot and isl.fits) then isl.devOpen = false end
  local src = spot and "Spotify" or (apple and "Apple Music" or "Library")
  if isl.srcLabel.Text ~= src then isl.srcLabel.Text = src end
  local C = isl.chipBy
  C.like.can = liker ~= nil
  C.like.on = liker ~= nil and liker.isLiked() == true
  C.shuffle.can = a ~= nil and type(a.shuffle) == "function"
  C.shuffle.on = C.shuffle.can and a.shuffle() == true
  C.devices.can = spot and isl.fits
  C.devices.on = isl.devOpen == true
  C.library.can = true
  local st = (Q.playing and "Playing" or "Paused") .. (C.shuffle.on and "  ·  Shuffle" or "")
  if isl.stateText.Text ~= st then isl.stateText.Text = st end
  local si = Q.playing and "play" or "pause"
  if isl.stateName ~= si and _G._nv_lazyFluent then isl.stateName = si; _G._nv_lazyFluent(isl.stateIcon, si) end
  local L = isl.lyr
  local name = a and Q.name or nil
  if name ~= L.name then
   L.name = name
   isl.lyricsFill(nil)
   if name and _G._nv_lyrics then
    local t, ar = splitName(name)
    local s = a.sound()
    _G._nv_lyrics.get(ar, t, s and s.TimeLength or 0, function(data)
     if L.name == name then isl.lyricsFill(data) end
    end)
   end
  end
  local has = L.data ~= nil
  local pane = _G._nv_islandLyricsPane ~= false
  isl.page = isl.devOpen and "devices" or "lyrics"
  isl.sideOn = isl.fits and (isl.devOpen or (pane and has))
  isl.size.expanded[1] = isl.W + (isl.sideOn and isl.SW or 0)
  local lb = isl.lBadge
  local la, ls = isl.lA, isl.lS
  if not la then
   la, ls = {x = 0, v = 0, g = 0}, {x = pane and 100 or 0, v = 0, g = 0}
   isl.lA, isl.lS = la, ls
  end
  la.g, ls.g = has and 100 or 0, pane and 100 or 0
  isl.swift(la, dt, has and 0.45 or 0.25, 1)
  isl.swift(ls, dt, 0.28, 1)
  local lfa, lfk = math.clamp(la.x / 100, 0, 1), math.clamp(ls.x / 100, 0, 1)
  local lvis = lfa > 0.01
  if lb.Visible ~= lvis then lb.Visible = lvis end
  if lvis then
   local key = math.floor(lfa * 200 + 0.5) * 1000 + math.floor(lfk * 200 + 0.5)
   if key ~= isl.lKey then
    isl.lKey = key
    lb.BackgroundTransparency = 1 - lfk * lfa
    lb.TextColor3 = WHITE:Lerp(Color3.fromRGB(18, 18, 20), lfk)
    lb.TextTransparency = 1 - (1 - 0.3 * (1 - lfk)) * lfa
    isl.lStroke.Transparency = 1 - (0.5 - 0.5 * lfk) * lfa
   end
   local lx = math.floor(98 + math.min(isl.title.TextBounds.X, isl.titleW) + 7 + 0.5)
   local ly = isl.lY or 43
   if lb.Position.X.Offset ~= lx or lb.Position.Y.Offset ~= ly then lb.Position = UDim2.fromOffset(lx, ly) end
  end
  local lyr = has and L.data.synced == true and _G._nv_islandLyrics == true and isl.mode ~= "anim" and isl.dock ~= "left"
  isl.lyrOn = lyr
  if not lyr then isl.compactLine(nil) end
  isl.lyricSeqStep(dt)
  if not has then return end
  local s = a.sound()
  local raw = s and s.TimePosition or 0
  if L.t == nil or L.tName ~= L.name or raw < L.t - 1.5 then L.t = raw elseif raw > L.t then L.t = raw end
  L.tName = L.name
  local pos = L.t
  if L.data.synced then
   local at = _G._nv_lyrics.index(L.data.lines, pos + 0.2)
   if at ~= L.cur then
    if L.cur ~= -1 and at > 0 then beat.lyricKick = 1 end
    L.cur = at
   end
   if lyr then
    local cur, nxt = L.data.lines[at], L.data.lines[at + 1]
    isl.compactLine(cur and cur.text or "", L.name .. "#" .. at, cur and cur.t, nxt and nxt.t, pos + 0.2, dt)
   end
  end
  if isl.ex.a <= 0 or not L.clip.Visible then return end
  L.flow.step(dt, pos, s and s.TimeLength or 0)
 end
 function isl.layoutStep()
  local s = isl.lk or 0
  local left = isl.dock == "left"
  local q = math.floor(s * 400 + 0.5) + (left and 1000 or 0)
  local art = isl.artistShown ~= false
  if q == isl.lq and art == isl.lArt then return end
  isl.lq, isl.lArt = q, art
  local P, M = isl.P, 8
  local narrow = left and isl.LCW or 314
  local AW = math.floor(lerp(isl.AW, narrow, s) + 0.5)
  local BW = math.floor(lerp(isl.W - P * 2, narrow, s) + 0.5)
  isl.cardA.Size = UDim2.fromOffset(AW, 96)
  isl.cardB.Size = UDim2.fromOffset(BW, 50)
  isl.nowSec.Size = UDim2.fromOffset(AW, 96)
  isl.titleW = AW - 132
  if isl.artist.Visible ~= art then isl.artist.Visible = art end
  isl.artist.Size = UDim2.fromOffset(AW - 110, 14)
  isl.title.Size = UDim2.fromOffset(isl.titleW, 20)
  isl.title.Position = UDim2.fromOffset(98, art and 33 or 25)
  isl.stateText.Size = UDim2.fromOffset(AW - 126, 14)
  isl.stateText.Position = UDim2.fromOffset(114, art and 63 or 55)
  isl.stateIcon.Position = UDim2.fromOffset(104, art and 70 or 62)
  isl.lY = art and 43 or 35
  local tw = BW - 150
  isl.trackW = tw
  isl.seekSec.Size = UDim2.fromOffset(BW + M * 2, 50 + M * 2)
  isl.track.Size = UDim2.fromOffset(tw, 5)
  isl.remain.Position = UDim2.fromOffset(M + 14 + tw - 60, M + 26)
  isl.seek.Size = UDim2.fromOffset(tw + 8, 28)
  local cx = M + BW - 14
  for _, t in isl.tp do t.g.holder.Position = UDim2.fromOffset(cx + t.dx, M + 25) end
 end
 function isl.shape(dt)
  local now = os.clock()
  local closing = isl.mode == "anim" and isl.state == "compact" and now - (an.closedAt or -9) < 0.8
  local goal = (closing and now - an.closedAt < 0.05) and an.DROP or isl.goalSize()
  local gw, gh = goal[1], goal[2]
  local left = isl.dock == "left"
  if isl.state == "compact" then
   if isl.pressing then
    if left then gw, gh = gw - 2, gh - 8 else gw, gh = gw - 8, gh - 2 end
   elseif isl.peeking then
    if left then gw, gh = gw + 4, gh + 16 else gw, gh = gw + 16, gh + 4 end
   end
  end
  isl.w.g, isl.h.g = gw, gh
  local om, ze, omH, zeH = 16, 0.97, 16, 0.97
  if isl.state == "expanded" and isl.mode == "anim" then
   om, ze, omH, zeH = 15, 0.84, 18, 0.74
  elseif isl.state == "expanded" then
   om, ze, omH, zeH = 15, 0.72, 15, 0.72
  elseif isl.state == "hidden" then
   om, ze, omH, zeH = 14, 1, 14, 1
  elseif closing then
   om, ze, omH, zeH = 20, 0.92, 20, 0.92
  elseif isl.peeking or isl.pressing then
   om, ze, omH, zeH = 18, 0.62, 18, 0.62
  end
  spring(isl.w, dt, om, ze); spring(isl.h, dt, omH, zeH)
  local w, h
  if left then
   w = math.max(20, math.floor(isl.w.x + 0.5))
   h = math.max(40, 2 * math.floor(isl.h.x / 2 + 0.5))
  else
   w = math.max(40, 2 * math.floor(isl.w.x / 2 + 0.5))
   h = math.max(20, math.floor(isl.h.x + 0.5))
  end
  local vw = isl.span()
  local sep, asep = isl.sep, an.sep
  local key = isl.dock .. w .. "," .. h .. "," .. vw .. "," .. math.floor(sep * 200) .. "," .. math.floor(asep * 200) .. "," .. (isl.dx or 0) .. "," .. math.floor(isl.coverDx or 0) .. "," .. (isl.sideOn and 1 or 0)
  if key ~= isl.geo then
   isl.geo = key
   local p
   if left then
    p = math.clamp(math.min((w - isl.HC) / (isl.leftW() - isl.HC), (h - isl.HC) / (isl.HL - isl.HC)), 0, 1)
   else
    p = math.clamp((h - isl.HC) / (isl.HE - isl.HC), 0, 1)
   end
   local root = isl.root
   local len = left and h or w
   local E = isl.EDGE
   local base = left and (isl.mid() - len / 2) or (vw - len) / 2
   local rx = math.floor(base + 24 * sep - 24 * asep + (isl.dx or 0) + 0.5)
   local s1 = math.min(sep, 1)
   root.Size = UDim2.fromOffset(w, h)
   if left then
    root.Position = vw > 0 and UDim2.fromOffset(E, rx) or UDim2.new(0, E, 0.5, -h / 2)
   else
    root.Position = vw > 0 and UDim2.fromOffset(rx, E) or UDim2.new(0.5, -w / 2, 0, E)
   end
   local bs = math.floor(lerp(30, 40, s1) + 0.5)
   local bx = lerp(rx + 20, rx - 28, sep)
   local my = E + isl.HC / 2
   isl.bubble.Size = UDim2.fromOffset(bs, bs)
   isl.bubble.Position = isl.at(math.floor(bx - bs / 2 + 0.5), math.floor(my - bs / 2 + 0.5))
   local abs = math.floor(lerp(30, 40, math.min(asep, 1)) + 0.5)
   local abx = lerp(rx + len - 20, rx + len + 28, asep)
   an.aux.Size = UDim2.fromOffset(abs, abs)
   an.aux.Position = isl.at(math.floor(abx - abs / 2 + 0.5), math.floor(my - abs / 2 + 0.5))
   local p0 = p
   local cs0 = lerp(28, 72, p0)
   local cx0, cy0
   if left then
    cx0 = rx + lerp(6, 48 + isl.DY, p0) + cs0 / 2
    cy0 = E + lerp((math.min(w, isl.HC + 4) - cs0) / 2, isl.P + 12, p0) + cs0 / 2
   else
    cx0 = rx + lerp(6, isl.P + 12, p0) + cs0 / 2
    cy0 = E + lerp((h - cs0) / 2, 48, p0) + cs0 / 2
   end
   local se = s1 * s1 * (3 - 2 * s1)
   local as = lerp(cs0, 30, se)
   local ax, ay = lerp(cx0, bx, se), lerp(cy0, my, se)
   isl.art.Size = UDim2.fromOffset(math.floor(as + 0.5), math.floor(as + 0.5))
   isl.art.Position = isl.at(math.floor(ax - as / 2 + 0.5), math.floor(ay - as / 2 + 0.5))
   isl.artCorner.CornerRadius = UDim.new(0, math.floor(lerp(lerp(cs0 / 2, 12, p0), as / 2, se) + 0.5))
   local split = sep > 0.002
   isl.art.Visible = split
   isl.cover.Visible = not split
   isl.wave.Visible = sep < 0.05 and p < (left and 0.22 or 0.6)
   isl.lineGroup.Position = UDim2.fromOffset(math.floor(lerp(44, 14, s1) + 0.5), 0)
   isl.lineGroup.Size = UDim2.new(1, -math.floor(lerp(60, 28, s1) + 0.5), 0, isl.HC)
   local thick = left and math.min(w, h) or h
   isl.corner.CornerRadius = UDim.new(0, math.floor(math.min(thick / 2, lerp(20, 30, p)) + 0.5))
   isl.outlineCorner.CornerRadius = isl.corner.CornerRadius
   local carry = isl.coverDx or 0
   local round = math.clamp(math.abs(carry) / 12, 0, 1)
   local cs = math.floor(lerp(28, 72, p) + 5 * round + 0.5)
   isl.cover.Size = UDim2.fromOffset(cs, cs)
   if left then
    local cx = math.floor(lerp((math.min(w, isl.HC + 4) - cs) / 2, isl.P + 12, p) + 0.5)
    local cy = math.floor(lerp(6, 48 + isl.DY, p) + carry - 2.5 * round + 0.5)
    isl.cover.Position = UDim2.fromOffset(cx, cy)
    isl.wave.AnchorPoint, isl.wave.Rotation = Vector2.new(0.5, 0.5), 0
    isl.wave.Position = UDim2.fromOffset(math.floor(math.min(w, isl.HC + 4) / 2 + 0.5), h - 20)
   else
    local pad = math.floor(lerp(6, isl.P + 12, p) + carry - 2.5 * round + 0.5)
    local cy = math.floor(lerp((h - cs) / 2, 48, p) + 0.5)
    isl.cover.Position = UDim2.fromOffset(pad, cy)
    if isl.wave.AnchorPoint ~= Vector2.new(1, 0.5) then isl.wave.AnchorPoint, isl.wave.Rotation = Vector2.new(1, 0.5), 0 end
    isl.wave.Position = UDim2.fromOffset(math.floor(lerp(w - 14, isl.P + isl.AW - 14, p) + 0.5), math.floor(lerp(h / 2, 54, p) + 0.5))
   end
   isl.coverCorner.CornerRadius = UDim.new(0, math.floor(lerp(lerp(cs / 2, 12, p), cs / 2, round) + 0.5))
   isl.p = p
  end
 end
 local function sheet(f, g, a, y)
  local v = a > 0.001
  if f.Visible ~= v then f.Visible = v end
  FX.set(g, a)
  if not v then return end
  if f.Position.Y.Offset ~= y then f.Position = UDim2.fromOffset(0, y) end
 end
 function isl.paintShadow()
  local a, g = isl.a or 0, 1 - 0.8 * (isl.glassK or 0)
  if isl.shadow then pcall(function() isl.shadow.Transparency = _G._nv_glowT(isl.shadow, 1 - 0.5 * a * g) end) end
  if isl.contact then pcall(function() isl.contact.Transparency = _G._nv_glowT(isl.contact, 1 - 0.38 * a * g) end) end
 end
 function isl.fadeStep(dt, now)
  local ex = isl.ex
  if not (ex.goal == 1 and now - ex.at < 0.08) and ex.a ~= ex.goal then
   ex.a = ease(ex.a, ex.goal, ex.goal == 1 and 11 or 28, dt)
   if math.abs(ex.a - ex.goal) < 0.01 then ex.a = ex.goal end
  end
  local y = math.floor(-6 * (1 - ex.a) + 0.5) + (isl.dock == "left" and isl.DY or 0)
  local a = ex.a * (1 - an.k)
  local gk = math.floor(ex.a * 40 + 0.5) / 40
  local clear = _G._nv_glassBlur ~= false
  if gk ~= isl.glassK or clear ~= isl.glassClear then
   isl.glassK, isl.glassClear = gk, clear
   local m = (clear and 0.42 or 0.24) * gk
   isl.glassGrad.Transparency = gk <= 0 and NumberSequence.new(0) or NumberSequence.new({
     NK(0, 0), NK(0.55, 0), NK(0.62, 0.14 * m), NK(0.7, 0.5 * m), NK(0.78, 0.86 * m), NK(0.85, m), NK(1, m),
   })
   isl.paintShadow()
  end
  sheet(isl.player, isl.fxPlayer, a, y)
  sheet(isl.back, isl.fxBack, a, y)
  if ex.at ~= isl.secAt then
   isl.secAt = ex.at
   for _, s in isl.sections do s.k0 = s.k end
  end
  local open = ex.goal == 1
  local live = isl.player.Visible
  for _, s in isl.sections do
   local k
   if open then
    k = s.k0 + (1 - s.k0) * quart((now - ex.at - s.delay) / 0.36)
   else
    k = math.min(s.k, ex.a)
   end
   s.k = k
   local g = s.g
   if g and live then
    local rise = math.floor(12 * (1 - k) * 2 + 0.5) / 2
    if rise ~= s.rise then s.rise = rise; g.Position = UDim2.fromOffset(s.x, s.y + rise) end
   end
  end
 end
 function isl.progress(dt)
  local a = api()
  local s = a and a.sound()
  local pos, len = 0, 0
  if s and Q.idx > 0 then len = s.TimeLength or 0; pos = s.TimePosition or 0 end
  local rel = len > 0 and math.clamp(pos / len, 0, 1) or 0
  if isl.drag then rel = isl.dragRel; pos = rel * len end
  isl.fill.Size = UDim2.fromScale(rel, 1)
  local e, r = fmt(pos), "-" .. fmt(len - pos)
  if isl.elapsed.Text ~= e then isl.elapsed.Text = e end
  if isl.remain.Text ~= r then isl.remain.Text = r end
 end
 function isl.waveStep(dt)
  isl.barAcc += dt
  if isl.barAcc >= 0.09 then
   isl.barAcc = 0
   for _, b in isl.bars do
    local r = 0.45 + 0.55 * math.random()
    b.goal = Q.playing and math.clamp(0.1 + beat.level * 0.45 * r + beat.value * 0.6 * b.w * r, 0, 1) or 0
   end
  end
  local col = isl.themeFg()
  local paint = isl.barCol ~= col
  isl.barCol = col
  local hide = math.max(isl.lineGroup.Visible and 1 - isl.ex.a or 0, math.clamp((isl.p or 0) * (isl.dock == "left" and 5 or 1.6), 0, 1), isl.noWave and 1 or 0)
  isl.waveHide = ease(isl.waveHide or 0, hide, 14, dt)
  if math.abs(isl.waveHide - hide) < 0.01 then isl.waveHide = hide end
  local fade = isl.waveHide
  for _, b in isl.bars do
   b.cur = ease(b.cur, b.goal, b.goal > b.cur and 26 or 9, dt)
   local h = math.floor(3 + 15 * b.cur + 0.5)
   if b.h ~= h then b.h = h; b.f.Size = UDim2.fromOffset(2, h) end
   if paint then b.f.BackgroundColor3 = col end
   if b.f.BackgroundTransparency ~= fade then b.f.BackgroundTransparency = fade end
  end
 end
 function isl.themeBg()
  local h, s = isl.themeFg():ToHSV()
  return Color3.fromHSV(h, math.min(s, 0.75), 0.24)
 end
 function isl.themeFg()
  local c = _G._nv_themeColor
  if typeof(c) ~= "Color3" then return WHITE end
  local h, s, v = c:ToHSV()
  return Color3.fromHSV(h, math.min(s, 0.72), math.max(v, 0.9))
 end
 function isl.dockLayout()
  local left = isl.dock == "left"
  local P = isl.P
  local gx = left and (P + isl.LCW - 30) or (P + isl.AW - 4)
  local rec = isl.gridRec
  if rec then
   rec.x, rec.rise = gx, -1
   isl.grid.Position = UDim2.fromOffset(gx, rec.y)
  end
  local sx, sy, sw = isl.SX, 36, isl.SWW
  if left then sx, sy, sw = P, 198, isl.leftW() - P * 2 end
  isl.side.Position, isl.side.Size = UDim2.fromOffset(sx, sy), UDim2.fromOffset(sw, 154)
  isl.cardS.Position, isl.cardS.Size = UDim2.fromOffset(sx, sy), UDim2.fromOffset(sw, 154)
  isl.lyr.clip.Size = UDim2.fromOffset(sw - 24, 138)
  isl.devPage.Size = UDim2.fromOffset(sw, 154)
  isl.devHead.Size = UDim2.fromOffset(sw - 62, 20)
  isl.devs.Size = UDim2.fromOffset(sw - 24, 100)
  local fw, fh = isl.W + isl.SW, isl.HE
  if left then fw, fh = isl.leftW(), isl.HL + isl.SHL end
  isl.back.Size, isl.player.Size = UDim2.fromOffset(fw, fh), UDim2.fromOffset(fw, fh)
  isl.lq, isl.chipMask, isl.geo = nil, nil, ""
 end
 function isl.dockStep()
  local d = _G._nv_islandDock == "left" and "left" or "top"
  if d == isl.dock then return end
  isl.dock = d
  isl.dockLayout()
  if d == "left" then isl.size.compact[1], isl.lineKey = 212, nil end
  if not isl.on then return end
  local g = isl.goalSize()
  isl.w.x, isl.h.x = g[1], g[2]
  isl.w.v, isl.h.v, isl.a = 0, 0, 0
  FX.set(isl.fxRoot, 0)
  isl.paintShadow()
 end
 function isl.step(dt)
  local now = os.clock()
  an.pick(now, dt)
  if Q.active() or an.live or an.pair then isl.keepUntil = math.max(isl.keepUntil, now + 1.5) end
  local want = now < isl.keepUntil or (isl.state == "expanded" and ((Q.name or Q.lastName) ~= nil or an.live))
  if want and isl.state == "hidden" then
   if not isl.on then
    isl.on = true; isl.root.Visible = true
    local hw, hh = isl.flip(120, 36)
    if isl.dock == "left" then hw, hh = 36, isl.CL - 8 end
    isl.w.x, isl.w.v, isl.h.x, isl.h.v, isl.a, isl.geo = hw, 0, hh, 0, 0, ""
   end
   isl.state = "compact"
  elseif not want and isl.state ~= "hidden" then
   isl.collapse("hidden"); isl.drag = false
  end
  if not isl.on then return end
  local goal = want and 1 or 0
  local a = ease(isl.a, goal, want and 10 or 8, dt)
  if math.abs(a - goal) < 0.01 then a = goal end
  if a ~= isl.a then
   isl.a = a
   FX.set(isl.fxRoot, a)
   isl.paintShadow()
  end
  if not want and isl.a < 0.01 then
   isl.on = false; isl.root.Visible = false; isl.player.Visible = false; isl.bubble.Visible = false; isl.art.Visible = false
   isl.ex.a, isl.ex.goal, isl.a, isl.geo = 0, 0, 0, ""
   isl.sp, isl.sep = nil, 0
   FX.set(isl.fxPlayer, 0)
   isl.back.Visible = false
   FX.set(isl.fxBack, 0)
   an.aux.Visible = false
   an.ap.x, an.ap.v, an.sep = 0, 0, 0
   an.du.x, an.du.v, an.wasOpen, an.ta, an.ca = 0, 0, false, 0, 0
   an.pk, an.bk = nil, nil
   return
  end
  isl.hover(now)
  isl.sp = isl.sp or {x = 0, v = 0, g = 0}
  local bar = _G._nv_islandBar
  isl.sp.g = (isl.lyrOn and isl.state == "compact" and isl.cover.Image ~= "" and not isl.rowOn and not (bar and bar.covers and bar.covers())) and 1 or 0
  spring(isl.sp, dt, isl.sp.g == 1 and 13 or 20, isl.sp.g == 1 and 0.62 or 1)
  isl.sep = math.max(0, isl.sp.x)
  isl.shape(dt)
  local bv = isl.sep > 0.01
  if isl.bubble.Visible ~= bv then isl.bubble.Visible = bv end
  if bv then
   isl.bubble.BackgroundTransparency = 1 - math.clamp((isl.sep - 0.2) / 0.4, 0, 1) * isl.a
   isl.art.ImageTransparency = 1 - isl.a * (1 - an.k)
   if isl.art.Image ~= isl.cover.Image then isl.art.Image = isl.cover.Image end
  end
  isl.fadeStep(dt, now)
  local name = Q.name or Q.lastName
  if isl.text ~= name and Q.name then isl.text = name; isl.paintText() end
  local art = Q.asset
  if art and isl.cover.Image ~= art then
   isl.cover.Image = art; isl.mark.Visible = false; isl.coverGrad.Enabled = false; isl.cover.BackgroundTransparency = 1
  elseif not art and Q.name and isl.cover.Image ~= "" then
   isl.cover.Image = ""; isl.mark.Visible = true; isl.coverGrad.Enabled = true; isl.cover.BackgroundTransparency = 0
  end
  isl.blurStep(dt)
  isl.waveStep(dt)
  pcall(isl.extraStep, dt)
  if isl.ex.a > 0 then
   isl.progress(dt); isl.paintPlay()
   isl.glassStep(dt); isl.sideStep(dt); isl.layoutStep(); isl.chipStep(dt)
   isl.topStep(dt, isl.root.Size.X.Offset); isl.statusStep(now); isl.tintStep()
  end
  an.step(dt, now)
 end

 local EMPTY = {}
 local br = {list = EMPTY, found = {}}
 function br.card(tab, name)
  local d = _G._nv_decks and _G._nv_decks[tab]
  if type(d) ~= "table" then return nil end
  for _, c in d do
   if typeof(c) == "Instance" and c.Name == name and c.Parent then return c end
  end
  return nil
 end
 function br.find(tab)
  local have = br.found[tab]
  if have and have[1] and have[1].obj.Parent then return have end
  local out = {}
  local card = br.card(tab, "NowPlaying")
  if card and tab == 1 then
   for _, k in card:GetChildren() do
    if k:IsA("ImageLabel") and k:FindFirstChildOfClass("UICorner") and k.Size.X.Offset >= 40 and k.Size.X.Offset <= 90
     and k.Size.X.Offset == k.Size.Y.Offset then
     out[#out + 1] = {obj = k, amt = 0.03}
     break
    end
   end
  elseif card and tab == 4 then
   local sleeve = card:FindFirstChild("Sleeve")
   if sleeve then out[#out + 1] = {obj = sleeve, amt = 0.025} end
   for _, n in {"Vinyl", "VinylSheen"} do
    local k = card:FindFirstChild(n)
    if k then out[#out + 1] = {obj = k, amt = 0.02} end
   end
  end
  if #out == 0 then return nil end
  br.found[tab] = out
  return out
 end
 function br.restore(list)
  for _, e in list do
   if e.size and e.obj.Parent then
    if e.obj.Size == e.last then e.obj.Size = e.size end
    if e.pos and e.obj.Position == e.lastPos then e.obj.Position = e.pos end
   end
   e.size, e.pos, e.last, e.lastPos = nil, nil, nil, nil
  end
 end
 local function far(a, b)
  return math.abs(a.X.Offset - b.X.Offset) > math.max(3, math.abs(b.X.Offset) * 0.045)
   or math.abs(a.Y.Offset - b.Y.Offset) > math.max(3, math.abs(b.Y.Offset) * 0.045)
   or a.X.Scale ~= b.X.Scale or a.Y.Scale ~= b.Y.Scale
 end
 function br.apply(list, b)
  for _, e in list do
   local o = e.obj
   if not e.size or far(o.Size, e.size) then e.size = o.Size end
   local centred = o.AnchorPoint.X == 0.5 and o.AnchorPoint.Y == 0.5
   if not centred and (not e.pos or (o.Position ~= e.lastPos and far(o.Position, e.pos))) then e.pos = o.Position end
   local k = 1 + e.amt * b
   local w, h = e.size.X.Offset, e.size.Y.Offset
   local ns = UDim2.new(e.size.X.Scale, w * k, e.size.Y.Scale, h * k)
   if o.Size ~= ns then o.Size = ns end
   e.last = ns
   if not centred then
    local np = UDim2.new(e.pos.X.Scale, e.pos.X.Offset - w * (k - 1) / 2, e.pos.Y.Scale, e.pos.Y.Offset - h * (k - 1) / 2)
    if o.Position ~= np then o.Position = np end
    e.lastPos = np
   end
  end
 end
 function br.step(open)
  local deck = _G._nv_deckMode and _G._nv_deckMode() or 0
  local list = (open and Q.asset and Q.playing and (deck == 1 or deck == 4)) and br.find(deck) or nil
  if list ~= br.list then
   br.restore(br.list)
   br.list = list or EMPTY
  end
  if list then br.apply(list, beat.value) end
 end

 local conn
 local function stop()
  if conn then conn:Disconnect(); conn = nil end
  pcall(an.release)
  pcall(cards.stop)
  for _, c in conns do pcall(function() c:Disconnect() end) end
  table.clear(conns)
  pcall(br.restore, br.list)
  beat.value = 0
  Q.asset = nil
  if acc.tinted and _G._nv_setTint then pcall(_G._nv_setTint, nil) end
  acc.tinted, acc.target = false, nil
  if acc.shade and acc.shade.Parent then pcall(function() acc.shade.BackgroundColor3 = acc.shadeBase end) end
  if isl.sg then pcall(function() isl.sg:Destroy() end); isl.sg = nil end
  if _G._nv_beat == Q.beatFn then _G._nv_beat = function() return 0 end end
  if _G._nv_coverAsset == Q.coverFn then _G._nv_coverAsset = function() return nil end end
  if _G._nv_accent == Q.accentFn then _G._nv_accent = function() return nil end end
  if _G._nv_islandBottom == isl.bottomFn then _G._nv_islandBottom = nil end
 end
 local function frame(dt)
  isl.dockStep()
  local open = dock.Visible and dock:GetAttribute("Expanded") == true
  local order = (isl.dock == "left" and open) and 54 or 59
  if isl.sg.DisplayOrder ~= order then isl.sg.DisplayOrder = order end
  Q.menuA = ease(Q.menuA, open and 1 or 0, open and 5 or 8, dt)
  if Q.menuA < 0.002 then Q.menuA = 0 end
  Q.acc += dt
  if Q.acc >= ((isl.on or open) and 0.25 or 0.5) then
   Q.acc = 0
   Q.poll()
   if Q.asset then wash.setCover(Q.asset) end
   acc.check()
  end
  acc.step(dt)
  an.poll(os.clock())
  if not (open or Q.menuA > 0 or wash.visible or isl.on or Q.active() or an.live or an.pair) then
   if beat.value ~= 0 then beat.value, beat.fast, beat.level = 0, 0, 0 end
   if br.list ~= EMPTY then br.restore(br.list); br.list = EMPTY end
   return
  end
  Q.t += dt
  beat.step(dt)
  wash.step(dt)
  isl.step(dt)
 end
 conn = game:GetService("RunService").RenderStepped:Connect(function(dt)
  if gui.Parent then Q.seen = true elseif Q.seen then stop(); return else return end
  local ok, err = pcall(frame, dt)
  local okCards, errCards = pcall(cards.step, dt)
  if not okCards and not Q.warnedCards then Q.warnedCards = true; warn("Yunk island cards: " .. tostring(errCards)) end
  local okFx, errFx = pcall(FX.step)
  if ok then ok, err = okFx, errFx end
  if not ok and not Q.warned then Q.warned = true; warn("Yunk music fx: " .. tostring(err)) end
 end)
 gui.Destroying:Connect(stop)
end
