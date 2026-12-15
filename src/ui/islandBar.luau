return function(Cards, env)
 local isl, conns, spring, ease, createInstance, _nvL = env.isl, env.conns, env.spring, env.ease, env.createInstance, env._nvL
 local WHITE, SUBTLE = env.WHITE, env.SUBTLE
 local UIS = game:GetService("UserInputService")
 local TS = game:GetService("TextService")
 local WHEEL, TOUCH, MOUSE1, MOVE = Enum.UserInputType.MouseWheel, Enum.UserInputType.Touch, Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseMovement
 local PLAYERS = game:GetService("Players")
 local RATIO, FONT_RATIO, ICON_RATIO = 7, 0.28, 0.36
 local BASE_W, BASE_VW, BASE_VH = 420, 1710, 984
 local PLACEHOLDER = "Run a command"
 local GREY = Color3.fromRGB(122, 122, 127)
 local FONT = Font.fromEnum(Enum.Font.GothamMedium)
 local BOLD = Font.fromEnum(Enum.Font.GothamBold)
 local NK = NumberSequenceKeypoint.new
 local SLOTS = 5
 local HINT = {p = "player", n = "number", s = "text", t = "text", id = "id"}
 local KEYCAP = '<font color="#d2d2d6">%s</font>'
 local M = {}
 local C = {
  dock = "top", want = false, closing = false, opening = false, swiped = false, boost = 0, dir = 0, hist = {}, histAt = 0,
  w = {x = 120, v = 0, g = 120}, h = {x = 36, v = 0, g = 36}, y = {x = 10, v = 0, g = 10}, cx = 0,
  a = 0, swap = 0, ph = 1, tiles = {}, key = "", sel = 0, ghost = "",
  k = {x = 0, v = 0, g = 0}, ph2 = {x = 0, v = 0, g = 0},
 }

 local function unit(v) return math.clamp(v, 0, 1) end
 local function lerp(a, b, t) return a + (b - a) * t end
 local function metrics(vw, vh)
  local fit = math.min(vw / BASE_VW, vh / BASE_VH)
  local floorW = (UIS.TouchEnabled and not UIS.MouseEnabled) and 300 or 280
  local w = math.min(math.max(BASE_W * math.clamp(fit, 0.6, 2.25), floorW), vw - 24)
  w = 2 * math.floor(w / 2 + 0.5)
  local h = math.floor(w / RATIO + 0.5)
  local k = w / BASE_W
  local pk = math.max(w / 440, 0.74)
  M.vw, M.vh, M.k, M.pk, M.w, M.h = vw, vh, k, pk, w, h
  M.maxW = math.min(math.floor(w * 1.3), vw - 24)
  M.font = math.floor(h * FONT_RATIO + 0.5)
  M.icon = math.floor(h * ICON_RATIO + 0.5)
  M.leadX = math.floor(h * 0.5 + 2 * k + 0.5)
  M.padL, M.actionR = M.leadX + math.floor(M.icon * 0.5 + 9 * k + 0.5), math.floor(h * 0.5 + 0.5)
  M.closedW, M.closedH = math.floor(120 * math.max(pk, 0.8) + 0.5), math.floor(36 * math.max(pk, 0.8) + 0.5)
  M.y = 10
  M.gap = math.floor(8 * pk + 0.5)
  M.pad = math.floor(8 * pk + 0.5)
  M.rowGap = 2
  M.rowH = math.max(40, math.floor(46 * pk + 0.5))
  M.head = math.floor(36 * pk + 0.5)
  M.foot = UIS.KeyboardEnabled and math.max(26, math.floor(30 * pk + 0.5)) or M.pad
  M.title = math.max(11, math.floor(12 * pk + 0.5))
  M.label = math.max(12, math.floor(14 * pk + 0.5))
  M.note = math.max(11, math.floor(12 * pk + 0.5))
 end
 metrics(1710, 984)

 local sg = isl.sg
 local function new(class, parent, props)
  props = props or {}
  props.Parent = parent
  return createInstance(class, props)
 end
 local function plain(f)
  f:SetAttribute("NvNoTone", true)
  return f
 end
 local root = plain(new("Frame", sg, {
   Name = "SearchBar", AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0,
   ClipsDescendants = false, Visible = false, Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(120, 36), ZIndex = 6,
 }))
 new("UICorner", root, {CornerRadius = UDim.new(1, 0)})
 local body = new("UIGradient", root, {Name = "Body", Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28))})
 local shadow, contact
 pcall(function()
  shadow = new("UIShadow", root, {Name = "DarkGlow", Color = Color3.new(0, 0, 0), BlurRadius = UDim.new(0, 40), Offset = UDim2.fromOffset(0, 16), Transparency = 1, ZIndex = -2})
  contact = new("UIShadow", root, {Name = "Contact", Color = Color3.new(0, 0, 0), BlurRadius = UDim.new(0, 10), Offset = UDim2.fromOffset(0, 3), Transparency = 1, ZIndex = -1})
 end)
 local solid = plain(new("Frame", root, {Name = "Solid", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1}))
 new("UICorner", solid, {CornerRadius = UDim.new(1, 0)})
 local solidTint = new("UIGradient", solid, {Rotation = 90})
 local function tintSolid()
  local active = _G._nv_themeActive
  local skin = type(active) == "table" and type(active.scene) == "table" and active.scene.island or nil
  solid.BackgroundColor3 = skin and WHITE or Color3.new(0, 0, 0)
  solidTint.Color = typeof(skin) == "ColorSequence" and skin or ColorSequence.new(WHITE)
 end
 local solidRim = new("UIStroke", solid, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = WHITE, Thickness = 1, Transparency = 1})
 pcall(function() solidRim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
 new("UIGradient", solidRim, {Rotation = 90, Transparency = NumberSequence.new({NK(0, 0.8), NK(0.5, 0.93), NK(1, 0.89)})})
 local rimHolder = plain(new("Frame", root, {Name = "Rim", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 8}))
 new("UICorner", rimHolder, {CornerRadius = UDim.new(1, 0)})
 local rim = new("UIStroke", rimHolder, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 1})
 pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
 new("UIGradient", rim, {Rotation = 90, Transparency = NumberSequence.new({NK(0, 0.84), NK(0.5, 0.92), NK(1, 0.78)})})
 _G._nv_glassParts[body] = rim
 local ringHolder = plain(new("Frame", root, {Name = "Ring", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9}))
 new("UICorner", ringHolder, {CornerRadius = UDim.new(1, 0)})
 local ring = new("UIStroke", ringHolder, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = WHITE, Thickness = 1.5, Transparency = 1})
 pcall(function() ring.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
 local ringSweep = new("UIGradient", ring, {Color = ColorSequence.new({
   ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 150, 90)), ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 90, 160)),
   ColorSequenceKeypoint.new(0.5, Color3.fromRGB(170, 100, 255)), ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 160, 255)),
   ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 150, 90)),
 })})
 local place = new("TextLabel", root, {
   Name = "Hint", BackgroundTransparency = 1, FontFace = FONT, Text = PLACEHOLDER, TextSize = M.font, TextColor3 = GREY,
   TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5,
 })
 local box = new("TextBox", root, {
   Name = "Input", BackgroundTransparency = 1, FontFace = FONT, Text = "", PlaceholderText = "", TextSize = M.font, TextColor3 = WHITE,
   TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, ClearTextOnFocus = false, ClipsDescendants = true, AnchorPoint = Vector2.new(0, 0.5), ZIndex = 6,
 })
 local action = new("TextButton", root, {
   Name = "Action", BackgroundTransparency = 1, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5),
   Size = UDim2.fromOffset(M.icon + 16, M.icon + 16), ZIndex = 7,
 })
 local clear = isl.icon(action, "clear", M.icon, GREY, 7)
 clear.ImageTransparency = 1
 local lead = isl.icon(root, "search", M.icon, GREY, 5)
 lead.ImageTransparency = 1
 local ghost = new("TextLabel", root, {
   Name = "Ghost", BackgroundTransparency = 1, FontFace = FONT, Text = "", TextSize = M.font, TextColor3 = GREY,
   TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5,
 })

 local panel = plain(new("Frame", sg, {
   Name = "SearchPanel", AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 1,
   BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 5,
 }))
 local panelCorner = new("UICorner", panel, {CornerRadius = UDim.new(0, 26)})
 local panelShadow
 pcall(function()
  panelShadow = new("UIShadow", panel, {Name = "DarkGlow", Color = Color3.new(0, 0, 0), BlurRadius = UDim.new(0, 38), Offset = UDim2.fromOffset(0, 16), Transparency = 1, ZIndex = -2})
 end)
 local panelBody = new("UIGradient", panel, {Name = "Body", Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28))})
 local panelEdge = plain(new("Frame", panel, {Name = "Outline", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 30}))
 local edgeCorner = new("UICorner", panelEdge, {CornerRadius = UDim.new(0, 26)})
 local panelRim = new("UIStroke", panelEdge, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 1})
 pcall(function() panelRim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
 new("UIGradient", panelRim, {Rotation = 90, Transparency = NumberSequence.new({NK(0, 0.84), NK(0.5, 0.92), NK(1, 0.78)})})
 _G._nv_glassParts[panelBody] = panelRim
 local caption = new("TextLabel", panel, {
   Name = "Caption", BackgroundTransparency = 1, FontFace = BOLD, Text = "", TextColor3 = SUBTLE,
   TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, ZIndex = 7,
 })
 local count = new("TextLabel", panel, {
   Name = "Count", BackgroundTransparency = 1, FontFace = FONT, Text = "", TextColor3 = GREY,
   TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = 1, ZIndex = 7,
 })
 local past = new("TextButton", panel, {Name = "Chats", BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 8})
 local pastIcon = isl.icon(past, "clock", 13, WHITE, 9)
 past.Activated:Connect(function()
  C.browse = not C.browse
  C.key, C.stamp, C.idleAt = "", nil, os.clock()
  if _G._nv_haptic then _G._nv_haptic("tick") end
 end)
 local rule = plain(new("Frame", panel, {Name = "Rule", BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7}))
 local foot = new("TextLabel", panel, {
   Name = "Keys", BackgroundTransparency = 1, FontFace = FONT, Text = "", TextColor3 = GREY, RichText = true,
   TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, ZIndex = 7,
 })
 local log = new("ScrollingFrame", panel, {
   Name = "Thread", BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(),
   AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, ZIndex = 7,
 })
 local logList = new("UIListLayout", log, {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder})
 new("UIPadding", log, {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8)})
 local function logEnd()
  if os.clock() - (C.threadAt or 0) < 1.5 then log.CanvasPosition = Vector2.new(0, math.max(0, log.AbsoluteCanvasSize.Y - log.AbsoluteWindowSize.Y)) end
 end
 log:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(logEnd)
 log:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(logEnd)
 C.typed = setmetatable({}, {__mode = "k"})
 local TONE = {
  flow = "#C586C0", word = "#569CD6", text = "#CE9178", number = "#B5CEA8", note = "#6A9955", call = "#DCDCAA", name = "#9CDCFE",
  plain = Color3.fromRGB(212, 212, 212), back = Color3.fromRGB(30, 30, 30), edge = Color3.fromRGB(60, 60, 60), dim = Color3.fromRGB(133, 133, 133),
 }
 local WORDS = {}
 for word in ("break continue do else elseif end for if in repeat return then until while"):gmatch("%a+") do WORDS[word] = TONE.flow end
 for word in ("and false function local nil not or true self"):gmatch("%a+") do WORDS[word] = TONE.word end
 local function paint(line)
  local out, i, n = {}, 1, #line
  local function put(text, color)
   text = text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
   out[#out + 1] = color and ('<font color="' .. color .. '">' .. text .. "</font>") or text
  end
  while i <= n do
   local c = line:sub(i, i)
   local j = i
   if line:sub(i, i + 1) == "--" then
    put(line:sub(i), TONE.note)
    break
   elseif c == '"' or c == "'" then
    j = i + 1
    while j <= n and line:sub(j, j) ~= c do j += line:sub(j, j) == "\\" and 2 or 1 end
    put(line:sub(i, j), TONE.text)
   elseif c:match("%d") then
    j = select(2, line:find("^[%w%.]+", i))
    put(line:sub(i, j), TONE.number)
   elseif c:match("[%a_]") then
    j = select(2, line:find("^[%w_]+", i))
    local word = line:sub(i, j)
    put(word, WORDS[word] or (line:find("^%s*[%(\"'{]", j + 1) and TONE.call) or TONE.name)
   else
    j = select(2, line:find("^[^%w_\"'%-]+", i)) or i
    put(line:sub(i, j))
   end
   i = j + 1
  end
  return table.concat(out)
 end
 local function codeView(m)
  if m.view then return m.view end
  local rows, plain, plus, minus = m.rows, true, 0, 0
  for _, row in rows do
   if row[1] == "+" then plus += 1 elseif row[1] == "-" then minus += 1 end
   if row[1] ~= "+" then plain = false end
  end
  local code, gutter, ends, marks, seen, drawn, number = {}, {}, {}, {}, 0, 0, 0
  local count = math.min(#rows, 160)
  for n = 1, count do
   local row = rows[n]
   local line = row[2]:gsub("\t", "    ")
   if row[1] ~= "-" then number += 1 end
   local mark = plain and tostring(number) or row[1] == "+" and "+" or row[1] == "-" and "-" or tostring(number)
   code[n] = row[1] == "-" and ('<font color="#F14C4C">' .. line:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;") .. "</font>") or paint(line)
   gutter[n] = mark == "+" and '<font color="#89D185">+</font>' or mark == "-" and '<font color="#F14C4C">-</font>' or mark
   seen += #line + 1
   drawn += #mark + 1
   ends[n], marks[n] = seen, drawn
  end
  m.view = {
   code = table.concat(code, "\n"), gutter = table.concat(gutter, "\n"), ends = ends, marks = marks, size = seen, lines = count,
   more = #rows - count, plus = plus, minus = minus, wide = #tostring(number) * 8 + 18,
  }
  return m.view
 end
 function C.syncThread()
  local A = _G._nv_assist
  local list = A and A.thread and A.thread() or {}
  local rev = A and A.rev and A.rev() or 0
  if rev == C.threadRev then return #list end
  local fresh = C.threadFresh
  C.threadRev, C.bubbles, C.threadAt, C.threadFresh = rev, {}, os.clock(), false
  if not C.faded and _G._nv_scrollFade then
   C.faded = true
   pcall(_G._nv_scrollFade, log)
  end
  for _, old in log:GetChildren() do
   if old:IsA("Frame") then old:Destroy() end
  end
  for i, m in list do
   local mine, code = m.role == "user", m.role == "code"
   local line = new("Frame", log, {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i})
   local bubble = {mine = mine, dim = m.role == "note"}
   local size = #m.text
   if code then
    local view = codeView(m)
    size = view.size
    local block = new("Frame", line, {
      BackgroundColor3 = TONE.back, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 0, 0),
      AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 7,
    })
    new("UICorner", block, {CornerRadius = UDim.new(0, 10)})
    new("UIPadding", line, {PaddingBottom = UDim.new(0, 4)})
    local edge = new("UIStroke", block, {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = TONE.edge, Transparency = 1})
    pcall(function() edge.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
    local glyph = isl.icon(block, "code", 12, Color3.fromRGB(81, 154, 186), 8)
    glyph.Position = UDim2.fromOffset(18, 16)
    local name = new("TextLabel", block, {
      BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -44, 0, 32), FontFace = FONT, TextSize = 12, RichText = true,
      TextColor3 = Color3.fromRGB(204, 204, 204), TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
      Text = m.text:match("[^/]+$") .. '   <font color="#89D185">+' .. view.plus .. '</font>  <font color="#F14C4C">-' .. view.minus .. "</font>",
    })
    local rule = new("Frame", block, {BackgroundColor3 = TONE.edge, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 1), ZIndex = 8})
    local body = new("Frame", block, {
      BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, Position = UDim2.fromOffset(0, 33), Size = UDim2.new(1, -12, 0, 0),
      AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 8,
    })
    new("UIPadding", body, {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10)})
    bubble.gutter = new("TextLabel", body, {
      BackgroundTransparency = 1, Size = UDim2.fromOffset(view.wide, 0), AutomaticSize = Enum.AutomaticSize.Y, FontFace = FONT, TextSize = 12, LineHeight = 1.25, RichText = true,
      TextColor3 = TONE.dim, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, Text = view.gutter, ZIndex = 8,
    })
    bubble.text = new("TextLabel", body, {
      BackgroundTransparency = 1, Position = UDim2.fromOffset(view.wide + 14, 0), Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, FontFace = FONT, TextSize = 12,
      LineHeight = 1.25, RichText = true, TextColor3 = TONE.plain, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
      Text = view.code .. (view.more > 0 and ("\n" .. view.more .. " more lines") or ""), ZIndex = 8,
    })
    bubble.view, bubble.line, bubble.body = view, 0, body
    bubble.parts = {
     {block, "BackgroundTransparency", 0.04}, {edge, "Transparency", 0}, {glyph, "ImageTransparency", 0}, {name, "TextTransparency", 0},
     {rule, "BackgroundTransparency", 0}, {bubble.gutter, "TextTransparency", 0}, {bubble.text, "TextTransparency", 0},
    }
   else
    bubble.text = new("TextLabel", line, {
      BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, FontFace = FONT, Text = m.text, TextSize = M.note + 1, LineHeight = 1.15,
      TextColor3 = WHITE, TextTransparency = 1, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
      AutomaticSize = Enum.AutomaticSize.XY, AnchorPoint = Vector2.new(mine and 1 or 0, 0), Position = UDim2.fromScale(mine and 1 or 0, 0), ZIndex = 7,
    })
    new("UISizeConstraint", bubble.text, {MaxSize = Vector2.new(math.floor(M.w * (mine and 0.7 or 0.9)), math.huge)})
    if mine then
     new("UICorner", bubble.text, {CornerRadius = UDim.new(0, 12)})
     new("UIPadding", bubble.text, {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)})
    end
   end
   local glyphs = code and size or utf8.len(m.text)
   if not fresh and not m.old and not C.typed[m] and glyphs and (code or m.role == "assistant") then
    bubble.at, bubble.len, bubble.pace = os.clock(), glyphs, math.max(220, glyphs / 3)
    if code then
     bubble.text.MaxVisibleGraphemes, bubble.gutter.MaxVisibleGraphemes = 0, 0
     bubble.body.AutomaticSize = Enum.AutomaticSize.None
     bubble.body.Size = UDim2.new(1, -12, 0, 18)
    else
     bubble.full = m.text
     bubble.text.Text = ""
    end
   end
   C.typed[m] = true
   C.bubbles[i] = bubble
  end
  return #list
 end
 local function esc(text)
  return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
 end

 local function textWidth(s)
  if s == "" then return 0 end
  local ok, v = pcall(function() return TS:GetTextSize(s, M.font, Enum.Font.GothamMedium, Vector2.new(4000, 200)).X end)
  return ok and v or #s * M.font * 0.5
 end
 function C.need()
  local s = box.Text ~= "" and (box.Text .. C.ghost) or place.Text
  return M.padL + textWidth(s) + M.actionR + math.floor(M.icon / 2) + math.floor(M.k * 12)
 end
 function C.refit()
  local size = sg.AbsoluteSize
  if size.X < 2 or (size.X == M.vw and size.Y == M.vh) then return end
  metrics(size.X, size.Y)
  place.TextSize, box.TextSize, ghost.TextSize = M.font, M.font, M.font
  lead.Size = UDim2.fromOffset(M.icon, M.icon)
  action.Size = UDim2.fromOffset(M.icon + 16, M.icon + 16)
  C.key, C.stamp = "", nil
 end
 function C.entry(name)
  local reg = _G._nv_cmdReg
  if type(reg) ~= "table" then return nil end
  for _, c in reg do
   if c.name == name then return c end
  end
  for _, c in reg do
   for _, a in c.aliases or {} do
    if tostring(a):lower() == name then return c end
   end
  end
  return nil
 end
 function C.usage(c)
  local out = {}
  for tok in (type(c.args) == "string" and c.args or ""):gmatch("<([^>]+)>") do
   out[#out + 1] = HINT[tok] or (tok:gsub("|", " or "))
  end
  return table.concat(out, " ")
 end
 function C.cmdRow(c)
  return {kind = "cmd", name = c.name, title = c.name, extra = C.usage(c), note = c.desc or "", icon = _G._nv_cmdIcon and _G._nv_cmdIcon(c.name)}
 end
 function C.favorites()
  local set = _G._nv_pinnedCmds
  if type(set) ~= "table" then
   set = {}
   pcall(function()
    if isfile and isfile("Yunk/pinned_cmds.json") then
     for _, v in game:GetService("HttpService"):JSONDecode(readfile("Yunk/pinned_cmds.json")) do set[v] = true end
    end
   end)
  end
  local names = {}
  for name, on in set do
   if on then names[#names + 1] = name end
  end
  table.sort(names)
  local out = {}
  for _, name in names do
   local c = #out < SLOTS and C.entry(name)
   if c then out[#out + 1] = C.cmdRow(c) end
  end
  return out
 end
 function C.recent()
  local kit = _G._nv_kit
  local out = {}
  for _, text in (kit and kit.recent) or {} do
   if #out == SLOTS then break end
   local word, rest = text:match("^(%S+)%s*(.*)$")
   local c = word and C.entry(word:lower())
   out[#out + 1] = {kind = "recent", name = text, title = word or text, extra = rest, note = c and c.desc or "",
    icon = c and _G._nv_cmdIcon and _G._nv_cmdIcon(c.name) or "clock", run = text}
  end
  return out
 end
 function C.matches(q)
  local reg = _G._nv_cmdReg
  local found = {}
  for _, c in type(reg) == "table" and reg or {} do
   if c.name ~= "unlockcam" and c.name:sub(1, 2) == "un" and q:sub(1, 2) ~= "un" then continue end
   local rank = c.name == q and 0 or (c.name:sub(1, #q) == q and 2) or (c.name:find(q, 1, true) and 4) or nil
   if rank ~= 0 then
    for _, a in c.aliases or {} do
     local alias = tostring(a):lower()
     if alias == q then rank = 1; break end
     if alias:sub(1, #q) == q then rank = math.min(rank or 3, 3) end
    end
   end
   if rank then found[#found + 1] = {c = c, rank = rank} end
  end
  table.sort(found, function(a, b)
   if a.rank ~= b.rank then return a.rank < b.rank end
   if #a.c.name ~= #b.c.name then return #a.c.name < #b.c.name end
   return a.c.name < b.c.name
  end)
  local out = {}
  for i = 1, math.min(SLOTS, #found) do out[i] = C.cmdRow(found[i].c) end
  return out, #found
 end
 function C.people(c, partial)
  local out = {}
  local everyone = PLAYERS:GetPlayers()
  table.sort(everyone, function(a, b) return a ~= _nvL.lp and b == _nvL.lp end)
  for _, p in everyone do
   if #out == SLOTS then break end
   if partial == "" or p.Name:lower():find(partial, 1, true) or p.DisplayName:lower():find(partial, 1, true) then
    out[#out + 1] = {kind = "player", name = p.Name, title = p.DisplayName, note = "@" .. p.Name, run = c.name .. " " .. p.Name,
     face = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=48&h=48"}
   end
  end
  return out
 end
 function C.remember(text)
  C.hist[#C.hist + 1] = text
  C.histAt = 0
  local kit = _G._nv_kit
  if kit and kit.remember then kit.remember(text) end
 end
 function C.exec(text)
  C.remember(text)
  if _G._nv_haptic then _G._nv_haptic("tap") end
  box.Text = ""
  C.hide()
  if _G._nv_execCmd then task.spawn(pcall, _G._nv_execCmd, text, false) end
 end
 function C.assist(force)
  local A = _G._nv_assist
  local text = box.Text:match("^%s*(.-)%s*$")
  if not A or not (force or text:find("%S%s+%S")) then return nil end
  if not A.ready() then
   return {{kind = "hint", name = "hint", title = "Set up the assistant", note = A.missing() .. " in Settings, AI Agent", icon = "sparkle"}}, "Assistant", 0, ""
  end
  if C.browse then
   local rows = {{kind = "chat", name = "new", title = "New chat", note = "Start a fresh conversation", icon = "add"}}
   for _, chat in A.chats(text) do
    if #rows < SLOTS then rows[#rows + 1] = {kind = "chat", name = "chat" .. chat.id, id = chat.id, title = chat.title, note = chat.note, icon = "chat"} end
   end
   return rows, "Chats", 1, "Enter opens"
  end
  local state = A.state()
  if state.asking then
   return {{kind = "act", name = "allow" .. state.asking, title = "Allow this?", note = state.asking, icon = "code"}}, "Assistant", 1, "Enter allows"
  end
  if state.busy and text == "" then
   return {{kind = "act", name = "busy" .. state.status, title = "Thinking", note = state.status, icon = "sparkle", chip = "Stop"}}, "Assistant", 1, "Enter stops"
  end
  if text == "" and state.pending then
   return {{kind = "act", name = "run" .. state.pending.label, title = state.pending.label, note = state.pending.note, icon = state.pending.icon}}, "Assistant", 1, "Enter runs"
  end
  if text == "" then
   return {{kind = "hint", name = "wait", title = "Ask a follow-up", note = A.label(), icon = "sparkle"}}, "Assistant", 0, ""
  end
  return {{kind = "ask", name = "ask", title = "Ask the assistant", note = A.label(), icon = "sparkle"}}, "Assistant", 1, "Enter asks"
 end
 function C.pick(row)
  if not row or row.kind == "hint" or row.kind == "usage" then return end
  if row.kind == "chat" then
   local A = _G._nv_assist
   if A and row.id then A.open(row.id) elseif A then A.fresh() end
   C.browse, C.threadFresh, C.threadAt, C.idleAt = false, true, os.clock(), os.clock()
   box.Text = ""
   C.key, C.stamp = "", nil
   return
  end
  if row.kind == "act" then
   if _G._nv_assist then _G._nv_assist.act() end
   C.key, C.stamp, C.idleAt = "", nil, os.clock()
   return
  end
  if row.kind == "ask" then
   local A = _G._nv_assist
   local text = box.Text:match("^%s*(.-)%s*$")
   if not A or text == "" then return end
   if _G._nv_haptic then _G._nv_haptic("tap") end
   C.chat, C.threadAt, C.idleAt, C.linger = true, os.clock(), os.clock(), 14
   place.Text = "Ask a follow-up"
   if box:IsFocused() then box:ReleaseFocus() end
   A.present(text)
   box.Text = ""
   return
  end
  if row.run then C.exec(row.run); return end
  local c = C.entry(row.name)
  if c and type(c.args) == "string" and c.args ~= "" then
   C.setText(row.name .. " ")
   box:CaptureFocus()
   task.defer(function() pcall(function() box.CursorPosition = #box.Text + 1 end) end)
   return
  end
  C.remember(row.name)
  if _G._nv_haptic then _G._nv_haptic("tap") end
  box.Text = ""
  C.hide()
  task.spawn(function()
   if type(_G._nvFireBoundCmd) == "function" then
    pcall(_G._nvFireBoundCmd, row.name)
   elseif _G._nv_execCmd then
    pcall(_G._nv_execCmd, row.name, false)
   end
  end)
 end
 function C.setText(t)
  box.Text = t
  pcall(function() box.CursorPosition = #t + 1 end)
 end
 function C.makeRow(index)
  local btn = plain(new("TextButton", panel, {
    Name = "Row", BackgroundColor3 = WHITE, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 4,
  }))
  local corner = new("UICorner", btn, {CornerRadius = UDim.new(0, 12)})
  local plate = plain(new("Frame", btn, {Name = "Plate", BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5}))
  local plateCorner = new("UICorner", plate, {CornerRadius = UDim.new(0, 9)})
  local plateBody = new("UIGradient", plate, {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35))})
  if _G._nv_tone then pcall(_G._nv_tone, plateBody) end
  local glyph = isl.icon(plate, "code", 16, WHITE, 6)
  glyph.ImageTransparency = 1
  local letter = new("TextLabel", plate, {
    Name = "Letter", BackgroundTransparency = 1, FontFace = BOLD, Size = UDim2.fromScale(1, 1), TextColor3 = WHITE, TextTransparency = 1, Text = "", ZIndex = 6,
  })
  local face = new("ImageLabel", plate, {Name = "Face", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ImageTransparency = 1, Visible = false, ZIndex = 6})
  new("UICorner", face, {CornerRadius = UDim.new(1, 0)})
  local title = new("TextLabel", btn, {
    Name = "Title", BackgroundTransparency = 1, FontFace = BOLD, TextColor3 = WHITE, TextTransparency = 1, Text = "", RichText = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
  })
  local note = new("TextLabel", btn, {
    Name = "Note", BackgroundTransparency = 1, FontFace = FONT, TextColor3 = GREY, TextTransparency = 1, Text = "",
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
  })
  local chip = plain(new("Frame", btn, {Name = "Key", AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6}))
  new("UICorner", chip, {CornerRadius = UDim.new(0, 6)})
  local chipLabel = new("TextLabel", chip, {
    Name = "Label", BackgroundTransparency = 1, FontFace = BOLD, Size = UDim2.fromScale(1, 1), TextColor3 = WHITE, TextTransparency = 1, Text = "Enter", ZIndex = 7,
  })
  local t = {index = index, btn = btn, corner = corner, plate = plate, plateCorner = plateCorner, glyph = glyph, letter = letter, face = face,
   title = title, note = note, chip = chip, chipLabel = chipLabel, hover = 0, selA = 0}
  btn.MouseEnter:Connect(function() t.over = true end)
  btn.MouseLeave:Connect(function() t.over = false end)
  btn.MouseMoved:Connect(function()
   if t.row and t.row.kind ~= "hint" and t.row.kind ~= "usage" and C.hasList then C.sel = index end
  end)
  btn.Activated:Connect(function()
   if t.row and C.want and C.k.x > 0.5 then C.pick(t.row) end
  end)
  return t
 end
 for i = 1, SLOTS do C.tiles[i] = C.makeRow(i) end
 function C.paintRow(t, row)
  t.row = row
  t.btn.Active = row ~= nil and row.kind ~= "hint" and row.kind ~= "usage"
  if not row then return end
  local extra = row.extra and row.extra ~= "" and ('  <font color="#86868c">' .. esc(row.extra) .. "</font>") or ""
  t.title.Text = esc(row.title) .. extra
  t.note.Text = row.note or ""
  t.face.Visible = row.face ~= nil
  t.face.Image = row.face or ""
  if row.icon and not row.face and _G._nv_lazyFluent then _G._nv_lazyFluent(t.glyph, row.icon) end
  t.letter.Text = (row.icon or row.face) and "" or row.title:sub(1, 1):upper()
 end
 function C.list()
  if C.chat then return C.assist(true) end
  local word, rest = box.Text:match("^%s*(%S+)(.*)$")
  if word then
   word = word:lower()
   if rest == "" then
    local rows, total = C.matches(word)
    if #rows == 0 then return C.assist() end
    return rows, "Commands", 1, total .. (total == 1 and " match" or " matches")
   end
   local c = C.entry(word)
   if not c then return C.assist() end
   local partial = rest:match("^%s+(%S*)$")
   if partial and type(c.args) == "string" and c.args:sub(1, 3) == "<p>" then
    local rows = C.people(c, partial:lower())
    if #rows > 0 then return rows, "Players", partial ~= "" and 1 or 0, #rows .. (#rows == 1 and " player" or " players") end
   end
   local row = C.cmdRow(c)
   row.kind = "usage"
   return {row}, "Usage", 0, (c.aliases and #c.aliases > 0) and ("also " .. table.concat(c.aliases, ", ")) or ""
  end
  if C.swiped then
   local rows = C.favorites()
   if #rows == 0 then rows[1] = {kind = "hint", name = "hint", title = "No favorites yet", note = "Star a command in the Commands tab", icon = "star"} end
   return rows, "Favorites", 0, ""
  end
  local rows = C.recent()
  if #rows > 0 then return rows, "Recent", 0, "" end
  rows = C.favorites()
  if #rows > 0 then return rows, "Favorites", 0, "" end
  return nil
 end
 function C.refreshList()
  local stamp = box.Text .. (C.swiped and "\1" or "")
  local now = os.clock()
  if stamp == C.stamp and now - (C.listAt or 0) < 0.25 then return end
  C.stamp, C.listAt = stamp, now
  local rows, title, sel, tally = C.list()
  C.hasList = rows ~= nil
  C.chatOn = rows ~= nil and title == "Assistant"
  C.chatHead = rows ~= nil and (title == "Assistant" or title == "Chats")
  if not rows then return end
  local ids = table.create(#rows)
  for i, row in rows do ids[i] = row.kind .. row.name end
  local key = title .. "|" .. table.concat(ids, ",")
  count.Text = tally
  if key == C.key then return end
  C.key = key
  C.shown, C.rows, C.sel = rows, #rows, sel
  caption.Text = title
  for i, t in C.tiles do C.paintRow(t, rows[i]) end
 end
 function C.selected()
  return C.hasList and C.shown and C.shown[C.sel] or nil
 end
 function C.typedCmd()
  local word = box.Text:match("^%s*(%S+)%s*$")
  return word and C.entry(word:lower()) or nil
 end
 function C.syncDock()
  if isl.dock == C.dock then return false end
  C.dock = isl.dock
  local left = C.dock == "left"
  root.AnchorPoint = left and Vector2.new(0, 0.5) or Vector2.new(0.5, 0)
  panel.AnchorPoint = left and Vector2.zero or Vector2.new(0.5, 0)
  return true
 end
 function C.show(opts)
  opts = opts or {}
  tintSolid()
  C.chat, C.threadAt, C.idleAt, C.linger, C.threadFresh, C.browse = opts.chat == true, os.clock(), os.clock(), 14, true, opts.browse == true
  place.Text = C.chat and "Ask a follow-up" or PLACEHOLDER
  C.syncDock()
  if opts.swipe then C.swiped = true end
  if C.want then return end
  local atHost = C.arrived or C.handed
  C.quick = root.Visible and not atHost
  C.want, C.closing, C.opening = true, false, true
  C.arrived, C.handed = false, false
  C.shownAt = os.clock()
  if not root.Visible or atHost then
   C.refit()
   local hw, hh, hx = C.host()
   local fw, fh, fx = hw or M.closedW, hh or M.closedH, hx or isl.mid()
   root.Visible = true
   C.w.x, C.w.v, C.h.x, C.h.v, C.y.x, C.y.v = fw, 0, fh, 0, M.y, 0
   C.w.g, C.h.g, C.y.g = fw, fh, M.y
   C.cx = fx
   C.k.x, C.k.v, C.ph2.x, C.ph2.v, C.a = 0, 0, 0, 0, hw and 1 or 0
   C.solid, C.arrived = hw and 1 or 0, false
   C.squeeze = opts.swipe and math.floor(fw * 0.86) or nil
   C.key, C.stamp = "", nil
  end
  if _G._nv_haptic then _G._nv_haptic("tick") end
  if not opts.passive then box:CaptureFocus() end
 end
 function C.chatOpen()
  return C.want and C.chat == true
 end
 function C.stay(seconds)
  C.idleAt, C.linger = os.clock(), seconds
 end
 function C.hide()
  if not C.want then return end
  tintSolid()
  C.want, C.opening, C.closing = false, false, true
  C.closeAt = os.clock()
  if box:IsFocused() then box:ReleaseFocus() end
 end
 function C.host()
  local left = isl.dock == "left"
  if isl.rowOn and isl.rowMid then
   local f = isl.rowMid
   return f.Size.X.Offset, f.Size.Y.Offset, left and f.Position.Y.Offset or f.Position.X.Offset
  end
  if isl.on and isl.state == "compact" and isl.root then
   return isl.root.Size.X.Offset, isl.root.Size.Y.Offset, isl.mid()
  end
  if Cards.hostRect then
   local w, h, along = Cards.hostRect()
   if w then return w, h, along end
  end
  return nil
 end
 function C.covers()
  return C.want or (root.Visible and not C.arrived and (C.a or 0) > 0.12)
 end
 function C.hidesHost()
  return root.Visible and not C.arrived
 end
 function C.accept()
  local row = C.hasList and C.shown and C.shown[math.max(C.sel, 1)]
  if not row then return end
  if row.run then C.setText(row.run) elseif row.kind == "cmd" then C.setText(row.name .. " ") end
 end
 function C.submit()
  local t = box.Text:match("^%s*(.-)%s*$")
  local row = C.selected()
  if C.chat then
   if row then C.pick(row) end
   return
  end
  local same = row and row.kind == "cmd" and C.typedCmd()
  if row and not (same and same.name == row.name) then C.pick(row); return end
  if t ~= "" then C.exec(t); return end
  box.Text = ""
  C.hide()
 end
 function C.pointIn(f, margin)
  local m = UIS:GetMouseLocation() + sg.AbsolutePosition
  local p, s = f.AbsolutePosition, f.AbsoluteSize
  margin = margin or 0
  return m.X >= p.X - margin and m.X <= p.X + s.X + margin and m.Y >= p.Y - margin and m.Y <= p.Y + s.Y + margin
 end
 conns[#conns + 1] = UIS.InputBegan:Connect(function(input, gp)
  local kind = input.UserInputType
  if kind == MOUSE1 or kind == TOUCH then
   C.downInside = root.Visible and (C.pointIn(root) or (panel.Visible and C.pointIn(panel)))
   if C.want and C.chat and not C.downInside and not box:IsFocused() then C.hide() end
   if C.want and C.chat and not box:IsFocused() and C.pointIn(root) then
    task.defer(function()
     if C.want and not box:IsFocused() then box:CaptureFocus() end
    end)
   end
   return
  end
  if kind ~= Enum.UserInputType.Keyboard then return end
  if box:IsFocused() and (input.KeyCode == Enum.KeyCode.Up or input.KeyCode == Enum.KeyCode.Down) then
   local down = input.KeyCode == Enum.KeyCode.Down
   local rows = C.hasList and C.shown and C.shown[1].kind ~= "hint" and C.shown[1].kind ~= "usage" and #C.shown or 0
   if rows > 0 then
    if C.sel == 0 then C.sel = down and 1 or rows else C.sel = (C.sel + (down and 0 or -2)) % rows + 1 end
    if _G._nv_haptic then _G._nv_haptic("tick") end
    return
   end
   local n = #C.hist
   if n == 0 then return end
   C.histAt = math.clamp(C.histAt + (input.KeyCode == Enum.KeyCode.Up and 1 or -1), 0, n)
   C.setText(C.histAt > 0 and C.hist[n - C.histAt + 1] or "")
   return
  end
 end)
 box:GetPropertyChangedSignal("Text"):Connect(function()
  local t = box.Text
  if t:find("\t", 1, true) then
   box.Text = (t:gsub("\t", ""))
   C.accept()
   return
  end
  if C.opening and t ~= "" then C.boost = 1 end
  C.refreshList()
 end)
 box.FocusLost:Connect(function(enter, input)
  if not C.want then return end
  if enter then C.submit(); return end
  if C.chat and not (input and input.KeyCode == Enum.KeyCode.Escape) then
   C.idleAt = os.clock()
   return
  end
  if input and input.KeyCode == Enum.KeyCode.Escape and box.Text ~= "" then
   box.Text = ""
   box:CaptureFocus()
   return
  end
  if C.downInside and not (input and input.KeyCode == Enum.KeyCode.Escape) then
   C.downInside = false
   task.defer(function() if C.want and not box:IsFocused() then box:CaptureFocus() end end)
   return
  end
  C.hide()
 end)
 action.Activated:Connect(function()
  if box.Text ~= "" then box.Text = "" end
  box:CaptureFocus()
 end)

 function C.swipe(z)
  if C.want or _nvL.keybindListening then return false end
  if C.closing or os.clock() - (C.closeAt or -9) < 0.3 then return true end
  C.dir = z or 0
  C.show({swipe = true})
  return true
 end
 function C.wheel(z)
  if not C.want then
   if isl.rowOn and isl.rowOver and isl.rowOver() then return C.swipe(z) end
   if isl.on and isl.state == "compact" and isl.root.Visible and C.pointIn(isl.root, 4) then return C.swipe(z) end
   return false
  end
  if not (C.pointIn(root) or (panel.Visible and C.pointIn(panel))) then return false end
  if C.swiped and box.Text == "" and os.clock() - C.shownAt > 0.6 and z * C.dir < 0 then C.hide() end
  return true
 end
 Cards.swipe = function(z) return C.swipe(z) end
 function C.bindWheel(on)
  if on == (C.bound or false) then return end
  C.bound = on
  pcall(function()
   local cas = game:GetService("ContextActionService")
   if on then
    cas:BindActionAtPriority("NVIslandSwipe", function(_, state, input)
     if input.UserInputType ~= WHEEL or state ~= Enum.UserInputState.Change then return Enum.ContextActionResult.Pass end
     if C.wheelFrame then return Enum.ContextActionResult.Sink end
     C.wheelFrame = true
     return C.wheel(input.Position.Z) and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass
    end, false, 3000, WHEEL)
   else
    cas:UnbindAction("NVIslandSwipe")
   end
  end)
 end
 isl.hit.InputChanged:Connect(function(input)
  if input.UserInputType == WHEEL and not C.wheelFrame then
   C.wheelFrame = true
   C.wheel(input.Position.Z)
  end
 end)
 isl.hit.InputBegan:Connect(function(input)
  local kind = input.UserInputType
  if (kind == TOUCH or kind == MOUSE1) and isl.state == "compact" then
   C.drag = {input = kind == TOUCH and input or nil, y = input.Position.Y, x = input.Position.X}
  end
 end)
 conns[#conns + 1] = UIS.InputChanged:Connect(function(input)
  local d = C.drag
  if not d then return end
  local kind = input.UserInputType
  if (d.input and input ~= d.input) or (not d.input and kind ~= MOVE) then return end
  local pull = isl.dock == "left" and input.Position.X - d.x or input.Position.Y - d.y
  if pull > 22 * M.k then
   C.drag = nil
   C.ateBy = d.input or MOUSE1
   isl.swipeAte = true
   isl.pressing = false
   C.swipe(1)
  end
 end)
 conns[#conns + 1] = UIS.InputEnded:Connect(function(input)
  local ate = C.ateBy
  if ate and (input == ate or (ate == MOUSE1 and input.UserInputType == MOUSE1)) then
   C.ateBy = nil
   task.defer(function() isl.swipeAte = false end)
  end
  local d = C.drag
  if not d then return end
  if input == d.input or (not d.input and input.UserInputType == MOUSE1) then C.drag = nil end
 end)

 function C.goals(dt)
  local open = C.want
  local list = C.hasList
  local panelStays = C.k.x > 0.42
  local keepPill = open or (panelStays and C.k.g == 0)
  local slow = C.swiped and open and C.boost == 0 and not C.quick
  local shape = slow and 15 or (keepPill and 24 or 30)
  local hostW, hostH = C.host()
  local goalW = keepPill and (open and math.clamp(C.need(), M.w, M.maxW) or math.max(C.w.g, M.w)) or hostW or M.closedW
  if slow and C.squeeze and os.clock() - C.shownAt < 0.07 then goalW = C.squeeze end
  C.w.g = ease(C.w.g, goalW, shape, dt)
  C.h.g = ease(C.h.g, keepPill and M.h or hostH or M.closedH, shape, dt)
  C.y.g = M.y
  local kick = C.boost > 0 and 1.4 or 1
  if keepPill then
   local om, ze = slow and 16 or 17, slow and 0.86 or 0.8
   spring(C.w, dt, om * kick, ze); spring(C.h, dt, om * kick, ze - 0.04); spring(C.y, dt, om * kick, 0.9)
  else
   spring(C.w, dt, 21, 0.98); spring(C.h, dt, 21, 0.98); spring(C.y, dt, 21, 0.98)
  end
  local ready = unit((C.w.x - M.closedW) / math.max(1, M.w - M.closedW))
  if open and list and (ready > 0.38 or C.k.x > 0.02) then C.k.g = 1 else C.k.g = 0 end
  local hidden = C.k.x < 0.02
  if C.k.g == 1 then
   spring(C.k, dt, slow and 14 or 16, 0.86)
  else
   spring(C.k, dt, 24, 1)
  end
  if C.k.x < 0.002 and C.k.g == 0 then C.k.x, C.k.v = 0, 0 end
  local rows = C.rows or 1
  local said = C.chatOn and C.syncThread() or 0
  C.threadH = said > 0 and math.min(logList.AbsoluteContentSize.Y + 18, math.floor(300 * M.pk)) or 0
  C.fixedH = M.head + rows * M.rowH + (rows - 1) * M.rowGap + M.foot + 4
  C.ph2.g = C.fixedH + C.threadH
  if C.ph2.x < 1 or hidden then C.ph2.x, C.ph2.v = C.ph2.g, 0 end
  spring(C.ph2, dt, 16, 0.9)
 end
 function C.paintPanel(w, y, h)
  local k = unit(C.k.x)
  local show = k > 0.004
  if panel.Visible ~= show then panel.Visible = show end
  if not show then return end
  local s = math.min(lerp(0.9, 1, math.min(C.k.x, 1.04)), w / M.w + 0.02)
  local pw, ph = math.floor(M.w * s / 2 + 0.5) * 2, math.max(1, math.floor(C.ph2.x * s * unit(k / 0.6) + 0.5))
  local py = y + h + M.gap
  if isl.dock == "left" then
   local below = math.floor(C.cx + h / 2 + 0.5) + M.gap
   if below + ph > sg.AbsoluteSize.Y - 8 then below = math.floor(C.cx - h / 2 + 0.5) - M.gap - ph end
   panel.Position = UDim2.fromOffset(y, below)
  else
   panel.Position = UDim2.fromOffset(math.floor(C.cx + 0.5), py)
  end
  panel.Size = UDim2.fromOffset(pw, ph)
  local radius = UDim.new(0, math.min(math.floor(26 * M.pk * s + 0.5), math.floor(ph / 2)))
  panelCorner.CornerRadius, edgeCorner.CornerRadius = radius, radius
  local rise01 = unit((k - 0.1) / 0.4)
  local a = rise01 * rise01 * (3 - 2 * rise01) * C.a
  if C.k.g == 0 then a *= unit((k - 0.5) / 0.3) end
  local fg = Cards.accent()
  panel.BackgroundTransparency = 1 - a
  panelRim.Transparency = 1 - a
  if panelShadow then panelShadow.Transparency = _G._nv_glowT and _G._nv_glowT(panelShadow, 1 - 0.5 * a) or 1 - 0.5 * a end
  local labelA = unit((k - 0.52) / 0.3) * a
  local headMid = math.floor(M.head * s / 2)
  local padS = M.pad * s
  local edge = math.floor(padS + 8 * M.pk * s + 0.5)
  caption.Position = UDim2.fromOffset(edge, headMid - math.floor(M.title * 0.7) + 1)
  caption.Size = UDim2.fromOffset(math.floor(pw * 0.4), math.floor(M.title * 1.4))
  caption.TextSize = M.title
  caption.TextTransparency = 1 - labelA
  if past.Visible ~= (C.chatHead == true) then past.Visible = C.chatHead == true end
  local side = C.chatHead and 28 or 0
  past.Position = UDim2.fromOffset(pw - edge - 20, headMid - 11)
  past.Size = UDim2.fromOffset(22, 22)
  pastIcon.ImageTransparency = 1 - labelA * (C.browse and 1 or 0.6)
  count.Position = UDim2.fromOffset(math.floor(pw * 0.4), headMid - math.floor(M.note * 0.7) + 1)
  count.Size = UDim2.fromOffset(math.floor(pw * 0.6) - edge - side, math.floor(M.note * 1.4))
  count.TextSize = M.note
  count.TextTransparency = 1 - labelA
  local keys = UIS.KeyboardEnabled
  local footH = math.floor(M.foot * s + 0.5)
  foot.Visible, rule.Visible = keys, keys
  if keys then
   local picked = C.selected()
   local fills = picked and picked.kind == "cmd" and picked.extra ~= "" and not C.typedCmd()
   local hint = KEYCAP:format("Tab") .. " complete   " .. KEYCAP:format("Enter") .. (fills and " fill   " or " run   ") .. KEYCAP:format("Esc") .. " close"
   if foot.Text ~= hint then foot.Text = hint end
   foot.Position = UDim2.new(0, edge, 1, -footH)
   foot.Size = UDim2.fromOffset(math.max(pw - 2 * edge, 0), footH)
   foot.TextSize = math.max(10, M.note - 1)
   foot.TextTransparency = 1 - labelA * 0.9
   rule.Position = UDim2.new(0, 0, 1, -footH)
   rule.Size = UDim2.fromOffset(pw, 1)
   rule.BackgroundTransparency = 1 - 0.08 * labelA
  end
  local rowH = M.rowH * s
  local rowW = math.floor(pw - 2 * padS + 0.5)
  local thread = (C.threadH or 0) > 0 and math.max(C.ph2.x - (C.fixedH or 0), 0) or 0
  local top = (M.head + thread) * s
  local showLog = thread > 1
  if log.Visible ~= showLog then log.Visible = showLog end
  if showLog then
   log.Position = UDim2.fromOffset(edge, math.floor(M.head * s + 0.5))
   log.Size = UDim2.fromOffset(math.max(pw - 2 * edge, 0), math.max(math.floor(thread * s + 0.5) - 6, 0))
   for _, bubble in C.bubbles or {} do
    if bubble.parts then
     for _, part in bubble.parts do part[1][part[2]] = 1 - (1 - part[3]) * labelA end
    else
     bubble.text.TextTransparency = 1 - labelA * (bubble.mine and 1 or bubble.dim and 0.45 or 0.88)
     if bubble.mine then bubble.text.BackgroundTransparency = 1 - 0.13 * labelA end
    end
    if bubble.len then
     local seen = (os.clock() - bubble.at) * bubble.pace
     local done = seen >= bubble.len
     if bubble.full then
      bubble.text.Text = done and bubble.full or bubble.full:sub(1, (utf8.offset(bubble.full, math.floor(seen) + 1) or #bubble.full + 1) - 1)
     else
      local view = bubble.view
      while bubble.line < view.lines and (view.ends[bubble.line] or 0) <= seen do bubble.line += 1 end
      bubble.text.MaxVisibleGraphemes = done and -1 or math.floor(seen)
      bubble.gutter.MaxVisibleGraphemes = done and -1 or (view.marks[bubble.line] or 0)
      if done then
       bubble.body.AutomaticSize = Enum.AutomaticSize.Y
      else
       local each = bubble.text.AbsoluteSize.Y / math.max(1, view.lines + (view.more > 0 and 1 or 0))
       bubble.body.Size = UDim2.new(1, -12, 0, 18 + math.ceil(bubble.line * each))
      end
     end
     if done then bubble.len = nil end
     C.threadAt = os.clock()
    end
   end
  end
  local rise = math.floor(8 * M.pk * (1 - k) + 0.5)
  local dt = C.dt or 0
  local shownRows = C.shown and #C.shown or 0
  local rowR = UDim.new(0, math.floor(12 * M.pk * s + 0.5))
  local plateS = math.floor(rowH - 12 * M.pk * s + 0.5)
  local plateX = math.floor(6 * M.pk * s + 0.5)
  local glyphS = math.floor(plateS * 0.54 + 0.5)
  local textX = plateX + plateS + math.floor(11 * M.pk * s + 0.5)
  local mid = math.floor(rowH / 2 + 0.5)
  local chipH = math.floor(M.note + 8)
  local chipW = keys and math.ceil(M.note * 3.4) + 10 or 0
  local textW = math.max(rowW - textX - chipW - math.floor(12 * M.pk * s + 0.5), 0)
  local active = _G._nv_profileRuntime and _G._nv_profileRuntime.activeArgs
  for i, t in C.tiles do
   local row = t.row
   local vis = row ~= nil and i <= shownRows
   if t.btn.Visible ~= vis then t.btn.Visible = vis end
   if vis then
    local pickable = row.kind ~= "hint" and row.kind ~= "usage"
    t.selA = ease(t.selA, C.sel == i and 1 or 0, 24, dt)
    t.hover = ease(t.hover, t.over and pickable and 1 or 0, 18, dt)
    local stagger = unit((k - 0.3 - i * 0.03) / 0.4) * a
    t.btn.Position = UDim2.fromOffset(math.floor(padS + 0.5), math.floor(top + (i - 1) * (rowH + M.rowGap) + rise + 0.5))
    t.btn.Size = UDim2.fromOffset(rowW, math.floor(rowH + 0.5))
    t.corner.CornerRadius = rowR
    t.btn.BackgroundTransparency = 1 - (0.1 * t.selA + 0.045 * t.hover * (1 - t.selA)) * stagger
    local lit = row.kind == "cmd" and active ~= nil and active[row.name] ~= nil
    t.plate.Position = UDim2.fromOffset(plateX, math.floor((rowH - plateS) / 2 + 0.5))
    t.plate.Size = UDim2.fromOffset(plateS, plateS)
    t.plateCorner.CornerRadius = UDim.new(0, row.face and plateS or math.floor(plateS * 0.3 + 0.5))
    t.plate.BackgroundTransparency = 1 - stagger
    t.glyph.Visible = row.icon ~= nil and not row.face
    t.glyph.Size = UDim2.fromOffset(glyphS, glyphS)
    t.glyph.ImageColor3 = lit and fg or WHITE
    t.glyph.ImageTransparency = 1 - (lit and 1 or 0.9) * stagger
    t.letter.TextSize = math.max(10, math.floor(plateS * 0.46))
    t.letter.TextTransparency = 1 - 0.82 * stagger
    t.face.ImageTransparency = 1 - stagger
    local two = t.note.Text ~= ""
    t.title.TextSize, t.note.TextSize = M.label, M.note
    t.title.Position = UDim2.fromOffset(textX, two and mid - M.label - 5 or mid - math.floor(M.label / 2) - 3)
    t.title.Size = UDim2.fromOffset(textW, M.label + 6)
    t.title.TextTransparency = 1 - stagger * (pickable and 1 or 0.8)
    t.note.Visible = two
    t.note.Position = UDim2.fromOffset(textX, mid)
    t.note.Size = UDim2.fromOffset(textW, M.note + 6)
    t.note.TextTransparency = 1 - stagger
    local chipA = keys and pickable and t.selA * stagger or 0
    t.chip.Visible = chipA > 0.01
    t.chip.Position = UDim2.new(1, -math.floor(8 * M.pk * s + 0.5), 0, mid)
    t.chip.Size = UDim2.fromOffset(chipW, chipH)
    t.chip.BackgroundTransparency = 1 - 0.1 * chipA
    t.chipLabel.Text = row.chip or "Enter"
    t.chipLabel.TextSize = math.max(10, M.note - 1)
    t.chipLabel.TextTransparency = 1 - 0.75 * chipA
   end
  end
 end
 function C.paintShadow(a)
  local onRow = isl.rowOn
  local k = C.solid
  local hostBlur, hostOff, hostA, hostC = 38, 16, 0.5, 0.38
  if onRow then hostBlur, hostOff, hostA, hostC = 22, 8, 0.5, 0 end
  local lit = C.handed and 0 or a
  local sa = lerp(0.36, hostA, k) * lit
  local ca = lerp(0.24, hostC, k) * lit
  if shadow then
   shadow.BlurRadius = UDim.new(0, math.floor(lerp(40, hostBlur, k) + 0.5))
   shadow.Offset = UDim2.fromOffset(0, math.floor(lerp(16, hostOff, k) + 0.5))
   shadow.Transparency = _G._nv_glowT and _G._nv_glowT(shadow, 1 - sa) or 1 - sa
  end
  if contact then contact.Transparency = _G._nv_glowT and _G._nv_glowT(contact, 1 - ca) or 1 - ca end
 end
 function C.step(dt)
  C.wheelFrame = false
  C.dt = dt
  C.refit()
  local over = root.Visible and C.want and (C.pointIn(root) or (panel.Visible and C.pointIn(panel)))
  local mainOver = not C.want and not _nvL.keybindListening and ((isl.rowOn and isl.rowOver and isl.rowOver()) or (isl.on and isl.state == "compact" and isl.root.Visible and C.pointIn(isl.root, 4)))
  C.bindWheel((over or mainOver) and UIS.MouseEnabled ~= false and true or false)
  if not root.Visible then return end
  local state = C.chat and _G._nv_assist and _G._nv_assist.state() or nil
  C.glow = ease(C.glow or 0, state and state.busy and 1 or 0, 8, dt)
  if C.want and state and not box:IsFocused() then
   if state.busy or state.asking or C.pointIn(root, 6) or (panel.Visible and C.pointIn(panel, 6)) then
    C.idleAt = os.clock()
   elseif os.clock() - (C.idleAt or 0) > (C.linger or 14) then
    C.hide()
   end
  end
  C.refreshList()
  C.goals(dt)
  local hostW, hostH, hostX = C.host()
  local pill = C.want or C.k.x > 0.42
  local goalX = (not pill and hostX) or isl.mid()
  if pill and isl.dock == "left" then
   local vh = sg.AbsoluteSize.Y
   local low = isl.inset() + 8 + M.h / 2
   goalX = math.max(math.min(goalX, vh - 8 - M.h / 2 - M.gap - C.ph2.g), low)
  end
  if C.syncDock() then C.cx = goalX end
  C.cx = ease(C.cx, goalX, pill and 14 or 24, dt)
  C.arrived = hostW ~= nil and not C.want and math.abs(C.w.x - hostW) < 3 and math.abs(C.h.x - hostH) < 2 and math.abs(C.cx - hostX) < 2
  local solidGoal = 0
  if hostW then
   local dw, dh = M.w - hostW, M.h - hostH
   local pw = unit((C.w.x - hostW) / (math.abs(dw) < 1 and 1 or dw))
   local ph = unit((C.h.x - hostH) / (math.abs(dh) < 1 and 1 or dh))
   local p = unit(math.max(pw, ph) / 0.55)
   solidGoal = 1 - p * p * (3 - 2 * p)
  end
  C.solid = solidGoal
  local holdShell = hostW ~= nil and not C.want and not C.handed
  C.a = ease(C.a, (C.want or holdShell or C.k.x > 0.3) and 1 or 0, C.want and 22 or (C.arrived and 30 or 15), dt)
  if C.opening and math.abs(C.w.x - C.w.g) < 1 and math.abs(C.h.x - M.h) < 0.5 and math.abs(C.w.v) < 8 then C.opening = false end
  if C.boost > 0 and math.abs(C.w.x - C.w.g) < 2 then C.boost = 0 end
  if not C.want and C.a < 0.012 and C.k.x < 0.01 then
   root.Visible, panel.Visible, C.closing, C.a, C.swiped = false, false, false, 0, false
   C.solid, C.arrived, C.handed = 0, false, false
   place.TextTransparency, box.TextTransparency, ghost.TextTransparency = 1, 1, 1
   clear.ImageTransparency, lead.ImageTransparency = 1, 1
   C.w.v, C.h.v, C.y.v, C.boost = 0, 0, 0, 0
   C.key, C.stamp = "", nil
   return
  end
  local w, h = math.max(40, math.floor(C.w.x / 2 + 0.5) * 2), math.max(20, math.floor(C.h.x + 0.5))
  local y = math.floor(C.y.x + 0.5)
  root.Size = UDim2.fromOffset(w, h)
  root.Position = isl.at(math.floor(C.cx + 0.5), y)
  local a = unit(C.a)
  root.BackgroundTransparency = 1 - a
  solid.BackgroundTransparency = 1 - a * C.solid
  solidRim.Transparency = 1 - a * C.solid
  rim.Transparency = 1 - a * (1 - C.solid)
  ring.Transparency = 1 - a * C.glow
  if C.glow > 0.01 then ringSweep.Rotation = (ringSweep.Rotation + dt * 150) % 360 end
  C.paintShadow(a)
  C.handed = C.arrived
  local has = box.Text ~= ""
  C.ph = ease(C.ph, has and 0 or 1, 28, dt)
  C.swap = ease(C.swap, has and 1 or 0, 20, dt)
  local late = C.swiped and C.want and C.boost == 0 and not C.quick and unit((os.clock() - C.shownAt - 0.16) / 0.16) or 1
  local fit = unit((w - math.min(C.need(), M.maxW) + 28) / 28) * unit((h - M.h * 0.62) / (M.h * 0.16)) * a * late
  if isl.dock == "left" and h > M.h * 1.05 then fit *= unit((M.h * 1.35 - h) / (M.h * 0.3)) end
  local midY = math.floor(h / 2 + 0.5)
  local rowW = w - M.padL - M.actionR - math.floor(M.icon / 2) - math.floor(M.k * 12)
  local rowH = M.font + 8
  place.Position = UDim2.fromOffset(M.padL, midY)
  place.Size = UDim2.fromOffset(math.max(rowW, 0), rowH)
  place.TextTransparency = 1 - fit * C.ph
  box.Position = UDim2.fromOffset(M.padL, midY)
  box.Size = UDim2.fromOffset(math.max(rowW, 0), rowH)
  box.TextTransparency = 1 - fit
  local row = C.selected()
  local typedText = box.Text
  local tail = ""
  if row and row.kind == "cmd" and not typedText:find("%s") and row.name:sub(1, #typedText) == typedText:lower() then tail = row.name:sub(#typedText + 1) end
  C.ghost = tail
  if ghost.Text ~= tail then ghost.Text = tail end
  ghost.Position = UDim2.fromOffset(M.padL + textWidth(typedText), midY)
  ghost.Size = UDim2.fromOffset(math.max(rowW - textWidth(typedText), 0), rowH)
  ghost.TextTransparency = 1 - fit * 0.9
  local known = has and C.entry((typedText:match("^%s*(%S+)") or ""):lower())
  local leadName = known and _G._nv_cmdIcon and _G._nv_cmdIcon(known.name) or "search"
  if leadName ~= C.leadName then
   C.leadName = leadName
   if _G._nv_lazyFluent then _G._nv_lazyFluent(lead, leadName) end
  end
  lead.Position = UDim2.fromOffset(M.leadX, midY)
  lead.ImageColor3 = known and WHITE or GREY
  lead.ImageTransparency = 1 - fit
  action.Position = UDim2.fromOffset(w - M.actionR, midY)
  local shrink = math.floor(M.icon * 0.18)
  clear.ImageTransparency = 1 - fit * C.swap
  clear.Size = UDim2.fromOffset(math.floor(M.icon - shrink * (1 - C.swap)), math.floor(M.icon - shrink * (1 - C.swap)))
  C.paintPanel(w, y, h)
 end
 Cards.onStep(function(dt)
  C.step(dt)
 end)
 Cards.onStop(function()
  C.bindWheel(false)
  if _G._nv_islandBar == C then _G._nv_islandBar = nil end
  Cards.swipe = nil
 end)
 _G._nv_islandBar = C
end
