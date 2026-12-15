return function(env)
local C = env.C
local _cs = env._cs
local _genv = env._genv
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local players = env.players
local tween = env.tween
	_G._friendsPanel = nil



	local function _setup()
		local PANEL_W, PANEL_H = 300, 480
		_G._friendsPanel = makeFloatingPanel(PANEL_W, PANEL_H, 0.5, 0.45)
		_G._friendsPanel.Name = "FriendsPanel"
		_G._friendsPanel.BackgroundTransparency = 0

		local bar = makePanelTitleBar(_G._friendsPanel, "Friends", function()
			_G._friendsPanel.Visible = false
		end)
		_cs.makePanelDraggable(_G._friendsPanel, bar)

		local hs = game:GetService("HttpService")
		local tp = game:GetService("TeleportService")
		local reqFns = (function()
			local out, seen = {}, {}
			local function push(f)
				if type(f) ~= "function" then return end
				if seen[f] then return end
				seen[f] = true
				out[#out + 1] = f
			end
			for _, k in {"request", "http_request", "Request"} do
				push(rawget(_genv, k))
			end
			push(rawget(_G, "request"))
			push(rawget(_G, "http_request"))
			push(rawget(_G, "Request"))
			push(rawget(_G, "HttpPost"))
			push(http_request)
			push(request)
			pcall(function() if syn and syn.request then push(syn.request) end end)
			pcall(function() if http and http.request then push(http.request) end end)
			return out
		end)()

		local pk = _G._nv_popC
		local frBody = pk.body(_G._friendsPanel)
		pk.label(frBody, "All friends", Enum.Font.GothamBold, 13, C.TEXT, UDim2.fromOffset(4, 0), UDim2.new(1, -120, 0, 18))
		local countLbl = pk.label(frBody, "Online friends first", Enum.Font.GothamMedium, 11, pk.SUBTLE, UDim2.fromOffset(4, 18), UDim2.new(1, -120, 0, 14))

		local refreshBtn = createInstance("ImageButton", {
			Parent = frBody,
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.new(0, 104, 0, 32),
			Position = UDim2.new(1, 0, 0, 0),
			BackgroundColor3 = Color3.fromRGB(40, 40, 43),
			BorderSizePixel = 0,
			Image = "",
			ImageColor3 = C.ACCENT,
			AutoButtonColor = false,
			ZIndex = 21,
		})
		createInstance("UICorner", { Parent = refreshBtn, CornerRadius = UDim.new(0, 16) })
		local refreshRim = createInstance("UIStroke", { Parent = refreshBtn, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1), Transparency = 0.9 })
		local refreshIcon = pk.icon(refreshBtn, "rotate", 14, 14, 9, refreshBtn.ImageColor3)
		pk.label(refreshBtn, "Refresh", Enum.Font.GothamBold, 12, C.TEXT, UDim2.fromOffset(36, 0), UDim2.new(1, -44, 1, 0))
		refreshBtn:GetPropertyChangedSignal("ImageColor3"):Connect(function() refreshIcon.ImageColor3 = refreshBtn.ImageColor3 end)
		refreshBtn:GetPropertyChangedSignal("ImageTransparency"):Connect(function() refreshIcon.ImageTransparency = refreshBtn.ImageTransparency end)
		refreshBtn.MouseEnter:Connect(function()
			tween(refreshBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(52, 52, 56)})
		end)
		refreshBtn.MouseLeave:Connect(function()
			tween(refreshBtn, TweenInfo.new(0.18), {BackgroundColor3 = Color3.fromRGB(40, 40, 43)})
		end)
		pk.press(refreshBtn)

		local listCard = pk.group(frBody, 46, 0)
		listCard.Size = UDim2.new(1, 0, 1, -46)

		local scroll = createInstance("ScrollingFrame", {
			Parent = listCard,
			Size = UDim2.new(1, 0, 1, -8),
			Position = UDim2.new(0, 0, 0, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ScrollBarImageColor3 = C.TEXT,
			ZIndex = 21,
		})

		local layout = createInstance("UIListLayout", { Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center })

		local busy = false
		local nameCache = {}

		local function reqJson(method, url, body)
			local payload = {
				Url = url,
				Method = method,
				Headers = {
					["Content-Type"] = "application/json",
					["Accept"] = "application/json",
				},
				Body = body and hs:JSONEncode(body) or nil,
			}

			local function parseRes(res)
				if type(res) ~= "table" then return nil end
				local code = tonumber(res.StatusCode) or tonumber(res.status) or tonumber(res.Status)
				if code and (code < 200 or code >= 300) then return nil end
				local bodyTxt = res.Body or res.body or res.ResponseBody or res.responseBody
				if type(bodyTxt) ~= "string" or bodyTxt == "" then return nil end
				local okd, data = pcall(function() return hs:JSONDecode(bodyTxt) end)
				return okd and data or nil
			end

			for _ = 1, 2 do
				for _, fn in reqFns do
					local ok, res = pcall(fn, payload)
					if ok then
						local parsed = parseRes(res)
						if parsed then return parsed end
					end
				end
				if method == "GET" then
					local ok, bodyTxt = pcall(function() return game:HttpGet(url) end)
					if ok and bodyTxt and bodyTxt ~= "" then
						local okd, data = pcall(function() return hs:JSONDecode(bodyTxt) end)
						if okd and data then return data end
					end
				end
				task.wait(0.1)
			end
			return nil
		end

		local function clearRows()
			for _, child in scroll:GetChildren() do
				if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
			end
		end

		local function addRow(entry, order, reveal)
			local row = createInstance("Frame", {
				Parent = scroll,
				Size = reveal and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, 52),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = order or 0,
				ZIndex = 21,
			})
			if (order or 1) > 1 then pk.line(row, 0, 62) end

			local avatar = createInstance("ImageLabel", {
				Parent = row,
				Size = UDim2.new(0, 36, 0, 36),
				Position = UDim2.new(0, 14, 0, 8),
				BackgroundColor3 = Color3.fromRGB(40, 40, 44),
				BorderSizePixel = 0,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(entry.id) .. "&w=48&h=48",
				ZIndex = 22,
			})
			createInstance("UICorner", { Parent = avatar, CornerRadius = UDim.new(1, 0) })
			local avStroke = createInstance("UIStroke", {
				Parent = avatar,
				Thickness = 2,
				Transparency = entry.online and 0 or 0.5,
				Color = entry.online and Color3.fromRGB(60, 220, 120) or Color3.fromRGB(90, 90, 96),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			})

			local textRight = entry.joinable and 140 or 76
			pk.label(row, entry.displayName, Enum.Font.GothamBold, 13, C.TEXT, UDim2.fromOffset(62, 9), UDim2.new(1, -textRight, 0, 16))
			pk.label(row, entry.statusText, Enum.Font.GothamMedium, 11, pk.SUBTLE, UDim2.fromOffset(62, 27), UDim2.new(1, -textRight, 0, 14))

			if entry.joinable then
				local joinIcon = pk.pill(row, 0, 0, 56, 28, "Join")
				joinIcon.AnchorPoint = Vector2.new(1, 0.5)
				joinIcon.Position = UDim2.new(1, -14, 0.5, 0)
				joinIcon.ZIndex = 22
				joinIcon.MouseButton1Click:Connect(function()
					if joinIcon:GetAttribute("Joining") then return end
					joinIcon:SetAttribute("Joining", true)
					task.spawn(function()
						local placeId = tonumber(entry.placeId)
						local jobId = entry.gameId and tostring(entry.gameId) or ""
						if not placeId then
							_nvL.notify("Friends", "Could not resolve that friend's game.")
							joinIcon:SetAttribute("Joining", false)
							return
						end
						if placeId == game.PlaceId and jobId == game.JobId then
							_nvL.notify("Friends", "That join target is your current server.")
							joinIcon:SetAttribute("Joining", false)
							return
						end
						if not jobId:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") then
							local okPlace, sameInstance, _, realPlace, realJob = pcall(function()
								return tp:GetPlayerPlaceInstanceAsync(entry.id)
							end)
							if okPlace and not sameInstance and realPlace and realJob then
								placeId, jobId = tonumber(realPlace), tostring(realJob)
							end
						end
						if not placeId or jobId == "" or placeId == game.PlaceId and jobId == game.JobId then
							_nvL.notify("Friends", "Could not resolve a different server for that friend.")
							joinIcon:SetAttribute("Joining", false)
							return
						end
						local ok = pcall(function()
							tp:TeleportToPlaceInstance(placeId, jobId, _nvL.lp)
						end)
						if not ok and joinIcon and joinIcon.Parent then
							_nvL.notify("Friends", "Join request failed.")
							joinIcon:SetAttribute("Joining", false)
						end
					end)
				end)
			end
			if reveal then
				task.delay(math.min((order or 1) * 0.04, 0.75), function()
					if row and row.Parent then
						tween(row, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
							Size = UDim2.new(1, 0, 0, 52),
						})
					end
				end)
			end
		end

		local function presenceLabel(pType, lastLoc, placeId)
			if pType == 2 then
				if lastLoc and tostring(lastLoc) ~= "" then return "In game: " .. tostring(lastLoc) end
				placeId = tonumber(placeId)
				if placeId then
					local k = "place:" .. tostring(placeId)
					if nameCache[k] == nil then
						local okInfo, info = pcall(function()
							return game:GetService("MarketplaceService"):GetProductInfo(placeId, Enum.InfoType.Asset)
						end)
						nameCache[k] = (okInfo and type(info) == "table" and info.Name and info.Name ~= "") and tostring(info.Name) or false
					end
					if nameCache[k] and nameCache[k] ~= false then return "In game: " .. nameCache[k] end
				end
				return "In game"
			elseif pType == 1 then
				return (lastLoc and tostring(lastLoc) ~= "") and tostring(lastLoc) or "Online"
			elseif pType == 3 then
				return (lastLoc and tostring(lastLoc) ~= "") and ("In Studio: " .. tostring(lastLoc)) or "In Studio"
			end
			return "Offline"
		end

		local function populate(data)
			clearRows()
			if #data == 0 then
				local empty = createInstance("TextLabel", {
					Parent = scroll,
					Size = UDim2.new(1, 0, 0, 52),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextColor3 = pk.SUBTLE,
					TextXAlignment = Enum.TextXAlignment.Center,
					Text = "No friends found",
					ZIndex = 22,
				})
			else
				for i, e in data do addRow(e, i, true) end
			end
			local onlineCount = 0
			for _, e in data do
				if e.online then onlineCount = onlineCount + 1 end
			end
			countLbl.Text = #data .. " friends, " .. onlineCount .. " online"
			scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(#data * 52, 52))
		end

		local function refreshFriends()
			if busy then return end
			busy = true
			refreshBtn:SetAttribute("Refreshing", true)
			task.spawn(function()
				while refreshBtn and refreshBtn.Parent and refreshBtn:GetAttribute("Refreshing") do
					tween(refreshBtn, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						ImageColor3 = Color3.new(1, 1, 1),
						ImageTransparency = 0,
					})
					task.wait(0.55)
					tween(refreshBtn, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						ImageColor3 = C.ACCENT,
						ImageTransparency = 0.22,
					})
					task.wait(0.55)
				end
				if refreshBtn and refreshBtn.Parent then
					tween(refreshBtn, TweenInfo.new(0.38, Enum.EasingStyle.Quint), {
						ImageColor3 = C.ACCENT,
						ImageTransparency = 0,
					})
				end
			end)
			task.spawn(function()
				local friendList = {}
				local okPages, pages = pcall(function()
					return players:GetFriendsAsync(_nvL.lp.UserId)
				end)
				if okPages and pages then
					local guard = 0
					while guard < 40 do
						guard = guard + 1
						local current = {}
						local okPage = pcall(function()
							current = pages:GetCurrentPage()
						end)
						if not okPage or type(current) ~= "table" then break end
						for _, fr in current do
							friendList[#friendList + 1] = {
								id = fr.Id or fr.UserId or fr.VisitorId,
								name = fr.Username or fr.Name,
								displayName = fr.DisplayName,
							}
						end
						if pages.IsFinished then break end
						local okNext = pcall(function() pages:AdvanceToNextPageAsync() end)
						if not okNext then break end
					end
				end
				if #friendList == 0 then
					local friendsResp = reqJson("GET", "https://friends.roblox.com/v1/users/" .. tostring(_nvL.lp.UserId) .. "/friends")
					if friendsResp and type(friendsResp.data) == "table" then
						friendList = friendsResp.data
					end
				end
				if type(friendList) ~= "table" then friendList = {} end

				local onlineResp = reqJson("GET", "https://friends.roblox.com/v1/users/" .. tostring(_nvL.lp.UserId) .. "/friends/online")
				local onlineMap = {}
				local presenceMap = {}
				local function presType(v)
					if type(v) == "number" then return v end
					v = tostring(v or ""):lower()
					if v == "1" or v == "online" then return 1 end
					if v == "2" or v == "ingame" or v == "in-game" or v == "in game" then return 2 end
					if v == "3" or v == "instudio" or v == "in-studio" or v == "in studio" then return 3 end
					if v == "4" or v == "invisible" then return 4 end
					return 0
				end
				local function mergePresence(uid, src, fallbackType)
					uid = tonumber(uid)
					if not uid or type(src) ~= "table" then return end
					local up = type(src.userPresence) == "table" and src.userPresence or src
					local old = presenceMap[uid] or {}
					local nt = presType(up.userPresenceType or up.UserPresenceType or fallbackType)
					local ot = presType(old.userPresenceType)
					if nt == 0 and ot > 0 then nt = ot end
					if nt == 1 and (ot == 2 or ot == 3) then nt = ot end
					if nt == 0 and onlineMap[uid] then nt = 1 end
					presenceMap[uid] = {
						userId = uid,
						userPresenceType = nt,
						lastLocation = up.lastLocation or up.LastLocation or old.lastLocation,
						placeId = up.placeId or up.PlaceId or old.placeId,
						rootPlaceId = up.rootPlaceId or up.RootPlaceId or old.rootPlaceId,
						gameId = up.gameId or up.GameId or up.gameInstanceId or up.GameInstanceId or old.gameId,
						universeId = up.universeId or up.UniverseId or old.universeId,
						name = up.name or up.username or up.userName or up.UserName or src.name or src.username or src.UserName or old.name,
						displayName = up.displayName or up.DisplayName or src.displayName or src.DisplayName or old.displayName,
					}
					if nt > 0 and nt < 4 then onlineMap[uid] = true end
				end
				local okFo, fo = pcall(function() return _nvL.lp:GetFriendsOnline(200) end)
				if (not okFo or type(fo) ~= "table") then
					okFo, fo = pcall(function() return _nvL.lp:GetFriendsOnlineAsync(200) end)
				end
				if okFo and type(fo) == "table" then
					for _, o in fo do
						mergePresence(o.VisitorId or o.UserId or o.userId or o.id, o, (o.PlaceId or o.GameId or tonumber(o.LocationType) == 4) and 2 or (o.IsOnline and 1 or 0))
					end
				end
				if onlineResp and type(onlineResp.data) == "table" then
					for _, o in onlineResp.data do
						local oid = tonumber(o.userId or o.visitorId or o.id)
						if oid then
							onlineMap[oid] = true
							mergePresence(oid, o, 1)
						end
					end
				end
				for _, p in players:GetPlayers() do
					onlineMap[p.UserId] = true
				end

				local ids = {}
				local friendById = {}
				for _, f in friendList do
					local uid = tonumber(f.id or f.userId or f.UserId or f.Id or f.visitorId)
					if uid then
						ids[#ids + 1] = uid
						friendById[uid] = f
					end
				end
				for uid, p in presenceMap do
					if not friendById[uid] then
						ids[#ids + 1] = uid
						friendById[uid] = { id = uid, name = p.name, displayName = p.displayName }
					end
				end
				if #ids == 0 then
					refreshBtn:SetAttribute("Refreshing", false)
					busy = false
					return
				end

				if #ids > 0 then
					for i = 1, #ids, 100 do
						local batch = {}
						for j = i, math.min(i + 99, #ids) do batch[#batch + 1] = ids[j] end
						local pResp = reqJson("POST", "https://presence.roblox.com/v1/presence/users", {userIds = batch})
						if pResp and type(pResp.userPresences) == "table" then
							for _, p in pResp.userPresences do
								mergePresence(p and p.userId, p, 0)
							end
						end
					end
				end

				local userMap = {}
				if #ids > 0 then
					for i = 1, #ids, 100 do
						local batch = {}
						for j = i, math.min(i + 99, #ids) do batch[#batch + 1] = ids[j] end
						local uResp = reqJson("POST", "https://users.roblox.com/v1/users", {userIds = batch})
						if uResp and type(uResp.data) == "table" then
							for _, u in uResp.data do
								local uid2 = tonumber(u.id)
								if uid2 then userMap[uid2] = u end
							end
						end
					end
				end

				local rows = {}
				for uid, fr in friendById do
					local p = presenceMap[uid] or {}
					local u = userMap[uid] or {}
					local pType = presType(p.userPresenceType)
					if pType == 0 and onlineMap[uid] then pType = 1 end
					local placeId = tonumber(p.placeId)
					local gameId = p.gameId and tostring(p.gameId) or nil
					local uname = tostring(
						u.name or u.username or u.userName
						or fr.name or fr.username or fr.userName
						or ("User" .. tostring(uid))
					)
					local dname = tostring(
						u.displayName or u.displayname or u.DisplayName
						or fr.displayName or fr.displayname or fr.DisplayName
						or uname
					)
					if uname == "" then uname = "User" .. tostring(uid) end
					if uname == ("User" .. tostring(uid)) then
						if nameCache[uid] == nil then
							local okn, fetchedName = pcall(function()
								return players:GetNameFromUserIdAsync(uid)
							end)
							nameCache[uid] = (okn and fetchedName and fetchedName ~= "") and tostring(fetchedName) or false
						end
						if nameCache[uid] and nameCache[uid] ~= false then
							uname = nameCache[uid]
							if dname == "" or dname == ("User" .. tostring(uid)) then
								dname = uname
							end
						end
					end
					if dname == "" then dname = uname end
					rows[#rows + 1] = {
						id = uid,
						name = uname,
						displayName = dname,
						online = (onlineMap[uid] == true) or (pType > 0 and pType < 4),
						statusType = pType,
						statusText = presenceLabel(pType, p.lastLocation, placeId),
						placeId = placeId,
						gameId = gameId,
						joinable = pType == 2 and placeId,
					}
				end

				table.sort(rows, function(a, b)
					local aOn = a.online and true or false
					local bOn = b.online and true or false
					if aOn ~= bOn then return aOn end
					local aJoin = a.joinable and true or false
					local bJoin = b.joinable and true or false
					if aJoin ~= bJoin then return aJoin end
					return a.displayName:lower() < b.displayName:lower()
				end)

				populate(rows)
				refreshBtn:SetAttribute("Refreshing", false)
				busy = false
			end)
		end

		refreshBtn.MouseButton1Click:Connect(refreshFriends)
		refreshFriends()
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._friendsPanel) end)
end
