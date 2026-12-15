return function(env)
	local ICONS = {
		fly = "airplane", togglefly = "airplane", flyspeed = "takeoff", superfly = "rocket", hatfly = "hatgrad", helicopter = "rotate",
		float = "balloon", togglefloat = "balloon", airwalk = "cloud", swim = "water", zip = "fastforward",
		noclip = "door", togglenoclip = "door", clip = "door",
		infjump = "bounce", loopjp = "bounce", jump = "bounce", nojumpcooldown = "bounce",
		speed = "speed", loopws = "speed", hipheight = "autofit", fov = "scancamera",
		drift = "car", wheelctrl = "car", hamster = "sport", walltp = "arrowup",
		creepywalk = "walk", stationarywalk = "walk", sitwalk = "seat", walkto = "walk", pathfind = "transition", unfollow = "personleft",
		orbit = "synccircle", spin = "rotate", spasm = "pulse", sexyflip = "rotateccw", firework = "sparkle",

		["goto"] = "goto", ftp = "location", tptool = "location",
		setwaypoint = "locationadd", gotowaypoint = "locationarrow", deletewaypoint = "locationdismiss", clearwaypoints = "locationoff",
		waypoints = "map", waypointtool = "pin", position = "locationtarget", copycoords = "clipnumber",
		rejoin = "rejoin", serverhop = "hop", shmost = "peopleadd", shlowest = "peoplesubtract", join = "globe",
		jobid = "link", serverinfo = "info", ping = "network", fps = "gauge",

		freecam = "camera", freecamspeed = "fastforward", fcspeed = "fastforward", fcgoto = "goto",
		spectate = "spectate", viewpart = "eye", stare = "eye", stalk = "eye", starenear = "eyetracking",
		inviscam = "eyeoff", invisible = "eyeoff", hide = "eyeoff", unhide = "eye",
		maxzoom = "zoomin", unlockcam = "lockopen", shiftlock = "lockclosed",
		esp = "esp", xray = "glasses", aimbot = "target", reach = "resize", radar = "compass",

		raknet = "server", fakelag = "wifiwarn", rewind = "rewind", timestop = "pause", freeze = "snowflake",
		antikick = "shieldcheck", antifling = "shield", antisit = "shieldtask", antiteleport = "shieldtask", antiafk = "timer",
		adonisbypass = "shielddismiss", naturaldisastergodmode = "storm",
		dex = "cubetree", remotespy = "bug", cobalt = "boardsearch", iy = "script", console = "devtools",
		nosales = "moneyoff",
		fireproximityprompts = "fire", fireproximitypromptsfind = "search", noproximitypromptlimits = "maximize",
		instantproximityprompts = "flash", disableproximityprompts = "prohibited", enableproximityprompts = "checkcircle",
		fireclickdetectors = "cursorclick",

		fling = "shuffle", loopfling = "shuffle", touchfling = "flash", clickfling = "cursorclick",
		annoy = "laugh", attach = "link", fakeout = "undo", suck = "surprise", jerk = "handright",
		bang = "heart", bang2 = "heart", facebang = "personheart", facebang2 = "personheart",
		headsit = "seatadd", headsit2 = "seatadd", shouldersit = "people", shouldersit2 = "people",
		backpack = "backpack", backpack2 = "backpack", carpet = "bed",
		headstand = "accessibility", headstand2 = "accessibility", asseat = "food", asseat2 = "food",
		delete = "personprohibited", loopdelete = "personprohibited", recover = "personavailable",

		nilchar = "personoff", char = "mimic", npc = "bot", stopnpc = "bot", copyuser = "persontag", copyname = "persontag", copyid = "numbersymbol",
		friend = "personadd", unfriend = "persondelete", friends = "peopleteam", findfriendgroups = "peoplesearch", switchteam = "peopleswap",
		inspect = "personsearch", age = "calendarperson", profile = "personcircle", clearprofiles = "persondelete",
		reset = "heartbroken", respawn = "reset", reanim = "run",
		anim = "filmplay", enableanims = "filmplay", animbundle = "filmstrip", stopanim = "stop", disableanims = "prohibited",
		ugc = "emoji", ugc2 = "emoji", copyemote = "emojiadd",
		wear = "hanger", clearwearing = "hanger", naked = "hanger", nohats = "hatgrad", hats = "hatgrad", drophats = "hatgrad",
		sit = "seat", enablesit = "seat", disablesit = "prohibited", platform = "square", removebaseplate = "dismisssquare", infbaseplate = "layer",

		chatedit = "chatcursor", chatmute = "chatoff", unchatmute = "chat", whisper = "personchat",
		mute = "micprohibited", unmute = "mic", mutevc = "micoff", unmutevc = "mic", muteallvc = "micoff", unmuteallvc = "mic",
		listen = "headphones", vcbooster = "micpulse", vcbypasser = "micsparkle", vcb2 = "micsync",
		player = "note", volume = "speaker", discord = "peopleteam", xnotify = "alert",

		antilag = "speed", unantilag = "speed", fullbright = "sun", nofullbright = "brightlow", day = "sun", night = "moon", time = "clock",
		brightness = "brighthigh", loopbrightness = "brighthigh", gamma = "sunhigh", loopgamma = "sunhigh",
		light = "bulb", lights = "bulb", nolights = "moon", globalshadows = "moon",
		nofog = "fog", loopnofog = "fog", noeffect = "sparkleoff", loopnoeffect = "sparkleoff",
		shaders = "brush", skybox = "image", plastic = "cube", texturebp = "image", untexturebp = "imageoff",
		gravity = "arrowdown", nogravity = "arrowup", resetgravity = "reset",

		autograbtools = "wrench", grabtools = "handleft", droptools = "download", equiptools = "toolbox", btools = "toolset", hoverinventory = "backpack",
		generate = "wand", automate = "flow", autoexecute = "playcircle", r = "repeatall",
		enablebinds = "keyboard", disablebinds = "keyboardoff",
		clearsettings = "settings",
		plugins = "puzzle", reloadplugins = "refresh", addplugin = "addcircle", removeplugin = "subtractcircle",

		cframefly = "airplane", vfly = "car", vehiclespeed = "car", tpup = "arrowup", tpdown = "arrowdown", thru = "arrowright",
		tppos = "locationtarget", offset = "move", flashback = "rewind", autoflashback = "rewind", edgejump = "bounce", flyjump = "takeoff",
		climb = "arrowup", jumpboost = "bounce", nofall = "shieldcheck", antiknockback = "shield", antianchor = "shieldtask", antitrip = "shieldtask",
		strengthen = "cube", weaken = "balloon", loopgoto = "goto", pulsetp = "flash",
		torandom = "shuffle", scare = "surprise", creep = "eyetracking", lookat = "target", headsize = "resize",
		gotocamera = "camera", fixcam = "reset", camdistance = "zoomin", minzoom = "zoomin", loopfov = "scancamera",
		equiptool = "wrench", usetools = "toolbox", grippos = "handright", aura = "sparkle", handlekill = "target",
		firetouchinterests = "cursorclick", touchgoto = "goto", promptgoto = "goto", clickgoto = "goto",
		autoprompt = "fire", autofireclick = "cursorclick", autotouch = "flash", noclickdetectorlimits = "maximize",
		deletepart = "delete", deleteclass = "delete", autodelete = "delete", deleteinvis = "eyeoff", showinvis = "eye",
		gotopart = "goto", gotomodel = "goto", bringparts = "handleft", freezeparts = "snowflake", tpparts = "shuffle", blackhole = "storm",
		removeterrain = "layer", removeads = "imageoff", npcesp = "bot", itemesp = "esp", partesp = "esp", chams = "eye", showhitboxes = "cube",
		hovername = "persontag", bringnpcs = "bot", killnpcs = "bot", flingnpcs = "bot", sitnpcs = "seat", npcfollow = "bot",
		autorejoin = "rejoin", cancelteleport = "dismiss",
		pinghop = "network", clearerror = "clear", gameinfo = "info", creatorid = "numbersymbol",
		chat = "chat", spam = "chatcursor", spamspeed = "timer", chatlogs = "doclist", joinlogs = "peopleadd",
		muteboombox = "mute", stealaudio = "note", copyanimid = "filmplay",
		addalias = "keycommand", removealias = "keycommand", updates = "megaphone", suggested = "trophy", irltime = "clock", unirltime = "clock", loopday = "sun", unloopday = "sun", loopnight = "moon", unloopnight = "moon", restorelighting = "reset", gotospawn = "home", walktopart = "walk", autofollow = "people", unautofollow = "people", pathfindwalkto = "map", clearhats = "hanger", freemouse = "cursorclick", unfreemouse = "cursorclick", sensitivity = "gauge", streamermode = "eyeoff", unstreamermode = "eyeoff", gameid = "game", robloxversion = "info", instances = "cubetree", playingaudios = "speaker", notify = "alert", timedcmd = "timer", cmdinfo = "info", ambient = "bulb", atmosphere = "fog", nightmare = "moon", darkbubbles = "chat", noarms = "personoff", nolegs = "personoff", nolimbs = "personoff", hidename = "eyeoff", removecustomnametag = "persontag", displaynames = "persontag", material = "brush", antitouch = "shield", copydisplay = "copy", deletetools = "delete", deleteselectedtool = "delete", removespecifictool = "delete", copytools = "backpack", promptwalls = "cursorclick", partname = "cube", gotonpcs = "bot", seat = "seat", vehicleseat = "car", crosshair = "target", animdata = "filmplay", testaudio = "headphones", supermute = "mute", invitefriends = "personadd", exit = "power", teleporttoplace = "airplane", combonew = "add", combo = "flash", combos = "list", combodel = "delete", firekey = "keyboard", autokeypress = "keyboard", uwuify = "emoji", modelesp = "esp", folderesp = "esp", unnightmare = "moon", undarkbubbles = "chat", unnoarms = "personoff", unnolegs = "personoff", unnolimbs = "personoff", unhidename = "eyeoff", undisplaynames = "persontag", unantitouch = "shield", unpromptwalls = "cursorclick", unpartname = "cube", uncrosshair = "target", unsupermute = "mute", unautokeypress = "keyboard", unmodelesp = "esp", unfolderesp = "esp",
		promptesp = "esp", clickesp = "cursorclick", touchesp = "handright", seatesp = "seat", walktowaypoint = "walk", tweenwaypoint = "locationarrow", hidewaypoints = "locationoff", gotoclass = "cubetree", tweengotopart = "cube", tweengotomodel = "cube", serverlist = "server", health = "heart", droptool = "arrowdown", toolview = "toolbox", preventtools = "prohibited", disabledrops = "lockclosed", notoolanim = "handright", futurelighting = "bulb", reverb = "speaker", farlabels = "zoomin", guidelete = "dismisssquare", aliases = "keycommand", toggle = "toggle", nopausescreen = "pause", enablereset = "reset", hideplayerlist = "people", hidebackpack = "backpack", hidehealthbar = "heartbroken", hideemotes = "emoji", unpromptesp = "esp", unclickesp = "cursorclick", untouchesp = "handright", unseatesp = "seat", unhidewaypoints = "locationoff", unpreventtools = "prohibited", undisabledrops = "lockclosed", unnotoolanim = "handright", unfuturelighting = "bulb", unfarlabels = "zoomin", unguidelete = "dismisssquare", unnopausescreen = "pause", unhideplayerlist = "people", unhidebackpack = "backpack", unhidehealthbar = "heartbroken", unhideemotes = "emoji", autowalk = "walk", bunnyhop = "bounce", rejoinhere = "rejoin", shiftlockkey = "keyboard", classesp = "esp", staffcheck = "shieldcheck", clearwater = "water", showplayerlist = "people", showbackpack = "backpack", showhealthbar = "heart", showemotes = "emoji", unautowalk = "walk", unbunnyhop = "bounce", unclassesp = "esp", unclearwater = "water", unshowplayerlist = "people", unshowbackpack = "backpack", unshowhealthbar = "heart", unshowemotes = "emoji",
		giant = "maximize", tinymode = "resize", headscale = "resize", longneck = "arrowup", outline = "esp", rainbowbody = "brush",
		ghostbody = "eyeoff", noface = "emoji", headless = "personoff", potato = "food", bodyangle = "rotate", ragdollself = "accessibility",
		spinhats = "hatgrad", dance = "run", wave = "handright", point = "handright", cheer = "people", laugh = "laugh", frontflip = "rotateccw",
		confetti = "sparkle", discoball = "bulb", earthquake = "storm", snow = "snowflake", trail = "flash", clone = "mimic", unclone = "mimic",
		balloonfloat = "balloon", topdown = "camera", sidecam = "camera", tiltcam = "rotate", cameraoffset = "move", viewloop = "spectate",
		zoomfov = "zoomin", lookback = "back", cinematic = "video", orbitcam = "synccircle", colorcorrect = "brush", saturation = "brush",
		blur = "fog", nightvision = "glasses", foghue = "fog", sunangle = "sunhigh", daycycle = "clock", rainbowsky = "brighthigh", nosky = "cloud",
		lighting = "bulb", glide = "airplane", moonwalk = "walk", tweenpos = "transition", sprint = "speed", wiggle = "pulse", velocity = "fastforward",
		groundpound = "arrowdown", walkonwalls = "walk", rocketjump = "rocket", lunge = "fastforward", dash = "flash", wallrun = "walk",
		gotopartnext = "goto", partsize = "resize", bringmodel = "handleft", gotofolder = "map", viewpartfind = "eye", spinpart = "rotate",
		materialswap = "cube", colorpart = "brush", ghostpart = "eyeoff", countparts = "numbersymbol", saveoutfit = "hanger", copyoutfit = "hanger",
		loadoutfit = "hanger", outfits = "hanger", toolspin = "rotate", autoequip = "wrench", toollist = "toolbox", copyavatarlink = "link",
		lookup = "personsearch", playercount = "people", findplayer = "locationtarget", whois = "persontag", premiumcheck = "crown", teamlist = "peopleteam",
		nearest = "goto", farthest = "goto", chatcolor = "chat", bubblechat = "chat", hidechat = "chatoff", copyjoinscript = "link", rejoinlast = "rejoin",
		memusage = "gauge", sessiontime = "timer", calc = "numbersymbol", stopwatch = "timer", alarm = "clock", coinflip = "shuffle", dice = "shuffle",
		randomnumber = "numbersymbol", notes = "edit", favgame = "star", savedgames = "game", cmdhistory = "rewind", clearhistory = "delete", loop = "repeatall", breakloops = "stop", ["repeat"] = "repeatall",
	}
	local CATEGORY = {
		character = "person", movement = "walk", troll = "laugh", exploit = "bug", misc = "apps",
		custom = "script", plugins = "plugconnected",
	}
	local function pick(name)
		local key = ICONS[name]
		if key then return key end
		if string.sub(name, 1, 2) == "un" then
			key = ICONS[string.sub(name, 3)]
			if key then return key end
		end
		local reg = _G._nv_cmdReg
		if type(reg) ~= "table" then return nil end
		for _, c in reg do
			if c.name == name then return CATEGORY[c.cat] end
		end
		return nil
	end
	_G._nv_cmdIcon = function(name)
		if type(name) ~= "string" then return nil end
		local key = pick(name)
		if key and _G._nv_fluentIcon and _G._nv_fluentIcon(key) == "" then return nil end
		return key
	end
end
