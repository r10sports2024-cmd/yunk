return function(env, replay)
local C = env.C
local _isMobile = env._isMobile
local _nvL = env._nvL
local _nv_version = env._nv_version
local createInstance = env.createInstance
local players = env.players
local saveSettings = env.saveSettings
local sg = env.sg
local tween = env.tween
local userInputService = env.userInputService
    local function finishBoot()
        if replay then return end
        if type(_G._nvMarkWelcomeDone) == "function" then
            _G._nvMarkWelcomeDone()
        end
    end
    if not replay then
        if not _nvL.welcomeEnabled then finishBoot() return end
        local shown = false
        pcall(function()
            if isfile and isfile("Yunk/welcome.txt") then
                shown = readfile("Yunk/welcome.txt"):match("^%s*(.-)%s*$") == "1"
            end
        end)
        if shown then finishBoot() return end
    end
    if _G._nv_introOpen then return end
    _G._nv_introOpen = true
    if type(_G._nvBoot) == "table" then
        if not replay then _G._nvBoot.firstRun = true end
        _G._nvBoot.tutorialOpen = true
    end

    if _G._nv_setWrapVisible then _G._nv_setWrapVisible(false, true) end
    _nvL.isOpen = false

    local I = {page = 0, gen = 0, alive = true, closing = false, finished = false, conns = {}, pages = {}, build = {}, anim = {}}
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local sc = math.clamp(math.min((vp.X - 32) / 560, (vp.Y - 40) / 400) * (_isMobile and 0.88 or 1), 0.55, 1)
    local function P(n) return math.floor(n * sc + 0.5) end
    local function TS(n) return math.max(9, math.floor(n * sc + 0.5)) end
    local function TI(t, style, dir, delay)
        return TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out, 0, false, delay or 0)
    end
    local W, H, SH = P(560), P(400), P(252)
    local BY = H - P(24) - P(46)

    local dim = createInstance("TextButton", {
    	Name = "NV_SetupDim",
    	Text = "",
    	AutoButtonColor = false,
    	BorderSizePixel = 0,
    	Size = UDim2.fromScale(1, 1),
    	BackgroundColor3 = Color3.new(0, 0, 0),
    	BackgroundTransparency = 1,
    	ZIndex = 300,
    })
    pcall(function() dim.Modal = true end)
    dim.Parent = sg
    local card = createInstance("Frame", {
    	Name = "NV_Setup",
    	AnchorPoint = Vector2.new(0.5, 0.5),
    	Size = UDim2.fromOffset(W, H),
    	Position = UDim2.new(0.5, 0, 0.5, P(28)),
    	Visible = false,
    	ZIndex = 310,
    	BackgroundTransparency = 1,
    	BorderSizePixel = 0,
    	ClipsDescendants = true,
    	Parent = sg,
    })

    function I.finish()
        if I.finished then return end
        I.finished = true
        I.alive = false
        _G._nv_introOpen = false
        I.gen = I.gen + 1
        for _, c in I.conns do pcall(function() c:Disconnect() end) end
        if not _G._nvDiscordHoldUi then
            _nvL.isOpen = true
            if _G._nv_setWrapVisible then _G._nv_setWrapVisible(true) end
        else
            _nvL.isOpen = false
        end
        if type(_G._nvBoot) == "table" then _G._nvBoot.tutorialOpen = false end
        task.delay(0.3, function()
            pcall(function() dim:Destroy() end)
            pcall(function() card:Destroy() end)
        end)
        finishBoot()
    end
    function I.close()
        if I.closing or I.finished then return end
        I.closing = true
        I.gen = I.gen + 1
        for _, c in I.conns do pcall(function() c:Disconnect() end) end
        pcall(function()
            if not isfolder("Yunk") then makefolder("Yunk") end
            writefile("Yunk/welcome.txt", "1")
        end)
        pcall(function() dim.Modal = false end)
        tween(card, TI(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position = UDim2.new(0.5, 0, 0.5, P(170)), GroupTransparency = 1})
        tween(dim, TI(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
        task.delay(0.42, I.finish)
    end

    local ok, err = pcall(function()
        local kit = _G._nv_kit
        local lp = players.LocalPlayer
        local ts = game:GetService("TextService")
        local SUBTLE = kit.SUBTLE or Color3.fromRGB(150, 150, 156)
        local WHITE, INK = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20)
        local mobile = _isMobile == true
        local keyName = tostring(_nvL.sidebarKeybind or "K")
        local prefix = tostring(_nvL.commandPrefix or ";")
        local CENTER, TOP = Enum.TextXAlignment.Center, Enum.TextYAlignment.Top
        local TINT = {
            blue = {Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
            purple = {Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
            teal = {Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
            orange = {Color3.fromRGB(62, 36, 16), Color3.fromRGB(255, 150, 50)},
        }
        _G._nv_glass(card, P(30))

        function I.corner(f, r)
            createInstance("UICorner", { Parent = f, CornerRadius = r and UDim.new(0, r) or UDim.new(1, 0) })
        end
        function I.rim(f, top)
            local r = createInstance("UIStroke", {
              Parent = f,
              ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
              Color = Color3.new(1, 1, 1),
              Thickness = 1,
            })
            pcall(function() r.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
            local g = createInstance("UIGradient", {
              Parent = r,
              Rotation = 90,
              Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, top or 0.86), NumberSequenceKeypoint.new(0.4, 0.96), NumberSequenceKeypoint.new(1, 0.97)}),
            })
            return r
        end
        function I.tile(parent, x, y, w, h, radius, c1, c2)
            local f = createInstance("Frame", {
              Parent = parent,
              Position = UDim2.fromOffset(x, y),
              Size = UDim2.fromOffset(w, h),
              BackgroundColor3 = Color3.new(1, 1, 1),
              BorderSizePixel = 0,
              ZIndex = 20,
            })
            I.corner(f, radius)
            local g = createInstance("UIGradient", {
              Parent = f,
              Rotation = 90,
              Color = ColorSequence.new(c1 or Color3.fromRGB(46, 46, 49), c2 or Color3.fromRGB(32, 32, 35)),
            })
            local edge = I.rim(f)
            if not c1 and _G._nv_tone then pcall(_G._nv_tone, g, edge) end
            return f
        end
        function I.label(parent, value, font, size, color, x, y, w, h, align)
            return kit.text(parent, value, font, size, color, x, y, w, h, align)
        end
        function I.head(pg, title, body)
            I.label(pg, title, Enum.Font.GothamBold, TS(24), C.TEXT, P(40), P(144), W - P(80), P(30), CENTER)
            local b = I.label(pg, body, Enum.Font.GothamMedium, TS(14), SUBTLE, P(60), P(182), W - P(120), P(60), CENTER)
            b.TextWrapped = true; b.TextYAlignment = TOP
            return b
        end
        function I.textW(s, size, font)
            local okW, v = pcall(function() return ts:GetTextSize(s, size, font, Vector2.new(2000, 200)).X end)
            return okW and v or #s * size * 0.6
        end

        I.build[1] = function(pg)
            local face = createInstance("ImageLabel", {
              Parent = pg,
              AnchorPoint = Vector2.new(0.5, 0),
              Position = UDim2.new(0.5, 0, 0, P(8)),
              Size = UDim2.fromOffset(P(72), P(72)),
              BackgroundColor3 = Color3.fromRGB(40, 40, 44),
              BorderSizePixel = 0,
              ZIndex = 20,
            })
            _G._nv_setThumb(face, lp.UserId, "AvatarHeadShot", 150)
            I.corner(face)
            local ring = createInstance("UIStroke", {
              Parent = face,
              Color = Color3.new(1, 1, 1),
              Transparency = 0.86,
              Thickness = 1,
            })
            I.name = lp.DisplayName
            I.hello = I.label(pg, "Hello, " .. I.name, Enum.Font.GothamBlack, TS(40), C.TEXT, P(24), P(86), W - P(48), P(48), CENTER)
            _G._nv_micro.gradientText(I.hello)
            I.label(pg, "Welcome to Yunk " .. tostring(_nv_version), Enum.Font.GothamBold, TS(16), C.TEXT, P(24), P(138), W - P(48), P(22), CENTER)
            local b = I.label(pg, "300+ commands, a music player, a player list and a script library, all one "
                .. (mobile and "tap" or "key") .. " away.", Enum.Font.GothamMedium, TS(14), SUBTLE, P(70), P(170), W - P(140), P(44), CENTER)
            b.TextWrapped = true; b.TextYAlignment = TOP
        end
        I.anim[1] = function(g)
            local words = {"Hello", "Hola", "Bonjour", "Hallo", "Ciao", "Hej", "Aloha"}
            local n = 1
            I.hello.Text = words[1] .. ", " .. I.name
            tween(I.hello, TI(0.2), {TextTransparency = 0})
            while I.gen == g do
                task.wait(2.4)
                if I.gen ~= g then break end
                tween(I.hello, TI(0.32, Enum.EasingStyle.Quad), {TextTransparency = 1})
                task.wait(0.34)
                if I.gen ~= g then break end
                n = n % #words + 1
                I.hello.Text = words[n] .. ", " .. I.name
                tween(I.hello, TI(0.45), {TextTransparency = 0})
            end
        end

        I.build[2] = function(pg)
            if mobile then
                local btn = createInstance("Frame", {
                  Parent = pg,
                  AnchorPoint = Vector2.new(0.5, 0.5),
                  Position = UDim2.new(0, W / 2, 0, P(62)),
                  Size = UDim2.fromOffset(P(80), P(80)),
                  BackgroundColor3 = Color3.new(1, 1, 1),
                  ZIndex = 20,
                })
                _G._nv_glass(btn, P(40), true)
                local ic = kit.icon(btn, "apps", P(30), 0, 0, C.TEXT)
                ic.AnchorPoint = Vector2.new(0.5, 0.5); ic.Position = UDim2.fromScale(0.5, 0.5); ic.ZIndex = 22
                I.key = {face = btn, prop = "Size", rest = UDim2.fromOffset(P(80), P(80)), down = UDim2.fromOffset(P(70), P(70))}
                I.head(pg, "Open and close", "Tap the Yunk button on your screen anytime to show or hide it.")
                return
            end
            local fsz = #keyName <= 2 and TS(30) or TS(17)
            local kw = math.max(P(84), math.ceil(I.textW(keyName, fsz, Enum.Font.GothamBold)) + P(48))
            local base = createInstance("Frame", {
              Parent = pg,
              Position = UDim2.fromOffset(math.floor((W - kw) / 2), P(14)),
              Size = UDim2.fromOffset(kw, P(88)),
              BackgroundColor3 = Color3.fromRGB(12, 12, 14),
              BorderSizePixel = 0,
              ZIndex = 20,
            })
            I.corner(base, P(20))
            local edge = createInstance("UIStroke", {
              Parent = base,
              Color = Color3.new(1, 1, 1),
              Transparency = 0.9,
              Thickness = 1,
            })
            local face = I.tile(base, P(4), P(3), kw - P(8), P(72), P(17), Color3.fromRGB(62, 62, 66), Color3.fromRGB(40, 40, 44))
            face.ZIndex = 21
            I.label(face, keyName, Enum.Font.GothamBold, fsz, C.TEXT, 0, 0, kw - P(8), P(72), CENTER).ZIndex = 22
            I.key = {face = face, prop = "Position", rest = UDim2.fromOffset(P(4), P(3)), down = UDim2.fromOffset(P(4), P(11))}
            I.label(pg, "Try it now", Enum.Font.GothamBold, TS(12), SUBTLE, 0, P(114), W, P(16), CENTER)
            I.head(pg, "Open and close", "Press " .. keyName .. " anytime to show or hide Yunk. You can change the key in Settings.")
        end
        function I.pressKey()
            local k = I.key
            if not k then return end
            tween(k.face, TI(0.08, Enum.EasingStyle.Quad), {[k.prop] = k.down})
            task.delay(0.14, function()
                tween(k.face, TI(0.36, Enum.EasingStyle.Back), {[k.prop] = k.rest})
            end)
        end
        I.anim[2] = function(g)
            while I.gen == g do
                task.wait(1.3)
                if I.gen ~= g then break end
                I.pressKey()
            end
        end

        I.build[3] = function(pg)
            local names = {"Home", "Commands", "Players", "Music", "Scripts", "Settings", "Plus"}
            local icons = {"home", "apps", "people", "note", "code", "settings", "sparkle"}
            local iw, pad = P(60), P(6)
            local dw = #names * iw + pad * 2
            local x0 = math.floor((W - dw) / 2)
            local dock = createInstance("Frame", {
              Parent = pg,
              Position = UDim2.fromOffset(x0, P(20)),
              Size = UDim2.fromOffset(dw, P(52)),
              BackgroundColor3 = Color3.new(1, 1, 1),
              ZIndex = 20,
            })
            _G._nv_glass(dock, P(26))
            local cap = createInstance("Frame", {
              Parent = dock,
              BackgroundColor3 = WHITE,
              BorderSizePixel = 0,
              ZIndex = 21,
              Size = UDim2.fromOffset(iw, P(40)),
              Position = UDim2.fromOffset(pad, pad),
            })
            I.corner(cap)
            I.dock = {cap = cap, iw = iw, pad = pad, icons = {}, labels = {}}
            for i, name in names do
                local ic = kit.icon(dock, icons[i], P(20), pad + (i - 1) * iw + math.floor((iw - P(20)) / 2), pad + P(10), SUBTLE)
                ic.ZIndex = 22
                local lb = I.label(pg, name, Enum.Font.GothamMedium, TS(11), SUBTLE, x0 + pad + (i - 1) * iw - P(4), P(82), iw + P(8), P(14), CENTER)
                lb.TextTruncate = Enum.TextTruncate.None
                I.dock.icons[i], I.dock.labels[i] = ic, lb
            end
            I.head(pg, "The dock", "Every page lives in the dock at the bottom of your screen. "
                .. (mobile and "Tap" or "Click") .. " an icon to jump straight to it.")
        end
        function I.dockSelect(i)
            local d = I.dock
            tween(d.cap, TI(0.45), {Position = UDim2.fromOffset(d.pad + (i - 1) * d.iw, d.pad)})
            for n = 1, #d.icons do
                tween(d.icons[n], TI(0.3), {ImageColor3 = n == i and INK or SUBTLE})
                tween(d.labels[n], TI(0.3), {TextColor3 = n == i and C.TEXT or SUBTLE})
            end
        end
        I.anim[3] = function(g)
            local i = 1
            while I.gen == g do
                I.dockSelect(i)
                task.wait(1.15)
                i = i % #I.dock.icons + 1
            end
        end

        I.build[4] = function(pg)
            local bw, bh = P(380), P(52)
            local bar = I.tile(pg, math.floor((W - bw) / 2), P(26), bw, bh, math.floor(bh / 2))
            kit.icon(bar, "flash", P(18), P(18), math.floor((bh - P(18)) / 2), SUBTLE).ZIndex = 22
            local tx = P(46)
            local typed = I.label(bar, "", Enum.Font.GothamBold, TS(16), C.TEXT, tx, 0, bw - tx - P(84), bh)
            typed.ZIndex = 22
            local ph = I.label(bar, "Run a command", Enum.Font.GothamMedium, TS(15), SUBTLE, tx, 0, bw - tx - P(84), bh)
            ph.ZIndex = 22
            local caret = createInstance("Frame", {
              Parent = bar,
              BackgroundColor3 = WHITE,
              BorderSizePixel = 0,
              ZIndex = 23,
              Size = UDim2.fromOffset(P(2), P(20)),
              Position = UDim2.fromOffset(tx, math.floor((bh - P(20)) / 2)),
            })
            local run = createInstance("Frame", {
              Parent = bar,
              AnchorPoint = Vector2.new(1, 0.5),
              Position = UDim2.new(1, -P(8), 0.5, 0),
              Size = UDim2.fromOffset(P(64), P(36)),
              BackgroundColor3 = WHITE,
              BorderSizePixel = 0,
              ZIndex = 22,
            })
            I.corner(run)
            local rl = I.label(run, "Run", Enum.Font.GothamBold, TS(13), INK, 0, 0, 0, 0, CENTER)
            rl.Size = UDim2.fromScale(1, 1); rl.ZIndex = 23
            local resIcon = kit.icon(pg, "check", P(14), 0, P(95), TINT.teal[2])
            resIcon.ImageTransparency = 1
            local resText = I.label(pg, "", Enum.Font.GothamMedium, TS(13), SUBTLE, 0, P(92), W, P(20), CENTER)
            resText.TextTransparency = 1
            I.cmd = {typed = typed, ph = ph, caret = caret, run = run, resIcon = resIcon, resText = resText, tx = tx, bh = bh}
            I.head(pg, "Commands", "In chat, put " .. prefix .. " in front of a command, like " .. prefix
                .. "fly. The Commands tab lists all of them and has a run bar like this one.")
        end
        function I.cmdCaret()
            local c = I.cmd
            local w = c.typed.Text ~= "" and I.textW(c.typed.Text, TS(16), Enum.Font.GothamBold) or 0
            c.caret.Position = UDim2.fromOffset(c.tx + math.ceil(w) + P(2), math.floor((c.bh - P(20)) / 2))
        end
        function I.cmdResult(text)
            local c = I.cmd
            c.resText.Text = text
            local w = I.textW(text, TS(13), Enum.Font.GothamMedium)
            c.resIcon.Position = UDim2.fromOffset(math.floor((W - w) / 2) - P(20), P(95))
            tween(c.resText, TI(0.3), {TextTransparency = 0})
            tween(c.resIcon, TI(0.3), {ImageTransparency = 0})
        end
        I.anim[4] = function(g)
            local c = I.cmd
            task.spawn(function()
                while I.gen == g do
                    c.caret.BackgroundTransparency = 0
                    task.wait(0.5)
                    if I.gen ~= g then break end
                    if not c.typing then c.caret.BackgroundTransparency = 1 end
                    task.wait(0.5)
                end
            end)
            local steps = {{"fly", "Fly is on"}, {"speed 50", "Walk speed set to 50"}}
            while I.gen == g do
                for _, step in steps do
                    if I.gen ~= g then return end
                    c.typed.Text = ""; c.ph.Visible = true; I.cmdCaret()
                    task.wait(0.6)
                    c.typing = true; c.ph.Visible = false
                    for n = 1, #step[1] do
                        if I.gen ~= g then c.typing = false; return end
                        c.typed.Text = step[1]:sub(1, n); I.cmdCaret()
                        task.wait(0.11)
                    end
                    c.typing = false
                    task.wait(0.45)
                    if I.gen ~= g then return end
                    tween(c.run, TI(0.08, Enum.EasingStyle.Quad), {Size = UDim2.fromOffset(P(58), P(32))})
                    task.wait(0.1)
                    tween(c.run, TI(0.32, Enum.EasingStyle.Back), {Size = UDim2.fromOffset(P(64), P(36))})
                    I.cmdResult(step[2])
                    task.wait(1.6)
                    tween(c.resText, TI(0.25, Enum.EasingStyle.Quad), {TextTransparency = 1})
                    tween(c.resIcon, TI(0.25, Enum.EasingStyle.Quad), {ImageTransparency = 1})
                    task.wait(0.3)
                end
            end
        end

        function I.screen(pg, color)
            local f = createInstance("Frame", {
              Parent = pg,
              Position = UDim2.fromOffset(math.floor((W - P(320)) / 2), P(6)),
              Size = UDim2.fromOffset(P(320), P(122)),
              BackgroundColor3 = color or Color3.new(1, 1, 1),
              BackgroundTransparency = color and 0 or 0.965,
              BorderSizePixel = 0,
              ZIndex = 20,
            })
            I.corner(f, P(16))
            local s = createInstance("UIStroke", {
              Parent = f,
              Color = Color3.new(1, 1, 1),
              Transparency = 0.9,
              Thickness = 1,
            })
            return f
        end
        function I.skeleton(parent, rows)
            for _, r in rows do
                local l = createInstance("Frame", {
                  Parent = parent,
                  BackgroundColor3 = Color3.new(1, 1, 1),
                  BackgroundTransparency = r[5] or 0.86,
                  BorderSizePixel = 0,
                  ZIndex = 24,
                  Position = UDim2.fromOffset(P(r[1]), P(r[2])),
                  Size = UDim2.fromOffset(P(r[3]), P(r[4])),
                })
                I.corner(l)
            end
        end

        I.build[5] = function(pg)
            local scr = I.screen(pg)
            local rp = createInstance("CanvasGroup", {
              Parent = scr,
              Position = UDim2.fromOffset(P(10), P(10)),
              Size = UDim2.fromOffset(P(96), P(22)),
              BackgroundColor3 = Color3.fromRGB(46, 46, 49),
              BorderSizePixel = 0,
              GroupTransparency = 1,
              ZIndex = 22,
            })
            I.corner(rp)
            kit.icon(rp, "reset", P(11), P(9), P(5), C.TEXT).ZIndex = 23
            I.label(rp, "Reset layout", Enum.Font.GothamBold, TS(10), C.TEXT, P(25), 0, P(68), P(22)).ZIndex = 23
            local lc = createInstance("Frame", {
              Parent = scr,
              BackgroundColor3 = Color3.new(1, 1, 1),
              ZIndex = 22,
              Position = UDim2.fromOffset(P(10), P(122) - P(10) - P(60)),
              Size = UDim2.fromOffset(P(88), P(60)),
            })
            _G._nv_glass(lc, P(12), true)
            I.skeleton(lc, {{10, 12, 34, 5, 0.8}, {10, 24, 56, 4}, {10, 33, 44, 4}})
            local handle = createInstance("Frame", {
              Parent = lc,
              AnchorPoint = Vector2.new(1, 0.5),
              Position = UDim2.new(1, -P(4), 0.5, 0),
              Size = UDim2.fromOffset(P(3), P(22)),
              BackgroundColor3 = Color3.new(1, 1, 1),
              BackgroundTransparency = 1,
              BorderSizePixel = 0,
              ZIndex = 25,
            })
            I.corner(handle)
            local rc = createInstance("Frame", {
              Parent = scr,
              BackgroundColor3 = Color3.new(1, 1, 1),
              ZIndex = 22,
              Position = UDim2.fromOffset(P(320) - P(10) - P(100), P(122) - P(10) - P(78)),
              Size = UDim2.fromOffset(P(100), P(78)),
            })
            _G._nv_glass(rc, P(12), true)
            I.skeleton(rc, {{10, 12, 40, 5, 0.8}, {10, 26, 70, 4}, {10, 35, 56, 4}, {10, 52, 80, 14, 0.93}})
            I.lay = {lc = lc, rp = rp, handle = handle,
                pos0 = lc.Position, size0 = lc.Size,
                pos1 = lc.Position + UDim2.fromOffset(P(60), -P(14)), size1 = UDim2.fromOffset(P(88) + P(34), P(60))}
            I.head(pg, "Make it yours", "Drag cards to move them and pull their edges to resize. Reset layout puts them back. Themes and keybinds live in Settings.")
        end
        I.anim[5] = function(g)
            local L = I.lay
            L.lc.Position, L.lc.Size, L.rp.GroupTransparency, L.handle.BackgroundTransparency = L.pos0, L.size0, 1, 1
            while I.gen == g do
                task.wait(0.8)
                if I.gen ~= g then break end
                tween(L.lc, TI(0.7), {Position = L.pos1})
                tween(L.rp, TI(0.4, nil, nil, 0.3), {GroupTransparency = 0})
                task.wait(1)
                if I.gen ~= g then break end
                tween(L.handle, TI(0.2), {BackgroundTransparency = 0.3})
                tween(L.lc, TI(0.6), {Size = L.size1})
                task.wait(1)
                if I.gen ~= g then break end
                tween(L.handle, TI(0.2), {BackgroundTransparency = 1})
                tween(L.rp, TI(0.1, Enum.EasingStyle.Quad), {BackgroundColor3 = Color3.fromRGB(78, 78, 82)})
                task.wait(0.15)
                tween(L.rp, TI(0.3), {BackgroundColor3 = Color3.fromRGB(46, 46, 49)})
                tween(L.lc, TI(0.6), {Position = L.pos0, Size = L.size0})
                tween(L.rp, TI(0.3, Enum.EasingStyle.Quad, nil, 0.3), {GroupTransparency = 1})
                task.wait(1.2)
            end
        end

        I.build[6] = function(pg)
            local scr = I.screen(pg, Color3.fromRGB(14, 14, 16))
            local wash = createInstance("Frame", {
              Parent = scr,
              Size = UDim2.fromScale(1, 1),
              BackgroundColor3 = TINT.purple[2],
              BorderSizePixel = 0,
              ZIndex = 21,
            })
            I.corner(wash, P(16))
            local wg = createInstance("UIGradient", {
              Parent = wash,
              Rotation = 90,
              Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(1, 0.96)}),
            })
            local isl = createInstance("Frame", {
              Parent = scr,
              AnchorPoint = Vector2.new(0.5, 0),
              Position = UDim2.new(0.5, 0, 0, P(10)),
              Size = UDim2.fromOffset(P(178), P(32)),
              BackgroundColor3 = Color3.fromRGB(4, 4, 5),
              BorderSizePixel = 0,
              ZIndex = 23,
            })
            I.corner(isl)
            local cov = createInstance("Frame", {
              Parent = isl,
              Position = UDim2.fromOffset(P(5), P(5)),
              Size = UDim2.fromOffset(P(22), P(22)),
              BackgroundColor3 = TINT.purple[2],
              BorderSizePixel = 0,
              ZIndex = 24,
            })
            I.corner(cov, P(7))
            kit.icon(cov, "note", P(12), P(5), P(5), Color3.new(1, 1, 1)).ZIndex = 25
            I.label(isl, "Now playing", Enum.Font.GothamBold, TS(11), C.TEXT, P(35), 0, P(100), P(32)).ZIndex = 24
            local bars = {}
            for n = 1, 3 do
                local b = createInstance("Frame", {
                  Parent = isl,
                  AnchorPoint = Vector2.new(0.5, 0.5),
                  Position = UDim2.new(0, P(178) - P(16) - (3 - n) * P(6), 0.5, 0),
                  Size = UDim2.fromOffset(P(3), P(8)),
                  BackgroundColor3 = TINT.purple[2],
                  BorderSizePixel = 0,
                  ZIndex = 24,
                })
                I.corner(b)
                bars[n] = b
            end
            local mc = createInstance("Frame", {
              Parent = scr,
              BackgroundColor3 = Color3.new(1, 1, 1),
              ZIndex = 22,
              Position = UDim2.fromOffset(P(12), P(122) - P(12) - P(48)),
              Size = UDim2.fromOffset(P(132), P(48)),
            })
            _G._nv_glass(mc, P(12), true)
            local mcov = createInstance("Frame", {
              Parent = mc,
              Position = UDim2.fromOffset(P(10), P(10)),
              Size = UDim2.fromOffset(P(28), P(28)),
              BackgroundColor3 = TINT.purple[2],
              BorderSizePixel = 0,
              ZIndex = 24,
            })
            I.corner(mcov, P(8))
            I.skeleton(mc, {{46, 15, 60, 5, 0.8}, {46, 27, 44, 4}})
            I.mus = {wash = wash, cov = cov, bars = bars, mcov = mcov}
            I.head(pg, "Music", "Play songs from the Music tab. The cover tints the interface, and a Dynamic Island at the top shows what is playing.")
        end
        function I.musPaint(name)
            local m, col = I.mus, TINT[name][2]
            tween(m.wash, TI(0.8), {BackgroundColor3 = col})
            tween(m.cov, TI(0.8), {BackgroundColor3 = col})
            tween(m.mcov, TI(0.8), {BackgroundColor3 = col})
            for _, b in m.bars do tween(b, TI(0.8), {BackgroundColor3 = col}) end
        end
        I.anim[6] = function(g)
            local order = {"purple", "teal", "orange", "blue"}
            local k, beat = 1, 0
            I.musPaint(order[1])
            while I.gen == g do
                for _, b in I.mus.bars do
                    tween(b, TI(0.18, Enum.EasingStyle.Quad), {Size = UDim2.fromOffset(P(3), P(math.random(4, 16)))})
                end
                task.wait(0.2)
                beat = beat + 1
                if beat % 11 == 0 then
                    k = k % #order + 1
                    I.musPaint(order[k])
                end
            end
        end

        I.build[7] = function(pg)
            local colW = P(220)
            I.label(pg, "Pick your look", Enum.Font.GothamBold, TS(24), C.TEXT, P(48), P(16), W - P(96), P(30))
            local b = I.label(pg, "Choose a color for Yunk. A song still tints it while it plays. Change it anytime in Settings.",
                Enum.Font.GothamMedium, TS(13), SUBTLE, P(48), P(52), W - P(96), P(40))
            b.TextWrapped = true; b.TextYAlignment = TOP
            local sync
            if type(_G._nv_themeSwatches) == "function" then
                local _, refresh = _G._nv_themeSwatches(pg, {x = P(48), y = P(106), size = P(34), gap = P(7), z = 20, labelSize = TS(12),
                    maxWidth = colW, onPick = function() if sync then pcall(sync) end end})
                I.themeRefresh = refresh
            end
            if type(_G._nv_themePicker) == "function" then
                local _, s2 = _G._nv_themePicker(pg, {x = W - P(48) - colW, y = P(106), w = colW, line = P(32), rowH = P(34), labelW = P(70), textSize = TS(12), z = 20,
                    onChange = function() if I.themeRefresh then pcall(I.themeRefresh) end end})
                sync = s2
                I.themeSync = s2
            end
        end
        I.anim[7] = function()
            if I.themeRefresh then pcall(I.themeRefresh) end
            if I.themeSync then pcall(I.themeSync) end
        end

        I.build[8] = function(pg)
            I.label(pg, "Set it up", Enum.Font.GothamBold, TS(24), C.TEXT, P(48), P(16), W - P(96), P(30))
            local b = I.label(pg, "Choose how solid Yunk looks and what shows up. You can change all of this later in Settings.",
                Enum.Font.GothamMedium, TS(13), SUBTLE, P(48), P(52), W - P(96), P(40))
            b.TextWrapped = true; b.TextYAlignment = TOP
            local K = _G._nv_popKit
            if not (K and _G._nv_glassSlider) then return end
            local cw = W - P(96)
            local top = K.group(pg, P(48), P(98), cw, 52)
            local row = createInstance("Frame", { Parent = top, Name = "Transparency", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(cw, 52), ZIndex = 19 })
            I.label(row, "Opacity", Enum.Font.GothamBold, 13, C.TEXT, 14, 9, cw - 120, 16).ZIndex = 21
            local val = I.label(row, "", Enum.Font.GothamBold, 12, C.TEXT, cw - 104, 9, 90, 16)
            val.TextXAlignment = Enum.TextXAlignment.Right; val.ZIndex = 21
            local start = math.floor(((_G._nv_getUiOpacity and _G._nv_getUiOpacity("main")) or 0.92) * 100 + 0.5)
            val.Text = start .. "%"
            I.glass = _G._nv_glassSlider({
                parent = row, position = UDim2.fromOffset(14, 37), width = UDim.new(0, cw - 28), z = 20,
                min = 35, max = 100, value = start,
                onChange = function(v)
                    val.Text = v .. "%"
                    if _G._nv_setUiOpacity then
                        _G._nv_setUiOpacity("main", v / 100, true)
                        _G._nv_setUiOpacity("pop", v / 100, true)
                    end
                end,
                onRelease = function(v)
                    if _G._nv_setUiOpacity then
                        _G._nv_setUiOpacity("main", v / 100, true)
                        _G._nv_setUiOpacity("pop", v / 100)
                    end
                end,
            })
            I.glassVal = val
            local gw = math.floor((cw - P(10)) / 2)
            local y2 = P(98) + 52 + P(10)
            local left = K.group(pg, P(48), y2, gw, 88)
            K.toggleRow(left, 0, gw, "Island lyrics", nil, _G._nv_islandLyrics == true, function(v)
                _G._nv_islandLyrics = v and true or false
                saveSettings()
            end, true)
            K.toggleRow(left, 44, gw, "Auto-align cards", nil, _G._nv_snapCards ~= false, function(v)
                _G._nv_snapCards = v and true or false
                saveSettings()
            end)
            local right = K.group(pg, P(48) + gw + P(10), y2, gw, 88)
            K.toggleRow(right, 0, gw, "Open panel on run", nil, _G._nv_autoOpenPanels ~= false, function(v)
                _G._nv_autoOpenPanels = v and true or false
                saveSettings()
            end, true)
            K.toggleRow(right, 44, gw, "Notifications", nil, _nvL.notifEnabled, function(v)
                _nvL.notifEnabled = v and true or false
                saveSettings()
            end)
        end
        I.anim[8] = function()
            if I.glass and _G._nv_getUiOpacity then
                local v = math.floor(_G._nv_getUiOpacity("main") * 100 + 0.5)
                I.glass.set(v)
                if I.glassVal then I.glassVal.Text = v .. "%" end
            end
        end

        I.build[9] = function(pg)
            local tile = createInstance("Frame", {
              Parent = pg,
              AnchorPoint = Vector2.new(0.5, 0.5),
              Position = UDim2.new(0, W / 2, 0, P(64)),
              Size = UDim2.fromOffset(P(88), P(88)),
              BackgroundColor3 = TINT.teal[1],
              BorderSizePixel = 0,
              ZIndex = 20,
            })
            I.corner(tile)
            local edge = createInstance("UIStroke", {
              Parent = tile,
              Color = Color3.new(1, 1, 1),
              Transparency = 0.88,
              Thickness = 1,
            })
            local ic = createInstance("ImageLabel", {
              Parent = tile,
              BackgroundTransparency = 1,
              AnchorPoint = Vector2.new(0.5, 0.5),
              Position = UDim2.fromScale(0.5, 0.5),
              Size = UDim2.fromOffset(P(42), P(42)),
              ImageColor3 = TINT.teal[2],
              ScaleType = Enum.ScaleType.Fit,
              ZIndex = 21,
            })
            _G._nv_lazyFluent(ic, "check")
            I.done = {tile = tile, ic = ic}
            I.head(pg, "You're all set", mobile and "Tap the Yunk button whenever you need it. Have fun out there."
                or ("Press " .. keyName .. " whenever you need Yunk. Have fun out there."))
        end
        I.anim[9] = function()
            local d = I.done
            local tc = _G._nv_themeColor
            if typeof(tc) == "Color3" then
                local th, tsat, tv = tc:ToHSV()
                d.tile.BackgroundColor3 = Color3.fromHSV(th, math.min(tsat, 0.75), 0.24)
                d.ic.ImageColor3 = Color3.fromHSV(th, tsat, math.max(tv, 0.85))
            else
                d.tile.BackgroundColor3 = TINT.teal[1]
                d.ic.ImageColor3 = TINT.teal[2]
            end
            d.tile.Size = UDim2.fromOffset(P(52), P(52)); d.ic.Size = UDim2.fromOffset(P(22), P(22))
            tween(d.tile, TI(0.6, Enum.EasingStyle.Back), {Size = UDim2.fromOffset(P(88), P(88))})
            tween(d.ic, TI(0.6, Enum.EasingStyle.Back, nil, 0.05), {Size = UDim2.fromOffset(P(42), P(42))})
        end

        local stage = createInstance("Frame", {
          Parent = card,
          Name = "Stage",
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          ClipsDescendants = true,
          Position = UDim2.fromOffset(0, P(44)),
          Size = UDim2.fromOffset(W, SH),
          ZIndex = 10,
        })
        for n = 1, #I.build do
            local pg = createInstance("Frame", {
              Parent = stage,
              Name = "Page" .. n,
              BackgroundTransparency = 1,
              BorderSizePixel = 0,
              Size = UDim2.fromOffset(W, SH),
              Visible = false,
              ZIndex = 10,
            })
            pg:SetAttribute("NvFade", true)
            I.build[n](pg)
            I.pages[n] = pg
        end

        local skip = createInstance("TextButton", {
          Parent = card,
          Name = "Skip",
          Text = "Skip",
          Font = Enum.Font.GothamBold,
          TextSize = TS(13),
          TextColor3 = SUBTLE,
          TextXAlignment = Enum.TextXAlignment.Right,
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          AutoButtonColor = false,
          Position = UDim2.fromOffset(W - P(24) - P(64), P(16)),
          Size = UDim2.fromOffset(P(64), P(24)),
          ZIndex = 30,
        })
        skip.MouseEnter:Connect(function() tween(skip, TI(0.15), {TextColor3 = C.TEXT}) end)
        skip.MouseLeave:Connect(function() tween(skip, TI(0.2), {TextColor3 = SUBTLE}) end)
        skip.Activated:Connect(function() I.close() end)
        I.skip = skip

        local dots = createInstance("Frame", {
          Parent = card,
          Name = "Dots",
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          ZIndex = 30,
          Position = UDim2.fromOffset(0, BY - P(26)),
          Size = UDim2.fromOffset(W, P(6)),
        })
        local dl = createInstance("UIListLayout", {
          Parent = dots,
          FillDirection = Enum.FillDirection.Horizontal,
          HorizontalAlignment = Enum.HorizontalAlignment.Center,
          VerticalAlignment = Enum.VerticalAlignment.Center,
          SortOrder = Enum.SortOrder.LayoutOrder,
          Padding = UDim.new(0, P(6)),
        })
        I.dots = {}
        for n = 1, #I.pages do
            local d = createInstance("Frame", {
              Parent = dots,
              LayoutOrder = n,
              Size = UDim2.fromOffset(P(6), P(6)),
              BorderSizePixel = 0,
              ZIndex = 31,
              BackgroundColor3 = Color3.new(1, 1, 1),
              BackgroundTransparency = 0.78,
            })
            I.corner(d)
            I.dots[n] = d
        end

        local backWrap = createInstance("CanvasGroup", {
          Parent = card,
          Name = "Back",
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          ZIndex = 30,
          Position = UDim2.fromOffset(P(24), BY),
          Size = UDim2.fromOffset(P(120), P(46)),
          GroupTransparency = 1,
          Visible = false,
        })
        local backBtn = kit.softButton(backWrap, 0, 0, P(120), P(46), function() I.back() end, nil, P(23))
        local bl = I.label(backBtn, "Back", Enum.Font.GothamBold, TS(15), C.TEXT, 0, 0, 0, 0, CENTER)
        bl.Size = UDim2.fromScale(1, 1); bl.ZIndex = 22
        local nextBtn = kit.softButton(card, P(24), BY, W - P(48), P(46), function() I.next() end, WHITE, P(23))
        nextBtn.Name = "Continue"; nextBtn.ZIndex = 30
        local nl = I.label(nextBtn, "Continue", Enum.Font.GothamBold, TS(15), INK, 0, 0, 0, 0, CENTER)
        nl.Size = UDim2.fromScale(1, 1); nl.ZIndex = 22
        I.backWrap, I.nextBtn, I.nextLabel = backWrap, nextBtn, nl

        function I.paint()
            local p = I.page
            local last = p == #I.pages
            for n, d in I.dots do
                local on = n == p
                tween(d, TI(0.4), {Size = UDim2.fromOffset(on and P(22) or P(6), P(6)), BackgroundColor3 = on and WHITE or Color3.new(1, 1, 1),
                    BackgroundTransparency = on and 0 or 0.78})
            end
            I.nextLabel.Text = last and "Get started" or "Continue"
            local wide = p == 1
            local nx = wide and P(24) or P(24) + P(120) + P(12)
            tween(I.nextBtn, TI(0.45), {Position = UDim2.fromOffset(nx, BY), Size = UDim2.fromOffset(W - nx - P(24), P(46))})
            if wide then
                tween(I.backWrap, TI(0.22, Enum.EasingStyle.Quad), {GroupTransparency = 1})
                task.delay(0.24, function() if I.page == 1 then I.backWrap.Visible = false end end)
            else
                I.backWrap.Visible = true
                tween(I.backWrap, TI(0.35, nil, nil, 0.08), {GroupTransparency = 0})
            end
            I.skip.Visible = not last
        end
        function I.show(n)
            if n < 1 or n > #I.pages or I.closing then return end
            local prev = I.page
            if n == prev then return end
            local dir = n > prev and 1 or -1
            local old, new = I.pages[prev], I.pages[n]
            I.gen = I.gen + 1
            I.page = n
            if old then
                tween(old, TI(0.38), {Position = UDim2.fromOffset(-dir * P(70), 0), GroupTransparency = 1})
                task.delay(0.4, function() if I.page ~= prev then old.Visible = false end end)
                if _G._nv_frameFade then _G._nv_frameFade(new, 1) end
                old.ZIndex = 11
            end
            new.ZIndex = 12
            new.Position = UDim2.fromOffset(dir * P(70), 0)
            new.Visible = true
            if old then
                tween(new, TI(0.5, nil, nil, 0.06), {Position = UDim2.fromOffset(0, 0), GroupTransparency = 0})
            else
                tween(new, TI(0.5, nil, nil, 0.12), {Position = UDim2.fromOffset(0, 0)})
            end
            I.paint()
            if I.anim[n] then task.spawn(I.anim[n], I.gen) end
        end
        function I.next()
            if I.closing then return end
            if I.page >= #I.pages then I.close() else I.show(I.page + 1) end
        end
        function I.back()
            if I.closing or I.page <= 1 then return end
            I.show(I.page - 1)
        end

        local okKey, bindCode = pcall(function() return Enum.KeyCode[keyName] end)
        if not okKey then bindCode = nil end
        table.insert(I.conns, userInputService.InputBegan:Connect(function(input)
            if not I.alive or I.closing then return end
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if userInputService:GetFocusedTextBox() then return end
            local k = input.KeyCode
            if k == Enum.KeyCode.Return or k == Enum.KeyCode.KeypadEnter or k == Enum.KeyCode.Right then
                I.next()
            elseif k == Enum.KeyCode.Left then
                I.back()
            elseif k == Enum.KeyCode.Escape then
                I.close()
            elseif bindCode and k == bindCode then
                task.defer(function()
                    if I.finished then return end
                    _nvL.isOpen = false
                    if _G._nv_setWrapVisible then _G._nv_setWrapVisible(false, true) end
                end)
                if I.page == 2 then
                    I.pressKey()
                    task.delay(0.45, function() if I.page == 2 then I.next() end end)
                end
            end
        end))

        card:SetAttribute("NvFade", true)
        if _G._nv_frameFade then _G._nv_frameFade(card, 1) end
        card.Visible = true
        tween(dim, TI(0.6), {BackgroundTransparency = 0.45})
        tween(card, TI(0.6), {Position = UDim2.new(0.5, 0, 0.5, 0), GroupTransparency = 0})
        I.show(1)
    end)
    if not ok then
        warn("Yunk setup intro failed: " .. tostring(err))
        I.finish()
    end
end
