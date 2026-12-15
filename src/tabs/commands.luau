return function(env, panel)
local C = env.C
local _cs = env._cs
local _isMobile = env._isMobile
local _mv = env._mv
local _nvClear = env._nvClear
local _nvL = env._nvL
local _nvMakeSliderSwitch = env._nvMakeSliderSwitch
local _nvN = env._nvN
local _nv_env = env._nv_env
local _nv_profileStore = env._nv_profileStore
local _nv_safety = env._nv_safety
local _orbs = env._orbs
local _request = env._request
local _safeHttpGet = env._safeHttpGet
local _safeLoadstring = env._safeLoadstring
local createInstance = env.createInstance
local font = env.font
local getRootPart = env.getRootPart
local hiddenMap = env.hiddenMap
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local mouse = env.mouse
local players = env.players
local runService = env.runService
local saveAutoExec = env.saveAutoExec
local saveBinds = env.saveBinds
local saveSettings = env.saveSettings
local screen = env.screen
local sfx = env.sfx
local sg = env.sg
local spec = env.spec
local startSpatialShield = env.startSpatialShield
local stopOrbit = env.stopOrbit
local stopSpatialShield = env.stopSpatialShield
local teleportService = env.teleportService
local tween = env.tween
local tweenService = env.tweenService
local userInputService = env.userInputService
	panel:SetAttribute("ContentRevision", "Command library 1")
	local header = _G._nv_mountArtwork(panel,"Commands",UDim2.fromOffset(0,0),UDim2.new(1,0,0,128),12)
	local heading = createInstance("TextLabel", {
		Parent = header,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14,9),
		Size = UDim2.new(1,-158,0,28),
		Font = Enum.Font.GothamBold,
		TextSize = 23,
		TextColor3 = C.TEXT,
		Text = "Commands",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 16,
	})
	local summary = createInstance("TextLabel", {
		Parent = header,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14,39),
		Size = UDim2.new(1,-28,0,18),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = C.SUB,
		Text = "Your command library",
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 16,
	})
	local commandCountBadge = createInstance("TextLabel", {
		Parent = header,
		Name = "CommandCount",
		BackgroundTransparency = 1,
		Position = UDim2.new(1,-138,0,16),
		Size = UDim2.fromOffset(122,18),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = C.SUB,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "",
		ZIndex = 16,
	})
	local scroll
	local customEmptyLbl

	do
		local listBox = createInstance("Frame", {
			Parent = panel,
			Name = "CommandResults",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(132,124),
			Size = UDim2.new(1,-134,1,-124),
			ZIndex = 12,
			ClipsDescendants = false,
		})

		scroll = createInstance("ScrollingFrame", {
			Parent = listBox,
			Name = "Scroll",
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ScrollBarThickness = 0,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(0, 0, 0, 0),
		})
		pcall(function() scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
		scroll.ZIndex = 11

		if _G._nv_bindScrollEdgeFades then
			pcall(_G._nv_bindScrollEdgeFades, scroll, { host = listBox, height = 12, radius = 8, zIndex = 40 })
		end

		customEmptyLbl = createInstance("TextLabel", { Parent = scroll, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 32), Size = UDim2.new(1, -32, 0, 0) })
		pcall(function() customEmptyLbl.AutomaticSize = Enum.AutomaticSize.Y end)
		customEmptyLbl.Font = font
		customEmptyLbl.TextSize = 12
		customEmptyLbl.TextColor3 = C.SUB
		customEmptyLbl.TextWrapped = true
		customEmptyLbl.TextXAlignment = Enum.TextXAlignment.Center
		customEmptyLbl.Text = "No custom commands found.\nAdd .lua or .txt files to Yunk/Scripts/ to add."
		customEmptyLbl.Visible = false
		customEmptyLbl.ZIndex = 13
	end

	local invisVisibleParts = {}

	local function invCollectParts()
		invisVisibleParts = {}
		local char = _nvL.lp.Character
		if not char then return end
		for _, v in char:GetDescendants() do
			if v:IsA("BasePart") and v.Transparency == 0 then
				invisVisibleParts[#invisVisibleParts + 1] = v
			end
		end
	end
	invCollectParts()

	_nvL.lp.CharacterAdded:Connect(function()
		_nvL.invisRunning = false
		if _G._invToggleBtn then
			_G._invToggleBtn.Text = "Enable"
		end
		task.wait()
		invCollectParts()
	end)

	local function enableInvisible()
		if _nvL.invisRunning then return end
		local char = _nvL.lp.Character  if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or not hrp then return end

		invCollectParts()
		for _, v in invisVisibleParts do v.Transparency = 0.5 end

		_nvL.invisRunning = true

		local invisHB

		local cam = workspace.CurrentCamera
		local camAnchor = createInstance("Part", {
			Name = "NovInvisCamAnchor",
			Size = Vector3.new(0.1, 0.1, 0.1),
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Anchored = true,
			CastShadow = false,
			CFrame = hrp.CFrame,
			Parent = workspace,
		})
		local savedCamSubject = cam and cam.CameraSubject
		if cam then cam.CameraSubject = camAnchor end

		invisHB = runService.Heartbeat:Connect(function()
			if not _nvL.invisRunning then invisHB:Disconnect(); return end
			local _CFrame = hrp.CFrame
			if camAnchor and camAnchor.Parent then
				camAnchor.CFrame = _CFrame
			end
			hrp.CFrame = _CFrame * CFrame.new(0, -200, 0)
			runService.RenderStepped:Wait()
			if hrp and hrp.Parent then
				hrp.CFrame = _CFrame
			end
		end)

		_nvL.TurnVisible = function()
			if not _nvL.invisRunning then return end
			_nvL.invisRunning = false
			pcall(function() invisHB:Disconnect() end)
			pcall(function()
				if cam and cam.Parent then
					cam.CameraSubject = savedCamSubject
						or (_nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid"))
						or _nvL.lp.Character
				end
			end)
			pcall(function() if camAnchor and camAnchor.Parent then camAnchor:Destroy() end end)
			for _, v in invisVisibleParts do
				pcall(function() if v and v.Parent then v.Transparency = 0 end end)
			end
			if _G._invToggleBtn then _G._invToggleBtn.Text = "Enable" end
		end
	end

	_G._invToggle = function()
		if not _nvL.invisRunning then
			enableInvisible()
			if _G._invToggleBtn then _G._invToggleBtn.Text = "Disable" end
			if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("invisible", true) end
		else
			_nvL.TurnVisible()
			if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("invisible", false) end
		end
	end
	_G._nvInvisSetEnable = function(on, fire)
		on = on and true or false
		if not fire then
			if _G._invToggleBtn then
				_G._invToggleBtn.Text = on and "Disable" or "Enable"
			end
			return
		end
		if on then
			if not _nvL.invisRunning then
				enableInvisible()
				if _G._invToggleBtn then _G._invToggleBtn.Text = "Disable" end
			end
		else
			if _nvL.invisRunning then _nvL.TurnVisible() end
		end
		if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("invisible", on) end
	end
	_G._nvPanelEnable = _G._nvPanelEnable or {}
	_G._nvPanelEnable.invisible = {
		ensure = function()
			local pnl = _G._invPanel or (_cs and _cs.invisPanel)
			if pnl then pnl.Visible = true end
		end,
		setOn = function(on, fire)
			if _G._nvInvisSetEnable then _G._nvInvisSetEnable(on, fire ~= false) end
		end,
	}
	if _G._invToggleBtn then
		_G._invToggleBtn.MouseButton1Click:Connect(function()
			_G._invToggle()
		end)
	end

	local SPOOF_FAKE_NAME = ""
	local SPOOF_BADGE = utf8.char(0xE000)
	local SPOOF_FAKE_DISPLAY = ""
	local spoofConns = {}
	local spoofOriginalText = {}
	local spoofActive = false
	local spoofSetting = false

	local function swapWord(text, from, to)
		if from == "" then return text end
		local pat = "%f[%w_]" .. string.gsub(from, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0") .. "%f[^%w_]"
		return (string.gsub(text, pat, (string.gsub(to, "%%", "%%%%"))))
	end

	local function spoofText(t, rName, rDisp, inChat, isBody)
		local head, body = t, ""
		if string.sub(t, 1, 19) == "<font transparency=" then
			local _, stop = string.find(t, "</stroke></font>", 1, true)
			if not stop then _, stop = string.find(t, "</font></font>", 1, true) end
			if stop then
				return swapWord(swapWord(string.sub(t, 1, stop), rDisp, SPOOF_FAKE_DISPLAY), rName, SPOOF_FAKE_NAME) .. string.sub(t, stop + 1)
			end
		end
		if isBody then return t end
		local cut = string.find(t, ": ", 1, true)
		local plainHead = cut and string.gsub(string.sub(t, 1, cut - 1), "<[^>]+>", "")
		if cut and #plainHead <= 40 then
			head, body = string.sub(t, 1, cut - 1), string.sub(t, cut)
		elseif inChat then
			local plain = string.gsub(t, "<[^>]+>", "")
			plain = string.match(plain, "^%s*(.-)[%s:]*$") or plain
			if plain ~= rDisp and plain ~= rName and plain ~= "@" .. rName then return t end
		end
		return swapWord(swapWord(head, rDisp, SPOOF_FAKE_DISPLAY), rName, SPOOF_FAKE_NAME) .. body
	end

	local function spoofApply(obj, rName, rDisp)
		if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
		local inChat = false
		local isBody = obj.Name == "BodyText"
		do local anc = obj.Parent
			while anc and anc ~= game do
				if anc.Name == "ChatMsgScroll" then return end
				local low = string.lower(anc.Name)
				if string.find(low, "bubble", 1, true) then return end
				if string.find(low, "chat", 1, true) or string.find(low, "message", 1, true) then inChat = true end
				anc = anc.Parent
			end
		end
		local t = obj.Text  if t == "" then return end
		if t:find(SPOOF_FAKE_DISPLAY, 1, true) then
		else
			local n = spoofText(t, rName, rDisp, inChat, isBody)
			if n ~= t then
				if spoofOriginalText[obj] == nil then spoofOriginalText[obj] = t end
				spoofSetting = true  obj.Text = n  spoofSetting = false
			end
		end
		local cn = obj:GetPropertyChangedSignal("Text"):Connect(function()
			if not spoofActive or spoofSetting then return end
			local t2 = obj.Text
			if t2:find(SPOOF_FAKE_DISPLAY, 1, true) then return end
			local n2 = spoofText(t2, rName, rDisp, inChat, isBody)
			if n2 ~= t2 then
				if spoofOriginalText[obj] == nil then spoofOriginalText[obj] = t2 end
				spoofSetting = true ; obj.Text = n2 ; spoofSetting = false
			end
		end)
		table.insert(spoofConns, cn)
	end

	local function enableSpoof()
		if spoofActive then return end
		local _realName = _nvL.lp.Name
		local _realDisp = _nvL.lp.DisplayName
		SPOOF_FAKE_NAME = (_G._nv_spoof_name and _G._nv_spoof_name ~= "") and _G._nv_spoof_name or _realName
		local _hasCustomDisp = _G._nv_spoof_display and _G._nv_spoof_display ~= ""
		local _hasCustomName = _G._nv_spoof_name and _G._nv_spoof_name ~= ""
		local _dispBase = _hasCustomDisp and _G._nv_spoof_display
			or _hasCustomName and _G._nv_spoof_name
			or _realDisp
		SPOOF_FAKE_DISPLAY = (_G._nv_spoof_verified ~= false) and (_dispBase .. " " .. SPOOF_BADGE) or _dispBase
		spoofActive = true
		local rName = _nvL.lp.Name
		local rDisp = _nvL.lp.DisplayName
		local TEXT_SEL = "TextLabel,TextButton,TextBox"

		pcall(function()
			for _, v in _nvL.lp.PlayerGui:QueryDescendants(TEXT_SEL) do
				spoofApply(v, rName, rDisp)
			end
			table.insert(spoofConns, _nvL.lp.PlayerGui.DescendantAdded:Connect(function(obj)
				if spoofActive then spoofApply(obj, rName, rDisp) end
			end))
		end)

		pcall(function()
			for _, v in _nvL.coreGui:QueryDescendants(TEXT_SEL) do
				spoofApply(v, rName, rDisp)
			end
			table.insert(spoofConns, _nvL.coreGui.DescendantAdded:Connect(function(obj)
				if spoofActive then spoofApply(obj, rName, rDisp) end
			end))
		end)

			local function spoofChar(char)
				if not char then return end
				local hum = char:WaitForChild("Humanoid", 10)
				if not hum then return end
				if SPOOF_FAKE_DISPLAY ~= _realDisp then
					spoofSetting = true  hum.DisplayName = SPOOF_FAKE_DISPLAY  spoofSetting = false
					table.insert(spoofConns, hum:GetPropertyChangedSignal("DisplayName"):Connect(function()
						if spoofActive and not spoofSetting and hum.DisplayName ~= SPOOF_FAKE_DISPLAY then
							spoofSetting = true ; hum.DisplayName = SPOOF_FAKE_DISPLAY ; spoofSetting = false
						end
					end))
				end
				task.wait(0.3)
				for _, bb in char:QueryDescendants("BillboardGui") do
					for _, tl in bb:QueryDescendants("TextLabel") do
						local txt = tl.Text
						if txt:find(rName, 1, true) or txt:find(rDisp, 1, true) then
							if spoofOriginalText[tl] == nil then spoofOriginalText[tl] = txt end
							spoofSetting = true  tl.Text = SPOOF_FAKE_DISPLAY  spoofSetting = false
							table.insert(spoofConns, tl:GetPropertyChangedSignal("Text"):Connect(function()
								if spoofActive and not spoofSetting and tl.Text ~= SPOOF_FAKE_DISPLAY then
									local nt = tl.Text
									if nt:find(rName, 1, true) or nt:find(rDisp, 1, true) then
										if spoofOriginalText[tl] == nil then spoofOriginalText[tl] = nt end
										spoofSetting = true ; tl.Text = SPOOF_FAKE_DISPLAY ; spoofSetting = false
									end
								end
							end))
						end
					end
				end
		end
		task.spawn(spoofChar, _nvL.lp.Character)
		table.insert(spoofConns, _nvL.lp.CharacterAdded:Connect(function(char)
			if spoofActive then task.spawn(spoofChar, char) end
		end))

		pcall(function()
				local function spoofBB(bb)
					for _, tl in bb:QueryDescendants("TextLabel") do
						local txt = tl.Text
						if txt:find(rName, 1, true) or txt:find(rDisp, 1, true) then
							if spoofOriginalText[tl] == nil then spoofOriginalText[tl] = tl.Text end
							spoofSetting = true ; tl.Text = SPOOF_FAKE_DISPLAY ; spoofSetting = false
							table.insert(spoofConns, tl:GetPropertyChangedSignal("Text"):Connect(function()
								if spoofActive and not spoofSetting and tl.Text ~= SPOOF_FAKE_DISPLAY then
									if spoofOriginalText[tl] == nil then spoofOriginalText[tl] = tl.Text end
									spoofSetting = true ; tl.Text = SPOOF_FAKE_DISPLAY ; spoofSetting = false
								end
							end))
						end
					end
					table.insert(spoofConns, bb.DescendantAdded:Connect(function(obj)
							if spoofActive and obj:IsA("TextLabel") then
								local txt = obj.Text
								if txt:find(rName, 1, true) or txt:find(rDisp, 1, true) then
									if spoofOriginalText[obj] == nil then spoofOriginalText[obj] = txt end
									spoofSetting = true ; obj.Text = SPOOF_FAKE_DISPLAY ; spoofSetting = false
									table.insert(spoofConns, obj:GetPropertyChangedSignal("Text"):Connect(function()
										if spoofActive and not spoofSetting and obj.Text ~= SPOOF_FAKE_DISPLAY then
											if spoofOriginalText[obj] == nil then spoofOriginalText[obj] = obj.Text end
											spoofSetting = true ; obj.Text = SPOOF_FAKE_DISPLAY ; spoofSetting = false
										end
									end))
								end
							end
					end))
				end
				for _, obj in workspace:QueryDescendants("BillboardGui") do
					spoofBB(obj)
				end
			table.insert(spoofConns, workspace.DescendantAdded:Connect(function(obj)
				if not spoofActive then return end
				if obj:IsA("BillboardGui") then task.wait(0.3) ; spoofBB(obj) end
			end))
		end)

	end

	local function disableSpoof()
		if not spoofActive then return end
		spoofActive = false
		for _, cn in spoofConns do pcall(function() cn:Disconnect() end) end
		spoofConns = {}

		local rDisp = _nvL.lp.DisplayName

		for obj, originalText in spoofOriginalText do
			pcall(function()
				if obj and obj.Parent and (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
					obj.Text = originalText
				end
			end)
		end
		spoofOriginalText = {}

		pcall(function()
			if _nvL.lp.Character then
				local hum = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum.DisplayName = rDisp end
			end
		end)

		end
		_G._nv_enableSpoof = enableSpoof
		_G._nv_disableSpoof = disableSpoof
		_G._nv_spoof_name = _nvL.spoofFakeName
		_G._nv_spoof_display = _nvL.spoofFakeDisplay
		_G._nv_spoof_verified = _nvL.spoofVerified
		if _nvL.spoofEnabled or _nvL.spoofVerified then task.defer(enableSpoof) end


	local cmdReg = {}
	local _cmdCats = {
		fly="character",       unfly="character",
		char="character",      unchar="character",
		zip="character",
		superfly="character",  unsuperfly="character",
		hatfly="character",    unhatfly="character",
		togglefly="character",
		helicopter="troll",    unhelicopter="troll",
		noclip="character",    unnoclip="character",  clip="character",
		infjump="character",   uninfjump="character",
		stationarywalk="character", unstationarywalk="character",
		invisible="character", fakelag="character",
		radar="exploit", unradar="exploit",
		player="misc",
		swim="character",      unswim="character",
		fling="troll",         unfling="troll",
		antifling="character", unantifling="character",
		sitwalk="character",   unsitwalk="character",
		creepywalk="troll",   uncreepywalk="troll",
		spasm="character",     unspasm="character",
		sexyflip="character",
		speed="character",     jump="character",       jumppower="character",
		fov="character",       reset="character",
		wear="character",      unwear="character",     clearwearing="character",
		jerk="character",      lookat="character",
		platform="character",  removebaseplate="character",
		ugcemotes="character", ugc2="character", friends="character", copyemote="character",
		automate="misc",
		infbaseplate="misc",
		ftp="movement",        unftp="movement",
		tweengoto="movement",  tweenspeed="movement",
		clicktp="movement",    unclicktp="movement",
		autojump="character",  unautojump="character",
		lay="character",       refresh="character",
		norotate="character",  unnorotate="character",
		animspeed="character", unanimspeed="character",
		spawnpoint="character", nospawnpoint="character",
		antivoid="character",  unantivoid="character",
		anchor="character",    unanchor="character",
		trip="character",      maxslope="character",
		firstperson="character", thirdperson="character",
		hitbox="exploit",      unhitbox="exploit",
		tptool="movement",     untptool="movement",
		freecam="misc",        unfreecam="misc",
		freecamspeed="misc",   fcspeed="misc",
		["goto"]="movement",       spectate="movement",    unspectate="movement",
		walkto="movement",     unwalkto="movement",    unfollow="movement",
		pathfind="movement",   unpathfind="movement",
		orbit="movement",      unorbit="movement",
		rejoin="movement",     serverhop="movement",   join="movement",
		setwaypoint="movement",  gotowaypoint="movement",
		deletewaypoint="movement", clearwaypoints="movement",
		waypoints="movement",  waypointtool="movement",
		fcgoto="misc",
		facebang="troll",      unfacebang="troll",
		facebang2="troll",     unfacebang2="troll",
		bang="troll",          bang2="troll",         unbang2="troll",
		headsit="troll",       unheadsit="troll",
		headsit2="troll",      unheadsit2="troll",
		shouldersit="troll",   unshouldersit="troll",
		shouldersit2="troll",  unshouldersit2="troll",
		backpack="troll",      unbackpack="troll",
		backpack2="troll",     unbackpack2="troll",
		carpet="troll",        uncarpet="troll",
		stalk="troll",         unstalk="troll",
		hide="troll",          unhide="troll",
		chatedit="misc",
		mute="misc",           unmute="misc",
		mutevc="misc",         unmutevc="misc",
		muteallvc="misc",      unmuteallvc="misc",
		listen="misc",         unlisten="misc",
		vcbooster="misc",      unvcbooster="misc",
		adonisbypass="exploit",
		esp="exploit",
		dex="exploit",         remotespy="exploit",    iy="exploit",
		cobalt="exploit",
		aimbot="exploit",
		console="misc",        generate="misc",        jobid="misc",
		discord="misc",        friend="misc",           unfriend="misc",
		inspect="misc",        copyuser="misc",
		fakeout="troll",
		annoy="troll",         unannoy="troll",
		stare="troll",         unstare="troll",
		starenear="troll",     unstarenear="troll",
		headstand="troll",     unheadstand="troll",
		headstand2="troll",    unheadstand2="troll",
		asseat="troll",        unasseat="troll",
		asseat2="troll",       unasseat2="troll",
		touchfling="troll",
		vcbypasser="exploit",
		vcb2="exploit",
		naturaldisastergodmode="exploit",
		reanim="character",    rewind="character",
		loopws="character",    unloopws="character",
		loopjp="character",    unloopjp="character",
		antiafk="misc",        unantiafk="misc",
		shaders="misc",        unshaders="misc",
		xnotify="misc",
		shlowest="misc",       shmost="misc",
		chat="misc",
		findfriendgroups="misc",
		gamepass="exploit",
		bind="misc", unbind="misc", binds="misc", autoexecute="misc",
		loopfling="troll",     unloopfling="troll",
		naked="character",
		npc="character",       unnpc="character",    stopnpc="character",
		raknet="exploit",
		timestop="troll",      untimestop="troll",
		xray="exploit",        unxray="exploit",
		walltp="character",    unwalltp="character",
		suck="troll",          unsuck="troll",
		spin="character",      unspin="character",
		hamster="character",   unhamster="character",
		gravity="misc",        nogravity="misc",       resetgravity="misc",
		ping="misc",           fps="misc",
		freeze="character",    unfreeze="character",
		age="misc",            volume="misc",
		shiftlock="character",
		unlockcam="misc",      ununlockcam="misc",
		plastic="misc",        unplastic="misc",
		untexturebp="misc",    texturebp="misc",
		disablesit="character",enablesit="character",
		fullbright="misc",     nofullbright="misc",
		antilag="misc",        unantilag="misc",
		nolights="misc",       lights="misc",
		disableanims="character", enableanims="character",
		hipheight="character",
		whisper="misc",
		time="misc",           day="misc",             night="misc",
		anim="character",      stopanim="character",
		sit="character",
		drift="character",     undrift="character",
		delete="troll",        recover="troll",
		loopdelete="troll",    unloopdelete="troll",
		attach="troll",        unattach="troll",
		nohats="character",    hats="character",
		drophats="character",
		serverinfo="misc",     position="misc",       copycoords="misc",
		light="misc",          unlight="misc",
		respawn="character",
		nilchar="troll",       unnilchar="troll",
		fireproximityprompts="exploit", fireproximitypromptsfind="exploit",
		noproximitypromptlimits="exploit", instantproximityprompts="exploit",
		uninstantproximityprompts="exploit",
		disableproximityprompts="exploit", enableproximityprompts="exploit",
		fireclickdetectors="exploit",
		droptools="misc",      equiptools="misc",      unequiptools="misc",
		grabtools="misc",      autograbtools="misc",   unautograbtools="misc",
		btools="misc",
		reach="exploit",       unreach="exploit",
		noeffect="misc",       loopnoeffect="misc",    unloopnoeffect="misc",
		nofog="misc",          loopnofog="misc",       unloopnofog="misc",
		gamma="misc",          loopgamma="misc",       unloopgamma="misc",
		brightness="misc",     loopbrightness="misc",  unloopbrightness="misc",
		globalshadows="misc",  unglobalshadows="misc",
		skybox="misc",         unskybox="misc",
		copyname="misc",       copyid="misc",
		switchteam="misc",
		nosales="misc",
		inviscam="misc",       uninviscam="misc",
		antisit="character",   unantisit="character",
		antikick="exploit",    unantikick="exploit",
		antiteleport="exploit",unantiteleport="exploit",
		maxzoom="misc",
		float="movement",      unfloat="movement",
		nojumpcooldown="movement", unnojumpcooldown="movement",
		airwalk="movement",    unairwalk="movement",
		disablebinds="misc",   enablebinds="misc",
		profile="misc",        clearsettings="misc", clearprofiles="misc",
	}
	local function reg(name, desc, args, aliases, fn)
		if type(aliases) == "function" then fn = aliases  aliases = {} end
		cmdReg[#cmdReg+1] = {name=name, desc=desc, args=args, exec=fn, cat=_cmdCats[name] or "misc", aliases=aliases or {}}
	end

	local function findPlayers(q)
		if not q or q == "" then return {} end
		if q == "me" or q == "." then return {_nvL.lp} end
		if q == "all" then return players:GetPlayers() end
		if q == "others" then
			local o = {}  for _, p in players:GetPlayers() do if p ~= _nvL.lp then o[#o+1] = p end end
			return o
		end

		local out = {}  q = q:lower()
		for _, p in players:GetPlayers() do
			if p.Name:lower() == q or p.DisplayName:lower() == q then
				return {p}
			end
		end
		for _, p in players:GetPlayers() do
			if p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q then
				out[#out+1] = p
			end
		end
		if #out == 0 then
			for _, p in players:GetPlayers() do
				if p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true) then
					out[#out+1] = p
				end
			end
		end
		return out
	end

	;(function()
	local cmdStart = #cmdReg + 1
	require("../commands/runner")({
		_nvL = _nvL,
		_nv_profileStore = _nv_profileStore,
		_nv_safety = _nv_safety,
		cmdReg = cmdReg,
		reg = reg,
		saveAutoExec = saveAutoExec,
		saveBinds = saveBinds,
		saveSettings = saveSettings,
		startSpatialShield = startSpatialShield,
		stopSpatialShield = stopSpatialShield,
	})
	require("../commands/targets")({
		C = C,
		_cs = _cs,
		_nvClear = _nvClear,
		_nvL = _nvL,
		_nvN = _nvN,
		_nv_env = _nv_env,
		_request = _request,
		_safeHttpGet = _safeHttpGet,
		_safeLoadstring = _safeLoadstring,
		createInstance = createInstance,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		hiddenMap = hiddenMap,
		makeFloatingPanel = makeFloatingPanel,
		makePanelTitleBar = makePanelTitleBar,
		players = players,
		reg = reg,
		runService = runService,
		screen = screen,
		teleportService = teleportService,
		tween = tween,
	})
	local listPanel = require("../ui/listPanel")({
		C = C,
		_cs = _cs,
		createInstance = createInstance,
		makeFloatingPanel = makeFloatingPanel,
		makePanelTitleBar = makePanelTitleBar,
	})
	require("../commands/movement")({
		C = C,
		_cs = _cs,
		_nvL = _nvL,
		_orbs = _orbs,
		createInstance = createInstance,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		listPanel = listPanel,
		mouse = mouse,
		reg = reg,
		runService = runService,
		spec = spec,
		stopOrbit = stopOrbit,
		userInputService = userInputService,
	})
	require("../commands/character")({
		_cs = _cs,
		_isMobile = _isMobile,
		_mv = _mv,
		_nvL = _nvL,
		_nvN = _nvN,
		_safeHttpGet = _safeHttpGet,
		_safeLoadstring = _safeLoadstring,
		createInstance = createInstance,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		makeFloatingPanel = makeFloatingPanel,
		makePanelTitleBar = makePanelTitleBar,
		players = players,
		reg = reg,
		runService = runService,
		userInputService = userInputService,
	})
	require("../commands/troll")({
		C = C,
		_cs = _cs,
		_nvL = _nvL,
		_nvN = _nvN,
		createInstance = createInstance,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		players = players,
		reg = reg,
		runService = runService,
		tween = tween,
		userInputService = userInputService,
	})
	require("../commands/exploit")({
		_cs = _cs,
		_nvL = _nvL,
		_nvN = _nvN,
		_safeHttpGet = _safeHttpGet,
		_safeLoadstring = _safeLoadstring,
		reg = reg,
		runService = runService,
	})
	require("../commands/misc")({
		C = C,
		_cs = _cs,
		_nvL = _nvL,
		_nv_profileStore = _nv_profileStore,
		createInstance = createInstance,
		findPlayers = findPlayers,
		font = font,
		getRootPart = getRootPart,
		makeFloatingPanel = makeFloatingPanel,
		makePanelTitleBar = makePanelTitleBar,
		players = players,
		reg = reg,
		runService = runService,
		saveAutoExec = saveAutoExec,
		saveSettings = saveSettings,
		tween = tween,
		tweenService = tweenService,
	})
	require("../commands/antilag")({
		_nvL = _nvL,
		reg = reg,
	})
	require("../commands/body")({
		_cs = _cs,
		_nvL = _nvL,
		cmdReg = cmdReg,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		players = players,
		reg = reg,
		runService = runService,
		userInputService = userInputService,
	})
	require("../commands/world")({
		C = C,
		_nvL = _nvL,
		cmdReg = cmdReg,
		createInstance = createInstance,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		mouse = mouse,
		players = players,
		reg = reg,
		runService = runService,
		screen = screen,
		userInputService = userInputService,
	})
	require("../commands/server")({
		_nvL = _nvL,
		_request = _request,
		cmdReg = cmdReg,
		findPlayers = findPlayers,
		players = players,
		reg = reg,
		runService = runService,
		teleportService = teleportService,
	})
	require("../commands/fun")({
		C = C,
		_nvL = _nvL,
		cmdReg = cmdReg,
		createInstance = createInstance,
		getRootPart = getRootPart,
		reg = reg,
		runService = runService,
	})
	require("../commands/view")({
		_cs = _cs,
		_nvL = _nvL,
		cmdReg = cmdReg,
		createInstance = createInstance,
		getRootPart = getRootPart,
		makeFloatingPanel = makeFloatingPanel,
		makePanelTitleBar = makePanelTitleBar,
		players = players,
		reg = reg,
		runService = runService,
		userInputService = userInputService,
	})
	require("../commands/objects")({
		_nvL = _nvL,
		_request = _request,
		cmdReg = cmdReg,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		listPanel = listPanel,
		players = players,
		reg = reg,
		runService = runService,
	})
	require("../commands/utility")({
		C = C,
		_cs = _cs,
		_nvL = _nvL,
		cmdReg = cmdReg,
		createInstance = createInstance,
		listPanel = listPanel,
		makeFloatingPanel = makeFloatingPanel,
		makePanelTitleBar = makePanelTitleBar,
		reg = reg,
		teleportService = teleportService,
	})
	require("../commands/extras")({
		_nvL = _nvL,
		_request = _request,
		cmdReg = cmdReg,
		findPlayers = findPlayers,
		getRootPart = getRootPart,
		listPanel = listPanel,
		players = players,
		reg = reg,
		runService = runService,
		userInputService = userInputService,
	})
	require("../commands/finalize")({
		_nv_prof = _G._nv_profileRuntime,
		cmdReg = cmdReg,
	})
	do
		local rank = {}
		for i, name in string.split("disablebinds enablebinds copyemote fly zip unfly superfly unsuperfly hatfly unhatfly flyspeed togglefly helicopter unhelicopter wheelctrl unwheelctrl noclip unnoclip togglenoclip infjump uninfjump stationarywalk unstationarywalk chatedit invisible uninvisible fakelag unfakelag player radar unradar swim unswim fling unfling antifling unantifling ftp unftp tptool untptool sitwalk unsitwalk creepywalk uncreepywalk spasm unspasm sexyflip freecam unfreecam facebang unfacebang facebang2 unfacebang2 bang bang2 unbang2 speed jump fov char unchar goto setwaypoint gotowaypoint deletewaypoint clearwaypoints waypoints waypointtool headsit unheadsit headsit2 unheadsit2 backpack unbackpack backpack2 unbackpack2 shouldersit unshouldersit shouldersit2 unshouldersit2 carpet uncarpet stalk unstalk orbit unorbit walkto unwalkto pathfind unpathfind spectate unspectate friend unfriend inspect hide unhide mute unmute copyuser fcgoto rejoin serverhop platform reset console dex remotespy iy adonisbypass esp unesp aimbot unaimbot jerk wear unwear clearwearing clip unfollow join discord xnotify generate jobid muteallvc unmuteallvc listen unlisten vcbooster unvcbooster freecamspeed fcspeed infbaseplate removebaseplate ugc friends automate ugc2 animbundle stare unstare starenear unstarenear headstand unheadstand headstand2 unheadstand2 asseat unasseat asseat2 unasseat2 antiafk unantiafk fakeout annoy unannoy loopws unloopws loopjp unloopjp shaders unshaders cobalt naturaldisastergodmode vcbypasser vcb2 reanim touchfling untouchfling rewind unrewind shmost shlowest findfriendgroups gravity nogravity resetgravity ping fps freeze unfreeze age volume unlockcam ununlockcam shiftlock plastic unplastic untexturebp texturebp disablesit enablesit fullbright nofullbright nolights lights disableanims enableanims hipheight whisper viewpart unviewpart fireproximityprompts fireproximitypromptsfind noproximitypromptlimits instantproximityprompts uninstantproximityprompts disableproximityprompts enableproximityprompts fireclickdetectors droptools equiptools unequiptools grabtools autograbtools unautograbtools btools reach unreach noeffect loopnoeffect unloopnoeffect nofog loopnofog unloopnofog gamma loopgamma unloopgamma brightness loopbrightness unloopbrightness globalshadows unglobalshadows skybox unskybox copyname copyid switchteam nosales inviscam uninviscam antisit unantisit antikick unantikick antiteleport unantiteleport maxzoom float unfloat togglefloat nojumpcooldown unnojumpcooldown airwalk unairwalk time day night anim stopanim sit drift undrift delete recover loopdelete unloopdelete attach unattach nohats hats drophats serverinfo position copycoords light unlight respawn nilchar unnilchar r clearsettings clearprofiles profile autoexecute loopfling unloopfling naked firework npc unnpc stopnpc raknet unraknet timestop untimestop xray unxray walltp unwalltp suck unsuck spin unspin hamster unhamster clickfling unclickfling chatmute unchatmute hoverinventory unhoverinventory", " ") do rank[name] = i end
		local moved = table.move(cmdReg, cmdStart, #cmdReg, 1, {})
		table.sort(moved, function(a, b) return (rank[a.name] or 0) < (rank[b.name] or 0) end)
		table.move(moved, 1, #moved, cmdStart, cmdReg)
	end
	end)()

	local inputCard = createInstance("Frame", {
		Parent = panel,
		Name = "CommandSearch",
		Position = UDim2.fromOffset(2,78),
		Size = UDim2.new(1,-4,0,38),
		BackgroundColor3 = Color3.new(1,1,1),
		BackgroundTransparency = .84,
		BorderSizePixel = 0,
		ZIndex = 15,
	})
	createInstance("UICorner", { Parent = inputCard, CornerRadius = UDim.new(0,10) })
	local searchGradient = createInstance("UIGradient", { Parent = inputCard, Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(50,50,50),Color3.fromRGB(35,35,35)) })
	local icStroke = createInstance("UIStroke", { Parent = inputCard, Color = C.STROKE, Transparency = .75 })
	local inputBox = createInstance("TextBox", {
		Parent = inputCard,
		Name = "CommandSearchInput",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12,8),
		Size = UDim2.new(1,-24,0,22),
		BorderSizePixel = 0,
		TextWrapped = false,
		TextScaled = false,
		MultiLine = false,
		ClipsDescendants = true,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextColor3 = C.TEXT,
		PlaceholderColor3 = C.SUB,
		PlaceholderText = "Search commands",
		Text = "",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.None,
		ZIndex = 16,
	})
	_G._nv_pageSearch(inputCard,inputBox)
	do
		local pill = inputCard:FindFirstChildOfClass("UICorner")
		if pill then pill.CornerRadius = UDim.new(1, 0) end
		local img = _G._nv_fluentIcon and _G._nv_fluentIcon("search") or ""
		if img ~= "" then
			local glass = createInstance("ImageLabel", {
				Parent = inputCard,
				Name = "SearchIcon",
				BackgroundTransparency = 1,
				ImageColor3 = C.DIM,
				AnchorPoint = Vector2.new(0, .5),
				Position = UDim2.new(0, 14, .5, 0),
				Size = UDim2.fromOffset(16, 16),
				ZIndex = 17,
			})
			_G._nv_setIcon(glass, "search")
			inputBox.Position = UDim2.new(0, 38, inputBox.Position.Y.Scale, inputBox.Position.Y.Offset)
			inputBox.Size = UDim2.new(1, -52, inputBox.Size.Y.Scale, inputBox.Size.Y.Offset)
		end
	end

	local selectedCat = nil
	local updateAC

	local function reloadCustomCmds()
		for i = #cmdReg, 1, -1 do
			if cmdReg[i].cat == "custom" then table.remove(cmdReg, i) end
		end
		pcall(function()
			if isfolder and makefolder and listfiles and readfile then
				if not isfolder("Yunk")         then makefolder("Yunk")         end
				if not isfolder("Yunk/Scripts") then makefolder("Yunk/Scripts") end
				local files = listfiles("Yunk/Scripts")
				if files then
					for _, path in files do
						if path:match("%.lua$") or path:match("%.txt$") then
							local cmdName = path:match("([^/%\\]+)%.[^%.]+$") or path
							local ok, src = pcall(readfile, path)
							if ok and src and src ~= "" then
								local capturedSrc = src
								cmdReg[#cmdReg+1] = {
									name = cmdName,
									desc = "Custom script",
									args = "",
									cat = "custom",
									exec = function()
										local fn, err = _safeLoadstring(capturedSrc)
										if fn then pcall(fn)
										else _nvL.notify("Custom", tostring(err):sub(1, 80)) end
									end,
								}
							end
						end
					end
				end
			end
		end)
		sg:SetAttribute("CommandCount", #cmdReg)
		commandCountBadge.Text = tostring(#cmdReg) .. " commands"
	end

	local catDefs = {
		{ id=nil,         label="All",       icon="apps"   },
		{ id="favs",      label="Favorites", icon="star"   },
		{ id="toggles",   label="Toggles",   icon="toggle" },
		{ id="character", label="Character", icon="person" },
		{ id="movement",  label="Movement",  icon="run"    },
		{ id="troll",     label="Troll",     icon="laugh"  },
		{ id="exploit",   label="Exploit",   icon="flash"  },
		{ id="misc",      label="Misc",      icon="more"   },
		{ id="custom",    label="Custom",    icon="code"   },
		{ id="plugins",   label="Plugins",   icon="puzzle" },
	}

	local catPillBtns={}
	local catCountLbls={}
	local categoryList = createInstance("Frame", {
		Parent = panel,
		Name = "CommandCategories",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(2,124),
		Size = UDim2.new(0,122,1,-126),
		BackgroundColor3 = Color3.new(1,1,1),
		BackgroundTransparency = .955,
		ZIndex = 13,
	})
	createInstance("UICorner", { Parent = categoryList, CornerRadius = UDim.new(0,14) })
	do
		local edge = createInstance("UIStroke", { Parent = categoryList, Color = Color3.new(1,1,1), Transparency = .93, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	end
	local catGlide = createInstance("Frame", { Parent = categoryList, Name = "Glide", BackgroundColor3 = Color3.new(1,1,1), BackgroundTransparency = .9, BorderSizePixel = 0, ZIndex = 14 })
	createInstance("UICorner", { Parent = catGlide, CornerRadius = UDim.new(0,8) })
	local catSettle=TweenInfo.new(.3,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	local catSpring=TweenInfo.new(.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
	local catPainted=false
	local function refreshPills()
		for _,button in catPillBtns do
			local selected=button:GetAttribute("catId")==tostring(selectedCat)
			button:SetAttribute("Selected",selected)
			local label,icon=button:FindFirstChild("Label"),button:FindFirstChild("Icon")
			if label then tween(label,catSettle,{TextTransparency=selected and 0 or .38})end
			if icon then tween(icon,catSettle,{ImageTransparency=selected and 0 or .5})end
			if selected then
				if catPainted then tween(catGlide,catSpring,{Position=button.Position,Size=button.Size})
				else catGlide.Position=button.Position;catGlide.Size=button.Size end
			end
		end
		catPainted=true
	end
	for i,def in catDefs do
		local button = createInstance("TextButton", {
			Parent = categoryList,
			Name = "Category_"..def.label,
			Text = "",
			Position = UDim2.fromOffset(5,5+(i-1)*24),
			Size = UDim2.new(1,-10,0,22),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			ZIndex = 15,
		})
		button:SetAttribute("catId",tostring(def.id))
		local img=_G._nv_fluentIcon and _G._nv_fluentIcon(def.icon)or""
		local labelX=9
		if img~=""then
			local icon = createInstance("ImageLabel", {
				Parent = button,
				Name = "Icon",
				BackgroundTransparency = 1,
				ImageColor3 = Color3.new(1,1,1),
				AnchorPoint = Vector2.new(0,.5),
				Position = UDim2.new(0,8,.5,0),
				Size = UDim2.fromOffset(13,13),
				ZIndex = 16,
			})
			_G._nv_setIcon(icon,def.icon)
			labelX=28
		end
		local label = createInstance("TextLabel", {
			Parent = button,
			Name = "Label",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(labelX,0),
			Size = UDim2.new(1,-(labelX+28),1,0),
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextColor3 = C.TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})label.Text=def.label;label.ZIndex=16
		local count = createInstance("TextLabel", {
			Parent = button,
			Name = "Count",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1,0),
			Position = UDim2.new(1,-7,0,0),
			Size = UDim2.new(0,26,1,0),
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = C.DIM,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "",
			ZIndex = 16,
		})
		catCountLbls[tostring(def.id or "all")]=count
		button.Activated:Connect(function()
			if def.id=="custom"then reloadCustomCmds()end
			selectedCat=def.id;refreshPills()
			scroll.CanvasPosition=Vector2.zero
			if updateAC then updateAC(inputBox.Text)end
			if _G._nv_reveal then _G._nv_reveal(scroll.Parent,0,0)end
		end)
		button.MouseEnter:Connect(function()if not button:GetAttribute("Selected")then tween(label,catSettle,{TextTransparency=.1})end end)
		button.MouseLeave:Connect(function()if not button:GetAttribute("Selected")then tween(label,catSettle,{TextTransparency=.38})end end)
		if _G._nv_pressable then _G._nv_pressable(button,.95)end
		catPillBtns[i]=button
	end
	refreshPills()

	local pinnedCmds = _G._nv_pinnedCmds or {} _G._nv_pinnedCmds = pinnedCmds
	local PIN_SECTION_H = 24
	local FEATURED_CMD_KEYS = { "reanim", "togglefly", "walkspeed", "stationarywalk", "vcbooster", "chatedit", "vcbypasser" }
	local PINNED_BG = Color3.fromRGB(88, 75, 10)

	pcall(function()
		local path = "Yunk/pinned_cmds.json"
		if isfile and isfile(path) then
			local hs = game:GetService("HttpService")
			local ok, data = pcall(hs.JSONDecode, hs, readfile(path))
			if ok and type(data) == "table" then
				for _, v in data do pinnedCmds[v] = true end
			end
		end
	end)

	local function savePinnedCmds()
		pcall(function()
			local hs = game:GetService("HttpService")
			local path = "Yunk/pinned_cmds.json"
			if not isfolder("Yunk") then makefolder("Yunk") end
			local arr = {}
			for k in pinnedCmds do arr[#arr+1] = k end
			writefile(path, hs:JSONEncode(arr))
		end)
	end

	local AC_ROW_H = 54
	local MAX_AC = 100
	local acCard = createInstance("Frame", {
		Parent = scroll,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = .955,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 1, 0, 1),
		Size = UDim2.new(1, -2, 0, 0),
		ZIndex = 12,
		Visible = false,
	})
	createInstance("UICorner", { Parent = acCard, CornerRadius = UDim.new(0, 14) })
	do
		local edge = createInstance("UIStroke", { Parent = acCard, Color = Color3.new(1, 1, 1), Transparency = .93, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	end

	local function _isHiddenUndoCmd(name)
		if name == "unlockcam" then return false end
		return type(name) == "string" and name:sub(1, 2) == "un"
	end

	local function cmdNeedsTypedArg(c)
		local a = type(c) == "table" and type(c.args) == "string" and c.args or ""
		if a == "" then return false end
		if a:find("<p>", 1, true) then return true end
		if a:find("<t>", 1, true) then return true end
		if a:find("<n>", 1, true) and c.name ~= "fly" then return true end
		return false
	end

	local inlineToggleDeny = {
		antikick = true,
		texturebp = true, untexturebp = true,
		tptool = true, jerk = true, wear = true, copyemote = true,
		gravity = true, volume = true, skybox = true,
		gamepass = true, chat = true, ugc = true, ugc2 = true,
		friends = true, automate = true, animbundle = true, reanim = true,
		vcbypasser = true, chatedit = true, serverhop = true,
		facebang = true, facebang2 = true, bang = true, bang2 = true, player = true,
		speed = true, jump = true, fov = true, hipheight = true,
		flyspeed = true, time = true, anim = true,
	}

	local function cmdHasInlineToggle(c)
		if type(_G._nvCmdIsToggle) == "function" then
			return _G._nvCmdIsToggle(c)
		end
		if not c or type(c.name) ~= "string" then return false end
		if inlineToggleDeny[c.name] then return false end
		if _isHiddenUndoCmd(c.name) then return false end
		if cmdNeedsTypedArg(c) then return false end
		local prof = _G._nv_profileRuntime
		local inv = prof and prof.getInverse and prof:getInverse(c.name)
		if type(inv) ~= "string" or inv == "" then return false end
		local skip = _G._nvSkipPanel
		if skip and skip[c.name] then
			if c.name == "unlockcam" then return true end
			if not (_G._nvPanelEnable and _G._nvPanelEnable[c.name]) then
				return false
			end
		end
		return true
	end

	local featuredHeader = createInstance("Frame", {
		Parent = acCard,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, PIN_SECTION_H),
		ZIndex = 13,
		Visible = false,
	})

	local featuredHeaderIcon = createInstance("ImageLabel", {
		Parent = featuredHeader,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.new(0, 14, 0, 14),
		Icon = "code",
		ImageColor3 = C.SUB,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 14,
	})

	local featuredHeaderLbl = createInstance("TextLabel", {
		Parent = featuredHeader,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 30, 0.5, 0),
		Size = UDim2.new(1, -30, 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = C.SUB,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "Featured",
		ZIndex = 14,
	})

	local pinnedHeader = createInstance("Frame", {
		Parent = acCard,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, PIN_SECTION_H),
		ZIndex = 13,
		Visible = false,
	})

	local pinnedHeaderIcon = createInstance("ImageLabel", {
		Parent = pinnedHeader,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.new(0, 12, 0, 12),
		Icon = "star",
		ImageColor3 = Color3.fromRGB(255, 190, 30),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 14,
	})

	local pinnedHeaderLbl = createInstance("TextLabel", {
		Parent = pinnedHeader,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 28, 0.5, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(220, 170, 30),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "Pinned",
		ZIndex = 14,
	})

	local allHeader = createInstance("Frame", {
		Parent = acCard,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, PIN_SECTION_H),
		ZIndex = 13,
		Visible = false,
	})

	local divLine = createInstance("Frame", {
		Parent = allHeader,
		BackgroundColor3 = C.DIV,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -20, 0, 1),
		Visible = false,
		ZIndex = 13,
	})

	local allHeaderLbl = createInstance("TextLabel", {
		Parent = allHeader,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.new(1, -10, 0, 14),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = C.DIM,
		TextTransparency = 0.3,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "All commands",
		ZIndex = 14,
	})

	local currentMatches = {}
	local acRowFrames = {}

	local function blinkRowCollapse(idx, onDone)
		local r = acRowFrames[idx]
		if not (r and r.row and r.row.Parent and r.row.Visible) then
			if onDone then onDone() end
			return
		end
		local row = r.row
		local fullSize = row.Size
		local fullPos = row.Position
		local centerY = fullPos.Y.Offset + math.floor(fullSize.Y.Offset / 2)

		tween(row, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Size = UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 0),
			Position = UDim2.new(fullPos.X.Scale, fullPos.X.Offset, 0, centerY),
		})
		task.delay(0.18, function()

			row.Position = fullPos
			if onDone then onDone() end
			tween(row, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = fullSize })
		end)
	end

	local function fadeRowIn(r)
		if not (r and r.row and r.row.Visible) then return end
		local IN = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		if r.nameLbl then r.nameLbl.TextTransparency = 1  tween(r.nameLbl, IN, { TextTransparency = 0 }) end
		if r.descLbl then r.descLbl.TextTransparency = 1  tween(r.descLbl, IN, { TextTransparency = 0 }) end
		if r.pinnedBg then
			r.pinnedBg.BackgroundColor3 = PINNED_BG
			r.pinnedBg.BackgroundTransparency = 1
			tween(r.pinnedBg, IN, { BackgroundTransparency = 0.82 })
		end
	end

	local function makeAcRow(i)
		local row = createInstance("Frame", {
			Parent = acCard,
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.new(1,1,1),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.new(0, 6, 0, (i-1)*AC_ROW_H),
			Size = UDim2.new(1, -12, 0, AC_ROW_H),
		})
		do
			local sep = createInstance("Frame", {
				Parent = row,
				Name = "Separator",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 8, 1, 0),
				Size = UDim2.new(1, -16, 0, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = .94,
				BorderSizePixel = 0,
				ZIndex = 14,
			})
		end
		row.Visible = false
		row.ZIndex = 13
		createInstance("UICorner", { Parent = row, CornerRadius = UDim.new(0, 10) })

		local pinnedBg = createInstance("Frame", {
			Parent = row,
			BackgroundColor3 = Color3.fromRGB(88, 75, 10),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Visible = false,
			ZIndex = 13,
		})
		createInstance("UICorner", { Parent = pinnedBg, CornerRadius = UDim.new(0, 10) })

		local nameLbl = createInstance("TextLabel", {
			Parent = row,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 5),
			Size = UDim2.new(1, -90, 0, 22),
			Font = Enum.Font.GothamMedium,
			TextScaled = false,
			RichText = false,
			TextStrokeTransparency = 1,
			TextSize = 14,
			TextColor3 = C.TEXT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 14,
		})
		do
			local rich = nameLbl:Clone()
			rich.Name = "NameRich" rich.RichText = true rich.Parent = row
			nameLbl.Visible = false
			local function esc(t) return (t:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
			local function sync()
				local text = nameLbl.Text
				local head, rest = text:match("^(%S+)%s+(.+)$")
				rich.Text = head and ("<b>" .. esc(head) .. '</b> <font color="#8C8C8C">' .. esc(rest) .. "</font>") or ("<b>" .. esc(text) .. "</b>")
			end
			nameLbl:GetPropertyChangedSignal("Text"):Connect(sync)
			nameLbl:GetPropertyChangedSignal("Size"):Connect(function() rich.Size = nameLbl.Size end)
			nameLbl:GetPropertyChangedSignal("TextTransparency"):Connect(function() rich.TextTransparency = nameLbl.TextTransparency end)
			sync()
		end

		local descLbl = createInstance("TextLabel", {
			Parent = row,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 28),
			TextWrapped = false,
			TextYAlignment = Enum.TextYAlignment.Top,
			Size = UDim2.new(1, -96, 0, 18),
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextColor3 = C.SUB,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 14,
		})

		local starBtn = createInstance("ImageButton", {
			Parent = row,
			Size = UDim2.new(0, 16, 0, 16),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -6, 0.5, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			ZIndex = 16,
			ImageColor3 = C.DIM,
			ImageTransparency = 0.4,
		})
		_G._nv_setIcon(starBtn, "star")

		local bindBadge

		local STAR_PAD = 8
		local STAR_SZ = 16
		local CTRL_GAP = 8
		local SWITCH_W = 56
		starBtn.Position = UDim2.new(1, -STAR_PAD, 0.5, 0)
		local switchRight = STAR_PAD + STAR_SZ + CTRL_GAP
		local bindWithTog = switchRight + SWITCH_W + CTRL_GAP
		local bindNoTog = STAR_PAD + STAR_SZ + CTRL_GAP
		local PANEL_W = 16 + CTRL_GAP
		local panelBtn = createInstance("ImageButton", {
			Parent = row,
			Name = "OpenPanel",
			Size = UDim2.fromOffset(16, 16),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Visible = false,
			ZIndex = 16,
			ImageColor3 = C.TEXT,
			ImageTransparency = 0.15,
		})
		_G._nv_setIcon(panelBtn, "settings")
		local setTogVisual, togTrack = _nvMakeSliderSwitch(row, false, 16, {
			position = UDim2.new(1, -switchRight, 0.5, 0),
		})
		togTrack.Visible = false
		local togBtn = createInstance("TextButton", { Parent = togTrack, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 18 })
		local togBusy = false
		local lastTogCmd
		local function cmdIsActive(name)
			local prof = _G._nv_profileRuntime
			return prof and prof.activeArgs and prof.activeArgs[name] ~= nil
		end
		local function bindToggle(m)
			local cname = m and (m.cmdName or (m.fill and m.fill:match("^(%S+)") or m.fill)) or ""
			local show = false
			if type(_G._nvCmdIsToggle) == "function" then
				show = _G._nvCmdIsToggle(cname)
			else
				local prof = _G._nv_profileRuntime
				local c = prof and prof.find and prof:find(cname) or nil
				show = cmdHasInlineToggle(c)
			end
			local on = cmdIsActive(cname)
			local animate = togTrack.Visible and lastTogCmd == cname
			local hasPanel = _G._nvCmdPanels and _G._nvCmdPanels[cname] ~= nil
			local base = show and bindWithTog or bindNoTog
			local extra = hasPanel and PANEL_W or 0
			togTrack.Visible = show
			panelBtn.Visible = hasPanel
			panelBtn.Position = UDim2.new(1, -base, 0.5, 0)
			bindBadge.Position = UDim2.new(1, -(base + extra), 0.5, 0)
			nameLbl.Size = UDim2.new(1, -(base + extra + 64), 0, 22)
			descLbl.Size = UDim2.new(1, -(base + extra + 64), 0, 18)
			if show then
				setTogVisual(on, animate)
				lastTogCmd = cname
			else
				lastTogCmd = nil
			end
		end
		local function syncToggle()
			local m = currentMatches[i]
			if m then bindToggle(m) end
		end
		do
			local idx = i
			panelBtn.MouseButton1Click:Connect(function()
				if _nvL.keybindListening then return end
				local m = currentMatches[idx]
				if not m then return end
				local cname = m.cmdName or (m.fill:match("^(%S+)") or m.fill)
				local open = _G._nvCmdPanels and _G._nvCmdPanels[cname]
				if open then pcall(open) end
			end)
		end
		do
			local idx = i
			togBtn.MouseButton1Click:Connect(function()
				if togBusy or _nvL.keybindListening then return end
				local m = currentMatches[idx]
				if not m then return end
				local cname = m.cmdName or (m.fill:match("^(%S+)") or m.fill)
				if type(_G._nvToggleCmd) ~= "function" then return end
				togBusy = true
				local turnOn = not cmdIsActive(cname)
				lastTogCmd = cname
				setTogVisual(turnOn, true)
				pcall(_G._nvToggleCmd, cname)
				togBusy = false
			end)
		end

		local function refreshStarVisual(cmdName)
			if pinnedCmds[cmdName] then
				tween(starBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
					ImageColor3 = Color3.fromRGB(255, 200, 40),
					ImageTransparency = 0,
				})
				pinnedBg.BackgroundColor3 = PINNED_BG
				tween(pinnedBg, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
					BackgroundTransparency = 0.82,
				})
			else
				tween(starBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
					ImageColor3 = C.DIM,
					ImageTransparency = 0.4,
				})
				tween(pinnedBg, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
					BackgroundTransparency = 1,
				})
			end
		end

		do
			local idx = i
			starBtn.MouseButton1Click:Connect(function()
				local m = currentMatches[idx]
				if not m then return end
				local cmdName = m.fill:match("^(%S+)") or m.fill
				if pinnedCmds[cmdName] then
					pinnedCmds[cmdName] = nil
					savePinnedCmds()
					updateAC(inputBox.Text)
				else
					blinkRowCollapse(idx, function()
						pinnedCmds[cmdName] = true
						savePinnedCmds()
						updateAC(inputBox.Text, true)
						for i2 = 1, MAX_AC do
							local mm = currentMatches[i2]
							local mn = mm and (mm.cmdName or (mm.fill:match("^(%S+)") or mm.fill))
							if mn == cmdName then
								fadeRowIn(acRowFrames[i2])
								break
							end
						end
					end)
				end
			end)
		end

		local hitbox = createInstance("TextButton", { Parent = row, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 14 })
		hitbox.MouseEnter:Connect(function()
			sfx.hover()
			tween(row, TweenInfo.new(0.12, Enum.EasingStyle.Quint), {BackgroundTransparency = .955})
			local rf = acRowFrames[i]
			if rf and rf.bbShow then rf.bbShow() end
		end)
		hitbox.MouseLeave:Connect(function()
			tween(row, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {BackgroundTransparency = 1})
			local rf = acRowFrames[i]
			if rf and rf.bbHide then rf.bbHide() end
		end)
		do
			local idx = i
			hitbox.MouseButton1Click:Connect(function()
				local m = currentMatches[idx]
				if m then
					if m.fill:sub(-1) == " " then
						inputBox.Text = m.fill
						inputBox:CaptureFocus()
						task.defer(function()
							if inputBox and inputBox.Parent then
								inputBox.CursorPosition = #inputBox.Text + 1
							end
						end)
					else
						_nvL.execCmd(m.fill)
						inputBox.Text = ""
					end
				end
			end)
		end

		bindBadge = createInstance("Frame", {
			Parent = row,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -26, 0.5, 0),
			Size = UDim2.new(0, 50, 0, 22),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = .92,
			BorderSizePixel = 0,
			ZIndex = 15,
		})
		createInstance("UICorner", { Parent = bindBadge, CornerRadius = UDim.new(0, 7) })

		local bbLbl = createInstance("TextLabel", {
			Parent = bindBadge,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = C.SUB,
			Text = "+ Bind",
			ZIndex = 16,
		})

		local bbBtn = createInstance("TextButton", { Parent = bindBadge, Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "", ZIndex = 17 })

		local KEY_SHORT_B = {
			RightAlt="RAlt",LeftAlt="LAlt",RightControl="RCtrl",LeftControl="LCtrl",
			RightShift="RShift",LeftShift="LShift",Return="Enter",CapsLock="Caps",
			Space="Space",PageUp="PgUp",PageDown="PgDn",Insert="Ins",Delete="Del",
			F10="F10",F11="F11",F12="F12",
		}
		local function bbShort(k)
			if k:find("+", 1, true) and _G._nv_keyLabel then return _G._nv_keyLabel(k) end
			return KEY_SHORT_B[k] or (k:len() <= 5 and k or k:sub(1,4)..".")
		end

		local function bbRefreshText(cmdName)
			local bound = nil
			for k, v in _nvL._nv_binds do if v == cmdName then bound = k  break end end
			bbLbl.Text = bound and bbShort(bound) or "+ Bind"
			bbLbl.TextColor3 = bound and C.TEXT or C.SUB
		end

		local function bbShow()
		end
		local function bbHide()
			if _nvL.keybindListening then return end
		end

		do
			local idx = i
			bbBtn.MouseEnter:Connect(function()
				tween(bbLbl, TweenInfo.new(0.12), {TextColor3 = C.TEXT})
			end)
			bbBtn.MouseLeave:Connect(function()
				local m = currentMatches[idx]
				local cmdName = m and (m.fill:match("^(%S+)") or m.fill) or ""
				bbRefreshText(cmdName)
			end)
			bbBtn.MouseButton1Click:Connect(function()
				if _nvL.keybindListening then return end
				local m = currentMatches[idx]
				if not m then return end
				local cmdName = m.fill:match("^(%S+)") or m.fill
				if _G._nv_bindPrompt then
					local current
					for k, v in _nvL._nv_binds do if v == cmdName then current = k  break end end
					local shown = _G._nv_bindPrompt(cmdName, {
						current = current,
						saved = function() saveBinds(); bbRefreshText(cmdName) end,
						closed = function() bbRefreshText(cmdName) end,
					})
					if shown then return end
				end
				_nvL.keybindListening = true
				bbLbl.Text = "..."
				local conn
				conn = userInputService.InputBegan:Connect(function(input, gp)
					if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
					local kName = input.KeyCode.Name
					if kName == "Escape" then
						_nvL.keybindListening = false
						bbRefreshText(cmdName)
						conn:Disconnect() ; return
					end
					if kName == "Delete" or kName == "Backspace" then
						_nvL.keybindListening = false
						for k, v in _nvL._nv_binds do if v == cmdName then _nvL._nv_binds[k] = nil ; break end end
						saveBinds()
						bbRefreshText(cmdName)
						_nvL.notify("Binds", "cleared " .. cmdName)
						conn:Disconnect() ; return
					end
					if gp then return end
					_nvL.keybindListening = false
					_nvL._nv_binds[kName] = nil
					for k, v in _nvL._nv_binds do if v == cmdName then _nvL._nv_binds[k] = nil ; break end end
					_nvL._nv_binds[kName] = cmdName
					saveBinds()
					if _G._nv_haptic then _G._nv_haptic("success") end
					bbRefreshText(cmdName)
					_nvL.notify("Binds", kName .. " - " .. cmdName)
					conn:Disconnect()
				end)
			end)
		end

		acRowFrames[i] = {row=row, nameLbl=nameLbl, descLbl=descLbl, starBtn=starBtn, pinnedBg=pinnedBg, refreshStar=refreshStarVisual, bindBadge=bindBadge, bbShow=bbShow, bbHide=bbHide, bbRefreshText=bbRefreshText, bindToggle=bindToggle, syncToggle=syncToggle}
	end
	for i = 1, MAX_AC do
		makeAcRow(i)
	end

	_G._nv_syncCmdRowToggles = function()
		for i2 = 1, MAX_AC do
			local r = acRowFrames[i2]
			if r and r.syncToggle then r.syncToggle() end
		end
	end

	function updateAC(text, animated)
		local word1 = text:match("^(%S+)") or ""
		local hasSpace = text:find("%s") ~= nil
		local allMatches = {}

		if catCountLbls then
			local counts = {all = 0}
			for _, c in cmdReg do
				if not _isHiddenUndoCmd(c.name) then
					counts.all += 1
					counts[c.cat] = (counts[c.cat] or 0) + 1
					if pinnedCmds[c.name] then counts.favs = (counts.favs or 0) + 1 end
					if cmdHasInlineToggle(c) then counts.toggles = (counts.toggles or 0) + 1 end
				end
			end
			for id, lbl in catCountLbls do lbl.Text = tostring(counts[id] or 0) end
		end

		if hasSpace and word1 ~= "" then
			local cmd = word1:lower()
			local isPlayerCmd = false
			for _, c in cmdReg do
				if c.name == cmd and c.args:find("<p>") then isPlayerCmd = true  break end
			end
			if isPlayerCmd then
				local partial = text:match("%s+(%S*)$") or ""
				for _, p in players:GetPlayers() do
					local plo = partial:lower()
					if partial == ""
					or p.DisplayName:lower():find(plo, 1, true)
					or p.Name:lower():find(plo, 1, true) then
						allMatches[#allMatches+1] = {
							display = cmd .. " " .. p.DisplayName,
							desc = "@" .. p.Name,
							fill = cmd .. " " .. p.Name,
						}
					end
				end
			end
		else
			local q = word1:lower()
			for _, c in cmdReg do
				local _aliasHit = false
				for _, _al in c.aliases or {} do
					if _al:lower():find(q, 1, true) then _aliasHit = true  break end
				end
				if not _isHiddenUndoCmd(c.name)
				and (
					selectedCat == nil
					or (selectedCat == "favs" and pinnedCmds[c.name])
					or (selectedCat == "toggles" and cmdHasInlineToggle(c))
					or c.cat == selectedCat
				)
				and (q == ""
				or c.name:sub(1,#q) == q
				or c.name:find(q, 1, true)
				or _aliasHit
				or (c.desc and c.desc:lower():find(q, 1, true))) then
					local fill = c.args ~= "" and (c.name.." ") or c.name
					allMatches[#allMatches+1] = {display=c.name..(c.args ~= "" and (" "..c.args:gsub("<p>", "<player>"):gsub("<n>", "<number>"):gsub("<t>", "<text>")) or ""), desc=c.desc, fill=fill, cmdName=c.name}
				end
			end
		end

		local featuredRankOf = {}
		do
			local byKey = {}
			for _, c in cmdReg do
				byKey[c.name] = c
				for _, al in c.aliases or {} do
					byKey[tostring(al):lower()] = c
				end
			end
			for i, key in FEATURED_CMD_KEYS do
				local c = byKey[key] or byKey[tostring(key):lower()]
				if c and not featuredRankOf[c.name] then
					featuredRankOf[c.name] = i
				end
			end
		end

		local featuredMatches = {}
		local pinnedMatches = {}
		local unpinnedMatches = {}
		for _, m in allMatches do
			local cname = m.cmdName or (m.fill:match("^(%S+)") or m.fill)
			if featuredRankOf[cname] then
				featuredMatches[#featuredMatches+1] = m
			elseif pinnedCmds[cname] then
				pinnedMatches[#pinnedMatches+1] = m
			else
				unpinnedMatches[#unpinnedMatches+1] = m
			end
		end

		local function cmdSortKey(m)
			return (m.cmdName or m.fill:match("^(%S+)") or m.fill):lower()
		end
		table.sort(featuredMatches, function(a, b)
			local ca = a.cmdName or a.fill:match("^(%S+)") or a.fill
			local cb = b.cmdName or b.fill:match("^(%S+)") or b.fill
			return (featuredRankOf[ca] or 99) < (featuredRankOf[cb] or 99)
		end)
		table.sort(pinnedMatches,   function(a, b) return cmdSortKey(a) < cmdSortKey(b) end)
		table.sort(unpinnedMatches, function(a, b) return cmdSortKey(a) < cmdSortKey(b) end)

		local hasFeatured = #featuredMatches > 0
		local hasPinned = #pinnedMatches > 0
		local hasUnpinned = #unpinnedMatches > 0

		local orderedMatches = {}
		for _, m in featuredMatches do orderedMatches[#orderedMatches+1] = m end
		for _, m in pinnedMatches   do orderedMatches[#orderedMatches+1] = m end
		for _, m in unpinnedMatches do orderedMatches[#orderedMatches+1] = m end
		currentMatches = orderedMatches

		if #orderedMatches > MAX_AC then
			local previousMax = MAX_AC
			MAX_AC = #orderedMatches
			for i = previousMax + 1, MAX_AC do makeAcRow(i) end
		end

		local totalRows = math.min(#orderedMatches, MAX_AC)
		acCard.Visible = totalRows > 0 or hasPinned or hasFeatured

		local _posT = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		local function _place(inst, x, y, wasVis)
			if animated and wasVis then
				tween(inst, _posT, { Position = UDim2.new(0, x, 0, y) })
			else
				inst.Position = UDim2.new(0, x, 0, y)
			end
		end

		local yOff = 0

		if hasFeatured then
			local _wv = featuredHeader.Visible
			featuredHeader.Visible = true
			_place(featuredHeader, 0, yOff, _wv)
			yOff = yOff + PIN_SECTION_H
		else
			featuredHeader.Visible = false
		end

		local featuredCount = math.min(#featuredMatches, MAX_AC)
		for i2 = 1, featuredCount do
			local r = acRowFrames[i2]
			local m = orderedMatches[i2]
			local cname = m.cmdName or (m.fill:match("^(%S+)") or m.fill)
			local _wv = r.row.Visible
			r.row.Visible = true
			_place(r.row, 6, yOff, _wv)
			r.nameLbl.Text = m.display or ""
			r.descLbl.Text = m.desc    or ""
			if r.bbRefreshText then r.bbRefreshText(cname) end
			if r.bindToggle then r.bindToggle(m) end
			r.pinnedBg.BackgroundColor3 = PINNED_BG
			if pinnedCmds[cname] then
				r.pinnedBg.BackgroundTransparency = 0.82
				r.starBtn.ImageColor3 = Color3.fromRGB(255, 200, 40)
				r.starBtn.ImageTransparency = 0
			else
				r.pinnedBg.BackgroundTransparency = 1
				r.starBtn.ImageColor3 = C.DIM
				r.starBtn.ImageTransparency = 0.4
			end
			yOff = yOff + AC_ROW_H
		end

		if hasPinned then
			local _wv = pinnedHeader.Visible
			pinnedHeader.Visible = true
			_place(pinnedHeader, 0, yOff, _wv)
			yOff = yOff + PIN_SECTION_H
		else
			pinnedHeader.Visible = false
		end

		local pinnedCount = math.min(#pinnedMatches, MAX_AC - featuredCount)
		for j = 1, pinnedCount do
			local i2 = featuredCount + j
			local r = acRowFrames[i2]
			local m = orderedMatches[i2]
			local _wv = r.row.Visible
			r.row.Visible = true
			_place(r.row, 6, yOff, _wv)
			r.nameLbl.Text = m.display or ""
			r.descLbl.Text = m.desc    or ""
			if r.bbRefreshText then r.bbRefreshText(m.fill:match("^(%S+)") or m.fill) end
			if r.bindToggle then r.bindToggle(m) end
			r.pinnedBg.BackgroundColor3 = PINNED_BG
			r.pinnedBg.BackgroundTransparency = 0.82
			r.starBtn.ImageColor3 = Color3.fromRGB(255, 200, 40)
			r.starBtn.ImageTransparency = 0
			yOff = yOff + AC_ROW_H
		end

		if (hasFeatured or hasPinned) and hasUnpinned then
			local _wv = allHeader.Visible
			allHeader.Visible = true
			_place(allHeader, 0, yOff, _wv)
			local catLabel = "ALL"
			if selectedCat then
				for _, d in catDefs do
					if d.id == selectedCat then catLabel = d.label:upper()  break end
				end
			end
			allHeaderLbl.Text = catLabel
			yOff = yOff + PIN_SECTION_H
		else
			allHeader.Visible = false
		end

		local usedCount = featuredCount + pinnedCount
		local unpinnedCount = math.min(#unpinnedMatches, MAX_AC - usedCount)
		for j = 1, unpinnedCount do
			local i2 = usedCount + j
			local r = acRowFrames[i2]
			local m = orderedMatches[i2]
			local _wv = r.row.Visible
			r.row.Visible = true
			_place(r.row, 6, yOff, _wv)
			r.nameLbl.Text = m.display or ""
			r.descLbl.Text = m.desc    or ""
			if r.bbRefreshText then r.bbRefreshText(m.fill:match("^(%S+)") or m.fill) end
			if r.bindToggle then r.bindToggle(m) end
			r.pinnedBg.BackgroundColor3 = PINNED_BG
			r.pinnedBg.BackgroundTransparency = 1
			r.starBtn.ImageColor3 = C.DIM
			r.starBtn.ImageTransparency = 0.4
			yOff = yOff + AC_ROW_H
		end

		for i2 = totalRows + 1, MAX_AC do
			acRowFrames[i2].row.Visible = false
		end

		local lastRow = usedCount + unpinnedCount
		for i2 = 1, lastRow do
			local sep = acRowFrames[i2].row:FindFirstChild("Separator")
			if sep then
				sep.Visible = not (i2 == lastRow or (i2 == featuredCount and (hasPinned or hasUnpinned)) or (i2 == usedCount and hasPinned and hasUnpinned))
			end
		end

		acCard.Size = UDim2.new(1, -2, 0, yOff)
		scroll.CanvasSize = UDim2.new(0, 0, 0, yOff + 4)

		if customEmptyLbl then
			customEmptyLbl.Visible = totalRows == 0
			if selectedCat == "custom" and text:match("^%s*$") then
				customEmptyLbl.Text = "No custom commands yet.\nAdd .lua or .txt files to\nYunk/Scripts/."
			elseif hasSpace and word1 ~= "" then
				customEmptyLbl.Text = "Enter the command arguments above.\nPress Enter when ready to run."
			else
				customEmptyLbl.Text = "No matching commands.\nTry another name or category."
			end
		end
	end

	inputBox:GetPropertyChangedSignal("Text"):Connect(function()
		scroll.CanvasPosition = Vector2.zero
		updateAC(inputBox.Text)
	end)
	inputBox.Focused:Connect(function()
		updateAC(inputBox.Text)
	end)
	inputBox.FocusLost:Connect(function(enter)
		if enter and inputBox.Text ~= "" then
			_nvL.execCmd(inputBox.Text) ; inputBox.Text = ""
		end
	end)

	reloadCustomCmds()

	do
		require("../commands/plugins")({
			_cmdCats = _cmdCats,
			_cs = _cs,
			_nvL = _nvL,
			cmdReg = cmdReg,
			commandCountBadge = commandCountBadge,
			createInstance = createInstance,
			findPlayers = findPlayers,
			inputBox = inputBox,
			makeFloatingPanel = makeFloatingPanel,
			makePanelTitleBar = makePanelTitleBar,
			players = players,
			reg = reg,
			screen = screen,
			sg = sg,
			updateAC = updateAC,
		})
	end

	updateAC("")
	_G._nv_refreshCmdUi = function()
		if updateAC then updateAC(inputBox.Text) end
	end

	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if panel.Visible then
			task.defer(function()
				if panel.Visible and updateAC then
					updateAC(inputBox.Text)
				end
			end)
		end
	end)
end
