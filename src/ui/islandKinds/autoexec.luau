return function(Cards, env)
 local _nvL = env._nvL
 local CORAL = Color3.fromRGB(255, 96, 96)
 local BAD = {"error", "fail", "invalid", "not found", "couldn", "cannot", "can't", "unable", "denied", "missing", "blocked", "enter a", "usage"}
 local NO_RIG = {"no character", "no humanoid"}
 local OUTPUT_ONLY = {ping = true, fps = true, age = true}
 local WATCHDOG = 12
 local shown

 local function failed(msg)
  local prof = _G._nv_profileRuntime
  for _, kw in (prof and prof.errorWords) or BAD do
   if msg:find(kw, 1, true) then return true end
  end
  for _, kw in NO_RIG do
   if msg:find(kw, 1, true) then return true end
  end
  return false
 end

 local function quietThreads()
  local q = _G._nv_quietThreads
  if type(q) ~= "table" then
   q = setmetatable({}, {__mode = "k"})
   _G._nv_quietThreads = q
  end
  return q
 end

 local function show(list)
  if _nvL.notifEnabled == false or type(list) ~= "table" or #list == 0 or not _G._nv_lazyFluent then return nil end
  if shown and shown.alive then shown:close() end
  local st = {n = #list, rows = {}, lastMark = os.clock(), finished = false, timedOut = false}
  for i, raw in list do
   local cmd = tostring(raw)
   local name, args = cmd:match("^%s*(%S+)%s*(.-)%s*$")
   st.rows[i] = {key = i, icon = "code", name = name or cmd, args = args or "", cmd = cmd}
  end
  local more = st.n > 2
  local h

  local function view()
   local fine, bad = {}, {}
   for _, r in st.rows do
    if r.status == "dismiss" then bad[#bad + 1] = r else fine[#fine + 1] = r end
   end
   local failed = #bad > 0
   local allBad = #fine == 0
   local pick = allBad and bad or fine
   local full, bare = {}, {}
   for i = 1, math.min(2, #pick) do full[i], bare[i] = pick[i].cmd, pick[i].name end
   local sub
   if not more then
    if allBad then
     sub = bad[1].detail
    elseif failed then
     sub = bad[1].detail or ("Couldn't run " .. bad[1].name)
    end
   end
   local status = "bars"
   if st.finished then
    status = failed and "dismiss" or "check"
   elseif st.timedOut then
    status = failed and "dismiss" or nil
   end
   return {
    icon = "code",
    lead = allBad and "Couldn't run" or (st.timedOut and "Still running" or "Autoexecuted"),
    title = table.concat(full, ", "),
    titleShort = table.concat(bare, ", "),
    right = more and ("+" .. (st.n - #full)) or nil,
    sub = sub,
    subTint = not more and CORAL or nil,
    hint = more,
    status = status,
    count = failed and (#bad .. " failed") or (st.n .. (st.n == 1 and " command" or " commands")),
    countTint = failed and CORAL or nil,
    rows = more and st.rows or nil,
   }
  end
  local function holdFor() return more and 7 or 4.5 end
  local removeWatch

  local function mark(i, ok, said)
   local r = st.rows[i]
   if not r or not h.alive then return end
   r.status = ok and "check" or "dismiss"
   r.detail = not ok and said or nil
   st.lastMark = os.clock()
   if st.timedOut and not st.finished then
    st.timedOut = false
    h:setHold(nil)
   end
   if ok then h:bump(44, 8) else h:bump(0, 0) end
   h:set(view())
   if not ok and st.finished and _G._nv_haptic then _G._nv_haptic("error") end
  end
  local function run(i, cmd)
   local said
   local co = coroutine.running()
   local real = _nvL.notify
   local capturing = true
   local function capture(title, text, duration, ...)
    if not capturing or coroutine.running() ~= co or (type(duration) == "table" and duration.force == true) then
     real(title, text, duration, ...)
     return
    end
    if said then return end
    local msg = (tostring(title or "") .. " " .. tostring(text or "")):lower()
    if failed(msg) then
     said = tostring(text or title)
    elseif OUTPUT_ONLY[_G._nvRunningCmd] then
     real(title, text, duration, ...)
    end
   end
   _nvL.notify = capture
   local quiet = quietThreads()
   quiet[co] = true
   local ok, ran = pcall(_G._nv_autoexecRun or _G._nv_execCmd, cmd, false)
   quiet[co] = nil
   capturing = false
   if _nvL.notify == capture then _nvL.notify = real end
   if ok and ran == nil then said = said or "Unknown command" end
   if not ok then said = said or tostring(ran) end
   local good = ok and ran == true and not said
   if h.alive then
    mark(i, good, said)
   elseif not good and _nvL.notify then
    pcall(_nvL.notify, "Couldn't run " .. tostring(cmd), said or "Autoexec")
   end
  end
  local function finish()
   if st.finished or not h.alive then return end
   st.finished = true
   st.timedOut = false
   if removeWatch then removeWatch(); removeWatch = nil end
   local v = view()
   h:set(v)
   h:setHold(holdFor())
   if _G._nv_haptic then _G._nv_haptic(v.status == "dismiss" and "error" or "success") end
  end

  h = Cards.open("autoexec", {
   live = true,
   tap = not more and function() h:close() end or nil,
   closed = function()
    if removeWatch then removeWatch(); removeWatch = nil end
   end,
  })
  shown = h
  h:set(view())
  removeWatch = Cards.onStep(function()
   if st.timedOut or st.finished or not h.alive then return end
   if os.clock() - st.lastMark > WATCHDOG then
    st.timedOut = true
    h:set(view())
    h:setHold(holdFor())
   end
  end)
  Cards.ping()
  return {run = run, finish = finish}
 end

 _G._nv_islandAutoexec = show
 Cards.onStop(function()
  if _G._nv_islandAutoexec == show then _G._nv_islandAutoexec = nil end
 end)
end
