return function(env)
local _nvL = env._nvL
local _safeLoadstring = env._safeLoadstring
	local MOLTO_URL = "https://molto.pages.dev/source.lua"
	local MAP = {megaphone="megaphone-24-filled",trophy="trophy-24-filled",chevronleft="chevron-left-24-filled",delete="delete-24-filled",target="target-24-filled",reset="arrow-reset-24-filled",resize="resize-24-filled",personheart="person-heart-24-filled",spectate="video-person-24-filled",snowflake="weather-snowflake-24-filled",personleft="person-arrow-left-24-filled",prohibited="prohibited-24-filled",leaf="leaf-three-24-filled",beer="drink-beer-24-filled",rotate="arrow-rotate-clockwise-24-filled",pulse="pulse-24-filled",keyboard="keyboard-24-filled",keycommand="key-command-24-regular",import="arrow-import-24-filled",doclist="document-bullet-list-24-filled",add="add-24-filled",subtract="subtract-24-filled",chevronright="chevron-right-24-filled",home="home-24-filled",rejoin="arrow-sync-24-filled",hop="arrow-swap-24-filled",search="search-24-filled",clear="dismiss-circle-24-filled",back="chevron-left-24-filled",verified="checkmark-starburst-24-filled",game="games-24-filled",clock="clock-24-filled",eye="eye-24-filled",code="code-24-filled",copy="copy-24-filled",check="checkmark-24-filled",play="play-24-filled",download="arrow-download-24-filled",link="link-24-filled",key="key-24-filled",heart="heart-24-filled",compass="compass-northwest-24-filled",library="library-24-filled",star="star-24-filled",walk="person-walking-24-filled",playcircle="play-circle-24-filled",record="record-24-filled",live="live-24-filled",stop="stop-24-filled",speed="top-speed-24-filled",settings="settings-24-filled",brush="paint-brush-24-filled",shield="shield-lock-24-filled",wrench="wrench-24-filled",previous="previous-24-filled",["next"]="next-24-filled",pause="pause-24-filled",shuffle="arrow-shuffle-24-filled",note="music-note-2-24-filled",sparkle="sparkle-24-filled",flash="flash-24-filled",people="people-24-filled",server="server-24-filled",chevrondown="chevron-down-24-filled",chevronup="chevron-up-24-filled",apps="apps-24-filled",toggle="toggle-right-48-filled",person="person-48-filled",run="run-24-filled",laugh="emoji-laugh-24-filled",more="more-horizontal-24-filled",["goto"]="arrow-right-circle-24-filled",eyeoff="eye-off-24-filled",mute="speaker-none-24-filled",esp="scan-object-24-filled",speaker="speaker-2-24-filled",image="image-24-filled",arrowup="arrow-up-24-filled",arrowright="arrow-right-24-filled",location="location-24-filled",video="video-24-filled",edit="edit-24-filled",camera="camera-24-filled",move="arrow-move-24-filled",eyetracking="eye-tracking-on-24-filled",inboxdismiss="mail-inbox-dismiss-24-filled",addsquare="add-square-24-filled",beaker="beaker-24-filled",dismiss="dismiss-24-filled",docsearch="document-search-24-filled",branch="branch-24-filled",mic="mic-24-filled",micoff="mic-off-24-filled",crown="crown-24-filled",fingerprint="fingerprint-24-filled",globe="globe-24-filled",script="script-24-filled",puzzle="puzzle-piece-24-filled",lyrics="comment-quote-24-filled",heartline="heart-24-regular",laptop="laptop-24-filled",phone="phone-24-filled",devspeaker="speaker-2-24-filled",tv="tv-24-filled",devices="desktop-24-filled",rewind="rewind-24-filled",fastforward="fast-forward-24-filled",speakerlow="speaker-0-24-filled",list="list-24-filled",popout="open-24-filled",power="power-24-filled",mimic="person-sync-24-filled",bug="bug-24-filled",transition="arrow-routing-24-filled",airplane="airplane-24-filled",rocket="rocket-24-filled",hatgrad="hat-graduation-24-filled",balloon="balloon-24-filled",cloud="cloud-24-filled",door="door-24-filled",bounce="arrow-bounce-24-filled",water="water-24-filled",car="vehicle-car-24-filled",glasses="glasses-24-filled",wifiwarn="wifi-warning-24-filled",shieldcheck="shield-checkmark-24-filled",shieldtask="shield-task-24-filled",timer="timer-24-filled",cursorclick="cursor-click-24-filled",sun="weather-sunny-24-filled",bulb="lightbulb-24-filled",moon="weather-moon-24-filled",fog="weather-fog-24-filled",cube="cube-24-filled",headphones="headphones-24-filled",backpack="backpack-24-filled",arrowdown="arrow-down-24-filled",layer="layer-24-filled",sport="sport-24-filled",takeoff="airplane-take-off-24-filled",autofit="arrow-autofit-height-24-filled",scancamera="scan-camera-24-filled",seat="seat-24-filled",seatadd="seat-add-24-filled",synccircle="arrow-sync-circle-24-filled",rotateccw="arrow-rotate-counterclockwise-24-filled",locationadd="location-add-24-filled",locationarrow="location-arrow-24-filled",locationdismiss="location-dismiss-24-filled",locationoff="location-off-24-filled",locationtarget="location-target-square-24-filled",map="map-24-filled",pin="pin-24-filled",clipnumber="clipboard-number-123-24-filled",peopleadd="people-add-24-filled",peoplesubtract="people-subtract-24-filled",info="info-24-filled",network="network-check-24-filled",gauge="gauge-24-filled",zoomin="zoom-in-24-filled",lockopen="lock-open-24-filled",lockclosed="lock-closed-24-filled",shielddismiss="shield-dismiss-24-filled",storm="weather-thunderstorm-24-filled",cubetree="cube-tree-24-filled",boardsearch="developer-board-search-24-filled",devtools="window-dev-tools-24-filled",moneyoff="money-off-24-filled",money="money-24-filled",cart="cart-24-filled",fire="fire-24-filled",maximize="arrow-maximize-24-filled",checkcircle="checkmark-circle-24-filled",undo="arrow-undo-24-filled",surprise="emoji-surprise-24-filled",handright="hand-right-24-filled",handleft="hand-left-24-filled",bed="bed-24-filled",accessibility="accessibility-24-filled",food="food-24-filled",personprohibited="person-prohibited-24-filled",personavailable="person-available-24-filled",apple="food-apple-24-filled",egg="food-egg-24-filled",carrot="food-carrot-24-filled",personoff="person-circle-off-24-filled",bot="bot-24-filled",persontag="person-tag-24-filled",numbersymbol="number-symbol-24-filled",personadd="person-add-24-filled",persondelete="person-delete-24-filled",peopleteam="people-team-24-filled",peoplesearch="people-search-24-filled",peopleswap="people-swap-24-filled",personsearch="person-search-24-filled",calendarperson="calendar-person-24-filled",personcircle="person-circle-24-filled",heartbroken="heart-broken-24-filled",filmplay="filmstrip-play-24-filled",filmstrip="filmstrip-24-filled",emoji="emoji-24-filled",emojiadd="emoji-add-24-filled",hanger="clothes-hanger-24-filled",square="square-24-filled",dismisssquare="dismiss-square-24-filled",chat="chat-24-filled",chatcursor="chat-cursor-24-filled",chatoff="chat-off-24-filled",personchat="person-chat-24-filled",micprohibited="mic-prohibited-24-filled",micpulse="mic-pulse-24-filled",micsparkle="mic-sparkle-24-filled",micsync="mic-sync-24-filled",alert="alert-24-filled",brightlow="brightness-low-24-filled",brighthigh="brightness-high-24-filled",sunhigh="weather-sunny-high-24-filled",sparkleoff="sparkle-off-24-filled",imageoff="image-off-24-filled",toolbox="toolbox-24-filled",toolset="wrench-screwdriver-24-filled",wand="wand-24-filled",flow="flow-24-filled",repeatall="arrow-repeat-all-24-filled",keyboardoff="keyboard-off-24-filled",refresh="arrow-clockwise-24-filled",addcircle="add-circle-24-filled",subtractcircle="subtract-circle-24-filled",plugconnected="plug-connected-24-filled"}
	local REMOTE = {discord = "https://img.icons8.com/ios-filled/100/FFFFFF/discord-logo.png"}
	local sprites, pending, ready = {}, {}, false
	local function hideGlyph(img)
		local g = img:FindFirstChild("NvGlyph")
		if g then g.Visible = false end
	end
	local function plain(img, image)
		hideGlyph(img)
		img.Image = image
		img.ImageRectOffset = Vector2.zero
		img.ImageRectSize = Vector2.zero
	end
	local function glyph(img)
		local g = img:FindFirstChild("NvGlyph")
		if g then return g end
		g = Instance.new("TextLabel")
		g.Name = "NvGlyph"
		g.BackgroundTransparency = 1
		g.BorderSizePixel = 0
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.fromScale(0.5, 0.5)
		g.Size = UDim2.fromScale(1, 1)
		g.TextScaled = true
		g.Text = ""
		g.Visible = false
		g.ZIndex = img.ZIndex
		g:SetAttribute("NvNoTone", true)
		local function sync()
			g.TextColor3 = img.ImageColor3
			g.TextTransparency = img.ImageTransparency
		end
		img:GetPropertyChangedSignal("ImageColor3"):Connect(sync)
		img:GetPropertyChangedSignal("ImageTransparency"):Connect(sync)
		img:GetPropertyChangedSignal("ZIndex"):Connect(function() g.ZIndex = img.ZIndex end)
		img:GetPropertyChangedSignal("Image"):Connect(function()
			if img.Image ~= "" then g.Visible = false end
		end)
		sync()
		g.Parent = img
		return g
	end
	function _G._nv_fluentIcon(name)
		if type(name) == "string" and (MAP[name] or REMOTE[name]) and (not ready or sprites[name]) then return name end
		return ""
	end
	function _G._nv_setIcon(img, name)
		if typeof(img) ~= "Instance" then return end
		if type(name) ~= "string" or name == "" then
			pending[img] = nil
			img:SetAttribute("NvIcon", nil)
			plain(img, "")
			return
		end
		local head = string.sub(name, 1, 8)
		if head == "rbxasset" or head == "rbxthumb" then
			pending[img] = nil
			img:SetAttribute("NvIcon", nil)
			plain(img, name)
			return
		end
		img:SetAttribute("NvIcon", name)
		local s = sprites[name]
		if s then
			pending[img] = nil
			if s[4] then
				plain(img, "")
				local g = glyph(img)
				if g.FontFace ~= s[4] then g.FontFace = s[4] end
				if g.Text ~= s[5] then g.Text = s[5] end
				g.Visible = true
				return
			end
			hideGlyph(img)
			img.Image = s[1]
			img.ImageRectOffset = s[2]
			img.ImageRectSize = s[3]
			return
		end
		if (MAP[name] or REMOTE[name]) and not ready then pending[img] = true end
		plain(img, "")
	end
	function _G._nv_lazyFluent(img, name)
		if img then _G._nv_setIcon(img, name) end
	end
	if _nvL.iconQueue then
		for img, name in _nvL.iconQueue do _G._nv_setIcon(img, name) end
		_nvL.iconQueue = nil
	end
	_G._nv_moltoReady = false
	local CACHE = "Yunk/molto_source.lua"
	local function readCache()
		local ok, data = pcall(function()
			if type(isfile) == "function" and type(readfile) == "function" and isfile(CACHE) then
				return readfile(CACHE)
			end
		end)
		return ok and type(data) == "string" and #data > 32 and data or nil
	end
	local function writeCache(body)
		pcall(function()
			if type(isfolder) == "function" and not isfolder("Yunk") then makefolder("Yunk") end
			if type(writefile) == "function" then writefile(CACHE, body) end
		end)
	end
	task.spawn(function()
		local molto
		local body = readCache()
		if not body then
			for attempt = 1, 4 do
				pcall(function()
					local got = _nvL._nvHttpGet(MOLTO_URL, { minLen = 32, expect = "lua", retries = 2, retryDelay = 0.8 })
					if type(got) == "string" and #got > 32 then body = got end
				end)
				if body or attempt == 4 then break end
				task.wait(attempt * 1.2)
			end
			if body then writeCache(body) end
		end
		if body then
			pcall(function()
				-- Use the provider's rbxassetid sheets/fonts instead of downloading every sheet PNG on startup.
				body = body:gsub("useCustomSprites = pcall%(function%(%)", "useCustomSprites = false and pcall(function()", 1)
				local chunk = _safeLoadstring(body)
				if not chunk then return end
				local ok, lib = pcall(chunk)
				if ok and type(lib) == "table" and type(lib.GetAsset) == "function" then molto = lib end
			end)
		end
		if molto then
			local byProvider = {}
			for _, id in MAP do
				local provider, name = string.match(id, "^(%w+):(.+)$")
				provider = provider or "fluent"
				byProvider[provider] = byProvider[provider] or {}
				table.insert(byProvider[provider], name or id)
			end
			for provider, names in byProvider do pcall(molto.PreloadAsync, names, provider) end
			for key, id in MAP do
				local provider, name = string.match(id, "^(%w+):(.+)$")
				local ok, a = pcall(molto.GetAsset, name or id, provider or "fluent")
				if ok and type(a) == "table" and type(a.Url) == "string" and a.Url ~= "" then
					local face = typeof(a.FontFace) == "Font" and type(a.Text) == "string" and a.FontFace or nil
					sprites[key] = {a.Url, a.ImageRectOffset, a.ImageRectSize, face, face and a.Text or nil}
				end
			end
		end
		for key, url in REMOTE do
			pcall(function()
				local file = "Yunk/icon_" .. key .. ".png"
				if not isfile(file) then
					local body2 = _nvL._nvHttpGet(url, { minLen = 64, retries = 1, retryDelay = 0.6 })
					if type(body2) ~= "string" or body2:sub(1, 8) ~= "\137PNG\r\n\26\n" then return end
					if not isfolder("Yunk") then makefolder("Yunk") end
					writefile(file, body2)
				end
				local asset = getcustomasset(file)
				if type(asset) == "string" and asset ~= "" then sprites[key] = {asset, Vector2.zero, Vector2.zero} end
			end)
		end
		ready = true
		_G._nv_moltoReady = true
		local queued = pending
		pending = {}
		for img in queued do
			local name = img:GetAttribute("NvIcon")
			if type(name) == "string" and name ~= "" then pcall(_G._nv_setIcon, img, name) end
		end
	end)
end
