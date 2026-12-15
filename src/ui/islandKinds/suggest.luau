return function(Cards, env)
 local createInstance, an = env.createInstance, env.an
 local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
 local WHITE = Color3.new(1, 1, 1)
 local SUBTLE = Color3.fromRGB(168, 162, 180)
 local BODY = Color3.fromRGB(212, 207, 220)
 local GLOW = {Color3.fromRGB(245, 197, 66), Color3.fromRGB(205, 210, 220), Color3.fromRGB(214, 142, 82)}
 local MARK = {key = Color3.fromRGB(245, 197, 66), open = Color3.fromRGB(72, 214, 140), verified = Color3.fromRGB(64, 186, 255)}
 local W, PAD, COVER = 330, 14, 176
 local THUMB_Y, THUMB_H, THUMB_SMALL = COVER + 12, 64, 50
 local function heightFor(n)
  local runY = (n > 1 and THUMB_Y + THUMB_H + 14 or COVER + 14) + 19
  return runY + 19 + PAD, runY
 end
 local P = {h = nil, open = false, mid = 1, list = {}, total = 0, name = "this game", armed = false, ui = nil, swap = 1}

 local function unit(v) return math.clamp(v, 0, 1) end
 local function approach(cur, goal, rate, dt) return cur + (goal - cur) * (1 - math.exp(-rate * dt)) end
 local function round(obj, r)
  createInstance("UICorner", { Parent = obj, CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) })
 end
 local function text(parent, value, font, size, color, props)
  local l = createInstance("TextLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = font,
    TextSize = size,
    TextColor3 = color,
    Text = value,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 12,
  })
  l:SetAttribute("NvNoTone", true)
  for k, v in props or {} do l[k] = v end
  return l
 end
 local function icon(parent, key, size, color, props)
  local i = createInstance("ImageLabel", {
    Parent = parent,
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(size, size),
    ImageColor3 = color,
    ScaleType = Enum.ScaleType.Fit,
    ZIndex = 13,
  })
  i:SetAttribute("NvNoTone", true)
  if _G._nv_lazyFluent then _G._nv_lazyFluent(i, key) end
  for k, v in props or {} do i[k] = v end
  return i
 end
 local function hrow(parent, gap, props)
  local f = createInstance("Frame", {
    Parent = parent,
    AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1,
    ZIndex = 12,
  })
  createInstance("UIListLayout", {
    Parent = f,
    FillDirection = Enum.FillDirection.Horizontal,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, gap),
  })
  for k, v in props or {} do f[k] = v end
  return f
 end
 local function glass(parent, name, w, h, onTap)
  local b = an.glass(parent, name, math.floor(h / 2), 12)
  b.AnchorPoint = Vector2.new(0.5, 0.5)
  b.Size = UDim2.fromOffset(w, h)
  b.Activated:Connect(onTap)
  if _G._nv_pressable then pcall(_G._nv_pressable, b, 0.94) end
  return b
 end
 local function artFor(s)
  if s._art then return s._art end
  return "rbxthumb://type=Asset&id=" .. game.PlaceId .. "&w=768&h=432"
 end
 local function current() return P.list[P.mid] end
 local function lerp(a, b, k) return a + (b - a) * k end

 local function colorOf(i) return GLOW[i] or GLOW[3] end
 local paint

 local function finish()
  if P.h and P.h.alive then P.h:close() end
 end
 local function pick(i)
  if i == P.mid or not P.list[i] then return end
  P.mid = i
  P.armed = false
  paint(true)
 end

 local function build(stage)
  if P.ui and P.ui.root.Parent then return P.ui end
  local ui = {}
  ui.root = createInstance("CanvasGroup", {
    Parent = stage,
    Name = "Cover",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    GroupTransparency = 1,
    ZIndex = 11,
  })
  ui.root:SetAttribute("NvFxSkip", true)
  round(ui.root, 32)
  ui.cover = createInstance("Frame", {
    Parent = ui.root,
    Size = UDim2.new(1, 0, 0, COVER),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 12,
  })
  ui.arts = {}
  for n = 1, 2 do
   local a = createInstance("ImageLabel", {
     Parent = ui.cover,
     BackgroundTransparency = 1,
     Size = UDim2.fromScale(1, 1),
     ScaleType = Enum.ScaleType.Crop,
     ImageTransparency = 1,
     ZIndex = 12 + n,
   })
   createInstance("UIGradient", {
     Parent = a,
     Rotation = 90,
     Transparency = NumberSequence.new({
      NumberSequenceKeypoint.new(0, 0),
      NumberSequenceKeypoint.new(0.3, 0.02),
      NumberSequenceKeypoint.new(0.5, 0.14),
      NumberSequenceKeypoint.new(0.65, 0.36),
      NumberSequenceKeypoint.new(0.76, 0.7),
      NumberSequenceKeypoint.new(0.86, 0.94),
      NumberSequenceKeypoint.new(0.93, 1),
      NumberSequenceKeypoint.new(1, 1),
     }),
   })
   ui.arts[n] = a
  end
  ui.badge = hrow(ui.cover, 5, {Position = UDim2.fromOffset(PAD, PAD), Size = UDim2.fromOffset(0, 24), BackgroundTransparency = 0.25, BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 15})
  round(ui.badge)
  createInstance("UIPadding", { Parent = ui.badge, PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 10) })
  icon(ui.badge, "trophy", 12, GLOW[1], {LayoutOrder = 1, ZIndex = 16})
  text(ui.badge, "Top pick", BOLD, 11, GLOW[1], {LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), TextTruncate = Enum.TextTruncate.None, ZIndex = 16})
  ui.title = text(ui.root, "", BOLD, 16, WHITE, {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, COVER - 44),
    Size = UDim2.new(1, -PAD * 4, 0, 20),
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 15,
  })
  ui.info = hrow(ui.root, 6, {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, COVER - 20), Size = UDim2.fromOffset(0, 16), ZIndex = 15})
  ui.by = text(ui.info, "", MEDIUM, 11, SUBTLE, {LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), TextTruncate = Enum.TextTruncate.None, ZIndex = 15})
  ui.keyMark = icon(ui.info, "lockopen", 12, MARK.open, {LayoutOrder = 2, ZIndex = 15})
  ui.keyText = text(ui.info, "", MEDIUM, 11, SUBTLE, {LayoutOrder = 3, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), TextTruncate = Enum.TextTruncate.None, ZIndex = 15})
  ui.verMark = icon(ui.info, "verified", 13, MARK.verified, {LayoutOrder = 4, ZIndex = 15})
  ui.autoMark = icon(ui.info, "pin", 12, GLOW[1], {LayoutOrder = 5, ZIndex = 15})
  ui.autoText = text(ui.info, "Runs on join", MEDIUM, 11, GLOW[1], {LayoutOrder = 6, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), TextTruncate = Enum.TextTruncate.None, ZIndex = 15})
  ui.thumbs = {}
  local tw = math.floor((W - PAD * 2 - 16) / 3)
  for i = 1, 3 do
   local t = createInstance("ImageButton", {
     Parent = ui.root,
     Name = "Thumb" .. i,
     AutoButtonColor = false,
     AnchorPoint = Vector2.new(0, 1),
     BackgroundColor3 = Color3.fromRGB(36, 30, 46),
     BorderSizePixel = 0,
     Position = UDim2.fromOffset(PAD + (i - 1) * (tw + 8), THUMB_Y + THUMB_H),
     Size = UDim2.fromOffset(tw, THUMB_SMALL),
     ScaleType = Enum.ScaleType.Crop,
     ClipsDescendants = true,
     ZIndex = 13,
   })
   round(t, 12)
   local fade = createInstance("Frame", {Parent = t, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 14})
   createInstance("UIGradient", {Parent = fade, Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.2)})})
   round(fade, 12)
   local dim = createInstance("Frame", {Parent = t, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.6, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 15})
   round(dim, 12)
   local name = text(t, "", BOLD, 10, WHITE, {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -5), Size = UDim2.new(1, -16, 0, 14), ZIndex = 16})
   local cup = createInstance("Frame", {Parent = t, Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 16})
   round(cup)
   icon(cup, "trophy", 11, GLOW[1], {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 17})
   t.Activated:Connect(function() pick(i) end)
   if _G._nv_pressable then pcall(_G._nv_pressable, t, 0.95) end
   ui.thumbs[i] = {button = t, dim = dim, name = name, cup = cup, on = 0}
  end
  local RUN_W = W - PAD * 2 - 46
  ui.pin = glass(ui.root, "Always", 38, 38, function()
   local s = current()
   if not (s and _G._nv_suggest) then return end
   if s.paid == true then _G._nv_suggest.openLink(s, "discord") return end
   _G._nv_suggest.toggleAuto(s)
   paint(false)
  end)
  ui.pinFill = createInstance("Frame", {Parent = ui.pin, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = GLOW[1], BorderSizePixel = 0, Visible = false, ZIndex = 13})
  round(ui.pinFill)
  ui.pinIcon = icon(ui.pin, "pin", 14, WHITE, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 14})
  ui.run = glass(ui.root, "Run", RUN_W, 38, function()
   local s = current()
   if not s then return end
   if s.paid == true then
    if _G._nv_suggest then _G._nv_suggest.openLink(s, "buy") end
    return
   end
   if P.armed then
    finish()
    if _G._nv_suggest then _G._nv_suggest.run(s) end
   else
    P.armed = true
    paint(false)
   end
  end)
  ui.run.AnchorPoint = Vector2.new(0, 0.5)
  local row = hrow(ui.run, 7, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 38), ZIndex = 13})
  ui.runIcon = icon(row, "play", 13, GLOW[1], {LayoutOrder = 1})
  ui.runText = text(row, "Run", BOLD, 13, WHITE, {LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 38), TextTruncate = Enum.TextTruncate.None, ZIndex = 13})
  P.ui = ui
  return ui
 end

 local function markOf(s)
  if s.paid == true then return "money", MARK.key, "Paid" end
  if s.keyless == false then return "key", MARK.key, "Key system" end
  return "lockopen", MARK.open, "Keyless"
 end

 paint = function(fresh)
  local ui, s = P.ui, current()
  if not (ui and s) then return end
  local glow = colorOf(P.mid)
  local n = #P.list
  local _, runY = heightFor(n)
  ui.run.Position = UDim2.fromOffset(PAD, runY)
  ui.pin.Position = UDim2.new(1, -PAD - 19, 0, runY)
  ui.title.Text = tostring(s.title or s.id)
  local dev = type(s.dev) == "string" and s.dev ~= "" and s.dev or nil
  ui.by.Text = dev and ("by " .. dev) or ""
  ui.by.Visible = dev ~= nil
  local key, color, label = markOf(s)
  if _G._nv_lazyFluent then _G._nv_lazyFluent(ui.keyMark, key) end
  ui.keyMark.ImageColor3 = color
  ui.keyText.Text = label
  ui.verMark.Visible = s.tier == "featured" or s.tier == "verified"
  ui.badge.Visible = s.tier == "featured"
  for i, t in ui.thumbs do
   local item = n > 1 and P.list[i] or nil
   t.button.Visible = item ~= nil
   if item then
    if t.button.Image == "" or fresh then t.button.Image = artFor(item) end
    t.name.Text = tostring(item.title or item.id)
    t.cup.Visible = item.tier == "featured"
   end
  end
  local paid = s.paid == true
  ui.runIcon.ImageColor3 = glow
  if _G._nv_lazyFluent then
   _G._nv_lazyFluent(ui.runIcon, paid and "cart" or "play")
   _G._nv_lazyFluent(ui.pinIcon, paid and "discord" or "pin")
  end
  ui.pin.Visible = not paid or type(s.discord) == "string"
  if paid then
   ui.runText.Text = (s.buy or s.discord) and "Get it" or "Paid script"
  elseif P.armed then
   ui.runText.Text = "Tap again to execute"
  else
   ui.runText.Text = "Execute"
  end
  local auto = not paid and _G._nv_suggest and _G._nv_suggest.autoId and _G._nv_suggest.autoId() == s.id
  ui.pinFill.Visible = auto == true
  ui.pinIcon.ImageColor3 = auto and Color3.fromRGB(28, 22, 8) or WHITE
  ui.autoMark.Visible = auto == true
  ui.autoText.Visible = auto == true
  if fresh then
   P.swap = P.swap == 1 and 2 or 1
   local front, back = ui.arts[P.swap], ui.arts[P.swap == 1 and 2 or 1]
   front.Image = artFor(s)
   front.ZIndex, back.ZIndex = 14, 13
   P.fadeIn, P.fadeOut, P.slide = front, back, 1
  end
 end

 local outside
 local function collapse()
  if not (P.h and P.h.alive) then return end
  P.open, P.armed = false, false
  P.h:set({icon = "trophy", tint = GLOW[1], title = "Suggested scripts", sub = "Tap to open them again"})
  P.h:setHold(8)
 end
 local function expand()
  if not (P.h and P.h.alive) then return end
  P.open, P.armed, P.openedAt = true, false, os.clock()
  if outside then outside:Disconnect() end
  outside = game:GetService("UserInputService").InputBegan:Connect(function(input)
   if not P.open or os.clock() - (P.openedAt or 0) < 1.5 then return end
   local kind = input.UserInputType
   if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
   task.defer(function()
    if P.open and not Cards.pointerOver(4) then collapse() end
   end)
  end)
  build(P.h.stage)
  paint(true)
  P.h:setHold(nil)
  P.h:set({stage = {w = W, h = P.H, radius = 32}})
 end
 local function tap()
  if Cards.sinceShown() < 0.3 then return end
  if not P.open then expand() end
 end

 local function frame(w, h, dt)
  local ui = P.ui
  if not ui then return end
  local H = P.H or heightFor(#P.list)
  local k = P.open and unit((w - 180) / (W - 180)) * unit((h - 80) / (H - 80)) or 0
  ui.root.GroupTransparency = 1 - k * k
  if not P.open then return end
  if P.fadeIn then P.fadeIn.ImageTransparency = approach(P.fadeIn.ImageTransparency, 0, 10, dt) end
  if P.fadeOut then P.fadeOut.ImageTransparency = approach(P.fadeOut.ImageTransparency, 1, 10, dt) end
  P.slide = approach(P.slide or 0, 0, 12, dt)
  ui.title.Position = UDim2.new(0.5, P.slide * 10, 0, COVER - 44)
  ui.title.TextTransparency = P.slide
  for i, t in ui.thumbs do
   t.on = approach(t.on, i == P.mid and 1 or 0, 14, dt)
   t.button.Size = UDim2.fromOffset(t.button.Size.X.Offset, math.floor(lerp(THUMB_SMALL, THUMB_H, t.on) + 0.5))
   t.dim.BackgroundTransparency = lerp(0.6, 1, t.on)
  end
 end

 function P.show(name, list, total)
  if P.h and P.h.alive then P.h:close() end
  P.name, P.mid, P.armed, P.open = name or "this game", 1, false, false
  P.list = {}
  for i = 1, math.min(3, #list) do P.list[i] = list[i] end
  P.total = total or #list
  P.H = heightFor(#P.list)
  if P.ui then P.ui.root.GroupTransparency = 1 end
  local h = Cards.open("suggest", {
    hold = 10,
    priority = 72,
    stage = true,
    view = {stage = {w = W, h = P.H, radius = 32}},
    tap = tap,
    frame = frame,
    closed = function()
     P.open = false
     if outside then outside:Disconnect() outside = nil end
     if P.ui then P.ui.root.GroupTransparency = 1 end
    end,
  })
  if not h.alive then return false end
  P.h = h
  expand()
  Cards.ping()
  return true
 end
 _G._nv_islandSuggest = P.show
 Cards.onStop(function()
  if _G._nv_islandSuggest == P.show then _G._nv_islandSuggest = nil end
 end)
end
