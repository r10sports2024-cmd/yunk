return function(env)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local pill = env.pill
local players = env.players
local runService = env.runService
local tween = env.tween
local userInputService = env.userInputService
local wrapSg = env.wrapSg
 local WG = {}
 WG.MAX = 8
 WG.MAX_PIECES = 8
 WG.PIECES = {
  heading = {name = "Heading", icon = "doclist", tint = Color3.fromRGB(24, 38, 62), ink = Color3.fromRGB(96, 165, 250)},
  text = {name = "Text", icon = "doclist", tint = Color3.fromRGB(20, 48, 48), ink = Color3.fromRGB(94, 214, 196)},
  image = {name = "Image", icon = "image", tint = Color3.fromRGB(42, 30, 66), ink = Color3.fromRGB(167, 139, 250)},
  buttons = {name = "Buttons", icon = "flash", tint = Color3.fromRGB(58, 38, 20), ink = Color3.fromRGB(251, 146, 60)},
  stat = {name = "Stat", icon = "pulse", tint = Color3.fromRGB(20, 50, 34), ink = Color3.fromRGB(74, 222, 128)},
  divider = {name = "Divider", icon = "subtract", tint = Color3.fromRGB(36, 36, 39), ink = Color3.fromRGB(180, 180, 186)},
 }
 WG.TEMPLATES = {
  {name = "Stats", icon = "pulse", pieces = {{type = "stat", stat = "fps"}, {type = "stat", stat = "ping"}, {type = "stat", stat = "players"}}},
  {name = "Session", icon = "clock", pieces = {{type = "heading", text = "Session"}, {type = "stat", stat = "session"}, {type = "stat", stat = "position"}}},
  {name = "Commands", icon = "flash", pieces = {{type = "heading", text = "Quick commands"}, {type = "buttons", buttons = {{label = "Fly", cmd = "fly"}, {label = "Noclip", cmd = "noclip"}}}}},
  {name = "Note", icon = "doclist", pieces = {{type = "heading", text = "Note"}, {type = "text", text = "Write something here"}}},
  {name = "Blank", icon = "add", pieces = {}},
 }
 WG.PIECE_ORDER = {"heading", "text", "image", "buttons", "stat", "divider"}
 WG.STATS = {
  {key = "fps", name = "FPS", icon = "speed"},
  {key = "ping", name = "Ping", icon = "live"},
  {key = "players", name = "Players", icon = "people"},
  {key = "session", name = "Session", icon = "clock"},
  {key = "speed", name = "Speed", icon = "walk"},
  {key = "position", name = "Position", icon = "compass"},
 }
 local CAT_ICON = {character = "person", movement = "walk", troll = "laugh", exploit = "flash", misc = "apps", custom = "code", plugins = "puzzle"}
 local function trim(s) return s:match("^%s*(.-)%s*$") end
 local function clip(v, max)
  if type(v) ~= "string" then return "" end
  local n = utf8.len(v)
  if n and n > max then return v:sub(1, utf8.offset(v, max + 1) - 1) end
  if not n and #v > max then return v:sub(1, max) end
  return v
 end
 function WG.statInfo(key)
  for _, s in WG.STATS do if s.key == key then return s end end
  return nil
 end
 function WG.cleanCmd(s)
  if type(s) ~= "string" then return "" end
  s = trim(s)
  if s:match("^[;:/!%.]") then s = trim(s:sub(2)) end
  return s
 end
 function WG.cmdIcon(cmd, reg)
  local word = (type(cmd) == "string" and cmd:match("^%s*(%S+)") or ""):lower()
  if word == "" or type(reg) ~= "table" then return "flash" end
  for _, c in reg do
   if type(c) == "table" then
    local hit = type(c.name) == "string" and c.name:lower() == word
    if not hit and type(c.aliases) == "table" then
     for _, a in c.aliases do
      if type(a) == "string" and a:lower() == word then hit = true; break end
     end
    end
    if hit then return CAT_ICON[c.cat] or "flash" end
   end
  end
  return "flash"
 end
 function WG.knownCmd(cmd, reg)
  if type(reg) ~= "table" or #reg == 0 then return true end
  local word = (type(cmd) == "string" and cmd:match("^%s*(%S+)") or ""):lower()
  if word == "" then return false end
  for _, c in reg do
   if type(c) == "table" then
    if type(c.name) == "string" and c.name:lower():sub(1, #word) == word then return true end
    if type(c.aliases) == "table" then
     for _, a in c.aliases do
      if type(a) == "string" and a:lower() == word then return true end
     end
    end
   end
  end
  return false
 end
 local function validSlot(s)
  return type(s) == "number" and s == math.floor(s) and s >= 0 and s < WG.MAX
 end
 function WG.assignSlots(list)
  local used, changed = {}, false
  for _, spec in list do
   if validSlot(spec.slot) and not used[spec.slot] then
    used[spec.slot] = true
   elseif spec.slot ~= nil then
    spec.slot = nil
    changed = true
   end
  end
  for _, spec in list do
   if spec.slot == nil then
    local k = 0
    while used[k] do k += 1 end
    spec.slot = k
    used[k] = true
    changed = true
   end
  end
  return changed
 end
 function WG.freeSlot(list)
  local used = {}
  for _, spec in list do if spec.slot ~= nil then used[spec.slot] = true end end
  local k = 0
  while used[k] do k += 1 end
  return k
 end
 local function u16(s, i)
  local a, b = s:byte(i, i + 1)
  return (a or 0) * 256 + (b or 0)
 end
 function WG.imageInfo(s)
  if type(s) ~= "string" then return nil, "unknown" end
  if s:sub(1, 8) == "\137PNG\r\n\26\n" then
   if #s < 24 then return nil, "unknown" end
   local w, h = u16(s, 17) * 65536 + u16(s, 19), u16(s, 21) * 65536 + u16(s, 23)
   if w == 0 or h == 0 then return nil, "unknown" end
   return "png", w, h
  end
  if s:sub(1, 2) == "\255\216" then
   local i = 3
   while i + 8 <= #s do
    if s:byte(i) ~= 255 then return nil, "unknown" end
    local m = s:byte(i + 1)
    if m == 255 then
     i += 1
    elseif m == 1 or (m >= 0xD0 and m <= 0xD7) then
     i += 2
    else
     if m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then
      local h, w = u16(s, i + 5), u16(s, i + 7)
      if w == 0 or h == 0 then return nil, "unknown" end
      return "jpg", w, h
     end
     local len = u16(s, i + 2)
     if len < 2 then return nil, "unknown" end
     i += 2 + len
    end
   end
   return nil, "unknown"
  end
  if s:sub(1, 4) == "GIF8" then return nil, "gif" end
  if s:sub(1, 4) == "RIFF" and s:sub(9, 12) == "WEBP" then return nil, "webp" end
  return nil, "unknown"
 end
 function WG.classifySrc(s)
  if type(s) ~= "string" then return nil end
  s = trim(s)
  if s:match("^https?://%S+$") then return "url", s end
  local n = s:match("^%d+$") or s:match("^rbxassetid://(%d+)$")
  if n then return "id", n end
  return nil
 end
 function WG.hash(s)
  local h = 2166136261
  for i = 1, #s do
   h = bit32.bxor(h, s:byte(i))
   h = (bit32.lshift(h, 24) + h * 403) % 4294967296
  end
  return string.format("%08x", h)
 end
 function WG.imageFile(url, fmt)
  return "Yunk/images/" .. WG.hash(url) .. "." .. fmt
 end
 function WG.imageSize(iw, ih)
  if not (type(iw) == "number" and type(ih) == "number" and iw > 0 and ih > 0) then return 200, 200 end
  local r = math.clamp(iw / ih, 1 / 3, 3)
  if r >= 1 then return 240, math.floor(240 / r + 0.5) end
  return math.floor(240 * r + 0.5), 240
 end
 local function validDim(n)
  return type(n) == "number" and n == math.floor(n) and n >= 1 and n <= 16384
 end
 function WG.clock(sec)
  sec = math.max(0, math.floor(tonumber(sec) or 0))
  if sec < 3600 then return (sec // 60) .. "m" end
  return string.format("%dh %02dm", sec // 3600, (sec % 3600) // 60)
 end
 local function cleanButtons(raw, max)
  local out = {}
  if type(raw) ~= "table" then return out end
  for _, b in raw do
   if #out >= max then break end
   if type(b) == "table" then
    local cmd = clip(WG.cleanCmd(b.cmd), 60)
    if cmd ~= "" then
     local label = clip(type(b.label) == "string" and trim(b.label) or "", 14)
     if label == "" then label = clip(cmd:match("^(%S+)"), 14) end
     out[#out + 1] = {label = label, cmd = cmd}
    end
   end
  end
  return out
 end
 function WG.sanitizePiece(p)
  if type(p) ~= "table" or not WG.PIECES[p.type] then return nil end
  if p.type == "heading" or p.type == "text" then
   local t = clip(type(p.text) == "string" and trim(p.text) or "", p.type == "heading" and 40 or 400)
   if t == "" then return nil end
   return {type = p.type, text = t}
  elseif p.type == "image" then
   local src = type(p.src) == "string" and trim(p.src) or ""
   if #src > 500 or not WG.classifySrc(src) then return nil end
   local out = {type = "image", src = src}
   if validDim(p.iw) and validDim(p.ih) then out.iw, out.ih = p.iw, p.ih end
   return out
  elseif p.type == "buttons" then
   local list = cleanButtons(p.buttons, 3)
   if #list == 0 then return nil end
   return {type = "buttons", buttons = list}
  elseif p.type == "stat" then
   local out = {type = "stat", stat = WG.statInfo(p.stat) and p.stat or "fps"}
   if type(p.label) == "string" then
    local t = clip(trim(p.label), 40)
    if t ~= "" then out.label = t end
   end
   return out
  end
  return {type = "divider"}
 end
 local function migrate(w)
  local pieces = {}
  local title = type(w.title) == "string" and trim(w.title) or ""
  if title ~= "" and w.type ~= "image" then pieces[#pieces + 1] = {type = "heading", text = title} end
  if w.type == "note" then
   pieces[#pieces + 1] = {type = "text", text = w.text}
  elseif w.type == "stat" then
   pieces[#pieces + 1] = {type = "stat", stat = w.stat}
  elseif w.type == "image" then
   pieces[#pieces + 1] = {type = "image", src = w.src, iw = w.iw, ih = w.ih}
  elseif w.type == "shortcuts" then
   local all = cleanButtons(w.buttons, 4)
   for i = 1, #all, 3 do pieces[#pieces + 1] = {type = "buttons", buttons = {all[i], all[i + 1], all[i + 2]}} end
  end
  return pieces
 end
 function WG.sanitize(raw, newId)
  local out, seen = {}, {}
  local list = type(raw) == "table" and raw.list
  if type(list) ~= "table" then return out end
  for _, w in list do
   if #out >= WG.MAX then break end
   if type(w) == "table" then
    local source = type(w.pieces) == "table" and w.pieces or (type(w.type) == "string" and migrate(w)) or {}
    local pieces = {}
    for _, p in source do
     if #pieces >= WG.MAX_PIECES then break end
     local clean = WG.sanitizePiece(p)
     if clean then pieces[#pieces + 1] = clean end
    end
    local id = type(w.id) == "string" and #w.id <= 16 and w.id:match("^%w+$") and w.id or nil
    if #pieces > 0 and not (id and seen[id]) then
     if not id then repeat id = newId() until not seen[id] end
     seen[id] = true
     local spec = {id = id, pieces = pieces}
     if validSlot(w.slot) then spec.slot = w.slot end
     out[#out + 1] = spec
    end
   end
  end
  return out
 end
 local function oneLine(v)
  return type(v) == "string" and trim((v:gsub("%s+", " "))) or ""
 end
 function WG.nameOf(spec)
  local pieces = type(spec.pieces) == "table" and spec.pieces or {}
  for _, p in pieces do
   if p.type == "heading" and oneLine(p.text) ~= "" then return clip(oneLine(p.text), 40) end
  end
  for _, p in pieces do
   if p.type == "text" and oneLine(p.text) ~= "" then return clip(oneLine(p.text), 24) end
  end
  return pieces[1] and WG.summaryOf(pieces[1]) or "Empty widget"
 end
 function WG.summaryOf(p)
  local kind = WG.PIECES[p.type]
  if p.type == "heading" or p.type == "text" then
   local t = oneLine(p.text)
   return t ~= "" and clip(t, 24) or kind.name
  elseif p.type == "buttons" then
   local list = type(p.buttons) == "table" and p.buttons or {}
   if #list == 1 then
    local b = list[1]
    local label = oneLine(b.label)
    if label ~= "" then return label end
    local word = type(b.cmd) == "string" and b.cmd:match("^%s*[;:/!%.]?(%S+)")
    return word or "1 button"
   end
   return #list .. " buttons"
  elseif p.type == "stat" then
   local s = WG.statInfo(p.stat)
   return s and s.name or kind.name
  end
  return kind and kind.name or "Piece"
 end
 function WG.outline(spec)
  local pieces = type(spec.pieces) == "table" and spec.pieces or {}
  if #pieces == 0 then return "Empty" end
  local named = 1
  for _, kind in {"text", "heading"} do
   for n, p in pieces do
    if p.type == kind and oneLine(p.text) ~= "" then named = n break end
   end
  end
  local parts, more = {}, 0
  for n, p in pieces do
   if n ~= named then
    if #parts < 3 then parts[#parts + 1] = WG.summaryOf(p) else more += 1 end
   end
  end
  if #parts == 0 then return WG.PIECES[pieces[named].type].name end
  return table.concat(parts, ", ") .. (more > 0 and (", +" .. more) or "")
 end
 local FIXED_HEIGHT = {heading = 20, buttons = 34, stat = 52, divider = 9}
 function WG.pieceHeight(p)
  if p.type == "image" then
   if validDim(p.iw) and validDim(p.ih) then return math.clamp(math.floor(194 * p.ih / p.iw + 0.5), 64, 260) end
   return 120
  end
  return FIXED_HEIGHT[p.type] or 0
 end
 function WG.stackHeight(heights)
  if #heights == 0 then return 100 end
  local h = 36 + 10 * (#heights - 1)
  for _, v in heights do h += v end
  return math.max(h, 56)
 end
 function WG.sameSrc(a, b)
  local ka, va = WG.classifySrc(a)
  local kb, vb = WG.classifySrc(b)
  return ka ~= nil and ka == kb and va == vb
 end
 function WG.isFullBleed(spec)
  local pieces = type(spec.pieces) == "table" and spec.pieces or {}
  return #pieces == 1 and pieces[1].type == "image"
 end
 local store = {}
 store.list = {}
 local seededFps = false
 local kit, lp = pill.kit, players.LocalPlayer
 local SUBTLE = kit.SUBTLE
 local hs = game:GetService("HttpService")
 local FILE = "Yunk/widgets.json"
 local function newId() return (hs:GenerateGUID(false):gsub("-", "")):sub(1, 8):lower() end
 function store.load()
  local raw, made = nil, false
  pcall(function() if isfile and isfile(FILE) then raw = hs:JSONDecode(readfile(FILE)) end end)
  store.list = WG.sanitize(raw, function() made = true; return newId() end)
  seededFps = type(raw) == "table" and raw.seededFps == true
  for _, spec in store.list do
   if spec.id == "nvfps" then
    for _, p in spec.pieces do
     if p.type == "stat" and p.label == "FPS Counter" then p.label = "FPS"; made = true end
    end
   end
  end
  if not seededFps then
   local has = false
   for _, spec in store.list do
    if spec.id == "nvfps" then has = true break end
   end
   if not has and #store.list < WG.MAX then
    store.list[#store.list + 1] = {
     id = "nvfps",
     pieces = {
      {type = "heading", text = "Yunk"},
      {type = "stat", stat = "fps", label = "FPS"},
     },
    }
   end
   seededFps = true
   made = true
  end
  local stale = type(raw) == "table" and raw.v ~= 2
  if WG.assignSlots(store.list) or made or stale then store.save() end
 end
 function store.save()
  local keep = {}
  for _, spec in store.list do
   if #spec.pieces > 0 then keep[#keep + 1] = spec end
  end
  pcall(function()
   if isfolder and not isfolder("Yunk") then makefolder("Yunk") end
   writefile(FILE, hs:JSONEncode({v = 2, seededFps = seededFps, list = keep}))
  end)
 end
 function store.find(id)
  for n, s in store.list do if s.id == id then return s, n end end
  return nil, nil
 end
 function store.add(spec)
  if #store.list >= WG.MAX then return nil end
  store.list[#store.list + 1] = spec
  store.save()
  return spec
 end
 function store.update(spec)
  local _, n = store.find(spec.id)
  if n then store.list[n] = spec; store.save() end
 end
 function store.remove(id)
  local _, n = store.find(id)
  if n then table.remove(store.list, n); store.save() end
 end

 local mounted, panel = {}, {}
 local resolved = {}
 local contentProvider = game:GetService("ContentProvider")
 local IMAGE_FAIL = {
  gif = "GIFs can't show in Roblox. Use a PNG or JPG",
  webp = "WebP can't show in Roblox. Use a PNG or JPG",
  unknown = "That link isn't a PNG or JPG image",
 }
 local function resolveImage(src, done)
  task.spawn(function()
   local kind, value = WG.classifySrc(src)
   if kind == "id" then
    local probe, fetched = createInstance("ImageLabel"), false
    pcall(function()
     probe.Image = "rbxassetid://" .. value
     contentProvider:PreloadAsync({probe}, function(_, status) fetched = status == Enum.AssetFetchStatus.Success end)
    end)
    probe:Destroy()
    if fetched then done(true, "rbxassetid://" .. value, nil, nil, "Roblox image")
    else done(true, "rbxthumb://type=Asset&id=" .. value .. "&w=420&h=420", nil, nil, "Roblox thumbnail") end
    return
   end
   if kind ~= "url" then done(false, nil, nil, nil, "Paste an image link or a Roblox id"); return end
   if not (writefile and readfile and isfile and getcustomasset) then
    done(false, nil, nil, nil, "Your executor can't load links. Use a Roblox id")
    return
   end
   local file, body
   for _, fmt in {"png", "jpg"} do
    local f = WG.imageFile(value, fmt)
    if isfile(f) then
     local ok, data = pcall(readfile, f)
     if ok and type(data) == "string" then file, body = f, data end
     break
    end
   end
   if not body then
    body = _nvL._nvHttpGet and _nvL._nvHttpGet(value, {minLen = 16, retries = 1, retryDelay = 0.6})
    if type(body) ~= "string" then done(false, nil, nil, nil, "Couldn't download that link"); return end
    if #body > 8 * 1024 * 1024 then done(false, nil, nil, nil, "That image is over 8 MB"); return end
   end
   local fmt, w, h = WG.imageInfo(body)
   if not fmt then done(false, nil, nil, nil, IMAGE_FAIL[w] or IMAGE_FAIL.unknown); return end
   if not file then
    file = WG.imageFile(value, fmt)
    local saved = pcall(function()
     if not isfolder("Yunk") then makefolder("Yunk") end
     if not isfolder("Yunk/images") then makefolder("Yunk/images") end
     writefile(file, body)
    end)
    if not saved then done(false, nil, nil, nil, "Couldn't save that image"); return end
   end
   local ok, asset = pcall(getcustomasset, file)
   if not ok or type(asset) ~= "string" or asset == "" then done(false, nil, nil, nil, "Couldn't load that image"); return end
   done(true, asset, w, h, w .. " x " .. h .. " " .. fmt:upper())
  end)
 end
 local function resolveCached(src, done)
  local hit = resolved[src]
  if hit then
   task.defer(done, true, hit.asset, hit.iw, hit.ih, hit.note)
   return
  end
  resolveImage(src, function(ok, asset, iw, ih, note)
   if ok then resolved[src] = {asset = asset, iw = iw, ih = ih, note = note} end
   done(ok, asset, iw, ih, note)
  end)
 end
 local function srcsOf(spec)
  local out = {}
  for _, p in spec and spec.pieces or {} do
   if p.type == "image" and type(p.src) == "string" and p.src ~= "" then out[p.src] = true end
  end
  return out
 end
 local function dropImageCache(src)
  local kind, value = WG.classifySrc(src)
  if kind ~= "url" then return end
  for _, s in store.list do
   for other in srcsOf(s) do
    if WG.sameSrc(other, src) then return end
   end
  end
  resolved[src], resolved[value] = nil, nil
  if type(delfile) ~= "function" then return end
  for _, fmt in {"png", "jpg"} do
   local f = WG.imageFile(value, fmt)
   pcall(function() if isfile(f) then delfile(f) end end)
  end
 end

 local fpsConn, frames, fpsAt, fpsValue = nil, 0, os.clock(), 0
 local function statsChanged()
  local wantFps = false
  for _, m in mounted do
   for _, st in m.stats do
    if st[2] == "fps" then wantFps = true end
   end
  end
  if wantFps and not fpsConn then
   frames, fpsAt = 0, os.clock()
   fpsConn = runService.RenderStepped:Connect(function()
    frames += 1
   end)
  elseif not wantFps and fpsConn then
   fpsConn:Disconnect()
   fpsConn = nil
  end
 end
 local function ping()
  local ok, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
  if ok and tonumber(v) then return math.floor(v + 0.5) end
  local ok2, p = pcall(function() return lp:GetNetworkPing() end)
  return ok2 and math.floor(p * 1000 + 0.5) or 0
 end
 local function rootPart()
  local ch = lp.Character
  return ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
 end
 local function statValue(key)
  if key == "fps" then return tostring(fpsValue) end
  if key == "ping" then return ping() .. "ms" end
  if key == "players" then return #players:GetPlayers() .. "/" .. players.MaxPlayers end
  if key == "session" then return WG.clock(time()) end
  local r = rootPart()
  if not r then return "-" end
  if key == "speed" then return tostring(math.floor(r.AssemblyLinearVelocity.Magnitude + 0.5)) end
  local p = r.Position
  return string.format("%d, %d, %d", math.floor(p.X + 0.5), math.floor(p.Y + 0.5), math.floor(p.Z + 0.5))
 end


 local textService = game:GetService("TextService")
 local function textHeight(text)
  local ok, v = pcall(function() return textService:GetTextSize(text, 13, Enum.Font.GothamMedium, Vector2.new(194, 4000)).Y end)
  return math.max(16, math.ceil(ok and v or 16))
 end
 local function heightOf(p)
  if p.type == "text" then return textHeight(p.text ~= "" and p.text or "Text") end
  return WG.pieceHeight(p)
 end
 local function sizeOf(spec)
  local pieces = spec.pieces
  if WG.isFullBleed(spec) then return WG.imageSize(pieces[1].iw, pieces[1].ih) end
  local heights = {}
  for _, p in pieces do heights[#heights + 1] = heightOf(p) end
  return 230, WG.stackHeight(heights)
 end
 local function runButton(b)
  local cmd = WG.cleanCmd(b.cmd)
  if cmd == "" then return end
  if WG.knownCmd(cmd, _G._nv_cmdReg) then kit.run(cmd)
  elseif _nvL.notify then pcall(_nvL.notify, "Widgets", "No command called " .. (cmd:match("^(%S+)") or cmd), 3) end
 end
 local function fill(l)
  l.Position = UDim2.new(); l.Size = UDim2.fromScale(1, 1)
  return l
 end
 local build = {}
 function build.heading(f, p)
  local l = fill(kit.text(f, p.text ~= "" and p.text or "Heading", Enum.Font.GothamBold, 15, C.TEXT, 0, 0, 10, 20))
  if p.text == "" then l.TextTransparency = 0.6 end
 end
 function build.text(f, p)
  local l = fill(kit.text(f, p.text ~= "" and p.text or "Text", Enum.Font.GothamMedium, 13, C.SUB, 0, 0, 10, 16))
  l.TextWrapped = true; l.TextYAlignment = Enum.TextYAlignment.Top
  if p.text == "" then l.TextTransparency = 0.6 end
 end
 local function picture(parent, src, radius, memoOnly)
  local pic = createInstance("ImageLabel", {
    Parent = parent,
    Name = "Picture",
    BackgroundColor3 = Color3.fromRGB(30, 30, 33),
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ScaleType = Enum.ScaleType.Crop,
    Image = "",
    ZIndex = 4,
  })
  pic:SetAttribute("NvNoTone", true)
  if radius then createInstance("UICorner", { Parent = pic, CornerRadius = UDim.new(0, radius) }) end
  local mark = kit.icon(parent, "image", 22, 0, 0, SUBTLE)
  mark.AnchorPoint = Vector2.new(0.5, 0.5); mark.Position = UDim2.fromScale(0.5, 0.5); mark.ZIndex = 5
  if memoOnly then
   local hit = resolved[src]
   if hit then
    pic.Image = hit.asset
    mark.Visible = false
   end
  elseif src ~= "" then
   resolveCached(src, function(ok, asset)
    if ok and pic.Parent then
     pic.Image = asset
     mark.Visible = false
    end
   end)
  end
  return pic
 end
 function build.image(f, p, _, editing)
  picture(f, p.src, 14, editing)
 end
 function build.buttons(f, p, out)
  local reg = type(_G._nv_cmdReg) == "table" and _G._nv_cmdReg or {}
  local n = #p.buttons
  for i, b in p.buttons do
   local btn = kit.softButton(f, 0, 0, 10, 34, function() runButton(b) end, nil, 12)
   btn.Size = UDim2.new(1 / n, -8 * (n - 1) / n, 1, 0); btn.Position = UDim2.new((i - 1) / n, (i - 1) * 8 / n, 0, 0)
   local label = b.label ~= "" and b.label or (b.cmd:match("^(%S+)") or "Button")
   local text
   if n < 3 then
    local icon = kit.icon(btn, WG.cmdIcon(b.cmd, reg), 14, 10, 10, C.TEXT)
    icon.ZIndex = 22
    out.icons[#out.icons + 1] = {icon, b.cmd}
    text = kit.text(btn, label, Enum.Font.GothamBold, 12, C.TEXT, 30, 0, 10, 34)
    text.Size = UDim2.new(1, -36, 1, 0)
   else
    text = fill(kit.text(btn, label, Enum.Font.GothamBold, 12, C.TEXT, 0, 0, 10, 34, Enum.TextXAlignment.Center))
   end
   text.ZIndex = 22
   if b.cmd == "" then text.TextTransparency = 0.6 end
  end
 end
 function build.stat(f, p, out)
  local info = WG.statInfo(p.stat) or WG.STATS[1]
  local value = kit.text(f, "-", Enum.Font.GothamBlack, 28, C.TEXT, 0, 0, 10, 34)
  value.Size = UDim2.new(1, 0, 0, 34)
  local caption = type(p.label) == "string" and p.label ~= "" and p.label or info.name
  local name = kit.text(f, caption, Enum.Font.GothamMedium, 11, SUBTLE, 0, 36, 10, 14)
  name.Size = UDim2.new(1, 0, 0, 14)
  if _G._nvFitText then pcall(_G._nvFitText, value, 28, 14) end
  local ok, v = pcall(statValue, info.key)
  if ok and v then value.Text = v end
  out.stats[#out.stats + 1] = {value, info.key}
 end
 function build.divider(f)
  local line = createInstance("Frame", {
    Parent = f,
    BorderSizePixel = 0,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.9,
    Position = UDim2.fromOffset(0, 4),
    Size = UDim2.new(1, 0, 0, 1),
    ZIndex = 20,
  })
 end
 local function cardRadius(card)
  local corner = card:FindFirstChildOfClass("UICorner")
  return corner and corner.CornerRadius or UDim.new(0, 28)
 end
 local function renderContent(card, spec, editing)
  local out = {stats = {}, icons = {}}
  local plate = pill.revealPlate[card]
  if not (plate and plate.Parent == card) then plate = nil end
  local host = plate or card
  for _, holder in {card, plate} do
   for _, name in {"Content", "PictureRim"} do
    local old = holder:FindFirstChild(name)
    if old then old:Destroy() end
   end
  end
  local content = createInstance("Frame", {
    Parent = host,
    Name = "Content",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 3,
  })
  content:SetAttribute("NoFlex", true)
  local pieces = spec.pieces
  if #pieces == 0 then
   local t = kit.text(content, "Empty widget", Enum.Font.GothamBold, 14, C.TEXT, 0, 0, 10, 18, Enum.TextXAlignment.Center)
   t.AnchorPoint = Vector2.new(0.5, 0.5); t.Position = UDim2.new(0.5, 0, 0.5, -10); t.Size = UDim2.new(1, -36, 0, 18)
   local hint = kit.text(content, "Add a piece from the panel", Enum.Font.GothamMedium, 11, SUBTLE, 0, 0, 10, 14, Enum.TextXAlignment.Center)
   hint.AnchorPoint = Vector2.new(0.5, 0.5); hint.Position = UDim2.new(0.5, 0, 0.5, 10); hint.Size = UDim2.new(1, -36, 0, 14)
   out.w, out.h = 230, 100
   return out
  end
  if WG.isFullBleed(spec) then
   picture(content, pieces[1].src, nil, editing)
   local rim = createInstance("Frame", {
     Parent = host,
     Name = "PictureRim",
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.fromScale(1, 1),
     ZIndex = 5,
   })
   rim:SetAttribute("NvRim", true); rim:SetAttribute("NvNoTone", true)
   createInstance("UICorner", { Parent = rim, CornerRadius = cardRadius(card) })
   local stroke = createInstance("UIStroke", {
     Parent = rim,
     ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
     Color = Color3.new(1, 1, 1),
     Transparency = 0.85,
     Thickness = 1 / (card:GetAttribute("Zoom") or 1),
   })
   pcall(function() stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
   out.w, out.h = WG.imageSize(pieces[1].iw, pieces[1].ih)
   return out
  end
  local stack = createInstance("Frame", {
    Parent = content,
    Name = "Stack",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(18, 18),
    Size = UDim2.new(1, -36, 1, -36),
    ZIndex = 3,
  })
  local list = createInstance("UIListLayout", {
    Parent = stack,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 10),
    FillDirection = Enum.FillDirection.Vertical,
  })
  local heights = {}
  for i, p in pieces do
   local ph = heightOf(p)
   local f = createInstance("Frame", {
     Parent = stack,
     Name = "Piece",
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.new(1, 0, 0, ph),
     LayoutOrder = i,
     ZIndex = 3,
   })
   f:SetAttribute("NoFlex", true)
   local ok, err = pcall(build[p.type], f, p, out, editing)
   if ok then
    heights[#heights + 1] = ph
   else
    warn("Yunk widget piece: " .. tostring(err))
    f:Destroy()
   end
  end
  out.w, out.h = 230, WG.stackHeight(heights)
  return out
 end
 local function mount(spec)
  local deck = pill.decks[1]
  if not deck or mounted[spec.id] then return nil end
  local slot = spec.slot or 0
  local w, h = sizeOf(spec)
  local homeFps = spec.id == "nvfps"
  if homeFps then w = 230 end
  local card = homeFps and kit.card(deck, "Widget_" .. spec.id, "bl", 0, 360 + 14, w, h) or kit.card(deck, "Widget_" .. spec.id, "tl", 520 + slot * 18, 96 + slot * 18, w, h)
  card:SetAttribute("WidgetId", spec.id)
  if homeFps then card:SetAttribute("LayoutRev", 1) end
  local out = renderContent(card, spec, false)
  mounted[spec.id] = {card = card, spec = spec, stats = out.stats, icons = out.icons}
  if homeFps then kit.rebase(card, 230, out.h)
  elseif out.w ~= w or out.h ~= h then kit.rebase(card, out.w, out.h) end
  local handle = card:FindFirstChild("DragHandle")
  if handle then
   handle.MouseButton2Click:Connect(function() if panel.open then panel.open("edit", spec.id) end end)
  end
  if pill.deckPrepared(1) then pill.prepareCard(card) end
  if pill.deckMode == 1 then
   card.Visible = true
   pill.deckRise({card}, 0, false)
  end
  statsChanged()
  return card
 end
 local function refresh(id, spec, editing)
  local m = mounted[id]
  if not m then return end
  local out = renderContent(m.card, spec, editing)
  m.spec, m.stats, m.icons = spec, out.stats, out.icons
  if spec.id == "nvfps" then kit.rebase(m.card, 230, out.h) else kit.rebase(m.card, out.w, out.h) end
  statsChanged()
 end
 local function unmount(id, keepLayout)
  local m = mounted[id]
  if not m then return end
  mounted[id] = nil
  kit.removeCard(m.card, keepLayout)
  statsChanged()
 end

 task.spawn(function()
  local regCount = -1
  while wrapSg.Parent do
   local now = os.clock()
   if fpsConn then
    fpsValue = math.floor(frames / math.max(now - fpsAt, 0.001) + 0.5)
    frames, fpsAt = 0, now
   end
   if pill.deckMode == 1 then
    for _, m in mounted do
     for _, st in m.stats do
      local ok, v = pcall(statValue, st[2])
      if ok and v and st[1].Parent and st[1].Text ~= v then st[1].Text = v end
     end
    end
   end
   local reg = _G._nv_cmdReg
   local count = type(reg) == "table" and #reg or 0
   if count ~= regCount then
    regCount = count
    for _, m in mounted do
     for _, pair in m.icons do
      if pair[1].Parent then _G._nv_lazyFluent(pair[1], WG.cmdIcon(pair[2], reg)) end
     end
    end
   end
   task.wait((fpsConn == nil or fpsValue > 0) and 0.5 or 0.1)
  end
 end)

 local INK = Color3.fromRGB(18, 18, 20)
 local LIGHT = Color3.fromRGB(242, 242, 244)
 local PLACEHOLDER = Color3.fromRGB(118, 118, 124)
 local DANGER = Color3.fromRGB(255, 120, 120)
 local smooth = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local quick = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

 local pillCard = createInstance("Frame", {
   Parent = pill.corners.tl.frame,
   Name = "WidgetsPill",
   ZIndex = 60,
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Size = UDim2.fromOffset(118, 36),
   Position = UDim2.fromOffset(0, 92),
   Visible = false,
 })
 pillCard:SetAttribute("NvFade", true)
 _G._nv_glass(pillCard, 18, true)
 if _G._nv_fx then pcall(_G._nv_fx.attach, pillCard, 18, { waves = false, line = false, strength = 0.9 }) end
 local pillBtn = createInstance("TextButton", {
   Parent = pillCard,
   Text = "",
   AutoButtonColor = false,
   BackgroundTransparency = 1,
   Size = UDim2.fromScale(1, 1),
   ZIndex = 61,
 })
 kit.icon(pillCard, "apps", 16, 14, 10, C.TEXT).ZIndex = 62
 kit.text(pillCard, "Widgets", Enum.Font.GothamBold, 13, C.TEXT, 38, 0, 70, 36).ZIndex = 62
 local pillLift = createInstance("Frame", {
   Parent = pillCard,
   Size = UDim2.fromScale(1, 1),
   BackgroundColor3 = Color3.new(1, 1, 1),
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   ZIndex = 59,
 })
 createInstance("UICorner", { Parent = pillLift, CornerRadius = UDim.new(0, 18) })
 pillBtn.MouseEnter:Connect(function() tween(pillLift, TweenInfo.new(0.15), {BackgroundTransparency = 0.93}) end)
 pillBtn.MouseLeave:Connect(function() tween(pillLift, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end)
 if _G._nv_pressable then pcall(_G._nv_pressable, pillBtn, 0.95) end


 local editor = kit.card({}, "WidgetEditor", "tr", 0, 58, 300, 200)
 editor.ZIndex = 30
 editor:SetAttribute("NoZoom", true)
 for _, name in {"ResizeCorner", "ResizeSide", "ResizeTop"} do
  local zone = editor:FindFirstChild(name)
  if zone then zone:Destroy() end
 end
 local editorFrame = editor.Parent
 local editorLayer = editorFrame.ZIndex
 local top = createInstance("Frame", {
   Parent = editor,
   Name = "Top",
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Size = UDim2.new(1, 0, 0, 52),
   ZIndex = 5,
 })
 local scroll = createInstance("ScrollingFrame", {
   Parent = editor,
   Name = "Pieces",
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   ZIndex = 5,
   Position = UDim2.fromOffset(0, 52),
   Size = UDim2.new(1, 0, 1, -60),
   ScrollBarThickness = 0,
   ScrollingDirection = Enum.ScrollingDirection.Y,
   CanvasSize = UDim2.new(),
 })
 local foot = createInstance("Frame", {
   Parent = editor,
   Name = "Foot",
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   AnchorPoint = Vector2.new(0, 1),
   Position = UDim2.fromScale(0, 1),
   Size = UDim2.new(1, 0, 0, 64),
   ZIndex = 5,
   Visible = false,
 })

 local function centered(parent, w, h, iconName, text, ink, size)
  local tw = textService:GetTextSize(text, size, Enum.Font.GothamBold, Vector2.new(400, h)).X
  local start = math.floor((w - (iconName and 20 or 0) - tw) / 2)
  local glyph
  if iconName then
   glyph = kit.icon(parent, iconName, 14, start, math.floor((h - 14) / 2), ink)
   glyph.ZIndex = 22
  end
  local l = kit.text(parent, text, Enum.Font.GothamBold, size, ink, start + (iconName and 20 or 0), 0, tw + 4, h)
  l.ZIndex = 22
  return l, glyph
 end
 local function roundButton(parent, x, y, iconName, fn)
  local b = kit.softButton(parent, x, y, 30, 30, fn, nil, 15)
  kit.icon(b, iconName, 12, 9, 9, C.TEXT).ZIndex = 22
  return b
 end
 local function chip(parent, x, y, w, iconName, text, selected, fn)
  local b = kit.softButton(parent, x, y, w, 34, fn, selected and LIGHT or nil, 12)
  centered(b, w, 34, iconName, text, selected and INK or C.TEXT, 12)
  return b
 end
 local function primary(parent, x, y, w, text, fn)
  local b = kit.softButton(parent, x, y, w, 40, fn, LIGHT, 20)
  return b, centered(b, w, 40, nil, text, INK, 13)
 end
 local function field(parent, x, y, w, h, text, placeholder, multiline, maxLen, onChange)
  local bg = createInstance("Frame", {
    Parent = parent,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    BorderSizePixel = 0,
    ZIndex = 22,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.94,
    ClipsDescendants = true,
  })
  createInstance("UICorner", { Parent = bg, CornerRadius = UDim.new(0, 10) })
  local stroke = createInstance("UIStroke", {
    Parent = bg,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = Color3.new(1, 1, 1),
    Transparency = 0.92,
  })
  local box = createInstance("TextBox", {
    Parent = bg,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = C.TEXT,
    PlaceholderColor3 = PLACEHOLDER,
    PlaceholderText = placeholder,
    Text = text or "",
    ClearTextOnFocus = false,
    MultiLine = multiline,
    TextWrapped = multiline,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
    Position = UDim2.fromOffset(10, multiline and 8 or 0),
    Size = UDim2.new(1, -20, 1, multiline and -16 or 0),
    ZIndex = 23,
  })
  box.Focused:Connect(function() tween(stroke, TweenInfo.new(0.15), {Transparency = 0.7}) end)
  box.FocusLost:Connect(function() tween(stroke, TweenInfo.new(0.15), {Transparency = 0.92}) end)
  box:GetPropertyChangedSignal("Text"):Connect(function()
   local t = clip(box.Text, maxLen)
   if t ~= box.Text then box.Text = t; return end
   onChange(t)
  end)
  return box
 end
 local function clearView()
  top:ClearAllChildren(); scroll:ClearAllChildren(); foot:ClearAllChildren()
 end
 local function setPanelHeight(contentH, footer, instant)
  local chrome = 52 + (footer and 64 or 8)
  local h = math.min(chrome + contentH, 400)
  scroll.Size = UDim2.new(1, 0, 1, -chrome)
  scroll.CanvasSize = UDim2.fromOffset(0, contentH)
  foot.Visible = footer
  editor:SetAttribute("RestW", 300); editor:SetAttribute("RestH", h)
  if instant then editor.Size = UDim2.fromOffset(300, h)
  else tween(editor, smooth, {Size = UDim2.fromOffset(300, h)}) end
 end

 panel.isOpen, panel.view = false, "list"
 local draft, openIndex, showAdd, refreshToken = nil, nil, false, nil
 local showStart = false
 local previews = setmetatable({}, {__mode = "k"})
 local listView, editView
 local function copySpec(spec)
  local pieces = {}
  for _, p in spec.pieces do
   local c = {}
   for k, v in p do c[k] = v end
   if p.buttons then
    c.buttons = {}
    for _, b in p.buttons do c.buttons[#c.buttons + 1] = {label = b.label, cmd = b.cmd} end
   end
   pieces[#pieces + 1] = c
  end
  return {id = spec.id, slot = spec.slot, pieces = pieces, seen = {}}
 end
 local function newPiece(kind)
  if kind == "heading" or kind == "text" then return {type = kind, text = ""} end
  if kind == "image" then return {type = "image", src = ""} end
  if kind == "buttons" then return {type = "buttons", buttons = {{label = "", cmd = ""}}} end
  if kind == "stat" then return {type = "stat", stat = "fps"} end
  return {type = "divider"}
 end
 local function schedule()
  local token = {}
  refreshToken = token
  task.delay(0.12, function()
   if refreshToken == token and draft then refresh(draft.id, draft, true) end
  end)
 end
 local function refreshNow()
  refreshToken = nil
  if draft then refresh(draft.id, draft, true) end
 end
 local function paintPreview(p)
  local st = previews[p]
  if not (st and st.ui and st.ui.pic.Parent) then return end
  st.ui.pic.Image = st.ready and st.asset or ""
  st.ui.mark.Visible = not (st.ready and st.asset)
  st.ui.status.Text = st.status or ""
 end
 local function queuePreview(p)
  local st = previews[p] or {}
  previews[p] = st
  local src, d = p.src, draft
  local token = {}
  st.token = token
  st.ready = src ~= "" and src == st.loadedSrc
  st.asset = nil
  st.status = src == "" and "" or "Loading..."
  paintPreview(p)
  if src == "" then return end
  task.delay(0.5, function()
   if st.token ~= token or p.src ~= src then return end
   resolveCached(src, function(ok, asset, iw, ih, note)
    if st.token ~= token or p.src ~= src then return end
    st.ready, st.asset, st.status = ok, ok and asset or nil, note
    if ok then
     st.loadedSrc = src
     p.iw, p.ih = iw, ih
     if d then d.seen[src] = true end
     if draft == d then refreshNow() end
    end
    paintPreview(p)
   end)
  end)
 end
 local function finishDraft()
  local d = draft
  draft, openIndex, showAdd, refreshToken = nil, nil, false, nil
  if not d then return nil, {} end
  local touched = srcsOf(store.find(d.id))
  for src in d.seen do touched[src] = true end
  for _, p in d.pieces do
   if p.type == "image" and type(p.src) == "string" and p.src ~= "" then touched[p.src] = true end
  end
  return d, touched
 end
 local function commit()
  local d, touched = finishDraft()
  if not d then return end
  local raw = {id = d.id, slot = d.slot, pieces = {}}
  for _, p in d.pieces do
   local st = previews[p]
   if not (p.type == "image" and st and not st.ready) then raw.pieces[#raw.pieces + 1] = p end
  end
  local spec = WG.sanitize({v = 2, list = {raw}}, newId)[1]
  if spec then
   spec.slot = d.slot
   store.update(spec)
   refresh(d.id, spec, false)
   local m = mounted[d.id]
   if m then kit.saveCard(m.card) end
  else
   store.remove(d.id)
   unmount(d.id, false)
  end
  for src in touched do dropImageCache(src) end
  if pill.paintReset then pill.paintReset() end
 end
 local function deleteDraft()
  local d, touched = finishDraft()
  if not d then return end
  store.remove(d.id)
  unmount(d.id, false)
  for src in touched do dropImageCache(src) end
  if pill.paintReset then pill.paintReset() end
 end
 local function newWidget(pieces)
  if #store.list >= WG.MAX then return end
  local spec = copySpec({id = newId(), slot = WG.freeSlot(store.list), pieces = pieces or {}})
  spec.seen = nil
  store.list[#store.list + 1] = spec
  if not mount(spec) then
   table.remove(store.list)
   return
  end
  panel.open("edit", spec.id)
 end

 local function pieceFields(p, y, summary)
  local function touch()
   if summary.Parent then summary.Text = WG.summaryOf(p) end
   schedule()
  end
  if p.type == "heading" then
   field(scroll, 12, y, 276, 36, p.text, "Heading", false, 40, function(t) p.text = t; touch() end)
   return y + 44
  elseif p.type == "text" then
   field(scroll, 12, y, 276, 96, p.text, "Text", true, 400, function(t) p.text = t; touch() end)
   return y + 104
  elseif p.type == "image" then
   field(scroll, 12, y, 276, 36, p.src, "Paste an image link or Roblox id", false, 500, function(t)
    p.src = t
    p.iw, p.ih = nil, nil
    queuePreview(p)
    schedule()
   end)
   local box = createInstance("Frame", {
     Parent = scroll,
     Position = UDim2.fromOffset(12, y + 44),
     Size = UDim2.fromOffset(276, 110),
     BorderSizePixel = 0,
     ZIndex = 22,
     BackgroundColor3 = Color3.new(1, 1, 1),
     BackgroundTransparency = 0.955,
     ClipsDescendants = true,
   })
   createInstance("UICorner", { Parent = box, CornerRadius = UDim.new(0, 12) })
   local pic = createInstance("ImageLabel", {
     Parent = box,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.fromScale(1, 1),
     ScaleType = Enum.ScaleType.Fit,
     ZIndex = 23,
   })
   pic:SetAttribute("NvNoTone", true)
   local mark = kit.icon(box, "image", 24, 126, 43, SUBTLE)
   mark.ZIndex = 23
   local st = previews[p] or {}
   previews[p] = st
   st.ui = {pic = pic, mark = mark, status = kit.text(scroll, "", Enum.Font.GothamMedium, 11, SUBTLE, 14, y + 160, 272, 14)}
   if p.src ~= "" and not st.asset then
    if st.ready then
     resolveCached(p.src, function(ok, asset, _, _, note)
      if ok then st.asset, st.status = asset, note; paintPreview(p) end
     end)
    else
     queuePreview(p)
    end
   end
   paintPreview(p)
   return y + 182
  elseif p.type == "buttons" then
   local many = #p.buttons > 1
   for bi, b in p.buttons do
    field(scroll, 12, y, 84, 34, b.label, "Label", false, 14, function(t) b.label = t; touch() end)
    field(scroll, 102, y, many and 148 or 186, 34, b.cmd, "Command", false, 60, function(t) b.cmd = t; touch() end)
    if many then
     roundButton(scroll, 258, y + 2, "clear", function()
      table.remove(p.buttons, bi)
      refreshNow()
      editView()
     end)
    end
    y += 42
   end
   if #p.buttons < 3 then
    local add = kit.softButton(scroll, 12, y, 276, 32, function()
     table.insert(p.buttons, {label = "", cmd = ""})
     refreshNow()
     editView()
    end, nil, 12)
    centered(add, 276, 32, "add", "Add button", C.TEXT, 12)
    y += 40
   end
   return y
  elseif p.type == "stat" then
   for n, s in WG.STATS do
    local col, row = (n - 1) % 3, (n - 1) // 3
    chip(scroll, 12 + col * 94, y + row * 40, 88, s.icon, s.name, p.stat == s.key, function()
     if p.stat ~= s.key then
      p.stat = s.key
      refreshNow()
      editView()
     end
    end)
   end
   return y + 80
  end
  return y
 end

 listView = function(instant)
  clearView()
  kit.text(top, "Widgets", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 120, 18)
  kit.text(top, #store.list .. " of " .. WG.MAX, Enum.Font.GothamMedium, 12, SUBTLE, 130, 16, 110, 18, Enum.TextXAlignment.Right)
  roundButton(top, 254, 10, "clear", function() panel.close() end)
  local y = 4
  if #store.list == 0 then
   local e = kit.text(scroll, "No widgets yet. Make one and it shows up on Home.", Enum.Font.GothamMedium, 12, SUBTLE, 20, y, 260, 34)
   e.TextWrapped = true; e.TextYAlignment = Enum.TextYAlignment.Top
   y += 40
  end
  for _, spec in store.list do
   local row = createInstance("TextButton", {
     Parent = scroll,
     Text = "",
     AutoButtonColor = false,
     BackgroundColor3 = Color3.new(1, 1, 1),
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Position = UDim2.fromOffset(12, y),
     Size = UDim2.fromOffset(276, 52),
     ZIndex = 21,
   })
   row:SetAttribute("NoPress", true)
   createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 12) })
   local first = spec.pieces[1] and WG.PIECES[spec.pieces[1].type]
   local tile = kit.softButton(row, 6, 8, 36, 36, function() panel.open("edit", spec.id) end, first and first.tint or nil, 11)
   tile.ZIndex = 22
   kit.icon(tile, first and first.icon or "apps", 16, 10, 10, first and first.ink or C.TEXT).ZIndex = 23
   kit.text(row, WG.nameOf(spec), Enum.Font.GothamBold, 13, C.TEXT, 52, 9, 190, 16).ZIndex = 22
   kit.text(row, WG.outline(spec), Enum.Font.GothamMedium, 11, SUBTLE, 52, 27, 190, 14).ZIndex = 22
   kit.icon(row, "chevronright", 14, 276 - 26, 19, SUBTLE).ZIndex = 22
   row.MouseEnter:Connect(function() tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 0.95}) end)
   row.MouseLeave:Connect(function() tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end)
   row.Activated:Connect(function() panel.open("edit", spec.id) end)
   y += 56
  end
  local full = #store.list >= WG.MAX
  local add = kit.softButton(scroll, 12, y + 4, 276, 40, function()
   if #store.list >= WG.MAX then return end
   showStart = not showStart
   listView()
  end, nil, 20, full)
  local label = centered(add, 276, 40, showStart and "subtract" or "add", full and "Home is full" or "New widget", C.TEXT, 13)
  if full then label.TextTransparency = 0.5 end
  y += 52
  if showStart and not full then
   for n, t in WG.TEMPLATES do
    local col, line = (n - 1) % 2, (n - 1) // 2
    chip(scroll, 12 + col * 140, y + line * 40, 136, t.icon, t.name, false, function()
     showStart = false
     newWidget(t.pieces)
    end)
   end
   y += math.ceil(#WG.TEMPLATES / 2) * 40
  end
  setPanelHeight(y + 4, false, instant)
 end
 editView = function(instant)
  local d = draft
  if not d then return end
  local keep = scroll.CanvasPosition
  clearView()
  roundButton(top, 12, 10, "back", function()
   commit()
   panel.open("list")
  end)
  kit.text(top, "Edit widget", Enum.Font.GothamBold, 14, C.TEXT, 50, 16, 160, 18)
  if #store.list < WG.MAX then
   roundButton(top, 218, 10, "copy", function()
    local id = d.id
    commit()
    local saved = store.find(id)
    if saved then newWidget(saved.pieces) else panel.open("list") end
   end)
  end
  roundButton(top, 254, 10, "clear", function() panel.close() end)
  local y, count = 4, #d.pieces
  for i, p in d.pieces do
   local row = createInstance("TextButton", {
     Parent = scroll,
     Text = "",
     AutoButtonColor = false,
     BackgroundColor3 = Color3.new(1, 1, 1),
     BackgroundTransparency = openIndex == i and 0.95 or 1,
     BorderSizePixel = 0,
     Position = UDim2.fromOffset(12, y),
     Size = UDim2.fromOffset(276, 44),
     ZIndex = 21,
   })
   row:SetAttribute("NoPress", true)
   createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 12) })
   local tile = kit.softButton(row, 6, 6, 32, 32, nil, WG.PIECES[p.type].tint, 10)
   tile.ZIndex = 22
   kit.icon(tile, WG.PIECES[p.type].icon, 16, 8, 8, WG.PIECES[p.type].ink).ZIndex = 23
   local summary = kit.text(row, WG.summaryOf(p), Enum.Font.GothamBold, 13, C.TEXT, 46, 0, 150, 44)
   summary.ZIndex = 22
   if i > 1 then
    roundButton(row, 276 - 70, 7, "chevronup", function()
     d.pieces[i], d.pieces[i - 1] = d.pieces[i - 1], d.pieces[i]
     if openIndex == i then openIndex = i - 1 elseif openIndex == i - 1 then openIndex = i end
     refreshNow()
     editView()
    end)
   end
   if i < count then
    roundButton(row, 276 - 36, 7, "chevrondown", function()
     d.pieces[i], d.pieces[i + 1] = d.pieces[i + 1], d.pieces[i]
     if openIndex == i then openIndex = i + 1 elseif openIndex == i + 1 then openIndex = i end
     refreshNow()
     editView()
    end)
   end
   if openIndex ~= i then
    row.MouseEnter:Connect(function() tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 0.97}) end)
    row.MouseLeave:Connect(function() tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end)
   end
   local function toggleOpen()
    openIndex = openIndex ~= i and i or nil
    showAdd = false
    editView()
   end
   row.Activated:Connect(toggleOpen)
   tile.Activated:Connect(toggleOpen)
   y += 48
   if openIndex == i then
    y = pieceFields(p, y, summary)
    local rm = kit.softButton(scroll, 12, y, 276, 30, function()
     table.remove(d.pieces, i)
     openIndex = nil
     refreshNow()
     editView()
    end, nil, 15)
    centered(rm, 276, 30, "delete", "Remove piece", DANGER, 12)
    y += 38
   end
  end
  local full = count >= WG.MAX_PIECES
  local addBtn = kit.softButton(scroll, 12, y + 4, 276, 36, function()
   if count >= WG.MAX_PIECES then return end
   showAdd = not showAdd
   openIndex = nil
   editView()
  end, nil, 18, full)
  local addLabel = centered(addBtn, 276, 36, "add", full and "8 pieces max" or "Add piece", C.TEXT, 13)
  if full then addLabel.TextTransparency = 0.5 end
  y += 48
  if showAdd and not full then
   for n, kind in WG.PIECE_ORDER do
    local col, row = (n - 1) % 3, (n - 1) // 3
    chip(scroll, 12 + col * 94, y + row * 40, 88, WG.PIECES[kind].icon, WG.PIECES[kind].name, false, function()
     d.pieces[#d.pieces + 1] = newPiece(kind)
     openIndex = #d.pieces
     showAdd = false
     refreshNow()
     editView()
    end)
   end
   y += 80
  end
  local del = kit.softButton(foot, 12, 12, 140, 40, nil, Color3.fromRGB(52, 22, 24), 20)
  local delText, delGlyph = centered(del, 140, 40, "delete", "Hold to delete", DANGER, 12)
  _G._nv_micro.hold(del, {
   z = 21,
   label = delText,
   ink = Color3.new(1, 1, 1),
   inkFrom = {delText, delGlyph},
   done = "Deleted",
   glow = true,
   after = 0.45,
   onHold = function()
    deleteDraft()
    panel.open("list")
   end,
  })
  primary(foot, 160, 12, 128, "Done", function() panel.close() end)
  setPanelHeight(y + 8, true, instant)
  task.defer(function() if scroll.Parent then scroll.CanvasPosition = keep end end)
 end

 function panel.open(view, id)
  if not (pill.expanded and pill.deckMode == 1) then return end
  if draft and not (view == "edit" and id == draft.id) then commit() end
  if view == "edit" then
   local spec = store.find(id)
   if not (spec and mounted[id]) then
    view = "list"
   elseif not draft then
    draft = copySpec(spec)
    for _, p in draft.pieces do
     if p.type == "image" then previews[p] = {ready = true, loadedSrc = p.src} end
    end
    openIndex, showAdd = nil, #draft.pieces == 0
   end
  end
  local opening = not panel.isOpen
  panel.isOpen, panel.view = true, view
  editor:SetAttribute("_nvClosing", nil)
  if view == "edit" then editView(opening) else listView(opening) end
  if opening then
   editorFrame.ZIndex = editorLayer + 1
   pill.deckRise({editor}, 0, false)
  end
 end
 function panel.close()
  if not panel.isOpen then return end
  panel.isOpen = false
  commit()
  pcall(function()
   local f = userInputService:GetFocusedTextBox()
   if f and f:IsDescendantOf(editor) then f:ReleaseFocus() end
  end)
  editor:SetAttribute("_nvClosing", true)
  for _, d in editor:GetDescendants() do
   if d.Name == "Lift" and d:IsA("GuiObject") then
    tween(d, TweenInfo.new(0), {BackgroundTransparency = 1})
   end
  end
  pill.playFade(editor, 1, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
  task.delay(0.18, function()
   if panel.isOpen then return end
   local prev = pill.cardFade[editor]
   if prev then pcall(function() prev:Cancel() end) pill.cardFade[editor] = nil end
   editor.Visible = false
   if editor:IsA("CanvasGroup") then editor.GroupTransparency = 0 end
   editor:SetAttribute("_nvClosing", nil)
   editorFrame.ZIndex = editorLayer
   clearView()
  end)
 end
 pillBtn.Activated:Connect(function()
  if panel.isOpen then panel.close() else panel.open("list") end
 end)

 local pillShown = false
 local function paintPill()
  local want = pill.expanded and _nvL.wrap and _nvL.wrap.Visible and pill.deckMode == 1 or false
  if not want and panel.isOpen then panel.close() end
  if want == pillShown then return end
  pillShown = want
  if want then
   pillCard.Visible = true
   pillCard.Position = UDim2.fromOffset(0, 100); pill.setFade(pillCard, 1)
   tween(pillCard, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(0, 92), GroupTransparency = 0})
  else
   tween(pillCard, quick, {Position = UDim2.fromOffset(0, 98), GroupTransparency = 1})
   task.delay(0.22, function() if not pillShown then pillCard.Visible = false end end)
  end
 end
 local basePaint = pill.paintReset
 pill.paintReset = function()
  if basePaint then basePaint() end
  paintPill()
 end

 store.load()
 local function mountOne(spec)
  local ok, err = pcall(mount, spec)
  if not ok then warn("Yunk widget: " .. tostring(err)) end
 end
 for _, spec in store.list do
  if spec.id == "nvfps" then mountOne(spec) end
 end
 for _, spec in store.list do
  if spec.id ~= "nvfps" then mountOne(spec) end
 end
end
