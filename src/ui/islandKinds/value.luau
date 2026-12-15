return function(Cards, env)
 local _nvL, isl, conns = env._nvL, env.isl, env.conns
 local uis = game:GetService("UserInputService")
 local Players = game:GetService("Players")
 local TOUCH = Enum.UserInputType.Touch
 local HOLD = 3.5
 local SETTLE = 0.6
 local READ_EVERY = 0.1
 local DRAG_START = 6
 local HINT_SHOWS = 3
 local st = {readAt = 0, shows = 0, learned = false}

 local function humanoid()
  local lp = _nvL.lp or Players.LocalPlayer
  local ch = lp and lp.Character
  return ch and ch:FindFirstChildOfClass("Humanoid")
 end
 local function loops() return _G._nv_csRef end
 local function freecam()
  local fc = _G._nvFC
  return type(fc) == "table" and fc.fcRunning == true
 end

 local DEFS = {
  flyspeed = {label = "Fly Speed", icon = "flash", min = 1, max = 20, step = 1, missing = "Unavailable",
   get = function() return _G._nvMove and _G._nvMove.iyflyspeed end,
   set = function(v) if _nvL.setFlySpeed then _nvL.setFlySpeed(v) end end,
  },
  speed = {label = "Speed", icon = "speed", min = 0, max = 500, step = 4, missing = "No character",
   get = function() local h = humanoid(); return h and h.WalkSpeed end,
   set = function(v)
    local h = humanoid()
    if not h then return end
    local cs = loops()
    if cs and cs.loopWsVal ~= nil then cs.loopWsVal = v end
    h.WalkSpeed = v
   end,
  },
  jump = {label = "Jump", icon = "arrowup", min = 0, max = 1000, step = 5, missing = "No character",
   limits = function()
    local h = humanoid()
    if h and not h.UseJumpPower then return 0, 100, 1 end
    return 0, 1000, 5
   end,
   get = function()
    local h = humanoid()
    if not h then return nil end
    return h.UseJumpPower and h.JumpPower or h.JumpHeight
   end,
   set = function(v)
    local h = humanoid()
    if not h then return end
    local cs = loops()
    if cs and cs.loopJpVal ~= nil then cs.loopJpVal = v end
    if h.UseJumpPower then h.JumpPower = v else h.JumpHeight = v end
   end,
  },
  fov = {label = "FOV", icon = "camera", min = 30, max = 120, step = 5, missing = "No camera",
   get = function()
    local cam = workspace.CurrentCamera
    return cam and cam.FieldOfView
   end,
   set = function(v)
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = v end
   end,
  },
  volume = {label = "Game Volume", icon = "speaker", min = 0, max = 10, step = 1, missing = "Unavailable",
   get = function() return UserSettings():GetService("UserGameSettings").MasterVolume * 10 end,
   set = function(v) UserSettings():GetService("UserGameSettings").MasterVolume = v / 10 end,
  },
  gravity = {label = "Gravity", icon = "globe", min = 0, max = 400, step = 10, missing = "Unavailable", profile = true,
   get = function() return workspace.Gravity end,
   set = function(v) workspace.Gravity = v end,
  },
  hipheight = {label = "Hip Height", icon = "resize", min = -2, max = 20, step = 0.5, missing = "No character",
   get = function() local h = humanoid(); return h and h.HipHeight end,
   set = function(v) local h = humanoid(); if h then h.HipHeight = v end end,
  },
 }

 local function read(def)
  local ok, v = pcall(def.get)
  v = ok and tonumber(v) or nil
  if v ~= v then return nil end
  return v
 end
 local function format(v, step)
  if v == 0 then v = 0 end
  local s = string.format(step < 1 and "%.1f" or "%.0f", v)
  if math.abs((tonumber(s) or v) - v) > 0.005 then
   s = (string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", ""))
  end
  return s
 end
 local function nextStep(cur, dir, step)
  local q = cur / step
  local r = math.round(q)
  if math.abs(q - r) < 0.01 then return (r + dir) * step end
  return (dir > 0 and math.ceil(q) or math.floor(q)) * step
 end
 local function limits(def)
  if def.limits then
   local ok, lo, hi, step = pcall(def.limits)
   if ok then return lo, hi, step end
  end
  return def.min, def.max, def.step
 end
 local function widen(v)
  st.lo, st.hi = math.min(st.lo, v), math.max(st.hi, v)
 end
 local function view()
  local def = st.def
  local cur = st.cur
  if cur then
   widen(cur)
   st.k = st.hi > st.lo and (cur - st.lo) / (st.hi - st.lo) or 0
  else
   st.k = 0
  end
  local sub
  if st.name == "fov" and freecam() then
   sub = "Freecam controls the camera right now"
  elseif st.hint and not st.learned then
   sub = uis.MouseEnabled == false and "Drag to adjust" or "Scroll to adjust"
  end
  return {
   icon = def.icon,
   title = def.label,
   right = cur and format(cur, st.step) or def.missing,
   sub = sub,
   meter = {k = st.k},
  }
 end
 local function refresh()
  local h = st.h
  if not h or not h.alive then return end
  local cur = read(st.def)
  local locked = st.name == "fov" and freecam()
  if cur == st.cur and locked == st.locked and not st.force then return end
  st.cur, st.locked, st.force = cur, locked, false
  h:set(view())
 end
 local function flush()
  if not st.dirty then return end
  st.dirty = false
  local def = st.def
  if not def then return end
  local cur = read(def)
  local prof = _G._nv_profileRuntime
  if not cur or type(prof) ~= "table" or prof.muted then return end
  if prof.bypass and prof.bypass.gravity then return end
  pcall(function()
   if prof:getInverse("gravity") then prof:set("gravity", format(cur, def.step)) end
  end)
 end
 local function apply(target, dir)
  local h, def = st.h, st.def
  if not h or not h.alive or not def then return end
  if st.name == "fov" and freecam() then
   h:bump(-14, 0)
   refresh()
   return
  end
  local cur = read(def)
  if not cur then
   refresh()
   return
  end
  widen(cur)
  local goal = math.clamp(target, st.lo, st.hi)
  if math.abs(goal - cur) < 0.001 then
   h:bump(dir * 14, 0)
   return
  end
  pcall(def.set, goal)
  st.changedAt = os.clock()
  st.learned = true
  if def.profile then st.dirty = true end
  h:setHold(HOLD)
  h:bump(dir * 34, 0)
  if _G._nv_haptic then _G._nv_haptic("tick") end
  st.force = true
  refresh()
 end
 local function wheel(z)
  if z == 0 or not st.h or Cards.current() ~= st.h then return false end
  local dir = z > 0 and 1 or -1
  local cur = read(st.def)
  if cur then apply(nextStep(cur, dir, st.step), dir) else refresh() end
  return true
 end
 local function step()
  local h = st.h
  if not h or not h.alive then return end
  if _G._nv_islandValues == false then
   h:close()
   return
  end
  local now = os.clock()
  if st.dirty and now - (st.changedAt or now) >= SETTLE then flush() end
  if now - st.readAt >= READ_EVERY then
   st.readAt = now
   refresh()
  end
 end
 local function finish()
  flush()
  st.h, st.def, st.name, st.touch, st.engaged = nil, nil, nil, nil, false
  if st.removeStep then
   st.removeStep()
   st.removeStep = nil
  end
 end

 local function show(name)
  if _G._nv_islandValues == false or _nvL.notifEnabled == false or not _G._nv_lazyFluent then return false end
  local def = DEFS[name]
  if not def then return false end
  if name == "fov" and freecam() then return false end
  local cur = read(def)
  if not cur then return false end
  if st.h and st.h.alive and st.name ~= name then
   flush()
   local old = st.h
   st.h = nil
   old:close()
  end
  local again = st.h ~= nil and st.h.alive
  local h
  h = Cards.open("value", {
   key = name,
   hold = HOLD,
   wheel = wheel,
   noSwipe = true,
   tap = function()
    if st.engaged or (st.draggedAt and os.clock() - st.draggedAt < 0.3) then return end
    if h then h:close() end
   end,
   closed = function()
    if st.h == h then finish() end
   end,
  })
  if not h.alive then
   st.h = nil
   return false
  end
  st.h, st.def, st.name = h, def, name
  st.lo, st.hi, st.step = limits(def)
  st.cur, st.locked, st.force = cur, false, false
  if not again then st.shows += 1 end
  st.hint = not st.learned and st.shows <= HINT_SHOWS
  st.readAt = os.clock()
  h:set(view())
  if again then h:bump(24, 6) end
  if not st.removeStep then st.removeStep = Cards.onStep(step) end
  return true
 end

 local root = isl.sg and isl.sg:FindFirstChild("IslandCard")
 local hit = root and root:FindFirstChild("Hit")
 if hit then
  conns[#conns + 1] = hit.InputBegan:Connect(function(input)
   if input.UserInputType ~= TOUCH or not st.h or Cards.current() ~= st.h then return end
   st.touch, st.touchX, st.touchY, st.engaged = input, input.Position.X, input.Position.Y, false
  end)
  conns[#conns + 1] = uis.InputChanged:Connect(function(input)
   if input ~= st.touch or not st.h then return end
   local dx = input.Position.X - st.touchX
   if not st.engaged then
    if math.abs(dx) < DRAG_START or math.abs(dx) < math.abs(input.Position.Y - st.touchY) then return end
    local cur = read(st.def)
    if not cur then return end
    widen(cur)
    st.engaged, st.origin, st.touchX, st.draggedAt = true, cur, input.Position.X, os.clock()
    return
   end
   st.draggedAt = os.clock()
   local width = math.max(120, root.AbsoluteSize.X - 60)
   local goal = st.origin + dx / width * (st.hi - st.lo)
   goal = math.round(goal / st.step) * st.step
   local cur = read(st.def)
   if cur and math.abs(goal - cur) >= st.step * 0.5 then apply(goal, goal > cur and 1 or -1) end
  end)
  conns[#conns + 1] = uis.InputEnded:Connect(function(input)
   if input ~= st.touch then return end
   st.touch = nil
   if st.engaged then
    st.engaged = false
    st.draggedAt = os.clock()
    if st.h and st.h.alive then st.h:setHold(HOLD) end
   end
  end)
 end

 _G._nv_islandValue = show
 Cards.onStop(function()
  flush()
  if _G._nv_islandValue == show then _G._nv_islandValue = nil end
 end)
end
