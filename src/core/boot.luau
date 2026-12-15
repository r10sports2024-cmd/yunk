return function(env)
local C = env.C
local _fab = env._fab
local _fabIcon = env._fabIcon
local _genv = env._genv
local _isMobile = env._isMobile
local _nvL = env._nvL
local _nv_createTabFrame = env._nv_createTabFrame
local _nv_ensureTabBuilt = env._nv_ensureTabBuilt
local contentFrames = env.contentFrames
local createInstance = env.createInstance
	_G._nv_bootPulse = os.clock()
	local DIR = "Yunk/cache"
	local function stage(text)
		_G._nv_bootPulse = os.clock()
		if _G._nv_ls_setstage then _G._nv_ls_setstage(text)
		elseif _G._nv_ls_status then _G._nv_ls_status.Text = text end
	end
	local function ensureDir()
		pcall(function()
			if type(makefolder) ~= "function" then return end
			if type(isfolder) ~= "function" or not isfolder("Yunk") then makefolder("Yunk") end
			if not isfolder(DIR) then makefolder(DIR) end
		end)
	end
	local function flagOn(name)
		if type(isfile) ~= "function" or type(readfile) ~= "function" then return false end
		local ok, body = pcall(function()
			local path = DIR .. "/" .. name .. ".txt"
			if not isfile(path) then return "" end
			return readfile(path)
		end)
		return ok and body == "1"
	end
	local function flagSet(name, on)
		ensureDir()
		pcall(function()
			if type(writefile) == "function" then
				writefile(DIR .. "/" .. name .. ".txt", on and "1" or "0")
			end
		end)
	end
	local function preload(urls)
		local probes = {}
		for i = 1, #urls do
			probes[i] = createInstance("ImageLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(1, 1),
				Image = urls[i],
			})
		end
		local finished = false
		task.spawn(function()
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(probes)
			end)
			for i = 1, #probes do
				pcall(function() probes[i]:Destroy() end)
			end
			finished = true
		end)
		local t0 = os.clock()
		while not finished and os.clock() - t0 < 4 do
			_G._nv_bootPulse = os.clock()
			task.wait(0.05)
		end
	end
	local bootOk, bootErr = pcall(function()
		stage("Loading resources..")
		task.wait()
		local iconAt = os.clock()
		while not _G._nv_moltoReady and os.clock() - iconAt < 4 do
			_G._nv_bootPulse = os.clock()
			task.wait(0.05)
		end
		if not flagOn("artwork") then
			stage("Loading resources..")
			local urls = {}
			local cfg = type(_genv) == "table" and _genv.YunkArtwork or nil
			local function push(id)
				local digits = tostring(id or ""):match("%d+")
				if digits then urls[#urls + 1] = "rbxassetid://" .. digits end
			end
			if type(cfg) == "table" then
				push(cfg.Home)
				push(cfg.Commands)
				push(cfg.Players)
				push(cfg.Scripts)
				push(cfg.Music)
				push(cfg.Plus)
				push(cfg.Settings)
			end
			if #urls == 0 then push("85244670418453") end
			if _nvL.lp and _nvL.lp.UserId then
				urls[#urls + 1] = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(_nvL.lp.UserId) .. "&w=150&h=150"
			end
			_G._nv_bootPulse = os.clock()
			preload(urls)
			flagSet("artwork", true)
			task.wait()
		end
		stage("Loading resources..")
		task.wait()
		if not contentFrames[1] then _nv_createTabFrame(1, false) end
		local homeOk = _nv_ensureTabBuilt(1) == true
		flagSet("home", homeOk)
		_G._nv_bootPulse = os.clock()
		task.wait()
	end)
	if not bootOk then warn("Yunk boot: " .. tostring(bootErr)) end
	_G._nv_bootHold = false
	_G._nv_bootDone = true
	_G._nv_bootPulse = os.clock()
	if not _G._nvDiscordHoldUi then
		_nvL.isOpen = true
		_nvL._savedTabIndex = _nvL.firstTab and _nvL.firstTab() or 1
		if _G._nv_setWrapVisible then _G._nv_setWrapVisible(true) end
		if _isMobile then
			_fab.Visible = true
			_fabIcon.ImageColor3 = C.ACCENT
		end
	end
	stage("Loading resources..")
	task.wait()
	pcall(function() if _G._nv_ls_fade then _G._nv_ls_fade() end end)
	task.delay(0.75, function()
		_G._nv_homeReady = true
	end)
end
