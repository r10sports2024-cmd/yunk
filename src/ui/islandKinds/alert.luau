return function(Cards, env)
 local _nvL = env._nvL
 local A = {
  CORAL = Color3.fromRGB(255, 96, 96),
  HOLD = 4, WINDOW = 20, MAXLIFE = 10, BREATH = 1.2, STALE = 15, INBOX = 64, GATES = 64,
  inbox = {}, gates = {}, gateCount = 0, queued = false, live = nil, closedAt = -99,
 }

 local function text(v)
  return type(v) == "string" and v ~= "" and v or nil
 end
 local function viewOf(g)
  local r = g.rec
  return {icon = r.icon or "shield", tint = A.CORAL, title = r.title, sub = r.sub, right = g.n > 1 and ("x" .. g.n) or nil}
 end
 local function show(g, now)
  g.wants, g.cardAt = nil, now
  local h
  h = Cards.open("alert", {
   hold = A.HOLD,
   view = viewOf(g),
   closed = function()
    if g.h == h then g.h, g.n = nil, 0 end
    if A.live == g then A.live = nil end
    A.closedAt = os.clock()
   end,
  })
  if h.alive then
   g.h, A.live = h, g
   Cards.ping()
  end
 end
 local function refresh(g, now)
  g.h:set(viewOf(g))
  if now - g.cardAt + A.HOLD <= A.MAXLIFE then g.h:setHold(A.HOLD) end
  g.h:bump(36, 6)
 end
 local function prune(now)
  for key, g in A.gates do
   if not g.h and not g.wants and now - g.lastHit > A.WINDOW and now - g.cardAt > A.WINDOW then
    A.gates[key] = nil
    A.gateCount -= 1
   end
  end
 end
 local function take(r, now)
  local key = r.kind .. "\0" .. (r.source or "")
  local g = A.gates[key]
  if not g then
   if A.gateCount >= A.GATES then prune(now) end
   g = {n = 0, lastHit = -99, cardAt = -99}
   A.gates[key] = g
   A.gateCount += 1
  end
  if now - g.lastHit > A.WINDOW then g.n = 0 end
  g.n += 1
  g.lastHit, g.rec = now, r
  if g.h and g.h.alive then
   refresh(g, now)
  elseif now - g.cardAt >= A.WINDOW and not g.wants then
   g.wants = now
   A.queued = true
  end
 end
 local function drainQueue(now)
  local best
  for _, g in A.gates do
   if g.wants then
    if now - g.wants > A.STALE then
     g.wants = nil
    elseif not best or g.wants < best.wants then
     best = g
    end
   end
  end
  A.queued = best ~= nil
  if best and not (A.live and A.live.h and A.live.h.alive) and now - A.closedAt >= A.BREATH then show(best, now) end
 end
 local function step()
  local list = A.inbox
  if #list == 0 and not A.queued then return end
  local now = os.clock()
  if #list > 0 then
   A.inbox = {}
   for _, r in list do take(r, now) end
  end
  if A.queued then drainQueue(now) end
 end
 local function alert(r)
  if type(r) ~= "table" or _G._nv_islandAlerts == false or not _nvL.notifEnabled then return false end
  local title = text(r.title)
  if not title then return false end
  local list = A.inbox
  if #list < A.INBOX then
   list[#list + 1] = {kind = text(r.kind) or "alert", title = title, sub = text(r.sub), source = text(r.source), icon = text(r.icon)}
  end
  return true
 end

 _G._nv_islandAlert = alert
 Cards.onStep(step)
 Cards.onStop(function()
  if _G._nv_islandAlert == alert then _G._nv_islandAlert = nil end
 end)
end
