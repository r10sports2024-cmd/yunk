return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
	if _G._spotifyPanel then return end
	local SP = _G._nv_spotify
	if not SP then return end
	local K = _G._nv_popC
	local PW, BW = 300, 264
	local pnl = makeFloatingPanel(PW, 470, 0.5, 0.45)
	_G._spotifyPanel = pnl
	pnl.Name = "SpotifyPanel"
	local bar = makePanelTitleBar(pnl, "SPOTIFY", function() pnl.Visible = false end)
	_cs.makePanelDraggable(pnl, bar)
	local body = K.body(pnl)
	local top = (tonumber(pnl:GetAttribute("UtilityTitleHeight")) or 34) + 6
	local function words(parent, text, y, h)
		local l = K.label(parent, text, Enum.Font.GothamMedium, 11, K.SUBTLE, UDim2.fromOffset(14, y), UDim2.new(1, -28, 0, h))
		l.TextWrapped = true
		l.TextTruncate = Enum.TextTruncate.None
		l.TextYAlignment = Enum.TextYAlignment.Top
		return l
	end
	local function heading(parent, text, y)
		return K.label(parent, text, Enum.Font.GothamBold, 13, C.TEXT, UDim2.fromOffset(14, y), UDim2.new(1, -28, 0, 16))
	end
	local function copy(text)
		local fn = setclipboard or toclipboard
		if type(fn) ~= "function" then return false end
		return (pcall(fn, text))
	end

	local setup = createInstance("Frame", { Parent = body, Name = "Setup", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 20 })
	local g1 = K.group(setup, 0, 120)
	heading(g1, "1. Create your Spotify app", 12)
	words(g1, "On the Spotify dashboard, create an app, tick Web API and add the redirect URI below. The app owner needs Premium.", 32, 44)
	local half = math.floor((BW - 28 - 8) / 2)
	local dash = K.button(g1, 14, 80, half, 28, "Dashboard")
	local redir = K.button(g1, 14 + half + 8, 80, half, 28, "Redirect URI")
	local g2 = K.group(setup, 130, 80)
	heading(g2, "2. Paste the Client ID", 12)
	local idField = K.field(g2, UDim2.fromOffset(14, 36), UDim2.new(1, -28, 0, 32), "Client ID from your app", SP.cfg.clientId or "", "key")
	local g3 = K.group(setup, 220, 166)
	heading(g3, "3. Sign in", 12)
	words(g3, "Copy the sign-in link, open it in your browser and press Agree. The next page will not load. Copy its address and paste it here.", 32, 44)
	local linkBtn = K.button(g3, 14, 80, BW - 28, 28, "Copy sign-in link", "link")
	local addrField = K.field(g3, UDim2.fromOffset(14, 118), UDim2.new(1, -110, 0, 32), "Paste the address", "", nil)
	local finishBtn = K.button(g3, BW - 14 - 76, 120, 76, 28, "Connect")
	local status = words(setup, "", 396, 34)
	status.Position = UDim2.fromOffset(4, 396)

	local done = createInstance("Frame", { Parent = body, Name = "Connected", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 })
	local g4 = K.group(done, 0, 146)
	local _, who, whoSub = K.row(g4, 0, 48, "Connected", "", "check", 20)
	K.line(g4, 48)
	local srcRow = K.row(g4, 49, 48, "Play from Spotify", "Mirror it in Yunk", "note")
	local paintSrc = K.switch(srcRow, _G._nv_musicSpotify == true)
	srcRow.MouseButton1Click:Connect(function()
		SP.setSource(not (_G._nv_musicSpotify == true))
		paintSrc(_G._nv_musicSpotify == true, true)
	end)
	K.line(g4, 97)
	local outRow = K.row(g4, 98, 48, "Disconnect", "Forget this Spotify login", "dismiss")
	words(done, "Music plays in your Spotify app on your PC or phone. Yunk shows it, controls it and finds the lyrics.", 158, 44).Position = UDim2.fromOffset(4, 158)

	local function refresh()
		local on = SP.connected() and not SP.needsReconnect()
		if SP.needsReconnect() and status.Text == "" then status.Text = "Spotify needs a few new permissions for your library. Copy a new sign-in link and connect again." end
		if status.Text == "" then status.Text = "You need Spotify Premium for this." end
		setup.Visible = not on
		done.Visible = on
		pnl.Size = UDim2.fromOffset(PW, top + (on and 206 or 434) + 18)
		pnl:SetAttribute("_nvDesignH", top + (on and 206 or 434) + 18)
		if on then
			who.Text = "Connected"
			whoSub.Text = SP.cfg.user and ("as " .. tostring(SP.cfg.user)) or "to Spotify"
			paintSrc(_G._nv_musicSpotify == true, false)
		end
	end
	_G._nv_spotifyPanelRefresh = refresh
	local function say(text) status.Text = text end
	dash.Activated:Connect(function()
		say(copy(SP.dashboard) and "Dashboard link copied. Paste it in your browser." or SP.dashboard)
	end)
	redir.Activated:Connect(function()
		say(copy(SP.redirect) and ("Copied " .. SP.redirect) or SP.redirect)
	end)
	linkBtn.Activated:Connect(function()
		local url, err = SP.authUrl(idField.Text)
		if not url then say(err) return end
		say(copy(url) and "Sign-in link copied. Paste it in your browser." or "Your executor cannot copy text. Use one that supports setclipboard.")
	end)
	local busy = false
	local function finish()
		if busy then return end
		if addrField.Text:match("^%s*$") then say("Paste the address from your browser first.") return end
		busy = true
		say("Connecting to Spotify")
		task.spawn(function()
			local ok, err = SP.finish(addrField.Text)
			busy = false
			if ok then
				addrField.Text = ""
				say("")
				SP.setSource(true)
				refresh()
				if _nvL.notify then pcall(_nvL.notify, "Spotify", "Connected" .. (SP.cfg.user and (" as " .. tostring(SP.cfg.user)) or ""), 4) end
			else
				say(tostring(err or "Could not connect"))
			end
		end)
	end
	finishBtn.Activated:Connect(finish)
	addrField.FocusLost:Connect(function(enter) if enter then finish() end end)
	outRow.MouseButton1Click:Connect(function()
		SP.disconnect()
		refresh()
	end)
	refresh()
	pcall(function() _nvL.applyThemeTo(pnl) end)
end
