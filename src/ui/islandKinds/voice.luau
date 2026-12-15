return function(Cards, env)
 local CORAL = Color3.fromRGB(255, 96, 96)
 local V = {
  TICK = 0.1, SLOW = 1, IDLE_SLOW = 5, POLL = 0.5, ROSTER = 5, HOLD = 4, ACTIVE = 1.2, MIC_SHOW = 3,
  TALK = 0.012, SUSTAIN = 2, FULL = 0.2, WINDOW = 30, WINDOWS = 4, SWITCH = 0.6, LOUDER = 0.15, STUCK = 10,
  E_AFTER = 3, RETRY = 5, BYPASS_REST = 3, ARMED = 20, MGR_RETRY = 30,
  recs = {}, conns = {}, sig = {}, muted = {}, order = {}, rowsList = {}, on = false, stopped = false,
  nextTick = 0, nextSlow = 0, pollAt = 0, rosterAt = 0, rung = "E", quiet = 0, eStreak = 0,
  scanAt = 1, pushM = -1,
 }

 local function index(o, k) return o[k] end
 local function assign(o, k, v) o[k] = v end
 local function get(o, k)
  if o == nil then return nil end
  local ok, v = pcall(index, o, k)
  if ok then return v end
  return nil
 end
 local function put(o, k, v)
  return (pcall(assign, o, k, v))
 end
 local function call(o, name, ...)
  local fn = get(o, name)
  if fn == nil then return false, "missing" end
  return pcall(fn, o, ...)
 end
 local function drop(c)
  if c then pcall(function() c:Disconnect() end) end
 end
 local function destroy(o)
  if o then pcall(function() o:Destroy() end) end
 end
 local function listen(o, signal, fn)
  local sig = get(o, signal)
  if sig == nil then return nil end
  local ok, c = pcall(function() return sig:Connect(fn) end)
  return ok and c or nil
 end
 local function isA(o, cls)
  local ok, res = pcall(function() return o:IsA(cls) end)
  return ok and res == true
 end
 local function same(a, b)
  if a == nil or b == nil then return false end
  if a == b then return true end
  local fn = _G._nv_sameInst
  if type(fn) ~= "function" then return false end
  local ok, res = pcall(fn, a, b)
  return ok and res == true
 end
 local function randName()
  local buf = table.create(14)
  for i = 1, 14 do
   buf[i] = string.char(math.random(97, 122))
  end
  return table.concat(buf)
 end
 local function haptic(kind)
  if _G._nv_haptic then pcall(_G._nv_haptic, kind) end
 end

 function V.makeSource()
  local function ref(o)
   local c = _G._nv_cloneref
   if type(c) == "function" then
    local ok, r = pcall(c, o)
    if ok and r then return r end
   end
   return o
  end
  return {
   clock = os.clock,
   service = function(name)
    local ok, s = pcall(function() return game:GetService(name) end)
    if ok and s then return ref(s) end
    return nil
   end,
   new = function(cls) return Instance.new(cls) end,
   manager = function()
    local core = game:GetService("CoreGui")
    local gui = core:FindFirstChild("RobloxGui")
    local mods = gui and gui:FindFirstChild("Modules")
    local folder = mods and mods:FindFirstChild("VoiceChat")
    local mod = folder and folder:FindFirstChild("VoiceChatServiceManager")
    if not mod then return nil end
    return require(mod)
   end,
  }
 end
 local Src = V.makeSource()
 function V.now() return Src.clock() end

 function V.readApi()
  local raw = get(V.vcs, "UseAudioApi")
  if raw == nil then V.api = nil; return end
  V.api = tostring(raw):match("([%w_]+)$")
 end
 function V.readState()
  local was = V.state
  local raw = get(V.vci, "VoiceChatState")
  V.state = raw ~= nil and tostring(raw):match("([%w_]+)$") or nil
  if was == "Joined" and V.state ~= "Joined" then
   for _, r in V.recs do r.sig = false end
  end
 end
 function V.settling(now)
  if (V.phase == "armed" or V.phase == "left") and V.armedUntil and now < V.armedUntil then return true end
  return V.restUntil ~= nil and now < V.restUntil
 end

 function V.meterHost()
  local fn = _G._nv_getHui
  if type(fn) == "function" then
   local ok, h = pcall(fn)
   if ok and h then return h end
  end
  return Src.service("CoreGui")
 end
 function V.ensureFolder()
  if V.folder and get(V.folder, "Parent") ~= nil then return V.folder end
  V.folder = nil
  destroy(_G._nv_voiceFolder)
  _G._nv_voiceFolder = nil
  local host = V.meterHost()
  if not host then return nil end
  local made, f = pcall(Src.new, "Folder")
  if not made or not f then return nil end
  put(f, "Name", randName())
  if not put(f, "Parent", host) then destroy(f); return nil end
  V.folder = f
  _G._nv_voiceFolder = f
  return f
 end
 function V.soleInput(analyzer, dev)
  local ok, inputs = call(analyzer, "GetConnectedWires", "Input")
  if not ok or type(inputs) ~= "table" or #inputs ~= 1 then return false end
  return same(get(inputs[1], "SourceInstance"), dev)
 end
 function V.wire(rec, now)
  local dev = rec.dev
  rec.retryAt = now + V.RETRY
  local ok, wires = pcall(function() return dev:GetConnectedWires("Output") end)
  if not ok or type(wires) ~= "table" then
   return
  end
  for _, w in wires do
   local target = get(w, "TargetInstance")
   if target and isA(target, "AudioAnalyzer") and get(w, "Parent") ~= nil and get(target, "Parent") ~= nil and V.soleInput(target, dev) then
    rec.analyzer, rec.link, rec.owned, rec.connected = target, w, false, get(w, "Connected")
    return
   end
  end
  local folder = V.ensureFolder()
  if not folder then
   return
  end
  local madeA, analyzer = pcall(Src.new, "AudioAnalyzer")
  local madeW, link = pcall(Src.new, "Wire")
  if not madeA or not madeW or not analyzer or not link then
   if madeA then destroy(analyzer) end
   if madeW then destroy(link) end
   return
  end
  put(analyzer, "Name", randName())
  put(link, "Name", randName())
  local good = put(analyzer, "Parent", folder)
   and put(link, "SourceInstance", dev)
   and put(link, "TargetInstance", analyzer)
   and put(link, "Parent", folder)
  if not good then
   destroy(link)
   destroy(analyzer)
   return
  end
  rec.analyzer, rec.link, rec.owned, rec.connected = analyzer, link, true, get(link, "Connected")
 end
 function V.unwire(rec)
  if rec.owned then
   destroy(rec.link)
   destroy(rec.analyzer)
  end
  rec.analyzer, rec.link, rec.owned, rec.connected, rec.hot = nil, nil, false, nil, 0
 end
 function V.applyMute(rec)
  local m = V.muted[rec.uid]
  if m and m.prop and rec.dev then put(rec.dev, m.prop, true) end
 end
 function V.bind(rec, dev, now)
  if rec.dev == dev then return end
  V.unbind(rec)
  rec.dev, rec.heardAt = dev, nil
  rec.devConn = listen(dev, "AncestryChanged", function()
   if rec.dev == dev and get(dev, "Parent") == nil then
    V.unbind(rec)
    rec.dirty = true
   end
  end)
  V.wire(rec, now)
  V.applyMute(rec)
  V.readDevice(rec)
  V.dirty = true
  V.count()
 end
 function V.unbind(rec)
  drop(rec.devConn)
  rec.devConn = nil
  V.unwire(rec)
  if rec.dev then V.dirty = true end
  rec.dev, rec.level, rec.devMuted, rec.devActive = nil, 0, nil, nil
  V.count()
 end
 function V.count()
  local analyzers = 0
  for _, r in V.recs do
   if r.analyzer then analyzers += 1 end
  end
  V.analyzers = analyzers
 end
 function V.readDevice(rec)
  local dev = rec.dev
  if not dev then return end
  rec.devMuted = get(dev, "Muted")
  rec.devActive = get(dev, "Active")
  if rec.link then rec.connected = get(rec.link, "Connected") end
  if rec.devMuted == false and V.selfDevMuted == dev then V.selfDevMuted = nil end
 end
 function V.find(rec)
  local p = rec.p
  local ok, found = call(p, "FindFirstChildWhichIsA", "AudioDeviceInput")
  found = ok and found or nil
  if not found and not rec.self then
   local okDeep, deep = call(p, "FindFirstChildWhichIsA", "AudioDeviceInput", true)
   found = okDeep and deep or nil
  end
  if not found then
   local char = get(p, "Character")
   if char then
    local okChar, inChar = call(char, "FindFirstChildWhichIsA", "AudioDeviceInput", true)
    found = okChar and inChar or nil
   end
  end
  return found
 end
 function V.scan(rec, now)
  rec.dirty = false
  if rec.dev then
   if get(rec.dev, "Parent") ~= nil then return end
   V.unbind(rec)
  end
  local found = V.find(rec)
  if not found then return end
  local target = rec
  local owner = get(found, "Player")
  local ownerId = owner and get(owner, "UserId")
  if ownerId and ownerId ~= rec.uid and V.recs[ownerId] then target = V.recs[ownerId] end
  if not target.dev then V.bind(target, found, now) end
 end

 function V.reading(rec, rms, peak, now)
  local top = math.max(rms, peak)
  if top > 0 then
   rec.heardAt = now
   if rec.self then
    if not V.selfHeard then V.selfHeard = true; V.evidence = true end
   elseif not V.remoteHeard then
    V.remoteHeard, V.quiet, V.windowAt, V.evidence = true, 0, nil, true
   end
  end
  local aim = math.clamp(math.sqrt(math.max(rms, 0) / V.FULL), 0, 1)
  rec.level = rec.level + (aim - rec.level) * (aim > rec.level and 0.7 or 0.35)
  if rec.level < 0.004 then rec.level = 0 end
  if rms >= V.TALK then
   rec.hot = (rec.hot or 0) + 1
   if rec.hot >= V.SUSTAIN then rec.lastTalk = now end
  else
   rec.hot = 0
  end
 end
 function V.sample(now)
  for _, rec in V.recs do
   local a = rec.analyzer
   if a then
    local ok, rms = pcall(index, a, "RmsLevel")
    if ok and type(rms) == "number" then
     local okP, peak = pcall(index, a, "PeakLevel")
     V.reading(rec, rms, okP and type(peak) == "number" and peak or 0, now)
    end
   end
   if V.rung == "C" then
    rec.level = rec.sig and 1 or 0
    if rec.sig then rec.lastTalk = now end
   end
  end
 end
 function V.quietTick(now)
  if V.remoteHeard or V.settling(now) then return end
  local eligible = false
  for _, rec in V.recs do
   if not rec.self and rec.analyzer and rec.connected == true and rec.devMuted ~= true and rec.devActive ~= false then
    eligible = true
    break
   end
  end
  if not eligible then return end
  V.windowAt = V.windowAt or now
  if now - V.windowAt >= V.WINDOW then
   V.quiet += 1
   V.windowAt = now
  end
 end

 function V.parseParticipants(raw)
  if type(raw) ~= "table" then
   return nil
  end
  local ids = {}
  for k, v in raw do
   local id
   if type(v) == "number" then
    id = v
   elseif type(v) == "string" then
    id = tonumber(v)
   elseif type(v) == "table" then
    id = tonumber(v.userId or v.UserId or v.user_id or v.id)
   elseif typeof(v) == "Instance" then
    id = get(v, "UserId")
   end
   if not id and type(k) == "string" then id = tonumber(k) end
   if id then ids[id] = true end
  end
  return ids
 end
 function V.applyParticipants(ids)
  if not ids then return end
  for uid, rec in V.recs do
   local inside = rec.self or ids[uid] == true
   if rec.inVoice ~= inside then
    rec.inVoice = inside
    V.dirty = true
   end
  end
 end
 function V.setPaused(paused, now)
  if paused == V.paused then return end
  local had = V.paused ~= nil
  V.paused = paused
  V.dirty = true
  if had and V.rung == "D" and not V.settling(now) then V.micUntil = now + V.MIC_SHOW end
 end
 function V.legacyPoll(now)
  if not V.vci then return end
  if V.polling then
   if now - V.pollStart > V.STUCK then V.legacyHung = true end
   return
  end
  if now < V.pollAt then return end
  V.pollAt = now + V.POLL
  local wantRoster = now >= V.rosterAt
  if wantRoster then V.rosterAt = now + V.ROSTER end
  V.polling, V.pollStart = true, now
  local gen = V.gen
  task.spawn(function()
   local okP, paused = call(V.vci, "IsPublishPaused")
   local okG, list
   if wantRoster then okG, list = call(V.vci, "GetParticipants") end
   if gen ~= V.gen or V.stopped then return end
   V.polling = false
   V.legacyHung = false
   V.pausedOk = okP and type(paused) == "boolean"
   if wantRoster then V.partOk = okG end
   if V.pausedOk then V.setPaused(paused, V.now()) end
   if wantRoster and okG then V.applyParticipants(V.parseParticipants(list)) end
   V.legacyOk = V.pausedOk or V.partOk == true
  end)
 end
 function V.onActivity(info, second)
  local uid, active = V.lpId, nil
  if type(info) == "table" then
   uid = tonumber(info.userId or info.UserId) or uid
   active = info.isActive
   if active == nil then active = info.isSignalActive end
   if active == nil then active = info.active end
  elseif type(info) == "boolean" then
   active = info
  elseif type(info) == "number" and type(second) == "boolean" then
   uid, active = info, second
  end
  if type(active) ~= "boolean" then return end
  V.signal(uid, active)
 end
 function V.signal(uid, active)
  local rec = V.recs[uid]
  if not rec then return end
  rec.sig = active
  if active then rec.lastTalk = V.now() end
 end
 function V.onParticipants(left, joined, updated)
  if type(left) == "table" then
   for _, id in left do
    local rec = V.recs[tonumber(id) or -1]
    if rec and not rec.self then rec.inVoice, rec.sig = false, false; V.dirty = true end
   end
  end
  if type(joined) == "table" then
   for _, id in joined do
    local rec = V.recs[tonumber(id) or -1]
    if rec and not rec.inVoice then rec.inVoice = true; V.dirty = true end
   end
  end
  if type(updated) == "table" then
   for _, st in updated do
    if type(st) == "table" then
     local uid = tonumber(st.userId or st.UserId)
     if uid and type(st.isSignalActive) == "boolean" then V.signal(uid, st.isSignalActive) end
    end
   end
  end
 end
 function V.bindSignals()
  if V.sigTried or not V.vci then return end
  V.sigTried = true
  V.sig.parts = listen(V.vci, "ParticipantsStateChanged", function(...)
   pcall(V.onParticipants, ...)
  end)
  V.sig.mic = listen(V.vci, "PlayerMicActivitySignalChange", function(...)
   pcall(V.onActivity, ...)
  end)
 end
 function V.connectState()
  drop(V.stateConn)
  V.stateConn = listen(V.vci, "StateChanged", function()
   V.pollAt = 0
  end)
 end
 function V.releaseState()
  drop(V.stateConn)
  V.stateConn = nil
 end
 function V.bypassWatch(now)
  local mode = _G._nvVcbMode
  if V.phase == "armed" or V.phase == "left" then V.readState() end
  if mode ~= V.mode then
   local was = V.mode
   V.mode = mode
   if mode and not was then
    V.phase, V.armedUntil = "armed", now + V.ARMED
    V.releaseState()
   elseif not mode then
    V.phase = nil
    V.connectState()
    V.restUntil = now + V.BYPASS_REST
   end
  end
  if V.phase == "armed" and V.state ~= nil and V.state ~= "Joined" then
   V.phase, V.armedUntil = "left", now + V.ARMED
  elseif V.phase == "left" and V.state == "Joined" then
   V.phase = "done"
   V.restUntil = now + V.BYPASS_REST
   V.reconnectAt = now + V.BYPASS_REST
  end
  if V.reconnectAt and now >= V.reconnectAt then
   V.reconnectAt = nil
   V.connectState()
  end
 end

 function V.decide(now)
  local prior = V.rung
  local rung = V.ladder(now)
  if V.settling(now) and prior ~= "E" then return end
  if rung == "E" and prior ~= "E" then
   V.eStreak += 1
   if V.eStreak < V.E_AFTER then return end
  else
   V.eStreak = 0
  end
  if rung ~= prior then
   V.rung = rung
   V.dirty = true
   if rung == "E" and V.h then V.h:close() end
  end
 end
 function V.ladder(now)
  if V.selfEnabled == false and not V.selfHeard and not V.remoteHeard then return "E" end
  local joined = V.state == nil or V.state == "Joined" or V.settling(now)
  local hasC = joined and (V.sig.parts ~= nil or V.sig.mic ~= nil)
  local hasD = joined and V.legacyOk == true and not V.legacyHung
  if (V.analyzers or 0) > 0 then
   local proven = V.selfHeard or V.remoteHeard
   if V.api == "Enabled" or V.api == nil or proven or not (hasC or hasD) then
    if V.remoteHeard then return "A" end
    if V.quiet >= V.WINDOWS then return "B" end
    return "A"
   end
  end
  if hasC then return "C" end
  if hasD then return "D" end
  return "E"
 end

 function V.addPlayer(p)
  local uid = get(p, "UserId")
  if not uid or V.recs[uid] then return end
  local rec = {
   p = p, uid = uid, self = uid == V.lpId, name = get(p, "DisplayName") or get(p, "Name") or tostring(uid),
   level = 0, lastTalk = -1000, retryAt = 0, dirty = true, sig = false, inVoice = uid == V.lpId,
  }
  V.recs[uid] = rec
  rec.childConn = listen(p, "ChildAdded", function() rec.dirty = true end)
  rec.charConn = listen(p, "CharacterAdded", function() rec.dirty = true end)
  V.dirty = true
 end
 function V.removePlayer(p)
  local uid = get(p, "UserId")
  local rec = uid and V.recs[uid]
  if not rec then return end
  V.unbind(rec)
  drop(rec.childConn)
  drop(rec.charConn)
  V.recs[uid] = nil
  local m = V.muted[uid]
  if m and m.via == "sub" and V.vci then
   task.spawn(function() call(V.vci, "SubscribePause", uid, false) end)
  end
  V.muted[uid] = nil
  if V.talker == rec then V.talker = nil end
  V.dirty = true
  V.count()
 end
 function V.setup()
  if V.on or V.stopped then return end
  V.gen = (V.gen or 0) + 1
  V.players = Src.service("Players")
  V.lp = get(V.players, "LocalPlayer")
  V.lpId = get(V.lp, "UserId")
  if not V.lp or not V.lpId then return end
  V.vcs = Src.service("VoiceChatService")
  V.vci = Src.service("VoiceChatInternal")
  V.on = true
  V.rung, V.quiet, V.windowAt, V.eStreak = "E", 0, nil, 0
  V.selfHeard, V.remoteHeard, V.evidence = false, false, false
  V.paused, V.pausedOk, V.partOk, V.legacyOk, V.legacyHung, V.polling = nil, nil, nil, nil, false, false
  V.pollAt, V.rosterAt, V.nextSlow, V.micUntil, V.talker, V.lastAny = 0, 0, 0, nil, nil, nil
  V.mode, V.phase, V.restUntil, V.reconnectAt, V.armedUntil = _G._nvVcbMode, nil, nil, nil, nil
  if V.mode then V.phase = "done" end
  V.sigTried, V.mgr, V.mgrAt, V.selfVia, V.selfErr = false, nil, nil, nil, nil
  V.conns.added = listen(V.players, "PlayerAdded", function(p)
   pcall(V.addPlayer, p)
  end)
  V.conns.removing = listen(V.players, "PlayerRemoving", function(p)
   pcall(V.removePlayer, p)
  end)
  local ok, list = call(V.players, "GetPlayers")
  if ok and type(list) == "table" then
   for _, p in list do V.addPlayer(p) end
  end
  V.readApi()
  V.readState()
  V.count()
  if not V.mode and V.vci then V.connectState() end
  if V.vcs and V.selfEnabled == nil then
   local gen = V.gen
   task.spawn(function()
    local got, res = call(V.vcs, "IsVoiceEnabledForUserIdAsync", V.lpId)
    if gen == V.gen and got and type(res) == "boolean" then V.selfEnabled = res end
   end)
  end
 end
 function V.releaseMutes()
  for uid, m in V.muted do
   local rec = V.recs[uid]
   if m.prop and rec and rec.dev then
    put(rec.dev, m.prop, false)
   elseif m.via == "sub" and V.vci then
    task.spawn(function() call(V.vci, "SubscribePause", uid, false) end)
   end
  end
  table.clear(V.muted)
 end
 function V.restoreSelf()
  local dev = V.selfDevMuted
  V.selfDevMuted = nil
  if not dev or get(dev, "Parent") == nil or get(dev, "Muted") ~= true then return end
  if not put(dev, "Muted", false) then return end
  local _nvL = env and env._nvL
  local notify = _nvL and _nvL.notify
  if type(notify) == "function" and get(dev, "Active") == true and V.paused ~= true then
   pcall(notify, "Voice chat", "Your mic is live again")
  end
 end
 function V.teardown()
  V.releaseMutes()
  V.restoreSelf()
  V.gen = (V.gen or 0) + 1
  if V.h then V.h:close() end
  V.h = nil
  for _, rec in V.recs do
   V.unwire(rec)
   drop(rec.devConn)
   drop(rec.childConn)
   drop(rec.charConn)
  end
  table.clear(V.recs)
  for k, c in V.conns do drop(c); V.conns[k] = nil end
  for k, c in V.sig do drop(c); V.sig[k] = nil end
  V.releaseState()
  destroy(V.folder)
  if _G._nv_voiceFolder == V.folder then _G._nv_voiceFolder = nil end
  V.folder = nil
  V.on, V.rung, V.talker = false, "E", nil
  V.analyzers = 0
  V.polling = false
 end

 function V.micMuted()
  local me = V.recs[V.lpId]
  if me and me.dev and me.devMuted == true then return true end
  local mgr = V.mgr
  if mgr and not V.mode then
   local v = get(mgr, "localMuted")
   if type(v) == "boolean" then return v end
  end
  if me and me.dev and (V.rung == "A" or V.rung == "B") then
   if me.devActive == false then return true end
   if V.mode and V.paused ~= nil then return V.paused end
   if me.devMuted == false then return false end
  end
  return V.paused
 end
 function V.resolveManager()
  local now = V.now()
  if V.mgr or (V.mgrAt and now < V.mgrAt) then return end
  V.mgrAt = now + V.MGR_RETRY
  task.spawn(function()
   local got, mod = pcall(Src.manager or function() return nil end)
   if not got or mod == nil then
    return
   end
   local m = get(mod, "default") or mod
   if type(get(m, "ToggleMic")) ~= "function" or get(m, "service") == nil or type(get(m, "localMuted")) ~= "boolean" then
    return
   end
   local me = V.recs[V.lpId]
   local seen
   if me and me.dev and me.devActive ~= nil then
    seen = not me.devActive
   elseif V.paused ~= nil then
    seen = V.paused
   end
   if seen ~= nil and seen ~= get(m, "localMuted") then
    return
   end
   V.mgr = m
   V.dirty = true
  end)
 end
 function V.toggleSelf()
  if V.selfBusy then return end
  V.selfBusy = true
  haptic("tap")
  local want = not (V.micMuted() == true)
  local me = V.recs[V.lpId]
  task.spawn(function()
   local done, via = false, nil
   local cleared = not want and me and me.dev and me.devMuted == true and put(me.dev, "Muted", false)
   if cleared then V.selfDevMuted = nil end
   if V.mode then
    if type(_G._nvVcb2SetMuted) == "function" then
     done = pcall(_G._nvVcb2SetMuted, want)
     via = "bypass"
    end
    if not done then done = (call(V.vci, "PublishPause", want)); via = "pause" end
    if done and type(_G._nvVcbSyncMuted) == "function" then pcall(_G._nvVcbSyncMuted, want) end
   else
    if cleared then done, via = true, "device" end
    if not done and V.mgr then
     done = (call(V.mgr, "ToggleMic"))
     via = "manager"
     if not done then V.mgr = nil end
    end
    if not done and me and me.dev and (V.rung == "A" or V.rung == "B") then
     done = put(me.dev, "Muted", want)
     via = "device"
     if done then V.selfDevMuted = want and me.dev or nil end
    end
    if not done and V.vci then
     done = (call(V.vci, "PublishPause", want))
     via = "pause"
    end
   end
   V.selfBusy = false
   V.selfVia = done and via or nil
   V.selfErr = not done
   if me then V.readDevice(me) end
   if done and via ~= "device" and via ~= "manager" then V.setPaused(want, V.now()) end
   V.dirty = true
  end)
 end
 function V.deviceMute(rec, on)
  local dev = rec.dev
  if not dev then return false end
  local m = V.muted[rec.uid]
  local prop = m and m.prop
  local list = prop and {prop} or {"MutedByLocalUser", "Muted"}
  for _, name in list do
   if type(get(dev, name)) == "boolean" and put(dev, name, on) and get(dev, name) == on then
    return true, name
   end
  end
  return false
 end
 function V.toggleOther(rec)
  if rec.busy then return end
  rec.busy = true
  haptic("tap")
  local uid = rec.uid
  local had = V.muted[uid]
  local want = had == nil
  task.spawn(function()
   local done, prop, via = false, nil, nil
   local api = rec.dev and (V.rung == "A" or V.rung == "B")
   if had and had.prop then
    done, prop = V.deviceMute(rec, want)
    via = "device"
   elseif api and not had then
    done, prop = V.deviceMute(rec, want)
    via = "device"
   end
   if not done and V.vci then
    done = (call(V.vci, "SubscribePause", uid, want))
    prop, via = nil, "sub"
   end
   rec.busy = false
   rec.muteErr = not done
   if done then
    V.muted[uid] = want and {via = via, prop = prop, at = V.now(), sure = via == "sub" and (V.rung == "C" or V.rung == "D")} or nil
   end
   V.dirty = true
  end)
 end

 function V.inRoster(rec)
  if rec.self then return false end
  if V.rung == "A" or V.rung == "B" then return rec.dev ~= nil end
  return rec.inVoice == true
 end
 function V.sorted()
  local list = {}
  for _, rec in V.recs do
   if V.inRoster(rec) then list[#list + 1] = rec end
  end
  table.sort(list, function(a, b)
   if a.lastTalk ~= b.lastTalk then return a.lastTalk > b.lastTalk end
   local an, bn = a.name:lower(), b.name:lower()
   if an ~= bn then return an < bn end
   return a.uid < b.uid
  end)
  return list
 end
 function V.frozenList()
  local keep, seen = {}, {}
  for _, rec in V.order do
   if V.recs[rec.uid] == rec and V.inRoster(rec) then
    keep[#keep + 1] = rec
    seen[rec] = true
   end
  end
  for _, rec in V.sorted() do
   if not seen[rec] then keep[#keep + 1] = rec end
  end
  return keep
 end
 function V.stillHeard(rec, m)
  return rec.heardAt ~= nil and rec.heardAt > m.at + 1.5
 end
 function V.levelFor(rec)
  local m = V.muted[rec.uid]
  if m and not V.stillHeard(rec, m) then return nil end
  if V.rung == "A" then return rec.analyzer and rec.level or nil end
  if V.rung == "B" then return rec.self and rec.analyzer and rec.level or nil end
  if V.rung == "C" then return rec.sig and 1 or 0 end
  return nil
 end
 function V.selfRow()
  local me = V.recs[V.lpId]
  local muted = V.micMuted()
  local detail
  if V.selfErr then
   detail = "Couldn't change your mic"
  elseif muted == true and not V.mode and me and me.dev and me.devMuted ~= true and me.devActive == false then
   detail = "Unmute from the top bar"
  elseif V.selfVia == "device" and me and me.devMuted == true then
   detail = "Top bar icon may not match"
  end
  local row = me and me.row or {key = "self"}
  row.key, row.name = "self", "You"
  row.icon = muted == true and "micoff" or "mic"
  row.thumb = V.lp and get(V.lp, "UserId") or nil
  row.tint = muted == true and CORAL or nil
  row.args = muted == true and "Mic muted" or (muted == false and "Mic on" or nil)
  row.detail = detail
  row.level = me and V.levelFor(me) or nil
  local canTap = V.mgr ~= nil or (me and me.dev ~= nil and (V.rung == "A" or V.rung == "B")) or V.pausedOk == true
  row.onTap = canTap and V.toggleSelf or nil
  if me then me.row = row end
  return row
 end
 function V.otherRow(rec)
  local m = V.muted[rec.uid]
  local detail
  if rec.muteErr then
   detail = m and "Couldn't unmute them" or "Couldn't mute them"
  elseif m then
   if V.stillHeard(rec, m) then
    detail = "Still getting audio from them"
   elseif not m.sure then
    detail = "Mute not confirmed"
   end
  end
  local row = rec.row or {key = rec.uid, onTap = function() V.toggleOther(rec) end}
  row.thumb, row.name = rec.uid, rec.name
  row.args = m and "Muted" or nil
  row.status = m and "dismiss" or nil
  row.detail = detail
  row.level = V.levelFor(rec)
  rec.row = row
  return row
 end
 function V.buildRows()
  local list = V.rowsOpen and V.frozenList() or V.sorted()
  V.order = list
  local rows = {V.selfRow()}
  for _, rec in list do rows[#rows + 1] = V.otherRow(rec) end
  V.rowsList = rows
  V.inCount = #list + 1
 end
 function V.activeCount(now, except)
  local n = 0
  for _, rec in V.recs do
   if rec ~= except and V.canTalk(rec) and now - rec.lastTalk <= V.ACTIVE then n += 1 end
  end
  return n
 end
 function V.canTalk(rec)
  if V.muted[rec.uid] then return false end
  if rec.self then return V.micMuted() ~= true end
  if V.rung == "B" then return false end
  return true
 end
 function V.pickTalker(now)
  local best, recent, lastAny = nil, nil, nil
  for _, rec in V.recs do
   if V.canTalk(rec) then
    if not lastAny or rec.lastTalk > lastAny then lastAny = rec.lastTalk end
    if now - rec.lastTalk <= V.ACTIVE and (not best or rec.level > best.level or (rec.level == best.level and rec.uid < best.uid)) then best = rec end
    if not recent or rec.lastTalk > recent.lastTalk then recent = rec end
   end
  end
  V.lastAny = lastAny
  local cur = V.talker
  if cur and V.recs[cur.uid] ~= cur then cur = nil end
  if cur and not V.canTalk(cur) then cur = nil end
  local want = best or recent
  if want and cur and want ~= cur then
   if not best then
    want = cur
   elseif now - cur.lastTalk <= V.ACTIVE then
    if best.level < cur.level + V.LOUDER then
     want, V.rival = cur, nil
    else
     if V.rival ~= best then V.rival, V.rivalAt = best, now end
     if now - V.rivalAt < V.SWITCH then want = cur end
    end
   end
  end
  if not want or now - want.lastTalk > V.HOLD then want = cur end
  if want ~= V.talker then
   local had = V.talker
   V.talker, V.rival = want, nil
   if had and want and V.h then V.h:bump(20, 0) end
   V.dirty = true
  end
 end
 function V.compact(now)
  local rung = V.rung
  local count = V.inCount and (V.inCount .. " in voice") or nil
  if rung == "B" then count = "No levels for others" end
  local view
  if rung == "D" then
   local muted = V.micMuted()
   view = {
    icon = muted == true and "micoff" or "mic",
    thumb = V.lp and get(V.lp, "UserId") or nil,
    tint = muted == true and CORAL or nil,
    title = muted == true and "Mic muted" or "Mic on",
    sub = (V.inCount or 1) > 1 and (V.inCount .. " in voice") or nil,
   }
  else
   local t = V.talker
   if t then
    local others = V.activeCount(now, t)
    local live = now - t.lastTalk <= V.ACTIVE
    view = {
     thumb = t.uid,
     title = t.self and "You" or t.name,
     sub = others > 0 and (others .. " more talking") or (live and "Talking" or "Just talked"),
     meter = {k = t.level},
    }
   else
    view = {icon = "mic", thumb = V.lp and get(V.lp, "UserId") or nil, title = "Voice chat"}
   end
  end
  view.count = count
  view.rows = V.rowsList
  return view
 end
 function V.lifecycle(now)
  local rung = V.rung
  local want = false
  if rung == "D" then
   want = V.micUntil ~= nil and now < V.micUntil
  elseif rung == "A" or rung == "B" or rung == "C" then
   want = V.lastAny ~= nil and now - V.lastAny <= V.HOLD
  end
  local h = V.h
  if h and not h.alive then
   h, V.h = nil, nil
  end
  if want and not h then
   V.buildRows()
   V.h = Cards.open("voice", {
    priority = Cards.PRIORITY and Cards.PRIORITY.voice or 40,
    live = true,
    view = V.compact(now),
    hover = function(on) V.hover = on end,
    rowsOpen = function(on)
     V.rowsOpen = on
     if on then
      V.resolveManager()
      V.order = V.sorted()
      V.buildRows()
     end
     V.dirty = true
    end,
    closed = function()
     V.h, V.rowsOpen, V.hover = nil, false, false
    end,
   })
   V.dirty, V.pushKey, V.pushM = true, nil, -1
  elseif h and not want and not V.rowsOpen and not V.hover then
   h:close()
  end
 end
 function V.push(now)
  local h = V.h
  if not h or not h.alive then return end
  local t = V.talker
  local m = t and t.level or 0
  local levelMoved = false
  if V.rowsOpen then
   for _, r in V.rowsList do
    local rec = r.key == "self" and V.recs[V.lpId] or V.recs[r.key]
    if rec then
     local lv = V.levelFor(rec)
     if lv and math.abs(lv - (r.level or 0)) >= 0.02 then
      r.level = lv
      levelMoved = true
     end
    end
   end
  end
  local sub = t and (V.activeCount(now, t) .. "|" .. tostring(now - t.lastTalk <= V.ACTIVE)) or ""
  local me = V.recs[V.lpId]
  local key = V.rung .. "|" .. tostring(t and t.uid) .. "|" .. sub .. "|" .. tostring(V.micMuted()) .. "|" .. tostring(me and me.devMuted) .. "|" .. tostring(me and me.devActive)
  if V.dirty or key ~= V.pushKey then V.buildRows() end
  if V.dirty or levelMoved or key ~= V.pushKey or math.abs(m - V.pushM) >= 0.015 then
   V.dirty, V.pushKey, V.pushM = false, key, m
   h:set(V.compact(now))
  end
 end
 function V.slow(now)
  V.readApi()
  V.readState()
  local list = {}
  for _, rec in V.recs do list[#list + 1] = rec end
  local n = #list
  for i = 1, math.min(4, n) do
   V.scanAt = V.scanAt % n + 1
   V.scan(list[V.scanAt], now)
  end
  for _, rec in V.recs do
   if rec.dev then
    if get(rec.dev, "Parent") == nil then
     V.unbind(rec)
     rec.dirty = true
    else
     V.readDevice(rec)
     local linkGone = rec.link and (get(rec.link, "Parent") == nil or get(rec.analyzer, "Parent") == nil)
     local shared = rec.analyzer and not rec.owned and not V.soleInput(rec.analyzer, rec.dev)
     if linkGone or shared then V.unwire(rec) end
     if not rec.analyzer and now >= rec.retryAt then V.wire(rec, now) end
    end
   end
  end
  V.count()
  if (V.analyzers or 0) == 0 or V.api ~= "Enabled" then
   V.bindSignals()
   V.legacyPoll(now)
  end
  V.quietTick(now)
  V.decide(now)
 end
 function V.tick(now)
  V.bypassWatch(now)
  local budget = 6
  for _, rec in V.recs do
   if budget <= 0 then break end
   if rec.dirty then
    V.scan(rec, now)
    budget -= 1
   end
  end
  V.sample(now)
  if V.rung == "C" or V.rung == "D" or V.mode then V.legacyPoll(now) end
  if now >= V.nextSlow then
   V.nextSlow = now + (V.rung == "E" and V.IDLE_SLOW or V.SLOW)
   V.slow(now)
  elseif V.evidence then
   V.evidence = false
   V.decide(now)
  end
  if V.rung == "E" then return end
  V.pickTalker(now)
  V.lifecycle(now)
  V.push(now)
 end
 function V.step()
  if V.stopped then return end
  local now = V.now()
  if now < V.nextTick then return end
  V.nextTick = now + V.TICK
  local wanted = _G._nv_islandVoice == true
  if not wanted then
   if V.on then pcall(V.teardown) end
   return
  end
  if not V.on then
   pcall(V.setup)
   if not V.on then
    V.nextTick = now + V.IDLE_SLOW
    return
   end
  end
  pcall(V.tick, now)
 end

 function V.stop()
  if V.stopped then return end
  V.teardown()
  V.stopped = true
  if V.removeStep then V.removeStep() end
 end

 V.removeStep = Cards.onStep(V.step)
 Cards.onStop(V.stop)
end
