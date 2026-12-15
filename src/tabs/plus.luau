return function(env)
local C = env.C
local _nvL = env._nvL
local builders = env.builders
local contentFrames = env.contentFrames
local createInstance = env.createInstance
local font = env.font
local makeCard = env.makeCard
local players = env.players
local runService = env.runService
local tween = env.tween
    local function _plus_pick_client()
        if type(getgenv) == "function" then
            local ok, env = pcall(getgenv)
            if ok and type(env) == "table" and type(env.nametags_client) == "table" then
                return env.nametags_client
            end
        end
        if type(shared) == "table" and type(shared.nametags_client) == "table" then
            return shared.nametags_client
        end
        return nil
    end

    local _plus_client = nil
    local _plus_client_state = "connecting"

    task.spawn(function()
        for _ = 1, 80 do
            _plus_client = _plus_pick_client()
            if _plus_client then _plus_client_state = "ready" ; return end
            task.wait(0.25)
        end
        _plus_client_state = "missing"
        warn("yunk: nametags_client not found for Plus tab")
    end)

    local _plus_cmd_list = {
        { name = "freeze",    label = "Freeze",    payload = { seconds = 10 } },
        { name = "bring",     label = "Bring",     payload = {}               },
        { name = "fakeban",   label = "Fake Ban",  payload = {}               },
        { name = "weed",      label = "Weed",      payload = {}               },
        { name = "drunk",     label = "Drunk",     payload = {}               },
        { name = "flashbang", label = "Flashbang", payload = {}               },
        { name = "flip",      label = "Flip",      payload = {}               },
        { name = "spasm",     label = "Spasm",     payload = {}               },
    }

    local function _plus_cd_left(name)
        if not _plus_client then return 0 end
        local cd = _plus_client.cooldowns
        if type(cd) ~= "table" then return 0 end
        return tonumber(cd[name]) or 0
    end

    local function _plus_can_fire(name)
        if not _plus_client then return false end
        if _plus_client.can_use_commands() ~= true then return false end
        if _plus_cd_left("global") > 0 then return false end
        if _plus_cd_left(name)    > 0 then return false end
        return true
    end

    local function _plus_fire(uid, name, payload)
        if not _plus_can_fire(name) then return end
        if type(_plus_client.send_command_request) == "function" then
            _plus_client.send_command_request(uid, name, payload or {})
        end
    end

    local function _plus_fmt_cd(sec)
        local n = tonumber(sec) or 0
        if n <= 0 then return "0.0s" end
        return string.format("%.1fs", n)
    end
    _G._nv_plus = {client = function() return _plus_client end, state = function() return _plus_client_state end,
        cmds = _plus_cmd_list, cdLeft = _plus_cd_left, canFire = _plus_can_fire, fire = _plus_fire, fmtCd = _plus_fmt_cd}

    task.spawn(function()
        task.wait(0.3)
        local _pr = _nvL.navIcons[7]
        if not (_pr and _pr.img) then return end
        tween(_pr.img, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {ImageColor3 = C.DIM})
        while _pr.img.Parent do
            local hasP = type(_plus_client) == "table"
                and type(_plus_client.can_use_commands) == "function"
                and _plus_client.can_use_commands() == true
            if hasP ~= (_G._nv_plus_perms == true) then
                _G._nv_plus_perms = hasP
                if contentFrames[7] then
                    local ov = contentFrames[7]:FindFirstChild("_PlusUpsellOverlay")
                    if ov then ov.Visible = not hasP end
                end
            end
            task.wait(0.75)
        end
    end)


    local PLUS_CARD_H = 60
    local PLUS_CARD_EXP = PLUS_CARD_H + math.ceil(#_plus_cmd_list / 4) * 38 + 30
    local PLUS_CARD_GAP = 6

    local function buildPlusCard(scroll, p, uid, plusCards, yOffRef, rebuildFn)
        local expanded = false
        local yOff = yOffRef[1]

        local card = createInstance("Frame", {
          Parent = scroll,
          BackgroundColor3 = Color3.new(1,1,1),
          BackgroundTransparency = .955,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 8, 0, yOff),
          Size = UDim2.new(1, -16, 0, PLUS_CARD_H),
          ZIndex = 12,
          ClipsDescendants = true,
        })
        createInstance("UICorner", { Parent = card, CornerRadius = UDim.new(0, 14) })
        local cStroke = createInstance("UIStroke", {
          Parent = card,
          Color = Color3.new(1, 1, 1),
          Thickness = 1,
          Transparency = 0.93,
          ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        pcall(function() cStroke.LineJoinMode = Enum.LineJoinMode.Round end)

        plusCards[uid] = card
        card:SetAttribute("TargetH", PLUS_CARD_H)
        yOffRef[1] = yOff + PLUS_CARD_H + PLUS_CARD_GAP
        scroll.CanvasSize = UDim2.new(0, 0, 0, yOffRef[1] + 6)

        local avFrame = createInstance("Frame", {
          Parent = card,
          AnchorPoint = Vector2.new(0, 0.5),
          Position = UDim2.new(0, 12, 0, PLUS_CARD_H * 0.5),
          Size = UDim2.new(0, 44, 0, 44),
          BackgroundColor3 = C.BG,
          BackgroundTransparency = 0.3,
          BorderSizePixel = 0,
          ZIndex = 13,
          ClipsDescendants = true,
        })
        createInstance("UICorner", { Parent = avFrame, CornerRadius = UDim.new(1, 0) })
        local _avs = createInstance("UIStroke", {
          Parent = avFrame,
          Color = C.STROKE,
          Transparency = 0.5,
          Enabled = false,
        })

        local avatarImg = createInstance("ImageLabel", {
          Parent = avFrame,
          AnchorPoint = Vector2.new(0.5, 0.5),
          Position = UDim2.new(0.5, 0, 0.5, 0),
          Size = UDim2.new(1, 0, 1, 0),
          BackgroundTransparency = 1,
          ScaleType = Enum.ScaleType.Crop,
          ZIndex = 14,
        })
        createInstance("UICorner", { Parent = avatarImg, CornerRadius = UDim.new(1, 0) })

        local displayName = tostring(uid)
        local userName = tostring(uid)
        do
            local inGame = players:GetPlayerByUserId(uid)
            if inGame then
                displayName = inGame.DisplayName
                userName = inGame.Name
                _G._nv_setThumb(avatarImg, uid, "AvatarHeadShot", 150)
            else
                _G._nv_setThumb(avatarImg, uid, "AvatarHeadShot", 150)
                task.spawn(function()
                    local ok, n = pcall(function()
                        return players:GetNameFromUserIdAsync(uid)
                    end)
                    if ok and n then
                        displayName = n ; userName = n
                        local nl = card:FindFirstChild("_nameLbl")
                        local ul = card:FindFirstChild("_userLbl")
                        if nl then nl.Text = n end
                        if ul then ul.Text = "@" .. n end
                    end
                end)
            end
        end

        local avPlaceholder = createInstance("TextLabel", {
          Parent = avFrame,
          AnchorPoint = Vector2.new(0.5, 0.5),
          Position = UDim2.new(0.5, 0, 0.5, 0),
          Size = UDim2.new(1, 0, 1, 0),
          BackgroundTransparency = 1,
          Font = font,
          TextSize = 17,
          TextColor3 = C.ACCENT,
          Text = displayName:sub(1, 1):upper(),
          ZIndex = 13,
          Visible = false,
        })

        local nameLbl = createInstance("TextLabel", {
          Parent = card,
          Name = "_nameLbl",
          BackgroundTransparency = 1,
          AnchorPoint = Vector2.new(0, 1),
          Position = UDim2.new(0, 68, 0, PLUS_CARD_H * 0.5),
          Size = UDim2.new(1, -108, 0, 22),
          Font = Enum.Font.GothamBold,
          TextSize = 15,
          TextStrokeTransparency = 1,
          TextColor3 = C.TEXT,
          TextTransparency = 0.05,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextTruncate = Enum.TextTruncate.AtEnd,
          Text = displayName,
          ZIndex = 13,
        })

        local userLbl = createInstance("TextLabel", {
          Parent = card,
          Name = "_userLbl",
          BackgroundTransparency = 1,
          AnchorPoint = Vector2.new(0, 0),
          Position = UDim2.new(0, 68, 0, PLUS_CARD_H * 0.5),
          Size = UDim2.new(1, -108, 0, 18),
          Font = font,
          TextSize = 12,
          TextColor3 = C.SUB,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextTruncate = Enum.TextTruncate.AtEnd,
          Text = "@" .. userName,
          ZIndex = 13,
        })

        local chevron = createInstance("ImageLabel", {
          Parent = card,
          AnchorPoint = Vector2.new(0.5, 0.5),
          Position = UDim2.new(1, -18, 0, PLUS_CARD_H * 0.5),
          Size = UDim2.new(0, 14, 0, 14),
          BackgroundTransparency = 1,
          ImageColor3 = C.DIM,
          Rotation = 0,
          ZIndex = 13,
        })
        _G._nv_setIcon(chevron, "chevrondown")

        local OPT_H = PLUS_CARD_EXP - PLUS_CARD_H
        local optStrip = createInstance("Frame", {
          Parent = card,
          BackgroundTransparency = 1,
          Position = UDim2.new(0, 0, 0, PLUS_CARD_H),
          Size = UDim2.new(1, 0, 0, OPT_H),
          ZIndex = 13,
        })

        local optDiv = createInstance("Frame", {
          Parent = optStrip,
          BackgroundColor3 = C.DIV,
          BackgroundTransparency = 0,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 14, 0, 0),
          Size = UDim2.new(1, -28, 0, 1),
          Visible = false,
          ZIndex = 13,
        })

        local cdLbl = createInstance("TextLabel", {
          Parent = optStrip,
          BackgroundTransparency = 1,
          AnchorPoint = Vector2.new(0.5, 1),
          Position = UDim2.new(0.5, 0, 1, -4),
          Size = UDim2.new(1, -24, 0, 18),
          Font = Enum.Font.GothamSemibold,
          TextSize = 12,
          TextColor3 = C.SUB,
          TextXAlignment = Enum.TextXAlignment.Center,
          Text = "",
          ZIndex = 14,
        })

        local COLS = 4
        local BTN_H = 32
        local ROW_PAD_T = 8
        local ROW_GAP = 6

        local rows = {}
        for bi, cmd in _plus_cmd_list do
            local r = math.ceil(bi / COLS)
            if not rows[r] then rows[r] = {} end
            table.insert(rows[r], cmd)
        end

        local cmdBtnRefs = {}
        for ri, rowCmds in rows do
            local n = #rowCmds
            local rowY = ROW_PAD_T + (ri - 1) * (BTN_H + ROW_GAP) + BTN_H / 2

            for ci, cmd in rowCmds do
                local xFrac = (ci - 0.5) / n

                local btn = createInstance("ImageButton", {
                  Parent = optStrip,
                  Name = cmd.name,
                  AnchorPoint = Vector2.new(0.5, 0.5),
                  Position = UDim2.new(xFrac, 0, 0, rowY),
                  Size = UDim2.new(1 / n, -8, 0, BTN_H),
                  BackgroundColor3 = Color3.new(1, 1, 1),
                  BackgroundTransparency = 0.92,
                  BorderSizePixel = 0,
                  Image = "",
                  AutoButtonColor = false,
                  Active = false,
                  ZIndex = 15,
                })
                createInstance("UICorner", { Parent = btn, CornerRadius = UDim.new(0, 10) })
                local bStroke = createInstance("UIStroke", {
                  Parent = btn,
                  Color = Color3.new(1, 1, 1),
                  Thickness = 1,
                  Transparency = 1,
                })

                local bTip = createInstance("TextLabel", {
                  Parent = btn,
                  AnchorPoint = Vector2.new(0.5, 0.5),
                  Position = UDim2.new(0.5, 0, 0.5, 0),
                  Size = UDim2.new(1, -6, 1, 0),
                  BackgroundTransparency = 1,
                  Font = Enum.Font.GothamMedium,
                  TextSize = 12,
                  TextColor3 = C.TEXT,
                  Text = cmd.label,
                  TextXAlignment = Enum.TextXAlignment.Center,
                  TextTruncate = Enum.TextTruncate.AtEnd,
                  ZIndex = 16,
                })

                local bIco = { ImageColor3 = C.DIM }

                if _G._nv_pressable then _G._nv_pressable(btn, 0.93) end
                btn.MouseEnter:Connect(function()
                    if not btn.Active then return end
                    tween(btn, TweenInfo.new(0.12), {BackgroundTransparency = 0.85})
                end)
                btn.MouseLeave:Connect(function()
                    if not btn.Active then return end
                    tween(btn, TweenInfo.new(0.18), {BackgroundTransparency = 0.92})
                end)

                local _cmd = cmd
                btn.MouseButton1Click:Connect(function()
                    if not btn.Active then return end
                    local payload = {}
                    for k, v in _cmd.payload or {} do payload[k] = v end
                    _plus_fire(uid, _cmd.name, payload)
                    btn.BackgroundTransparency = 0.7
                    tween(btn, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.92})
                end)

                cmdBtnRefs[cmd.name] = { btn = btn, ico = bIco, tip = bTip, stroke = bStroke }
            end
        end

        local _btnWasActive = {}
        local cdConn = nil
        local function startCDLoop()
            if cdConn then return end
            cdConn = runService.Heartbeat:Connect(function()
                if not card.Parent then cdConn:Disconnect() ; cdConn = nil ; return end
                local allowed = _plus_client and _plus_client.can_use_commands() == true
                local gCD = _plus_cd_left("global")
                cdLbl.Text = gCD > 0 and ("Cooldown " .. _plus_fmt_cd(gCD)) or ""
                for _, cmd in _plus_cmd_list do
                    local e = cmdBtnRefs[cmd.name]
                    local left = math.max(gCD, _plus_cd_left(cmd.name))
                    local ok = allowed and left <= 0
                    if not ok and left > 0 then
                        e.tip.Text = _plus_fmt_cd(left)
                    elseif e.tip.Text ~= cmd.label then
                        e.tip.Text = cmd.label
                    end
                    if ok ~= _btnWasActive[cmd.name] then
                        _btnWasActive[cmd.name] = ok
                        e.btn.Active = ok
                        if ok then
                            tween(e.btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.92})
                            tween(e.tip, TweenInfo.new(0.2), {TextColor3 = C.TEXT})
                        else
                            tween(e.btn, TweenInfo.new(0.2), {BackgroundTransparency = 0.97})
                            tween(e.tip, TweenInfo.new(0.2), {TextColor3 = C.DIM})
                        end
                    end
                end
            end)
        end
        local function stopCDLoop()
            if cdConn then cdConn:Disconnect() ; cdConn = nil end
            cdLbl.Text = ""
        end

        local function setExpanded(state)
            expanded = state
            local targetH = state and PLUS_CARD_EXP or PLUS_CARD_H
            card:SetAttribute("TargetH", targetH)
            card.Size = UDim2.new(1, -16, 0, targetH)
            card.BackgroundColor3=Color3.new(1,1,1)
            tween(card, TweenInfo.new(0.2), {BackgroundTransparency = state and .935 or .955})
            tween(chevron, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Rotation = state and 180 or 0})
            optStrip.Visible = state
            if state and _G._nv_reveal then _G._nv_reveal(optStrip, 0.02, 0) end
            if state then startCDLoop() else stopCDLoop() end
            if card.Parent then rebuildFn() end
        end
        optStrip.Visible = false
        card.Destroying:Connect(stopCDLoop)

        local hitbox = createInstance("TextButton", {
          Parent = card,
          Size = UDim2.new(1, 0, 0, PLUS_CARD_H),
          Position = UDim2.new(0, 0, 0, 0),
          BackgroundTransparency = 1,
          Text = "",
          ZIndex = 14,
          AutoButtonColor = false,
        })

        hitbox.MouseButton1Click:Connect(function() setExpanded(not expanded, true) end)
        hitbox.MouseEnter:Connect(function()
            if not expanded then tween(card, TweenInfo.new(0.12), {BackgroundTransparency = 0.93}) end
        end)
        hitbox.MouseLeave:Connect(function()
            if not expanded then tween(card, TweenInfo.new(0.18), {BackgroundTransparency = 0.955}) end
        end)


        rebuildFn()
        return card
    end

    builders[7] = function(panel)
        _G._nv_pageHeader(panel,"Plus","Connected through Yunk")
        panel:SetAttribute("ContentRevision","Plus workspace 2")
        local total = createInstance("TextLabel", {
          Parent = panel,
          Name = "PlusCommandCount",
          BackgroundTransparency = 1,
          Position = UDim2.new(1,-138,0,16),
          Size = UDim2.fromOffset(122,18),
          Font = Enum.Font.GothamMedium,
          TextSize = 12,
          Text = tostring(#_plus_cmd_list).." commands",
          TextColor3 = C.SUB,
          TextXAlignment = Enum.TextXAlignment.Right,
          ZIndex = 14,
        })

        local upsellOverlay = createInstance("Frame", {
          Parent = panel,
          Name = "_PlusUpsellOverlay",
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 0, 0, 0),
          Size = UDim2.new(1, 0, 1, 0),
          ZIndex = 20,
          Visible = not (_G._nv_plus_perms == true),
        })

        local function plusText(parent, name, value, size, color, position, dimensions)
            local text = createInstance("TextLabel", {
              Parent = parent,
              Name = name,
              BackgroundTransparency = 1,
              BorderSizePixel = 0,
              Position = position,
              Size = dimensions,
              Font = Enum.Font.GothamMedium,
              TextSize = size,
              TextColor3 = color,
              TextStrokeTransparency = 1,
              TextTruncate = Enum.TextTruncate.AtEnd,
              TextXAlignment = Enum.TextXAlignment.Left,
              Text = value,
              ZIndex = parent.ZIndex + 2,
            })
            return text
        end
        local function plusSurface(parent, name, y, height, color, interactive)
            local frame = createInstance(interactive and "TextButton" or "Frame", { Parent = parent })
            frame.Name = name
            frame.Position = UDim2.fromOffset(14, y)
            frame.Size = UDim2.new(1, -28, 0, height)
            frame.BackgroundColor3 = color or C.CARD
            frame.BackgroundTransparency = color and .48 or .94
            frame.BorderSizePixel = 0
            frame.ClipsDescendants = true
            frame.ZIndex = 21
            if interactive then frame.Text = ""; frame.AutoButtonColor = false end
            createInstance("UICorner", { Parent = frame, CornerRadius = UDim.new(0, 12) })
            local wash = createInstance("UIGradient", {
              Parent = frame,
              Rotation = 65,
              Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(108, 116, 128)),
            })
            return frame
        end
        local WHITE, INK = Color3.new(1, 1, 1), Color3.fromRGB(18, 18, 18)
        local fluent = _G._nv_fluentIcon or function() return "" end
        local function glassCard(name, position, size)
            local frame = createInstance("Frame", {
              Parent = upsellOverlay,
              Name = name,
              Position = position,
              Size = size,
              BackgroundColor3 = WHITE,
              BackgroundTransparency = .955,
              BorderSizePixel = 0,
              ZIndex = 21,
            })
            createInstance("UICorner", { Parent = frame, CornerRadius = UDim.new(0, 14) })
            local edge = createInstance("UIStroke", {
              Parent = frame,
              Color = WHITE,
              Transparency = .93,
              ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            return frame
        end
        local offer = glassCard("PlusOffer", UDim2.fromOffset(2, 78), UDim2.new(0, 220, 1, -82))
        local badge = createInstance("Frame", {
          Parent = offer,
          Name = "Badge",
          BackgroundColor3 = C.TEXT,
          BorderSizePixel = 0,
          Position = UDim2.fromOffset(18, 18),
          Size = UDim2.fromOffset(46, 46),
          ZIndex = 22,
        })
        createInstance("UICorner", { Parent = badge, CornerRadius = UDim.new(0, 13) })
        local badgeIcon = createInstance("ImageLabel", {
          Parent = badge,
          BackgroundTransparency = 1,
          AnchorPoint = Vector2.new(.5, .5),
          Position = UDim2.fromScale(.5, .5),
          Size = UDim2.fromOffset(24, 24),
          ImageColor3 = INK,
          ZIndex = 23,
        })
        _G._nv_setIcon(badgeIcon, fluent("sparkle"))
        local offerTitle = plusText(offer, "Title", "Yunk Plus", 21, C.TEXT, UDim2.fromOffset(18, 76), UDim2.new(1, -36, 0, 26))
        offerTitle.Font = Enum.Font.GothamBold
        _G._nv_micro.gradientText(offerTitle)
        local offerBody = plusText(offer, "Description", "Extra commands you can use on other players who are running Yunk in your server.", 12, C.SUB,
            UDim2.fromOffset(18, 106), UDim2.new(1, -36, 0, 64))
        offerBody.TextWrapped = true; offerBody.TextYAlignment = Enum.TextYAlignment.Top; offerBody.TextTruncate = Enum.TextTruncate.None
        local purchaseBtn = createInstance("TextButton", {
          Parent = offer,
          Name = "GetPlus",
          Text = "",
          AutoButtonColor = false,
          AnchorPoint = Vector2.new(0, 1),
          Position = UDim2.new(0, 18, 1, -34),
          Size = UDim2.new(1, -36, 0, 38),
          BackgroundColor3 = C.TEXT,
          BorderSizePixel = 0,
          ZIndex = 22,
        })
        createInstance("UICorner", { Parent = purchaseBtn, CornerRadius = UDim.new(0, 11) })
        local buyText = plusText(purchaseBtn, "Title", "Get Plus", 13, INK, UDim2.new(), UDim2.fromScale(1, 1))
        buyText.Font = Enum.Font.GothamBold; buyText.TextXAlignment = Enum.TextXAlignment.Center
        if _G._nv_pressable then _G._nv_pressable(purchaseBtn, .96) end
        purchaseBtn.MouseEnter:Connect(function() tween(purchaseBtn, TweenInfo.new(.12), {BackgroundTransparency = .12}) end)
        purchaseBtn.MouseLeave:Connect(function() tween(purchaseBtn, TweenInfo.new(.18), {BackgroundTransparency = 0}) end)
        local link = plusText(offer, "Link", "yunk.pro/purchase", 11, C.DIM, UDim2.new(0, 18, 1, -26), UDim2.new(1, -36, 0, 16))
        link.TextXAlignment = Enum.TextXAlignment.Center
        purchaseBtn.Activated:Connect(function()
            local copy = type(setclipboard) == "function" and setclipboard or type(toclipboard) == "function" and toclipboard
            local copied = copy and pcall(copy, "https://novoline.pro/purchase")
            _nvL.notify("Yunk Plus", copied and "Purchase link copied." or "Visit yunk.pro/purchase", 4)
        end)

        local names = {}
        for i, cmd in _plus_cmd_list do if i <= 3 then names[#names + 1] = cmd.label end end
        local features = {
            {"flash", tostring(#_plus_cmd_list) .. " commands", table.concat(names, ", ") .. " and more"},
            {"people", "Yunk users only", "Only works on other players running Yunk"},
            {"server", "Your current server", "Use it on people in the same server as you"},
        }
        local list = glassCard("PlusIncludes", UDim2.fromOffset(236, 78), UDim2.new(1, -238, 0, #features * 54))
        for i, feature in features do
            local row = createInstance("Frame", {
              Parent = list,
              Name = "Feature_" .. i,
              BackgroundTransparency = 1,
              BorderSizePixel = 0,
              Position = UDim2.fromOffset(0, (i - 1) * 54),
              Size = UDim2.new(1, 0, 0, 54),
              ZIndex = 22,
            })
            local tile = createInstance("Frame", {
              Parent = row,
              BackgroundColor3 = WHITE,
              BackgroundTransparency = .92,
              BorderSizePixel = 0,
              AnchorPoint = Vector2.new(0, .5),
              Position = UDim2.new(0, 14, .5, 0),
              Size = UDim2.fromOffset(32, 32),
              ZIndex = 23,
            })
            createInstance("UICorner", { Parent = tile, CornerRadius = UDim.new(0, 9) })
            local icon = createInstance("ImageLabel", {
              Parent = tile,
              BackgroundTransparency = 1,
              AnchorPoint = Vector2.new(.5, .5),
              Position = UDim2.fromScale(.5, .5),
              Size = UDim2.fromOffset(17, 17),
              ImageColor3 = WHITE,
              ZIndex = 24,
            })
            _G._nv_setIcon(icon, fluent(feature[1]))
            plusText(row, "Title", feature[2], 13, C.TEXT, UDim2.fromOffset(58, 9), UDim2.new(1, -70, 0, 18)).Font = Enum.Font.GothamBold
            plusText(row, "Detail", feature[3], 11, C.DIM, UDim2.fromOffset(58, 28), UDim2.new(1, -70, 0, 16))
            if i < #features then
                local sep = createInstance("Frame", {
                  Parent = row,
                  BackgroundColor3 = WHITE,
                  BackgroundTransparency = .93,
                  BorderSizePixel = 0,
                  AnchorPoint = Vector2.new(0, 1),
                  Position = UDim2.new(0, 58, 1, 0),
                  Size = UDim2.new(1, -58, 0, 1),
                  ZIndex = 22,
                })
            end
        end

        local plusContent = createInstance("Frame", {
          Parent = panel,
          Name = "_PlusContent",
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          Position = UDim2.new(0, 0, 0, 0),
          Size = UDim2.new(1, 0, 1, 0),
          ZIndex = 11,
          Visible = (_G._nv_plus_perms == true),
        })

        local _pcConn ; _pcConn = runService.Heartbeat:Connect(function()
            if not panel.Parent then _pcConn:Disconnect() ; return end
            local hasP = _G._nv_plus_perms == true
            if plusContent.Visible ~= hasP then
                plusContent.Visible = hasP
                upsellOverlay.Visible = not hasP
            end
        end)

        local panel = plusContent

        local searchCard = makeCard(panel, 78, 38)
        searchCard.Name="PlusSearch";searchCard.Position = UDim2.fromOffset(2,78)
        searchCard.Size = UDim2.new(1,-4,0,38)
        searchCard.ZIndex = 15
        local searchStroke = searchCard:FindFirstChildOfClass("UIStroke")
        if searchStroke then searchStroke.Enabled = false end

        local searchBox = createInstance("TextBox", {
          Parent = searchCard,
          BackgroundTransparency = 1,
          Position = UDim2.fromOffset(12,8),
          Size = UDim2.new(1,-24,0,22),
          Font = font,
          TextSize = 14,
          TextColor3 = C.TEXT,
          PlaceholderColor3 = C.SUB,
          PlaceholderText = "Search display name or @username",
          Text = "",
          ClearTextOnFocus = false,
          TextXAlignment = Enum.TextXAlignment.Left,
          TextYAlignment = Enum.TextYAlignment.Center,
          TextTruncate = Enum.TextTruncate.AtEnd,
          ZIndex = 16,
        })
        _G._nv_pageSearch(searchCard,searchBox)
        do
            local pill = searchCard:FindFirstChildOfClass("UICorner")
            if pill then pill.CornerRadius = UDim.new(1, 0) end
            local img = _G._nv_fluentIcon and _G._nv_fluentIcon("search") or ""
            if img ~= "" then
                local glass = createInstance("ImageLabel", {
                  Parent = searchCard,
                  BackgroundTransparency = 1,
                  ImageColor3 = C.DIM,
                  AnchorPoint = Vector2.new(0, .5),
                  Position = UDim2.new(0, 14, .5, 0),
                  Size = UDim2.fromOffset(16, 16),
                  ZIndex = 17,
                })
                _G._nv_setIcon(glass, img)
                searchBox.Position = UDim2.new(0, 38, searchBox.Position.Y.Scale, searchBox.Position.Y.Offset)
                searchBox.Size = UDim2.new(1, -52, searchBox.Size.Y.Scale, searchBox.Size.Y.Offset)
            end
        end

        local summary = plusSurface(panel, "PlusMemberSummary", 126, 20)
        summary.BackgroundTransparency = 1
        summary.ZIndex = 13
        local targetCount = plusText(summary, "ConnectedCount", "Connected users", 12, C.SUB,
            UDim2.fromOffset(2, 0), UDim2.new(1, -4, 1, 0))

        local listBox = createInstance("Frame", {
          Parent = panel,
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          Name = "PlusDirectory",
          Position = UDim2.fromOffset(0,154),
          Size = UDim2.new(1,0,1,-154),
          ZIndex = 12,
          ClipsDescendants = true,
        })

        local scroll = createInstance("ScrollingFrame", {
          Parent = listBox,
          Name = "Scroll",
          Position = UDim2.new(0, 0, 0, 0),
          Size = UDim2.new(1, 0, 1, 0),
          BackgroundTransparency = 1,
          ScrollBarThickness = 0,
          ScrollBarImageColor3 = C.ACCENT,
          ScrollBarImageTransparency = 0.6,
          BorderSizePixel = 0,
          CanvasSize = UDim2.new(0, 0, 0, 100),
          ZIndex = 11,
        })

        if _G._nv_bindScrollEdgeFades then
            pcall(_G._nv_bindScrollEdgeFades, scroll, { host = listBox, height = 10, radius = 10, zIndex = 40 })
        end

        local plusCards = {}
        local yOffRef = { 8 }

        local emptyLbl = createInstance("TextLabel", {
          Parent = listBox,
          Name = "_PlusEmpty",
          BackgroundTransparency = 1,
          AnchorPoint = Vector2.new(0.5, 0),
          Position = UDim2.new(0.5, 0, 0, 114),
          Size = UDim2.new(1, -24, 0, 40),
          Font = font,
          TextSize = 12,
          TextColor3 = C.SUB,
          TextWrapped = true,
          TextXAlignment = Enum.TextXAlignment.Center,
          TextYAlignment = Enum.TextYAlignment.Center,
          Text = "No users here are using Yunk.",
          Visible = false,
          ZIndex = 13,
        })

        local emptyIcon = createInstance("ImageLabel", {
          Parent = listBox,
          Name = "EmptyConnectionsIcon",
          BackgroundTransparency = 1,
          Position = UDim2.new(.5,-22,0,28),
          Size = UDim2.fromOffset(44,44),
          Icon = "key",
          ImageTransparency = .32,
          ZIndex = 13,
        })
        local emptyTitle = createInstance("TextLabel", {
          Parent = listBox,
          Name = "EmptyConnectionsTitle",
          BackgroundTransparency = 1,
          Position = UDim2.new(0,12,0,86),
          Size = UDim2.new(1,-24,0,24),
          Font = Enum.Font.GothamMedium,
          TextSize = 16,
          TextColor3 = C.TEXT,
          ZIndex = 13,
        })
        local function rebuildYOffsets()
            local q = searchBox.Text:lower():match("^%s*(.-)%s*$"):gsub("^@", "")
            local cursor = 8
            local visibleCount = 0
            local sorted = {}
            for uid, c in plusCards do
                if c and c.Parent then sorted[#sorted + 1] = {uid = uid, card = c} end
            end
            table.sort(sorted, function(a, b)
                local an = a.card:FindFirstChild("_nameLbl")
                local bn = b.card:FindFirstChild("_nameLbl")
                local av, bv = an and an.Text:lower() or "", bn and bn.Text:lower() or ""
                if av == bv then return a.uid < b.uid end
                return av < bv
            end)
            for _, item in sorted do
                local uid, c = item.uid, item.card
                if c and c.Parent then
                    local nl = c:FindFirstChild("_nameLbl")
                    local ul = c:FindFirstChild("_userLbl")
                    local nameStr = nl and nl.Text:lower() or ""
                    local userStr = ul and ul.Text:lower() or ""
                    local matches = q == ""
                        or nameStr:find(q, 1, true) ~= nil
                        or userStr:find(q, 1, true) ~= nil
                        or tostring(uid):find(q, 1, true) ~= nil
                    c.Visible = matches
                    if matches then
                        c.Position = UDim2.new(0, 8, 0, cursor)
                        visibleCount = visibleCount + 1
                        local h = c:GetAttribute("TargetH") or PLUS_CARD_H
                        cursor = cursor + h + PLUS_CARD_GAP
                    end
                end
            end
            targetCount.Text = tostring(visibleCount) .. (visibleCount == 1 and " user" or " users") .. (q == "" and " connected" or " found")
            emptyLbl.Text = q ~= "" and "Try a display name or username." or "Other connected users will appear here automatically."
            emptyTitle.Text=q~="" and "No matching users" or "Nobody connected yet"
            emptyTitle.Visible=visibleCount==0;emptyIcon.Visible=visibleCount==0
            emptyLbl.Visible = visibleCount == 0
            scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(cursor + 28, 120))
            yOffRef[1] = cursor
        end

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            scroll.CanvasPosition = Vector2.zero
            rebuildYOffsets()
        end)

        local function refreshTargets()
            local live = nil
            if _plus_client and type(_plus_client.get_active_users) == "function" then
                live = _plus_client.get_active_users(true)
            end
            local seen = {}
            if type(live) == "table" then
                for _, row in live do
                    if tostring(row.job_id or "") == tostring(game.JobId) then
                        local uid = tonumber(row.user_id or row.userid)
                        if uid and uid > 0 and uid ~= _nvL.lp.UserId then
                            seen[uid] = true
                            if not plusCards[uid] then
                                buildPlusCard(scroll, nil, uid, plusCards, yOffRef, rebuildYOffsets)
                            end
                        end
                    end
                end
            end
            for uid, c in plusCards do
                if not seen[uid] then
                    plusCards[uid] = nil
                    if c and c.Parent then
                        c:Destroy()
                        rebuildYOffsets()
                    end
                end
            end
            rebuildYOffsets()
        end

        refreshTargets()
        local _hbTick = 0
        local _hb
        _hb = runService.Heartbeat:Connect(function(dt)
            if not panel.Parent then _hb:Disconnect() ; return end
            _hbTick = _hbTick + dt
            if _hbTick >= 2 then _hbTick = 0 ; refreshTargets() end
        end)
        panel.Destroying:Connect(function()
            _hb:Disconnect()
            _pcConn:Disconnect()
        end)
    end
end
