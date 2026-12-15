return function(Cards, env)
 local isl, conns, spring, ease, _nvL = env.isl, env.conns, env.spring, env.ease, env._nvL
 local createInstance = env.createInstance
 local SUBTLE, WHITE = env.SUBTLE, env.WHITE
 local uis = game:GetService("UserInputService")
 local ts = game:GetService("TextService")
 local CORAL = Color3.fromRGB(255, 96, 96)
 local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
 local TOUCH, MOUSE1 = Enum.UserInputType.Touch, Enum.UserInputType.MouseButton1
 local HIDDEN = {
  friend = true, texturebp = true, wear = true, equiptools = true, pathfind = true, walkto = true, disablebinds = true,
  hide = true, mute = true, vcbooster = true, loopdelete = true, chatmute = true,
 }
 local KEEP = {antikick = true, antifling = true, antiafk = true, antisit = true, disablesit = true, muteallvc = true, nilchar = true, char = true, freeze = true, timestop = true}
 local T = {
  ICON = 18, NEAR = 21, FOCUS = 26, GAP = 11, PAD = 15, MAXICONS = 6, REST = 40, TALL = 58, ROWY = 21,
  DEAD = 0.18, HOLD = 0.9, LABEL = 1.4, MAXROW = 336, PRESSMAX = 5,
  slots = {}, byName = {}, queue = {}, failed = {}, acc = 1, sc = {x = 0, v = 0, g = 0}, more = {x = 0, v = 0, g = 0},
  fill = 0, lineK = 0, lastMx = -999, tapUntil = 0, lastFlush = -9, lastFrame = -9, moreN = 0,
 }

 local function unit(v) return math.clamp(v, 0, 1) end
 local function vertical() return isl.dock == "left" end
 local function along(v) return vertical() and v.Y or v.X end
 local function cap(s) return s:sub(1, 1):upper() .. s:sub(2) end
 local function escape(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
 local function widthOf(s, size, font)
  if s == "" then return 0 end
  local ok, v = pcall(function() return ts:GetTextSize(s, size, font, Vector2.new(4000, 400)).X end)
  return ok and math.ceil(v) or math.ceil(#s * size * 0.55)
 end
 local function heightOf(s, size, font, w)
  local ok, v = pcall(function() return ts:GetTextSize(s, size, font, Vector2.new(w, 4000)).Y end)
  return ok and math.ceil(v) or size + 3
 end
 local function near(o, prop, v)
  if math.abs(o[prop] - v) > 0.004 then o[prop] = v end
 end
 local function haptic(kind)
  if _G._nv_haptic then pcall(_G._nv_haptic, kind) end
 end
 local function label(parent, font, size, color)
  local l = isl.label(parent, font, size, color, 0, 0, 0, 0)
  l.TextTruncate = Enum.TextTruncate.None
  return l
 end
 local function quietThreads()
  local q = _G._nv_quietThreads
  if type(q) ~= "table" then
   q = setmetatable({}, {__mode = "k"})
   _G._nv_quietThreads = q
  end
  return q
 end

 function T.enabled()
  return _G._nv_islandToggles ~= false
 end
 function T.touchOnly()
  return uis.MouseEnabled == false
 end
 function T.visible()
  if not (T.h and T.h.alive) or Cards.isHidden(T.h) then return false end
  local cur = Cards.current()
  return cur == T.h or cur == nil
 end
 function T.read()
  local prof = _G._nv_profileRuntime
  if type(prof) ~= "table" or type(prof.getList) ~= "function" then return {} end
  local ok, list = pcall(prof.getList, prof)
  if not ok or type(list) ~= "table" then return {} end
  local out = {}
  for _, raw in list do
   local name, args = tostring(raw):match("^%s*(%S+)%s*(.-)%s*$")
   if name and not HIDDEN[name] then out[#out + 1] = {name = name, args = args or ""} end
  end
  return out
 end
 function T.live()
  local out = {}
  for _, s in T.slots do
   if not s.leaving then out[#out + 1] = s end
  end
  return out
 end
 function T.say(text, color, seconds)
  T.msg = {text = text, color = color, till = os.clock() + (seconds or 1.4)}
 end

 local function iconOf(name)
  return _G._nv_cmdIcon and _G._nv_cmdIcon(name) or nil
 end
 function T.iconFor(s)
  local name = iconOf(s.name)
  local usable = name ~= nil and _G._nv_lazyFluent ~= nil
  if usable and _G._nv_fluentIcon and _G._nv_fluentIcon(name) == "" then usable = false end
  s.icon.Visible = usable
  s.mono.Visible = not usable
  if usable and s.iconName ~= name then
   s.iconName = name
   pcall(_G._nv_lazyFluent, s.icon, name)
  end
 end
 function T.newSlot(name, args, now)
  local stage = T.stage
  local icon = isl.icon(stage, iconOf(name) or "code", T.ICON, WHITE, 9)
  local mono = label(stage, BOLD, 14, WHITE)
  mono.Text = name:sub(1, 1):upper()
  mono.AnchorPoint = Vector2.new(0.5, 0.5)
  mono.TextXAlignment = Enum.TextXAlignment.Center
  mono.ZIndex = 9
  local text = label(stage, BOLD, 12, WHITE)
  text.ZIndex = 9
  text.TextTransparency = 1
  local s = {
   name = name, args = args, icon = icon, mono = mono, text = text, born = now, cx = 0, labW = 0, focusK = 0, popK = 0, busyK = 0,
   size = {x = T.ICON, v = 0, g = T.ICON}, k = {x = 0, v = 0, g = 1}, lab = {x = 0, v = 0, g = 0},
  }
  T.iconFor(s)
  T.slots[#T.slots + 1] = s
  T.byName[name] = s
  return s
 end
 function T.dropSlot(s)
  local i = table.find(T.slots, s)
  if i then table.remove(T.slots, i) end
  if T.byName[s.name] == s then T.byName[s.name] = nil end
  if T.focus == s then T.focus = nil end
  if T.label == s then T.label = nil end
  s.icon:Destroy()
  s.mono:Destroy()
  s.text:Destroy()
 end
 function T.setLabel(s, text, now)
  if T.label and T.label ~= s then T.label.lab.g = 0 end
  T.label, T.labelUntil = s, now + T.LABEL
  s.text.Text = text
  s.labW = widthOf(text, 12, BOLD) + 2
  s.text.Size = UDim2.fromOffset(s.labW + 2, 16)
  s.lab.g = 1
 end
 function T.moveFocusOff(s)
  if T.focus ~= s then return end
  local live, at = T.live(), table.find(T.slots, s)
  local best
  for _, o in live do
   if o ~= s and (not best or math.abs(table.find(T.slots, o) - at) < math.abs(table.find(T.slots, best) - at)) then best = o end
  end
  T.focus = best
 end
 function T.leave(s, quiet, now)
  s.leaving = true
  s.busy = false
  T.moveFocusOff(s)
  local title = cap(s.name) .. " off"
  if quiet or not T.visible() then
   s.leaveAt = now
  elseif T.expanded(now) then
   s.leaveAt = now
   T.say(title, nil, T.LABEL)
  else
   s.leaveAt = now + T.LABEL
   T.setLabel(s, title, now)
  end
 end
 function T.arrive(name, args, quiet, now)
  local s = T.byName[name]
  if s then
   s.leaving, s.leaveAt = false, nil
   s.args = args
   s.popK = 1
  else
   s = T.newSlot(name, args, now)
  end
  if quiet then return s end
  s.popK = 1
  local title = cap(name) .. " on"
  if T.expanded(now) then
   T.say(title, nil, T.LABEL)
  else
   T.setLabel(s, title, now)
  end
  return s
 end
 function T.flush(now)
  T.dirtyAt = nil
  local first = T.first
  T.first = false
  if not T.enabled() then
   T.wipe()
   return
  end
  local list = T.read()
  if #list > 0 then T.ensure() end
  if not (T.h and T.h.stage) then
   if #list == 0 then T.dropLeaving() end
   return
  end
  local seen, added, gone = {}, {}, {}
  for _, d in list do
   seen[d.name] = d
   local s = T.byName[d.name]
   if not s or s.leaving then added[#added + 1] = d elseif s.args ~= d.args then s.args = d.args end
  end
  for _, s in T.slots do
   if not s.leaving and not seen[s.name] then gone[#gone + 1] = s end
  end
  local burst = now - T.lastFlush < 0.45 and #added + #gone > 0
  local quiet = T.bulk or first or burst or #added + #gone > 1 or not T.visible()
  if quiet and T.label then
   local s = T.label
   T.label = nil
   s.lab.g = 0
   if s.leaving then s.leaveAt = now end
  end
  if #added + #gone > 0 then T.lastFlush = now end
  for _, s in gone do T.leave(s, quiet, now) end
  for _, d in added do T.arrive(d.name, d.args, quiet, now) end
  if not T.visible() then T.dropLeaving() end
 end
 function T.dropLeaving()
  for i = #T.slots, 1, -1 do
   if T.slots[i].leaving then T.dropSlot(T.slots[i]) end
  end
 end
 function T.wipe()
  for i = #T.slots, 1, -1 do T.dropSlot(T.slots[i]) end
  T.msg, T.pressing, T.holding, T.label, T.focus = nil, nil, false, nil, nil
  if T.h and T.h.alive then T.h:close() end
 end
 function T.ensure()
  if T.h and T.h.alive then return end
  T.vw, T.vh = T.ICON + 2 * T.PAD, T.REST
  if vertical() then T.vw, T.vh = T.REST, T.ICON + 2 * T.PAD end
  T.vert = vertical()
  T.h = Cards.open("toggles", {
   live = true,
   priority = Cards.PRIORITY.toggles,
   stage = true,
   view = {stage = {w = T.vw, h = T.vh, radius = T.vert and T.REST / 2 or nil}},
   wheel = T.wheel,
   noSwipe = true,
   rowInfo = function()
    local names = {}
    for _, s in T.slots do
     if not s.leaving then names[#names + 1] = iconOf(s.name) or "code" end
    end
    return {cycle = names, icon = "toggle"}
   end,
   tap = T.tap,
   hover = T.setHover,
   press = T.press,
   busy = T.busy,
   frame = T.frame,
   closed = T.closed,
  })
  T.lastFrame = -9
  if T.h.alive then T.stage = T.h.stage else T.h = nil end
 end
 function T.closed()
  if T.tab then
   T.tab.f.Visible = false
   T.tab.k.x, T.tab.k.v = 0, 0
   for _, o in {T.tab.top, T.tab.bot, T.tab.bridge} do if o then o.Visible = false end end
  end
  T.tabWant, T.tabShown, T.tabY = nil, nil, nil
  T.h = nil
  T.hover = false
  T.pressing, T.holding = nil, false
  T.tapUntil = 0
 end

 function T.runOff(name)
  local prof = _G._nv_profileRuntime
  local exec = _G._nv_execCmd
  if type(prof) ~= "table" or type(exec) ~= "function" or type(prof.activeArgs) ~= "table" then return false end
  local args = prof.activeArgs[name]
  if args == nil then return true end
  local inverse = prof:getInverse(name)
  local def = inverse and prof:find(inverse)
  if not def then return false end
  local cmd = inverse
  if (prof.argForward[name] or (def.args and def.args ~= "")) and args ~= "" then cmd = inverse .. " " .. args end
  local last = _G._nv_lastGameCmd
  local co = coroutine.running()
  local real = _nvL.notify
  local capturing = true
  local function capture(title, text, duration, ...)
   if not capturing or coroutine.running() ~= co or (type(duration) == "table" and duration.force == true) then
    real(title, text, duration, ...)
   end
  end
  _nvL.notify = capture
  local quiet = quietThreads()
  quiet[co] = true
  local ok, ran = pcall(exec, cmd, false)
  quiet[co] = nil
  capturing = false
  if _nvL.notify == capture then _nvL.notify = real end
  _G._nv_lastGameCmd = last
  return ok and ran == true and prof.activeArgs[name] == nil
 end
 function T.drain()
  if T.running then return end
  T.running = true
  task.spawn(function()
   while #T.queue > 0 do
    local name = table.remove(T.queue, 1)
    local ok, good = pcall(T.runOff, name)
    good = ok and good
    local s = T.byName[name]
    if s then s.busy = false end
    if not good then
     T.failed[#T.failed + 1] = name
     if not T.bulk then
      T.say("Couldn't turn off " .. name, CORAL, 2.6)
      haptic("error")
     end
    end
   end
   T.running = false
   T.finishBulk()
   table.clear(T.failed)
  end)
 end
 function T.off(s)
  if s.busy or s.leaving then return end
  s.busy = true
  T.queue[#T.queue + 1] = s.name
  haptic("tap")
  T.drain()
 end
 function T.finishBulk()
  if not T.bulk then return end
  T.bulk = false
  local left = {}
  for _, d in T.read() do
   if KEEP[d.name] then left[#left + 1] = d.name end
  end
  local leftText = table.concat(left, ", ")
  if #T.failed > 0 then
   local text = "Couldn't turn off " .. table.concat(T.failed, ", ")
   if #left > 0 then text ..= ". Left on: " .. leftText end
   T.say(text, CORAL, 3.2)
   haptic("error")
  elseif #left > 0 then
   T.say("Left on: " .. leftText, nil, 2.2)
  else
   T.say("Shown commands are off", nil, 1.4)
  end
  T.dirtyAt = T.dirtyAt or os.clock()
 end
 function T.targets()
  local out = {}
  for _, s in T.live() do
   if not KEEP[s.name] and not s.busy then out[#out + 1] = s end
  end
  return out
 end
 function T.finishHold(now)
  T.holding, T.pressing = false, nil
  T.swallow = true
  T.fill = 1
  T.bulk = true
  table.clear(T.failed)
  T.focus = nil
  local list = T.targets()
  T.say("Turning commands off", nil, 30)
  for i = #list, 1, -1 do
   list[i].busy = true
   T.queue[#T.queue + 1] = list[i].name
  end
  haptic("success")
  T.lastFlush = now
  T.drain()
 end

 function T.expanded(now)
  return T.hover or now < T.tapUntil
 end
 function T.nearest(x)
  local best, dist
  for _, s in T.slots do
   if not s.leaving and s.k.x > 0.2 then
    local d = math.abs(s.cx - x)
    if not best or d < dist then best, dist = s, d end
   end
  end
  return best
 end
 function T.setHover(on)
  if on and T.touchOnly() then return end
  T.hover = on
  if on then
   T.needFocus, T.pinEnd = true, true
  else
   T.focus = os.clock() < T.tapUntil and T.focus or nil
   if not (T.pressing and T.pressing.touch) then T.pressing, T.holding = nil, false end
  end
 end
 function T.wheel(z)
  if not T.hover then return false end
  local live = T.live()
  if #live == 0 then return true end
  local i = table.find(live, T.focus) or (z < 0 and 0 or #live + 1)
  local to = math.clamp(i + (z < 0 and 1 or -1), 1, #live)
  if live[to] ~= T.focus then
   T.focus = live[to]
   T.pinEnd = false
   haptic("tick")
  end
  return true
 end
 function T.press(input)
  T.swallow = false
  local now = os.clock()
  local x = input.Position and input.Position.X or 0
  local y = input.Position and input.Position.Y or 0
  T.pressing = {at = now, input = input, touch = input.UserInputType == TOUCH, x = x, y = y, lastX = vertical() and y or x, ticks = 0}
  T.lastPress = T.pressing
 end
 function T.busy()
  local p = T.pressing
  return p ~= nil and os.clock() - p.at < T.PRESSMAX
 end
 function T.tap()
  if T.swallow then
   T.swallow = false
   return
  end
  if Cards.sinceShown() < 0.35 then return end
  if T.running and T.bulk then return end
  local now = os.clock()
  local p = T.lastPress
  if p and p.touch then
   local x = along(Cards.toLocal(Vector2.new(p.x, p.y)))
   local s = T.focus and now < T.tapUntil and math.abs(T.focus.cx - x) <= 22 and T.focus or T.nearest(x)
   if not s then return end
   if T.focus == s and now < T.tapUntil then
    T.tapUntil = now + 4
    T.off(s)
   else
    T.focus = s
    T.tapUntil = now + 4
    T.pinEnd = false
    haptic("tick")
   end
   return
  end
  local s = T.focus or T.nearest(along(Cards.pointerAt()))
  if s then T.off(s) end
 end
 function T.release(input)
  local p = T.pressing
  if not p then return end
  if input == p.input or (not p.touch and input.UserInputType == MOUSE1) then
   T.pressing, T.holding = nil, false
  end
 end
 function T.moved(input)
  local p = T.pressing
  if not p or input ~= p.input or not p.touch then return end
  local vert = vertical()
  local x = vert and input.Position.Y or input.Position.X
  local dx = x - p.lastX
  p.lastX = x
  if not p.drag and math.abs((vert and input.Position.X or input.Position.Y) - (vert and p.x or p.y)) > 8 then
   T.pressing, T.holding = nil, false
   T.swallow = true
   return
  end
  if math.abs(x - (vert and p.y or p.x)) > 8 and not p.drag then
   p.drag = true
   T.swallow = true
   T.holding = false
   T.pinEnd = false
  end
  if p.drag then
   T.sc.g -= dx
   T.tapUntil = os.clock() + 4
  end
 end
 function T.stepPress(now)
  local p = T.pressing
  if not p or p.drag then return end
  if not p.touch and not Cards.pointerOver(28) then
   T.pressing, T.holding = nil, false
   return
  end
  local past = now - p.at - T.DEAD
  if past < 0 then return end
  T.swallow = true
  if not T.holding then
   if #T.targets() == 0 then
    T.pressing = nil
    for _, s in T.live() do
     if KEEP[s.name] then
      T.say("Holding skips these. " .. (p.touch and "Tap" or "Click") .. " one to turn it off", nil, 2.4)
      break
     end
    end
    return
   end
   T.holding = true
  end
  local k = unit(past / T.HOLD)
  T.fill = math.max(T.fill, k)
  local ticks = math.floor(k * 4)
  if ticks > p.ticks and k < 1 then
   p.ticks = ticks
   haptic("tick")
  end
  if k >= 1 then T.finishHold(now) end
 end
 function T.stepFocus(now)
  if T.holding or T.bulk then return end
  if not T.hover then
   if T.focus and now >= T.tapUntil then T.focus = nil end
   return
  end
  local x = along(Cards.pointerAt())
  if T.needFocus or math.abs(x - T.lastMx) > 1.5 then
   local moved = not T.needFocus
   T.needFocus, T.lastMx = false, x
   local s = T.nearest(x)
   if s and s ~= T.focus then
    T.focus = s
    if moved then T.pinEnd = false end
   end
  end
 end
 function T.line(now)
  if T.holding then return "Keep holding to turn commands off", nil, SUBTLE end
  if T.msg then return T.msg.text, nil, T.msg.color or SUBTLE end
  local s = T.focus
  if s and not s.leaving then
   local action = (T.pressing and T.pressing.touch or T.touchOnly() or now < T.tapUntil) and "Tap again to turn off" or "Click to turn off"
   local title = cap(s.name)
   local rest = (s.args ~= "" and (s.args .. "  ") or "") .. action
   return title .. "  " .. rest, '<font weight="700">' .. escape(title) .. '</font>  <font color="#96969C">' .. escape(rest) .. "</font>", WHITE, title
  end
  return nil
 end
 function T.writeLine(now)
  local plain, rich, color, title = T.line(now)
  if not plain then
   T.lineW, T.lineH, T.lineOn = 0, 0, false
   return
  end
  T.lineOn = true
  local key = plain .. tostring(color)
  if key ~= T.lineKey then
   T.lineKey = key
   local shown = T.lineText and T.lineText.TextTransparency < 0.95
   T.lineAt = shown and now or now - 1
   if not T.lineText then
    T.lineText = label(T.stage, MEDIUM, 12, SUBTLE)
    T.lineText.TextXAlignment = Enum.TextXAlignment.Center
    T.lineText.TextYAlignment = Enum.TextYAlignment.Top
    T.lineText.RichText = true
    T.lineText.ZIndex = 9
   end
   T.lineText.Text = rich or escape(plain)
   T.lineText.TextColor3 = color
   local room = Cards.maxWidth() - 40
   local w = title and widthOf(title, 12, BOLD) + widthOf(plain:sub(#title + 1), 12, MEDIUM) or widthOf(plain, 12, MEDIUM)
   w += 3
   local wraps = w > room
   T.lineText.TextWrapped = wraps
   T.lineW = wraps and room or w
   T.lineH = wraps and heightOf(plain, 12, BOLD, room) or 15
   T.lineW0, T.lineH0 = T.lineW, T.lineH
  else
   T.lineW, T.lineH = T.lineW0, T.lineH0
  end
 end
 function T.frame(w, h, dt, now)
  local snap = now - T.lastFrame > 0.25
  local since = T.lastFrame
  T.lastFrame = now
  T.stepPress(now)
  T.stepFocus(now)
  T.writeLine(now)
  local expanded = T.expanded(now)
  local vert = vertical()
  local live = T.live()
  local focusAt = (not T.holding) and table.find(live, T.focus) or nil
  local count = #live
  local hideBefore = expanded and 0 or count - T.MAXICONS
  local rowGoal, lastGap = 0, 0
  if T.label and now >= (T.labelUntil or 0) then
   T.label.lab.g = 0
   T.label = nil
  end
  local i = 0
  for _, s in table.clone(T.slots) do
   if s.leaving then
    if now >= (s.leaveAt or 0) then s.k.g = 0 else s.k.g = 1 end
    s.size.g = T.ICON
    if s.k.g == 0 and s.k.x < 0.04 then T.dropSlot(s) end
   else
    i += 1
    s.k.g = i > hideBefore and 1 or 0
    local d = focusAt and math.abs(i - focusAt) or 99
    s.size.g = d == 0 and T.FOCUS or (d == 1 and T.NEAR or T.ICON)
   end
  end
  for _, s in T.slots do
   if snap and s.born <= since then
    s.k.x, s.k.v = s.k.g, 0
    s.size.x, s.size.v = s.size.g, 0
    s.lab.x, s.lab.v = s.lab.g, 0
    s.popK = 0
   end
   spring(s.k, dt, 17, s.k.g == 1 and 0.62 or 0.95)
   spring(s.size, dt, 23, 0.68)
   spring(s.lab, dt, 17, 0.84)
   if s.k.g > 0 then
    local cell = vert and s.size.g or s.size.g + s.lab.g * (s.labW + 6)
    rowGoal += cell + T.GAP
    lastGap = T.GAP
   end
   if s.lab.g == 0 and s.lab.x < 0.02 and s.text.Text ~= "" then s.text.Text = "" end
  end
  rowGoal -= lastGap
  T.moreN = expanded and 0 or math.max(0, hideBefore)
  T.more.g = T.moreN > 0 and 1 or 0
  if T.moreN > 0 then
   local text = "+" .. T.moreN
   if not T.moreText then
    T.moreText = label(T.stage, BOLD, 13, SUBTLE)
    T.moreText.ZIndex = 9
   end
   if T.moreText.Text ~= text then
    T.moreText.Text = text
    T.moreW = widthOf(text, 13, BOLD) + 2
    T.moreText.Size = UDim2.fromOffset(T.moreW + 2, 16)
   end
   rowGoal += (vert and 16 or T.moreW) + T.GAP
  end
  spring(T.more, dt, 17, 0.84)
  local rowEmpty = rowGoal <= 0
  local vw, vh
  if vert then
   local maxCol = math.min(T.MAXROW, (isl.sg and isl.sg.AbsoluteSize.Y or 600) - 24 - 2 * T.PAD)
   vh = math.max(math.min(rowGoal, maxCol) + 2 * T.PAD, 44)
   vw = T.REST
   if T.lineOn and rowEmpty then
    vw, vh = math.max(T.REST, T.lineW + 32), math.max(T.REST, T.lineH + 24)
   end
   vh = 2 * math.ceil(vh / 2)
   vw = math.ceil(vw)
  else
   local maxRow = math.min(T.MAXROW, Cards.maxWidth() - 2 * T.PAD)
   vw = math.max(math.min(rowGoal, maxRow) + 2 * T.PAD, T.lineOn and T.lineW + 40 or 0, 44)
   vh = T.REST
   if T.lineOn then
    vh = rowEmpty and math.max(T.REST, T.lineH + 24) or T.TALL + math.max(0, T.lineH - 15)
   end
   vw = 2 * math.ceil(vw / 2)
  end
  if (vw ~= T.vw or vh ~= T.vh or vert ~= T.vert) and T.h and T.h.alive then
   T.vw, T.vh, T.vert = vw, vh, vert
   T.h:set({stage = {w = vw, h = vh, radius = vert and T.REST / 2 or nil}})
  end
  local x, gap = 0, 0
  for _, s in T.slots do
   local k = math.max(s.k.x, 0)
   local size = s.size.x * k
   s.rx = x
   s.rw = size
   x += size + (vert and 0 or s.lab.x * (s.labW + 6)) + T.GAP * math.min(k, 1)
   gap = T.GAP * math.min(k, 1)
  end
  x -= gap
  local mk = math.max(T.more.x, 0)
  if T.moreW and mk > 0.01 then x += mk * ((vert and 16 or T.moreW) + T.GAP) end
  local row = math.max(x, 0)
  local span = vert and h or w
  local view = span - 2 * T.PAD
  local x0
  if row <= view then
   x0 = (span - row) / 2
   T.sc.x, T.sc.v, T.sc.g = 0, 0, 0
  else
   local maxS = row - view
   if T.pinEnd then
    T.sc.g = maxS
   elseif T.focus and T.focus.rx and not T.focus.leaving then
    local c = T.focus.rx + T.focus.rw / 2
    if c - T.sc.g < 34 then T.sc.g = c - 34 elseif c - T.sc.g > view - 34 then T.sc.g = c - view + 34 end
   end
   T.sc.g = math.clamp(T.sc.g, 0, maxS)
   spring(T.sc, dt, 22, 1)
   x0 = T.PAD - math.clamp(T.sc.x, 0, maxS)
  end
  if not T.holding then T.fill = ease(T.fill, 0, 8, dt) end
  if T.fill < 0.003 then T.fill = 0 end
  if T.h and T.h.alive then Cards.setFill(T.h, T.fill) end
  local cy = math.floor(math.min((vert and w or h) / 2, T.ROWY) + 0.5)
  local accent = Cards.accent()
  local dim = 1 - 0.68 * T.fill
  for _, s in T.slots do
   local k = math.max(s.k.x, 0)
   local cx = x0 + s.rx + s.rw / 2
   s.cx = cx
   s.focusK = ease(s.focusK, T.focus == s and 1 or 0, 16, dt)
   s.popK = math.max(0, s.popK - dt / 1.4)
   s.busyK = ease(s.busyK, (s.busy or s.leaving) and 1 or 0, 14, dt)
   local edge = unit((cx - 4) / 16) * unit((span - 4 - cx) / 16)
   local alpha = unit((k - 0.12) * 1.8) * edge * dim * (1 - 0.5 * s.busyK)
   local shown = math.floor(s.size.x * k + 0.5)
   local tint = math.max(s.focusK, s.popK)
   local color = tint > 0.01 and WHITE:Lerp(accent, tint) or WHITE
   local px = math.floor(cx + 0.5)
   local at = vert and UDim2.fromOffset(cy, px) or UDim2.fromOffset(px, cy)
   if s.icon.Visible then
    s.icon.Size = UDim2.fromOffset(shown, shown)
    s.icon.Position = at
    near(s.icon, "ImageTransparency", 1 - alpha)
    if s.icon.ImageColor3 ~= color then s.icon.ImageColor3 = color end
   else
    local ts0 = math.max(1, math.floor(shown * 0.92 + 0.5))
    if s.mono.TextSize ~= ts0 then s.mono.TextSize = ts0 end
    s.mono.Size = UDim2.fromOffset(shown + 4, shown)
    s.mono.Position = at
    near(s.mono, "TextTransparency", 1 - alpha)
    if s.mono.TextColor3 ~= color then s.mono.TextColor3 = color end
   end
   local la = unit((s.lab.x - 0.25) / 0.75)
   local showLabel = la > 0.01 and not vert
   if s.text.Visible ~= showLabel then s.text.Visible = showLabel end
   if showLabel then
    if vert then
     s.text.Position = UDim2.fromOffset(math.floor(cy + s.rw / 2 + 8 + 0.5), px - 8)
    else
     s.text.Position = UDim2.fromOffset(math.floor(x0 + s.rx + s.rw + 6 + 0.5), cy - 8)
    end
    near(s.text, "TextTransparency", 1 - la * edge)
   end
  end
  if T.moreText then
   local vis = mk > 0.02
   if T.moreText.Visible ~= vis then T.moreText.Visible = vis end
   if vis and T.moreW then
    if vert then
     T.moreText.Position = UDim2.fromOffset(math.floor(cy - (T.moreW + 2) / 2 + 0.5), math.floor(x0 + row - mk * 16 + 0.5))
    else
     T.moreText.Position = UDim2.fromOffset(math.floor(x0 + row - mk * T.moreW + 0.5), cy - 8)
    end
    near(T.moreText, "TextTransparency", 1 - unit((mk - 0.3) / 0.7) * dim)
   end
  end
  T.lineK = ease(T.lineK, T.lineOn and 1 or 0, T.lineOn and 15 or 20, dt)
  if T.lineText then
   local a = T.lineK * unit((now - (T.lineAt or 0)) / 0.16)
   if not rowEmpty then a *= unit(((vert and w or h) - 49) / 7) end
   local vis = a > 0.01
   if T.lineText.Visible ~= vis then T.lineText.Visible = vis end
   if vis then
    local lw, lh = T.lineW0 or 0, T.lineH0 or 15
    local side = vert and not rowEmpty
    local align = side and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
    if T.lineText.TextXAlignment ~= align then T.lineText.TextXAlignment = align end
    T.lineText.Size = UDim2.fromOffset(lw + 4, lh)
    if side then
     T.lineText.Position = UDim2.fromOffset(2 * T.ROWY + 4, math.floor((h - lh) / 2 + 0.5))
    else
     local y = rowEmpty and math.floor((h - lh) / 2 + 0.5) or cy + 16
     T.lineText.Position = UDim2.fromOffset(math.floor((w - lw - 4) / 2 + 0.5), y)
    end
    near(T.lineText, "TextTransparency", 1 - a)
   end
  end
  if T.pinEnd and row <= view and not expanded then T.pinEnd = false end
  T.tabWant = nil
  if vert and not rowEmpty then
   if T.lineOn and T.lineText then
    local src = (T.focus and not T.focus.leaving) and T.focus or nil
    if not src or src.k.x > 0.55 then
     T.tabWant = {text = T.lineText.Text, rich = true, color = T.lineText.TextColor3, w = T.lineW0 or 0, h = T.lineH0 or 15, y = src and src.cx or h / 2, wrap = T.lineText.TextWrapped}
    end
   elseif T.label and T.label.lab.g > 0 and T.label.text.Text ~= "" and T.label.k.g > 0 and T.label.k.x > 0.55 then
    T.tabWant = {text = escape(T.label.text.Text), rich = true, color = WHITE, w = T.label.labW, h = 15, y = T.label.cx, bold = true}
   end
  end
 end
 local FILLET_PATH = "Yunk/ui_latch.png"
 local FILLET_DATA = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\032\000\000\000\032\008\004\000\000\000\217\115\178\127\000\000\000\225\073\068\065\084\120\218\165\212\161\138\002\081\024\197\241\051\054\209\032\038\065\005\195\130\096\217\186\015\096\051\137\239\096\018\172\102\163\217\007\216\023\048\238\043\172\121\139\204\054\131\130\205\009\130\008\234\223\112\131\101\212\113\206\189\253\199\225\220\251\125\017\242\078\065\069\023\168\184\064\205\005\090\046\208\113\129\079\015\136\216\168\225\037\168\171\237\001\082\207\005\006\086\009\192\149\015\148\247\022\036\069\026\058\175\128\164\068\077\029\242\119\032\085\052\114\058\000\216\083\205\223\065\200\048\245\018\192\133\175\060\009\238\000\196\148\060\000\190\093\000\198\046\112\166\239\001\112\162\235\001\112\122\039\069\026\000\231\236\093\164\003\225\069\074\030\000\113\150\175\245\012\128\011\243\087\051\242\028\008\099\054\161\236\000\001\153\061\218\090\097\161\100\154\058\045\181\208\143\254\211\054\210\059\103\171\095\253\105\165\181\118\074\116\188\001\211\186\140\200\060\153\062\162\000\000\000\000\073\069\078\068\174\066\096\130"
 function T.filletAsset()
  if T.fillet ~= nil then return T.fillet or nil end
  T.fillet = false
  if type(getcustomasset) ~= "function" or type(writefile) ~= "function" then return nil end
  local ok, asset = pcall(function()
   if not isfolder("Yunk") then makefolder("Yunk") end
   if not isfile(FILLET_PATH) or readfile(FILLET_PATH) ~= FILLET_DATA then writefile(FILLET_PATH, FILLET_DATA) end
   return getcustomasset(FILLET_PATH)
  end)
  if ok and type(asset) == "string" and asset ~= "" then T.fillet = asset end
  return T.fillet or nil
 end
 function T.tabBuild()
  local f = createInstance("Frame", {
    Parent = isl.sg,
    Name = "ToggleTab",
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = -1,
  })
  f:SetAttribute("NvNoTone", true)
  local corner = createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(0, 15) })
  local rim = createInstance("UIStroke", { Parent = f, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = WHITE, Thickness = 1, Transparency = 1 })
  pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
  createInstance("UIGradient", {
    Parent = rim,
    Rotation = 90,
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(0.5, 0.93), NumberSequenceKeypoint.new(1, 0.89)}),
  })
  local shadow
  pcall(function()
   shadow = createInstance("UIShadow", { Parent = f, Name = "DarkGlow", Color = Color3.new(0, 0, 0), BlurRadius = UDim.new(0, 22), Offset = UDim2.fromOffset(0, 8), Transparency = 1, ZIndex = -1 })
  end)
  local text = label(f, MEDIUM, 12, WHITE)
  text.RichText = true
  text.TextXAlignment = Enum.TextXAlignment.Left
  text.TextYAlignment = Enum.TextYAlignment.Center
  text.ZIndex = 2
  local asset = T.filletAsset()
  local function fillet(rot)
   if not asset then return nil end
   local img = createInstance("ImageLabel", {
     Parent = isl.sg,
     Name = "ToggleLatch",
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Image = asset,
     ImageColor3 = Color3.new(0, 0, 0),
     ImageTransparency = 1,
     ScaleType = Enum.ScaleType.Stretch,
     Rotation = rot,
     Visible = false,
     ZIndex = 1,
   })
   img:SetAttribute("NvNoTone", true)
   return img
  end
  local bridge = createInstance("Frame", {
    Parent = isl.sg,
    Name = "ToggleBridge",
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 1,
  })
  bridge:SetAttribute("NvNoTone", true)
  T.tab = {f = f, corner = corner, rim = rim, shadow = shadow, text = text, k = {x = 0, v = 0, g = 0}, top = fillet(0), bot = fillet(90), bridge = bridge}
  return T.tab
 end
 function T.tabStep(dt, now)
  local want = T.tabWant
  local card = T.stage and T.stage.Parent and T.stage:FindFirstAncestor("IslandCard")
  local live = want ~= nil and card ~= nil and T.h ~= nil and T.h.alive and T.visible() and now - T.lastFrame < 0.1 and vertical()
  local tab = T.tab
  if not tab then
   if not live then return end
   tab = T.tabBuild()
  end
  local K = tab.k
  K.g = live and 1 or 0
  spring(K, dt, 22, live and 0.8 or 1)
  local k = math.max(K.x, 0)
  if not live and k < 0.01 then
   if tab.f.Visible then tab.f.Visible = false end
   for _, o in {tab.top, tab.bot, tab.bridge} do if o and o.Visible then o.Visible = false end end
   K.x, K.v, T.tabY, T.tabShown = 0, 0, nil, nil
   return
  end
  if live then T.tabShown = want end
  local w0 = T.tabShown
  if not (w0 and card) then return end
  local OVER, TH0 = 22, math.max(30, math.ceil(w0.h) + 15)
  local full = OVER + 8 + math.ceil(w0.w) + 13
  local cx, cy = card.Position.X.Offset, card.Position.Y.Offset
  local cw, ch = card.Size.X.Offset, card.Size.Y.Offset
  local cap = math.min(cw, ch) / 2
  local lo, hi = cy + cap - 6 + TH0 / 2, cy + ch - cap + 6 - TH0 / 2
  if lo > hi then lo, hi = cy + ch / 2, cy + ch / 2 end
  local mid = math.clamp(cy + w0.y, lo, hi)
  T.tabY = T.tabY and math.clamp(ease(T.tabY, mid, 20, dt), lo, hi) or mid
  local grow = 1 - (1 - math.min(k, 1)) ^ 2
  local TH = math.max(8, math.floor(TH0 * (0.5 + 0.5 * grow) / 2 + 0.5) * 2)
  local top = math.floor(T.tabY - TH / 2 + 0.5)
  local a = 1 - card.BackgroundTransparency
  local right = cx + cw
  tab.f.Position = UDim2.fromOffset(right - OVER, top)
  tab.f.Size = UDim2.fromOffset(math.floor(OVER + (full - OVER) * k + 0.5), TH)
  local RMAX = 16
  local R = RMAX * grow
  local rTop = math.floor(math.clamp(math.min(R, top - (cy + cap)), 0, RMAX) + 0.5)
  local rBot = math.floor(math.clamp(math.min(R, (cy + ch - cap) - (top + TH)), 0, RMAX) + 0.5)
  for _, it in {{tab.top, rTop, top - rTop}, {tab.bot, rBot, top + TH - 1}} do
   local img, rr, y = it[1], it[2], it[3]
   if img then
    local show = rr >= 1 and a > 0.01
    if img.Visible ~= show then img.Visible = show end
    if show then
     img.Position = UDim2.fromOffset(right - 1, y)
     img.Size = UDim2.fromOffset(rr + 1, rr + 1)
     near(img, "ImageTransparency", 1 - a)
    end
   end
  end
  local bv = a > 0.01 and k > 0.08
  if tab.bridge.Visible ~= bv then tab.bridge.Visible = bv end
  if bv then
   tab.bridge.Position = UDim2.fromOffset(right - 2, top + 1)
   tab.bridge.Size = UDim2.fromOffset(4, math.max(0, TH - 2))
   near(tab.bridge, "BackgroundTransparency", 1 - a)
  end
  local r = UDim.new(0, math.floor(math.min(TH / 2, 15) + 0.5))
  if tab.corner.CornerRadius ~= r then tab.corner.CornerRadius = r end
  near(tab.f, "BackgroundTransparency", 1 - a)
  near(tab.rim, "Transparency", 1 - a)
  if tab.shadow then near(tab.shadow, "Transparency", 1 - 0.45 * a) end
  if tab.text.Text ~= w0.text then tab.text.Text = w0.text end
  if tab.text.TextColor3 ~= w0.color then tab.text.TextColor3 = w0.color end
  tab.text.TextWrapped = w0.wrap == true
  local font = w0.bold and BOLD or MEDIUM
  if tab.text.Font ~= font then tab.text.Font = font end
  tab.text.Position = UDim2.fromOffset(OVER + 8, 0)
  tab.text.Size = UDim2.fromOffset(math.ceil(w0.w) + 4, TH)
  near(tab.text, "TextTransparency", 1 - unit((k - 0.45) / 0.55) * (1 - card.BackgroundTransparency))
  if not tab.f.Visible then tab.f.Visible = true end
 end

 function T.subscribe()
  local prof = _G._nv_profileRuntime
  if type(prof) ~= "table" or type(prof.onChanged) ~= "function" or T.prof == prof then return end
  if T.unsub then pcall(T.unsub) end
  T.prof = prof
  T.first = true
  T.dirtyAt = os.clock()
  T.unsub = prof.onChanged(function()
   T.dirtyAt = T.dirtyAt or os.clock()
  end)
 end
 function T.tick(dt)
  local now = os.clock()
  pcall(T.tabStep, dt, now)
  T.acc += dt
  if T.acc >= 0.5 then
   T.acc = 0
   T.subscribe()
   local on = T.enabled()
   if on ~= T.wasOn then
    T.wasOn = on
    T.first = true
    T.dirtyAt = T.dirtyAt or now
   end
   if T.moltoSeen ~= _G._nv_moltoReady then
    T.moltoSeen = _G._nv_moltoReady
    for _, s in T.slots do T.iconFor(s) end
   end
  end
  if T.dirtyAt and now - T.dirtyAt >= 0.1 then T.flush(now) end
  if T.msg and now > T.msg.till then T.msg = nil end
  local h = T.h
  if h and h.alive then
   if not T.visible() then
    T.pressing, T.holding = nil, false
    T.fill = 0
    T.dropLeaving()
    T.lastFrame = math.min(T.lastFrame, now - 1)
   end
   if #T.slots == 0 and not T.msg and not T.running then h:close() end
  end
 end

 conns[#conns + 1] = uis.InputEnded:Connect(T.release)
 conns[#conns + 1] = uis.InputChanged:Connect(T.moved)
 local removeTick = Cards.onStep(T.tick)
 Cards.onStop(function()
  removeTick()
  if T.unsub then pcall(T.unsub) end
  T.unsub = nil
 end)
end
