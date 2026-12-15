return function(env, panel)
local C = env.C
local _genv = env._genv
local _nvL = env._nvL
local createInstance = env.createInstance
local tween = env.tween
	_G._nv_pageHeader(panel, "Scripts", "Discover something for your game")
	panel:SetAttribute("ContentRevision","Script library 5")
	local hs = game:GetService("HttpService")
	local httpReq = (function()
		local g = type(_genv) == "table" and _genv or {}
		for _, k in {"request", "http_request", "Request"} do
			if type(g[k]) == "function" then return g[k] end
		end
		if type(request) == "function" then return request end
		if type(http_request) == "function" then return http_request end
	return end)()
	local clipboard = type(setclipboard) == "function" and setclipboard or (type(toclipboard) == "function" and toclipboard) or nil
	local ICON = {}
	for _, name in {"search", "clear", "back", "verified", "game", "clock", "eye", "code", "copy",
		"check", "play", "download", "link", "key", "heart", "discord"} do
		ICON[name] = _G._nv_fluentIcon(name)
	end
	ICON.suggest = ICON.search
	ICON.thumb = "docsearch"
	local activeApi = "roscripts"
	local sources = {
		roscripts = {name = "RoScripts", icon = "code"},
		scriptblox = {name = "ScriptBlox", icon = "script"},
	}
	local WHITE = Color3.new(1, 1, 1)
	local INK = Color3.fromRGB(18, 18, 18)
	local BLUE = Color3.fromRGB(110, 160, 255)
	local RED = Color3.fromRGB(239, 110, 110)

	local function label(parent, name, value, size, color, position, dimensions)
		local item = createInstance("TextLabel", {
			Parent = parent,
			Name = name,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			TextStrokeTransparency = 1,
			Font = Enum.Font.GothamMedium,
			TextSize = size,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = value,
			Position = position or UDim2.new(),
			Size = dimensions or UDim2.new(),
			ZIndex = parent.ZIndex + 1,
		})
		return item
	end
	local function autoLabel(parent, name, value, size, color, order)
		local t = label(parent, name, value, size, color, nil, UDim2.new(0, 0, 1, 0))
		t.AutomaticSize = Enum.AutomaticSize.X
		t.TextTruncate = Enum.TextTruncate.None
		t.LayoutOrder = order or 0
		return t
	end
	local function round(item, radius)
		createInstance("UICorner", { Parent = item, CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0) })
	end
	local function stroke(item, transparency)
		local s = createInstance("UIStroke", { Parent = item, Color = WHITE, Transparency = transparency or .92, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		return s
	end
	local function icon(parent, id, position, size, color)
		if id == "" then return nil end
		local img = createInstance("ImageLabel", {
			Parent = parent,
			Name = "Icon",
			BackgroundTransparency = 1,
			ImageColor3 = color or C.SUB,
			Position = position or UDim2.new(),
			Size = UDim2.fromOffset(size, size),
			ZIndex = parent.ZIndex + 1,
		})
		_G._nv_setIcon(img, id)
		return img
	end
	local function button(parent, name, dimensions)
		local item = createInstance("TextButton", {
			Parent = parent,
			Name = name,
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = dimensions,
			ZIndex = parent.ZIndex + 1,
		})
		_G._nv_pressable(item)
		return item
	end
	local function hover(item, rest, active)
		item.MouseEnter:Connect(function() tween(item, TweenInfo.new(.12), {BackgroundTransparency = active}) end)
		item.MouseLeave:Connect(function() tween(item, TweenInfo.new(.16), {BackgroundTransparency = rest}) end)
	end
	local function frame(parent, name, order)
		local f = createInstance("Frame", { Parent = parent, Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = order or 0, ZIndex = parent.ZIndex })
		return f
	end
	local function hstack(parent, name, order, height, gap)
		local f = frame(parent, name, order)
		f.Size = UDim2.new(1, 0, 0, height)
		f.AutomaticSize = Enum.AutomaticSize.Y
		local l = createInstance("UIListLayout", {
			Parent = f,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, gap),
		})
		pcall(function() l.Wraps = true end)
		return f
	end
	local function vstack(parent, name, order, gap)
		local f = frame(parent, name, order)
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		local l = createInstance("UIListLayout", { Parent = f, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) })
		return f
	end
	local function trim(s) return (s or ""):match("^%s*(.-)%s*$") end
	local function esc(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

	local function shortNumber(n)
		n = tonumber(n)
		if not n then return nil end
		if n >= 1e6 then return (string.format("%.1f", n / 1e6):gsub("%.0$", "")) .. "M" end
		if n >= 1e3 then return (string.format("%.1f", n / 1e3):gsub("%.0$", "")) .. "K" end
		return tostring(math.floor(n))
	end
	local function parseDate(iso)
		if type(iso) ~= "string" then return nil end
		local ok, dt = pcall(DateTime.fromIsoDate, iso)
		return ok and dt or nil
	end
	local function ago(iso)
		local dt = parseDate(iso)
		if not dt then return nil end
		local s = math.max(0, os.time() - dt.UnixTimestamp)
		if s < 3600 then return math.max(1, math.floor(s / 60)) .. "m ago" end
		if s < 86400 then return math.floor(s / 3600) .. "h ago" end
		if s < 604800 then return math.floor(s / 86400) .. "d ago" end
		if s < 2592000 then return math.floor(s / 604800) .. "w ago" end
		if s < 31536000 then return math.floor(s / 2592000) .. "mo ago" end
		return math.floor(s / 31536000) .. "y ago"
	end
	local function codeRich(code)
		local line = (code:match("[^\r\n]+") or ""):sub(1, 160)
		local parts, out = line:split('"'), {}
		for i, part in parts do
			if i % 2 == 0 then
				out[#out + 1] = '<font color="#9ECE6A">"' .. esc(part) .. '"</font>'
			else
				out[#out + 1] = esc(part):gsub("[%a_][%w_]*", function(w)
					if w == "loadstring" or w == "game" or w == "require" or w == "getgenv" then
						return '<font color="#7AA2F7">' .. w .. "</font>"
					end
					return w
				end)
			end
		end
		return table.concat(out)
	end

	local function thumbFallback(e)
		local g = type(e.game) == "table" and e.game or {}
		local id = tonumber(g.gameId or g.placeId or e.placeId)
		if id and id > 0 then return "rbxthumb://type=GameIcon&id=" .. id .. "&w=150&h=150" end
		return nil
	end
	local function absolute(url, base)
		if type(url) ~= "string" or url == "" then return nil end
		if url:sub(1, 1) == "/" then return base .. url end
		return url
	end
	local function normalize(e, provider)
		local ro = provider == "roscripts"
		local base = ro and "https://roscripts.io" or "https://scriptblox.com"
		local g = type(e.game) == "table" and e.game or nil
		local o = type(e.owner) == "table" and e.owner or {}
		local code
		if ro then
			code = type(e.loadstring) == "string" and e.loadstring ~= "" and ('loadstring(game:HttpGet("' .. e.loadstring .. '"))()') or nil
		else
			code = type(e.script) == "string" and e.script ~= "" and e.script or nil
		end
		local about = e.body or e.features or e.description
		return {
			raw = e, provider = provider, id = e.id or e._id, slug = e.slug,
			title = type(e.title) == "string" and e.title or "Untitled",
			about = type(about) == "string" and trim(about:gsub("\r", "")) or "",
			author = type(o.username) == "string" and o.username or nil,
			authorVerified = o.verified == true,
			avatar = absolute(o.avatar or o.profilePicture, base),
			game = g and type(g.name) == "string" and g.name or "Universal",
			updated = e.updatedAt or e.lastBump or e.createdAt, created = e.createdAt,
			views = ro and (e.viewsTotal or e.views) or e.views,
			executions = e.executes, likes = e.likeCount, dislikes = e.dislikeCount,
			saves = e.saveCount, comments = e.commentCount,
			tags = type(e.tags) == "table" and e.tags or {},
			ui = type(e.ui) == "string" and e.ui or nil,
			scriptType = type(e.scriptType) == "string" and e.scriptType or nil,
			key = e.key == true, keyLink = type(e.keyLink) == "string" and e.keyLink or nil,
			patched = e.patched == true or e.isPatched == true,
			verified = e.verified == true,
			universal = e.universal == true or e.isUniversal == true or g == nil,
			code = code,
			discord = type(e.discordUrl) == "string" and e.discordUrl or nil,
			url = (ro and "https://roscripts.io/s/" or "https://scriptblox.com/script/") .. (e.slug or ""),
			image = absolute(e.image or e.thumbnail or (g and (g.imageUrl or g.image)), base),
			fallback = thumbFallback(e),
		}
	end
	local function getJson(url)
		if not httpReq then return nil end
		local ok, data = pcall(function()
			local r = httpReq({Url = url, Method = "GET"})
			if type(r) ~= "table" or type(r.Body) ~= "string" then error("empty response") end
			return hs:JSONDecode(r.Body)
		end)
		return ok and type(data) == "table" and data or nil
	end
	local function fetchScripts(provider, query)
		local url
		if provider == "roscripts" then
			url = query == "" and "https://api.roscripts.io/v1/scripts?max=20&sort=updatedAt"
				or ("https://api.roscripts.io/v1/scripts/search?q=" .. hs:UrlEncode(query) .. "&max=20")
		else
			url = query == "" and "https://scriptblox.com/api/script/fetch"
				or ("https://scriptblox.com/api/script/search?q=" .. hs:UrlEncode(query) .. "&mode=free&max=20&page=1")
		end
		local data = getJson(url)
		if not data or type(data.result) ~= "table" or type(data.result.scripts) ~= "table" then return nil end
		local out = {}
		for _, e in data.result.scripts do
			if type(e) == "table" then out[#out + 1] = normalize(e, provider) end
		end
		return out
	end
	local function fetchDetail(info)
		if info.provider == "roscripts" then
			local data = getJson("https://api.roscripts.io/v1/scripts/" .. hs:UrlEncode(info.id or info.slug or ""))
			local r = data and data.result
			if type(r) ~= "table" or type(r.script) ~= "table" then return nil end
			local related = {}
			for _, e in type(r.related) == "table" and r.related or {} do
				if type(e) == "table" and #related < 5 then related[#related + 1] = normalize(e, "roscripts") end
			end
			return normalize(r.script, "roscripts"), related
		end
		local data = getJson("https://scriptblox.com/api/script/" .. hs:UrlEncode(info.slug or ""))
		if not data or type(data.script) ~= "table" then return nil end
		return normalize(data.script, "scriptblox"), {}
	end

	local imageCache, imagePending = {}, {}
	local function loadImage(img, url, fallback)
		if url and imageCache[url] then img.Image = imageCache[url] return end
		if not (url and httpReq and writefile and getcustomasset) then
			if fallback then img.Image = fallback end
			return
		end
		if imagePending[url] then table.insert(imagePending[url], {img, fallback}) return end
		imagePending[url] = {{img, fallback}}
		task.spawn(function()
			local asset
			pcall(function()
				if isfolder and not isfolder("Yunk/Thumbs") then makefolder("Yunk/Thumbs") end
				local ext = url:lower():match("%.(%a+)$") or url:lower():match("%.(%a+)%?")
				ext = (ext == "jpg" or ext == "jpeg" or ext == "png" or ext == "webp") and ext or "png"
				local file = "Yunk/Thumbs/" .. url:gsub("[^%w]", ""):sub(-60) .. "." .. ext
				if not (isfile and isfile(file)) then
					local r = httpReq({Url = url, Method = "GET"})
					if type(r) ~= "table" or type(r.Body) ~= "string" or #r.Body < 64 then return end
					writefile(file, r.Body)
				end
				asset = getcustomasset(file)
			end)
			local ok = type(asset) == "string" and asset ~= ""
			if ok then imageCache[url] = asset end
			for _, waiting in imagePending[url] do
				local target, fb = waiting[1], waiting[2]
				if target.Parent then
					if ok then target.Image = asset elseif fb then target.Image = fb end
				end
			end
			imagePending[url] = nil
		end)
	end
	local function picture(parent, name, url, fallback, radius, placeholderSize)
		local img = createInstance("ImageLabel", {
			Parent = parent,
			Name = name,
			BackgroundColor3 = WHITE,
			BackgroundTransparency = .94,
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Crop,
			Image = "",
			ZIndex = parent.ZIndex + 1,
		})
		round(img, radius)
		if placeholderSize then
			local p = createInstance("ImageLabel", {
				Parent = img,
				Name = "Placeholder",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(.5, .5),
				Position = UDim2.fromScale(.5, .5),
				Size = UDim2.fromOffset(placeholderSize, placeholderSize),
				Icon = ICON.thumb,
				ImageTransparency = .65,
				ZIndex = img.ZIndex,
			})
			img:GetPropertyChangedSignal("Image"):Connect(function() p.Visible = img.Image == "" end)
		end
		loadImage(img, url, fallback)
		return img
	end

	local function copyText(text, what)
		if not clipboard or not text then _nvL.notify("Scripts", "Your executor can't copy to the clipboard.", 3) return false end
		pcall(clipboard, text)
		_nvL.notify("Scripts", what .. " copied", 2)
		return true
	end
	local function runInfo(info)
		if not info.code then _nvL.notify("Scripts", "This script has no source to run.", 3) return end
		_nvL.notify("Scripts", "Running " .. info.title, 3)
		task.spawn(function()
			local fn, err = loadstring(info.code)
			if not fn then _nvL.notify("Scripts", "Couldn't load " .. info.title .. ": " .. tostring(err), 5); return end
			local ok, runErr = pcall(fn)
			if not ok then _nvL.notify("Scripts", info.title .. " errored: " .. tostring(runErr), 5) end
		end)
	end
	local function saveInfo(info)
		if not info.code or type(writefile) ~= "function" then _nvL.notify("Scripts", "Saving isn't available here.", 3) return false end
		local name = trim(info.title:gsub("[^%w%s%-_]", ""):gsub("%s+", " ")):sub(1, 40)
		if name == "" then name = "Script" end
		local ok = pcall(function()
			if isfolder and not isfolder("Yunk") then makefolder("Yunk") end
			if isfolder and not isfolder("Yunk/Scripts") then makefolder("Yunk/Scripts") end
			writefile("Yunk/Scripts/" .. name .. ".lua", info.code)
		end)
		_nvL.notify("Scripts", ok and ("Saved to Yunk/Scripts/" .. name .. ".lua") or "Couldn't save this script.", 3)
		return ok
	end

	local providerBar = createInstance("Frame", {
		Parent = panel,
		Name = "ScriptSources",
		BackgroundColor3 = WHITE,
		BackgroundTransparency = .965,
		Position = UDim2.new(1, -232, 0, 10),
		Size = UDim2.fromOffset(218, 34),
		ZIndex = 13,
	})
	round(providerBar)
	stroke(providerBar, .93)
	local glide = createInstance("Frame", {
		Parent = providerBar,
		Name = "Selection",
		BackgroundColor3 = WHITE,
		BackgroundTransparency = .88,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(104, 28),
		ZIndex = 13,
	})
	round(glide)
	local providerButtons = {}
	for i, key in {"roscripts", "scriptblox"} do
		local source = sources[key]
		local b = button(providerBar, key, UDim2.fromOffset(104, 28))
		b.Position = UDim2.fromOffset(3 + (i - 1) * 108, 3)
		b.ZIndex = 14
		round(b)
		local img = createInstance("ImageLabel", {
			Parent = b,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 5),
			Size = UDim2.fromOffset(18, 18),
			Icon = source.icon,
			ImageColor3 = Color3.fromRGB(139, 92, 246),
			ZIndex = b.ZIndex + 1,
		})
		local name = label(b, "SourceName", source.name, 12, C.TEXT, UDim2.fromOffset(34, 0), UDim2.new(1, -40, 1, 0))
		name.Font = Enum.Font.GothamBold
		providerButtons[key] = {button = b, label = name, icon = img}
	end
	local function refreshSources(instant)
		local info = TweenInfo.new(instant and 0 or .32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		for key, item in providerButtons do
			local selected = key == activeApi
			if selected then tween(glide, info, {Position = item.button.Position}) end
			tween(item.label, info, {TextColor3 = selected and C.TEXT or C.DIM})
			tween(item.icon, info, {ImageTransparency = selected and 0 or .45})
		end
	end
	refreshSources(true)

	local searchCard = createInstance("Frame", { Parent = panel, Name = "ScriptSearch", Position = UDim2.fromOffset(2, 76), Size = UDim2.new(1, -4, 0, 44), ZIndex = 14 })
	local textX = ICON.search ~= "" and 44 or 20
	local searchBox = createInstance("TextBox", {
		Parent = searchCard,
		Name = "SearchInput",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(textX, 11),
		Size = UDim2.new(1, -textX - 64, 0, 22),
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextColor3 = C.TEXT,
		PlaceholderColor3 = C.DIM,
		PlaceholderText = "Search scripts or games",
		Text = "",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextStrokeTransparency = 1,
		ZIndex = 16,
	})
	_G._nv_pageSearch(searchCard, searchBox)
	searchCard:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
	icon(searchCard, ICON.search, UDim2.fromOffset(16, 13), 18)
	local clearButton = button(searchCard, "Clear", UDim2.fromOffset(ICON.clear ~= "" and 32 or 56, 32))
	clearButton.AnchorPoint = Vector2.new(1, .5)
	clearButton.Position = UDim2.new(1, -6, .5, 0)
	clearButton.ZIndex = 17
	clearButton.Visible = false
	round(clearButton)
	hover(clearButton, 1, .92)
	if ICON.clear ~= "" then
		icon(clearButton, ICON.clear, UDim2.fromOffset(8, 8), 16)
	else
		label(clearButton, "Text", "Clear", 12, C.SUB, UDim2.new(), UDim2.fromScale(1, 1)).TextXAlignment = Enum.TextXAlignment.Center
	end

	local scroll = createInstance("ScrollingFrame", {
		Parent = panel,
		Name = "ScriptBody",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(2, 128),
		Size = UDim2.new(1, -4, 1, -128),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 12,
	})
	local column = createInstance("UIListLayout", { Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
	createInstance("UIPadding", { Parent = scroll, PaddingBottom = UDim.new(0, 10) })

	local suggestions = vstack(scroll, "Suggestions", 1, 0)
	suggestions.Visible = false

	local divider = frame(scroll, "Divider", 2)
	divider.Size = UDim2.new(1, 0, 0, 13)
	divider.Visible = false
	local rule = createInstance("Frame", {
		Parent = divider,
		BackgroundColor3 = WHITE,
		BackgroundTransparency = .92,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(12, 6),
		Size = UDim2.new(1, -24, 0, 1),
	})

	local header = frame(scroll, "SectionHeader", 3)
	header.Size = UDim2.new(1, 0, 0, 30)
	local sectionTitle = label(header, "Title", "Recent uploads", 12, C.DIM, UDim2.fromOffset(12, 6), UDim2.new(1, -120, 0, 18))
	local sectionCount = label(header, "Count", "", 12, C.DIM, UDim2.new(1, -112, 0, 6), UDim2.fromOffset(100, 18))
	sectionCount.TextXAlignment = Enum.TextXAlignment.Right

	local empty = frame(scroll, "EmptyState", 4)
	empty.Size = UDim2.new(1, 0, 0, 132)
	local emptyTitle = label(empty, "Title", "Loading scripts", 15, C.TEXT, UDim2.fromOffset(12, 10), UDim2.new(1, -24, 0, 22))
	emptyTitle.Font = Enum.Font.GothamBold
	local emptyBody = label(empty, "Description", "", 12, C.SUB, UDim2.fromOffset(12, 36), UDim2.new(1, -24, 0, 36))
	emptyBody.TextWrapped = true
	emptyBody.TextYAlignment = Enum.TextYAlignment.Top
	local retry = button(empty, "Retry", UDim2.fromOffset(104, 32))
	retry.Position = UDim2.fromOffset(12, 84)
	retry.BackgroundTransparency = .9
	retry.Visible = false
	round(retry)
	hover(retry, .9, .84)
	label(retry, "Text", "Try again", 12, C.TEXT, UDim2.new(), UDim2.fromScale(1, 1)).TextXAlignment = Enum.TextXAlignment.Center

	local SETTLE = TweenInfo.new(.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local QUICK = TweenInfo.new(.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local reveal = _G._nv_reveal
	local function pop(item, from)
		local scale = item:FindFirstChildOfClass("UIScale") or createInstance("UIScale", { Parent = item })
		scale.Scale = from or .6
		tween(scale, TweenInfo.new(.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1})
	end
	local function logicalSize(gui, fallbackW, fallbackH)
		local s, node = 1, gui.Parent
		while node and node:IsA("GuiBase") do
			local u = node:FindFirstChildOfClass("UIScale")
			if u then s *= u.Scale end
			node = node.Parent
		end
		local a = gui.AbsoluteSize
		if a.X <= 0 or s <= 0 then return fallbackW, fallbackH end
		return a.X / s, a.Y / s
	end

	clearButton:GetPropertyChangedSignal("Visible"):Connect(function()
		if clearButton.Visible then pop(clearButton, .5) end
	end)

	local function tag(parent, text, order, color)
		local pill = frame(parent, "Tag", order)
		pill.BackgroundColor3 = color or WHITE
		pill.BackgroundTransparency = color and .82 or .9
		pill.Size = UDim2.fromOffset(0, 18)
		pill.AutomaticSize = Enum.AutomaticSize.X
		round(pill)
		local pad = createInstance("UIPadding", { Parent = pill, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
		autoLabel(pill, "Text", text, 11, color or C.SUB)
		return pill
	end
	local function statusTags(parent, info, start)
		if info.patched then tag(parent, "Patched", start, RED) elseif info.key then tag(parent, "Key", start) end
		if info.verified then tag(parent, "Verified", start + 1, BLUE) end
	end
	local function hrow(parent, name, order, height, gap)
		local f = frame(parent, name, order)
		f.Size = UDim2.fromOffset(0, height)
		f.AutomaticSize = Enum.AutomaticSize.X
		local l = createInstance("UIListLayout", {
			Parent = f,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, gap),
		})
		return f
	end
	local function iconText(parent, name, iconId, text, word, size, color, order)
		local item = hrow(parent, name, order, 18, 5)
		local img = icon(item, iconId, nil, size + 1, color)
		if img then img.LayoutOrder = 1 end
		autoLabel(item, "Text", img and text or trim(text .. " " .. (word or "")), size, color, 2)
		return item
	end

	local openDetail
	local rowSerial = 0
	local function scriptRow(parent, info, order)
		rowSerial += 1
		local slot = frame(parent, "Script_" .. rowSerial, order)
		slot.Size = UDim2.new(1, 0, 0, 74)
		local row = button(slot, "Card", UDim2.fromScale(1, 1))
		round(row, 12)
		hover(row, 1, .955)
		local thumb = picture(row, "Thumbnail", info.image, info.fallback, 8, 20)
		thumb.Position = UDim2.fromOffset(8, 8)
		thumb.Size = UDim2.fromOffset(104, 58)
		local zoom = createInstance("UIScale", { Parent = thumb })
		row.MouseEnter:Connect(function() tween(zoom, SETTLE, {Scale = 1.04}) end)
		row.MouseLeave:Connect(function() tween(zoom, SETTLE, {Scale = 1}) end)
		local title = label(row, "Title", info.title, 14, info.patched and C.DIM or C.TEXT, UDim2.fromOffset(124, 11), UDim2.new(1, -136, 0, 18))
		title.Font = Enum.Font.GothamBold
		label(row, "Game", info.game, 12, C.SUB, UDim2.fromOffset(124, 30), UDim2.new(1, -136, 0, 16))
		local stats = hstack(row, "Stats", 0, 18, 10)
		stats.AutomaticSize = Enum.AutomaticSize.None
		stats.ClipsDescendants = true
		stats.Position = UDim2.fromOffset(124, 48)
		stats.Size = UDim2.new(1, -136, 0, 18)
		stats.ZIndex = row.ZIndex + 1
		statusTags(stats, info, 1)
		local views = shortNumber(info.views)
		if views then iconText(stats, "Views", ICON.eye, views, "views", 11, C.DIM, 3) end
		local when = ago(info.updated)
		if when then iconText(stats, "Updated", ICON.clock, when, nil, 11, C.DIM, 4) end
		row.Activated:Connect(function() openDetail(info) end)
		return slot, row
	end

	local skeletons = {}
	local function clearSkeletons()
		for _, s in skeletons do s:Destroy() end
		table.clear(skeletons)
	end
	local function showSkeletons()
		if #skeletons > 0 then return end
		local breathe = TweenInfo.new(.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
		for i = 1, 4 do
			local slot = frame(scroll, "Skeleton_" .. i, 5 + i)
			slot.Size = UDim2.new(1, 0, 0, 74)
			local function block(x, y, w, h, radius)
				local b = frame(slot, "Block", 0)
				b.BackgroundColor3 = WHITE
				b.BackgroundTransparency = .95
				b.Position = UDim2.fromOffset(x, y)
				b.Size = typeof(w) == "UDim" and UDim2.new(w, UDim.new(0, h)) or UDim2.fromOffset(w, h)
				round(b, radius)
				task.delay((i - 1) * .12, function()
					if b.Parent then tween(b, breathe, {BackgroundTransparency = .9}) end
				end)
			end
			block(8, 8, 104, 58, 8)
			block(124, 14, UDim.new(.5, -80), 12, 6)
			block(124, 34, UDim.new(.3, -40), 10, 5)
			block(124, 52, 90, 10, 5)
			skeletons[#skeletons + 1] = slot
		end
	end

	local detail = frame(panel, "ScriptDetail", 0)
	detail.Position = scroll.Position
	detail.Size = scroll.Size
	detail.ClipsDescendants = true
	detail.ZIndex = 12
	detail.Visible = false

	local detailSerial = 0
	local listScroll = Vector2.zero
	local function showList()
		detailSerial += 1
		if not detail.Visible then return end
		detail.Visible = false
		scroll.Visible = true
		scroll.CanvasPosition = listScroll
		local top, bottom = listScroll.Y - 80, listScroll.Y + scroll.AbsoluteWindowSize.Y + 80
		local n = 0
		for _, child in scroll:GetChildren() do
			local card = child.Name:match("^Script_") and child:FindFirstChild("Card")
			if card then
				local y = child.AbsolutePosition.Y - scroll.AbsolutePosition.Y + listScroll.Y
				if y >= top and y <= bottom then
					n += 1
					reveal(card, math.min(n * .03, .24), 8)
				end
			end
		end
	end

	local function actionButton(parent, text, iconId, style, order, height)
		local primary, soft = style == "primary", style == "soft"
		local b = button(parent, text, UDim2.fromOffset(0, height or 30))
		b.LayoutOrder = order
		b.AutomaticSize = Enum.AutomaticSize.X
		b.BackgroundColor3 = primary and C.TEXT or WHITE
		b.BackgroundTransparency = primary and 0 or soft and .86 or .95
		round(b, 10)
		if not primary and not soft then stroke(b, .9) end
		hover(b, b.BackgroundTransparency, primary and .12 or soft and .8 or .9)
		local pad = createInstance("UIPadding", { Parent = b, PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
		local flow = createInstance("UIListLayout", {
			Parent = b,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		})
		local img = icon(b, iconId, nil, 14, primary and INK or C.TEXT)
		if img then img.LayoutOrder = 1 end
		local t = autoLabel(b, "Text", text, 12, primary and INK or C.TEXT, 2)
		t.Font = Enum.Font.GothamBold
		return b, t, img
	end
	local function iconButton(parent, name, iconId, fallback, style, size, order)
		local primary, soft, quiet = style == "primary", style == "soft", style == "quiet"
		local tint = primary and INK or quiet and C.DIM or C.TEXT
		local b = button(parent, name, UDim2.fromOffset(size, size))
		b.LayoutOrder = order or 0
		b.BackgroundColor3 = primary and C.TEXT or WHITE
		b.BackgroundTransparency = primary and 0 or soft and .86 or quiet and 1 or .95
		round(b, quiet and 8 or 10)
		if style == "outline" then stroke(b, .9) end
		hover(b, b.BackgroundTransparency, primary and .12 or soft and .8 or .92)
		local img, t
		if iconId ~= "" then
			img = icon(b, iconId, nil, math.floor(size / 2), tint)
			img.AnchorPoint = Vector2.new(.5, .5)
			img.Position = UDim2.fromScale(.5, .5)
		else
			b.AutomaticSize = Enum.AutomaticSize.X
			local pad = createInstance("UIPadding", { Parent = b, PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
			t = label(b, "Text", fallback, 12, tint, nil, UDim2.new(0, 0, 1, 0))
			t.AutomaticSize = Enum.AutomaticSize.X
			t.TextTruncate = Enum.TextTruncate.None
			t.Font = Enum.Font.GothamBold
		end
		if quiet then
			b.MouseEnter:Connect(function() if img then tween(img, QUICK, {ImageColor3 = C.TEXT}) else t.TextColor3 = C.TEXT end end)
			b.MouseLeave:Connect(function() if img then tween(img, QUICK, {ImageColor3 = C.DIM}) else t.TextColor3 = C.DIM end end)
		end
		local busy = false
		local function done()
			if not img or ICON.check == "" or busy then return end
			busy = true
			_G._nv_setIcon(img, ICON.check)
			pop(img)
			task.delay(1.4, function()
				busy = false
				if img.Parent then _G._nv_setIcon(img, iconId); pop(img, .7) end
			end)
		end
		return b, done
	end
	local function flash(textLabel, text)
		local before = textLabel.Text
		textLabel.Text = text
		task.delay(1.6, function() if textLabel.Parent then textLabel.Text = before end end)
	end
	local BLEED = 4
	local function row(parent, name, x, y, h, gap, align)
		local f = frame(parent, name, 0)
		f.Position = UDim2.fromOffset(x - BLEED, y - BLEED)
		f.Size = UDim2.new(1, -x + BLEED * 2, 0, h + BLEED * 2)
		f.ClipsDescendants = true
		local pad = createInstance("UIPadding", { Parent = f, PaddingLeft = UDim.new(0, BLEED), PaddingRight = UDim.new(0, BLEED), PaddingTop = UDim.new(0, BLEED), PaddingBottom = UDim.new(0, BLEED) })
		local l = createInstance("UIListLayout", {
			Parent = f,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, gap),
		})
		return f
	end

	local function renderDetail(info, animate)
		for _, child in detail:GetChildren() do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		local page = frame(detail, "Page", 0)
		page.Position = UDim2.fromOffset(12, 2)
		page.Size = UDim2.new(1, -24, 1, -8)
		local fullW, fullH = logicalSize(detail, 536, 222)
		local W, H = math.clamp(fullW - 24, 360, 900), math.clamp(fullH - 8, 190, 600)
		local staged = {}
		local function stage(item, rise) staged[#staged + 1] = {item, rise or 6} end

		local back = button(page, "Back", UDim2.fromOffset(0, 20))
		back.AutomaticSize = Enum.AutomaticSize.X
		local backFlow = createInstance("UIListLayout", {
			Parent = back,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 3),
		})
		local backIcon = icon(back, ICON.back, nil, 14, C.DIM)
		if backIcon then backIcon.LayoutOrder = 1 end
		local backText = autoLabel(back, "Text", "Discover", 12, C.DIM, 2)
		back.MouseEnter:Connect(function()
			tween(backText, QUICK, {TextColor3 = C.TEXT})
			if backIcon then tween(backIcon, QUICK, {ImageColor3 = C.TEXT}) end
		end)
		back.MouseLeave:Connect(function()
			tween(backText, QUICK, {TextColor3 = C.DIM})
			if backIcon then tween(backIcon, QUICK, {ImageColor3 = C.DIM}) end
		end)
		back.Activated:Connect(showList)
		stage(back, 0)

		local links = row(page, "Links", 0, -3, 26, 2, Enum.HorizontalAlignment.Right)
		local function linkButton(name, iconId, fallback, order, action)
			local b, done = iconButton(links, name, iconId, fallback, "quiet", 26, order)
			b.Activated:Connect(function() if action() then done() end end)
		end
		if info.key and info.keyLink then
			linkButton("GetKey", ICON.key, "Key", 1, function() return copyText(info.keyLink, "Key link") end)
		end
		linkButton("SaveFile", ICON.download, "Save", 2, function() return saveInfo(info) end)
		linkButton("CopyLink", ICON.link, "Link", 3, function() return copyText(info.url, "Link") end)
		stage(links, 0)

		local top = 26
		local imgW = math.floor(W * .4)
		local imgH = math.floor(imgW * 9 / 16)
		local hero = picture(page, "Hero", info.image, info.fallback, 12, 28)
		hero.Position = UDim2.fromOffset(0, top)
		hero.Size = UDim2.fromOffset(imgW, imgH)
		stroke(hero, .93)
		stage(hero, 10)
		local colX = imgW + 14

		local title = label(page, "Title", info.title, 17, C.TEXT, UDim2.fromOffset(colX, top - 3), UDim2.new(1, -colX, 0, 22))
		title.Font = Enum.Font.GothamBold
		stage(title)

		local byline = row(page, "Byline", colX, top + 23, 18, 10)
		if info.author then
			local who = hrow(byline, "Author", 1, 18, 6)
			local avatar = picture(who, "Avatar", info.avatar, nil, nil, nil)
			avatar.Size = UDim2.fromOffset(18, 18)
			avatar.LayoutOrder = 1
			autoLabel(who, "Name", info.author, 12, C.TEXT, 2).Font = Enum.Font.GothamBold
			if info.authorVerified then
				local v = icon(who, ICON.verified, nil, 13, BLUE)
				if v then v.LayoutOrder = 3 end
			end
		end
		iconText(byline, "Game", ICON.game, info.game, nil, 12, C.SUB, 2)
		local when = ago(info.updated)
		if when then iconText(byline, "Updated", ICON.clock, when, nil, 12, C.SUB, 3) end
		stage(byline)

		local stats = row(page, "Stats", colX, top + 47, 18, 9)
		local statOrder = 0
		local function statItem(value, unit)
			local n = shortNumber(value)
			if not n then return end
			if statOrder > 0 then
				local line = frame(stats, "Rule", statOrder * 2)
				line.BackgroundColor3 = WHITE
				line.BackgroundTransparency = .86
				line.Size = UDim2.fromOffset(1, 12)
			end
			statOrder += 1
			local item = hrow(stats, "Stat", statOrder * 2 + 1, 18, 4)
			autoLabel(item, "Value", n, 13, C.TEXT, 1).Font = Enum.Font.GothamBold
			autoLabel(item, "Unit", unit, 11, C.DIM, 2)
		end
		statItem(info.views, "views")
		statItem(info.executions, "runs")
		statItem(info.likes, "likes")
		statItem(info.saves, "saves")
		stage(stats)

		local boxH = 40
		local box = frame(page, "Loadstring", 0)
		box.Position = UDim2.fromOffset(colX, top + imgH - boxH)
		box.Size = UDim2.new(1, -colX, 0, boxH)
		box.BackgroundColor3 = WHITE
		box.BackgroundTransparency = .965
		round(box, 11)
		stroke(box, .91)
		local codeX = ICON.code ~= "" and 32 or 12
		local codeIcon = icon(box, ICON.code, UDim2.fromOffset(11, 13), 14, C.DIM)
		local code = label(box, "Code", info.code and codeRich(info.code) or "No loadstring for this script", 11,
			info.code and Color3.fromRGB(230, 230, 230) or C.DIM, UDim2.fromOffset(codeX, 0), UDim2.new(1, -codeX - 44, 1, 0))
		code.Font = Enum.Font.Code
		code.RichText = true
		code.TextTruncate = Enum.TextTruncate.None
		code.ClipsDescendants = true
		local fade = createInstance("UIGradient", {
			Parent = code,
			Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(.78, 0), NumberSequenceKeypoint.new(1, 1),
		}),
		})
		local copy, copied = iconButton(box, "Copy", ICON.copy, "Copy", "soft", 30, 1)
		copy.AnchorPoint = Vector2.new(1, .5)
		copy.Position = UDim2.new(1, -5, .5, 0)
		copy.Activated:Connect(function()
			if copyText(info.code, "Loadstring") then copied() end
		end)
		stage(box)
		if codeIcon then codeIcon.ZIndex = box.ZIndex + 1 end

		local y = top + imgH + 10
		local actions = row(page, "Actions", 0, y, 30, 8)
		local run, runLabel, runIcon = actionButton(actions, "Run", ICON.play, info.patched and "soft" or "primary", 1, 30)
		run.Activated:Connect(function()
			runInfo(info)
			flash(runLabel, "Running")
			if runIcon then pop(runIcon) end
		end)
		if info.likes then
			local likes, _, heart = actionButton(actions, ICON.heart ~= "" and shortNumber(info.likes) or (shortNumber(info.likes) .. " likes"), ICON.heart, "outline", 2, 30)
			if heart then heart.ImageColor3 = RED end
			likes.Activated:Connect(function() if heart then pop(heart, .5) end end)
		end
		if info.discord then
			local discord, copiedInvite = iconButton(actions, "Discord", ICON.discord, "Discord", "outline", 30, 3)
			discord.Activated:Connect(function() if copyText(info.discord, "Discord invite") then copiedInvite() end end)
		end
		local spacer = frame(actions, "Spacer", 4)
		spacer.Size = UDim2.fromOffset(2, 30)
		local order = 4
		local function chip(text, color)
			order += 1
			tag(actions, text, order, color).Size = UDim2.fromOffset(0, 20)
		end
		if info.patched then chip("Patched", RED) end
		if info.verified then chip("Verified", BLUE) end
		chip(info.key and "Key system" or "Keyless")
		if info.ui then chip(info.ui .. " UI") end
		for _, t in info.tags do
			if type(t) == "string" and order < 14 then chip("#" .. t) end
		end
		stage(actions)

		y += 38
		local body = label(page, "About", info.about ~= "" and info.about or "No description yet.", 12,
			info.about ~= "" and C.SUB or C.DIM, UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, math.max(14, H - y)))
		body.TextWrapped = true
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.TextTruncate = Enum.TextTruncate.AtEnd
		stage(body)

		if animate then
			for i, item in staged do reveal(item[1], (i - 1) * .035, item[2]) end
			local heroScale = createInstance("UIScale", { Parent = hero, Scale = .94 })
			tween(heroScale, TweenInfo.new(.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1})
		end
	end

	openDetail = function(info)
		detailSerial += 1
		local mine = detailSerial
		if not detail.Visible then listScroll = scroll.CanvasPosition end
		searchBox:ReleaseFocus()
		scroll.Visible = false
		detail.Visible = true
		renderDetail(info, true)
		task.spawn(function()
			local full = fetchDetail(info)
			if not full or mine ~= detailSerial or not detail.Parent then return end
			for k, v in info do if full[k] == nil then full[k] = v end end
			if full.about == "" then full.about = info.about end
			task.wait(.4)
			if mine ~= detailSerial or not detail.Parent then return end
			renderDetail(full, false)
		end)
	end

	local alive = true
	local serial = 0
	local committed = nil
	local doSearch
	local rowCount = 0

	local function clearRows()
		for _, child in scroll:GetChildren() do
			if child.Name:match("^Script_") then child:Destroy() end
		end
		clearSkeletons()
		rowCount = 0
	end
	local function setEmpty(title, body, canRetry)
		local was = empty.Visible
		empty.Visible = title ~= nil
		emptyTitle.Text = title or ""
		emptyBody.Text = body or ""
		retry.Visible = canRetry == true
		if empty.Visible and not was then reveal(empty, 0, 0) end
	end
	local function highlight(text, query)
		local s, e = text:lower():find(query:lower(), 1, true)
		if not s or query == "" then return esc(text) end
		return '<font color="#A0A0A0">' .. esc(text:sub(1, s - 1)) .. "</font>" .. esc(text:sub(s, e))
			.. '<font color="#A0A0A0">' .. esc(text:sub(e + 1)) .. "</font>"
	end
	local shownSuggestions = ""
	local function renderSuggestions(query, scripts)
		local names, seen, q = {}, {[query:lower()] = true}, query:lower()
		for _, info in scripts or {} do
			local name = info.game
			if #names < 4 and name ~= "Universal" and not seen[name:lower()] and name:lower():find(q, 1, true) then
				seen[name:lower()] = true
				names[#names + 1] = name
			end
		end
		local show = query ~= "" and query ~= committed and #names > 0
		if show then table.insert(names, 1, query) end
		local key = show and table.concat(names, "\n") or ""
		if key == shownSuggestions then return end
		shownSuggestions = key
		for _, child in suggestions:GetChildren() do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		suggestions.Visible = show
		divider.Visible = show
		if not show then return end
		local x = ICON.suggest ~= "" and 42 or 14
		for i, name in names do
			local s = button(suggestions, "Suggestion_" .. i, UDim2.new(1, 0, 0, 38))
			s.LayoutOrder = i
			round(s, 10)
			hover(s, 1, .955)
			icon(s, ICON.suggest, UDim2.fromOffset(14, 11), 16, C.DIM)
			local t = label(s, "Text", highlight(name, query), 14, C.TEXT, UDim2.fromOffset(x, 0), UDim2.new(1, -x - 12, 1, 0))
			t.RichText = true
			t.Font = Enum.Font.GothamBold
			s.Activated:Connect(function()
				committed = name
				searchBox.Text = name
				searchBox:ReleaseFocus()
				doSearch(name, true)
			end)
			reveal(s, (i - 1) * .03, 0)
		end
		reveal(divider, #names * .03, 0)
	end

	doSearch = function(query, commit, live)
		query = trim(query)
		serial += 1
		local mine, provider = serial, activeApi
		if commit then committed = query end
		if commit or query == "" then renderSuggestions(query, nil) end
		sectionTitle.Text = query == "" and "Recent uploads" or "Scripts"
		sectionCount.Text = "Loading"
		if not httpReq then
			sectionCount.Text = ""
			setEmpty("Search unavailable", "Your executor does not provide an HTTP request function.")
			return
		end
		if rowCount == 0 then setEmpty(nil) showSkeletons() end
		task.spawn(function()
			local scripts = fetchScripts(provider, query)
			if not alive or mine ~= serial then return end
			clearRows()
			scroll.CanvasPosition = Vector2.zero
			if live then renderSuggestions(query, scripts) end
			if not scripts then
				sectionCount.Text = ""
				setEmpty("Couldn't load scripts", "Try again or choose another source above.", true)
				return
			end
			for i, info in scripts do
				rowCount += 1
				local _, card = scriptRow(scroll, info, 10 + rowCount)
				reveal(card, math.min((i - 1) * .035, .35), 10)
			end
			sectionCount.Text = rowCount == 1 and "1 script" or (rowCount .. " scripts")
			if rowCount == 0 then
				setEmpty("No scripts found", query == "" and "Nothing recent from this source. Try the other one above." or "Try a different script or game name, or switch source.")
			else
				setEmpty(nil)
			end
		end)
	end

	for key, item in providerButtons do
		item.button.Activated:Connect(function()
			if activeApi == key then return end
			activeApi = key
			showList()
			refreshSources()
			clearRows()
			doSearch(searchBox.Text, true)
		end)
	end
	local typingSerial = 0
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local query = trim(searchBox.Text)
		clearButton.Visible = searchBox.Text ~= ""
		if query == committed then return end
		showList()
		typingSerial += 1
		local mine = typingSerial
		task.delay(.3, function()
			if alive and mine == typingSerial and trim(searchBox.Text) == query then
				if query == "" then doSearch("", true) else doSearch(query, false, true) end
			end
		end)
	end)
	searchBox.FocusLost:Connect(function(enter)
		if enter then
			showList()
			typingSerial += 1
			doSearch(searchBox.Text, true)
		end
	end)
	clearButton.Activated:Connect(function()
		typingSerial += 1
		showList()
		committed = ""
		searchBox.Text = ""
		doSearch("", true)
	end)
	retry.Activated:Connect(function() doSearch(searchBox.Text, true) end)
	panel.Destroying:Connect(function()
		alive = false
		serial += 1
		typingSerial += 1
		detailSerial += 1
	end)
	task.defer(function() if alive then doSearch("", true) end end)
end
