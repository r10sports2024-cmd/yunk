return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
local _nvLoadOk, _nvLoadResult = pcall(function()
    if _G._nv_ls_boot then return end
    _G._nv_ls_boot = true

    local players = game:GetService("Players")
    local runService = game:GetService("RunService")
    local coreGui = game:GetService("CoreGui")
    local lp = players.LocalPlayer

    local function sweep(parent)
        if typeof(parent) ~= "Instance" then return end
        local kids
        pcall(function() kids = parent:GetChildren() end)
        if type(kids) ~= "table" then return end
        for _, v in kids do
            pcall(function()
                if v.Name == "NV_LoadScreen" or v.Name == "PulseEdgeLoadingScreen" or v:GetAttribute("_nvLS") == true then
                    v:Destroy()
                end
            end)
        end
    end
    pcall(function()
        if typeof(_G._nv_ls) == "Instance" then _G._nv_ls:Destroy() end
    end)
    pcall(function()
        local pg = lp and lp:FindFirstChild("PlayerGui")
        if pg then sweep(pg) end
    end)
    pcall(function() sweep(coreGui) end)
    pcall(function()
        local h = nil
        if typeof(gethui) == "function" then h = gethui() end
        if typeof(h) ~= "Instance" and typeof(hui) == "function" then h = hui() end
        if typeof(h) ~= "Instance" and typeof(hui) == "Instance" then h = hui end
        if typeof(h) == "Instance" then sweep(h) end
    end)

    local refs = {}
    local gui = _nvL.ui.mount({
        "ScreenGui",
        ref = "gui",
        Name = "NV_LoadScreen",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 100000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        children = {
            { "Frame", ref = "root", Name = "Root", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, children = {
                { "Frame", ref = "scrim", Name = "Wash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 8, 9), BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, ZIndex = 1 },
                { "CanvasGroup", ref = "card", Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 10), Size = UDim2.fromOffset(208, 188), BackgroundTransparency = 1, BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 2, children = {
                    { "UICorner", CornerRadius = UDim.new(0, 28) },
                    { "Frame", ref = "surface", Name = "Surface", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ZIndex = 2, children = {
                        { "UICorner", CornerRadius = UDim.new(0, 28) },
                        { "UIGradient", ref = "body", Name = "Body", Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28)) },
                        { "UIStroke", ref = "rim", Name = "Rim", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Thickness = 1, children = {
                            { "UIGradient", ref = "rimLight", Rotation = 90, Transparency = NumberSequence.new({
                                NumberSequenceKeypoint.new(0, 0.84),
                                NumberSequenceKeypoint.new(0.5, 0.92),
                                NumberSequenceKeypoint.new(1, 0.78),
                            }) },
                        } },
                    } },
                    { "CanvasGroup", ref = "shine", Name = "SurfaceShine", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3, Active = false, GroupColor3 = Color3.new(1, 1, 1), GroupTransparency = 0, children = {
                        { "UICorner", CornerRadius = UDim.new(0, 28) },
                        { "Frame", ref = "shineFill", Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = 1, children = {
                            { "UIGradient", ref = "shineGrad", Rotation = 90, Transparency = NumberSequence.new({
                                NumberSequenceKeypoint.new(0, 0.14),
                                NumberSequenceKeypoint.new(0.30, 0.62),
                                NumberSequenceKeypoint.new(0.62, 0.94),
                                NumberSequenceKeypoint.new(1, 1),
                            }) },
                        } },
                    } },
                    { "TextLabel", ref = "title", Name = "Title", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 20), Size = UDim2.fromOffset(176, 18), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(244, 244, 244), Text = "Yunk", TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 4 },
                    { "Frame", ref = "host", Name = "Mark", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(104, 92), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5, children = {
                        { "Frame", ref = "ring", Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, BorderSizePixel = 0, Rotation = 0, ZIndex = 5, children = {
                            { "UICorner", CornerRadius = UDim.new(1, 0) },
                            { "UIStroke", ref = "stroke", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.fromRGB(242, 242, 244), Thickness = 2, Transparency = 0, children = {
                                { "UIGradient", ref = "sweep", Rotation = 90, Transparency = NumberSequence.new({
                                    NumberSequenceKeypoint.new(0, 0),
                                    NumberSequenceKeypoint.new(0.14, 0.28),
                                    NumberSequenceKeypoint.new(0.32, 0.86),
                                    NumberSequenceKeypoint.new(1, 0.86),
                                }) },
                            } },
                        } },
                    } },
                    { "TextLabel", ref = "caption", Name = "Status", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 146), Size = UDim2.fromOffset(176, 18), Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Color3.fromRGB(160, 160, 160), Text = "Loading resources..", TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 6 },
                } },
            } },
        },
    }, nil, { refs = refs })
    local scrim = refs.scrim
    local card = refs.card
    local sweep = refs.sweep
    local ring = refs.ring
    local caption = refs.caption
    pcall(function() refs.rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
    pcall(function() refs.stroke.BorderStrokePosition = Enum.BorderStrokePosition.Center end)
    pcall(function() refs.shine.Interactable = false end)
    local shadow
    pcall(function()
        shadow = createInstance("UIShadow", {
            Name = "DarkGlow",
            Color = Color3.new(0, 0, 0),
            BlurRadius = UDim.new(0, 26),
            Offset = UDim2.fromOffset(0, 10),
            Transparency = 1,
            ZIndex = -1,
            Parent = card,
        })
    end)

    do
        local hosted = false
        pcall(function()
            local h = nil
            if typeof(gethui) == "function" then h = gethui() end
            if typeof(h) ~= "Instance" and typeof(hui) == "function" then h = hui() end
            if typeof(h) ~= "Instance" and typeof(hui) == "Instance" then h = hui end
            if typeof(h) == "Instance" then
                if typeof(cloneref) == "function" then
                    local c = cloneref(h)
                    if typeof(c) == "Instance" then h = c end
                end
                gui.Parent = h
                hosted = true
            end
        end)
        if not hosted then
            pcall(function()
                local cg = coreGui
                if typeof(cloneref) == "function" then
                    local c = cloneref(cg)
                    if typeof(c) == "Instance" then cg = c end
                end
                gui.Parent = cg
            end)
        end
        if not gui.Parent and lp then
            pcall(function() gui.Parent = lp:FindFirstChild("PlayerGui") or lp:WaitForChild("PlayerGui") end)
        end
        if not gui.Parent then
            pcall(function()
                lp = lp or players.LocalPlayerAdded:Wait()
                if lp then gui.Parent = lp:WaitForChild("PlayerGui") end
            end)
        end
        pcall(function()
            if syn and type(syn.protect_gui) == "function" then
                syn.protect_gui(gui)
            elseif type(protect_gui) == "function" then
                protect_gui(gui)
            elseif type(protectgui) == "function" then
                protectgui(gui)
            end
        end)
        pcall(function() gui:SetAttribute("_nvLS", true) end)
    end
    if not gui.Parent then
        pcall(function() gui:Destroy() end)
        _G._nv_ls_boot = nil
        return
    end
    local spin = 90
    local born = os.clock()
    local fadeAt
    local dying = false

    local function quintOut(t)
        t = math.clamp(t, 0, 1)
        local u = 1 - t
        return 1 - u * u * u * u * u
    end

    local function paint(dt)
        spin = (spin + (dt or 0) * (360 / 1.6)) % 360
        sweep.Rotation = spin
        ring.Rotation = 0
        local vis = quintOut((os.clock() - born) / 0.48)
        if fadeAt then vis = vis * (1 - quintOut((os.clock() - fadeAt) / 0.42)) end
        card.GroupTransparency = 1 - vis
        scrim.BackgroundTransparency = 1 - vis * 0.58
        card.Position = UDim2.new(0.5, 0, 0.5, math.floor((1 - vis) * 10 + 0.5))
        if shadow then shadow.Transparency = 0.45 + 0.55 * card.GroupTransparency end
    end
    paint(0)

    local function kill()
        _nvL.discard(gui)
        _G._nv_ls = nil
        _G._nv_ls_status = nil
        _G._nv_ls_setstage = nil
        _G._nv_ls_fade = nil
    end

    local conn
    conn = runService.RenderStepped:Connect(function(dt)
        if not gui.Parent then
            conn:Disconnect()
            return
        end
        paint(dt)
        if fadeAt and os.clock() - fadeAt >= 0.42 then
            conn:Disconnect()
            kill()
        end
    end)

    local function fade()
        if dying then return end
        dying = true
        fadeAt = fadeAt or os.clock()
    end

    _G._nv_ls = gui
    _G._nv_ls_status = caption
    _G._nv_ls_setstage = function(text)
        if type(text) == "string" and text ~= "" then caption.Text = text end
    end
    _G._nv_ls_fade = fade

    _G._nv_bootPulse = os.clock()
    task.spawn(function()
        while gui.Parent and not dying and not _G._nv_bootDone do
            task.wait(3)
            if dying or _G._nv_bootDone or not gui.Parent then return end
            if os.clock() - (_G._nv_bootPulse or 0) > 20 then fade() return end
        end
    end)

    pcall(function() runService.Heartbeat:Wait() end)
    end)
    if not _nvLoadOk then warn("Yunk loader: " .. tostring(_nvLoadResult)) end
    if _nvLoadOk and _nvLoadResult == false then error("aborted", 0) end
end
