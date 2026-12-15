return function(Cards, env)
 local _nvL, conns = env._nvL, env.conns
 local Players = game:GetService("Players")
 local uis = game:GetService("UserInputService")
 local GREEN, ORANGE, RED = Color3.fromRGB(78, 229, 154), Color3.fromRGB(255, 170, 64), Color3.fromRGB(255, 92, 92)
 local SAMPLE, HINT, GRACE, LEFT_HOLD, ORDER_KEEP, WHEEL_GAP = 0.15, 2.6, 0.45, 3, 2.5, 0.12

 local T = {card = nil, leaving = nil, shown = nil, shownP = nil, sig = nil, nextAt = 0, hintUntil = 0, hoverHint = false, track = {}, gone = setmetatable({}, {__mode = "k"}), aimP = nil, aimAt = -9, order = nil, orderAt = -9, wheelAt = -9, seq = 0}

 local ACTIONS = {
  {id = "spectate", lead = "Spectating", past = "Stopped spectating", stop = "unspectate", read = function()
   local s = _G._nv_spec
   return s and s.target
  end},
  {id = "orbit", lead = "Orbiting", past = "Stopped orbiting", stop = "unorbit", read = function() return _nvL.orbitTarget end},
  {id = "stalk", lead = "Stalking", past = "Stopped stalking", stop = "unstalk", read = function()
   local cs = _G._nv_csRef
   return cs and cs.stalkTarget
  end},
  {id = "headsit", lead = "Sitting on", past = "Stopped sitting on", stop = "unheadsit", read = function() return _nvL.hsTarget end},
  {id = "headsit2", lead = "Sitting on", past = "Stopped sitting on", stop = "unheadsit2", read = function() return _G._nvHS2Target end},
  {id = "aim", lead = "Aim locked", read = function(now)
   if _G._nv_aimHud then
    T.aimP = nil
    return nil
   end
   local p = _G._nv_aimLock
   if p then
    T.aimP, T.aimAt = p, now
    return p
   end
   if T.aimP and now - T.aimAt <= GRACE then return T.aimP end
   T.aimP = nil
   return nil
  end},
 }

 function T.tint(k)
  if k >= 0.6 then return ORANGE:Lerp(GREEN, math.min((k - 0.6) / 0.2, 1)) end
  if k >= 0.3 then return RED:Lerp(ORANGE, (k - 0.3) / 0.3) end
  return RED
 end
 function T.rootOf(p)
  local ch = p and p.Character
  if not ch then return nil end
  local hum = ch:FindFirstChildOfClass("Humanoid")
  return ch:FindFirstChild("HumanoidRootPart") or (hum and hum.RootPart) or nil
 end
 function T.stats(p)
  local ch = p.Character
  local hum = ch and ch:FindFirstChildOfClass("Humanoid")
  local health, most = hum and hum.Health or 0, hum and hum.MaxHealth or 0
  if not hum or health <= 0 then return "Waiting for respawn", 0 end
  local k = 1
  if most > 0 and most < 1e9 then k = math.clamp(health / most, 0, 1) end
  if k ~= k then k = 1 end
  local parts = {}
  local mine, theirs = T.rootOf(Players.LocalPlayer), T.rootOf(p)
  if mine and theirs then
   local d = math.floor((mine.Position - theirs.Position).Magnitude + 0.5)
   parts[1] = d .. (d == 1 and " stud" or " studs")
  end
  if health < 1e9 then parts[#parts + 1] = math.ceil(health) .. " HP" end
  return table.concat(parts, ", "), k
 end
 function T.ranked()
  local me = Players.LocalPlayer
  local mine = T.rootOf(me)
  local cam = workspace.CurrentCamera
  local origin = mine and mine.Position or (cam and cam.CFrame.Position)
  local list, far = {}, {}
  for _, p in Players:GetPlayers() do
   local r = p ~= me and T.rootOf(p)
   if r then
    list[#list + 1] = p
    far[p] = origin and (r.Position - origin).Magnitude or 0
   end
  end
  table.sort(list, function(a, b)
   if far[a] ~= far[b] then return far[a] < far[b] end
   return a.UserId < b.UserId
  end)
  return list
 end
 function T.canSwitch(cur)
  local list = T.ranked()
  return #list > 1 or (#list == 1 and list[1] ~= cur)
 end
 function T.hint(action, p)
  if not action.stop then return nil end
  if action.id == "spectate" and uis.MouseEnabled ~= false and T.canSwitch(p) then return "Scroll to switch, tap to stop" end
  return "Tap to stop"
 end
 function T.quiet(cmd)
  local exec = _G._nv_execCmd
  if not exec then return false end
  local co = coroutine.running()
  local real = _nvL.notify
  local capturing = true
  local function mute(title, text, duration, ...)
   if capturing and coroutine.running() == co and not (type(duration) == "table" and duration.force == true) then return end
   if real then real(title, text, duration, ...) end
  end
  _nvL.notify = mute
  local last = _G._nv_lastGameCmd
  local ok, ran = pcall(exec, cmd, false)
  capturing = false
  if _nvL.notify == mute then _nvL.notify = real end
  _G._nv_lastGameCmd = last
  return ok and ran == true
 end
 function T.pick(now)
  local best
  for _, action in ACTIONS do
   local p = action.read(now)
   if p and not p.Parent then
    T.playerLeft(p)
    p = nil
   end
   local t = T.track[action.id]
   if not p then
    t = nil
    T.track[action.id] = nil
   elseif not t or t.player ~= p then
    T.seq += 1
    t = {player = p, action = action, seq = T.seq}
    T.track[action.id] = t
   end
   if t and (not best or t.seq > best.seq) then best = t end
  end
  return best
 end
 function T.refresh(best, now)
  if not best or _G._nv_islandTarget == false then
   T.shown, T.shownP, T.sig = nil, nil, nil
   if T.card and T.card.alive then T.card:close() end
   T.card = nil
   return
  end
  local action, p = best.action, best.player
  local changed = T.shown ~= action.id or T.shownP ~= p
  if not (T.card and T.card.alive) then
   if T.leaving and T.leaving.alive then T.leaving:close() end
   T.leaving = nil
   T.card = Cards.open("target", {
    live = true,
    tap = T.tap,
    wheel = T.wheel,
    hover = T.hover,
    closed = T.closed,
   })
   changed = true
   T.sig = nil
  end
  if changed then
   T.shown, T.shownP = action.id, p
   if not T.keepStats then T.hintUntil = now + HINT end
   T.keepStats = nil
  end
  local stats, k = T.stats(p)
  local hint = (now < T.hintUntil or T.hoverHint) and T.hint(action, p) or nil
  local sub = hint or (stats ~= "" and stats) or nil
  local sig = table.concat({p.UserId, action.id, p.DisplayName, sub or "", math.floor(k * 100 + 0.5)}, "|")
  if sig == T.sig then return end
  T.sig = sig
  T.card:set({
   thumb = p.UserId,
   lead = action.lead,
   title = p.DisplayName,
   sub = sub,
   meter = {k = k, tint = T.tint(k)},
  })
 end
 function T.sample()
  local now = os.clock()
  T.nextAt = now + SAMPLE
  T.refresh(T.pick(now), now)
 end
 function T.tap()
  local c = Cards.current()
  if c and c == T.leaving then
   c:close()
   return
  end
  local t = T.shown and T.track[T.shown]
  if not t or not t.action.stop then return end
  if _G._nv_haptic then _G._nv_haptic("tap") end
  T.quiet(t.action.stop)
  T.sample()
 end
 function T.wheel(z)
  local t = T.shown == "spectate" and T.track.spectate
  if not t or Cards.current() ~= T.card then return false end
  local spec = _G._nv_spec
  if not (spec and spec.retarget and spec.target == t.player) then return false end
  local now = os.clock()
  local cur = t.player
  if now - T.orderAt > ORDER_KEEP or not T.order then T.order = T.ranked() end
  for i = #T.order, 1, -1 do
   local o = T.order[i]
   if o ~= cur and not (o.Parent and T.rootOf(o)) then table.remove(T.order, i) end
  end
  local n = #T.order
  local at = table.find(T.order, cur)
  if n == 0 or (n == 1 and at) then return false end
  T.orderAt = now
  if now - T.wheelAt < WHEEL_GAP then return true end
  T.wheelAt = now
  local i
  if at then
   i = ((at - 1 + (z < 0 and 1 or -1)) % n) + 1
  else
   i = z < 0 and 1 or n
  end
  local ok = pcall(spec.retarget, T.order[i])
  if not ok then return false end
  T.hoverHint, T.hintUntil, T.keepStats = false, 0, true
  if _G._nv_haptic then _G._nv_haptic("tick") end
  T.sample()
  if T.card then T.card:bump(34, 6) end
  return true
 end
 function T.hover(on)
  if on == T.hoverHint then return end
  T.hoverHint = on
  T.nextAt = 0
 end
 function T.closed()
  if T.card and not T.card.alive then
   T.card = nil
   T.hoverHint = false
  end
 end
 function T.playerLeft(p)
  if T.gone[p] then return end
  T.gone[p] = true
  if T.aimP == p then T.aimP = nil end
  local shown = T.shownP == p and T.shown and T.track[T.shown]
  local past = shown and shown.action.past
  local allOk = true
  for _, action in ACTIONS do
   local t = T.track[action.id]
   if action.stop and ((t and t.player == p) or action.read(os.clock()) == p) then
    if not T.quiet(action.stop) then allOk = false end
   end
  end
  local card = T.card
  if card and card.alive and T.shownP == p and past and allOk and _G._nv_islandTarget ~= false then
   T.card, T.shown, T.shownP, T.sig = nil, nil, nil, nil
   T.leaving = card
   card:setHold(LEFT_HOLD)
   card:set({thumb = p.UserId, lead = past, title = p.DisplayName, sub = "They left the game"})
  end
  T.nextAt = 0
 end

 conns[#conns + 1] = Players.PlayerRemoving:Connect(function(p)
  local ok, err = pcall(T.playerLeft, p)
  if not ok then warn("Yunk target card: " .. tostring(err)) end
 end)
 local removeStep = Cards.onStep(function()
  if os.clock() >= T.nextAt then T.sample() end
 end)
 Cards.onStop(function()
  removeStep()
  T.card, T.leaving = nil, nil
 end)
end
