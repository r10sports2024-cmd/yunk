return function(env)
local C = env.C
local _isMobile = env._isMobile
local _nvL = env._nvL
local _nv_env = env._nv_env
local _nv_safety = env._nv_safety
local createInstance = env.createInstance
local hookWebhooks = env.hookWebhooks
local players = env.players
local saveSettings = env.saveSettings
local spamGuard = env.spamGuard
local startSpatialShield = env.startSpatialShield
local stopSpatialShield = env.stopSpatialShield
local tween = env.tween
 local kit = _G._nv_kit
 if not (kit and _G._nv_decks) then return end
 local function build()
 local lp = players.LocalPlayer
 local SUBTLE = kit.SUBTLE
 local WHITE, INK = Color3.fromRGB(242, 242, 244), Color3.fromRGB(18, 18, 20)
 local PLACEHOLDER = Color3.fromRGB(118, 118, 124)
 local quick = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local catPan = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
 local uis = game:GetService("UserInputService")
 local textService = game:GetService("TextService")
 local deck = {}
 _G._nv_decks[6] = deck
 local function tr(text)
  local I = _G._nv_i18n
  return (I and type(text) == "string") and I.t(text) or text
 end
 kit.title(deck, "Settings", "Make Yunk feel like yours")

 local SPECS = (function()
  local function respoof()
   if _G._nv_disableSpoof then _G._nv_disableSpoof() end
   if (_nvL.spoofEnabled or _nvL.spoofVerified) and _G._nv_enableSpoof then _G._nv_enableSpoof() end
  end
  local function flag(cat, group, label, desc, keys, get, set)
   return {cat = cat, group = group, kind = "toggle", label = label, desc = desc, keys = keys, get = get, set = set}
  end
  local list = {
   {cat = "General", group = "Interface", kind = "select", label = "Language", desc = "Switch the interface between Portuguese and English", keys = "language idioma portuguese english pt br en translate",
    options = function() return {{"en", "English"}, {"pt", "Português"}} end,
    get = function() return _G._nv_i18n and _G._nv_i18n.getLang() or "en" end,
    set = function(v) if _G._nv_i18n then _G._nv_i18n.setLang(v == "pt" and "pt" or "en") end end},
   {cat = "General", group = "Commands", kind = "prefix", label = "Prefix", desc = "Starts a chat command", keys = "command chat",
    get = function() return _nvL.commandPrefix end,
    set = function(ch) _nvL.commandPrefix = ch; _G._nv_commandPrefix = ch; saveSettings() end},
   {cat = "Configs", group = "Configs", kind = "layoutSave", label = "Save config", desc = "", keys = "config preset save aimbot values settings loadout",
    api = function() return _G._nv_configs end, placeholder = "Name this config"},
   {cat = "Configs", group = "Saved configs", kind = "layoutList", label = "Saved configs", desc = "", keys = "config preset load aimbot values settings loadout",
    api = function() return _G._nv_configs end, defaultDesc = "Reset to defaults", empty = "No saved configs yet.", button = "Load"},
   flag("General", "Commands", "Open panel on run", "Commands open their panel, or show a settings button when off", "panel popup window auto open settings command run",
    function() return _G._nv_autoOpenPanels ~= false end,
    function(v) _G._nv_autoOpenPanels = v and true or false; saveSettings() end),
   flag("General", "Alerts", "Notifications", "Show Yunk alerts on screen", "toast notify",
    function() return _nvL.notifEnabled end, function(v) _nvL.notifEnabled = v; saveSettings() end),
   flag("General", "Alerts", "Welcome message", "Greet me when Yunk loads", "hello greet",
    function() return _nvL.welcomeEnabled end, function(v) _nvL.welcomeEnabled = v; saveSettings() end),
   flag("General", "Feel", "Haptics", "Light vibrations as you tap and toggle, on phones and controllers", "haptic haptics vibration vibrate rumble buzz feedback phone controller",
    function() return _G._nv_haptics ~= false end,
    function(v)
     _G._nv_haptics = v and true or false
     if not v and _G._nv_hapticsReset then _G._nv_hapticsReset() end
     saveSettings()
     if v and _G._nv_haptic then _G._nv_haptic("toggle") end
    end),
   flag("General", "Session", "Auto-exec on teleport", "Load Yunk again after a teleport", "autoexec teleport queue",
    function() return _nvL.autoExecEnabled end, function(v) _nvL.autoExecEnabled = v; saveSettings() end),
   flag("General", "Windows", "Save windows", "Saves windows open such as reanim, vcb, across sessions.", "window popout panel restore session reopen remember",
    function() return _G._nv_saveWindows == true end,
    function(v)
     _G._nv_saveWindows = v and true or false
     saveSettings()
     if _G._nv_windows then _G._nv_windows.save() end
    end),
   {cat = "General", group = "Windows", kind = "windowList", label = "Saved windows", desc = "", keys = "window popout panel restore session reopen remember"},

   flag("Performance", "Frame rate", "Low graphics", "Trade visuals for FPS, undone when off", "antilag boost fps lag graphics performance shadows particles",
    function()
     local prof = _G._nv_profileRuntime
     return prof ~= nil and prof.activeArgs.antilag ~= nil
    end,
    function(v)
     if _G._nv_execCmd then pcall(_G._nv_execCmd, v and "antilag" or "unantilag", false) end
    end),
   flag("Performance", "Frame rate", "Unlock FPS", "Go past the 60 FPS limit", "fps frame rate uncap",
    function() return _nvL.unlockFpsEnabled end,
    function(v)
     if _G._nv_applyUnlockFps then pcall(_G._nv_applyUnlockFps, v) else _nvL.unlockFpsEnabled = v and true or false end
     saveSettings()
    end),
   flag("Performance", "Background", "Cap FPS in background", "Lower FPS while the game is unfocused", "fps frame rate battery power",
    function() return _nvL.bgFpsCapEnabled end,
    function(v)
     if _G._nv_applyBgFpsCap then pcall(_G._nv_applyBgFpsCap, v) else _nvL.bgFpsCapEnabled = v and true or false end
     saveSettings()
    end),

   {cat = "Keybinds", group = "Interface", kind = "key", label = "Toggle interface", desc = "Open or close Yunk", keys = "keybind hotkey menu",
    foot = "Click a key, then press the new one. Esc cancels. Changes apply right away and are saved.",
    get = function() return _nvL.sidebarKeybind end,
    set = function(k) _nvL.sidebarKeybind = k; saveSettings() end},
   {cat = "Keybinds", group = "Interface", kind = "key", label = "Command bar", desc = "Type a command from anywhere", keys = "keybind hotkey command bar run",
    get = function() return _nvL.cmdBarKeybind end,
    set = function(k) _nvL.cmdBarKeybind = k; saveSettings() end},

   {cat = "Appearance", group = "Theme", kind = "theme", label = "Theme", desc = "Colors Yunk. A song still tints it while it plays.", keys = "theme color colour picker tint pina vice city palm custom accent",
    get = function() return _G._nv_themeName or "Default" end,
    set = function(name) if _G._nv_themeSet then _G._nv_themeSet(name) end end},
   {cat = "AI Agent", group = "Provider", kind = "select", label = "Assistant", desc = "Type a request in the command bar and it answers in the Island. Uses your own key.", keys = "assistant ai smart model provider openrouter openai anthropic claude chatgpt gpt natural language ask",
    options = function() return _G._nv_assist and _G._nv_assist.providers() or {{"off", "Off"}} end,
    get = function() return _G._nv_assist and _G._nv_assist.get("provider") or "off" end,
    set = function(v) if _G._nv_assist then _G._nv_assist.set("provider", v) end end},
   {cat = "AI Agent", group = "Provider", kind = "text", wide = true, label = "API key", desc = "From your provider's developer page. Kept in Yunk/assistant.json on this device only.", keys = "assistant ai api key token secret provider",
    placeholder = "Paste your key",
    get = function()
     local key = _G._nv_assist and _G._nv_assist.get("key") or ""
     return key ~= "" and ("Saved, ends in " .. string.sub(key, -4)) or ""
    end,
    set = function(val)
     local A = _G._nv_assist
     val = tostring(val or "")
     if not A or val == ("Saved, ends in " .. string.sub(A.get("key"), -4)) then return end
     A.set("key", val)
    end},
   {cat = "AI Agent", group = "Provider", kind = "text", wide = true, label = "Model", desc = "The model id exactly as your provider writes it.", keys = "assistant ai model id name",
    placeholder = "Model id",
    get = function() return _G._nv_assist and _G._nv_assist.get("model") or "" end,
    set = function(val) if _G._nv_assist then _G._nv_assist.set("model", tostring(val or "")) end end},
   {cat = "AI Agent", group = "Provider", kind = "text", wide = true, label = "Custom address", desc = "Only for Custom. Any OpenAI-style endpoint, https or localhost.", keys = "assistant ai custom url endpoint address base ollama local",
    placeholder = "https://example.com/v1",
    get = function() return _G._nv_assist and _G._nv_assist.get("url") or "" end,
    set = function(val) if _G._nv_assist then _G._nv_assist.set("url", tostring(val or "")) end end},
   flag("AI Agent", "Permissions", "Run code without asking", "Lets the agent run its own checks, clicks and the Cobalt remote spy without a tap each time.", "assistant ai agent code run allow trust cobalt",
    function() return _G._nv_assist ~= nil and _G._nv_assist.get("free") == true end, function(v) if _G._nv_assist then _G._nv_assist.set("free", v == true) end end),
   flag("General", "Alerts", "Suggested scripts", "Shows scripts made for the game you join. Nothing runs unless you pick it.", "suggested scripts game detect recommend promote developer hub",
    function() return not _G._nv_suggest or _G._nv_suggest.enabled() end,
    function(v) if _G._nv_suggest then _G._nv_suggest.setEnabled(v) end end),
   flag("AI Agent", "Permissions", "Web access", "Lets the agent search the web and read pages.", "assistant ai agent web internet search online",
    function() return _G._nv_assist == nil or _G._nv_assist.get("web") ~= false end, function(v) if _G._nv_assist then _G._nv_assist.set("web", v == true) end end),
   {cat = "AI Agent", group = "Behaviour", kind = "text", wide = true, label = "Your instructions", desc = "Anything the agent should always keep in mind, such as how you like scripts written.", keys = "assistant ai agent instructions prompt style custom",
    placeholder = "For example: keep answers short",
    get = function() return _G._nv_assist and _G._nv_assist.get("note") or "" end,
    set = function(val) if _G._nv_assist then _G._nv_assist.set("note", tostring(val or "")) end end},
   {cat = "Appearance", group = "Tabs", kind = "tabs", label = "Tabs", desc = "Move tabs, hide the ones you skip, and pin the one Yunk opens on. Keys 1 to 7 switch tabs.", keys = "tab tabs order reorder hide show start dock navigation number keys",
    get = function() return "" end},
   {cat = "Appearance", group = "Tabs", kind = "panels", label = "Panels", desc = "Pick a tab, then switch off the panels you do not use.", keys = "panel panels card cards hide show customize customise tab layout",
    get = function() return "" end},
   {cat = "Appearance", group = "Theme", kind = "button", label = "Replay intro", desc = "Watch the welcome tour again", keys = "intro welcome tour tutorial onboarding setup",
    button = "Replay",
    run = function() if _G._nv_replayIntro then _G._nv_replayIntro() end end},
   flag("Appearance", "Effects", "Visual effects", "Animated waves, glow and neon borders on cards, dock and notifications", "effects vfx visual waves glow border animation neon cards",
    function() return not _G._nv_fx or _G._nv_fx.get().enabled end,
    function(v) if _G._nv_fx then _G._nv_fx.setEnabled(v) end end),
   {cat = "Appearance", group = "Effects", kind = "chips", label = "Effect palette", desc = "Color preset for the visual effects", keys = "effects palette colors preset visual vfx",
    options = function()
     local opts = {}
     for _, name in _G._nv_fx.presetNames() do opts[#opts + 1] = {name, name:sub(1, 1):upper() .. name:sub(2)} end
     opts[#opts + 1] = {"custom", "Custom"}
     return opts
    end,
    get = function() return _G._nv_fx.paletteName() end,
    set = function(v) if v ~= "custom" then _G._nv_fx.applyPalette(v) end end},
   {cat = "Appearance", group = "Effects", kind = "slider", label = "Effect brightness", desc = "How strong the glow and waves look", keys = "effects intensity brightness opacity strength visual vfx",
    min = 0, max = 100,
    fmt = function(v) return v .. "%" end,
    get = function() return math.floor(_G._nv_fx.get().intensity * 100 + 0.5) end,
    live = function(v) _G._nv_fx.setIntensity(v, true) end,
    set = function(v) _G._nv_fx.setIntensity(v) end},
   {cat = "Appearance", group = "Effects", kind = "fxColor", slot = 1, label = "Effect color 1", desc = "Pick a color box", keys = "effects color hex visual vfx",
    get = function() return _G._nv_fx.get().hex[1] end,
    set = function(val)
     if type(val) == "table" then
      local h = _G._nv_fx.get().hex
      _G._nv_fx.setColors(val.hex, h[2], h[3])
     end
    end},
   {cat = "Appearance", group = "Effects", kind = "fxColor", slot = 2, label = "Effect color 2", desc = "Pick a color box", keys = "effects color hex visual vfx",
    get = function() return _G._nv_fx.get().hex[2] end,
    set = function(val)
     if type(val) == "table" then
      local h = _G._nv_fx.get().hex
      _G._nv_fx.setColors(h[1], val.hex, h[3])
     end
    end},
   {cat = "Appearance", group = "Effects", kind = "fxColor", slot = 3, label = "Effect color 3", desc = "Pick a color box", keys = "effects color hex visual vfx",
    get = function() return _G._nv_fx.get().hex[3] end,
    set = function(val)
     if type(val) == "table" then
      local h = _G._nv_fx.get().hex
      _G._nv_fx.setColors(h[1], h[2], val.hex)
     end
    end},
   {cat = "Updates", group = "Updates", kind = "button", label = "What's new", desc = "See what changed in each Yunk update", keys = "updates update log changelog whats new patch notes version",
    button = "Open",
    run = function() if _G._nv_updates then _G._nv_updates.open() end end},
   {cat = "Appearance", group = "Wallpaper", kind = "text", wide = true, label = "Wallpaper", desc = "Paste an image id or link. Leave empty to show the game.", keys = "wallpaper background image id link decal",
    placeholder = "Image id or https link",
    get = function() local v = _G._nv_getMenuWallpaper and _G._nv_getMenuWallpaper(); return v or "" end,
    set = function(val)
     val = tostring(val or "")
     if val == "" then if _G._nv_clearMenuWallpaper then _G._nv_clearMenuWallpaper() end
     elseif _G._nv_setMenuWallpaper then _G._nv_setMenuWallpaper(val) end
    end},
   {cat = "Appearance", group = "Wallpaper", kind = "slider", label = "See-through", desc = "How much of the game shows through the wallpaper", keys = "wallpaper transparency opacity see through",
    min = 0, max = 100,
    fmt = function(v) return v .. "%" end,
    get = function() local o = 0.5; if _G._nv_getMenuWallpaper then local _, v = _G._nv_getMenuWallpaper(); o = tonumber(v) or 0.5 end; return math.floor(o * 100 + 0.5) end,
    live = function(v) if _G._nv_setMenuWallpaperOpacity then _G._nv_setMenuWallpaperOpacity((tonumber(v) or 50) / 100, true) end end,
    set = function(v) if _G._nv_setMenuWallpaperOpacity then _G._nv_setMenuWallpaperOpacity((tonumber(v) or 50) / 100) end end},
   {cat = "Appearance", group = "Roblox UI", kind = "slider", label = "Chat darkness", desc = "Darken Roblox's chat window and input bar", keys = "roblox chat dark darker black background transparency",
    min = 0, max = 100,
    fmt = function(v) return v == 0 and "Off" or (v .. "%") end,
    get = function() return tonumber(_G._nv_rbxChatDark) or 0 end,
    live = function(v)
     _G._nv_rbxChatDark = tonumber(v) or 0
     if _G._nv_applyRobloxUi then _G._nv_applyRobloxUi() end
    end,
    set = function(v)
     _G._nv_rbxChatDark = tonumber(v) or 0
     if _G._nv_applyRobloxUi then _G._nv_applyRobloxUi() end
     saveSettings()
    end},
   {cat = "Appearance", group = "Roblox UI", kind = "slider", label = "See-through top buttons", desc = "Fade the backing behind Roblox's top bar buttons", keys = "roblox top bar topbar buttons transparent see through hamburger",
    min = 0, max = 100,
    fmt = function(v) return v == 0 and "Off" or (v .. "%") end,
    get = function() return tonumber(_G._nv_rbxTopGlass) or 0 end,
    live = function(v)
     _G._nv_rbxTopGlass = tonumber(v) or 0
     if _G._nv_applyRobloxUi then _G._nv_applyRobloxUi() end
    end,
    set = function(v)
     _G._nv_rbxTopGlass = tonumber(v) or 0
     if _G._nv_applyRobloxUi then _G._nv_applyRobloxUi() end
     saveSettings()
    end},
   flag("Appearance", "Roblox UI", "Yunk logo", "Replace the Roblox logo in the top bar", "roblox logo icon top bar topbar brand",
    function() return _G._nv_rbxLogo == true end,
    function(v)
     _G._nv_rbxLogo = v and true or false
     if _G._nv_applyRobloxUi then _G._nv_applyRobloxUi() end
     saveSettings()
    end),
   {cat = "Appearance", group = "Roblox UI", kind = "iconTint", label = "Color top buttons", desc = "Double-click the strip for a gradient", keys = "roblox top bar topbar buttons color tint gradient hue chat icons",
    get = function() return _G._nv_rbxTint == true end,
    set = function(v)
     _G._nv_rbxTint = v and true or false
     if _G._nv_applyRobloxUi then _G._nv_applyRobloxUi() end
     saveSettings()
    end},
   {cat = "Appearance", group = "Transparency", kind = "slider", label = "Menu opacity", desc = "How solid the K menu is. Text stays fully visible.", keys = "transparency opacity see through menu main ui glass",
    min = 35, max = 100,
    fmt = function(v) return v .. "%" end,
    get = function() return math.floor((_G._nv_getUiOpacity and _G._nv_getUiOpacity("main") or 0.92) * 100 + 0.5) end,
    live = function(v) if _G._nv_setUiOpacity then _G._nv_setUiOpacity("main", (tonumber(v) or 100) / 100, true) end end,
    set = function(v) if _G._nv_setUiOpacity then _G._nv_setUiOpacity("main", (tonumber(v) or 100) / 100) end end},
   {cat = "Appearance", group = "Transparency", kind = "slider", label = "Pop-out opacity", desc = "How solid pop-outs and notifications are", keys = "transparency opacity see through popout pop-out window panel reanim aimbot chat",
    min = 35, max = 100,
    fmt = function(v) return v .. "%" end,
    get = function() return math.floor((_G._nv_getUiOpacity and _G._nv_getUiOpacity("pop") or 0.92) * 100 + 0.5) end,
    live = function(v) if _G._nv_setUiOpacity then _G._nv_setUiOpacity("pop", (tonumber(v) or 100) / 100, true) end end,
    set = function(v) if _G._nv_setUiOpacity then _G._nv_setUiOpacity("pop", (tonumber(v) or 100) / 100) end end},
   flag("Appearance", "Behavior", "Auto-collapse contents", "Fold the dashboard when the pointer leaves", "navbar hide dock",
    function() return _nvL.autoHideNavbar end,
    function(v)
     _nvL.autoHideNavbar = v and true or false
     if type(_G._nv_applyAutoHideNavbar) == "function" then pcall(_G._nv_applyAutoHideNavbar, _nvL.autoHideNavbar) end
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Immersive music", "Tint the menu with the song cover when no theme is set", "music cover tint color hue immersive",
    function() return _G._nv_immersiveMusic ~= false end,
    function(v)
     _G._nv_immersiveMusic = v and true or false
     if _G._nv_setTint then pcall(_G._nv_setTint, v and _G._nv_accent and _G._nv_accent() or nil) end
     saveSettings()
    end),
   {cat = "Appearance", group = "Behavior", kind = "select", label = "Island position", desc = "Dock the Island to the top or left", keys = "island dynamic position dock top left side vertical move place",
    options = function() return {{"top", "Top"}, {"left", "Left"}} end,
    get = function() return _G._nv_islandDock == "left" and "left" or "top" end,
    set = function(v)
     _G._nv_islandDock = v == "left" and "left" or "top"
     saveSettings()
    end},
   flag("Appearance", "Behavior", "Island animations", "Scrub and pause your Reanimate animation from the Island","island dynamic reanimate reanim animation emote scrub seek pause progress timeline",
    function() return _G._nv_islandReanim ~= false end,
    function(v)
     _G._nv_islandReanim = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Island active toggles", "List your active commands on the Island", "island dynamic toggles active commands running list",
    function() return _G._nv_islandToggles ~= false end,
    function(v)
     _G._nv_islandToggles = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Island target lock", "Show who you have targeted on the Island", "island dynamic target lock player focus",
    function() return _G._nv_islandTarget ~= false end,
    function(v)
     _G._nv_islandTarget = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Island value slider", "Adjust speed, jump and similar values from the Island", "island dynamic value slider wheel speed jump fov gravity volume hipheight flyspeed",
    function() return _G._nv_islandValues ~= false end,
    function(v)
     _G._nv_islandValues = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Island friend joins", "Show friends joining your server on the Island", "island dynamic friend join joined server notification",
    function() return _G._nv_islandFriends ~= false end,
    function(v)
     _G._nv_islandFriends = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Island protection alerts", "Show protection warnings on the Island", "island dynamic protection alert warning safety shield",
    function() return _G._nv_islandAlerts ~= false end,
    function(v)
     _G._nv_islandAlerts = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Island voice chat", "Show voice chat activity on the Island", "island dynamic voice chat vc microphone speaking",
    function() return _G._nv_islandVoice == true end,
    function(v)
     _G._nv_islandVoice = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Hide Roblox UI", "Hide the top bar, chat and backpack while the menu is open", "roblox top bar topbar chat backpack leaderboard player list menu button hide clean",
    function() return _G._nv_hideRobloxUi ~= false end,
    function(v)
     _G._nv_hideRobloxUi = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Place windows", "Drag a box to choose where a pop-out opens", "place window drag box position popout popup",
    function() return _nvL.placeWindows end,
    function(v)
     _nvL.placeWindows = v and true or false
     saveSettings()
    end),
   flag("Appearance", "Behavior", "Tab docking", "Closing a window tucks it into a tab at the screen edge", "tab dock docking close window tuck edge minimize stack",
    function() return _nvL.tabDocking ~= false end,
    function(v)
     _nvL.tabDocking = v and true or false
     if not v and _G._nv_tabDock then _G._nv_tabDock.clear() end
     saveSettings()
    end),

   {cat = "Identity", group = "Avatar", kind = "text", label = "Wear avatar", desc = "Anyone's avatar, by username", keys = "char avatar copy wear outfit skin",
    placeholder = "Username", maxLen = 20, boxW = 128,
    foot = "Only you can see this. Leave empty to use your own.",
    get = function() return _G._nv_charName or "" end,
    set = function(val)
     if type(_G._nv_charSet) ~= "function" then return end
     local ok, problem = _G._nv_charSet(val)
     if not ok and problem then _nvL.notify("Char", tostring(problem), 4) end
    end},
   {cat = "Identity", group = "Local identity", kind = "text", label = "Display name", desc = "Shown instead of yours", keys = "spoof spoofer fake",
    placeholder = "Display name", maxLen = 20, boxW = 128,
    get = function() return _nvL.spoofFakeDisplay end,
    set = function(val)
     _nvL.spoofFakeDisplay = val; _G._nv_spoof_display = val
     _nvL.spoofEnabled = (val ~= "") or _nvL.spoofVerified
     saveSettings(); respoof()
    end},
   {cat = "Identity", group = "Local identity", kind = "text", label = "Username", desc = "Shown after the @", keys = "spoof spoofer fake user",
    placeholder = "Username", maxLen = 20, boxW = 128,
    get = function() return _nvL.spoofFakeName end,
    set = function(val)
     _nvL.spoofFakeName = val; _G._nv_spoof_name = val
     _nvL.spoofEnabled = (val ~= "") or _nvL.spoofVerified
     saveSettings(); respoof()
    end},
   {cat = "Identity", group = "Local identity", kind = "toggle", label = "Verified badge", desc = "Show a verified check by your name", keys = "spoof spoofer check",
    foot = "Only you can see these changes.",
    get = function() return _nvL.spoofVerified end,
    set = function(v)
     _nvL.spoofVerified = v; _G._nv_spoof_verified = v
     saveSettings(); respoof()
    end},
   flag("Identity", "Nametags", "Hide nametags", "Stop showing tags above players", "tag name overhead",
    function() return _nvL.hideNametags end,
    function(v)
     _nvL.hideNametags = v
     pcall(function() _nv_env().tag_show = v and "false" or "true" end)
     saveSettings()
    end),

   {cat = "Music", group = "Source", kind = "chips", label = "Play music from", desc = "Spotify needs Premium, Apple Music needs a Mac", keys = "music spotify soundcloud apple music itunes source library player",
    options = function() return {{"yunk", "SoundCloud"}, {"spotify", "Spotify"}, {"apple", "Apple Music"}} end,
    get = function() return (_G._nv_musicApple == true and "apple") or (_G._nv_musicSpotify == true and "spotify") or "yunk" end,
    set = function(v)
     local sp, am = _G._nv_spotify, _G._nv_appleMusic
     if v == "spotify" and not (sp and sp.connected()) then
      if _G._nv_openSpotify then _G._nv_openSpotify() end
      return
     end
     if v == "apple" then
      if am then am.setSource(true) end
      return
     end
     if am then am.setSource(false) end
     if sp then sp.setSource(v == "spotify") else _G._nv_musicSpotify = false end
    end},
   {cat = "Music", group = "Player", kind = "button", label = "Player", desc = "A music player panel you can keep open", keys = "music player mini widget lyrics panel popout",
    button = "Open", run = function() if _G._nv_openPlayer then _G._nv_openPlayer() end end},
   flag("Music", "Player", "Cover blur", "Full-bleed album art that spreads behind the controls", "player cover art blur backdrop smear background album full bleed",
    function() return _G._nv_playerArtBlur == true end,
    function(v)
     _G._nv_playerArtBlur = v and true or false
     saveSettings()
    end),
   flag("Music", "Player", "Glass blur", "Blur the game behind the Player and the open Island", "player island glass blur frosted dynamic background depth",
    function() return _G._nv_glassBlur ~= false end,
    function(v)
     _G._nv_glassBlur = v and true or false
     saveSettings()
    end),
   {cat = "Music", group = "Spotify", kind = "button", label = "Spotify account", desc = "Needs Spotify Premium", keys = "spotify connect login account token client id lyrics",
    button = "Open", run = function() if _G._nv_openSpotify then _G._nv_openSpotify() end end},
   {cat = "Music", group = "Apple Music", kind = "button", label = "Apple Music helper", desc = "Copies the command to run in Terminal on your Mac", keys = "apple music mac itunes helper bridge terminal setup",
    button = "Copy", run = function() local am = _G._nv_appleMusic; if am then am.setup() end end},
   {cat = "Music", group = "Apple Music", kind = "button", label = "Setup guide", desc = "Steps and what the helper does, at yunk.pro/applemusic", keys = "apple music guide setup privacy help website link",
    button = "Copy link", run = function() local am = _G._nv_appleMusic; if am then am.copyGuide() end end},
   flag("Music", "Spotify", "Island lyrics", "Show the line being sung in the closed Island", "island lyrics live synced line spotify apple music dynamic",
    function() return _G._nv_islandLyrics == true end,
    function(v) _G._nv_islandLyrics = v and true or false; saveSettings() end),
   flag("Music", "Library", "Hide protected tracks", "Leave DRM-protected songs out of SoundCloud search", "music soundcloud drm protected encrypted search hide filter",
    function() return _nvL.scHideProtected ~= false end,
    function(v) _nvL.scHideProtected = v and true or false; saveSettings() end),
   flag("Privacy", "Chat protection", "Anti-spam bot", "Hide messages from spam bots", "chat spam filter",
    function() return _nv_safety.antiSpam end,
    function(v)
     _nv_safety.antiSpam = v
     if v then task.spawn(function() spamGuard:scrub() end) end
     saveSettings()
    end),
   flag("Privacy", "Chat protection", "Spam notifications", "Tell me when spam gets hidden", "chat spam alert",
    function() return _nv_safety.spamNotifs end, function(v) _nv_safety.spamNotifs = v; saveSettings() end),
   flag("Privacy", "Sound", "Spatial shield", "Turn down loud sounds around you", "audio loud earrape volume",
    function() return _nv_safety.spatialShield end,
    function(v)
     _nv_safety.spatialShield = v
     if v then startSpatialShield() else stopSpatialShield() end
     saveSettings()
    end),

   flag("Logging", "Chat log", "Log chat messages", "Send the chat to a Discord webhook", "webhook discord",
    function() return _nv_safety.webhookChat end,
    function(v) _nv_safety.webhookChat = v; hookWebhooks(); saveSettings() end),
   {cat = "Logging", group = "Chat log", kind = "text", wide = true, label = "Chat webhook", desc = "Where chat messages go", keys = "webhook discord url",
    placeholder = "Paste a Discord webhook URL",
    get = function() return _nv_safety.webhookChatUrl end,
    set = function(val) _nv_safety.webhookChatUrl = val; hookWebhooks(); saveSettings() end},
   flag("Logging", "Join log", "Log joins and leaves", "Post when players join or leave", "webhook discord player",
    function() return _nv_safety.webhookJoin end,
    function(v) _nv_safety.webhookJoin = v; hookWebhooks(); saveSettings() end),
   {cat = "Logging", group = "Join log", kind = "text", wide = true, label = "Join webhook", desc = "Where join and leave posts go", keys = "webhook discord url",
    placeholder = "Paste a Discord webhook URL",
    get = function() return _nv_safety.webhookJoinUrl end,
    set = function(val) _nv_safety.webhookJoinUrl = val; hookWebhooks(); saveSettings() end},

   {cat = "Tools", group = "From files", kind = "action", slot = 1, label = "AK Admin emotes", desc = "From custom_animations.json", keys = "animation import copy ak"},
   {cat = "Tools", group = "From files", kind = "action", slot = 2, label = "M7 emotes", desc = "From moist_config.json", keys = "animation import copy m7"},
   {cat = "Tools", group = "From folders", kind = "action", slot = 3, label = "Slate and Onyx emotes", desc = "From their customs folders", keys = "animation import copy slate onyx",
    foot = "Imported emotes appear in the Custom tab."},
   flag("Appearance", "Layouts", "Auto-align cards", "Line cards up neatly when you drop them", "snap align grid layout cards magnet",
    function() return _G._nv_snapCards ~= false end,
    function(v) _G._nv_snapCards = v and true or false; saveSettings() end),
   {cat = "Appearance", group = "Layouts", kind = "layoutSave", label = "Save layout", desc = "", keys = "layout loadout preset arrangement positions save",
    foot = "Saves where every widget sits and how big it is, on every tab."},
   {cat = "Appearance", group = "Saved layouts", kind = "layoutList", label = "Saved layouts", desc = "", keys = "layout loadout preset arrangement positions save"},
  }
  if _isMobile then
   for i = #list, 1, -1 do if list[i].label == "Auto-collapse contents" then table.remove(list, i) end end
  end
  return list
 end)()
 local TABS = {
  {"General", {"Commands", "Keybinds", "Alerts", "Session", "Windows", "Performance", "Sound"}},
  {"Configs", {"Configs", "Saved configs"}},
  {"Music", {"Source", "Spotify", "Apple Music", "Library"}},
  {"Appearance", {"Effects", "Theme", "Look", "Wallpaper", "Transparency", "Behavior", "Roblox UI", "Layouts", "Saved layouts"}},
  {"Chat & Identity", {"Identity", "Nametags", "Chat protection", "Logging"}},
  {"Tools", {"Imports"}},
  {"Updates", {"Updates"}},
 }
 local MOVE = {
  ["Keybinds/Interface"] = {"General", "Keybinds"},
  ["Performance/Frame rate"] = {"General", "Performance"},
  ["Performance/Background"] = {"General", "Performance"},
  ["Privacy/Sound"] = {"General", "Sound"},
  ["Identity/Avatar"] = {"Chat & Identity", "Identity"},
  ["Identity/Local identity"] = {"Chat & Identity", "Identity"},
  ["Identity/Nametags"] = {"Chat & Identity", "Nametags"},
  ["Privacy/Chat protection"] = {"Chat & Identity", "Chat protection"},
  ["Logging/Chat log"] = {"Chat & Identity", "Logging"},
  ["Logging/Join log"] = {"Chat & Identity", "Logging"},
 }
 local function regroup()
  local rank = {}
  for t, tab in TABS do
   for g, group in tab[2] do rank[tab[1] .. "/" .. group] = t * 100 + g end
  end
  for n, spec in SPECS do
   local to = MOVE[spec.cat .. "/" .. spec.group]
   if spec.label == "Immersive music" and spec.cat == "Appearance" then to = {"Music", "Library"} end
   if spec.cat == "Tools" then to = {"Tools", "Imports"} end
   if to then spec.cat, spec.group = to[1], to[2] end
   spec._order = spec._order or n
  end
  table.sort(SPECS, function(a, b)
   local ra, rb = rank[a.cat .. "/" .. a.group] or 9999, rank[b.cat .. "/" .. b.group] or 9999
   if ra ~= rb then return ra < rb end
   return a._order < b._order
  end)
 end
 regroup()
 local function specByLabel(label)
  for _, spec in SPECS do if spec.label == label then return spec end end
 return end

 local CATS = {
  {"General", "settings", "blue"}, {"AI Agent", "bot", "purple"}, {"Configs", "library", "purple"}, {"Music", "note", "pink"}, {"Appearance", "brush", "orange"},
  {"Chat & Identity", "person", "teal"}, {"Tools", "import", "yellow"}, {"Updates", "megaphone", "purple"},
 }
 local CAT_ICON = {}
 for _, c in CATS do CAT_ICON[c[1]] = c[2] end
 local CAT_DESC = {
  General = "Commands, keybinds, alerts, performance and sound",
  Configs = "Save and load your feature settings",
  Appearance = "Theme, wallpaper, transparency and layouts",
  Music = "Spotify, lyrics and your library",
  ["Chat & Identity"] = "Your name, nametags, chat protection and logging",
  Tools = "Bring emotes over from other scripts",
  Experimental = "Yunk versions of Roblox's player list, backpack and chat",
 }
 local TINT = {
  blue = {Color3.fromRGB(13, 40, 51), Color3.fromRGB(64, 186, 255)},
  purple = {Color3.fromRGB(38, 28, 62), Color3.fromRGB(168, 120, 255)},
  teal = {Color3.fromRGB(14, 46, 40), Color3.fromRGB(56, 224, 186)},
  orange = {Color3.fromRGB(62, 36, 16), Color3.fromRGB(255, 150, 50)},
  pink = {Color3.fromRGB(58, 22, 46), Color3.fromRGB(255, 110, 180)},
  yellow = {Color3.fromRGB(56, 46, 12), Color3.fromRGB(245, 197, 66)},
 }
 local CAT_TINT = {}
 for _, c in CATS do CAT_TINT[c[1]] = TINT[c[3]] end

 local imports = {}
 local importStatus = {}
 local importHolder
 local function statusText(t)
  t = tostring(t or "")
  if t == "copy" or t == "" then return "Import" end
  return t:sub(1, 1):upper() .. t:sub(2)
 end
 local function ensureImports()
  if importHolder then return end
  importHolder = createInstance("Frame", { Name = "NvSettingsImports" })
  local ok, _, card = pcall(buildSettingsAkWallpaperSections, importHolder, 0)
  if not (ok and typeof(card) == "Instance") then return end
  local rows = {}
  for _, row in card:GetChildren() do
   if row:IsA("Frame") and row:FindFirstChildOfClass("TextButton") then rows[#rows + 1] = row end
  end
  table.sort(rows, function(a, b) return a.Position.Y.Offset < b.Position.Y.Offset end)
  for n, row in rows do
   local value
   for _, child in row:GetChildren() do
    if child:IsA("TextLabel") and child.TextXAlignment == Enum.TextXAlignment.Right then value = child end
   end
   local button = row:FindFirstChildOfClass("TextButton")
   imports[n] = {button = button, value = value}
   if value then
    value:GetPropertyChangedSignal("Text"):Connect(function()
     local l = importStatus[n]
     if l and l.Parent then l.Text = statusText(value.Text) end
    end)
   end
  end
 end

 local paints = {}
 local function repaint()
  for i = #paints, 1, -1 do
   local p = paints[i]
   if not p.inst:IsDescendantOf(game) then table.remove(paints, i) else pcall(p.fn) end
  end
 end
 local function commit(spec, v)
  local ok, err = pcall(spec.set, v)
  if not ok then warn("Yunk settings " .. tostring(spec.label) .. ": " .. tostring(err)) end
  repaint()
 end

 local build = {}
 local ROW_H, COMPACT_H = 56, 40
 function build.live(inst, fn) paints[#paints + 1] = {inst = inst, fn = fn} end
 function build.corner(obj, r) createInstance("UICorner", { Parent = obj, CornerRadius = UDim.new(0, r) }) end
 function build.tile(parent, x, y, w, h, r)
  local f = createInstance("Frame", {
    Parent = parent,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, h),
    BorderSizePixel = 0,
    ZIndex = 21,
    BackgroundColor3 = Color3.new(1, 1, 1),
  })
  build.corner(f, r)
  local g = createInstance("UIGradient", {
    Parent = f,
    Rotation = 90,
    Color = ColorSequence.new(Color3.fromRGB(46, 46, 49), Color3.fromRGB(32, 32, 35)),
  })
  local rim = createInstance("UIStroke", {
    Parent = f,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = Color3.new(1, 1, 1),
    Transparency = 0.9,
  })
  if _G._nv_tone then pcall(_G._nv_tone, g, rim) end
  return f
 end
 function build.switch(parent, on)
  local set = _G._nv_switch(parent, on, {position = UDim2.new(1, -12, 0.5, 0), z = 22})
  return function(v) set(v, true) end
 end
 local GAP = 16
 function build.labelW(controlLeft)
  return controlLeft - GAP - 14
 end
 function build.height(spec, labelW, compact)
  if compact then return COMPACT_H end
  local d = spec.desc or ""
  if d == "" then return ROW_H end
  local th = textService:GetTextSize(tr(d), 11, Enum.Font.GothamMedium, Vector2.new(math.max(1, labelW), 1000)).Y
  local lines = math.clamp(math.ceil(th / 14 - 0.05), 1, 3)
  return ROW_H + (lines - 1) * 14
 end
 function build.row(parent, spec, x, y, w, h, labelW, clickable, compact, wrap)
  local row = createInstance(clickable and "TextButton" or "Frame", { Parent = parent })
  if clickable then row.Text = ""; row.AutoButtonColor = false; row:SetAttribute("NoPress", true) end
  row.Name = spec.label; row.BackgroundColor3 = Color3.new(1, 1, 1); row.BackgroundTransparency = 1; row.BorderSizePixel = 0
  row.Position = UDim2.fromOffset(x, y); row.Size = UDim2.fromOffset(w, h); row.ZIndex = 21
  build.corner(row, 12)
  local desc
  if compact then
   kit.text(row, spec.label, Enum.Font.GothamBold, 13, C.TEXT, 14, 0, labelW, h).ZIndex = 22
  else
   kit.text(row, spec.label, Enum.Font.GothamBold, 13, C.TEXT, 14, 11, labelW, 16).ZIndex = 22
   local dh = wrap and math.max(14, h - 42) or 14
   desc = kit.text(row, spec.desc or "", Enum.Font.GothamMedium, 11, SUBTLE, 14, 30, labelW, dh)
   desc.ZIndex = 22
   if dh > 14 then
    desc.TextWrapped = true
    desc.TextYAlignment = Enum.TextYAlignment.Top
   end
  end
  if clickable then
   row.MouseEnter:Connect(function() tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 0.96}) end)
   row.MouseLeave:Connect(function() tween(row, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end)
  end
  return row, desc
 end
 function build.field(row, spec, x, y, w)
  local bg = createInstance("Frame", {
    Parent = row,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(w, 30),
    BorderSizePixel = 0,
    ZIndex = 22,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.94,
    ClipsDescendants = true,
  })
  build.corner(bg, 10)
  local stroke = createInstance("UIStroke", {
    Parent = bg,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = Color3.new(1, 1, 1),
    Transparency = 0.92,
  })
  local prefix = spec.kind == "prefix"
  local box = createInstance("TextBox", {
    Parent = bg,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = prefix and Enum.Font.GothamBold or Enum.Font.GothamMedium,
    TextSize = prefix and 14 or 12,
    TextColor3 = C.TEXT,
    PlaceholderColor3 = PLACEHOLDER,
    PlaceholderText = spec.placeholder or (prefix and ";" or ""),
    Text = tostring(spec.get() or ""),
    ClearTextOnFocus = prefix,
    MultiLine = false,
    TextXAlignment = prefix and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(prefix and 0 or 10, 0),
    Size = UDim2.fromOffset(prefix and w or w - 20, 30),
    ZIndex = 23,
  })
  box.Focused:Connect(function() tween(stroke, TweenInfo.new(0.15), {Transparency = 0.7}) end)
  build.live(row, function()
   if uis:GetFocusedTextBox() ~= box then box.Text = tostring(spec.get() or "") end
  end)
  if prefix then
   box:GetPropertyChangedSignal("Text"):Connect(function()
    local t = box.Text
    if #t == 0 then return end
    local ch = t:sub(-1)
    if ch:match("[%p]") then
     if box.Text ~= ch then box.Text = ch end
     if spec.get() ~= ch then commit(spec, ch) end
    else
     box.Text = spec.get()
    end
   end)
   box.FocusLost:Connect(function()
    tween(stroke, TweenInfo.new(0.15), {Transparency = 0.92})
    if box.Text == "" then box.Text = spec.get() end
   end)
   return box
  end
  if spec.maxLen then
   box:GetPropertyChangedSignal("Text"):Connect(function()
    local t = box.Text
    local n = utf8.len(t)
    if n then
     if n > spec.maxLen then
      local cut = utf8.offset(t, spec.maxLen + 1)
      box.Text = cut and t:sub(1, cut - 1) or t
     end
    elseif #t > spec.maxLen then
     box.Text = t:sub(1, spec.maxLen)
    end
   end)
  end
  box.FocusLost:Connect(function()
   tween(stroke, TweenInfo.new(0.15), {Transparency = 0.92})
   local val = box.Text:match("^%s*(.-)%s*$")
   if val ~= spec.get() then commit(spec, val) end
   box.Text = tostring(spec.get() or "")
  end)
  return box
 end

 local KEY_SHORT = {
  Semicolon = ";",
  RightAlt = "RAlt", LeftAlt = "LAlt", RightControl = "RCtrl", LeftControl = "LCtrl",
  RightShift = "RShift", LeftShift = "LShift", RightSuper = "RWin", LeftSuper = "LWin",
  Return = "Enter", CapsLock = "Caps", ScrollLock = "ScrLock", NumLock = "NumLock",
  Insert = "Ins", Delete = "Del", PageUp = "PgUp", PageDown = "PgDn",
 }
 local function keyName(k)
  k = tostring(k or "None")
  return KEY_SHORT[k] or (#k <= 8 and k or k:sub(1, 7))
 end

 local kinds = {}
 function kinds.toggle(parent, spec, x, y, W, compact)
  local lw = build.labelW(W - 64)
  local h = build.height(spec, lw, compact)
  local row = build.row(parent, spec, x, y, W, h, lw, true, compact, true)
  local paint = build.switch(row, spec.get() == true)
  row.Activated:Connect(function() commit(spec, not (spec.get() == true)) end)
  build.live(row, function() paint(spec.get() == true) end)
  return h
 end
 function kinds.iconTint(parent, spec, x, y, W, compact)
  local h = compact and COMPACT_H or ROW_H
  local row = build.row(parent, spec, x, y, W, h, build.labelW(W - 64), true, compact)
  local paint = build.switch(row, spec.get() == true)
  row.Activated:Connect(function() commit(spec, not (spec.get() == true)) end)
  local descLbl
  for _, d in row:GetChildren() do
   if d:IsA("TextLabel") and d.Text == spec.desc then descLbl = d end
  end
  local TW = W - 14 - 84
  local hit = createInstance("TextButton", { Parent = row, Name = "Strip", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(14, 26), Size = UDim2.fromOffset(TW, 26), ZIndex = 24, Visible = false })
  hit:SetAttribute("NoPress", true)
  hit:SetAttribute("NoFlex", true)
  local track = createInstance("Frame", { Parent = hit, BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 4), ZIndex = 24 })
  build.corner(track, 2)
  local stops = {ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.06, Color3.new(1, 1, 1))}
  for i = 1, 6 do
   local t = 0.06 + 0.94 * i / 6
   stops[#stops + 1] = ColorSequenceKeypoint.new(t, _G._nv_rbxTintColor and _G._nv_rbxTintColor(t) or Color3.new(1, 1, 1))
  end
  createInstance("UIGradient", { Parent = track, Color = ColorSequence.new(stops) })
  local bridge = createInstance("Frame", { Parent = hit, BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(0, 8), ZIndex = 25, Visible = false })
  build.corner(bridge, 4)
  local bridgeGrad = createInstance("UIGradient", { Parent = bridge })
  local function dot()
   local f = createInstance("Frame", { Parent = hit, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ZIndex = 26 })
   build.corner(f, 7)
   createInstance("UIStroke", { Parent = f, Color = Color3.fromRGB(10, 10, 12), Thickness = 2 })
   return f
  end
  local dotA, dotB = dot(), dot()
  local function colorAt(t) return _G._nv_rbxTintColor and _G._nv_rbxTintColor(t) or Color3.new(1, 1, 1) end
  local function layoutDots()
   local a, b = tonumber(_G._nv_rbxTintA) or 0.6, tonumber(_G._nv_rbxTintB) or 0.6
   dotA.Position = UDim2.new(a, 0, 0.5, 0)
   dotB.Position = UDim2.new(b, 0, 0.5, 0)
   dotA.BackgroundColor3, dotB.BackgroundColor3 = colorAt(a), colorAt(b)
   dotB.Visible = a ~= b
   bridge.Visible = a ~= b
   if a ~= b then
    local lo, hi = math.min(a, b), math.max(a, b)
    bridge.Position = UDim2.new(lo, 0, 0.5, 0)
    bridge.Size = UDim2.new(hi - lo, 0, 0, 8)
    local from, to = colorAt(lo), colorAt(hi)
    local mix = _G._nv_rbxTintMix
    local points = {}
    for i = 0, 6 do
     points[#points + 1] = ColorSequenceKeypoint.new(i / 6, mix and mix(from, to, i / 6) or from:Lerp(to, i / 6))
    end
    bridgeGrad.Color = ColorSequence.new(points)
   end
  end
  local grab, lastTap
  local function move(px)
   local w = math.max(track.AbsoluteSize.X, 1)
   local t = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
   local a, b = tonumber(_G._nv_rbxTintA) or 0.6, tonumber(_G._nv_rbxTintB) or 0.6
   if grab == "both" then
    a, b = t, t
   elseif grab == "a" then
    a = t
   else
    b = t
   end
   if grab ~= "both" and math.abs(a - b) < 0.035 then
    if grab == "a" then a = b else b = a end
    grab = "both"
   end
   _G._nv_rbxTintA, _G._nv_rbxTintB = a, b
   layoutDots()
   if _G._nv_rbxTintNow then _G._nv_rbxTintNow() end
  end
  hit.InputBegan:Connect(function(input)
   local kind = input.UserInputType
   if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
   local w = math.max(track.AbsoluteSize.X, 1)
   local t = (input.Position.X - track.AbsolutePosition.X) / w
   local a, b = tonumber(_G._nv_rbxTintA) or 0.6, tonumber(_G._nv_rbxTintB) or 0.6
   _G._nv_rbxPeek = true
   local now = os.clock()
   if a == b then
    if lastTap and now - lastTap.at < 0.35 and math.abs(t - lastTap.t) < 0.06 then
     local keep = lastTap.was
     if math.abs(keep - t) < 0.1 then keep = t > 0.5 and t - 0.25 or t + 0.25 end
     _G._nv_rbxTintA, _G._nv_rbxTintB = math.clamp(keep, 0, 1), math.clamp(t, 0, 1)
     grab = "b"
     lastTap = nil
    else
     lastTap = {at = now, t = t, was = a}
     grab = "both"
    end
   else
    lastTap = nil
    grab = math.abs(t - a) < math.abs(t - b) and "a" or "b"
   end
   move(input.Position.X)
   local changed, ended
   changed = uis.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement or i == input then move(i.Position.X) end
   end)
   ended = uis.InputEnded:Connect(function(i)
    if i.UserInputType == kind and (kind ~= Enum.UserInputType.Touch or i == input) then
     changed:Disconnect()
     ended:Disconnect()
     grab = nil
     _G._nv_rbxPeek = false
     saveSettings()
    end
   end)
  end)
  layoutDots()
  local function sync()
   local on = spec.get() == true
   paint(on)
   hit.Visible = on
   if descLbl then descLbl.Visible = not on end
  end
  build.live(row, sync)
  sync()
  return h
 end
 function kinds.slider(parent, spec, x, y, W, compact)
  local VW = 52
  local lw = W - 28 - VW - 8
  local text = compact and setmetatable({desc = ""}, {__index = spec}) or spec
  local dh = 0
  if (text.desc or "") ~= "" then
   local th = textService:GetTextSize(tr(text.desc), 11, Enum.Font.GothamMedium, Vector2.new(lw, 1000)).Y
   dh = math.clamp(math.ceil(th / 14 - 0.05), 1, 3) * 14
  end
  local sy = dh > 0 and 30 + dh + 15 or 41
  local h = sy + 18
  local row, desc = build.row(parent, text, x, y, W, h, lw, false, false)
  if desc then
   desc.Size = UDim2.fromOffset(lw, math.max(14, dh))
   if dh > 14 then
    desc.TextWrapped = true
    desc.TextYAlignment = Enum.TextYAlignment.Top
   end
  end
  local minV, maxV = spec.min or 0, spec.max or 100
  local valLbl = kit.text(row, "", Enum.Font.GothamBold, 12, C.TEXT, W - 14 - VW, 11, VW, 16, Enum.TextXAlignment.Right)
  valLbl.ZIndex = 22
  local function label(v) valLbl.Text = spec.fmt and spec.fmt(v) or tostring(v) end
  local pending = nil
  local engine = _G._nv_glassSlider({
   parent = row, anchor = Vector2.new(0, 0.5), position = UDim2.new(0, 14, 0, sy), width = UDim.new(0, W - 28), z = 22,
   min = minV, max = maxV, value = spec.get(),
   onChange = function(v)
    pending = v
    label(v)
    if spec.live then spec.live(v) end
   end,
   onRelease = function(v)
    commit(spec, pending or v)
    pending = nil
   end,
  })
  build.live(row, function()
   if not engine.dragging() then
    engine.set(spec.get())
    label(spec.get())
   end
  end)
  label(spec.get())
  return h
 end
 function kinds.key(parent, spec, x, y, W, compact)
  local lw = build.labelW(W - 104)
  local h = build.height(spec, lw, compact)
  local row = build.row(parent, spec, x, y, W, h, lw, true, compact, true)
  local pill = build.tile(row, W - 12 - 92, (h - 28) / 2, 92, 28, 14)
  pill.ZIndex = 22
  local g = pill:FindFirstChildOfClass("UIGradient")
  local label = kit.text(pill, keyName(spec.get()), Enum.Font.GothamBold, 12, C.TEXT, 0, 0, 92, 28, Enum.TextXAlignment.Center)
  label.ZIndex = 23
  local listening = false
  local function look()
   g.Enabled = not listening
   pill.BackgroundColor3 = listening and WHITE or Color3.new(1, 1, 1)
   label.TextColor3 = listening and INK or C.TEXT
   label.Text = listening and "Press a key" or keyName(spec.get())
  end
  row.Activated:Connect(function()
   if _nvL.keybindListening then return end
   _nvL.keybindListening = true
   listening = true
   look()
   local conn
   conn = uis.InputBegan:Connect(function(input, gp)
    if input.UserInputType ~= Enum.UserInputType.Keyboard or gp then return end
    conn:Disconnect()
    local k = input.KeyCode.Name
    task.defer(function() _nvL.keybindListening = false end)
    listening = false
    if k ~= "Escape" and k ~= "Backspace" then commit(spec, k) else pcall(look) end
   end)
  end)
  build.live(row, look)
  return h
 end
 function kinds.select(parent, spec, x, y, W, compact)
  local h = compact and COMPACT_H or ROW_H
  local opts = spec.options()
  local function nameOf(id)
   for _, o in opts do if o[1] == id then return o[2] end end
   return tostring(id or "")
  end
  local widest = 0
  for _, o in opts do
   widest = math.max(widest, textService:GetTextSize(o[2], 12, Enum.Font.GothamBold, Vector2.new(400, 28)).X)
  end
  local bw = math.max(92, math.ceil(widest) + 46)
  local lw = build.labelW(W - 12 - bw)
  h = build.height(spec, lw, compact)
  local row = build.row(parent, spec, x, y, W, h, lw, false, compact, true)
  local btn = kit.softButton(row, W - 12 - bw, (h - 28) / 2, bw, 28, nil, nil, 14, true)
  btn.ZIndex = 22
  local label = kit.text(btn, nameOf(spec.get()), Enum.Font.GothamBold, 12, C.TEXT, 14, 0, bw - 40, 28)
  label.ZIndex = 23
  local chev = kit.icon(btn, "chevrondown", 12, bw - 26, 8, SUBTLE)
  chev.ZIndex = 23
  local menu, catcher, watch, closedAt
  local function close()
   if watch then watch:Disconnect(); watch = nil end
   if catcher then catcher:Destroy(); catcher = nil end
   if menu then menu:Destroy(); menu = nil end
   closedAt = os.clock()
   if chev.Parent then tween(chev, quick, {Rotation = 0}) end
  end
  local function pick(id)
   close()
   if _G._nv_haptic then _G._nv_haptic("tick") end
   if spec.get() ~= id then commit(spec, id) end
  end
  local function open()
   local sg = row:FindFirstAncestorWhichIsA("LayerCollector")
   if not sg then return end
   local ROWH, GAP, PAD, R = 30, 2, 5, 15
   local mw, mh = math.max(bw, 156), #opts * ROWH + (#opts - 1) * GAP + PAD * 2
   local k = math.max(0.3, btn.AbsoluteSize.Y / 28)
   local at = btn.AbsolutePosition - sg.AbsolutePosition
   local my = at.Y + btn.AbsoluteSize.Y + 6 * k
   if my + mh * k > sg.AbsoluteSize.Y - 8 then my = at.Y - 6 * k - mh * k end
   catcher = createInstance("TextButton", {
     Parent = sg,
     Name = "NvSelectCatcher",
     Text = "",
     AutoButtonColor = false,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.fromScale(1, 1),
     ZIndex = 499,
   })
   catcher.Activated:Connect(close)
   catcher.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseWheel then close() end
   end)
   menu = build.tile(sg, math.floor(at.X + btn.AbsoluteSize.X - mw * k + 0.5), math.floor(my + 0.5), mw, mh, R)
   menu.Name, menu.ZIndex = "NvSelectMenu", 500
   pcall(function()
    createInstance("UIShadow", {
      Parent = menu,
      Name = "DarkGlow",
      Color = Color3.new(0, 0, 0),
      BlurRadius = UDim.new(0, 24),
      Offset = UDim2.fromOffset(0, 8),
      Transparency = 0.5,
      ZIndex = -1,
    })
   end)
   local scale = createInstance("UIScale", { Parent = menu, Scale = 0.94 * k })
   tween(scale, quick, {Scale = k})
   local cur = spec.get()
   for n, o in opts do
    local on = cur == o[1]
    local item = createInstance("TextButton", {
      Parent = menu,
      Name = o[2],
      Text = "",
      AutoButtonColor = false,
      BackgroundColor3 = on and WHITE or Color3.new(1, 1, 1),
      BackgroundTransparency = on and 0 or 1,
      BorderSizePixel = 0,
      Position = UDim2.fromOffset(PAD, PAD + (n - 1) * (ROWH + GAP)),
      Size = UDim2.fromOffset(mw - PAD * 2, ROWH),
      ZIndex = 501,
    })
    build.corner(item, R - PAD)
    kit.text(item, o[2], Enum.Font.GothamBold, 12, on and INK or C.TEXT, 12, 0, mw - PAD * 2 - 24, ROWH).ZIndex = 502
    if not on then
     item.MouseEnter:Connect(function() tween(item, TweenInfo.new(0.12), {BackgroundTransparency = 0.93}) end)
     item.MouseLeave:Connect(function() tween(item, TweenInfo.new(0.12), {BackgroundTransparency = 1}) end)
    end
    item.Activated:Connect(function() pick(o[1]) end)
   end
   local anchor = btn.AbsolutePosition
   local function shown(o)
    while o and o:IsA("GuiObject") do
     if not o.Visible or (o:IsA("CanvasGroup") and o.GroupTransparency > 0.5) then return false end
     o = o.Parent
    end
    return o == nil or not o:IsA("LayerCollector") or o.Enabled
   end
   watch = game:GetService("RunService").Heartbeat:Connect(function()
    if not menu then return end
    if not btn:IsDescendantOf(game) or not shown(btn) or _G._nv_menuShown == false or (btn.AbsolutePosition - anchor).Magnitude > 2 then close() end
   end)
   tween(chev, quick, {Rotation = 180})
  end
  btn.Activated:Connect(function()
   if menu then close(); return end
   if closedAt and os.clock() - closedAt < 0.15 then return end
   open()
  end)
  row.AncestryChanged:Connect(function()
   if not row:IsDescendantOf(game) then close() end
  end)
  build.live(row, function() label.Text = nameOf(spec.get()) end)
  return h
 end
 function kinds.chips(parent, spec, x, y, W, compact)
  local opts, widths, total = spec.options(), {}, 0
  for n, opt in opts do
   local w0 = textService:GetTextSize(opt[2], 12, Enum.Font.GothamBold, Vector2.new(200, 28)).X
   local tOpt = _G._nv_i18n and _G._nv_i18n.t(opt[2]) or opt[2]
   if tOpt ~= opt[2] then
    w0 = math.max(w0, textService:GetTextSize(tOpt, 12, Enum.Font.GothamBold, Vector2.new(200, 28)).X)
   end
   widths[n] = w0 + 28
   total += widths[n] + (n > 1 and 6 or 0)
  end
  local inline = compact or total <= W - 14 - 12 - 150
  local lines, cx = 1, 14
  if not inline then
   for _, w in widths do
    if cx > 14 and cx + w > W - 14 then lines += 1; cx = 14 end
    cx += w + 6
   end
  end
  local h = inline and (compact and COMPACT_H or ROW_H) or (44 + lines * 34 + 12)
  local row = build.row(parent, spec, x, y, W, h, inline and build.labelW(W - 12 - total) or (W - 28), false, compact)
  local cy, paintAll = inline and (h - 28) / 2 or 50, {}
  cx = inline and (W - 12 - total) or 14
  for n, opt in opts do
   local w = widths[n]
   if not inline and cx > 14 and cx + w > W - 14 then cx = 14; cy += 34 end
   local b = kit.softButton(row, cx, cy, w, 28, nil, nil, 14, true)
   b.ZIndex = 22
   local l = kit.text(b, opt[2], Enum.Font.GothamBold, 12, C.TEXT, 0, 0, w, 28, Enum.TextXAlignment.Center)
   l.Size = UDim2.fromScale(1, 1)
   l.ZIndex = 23
   local rest, held, tok = nil, false, 0
   b.MouseButton1Down:Connect(function()
    if held then return end
    held, tok = true, tok + 1
    rest = rest or b.Position
    tween(b, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(w - 4, 26), Position = rest + UDim2.fromOffset(2, 1)})
   end)
   local function release()
    if not held then return end
    held, tok = false, tok + 1
    local mine = tok
    tween(b, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.fromOffset(w, 28), Position = rest})
    task.delay(0.32, function() if tok == mine then rest = nil end end)
   end
   b.MouseButton1Up:Connect(release)
   b.MouseLeave:Connect(release)
   local g = b:FindFirstChildOfClass("UIGradient")
   paintAll[#paintAll + 1] = function()
    local on = spec.get() == opt[1]
    b.BackgroundColor3 = on and WHITE or Color3.new(1, 1, 1)
    if g then g.Enabled = not on end
    l.TextColor3 = on and INK or C.TEXT
   end
   b.Activated:Connect(function() if spec.get() ~= opt[1] then commit(spec, opt[1]) end end)
   cx += w + 6
  end
  build.live(row, function() for _, p in paintAll do p() end end)
  for _, p in paintAll do p() end
  return h
 end
 function kinds.fxColor(parent, spec, x, y, W, compact)
  local SWATCHES = {
   "#9A70FF", "#7C4DFF", "#54C6FF", "#22D3EE", "#2DD4BF", "#39D98A",
   "#A3E635", "#FFE066", "#FFB020", "#FF8A3D", "#FF5A3D", "#FF3D6E",
   "#FF6CBE", "#E879F9", "#F472B6", "#FFFFFF", "#C7C7D1", "#8A8A96",
  }
  local function hexColor(hex)
   local h = tostring(hex):gsub("#", "")
   return Color3.fromRGB(tonumber(h:sub(1, 2), 16) or 255, tonumber(h:sub(3, 4), 16) or 255, tonumber(h:sub(5, 6), 16) or 255)
  end
  local cell, gap = 26, 8
  local cols = math.max(4, math.floor((W - 28 + gap) / (cell + gap)))
  local rows = math.ceil(#SWATCHES / cols)
  local top = (spec.desc and spec.desc ~= "") and 46 or 38
  local h = top + rows * (cell + 4) + 2
  local row = build.row(parent, spec, x, y, W, h, W - 28, false, false)
  local paintAll = {}
  for i, hex in ipairs(SWATCHES) do
   local rr = math.floor((i - 1) / cols)
   local cc = (i - 1) % cols
   local sw = createInstance("TextButton", {
    Parent = row, Name = "ColorBox", Text = "", AutoButtonColor = false,
    BackgroundColor3 = hexColor(hex), BorderSizePixel = 0,
    Position = UDim2.fromOffset(14 + cc * (cell + gap), top + rr * (cell + 4)),
    Size = UDim2.fromOffset(cell, cell), ZIndex = 22,
   })
   createInstance("UICorner", { Parent = sw, CornerRadius = UDim.new(0, 8) })
   local stroke = createInstance("UIStroke", {
    Parent = sw, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.85,
   })
   pcall(function() stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
   local scale = createInstance("UIScale", { Parent = sw, Scale = 1 })
   sw.MouseEnter:Connect(function() tween(scale, TweenInfo.new(0.12), { Scale = 1.12 }) end)
   sw.MouseLeave:Connect(function() tween(scale, TweenInfo.new(0.15), { Scale = 1 }) end)
   local function paint()
    local cur = tostring(spec.get and spec.get() or ""):upper()
    local on = cur == hex:upper()
    stroke.Transparency = on and 0.02 or 0.85
    sw.BackgroundTransparency = on and 0 or 0.05
   end
   sw.Activated:Connect(function()
    if spec.get and spec.get() ~= hex and spec.set then commit(spec, { index = spec.slot, hex = hex }) end
   end)
   paintAll[#paintAll + 1] = paint
  end
  build.live(row, function() for _, p in paintAll do p() end end)
  for _, p in paintAll do p() end
  return h
 end
 function kinds.text(parent, spec, x, y, W, compact)
  if spec.wide and not compact then
   local row = build.row(parent, spec, x, y, W, 92, W - 28, false)
   build.field(row, spec, 14, 50, W - 28)
   return 92
  end
  local h = compact and COMPACT_H or ROW_H
  local words = math.max(textService:GetTextSize(tr(spec.label), 13, Enum.Font.GothamBold, Vector2.new(1e4, 1e4)).X,
   compact and 0 or textService:GetTextSize(tr(spec.desc or ""), 11, Enum.Font.GothamMedium, Vector2.new(1e4, 1e4)).X)
  local w = math.clamp(W - 42 - math.ceil(words), 92, spec.boxW or 128)
  local lw = build.labelW(W - 12 - w)
  h = build.height(spec, lw, compact)
  local row = build.row(parent, spec, x, y, W, h, lw, false, compact, true)
  build.field(row, spec, W - 12 - w, (h - 30) / 2, w)
  return h
 end
 function kinds.prefix(parent, spec, x, y, W, compact)
  local lw = build.labelW(W - 104)
  local h = build.height(spec, lw, compact)
  local row = build.row(parent, spec, x, y, W, h, lw, true, compact, true)
  local pill = build.tile(row, W - 12 - 92, (h - 28) / 2, 92, 28, 14)
  pill.ZIndex = 22
  local g = pill:FindFirstChildOfClass("UIGradient")
  local label = kit.text(pill, tostring(spec.get() or ""), Enum.Font.GothamBold, 13, C.TEXT, 0, 0, 92, 28, Enum.TextXAlignment.Center)
  label.ZIndex = 23
  local catcher = createInstance("TextBox", {
    Parent = row,
    Name = "PrefixCatcher",
    Text = "",
    BackgroundTransparency = 1,
    TextTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(1, 1),
    ClearTextOnFocus = true,
    ZIndex = 1,
  })
  local listening = false
  local function look()
   g.Enabled = not listening
   pill.BackgroundColor3 = listening and WHITE or Color3.new(1, 1, 1)
   label.TextColor3 = listening and INK or C.TEXT
   label.Text = listening and "Press a key" or tostring(spec.get() or "")
  end
  local function finish(value)
   if not listening then return end
   listening = false
   task.defer(function() _nvL.keybindListening = false end)
   if value then commit(spec, value) end
   pcall(look)
  end
  catcher:GetPropertyChangedSignal("Text"):Connect(function()
   if not listening then return end
   local first = string.match((string.gsub(catcher.Text, "%s", "")), utf8.charpattern)
   if not first then return end
   finish(first)
   catcher:ReleaseFocus()
  end)
  catcher.FocusLost:Connect(function() finish(nil) end)
  row.Activated:Connect(function()
   if _nvL.keybindListening then return end
   _nvL.keybindListening = true
   listening = true
   look()
   catcher.Text = ""
   catcher:CaptureFocus()
  end)
  build.live(row, look)
  return h
 end
 function kinds.theme(parent, spec, x, y, W)
  if type(_G._nv_themeSwatches) ~= "function" then return ROW_H end
  local custom = _G._nv_themeName == "Custom" and type(_G._nv_themePicker) == "function"
  local row = build.row(parent, spec, x, y, W, 94, W - 28, false, false)
  local chips, refresh = _G._nv_themeSwatches(row, {x = 14, y = 50, size = 30, gap = 6, z = 22, labelSize = 11, maxWidth = W - 28,
   onPick = function(name)
    if (name == "Custom") ~= custom and build.rerender then task.defer(build.rerender) end
   end})
  build.live(row, refresh)
  local chipsH = chips and chips.Size.Y.Offset or 30
  local h = 50 + chipsH + 14
  if custom then
   local _, sync = _G._nv_themePicker(row, {x = 14, y = 50 + chipsH + 12, w = W - 28, line = 28, rowH = 30, labelW = 70, z = 22, onChange = refresh})
   build.live(row, sync)
   h = h + 102
  end
  row.Size = UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, h)
  return h
 end
 local function layoutsMissing(parent, spec, x, y, W)
  local row = build.row(parent, spec, x, y, W, ROW_H, W - 28, false, true)
  for _, k in row:GetChildren() do if k:IsA("TextLabel") then k:Destroy() end end
  kit.text(row, "Layouts are unavailable", Enum.Font.GothamMedium, 12, SUBTLE, 14, 0, W - 28, ROW_H).ZIndex = 22
  return ROW_H
 end
 local function rerenderSoon()
  if build.rerender then task.defer(build.rerender) end
 end
 local function pillButton(row, x, y, w, text, onClick)
  local tile = build.tile(row, x, y, w, 28, 14)
  tile.ZIndex = 22
  local label = kit.text(tile, text, Enum.Font.GothamBold, 12, C.TEXT, 0, 0, w, 28, Enum.TextXAlignment.Center)
  label.ZIndex = 23
  local hit = createInstance("TextButton", {
    Parent = tile,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 24,
  })
  hit.Activated:Connect(onClick)
  return label, tile
 end
 local function iconButton(row, x, y, name, lit, onClick)
  local tile = build.tile(row, x, y, 28, 28, 14)
  tile.ZIndex = 22
  kit.icon(tile, name, 14, 7, 7, lit and C.TEXT or SUBTLE).ZIndex = 23
  local hit = createInstance("TextButton", {
    Parent = tile,
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 24,
  })
  hit.Activated:Connect(onClick)
  return tile
 end
 function kinds.tabs(parent, spec, x, y, W)
  local api = _G._nv_tabs
  if not api then return ROW_H end
  local order, hidden, start = api.state()
  local h = 76 + #order * 34
  local row = build.row(parent, spec, x, y, W, h, W - 28, false, false, true)
  for n, idx in order do
   local ry = 66 + (n - 1) * 34
   local off = hidden[idx] == true
   kit.text(row, api.name(idx), Enum.Font.GothamBold, 12, off and SUBTLE or C.TEXT, 14, ry, W - 170, 28).ZIndex = 22
   local bx = W - 42
   iconButton(row, bx, ry, "pin", start == idx, function() api.start(idx) end)
   bx -= 32
   if idx ~= 6 then iconButton(row, bx, ry, off and "eyeoff" or "eye", not off, function() api.hide(idx, not off) end) end
   bx -= 32
   iconButton(row, bx, ry, "arrowdown", n < #order, function() api.move(idx, 1) end)
   bx -= 32
   iconButton(row, bx, ry, "arrowup", n > 1, function() api.move(idx, -1) end)
  end
  return h
 end
 local panelTab = 1
 function kinds.panels(parent, spec, x, y, W)
  local tabs, api = _G._nv_tabs, _G._nv_panels
  if not (tabs and api) then return ROW_H end
  local list = api.list(panelTab)
  local h = 110 + math.max(#list, 1) * 34
  local row = build.row(parent, spec, x, y, W, h, W - 28, false, false, true)
  local function step(by)
   local idx = panelTab
   repeat idx = (idx - 1 + by) % 7 + 1 until idx ~= 6
   panelTab = idx
   rerenderSoon()
  end
  iconButton(row, 14, 66, "back", true, function() step(-1) end)
  iconButton(row, W - 42, 66, "chevronright", true, function() step(1) end)
  kit.text(row, tabs.name(panelTab), Enum.Font.GothamBold, 13, C.TEXT, 46, 66, W - 92, 28, Enum.TextXAlignment.Center).ZIndex = 22
  if #list == 0 then
   kit.text(row, "This tab has no panels to hide", Enum.Font.GothamMedium, 12, SUBTLE, 14, 100, W - 28, 28).ZIndex = 22
  end
  for n, p in list do
   local ry = 100 + (n - 1) * 34
   local label = (string.gsub(p.name, "(%l)(%u)", "%1 %2"))
   kit.text(row, label, Enum.Font.GothamBold, 12, p.hidden and SUBTLE or C.TEXT, 14, ry, W - 70, 28).ZIndex = 22
   iconButton(row, W - 42, ry, p.hidden and "eyeoff" or "eye", not p.hidden, function() api.hide(panelTab, p.name, not p.hidden) end)
  end
  return h
 end
 function kinds.layoutSave(parent, spec, x, y, W)
  local api = spec.api and spec.api() or _G._nv_layouts
  if not api then return layoutsMissing(parent, spec, x, y, W) end
  local row = createInstance("Frame", {
    Parent = parent,
    Name = spec.label,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(x, y),
    Size = UDim2.fromOffset(W, ROW_H),
    ZIndex = 21,
  })
  local fw = W - 14 - 92 - 26
  local bg = createInstance("Frame", {
    Parent = row,
    Position = UDim2.fromOffset(14, 13),
    Size = UDim2.fromOffset(fw, 30),
    BorderSizePixel = 0,
    ZIndex = 22,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.94,
    ClipsDescendants = true,
  })
  build.corner(bg, 10)
  local stroke = createInstance("UIStroke", {
    Parent = bg,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = Color3.new(1, 1, 1),
    Transparency = 0.92,
  })
  local box = createInstance("TextBox", {
    Parent = bg,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = C.TEXT,
    PlaceholderColor3 = PLACEHOLDER,
    PlaceholderText = spec.placeholder or "Name this layout",
    Text = "",
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.fromOffset(fw - 20, 30),
    ZIndex = 23,
  })
  local label
  local function name() return box.Text:match("^%s*(.-)%s*$") end
  local function paint()
   local n = name()
   local list = api.list()
   if api.reserved(n) then label.Text = "Taken"
   elseif n ~= "" and api.has(n) then label.Text = "Update"
   elseif n ~= "" and #list >= api.max then label.Text = "Full"
   else label.Text = "Save" end
  end
  local function save()
   if api.save(name()) then
    box.Text = ""
    rerenderSoon()
   end
  end
  label = pillButton(row, W - 12 - 92, 14, 92, "Save", save)
  box:GetPropertyChangedSignal("Text"):Connect(function()
   local n = utf8.len(box.Text)
   if n and n > 24 then box.Text = box.Text:sub(1, utf8.offset(box.Text, 25) - 1); return end
   paint()
  end)
  box.Focused:Connect(function() tween(stroke, TweenInfo.new(0.15), {Transparency = 0.7}) end)
  box.FocusLost:Connect(function(enter)
   tween(stroke, TweenInfo.new(0.15), {Transparency = 0.92})
   if enter then save() end
  end)
  paint()
  return ROW_H
 end
 local function savedList(parent, x, y, W)
  local L = {h = 0}
  local function divider()
   if L.h == 0 then return end
   createInstance("Frame", {
     Parent = parent,
     Position = UDim2.fromOffset(x + 14, y + L.h),
     Size = UDim2.fromOffset(W - 28, 1),
     BorderSizePixel = 0,
     BackgroundColor3 = Color3.new(1, 1, 1),
     BackgroundTransparency = 0.93,
     ZIndex = 22,
   })
  end
  function L.entry(title, desc, checked, button, onApply, onRemove)
   divider()
   local row = createInstance("Frame", {
     Parent = parent,
     Name = title,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Position = UDim2.fromOffset(x, y + L.h),
     Size = UDim2.fromOffset(W, ROW_H),
     ZIndex = 21,
   })
   local tx = 14
   if checked then
    kit.icon(row, "check", 16, 14, 11, C.TEXT).ZIndex = 22
    tx = 36
   end
   local right = 12 + 72 + (onRemove and 38 or 0) + 10
   kit.text(row, title, Enum.Font.GothamBold, 13, C.TEXT, tx, 11, W - tx - right, 16).ZIndex = 22
   local descLabel = kit.text(row, desc, Enum.Font.GothamMedium, 11, SUBTLE, 14, 30, W - 14 - right, 14)
   descLabel.ZIndex = 22
   pillButton(row, W - 12 - 72 - (onRemove and 38 or 0), 14, 72, button, onApply)
   if onRemove then
    local rm = build.tile(row, W - 12 - 30, 13, 30, 30, 15)
    rm.ZIndex = 22
    local icon = kit.icon(rm, "clear", 12, 9, 9, C.TEXT)
    icon.ZIndex = 23
    local hit = createInstance("TextButton", {
      Parent = rm,
      Text = "",
      AutoButtonColor = false,
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Size = UDim2.fromScale(1, 1),
      ZIndex = 24,
    })
    local hint
    _G._nv_micro.hold(hit, {
     host = rm,
     z = 22,
     label = descLabel,
     ink = Color3.new(1, 1, 1),
     inkFrom = {icon},
     done = "Removed",
     after = 0.35,
     onTap = function()
      local mine = {}
      hint = mine
      _G._nv_micro.crossfade(descLabel, "Hold to remove")
      task.delay(1.6, function()
       if hint == mine and descLabel.Parent then _G._nv_micro.crossfade(descLabel, desc) end
      end)
     end,
     onHold = onRemove,
    })
   end
   L.h += ROW_H
  end
  function L.note(text)
   divider()
   kit.text(parent, text, Enum.Font.GothamMedium, 12, SUBTLE, x + 14, y + L.h, W - 28, 40).ZIndex = 22
   L.h += 40
  end
  return L
 end
 function kinds.layoutList(parent, spec, x, y, W)
  local api = spec.api and spec.api() or _G._nv_layouts
  if not api then return layoutsMissing(parent, spec, x, y, W) end
  local list, last = api.list(), api.last()
  local L = savedList(parent, x, y, W)
  L.entry("Default", spec.defaultDesc or "Back to how Yunk sets it", false, spec.button or "Apply", function()
   api.reset()
   rerenderSoon()
  end, nil)
  if #list == 0 then
   L.note(spec.empty or "No saved layouts yet.")
  else
   for _, l in list do
    local layoutName = l.name
    L.entry(layoutName, api.dateText(l.at), last == layoutName, spec.button or "Apply", function()
     api.apply(layoutName)
     rerenderSoon()
    end, function()
     api.remove(layoutName)
     rerenderSoon()
    end)
   end
  end
  return L.h
 end
 function kinds.windowList(parent, spec, x, y, W)
  local api = _G._nv_windows
  local L = savedList(parent, x, y, W)
  if not api then L.note("Saved windows are unavailable.") return L.h end
  api.load()
  local list = api.pending
  if #list == 0 then
   L.note(_G._nv_saveWindows and "Windows you leave open show up here next time." or "Turn on Save windows to keep them for next time.")
   return L.h
  end
  L.entry("Restore all", #list == 1 and "Opens 1 window from last time" or ("Opens " .. #list .. " windows from last time"), false, "Restore", function()
   api.restoreAll(rerenderSoon)
  end, nil)
  for _, e in list do
   local cmd = e.cmd
   L.entry(e.title, "Open last time", false, "Open", function()
    api.open(cmd)
    rerenderSoon()
   end, function()
    api.forget(cmd)
    rerenderSoon()
   end)
  end
  return L.h
 end
 function kinds.button(parent, spec, x, y, W, compact)
  local lw = build.labelW(W - 104)
  local h = build.height(spec, lw, compact)
  local row = build.row(parent, spec, x, y, W, h, lw, true, compact, true)
  local pill = build.tile(row, W - 12 - 92, (h - 28) / 2, 92, 28, 14)
  pill.ZIndex = 22
  kit.text(pill, spec.button or "Open", Enum.Font.GothamBold, 12, C.TEXT, 0, 0, 92, 28, Enum.TextXAlignment.Center).ZIndex = 23
  row.Activated:Connect(function() if spec.run then pcall(spec.run) end end)
  return h
 end
 function kinds.action(parent, spec, x, y, W, compact)
  ensureImports()
  local lw = build.labelW(W - 104)
  local h = build.height(spec, lw, compact)
  local row = build.row(parent, spec, x, y, W, h, lw, false, compact, true)
  local pill = build.tile(row, W - 12 - 92, (h - 28) / 2, 92, 28, 14)
  pill.ZIndex = 22
  local imp = imports[spec.slot]
  local status = kit.text(pill, imp and statusText(imp.value and imp.value.Text) or "Unavailable", Enum.Font.GothamBold, 12, C.TEXT, 0, 0, 92, 28, Enum.TextXAlignment.Center)
  status.ZIndex = 23
  importStatus[spec.slot] = status
  if imp and imp.button then
   local b = imp.button
   b.Parent = row; b.Position = UDim2.new(); b.Size = UDim2.fromScale(1, 1); b.BackgroundTransparency = 1; b.ZIndex = 25
   if not b:GetAttribute("NvHover") then
    b:SetAttribute("NvHover", true)
    b.MouseEnter:Connect(function() local r = b.Parent; if r and r:IsA("GuiObject") then tween(r, TweenInfo.new(0.15), {BackgroundTransparency = 0.96}) end end)
    b.MouseLeave:Connect(function() local r = b.Parent; if r and r:IsA("GuiObject") then tween(r, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end end)
   end
  end
  return h
 end

 local current, query = "General", ""
 local render, pickCategory
 build.rerender = function() if render then render(true) end end
 _G._nv_settingsRefresh = build.rerender
 _G._nv_settingsMap = function()
  local groups, order = {}, {}
  for _, spec in SPECS do
   local key = tostring(spec.cat) .. ", " .. tostring(spec.group)
   if not groups[key] then
    groups[key] = {}
    order[#order + 1] = key
   end
   table.insert(groups[key], tostring(spec.label))
  end
  for i, key in order do order[i] = key .. ": " .. table.concat(groups[key], "; ") end
  return table.concat(order, "\n")
 end

 local account = kit.card(deck, "Account", "tr", 270, 0, 200, 44)
 local face = createInstance("ImageLabel", {
   Parent = account,
   Position = UDim2.fromOffset(7, 7),
   Size = UDim2.fromOffset(30, 30),
   BorderSizePixel = 0,
   ZIndex = 21,
   BackgroundColor3 = Color3.fromRGB(40, 40, 44),
 })
 _G._nv_setThumb(face, lp.UserId, "AvatarHeadShot", 150)
 createInstance("UICorner", { Parent = face, CornerRadius = UDim.new(1, 0) })
 local accountName = kit.text(account, lp.DisplayName, Enum.Font.GothamBold, 13, C.TEXT, 46, 6, 122, 16)
 kit.text(account, "@" .. lp.Name, Enum.Font.GothamMedium, 10, SUBTLE, 46, 23, 122, 14)
 kit.icon(account, "chevronright", 14, 200 - 30, 15, SUBTLE)
 for _, h in {"DragHandle", "ResizeCorner", "ResizeSide", "ResizeTop"} do
  local z = account:FindFirstChild(h); if z then z:Destroy() end
 end
 local accountHit = createInstance("TextButton", {
   Parent = account,
   Text = "",
   AutoButtonColor = false,
   BackgroundColor3 = Color3.new(1, 1, 1),
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Size = UDim2.fromScale(1, 1),
   ZIndex = 24,
 })
 build.corner(accountHit, 22)
 createInstance("UIScale", { Parent = accountHit })
 accountHit.MouseEnter:Connect(function() tween(accountHit, TweenInfo.new(0.15), {BackgroundTransparency = 0.96}) end)
 accountHit.MouseLeave:Connect(function() tween(accountHit, TweenInfo.new(0.15), {BackgroundTransparency = 1}) end)

 local search = kit.card(deck, "Search", "tr", 0, 0, 260, 44)
 kit.icon(search, "search", 16, 16, 14, SUBTLE)
 local searchBox = createInstance("TextBox", {
   Parent = search,
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Font = Enum.Font.GothamMedium,
   TextSize = 13,
   TextColor3 = C.TEXT,
   PlaceholderColor3 = PLACEHOLDER,
   PlaceholderText = "Search settings",
   Text = "",
   ClearTextOnFocus = false,
   TextXAlignment = Enum.TextXAlignment.Left,
   TextTruncate = Enum.TextTruncate.AtEnd,
   Position = UDim2.fromOffset(42, 0),
   Size = UDim2.fromOffset(176, 44),
   ZIndex = 21,
 })
 local clearBtn = createInstance("TextButton", {
   Parent = search,
   Text = "",
   AutoButtonColor = false,
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Position = UDim2.fromOffset(260 - 36, 10),
   Size = UDim2.fromOffset(24, 24),
   ZIndex = 22,
   Visible = false,
 })
 kit.icon(clearBtn, "clear", 14, 5, 5, SUBTLE).ZIndex = 23

 local catCard = kit.card(deck, "Categories", "bl", 0, 0, 210, 360)
 kit.text(catCard, "Categories", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 160, 18)
 local catRows, catLabels = {}, {}
 local glide = createInstance("Frame", {
   Parent = catCard,
   Name = "Glide",
   BackgroundColor3 = Color3.new(1, 1, 1),
   BackgroundTransparency = 0.9,
   BorderSizePixel = 0,
   ZIndex = 19,
 })
 build.corner(glide, 12)
 local function countIn(cat)
  local n = 0
  for _, spec in SPECS do if spec.cat == cat then n += 1 end end
  return n
 end
 local function udimNear(a, b)
  return math.abs(a.X.Scale - b.X.Scale) < 0.001 and math.abs(a.Y.Scale - b.Y.Scale) < 0.001
   and math.abs(a.X.Offset - b.X.Offset) < 0.5 and math.abs(a.Y.Offset - b.Y.Offset) < 0.5
 end
 local function moveGlide(row, instant)
  if not (glide.Parent and row and row.Parent) then return end
  local pos, size = row.Position, row.Size
  if size.X.Offset <= 0 and size.X.Scale <= 0 then return end
  local parked = glide.Size.Y.Offset <= 0 and glide.Size.Y.Scale <= 0
  local there = udimNear(glide.Position, pos) and udimNear(glide.Size, size)
  if instant or parked or there then
   if not there then
    tween(glide, TweenInfo.new(0), {Position = pos, Size = size})
    glide.Position, glide.Size = pos, size
   end
   return
  end
  if not tween(glide, catPan, {Position = pos, Size = size}) then
   glide.Position, glide.Size = pos, size
  end
 end
 local function paintCats(instant)
  moveGlide(catRows[current], instant)
  local searching = query ~= ""
  tween(glide, quick, {BackgroundTransparency = searching and 1 or 0.9})
  for name, l in catLabels do
   tween(l, quick, {TextTransparency = (name == current and not searching) and 0 or 0.35})
  end
 end
 local CAT_STEP = #CATS > 8 and 35 or 38
 local CAT_H = CAT_STEP - 4
 for n, c in CATS do
  local row = createInstance("TextButton", {
    Parent = catCard,
    Name = c[1],
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(12, (#CATS > 8 and 38 or 40) + (n - 1) * CAT_STEP),
    Size = UDim2.fromOffset(186, CAT_H),
    ZIndex = 20,
  })
  local tile = build.tile(row, 5, math.floor((CAT_H - 24) / 2), 24, 24, 8)
  tile:FindFirstChildOfClass("UIGradient").Enabled = false
  tile.BackgroundColor3 = CAT_TINT[c[1]][1]
  kit.icon(tile, c[2], 14, 5, 5, CAT_TINT[c[1]][2]).ZIndex = 22
  local l = kit.text(row, c[1], Enum.Font.GothamBold, 13, C.TEXT, 38, 0, 104, CAT_H)
  l.TextTransparency = 0.35
  kit.text(row, tostring(countIn(c[1])), Enum.Font.GothamMedium, 11, SUBTLE, 186 - 10 - 28, 0, 28, CAT_H, Enum.TextXAlignment.Right)
  catRows[c[1]], catLabels[c[1]] = row, l
  row:SetAttribute("NoPress", true)
  row.MouseEnter:Connect(function() if c[1] ~= current or query ~= "" then tween(l, quick, {TextTransparency = 0.1}) end end)
  row.MouseLeave:Connect(function() if c[1] ~= current or query ~= "" then tween(l, quick, {TextTransparency = 0.35}) end end)
  row.Activated:Connect(function() pickCategory(c[1]) end)
 end

 local OPT_W, PAD = 296, 12
 local COL_W = OPT_W - PAD * 2
 local optCard = kit.card(deck, "Options", "bl", 224, 0, OPT_W, 360)
 local heroTitle = kit.text(optCard, "", Enum.Font.GothamBold, 16, C.TEXT, 18, 14, OPT_W - 18 - 60, 20)
 local heroDesc = kit.text(optCard, "", Enum.Font.GothamMedium, 11, SUBTLE, 18, 36, OPT_W - 18 - 60, 14)
 local heroTile = build.tile(optCard, OPT_W - 16 - 36, 14, 36, 36, 12)
 local heroFill = heroTile:FindFirstChildOfClass("UIGradient")
 local heroIcon = kit.icon(heroTile, CAT_ICON[current], 18, 9, 9, C.TEXT)
 heroIcon.ZIndex = 22
 local content = createInstance("ScrollingFrame", {
   Parent = optCard,
   Name = "OptionsList",
   BackgroundTransparency = 1,
   BorderSizePixel = 0,
   Position = UDim2.fromOffset(0, 62),
   Size = UDim2.fromOffset(OPT_W, 360 - 62),
   ScrollBarThickness = 0,
   CanvasSize = UDim2.new(),
   ZIndex = 20,
   ScrollingDirection = Enum.ScrollingDirection.Y,
 })
 local pad = createInstance("UIPadding", {
   Parent = content,
   PaddingLeft = UDim.new(0, PAD),
   PaddingRight = UDim.new(0, PAD),
   PaddingTop = UDim.new(0, 4),
 })
 if _G._nv_scrollFade then pcall(_G._nv_scrollFade, content) end

 local function clearContent()
  for _, imp in imports do
   if imp.button and importHolder then imp.button.Parent = importHolder end
  end
  for _, child in content:GetChildren() do
   if child:IsA("GuiObject") then child:Destroy() end
  end
 end
 local function label(value, font, size, color, x, y, w, h)
  local l = kit.text(content, value, font, size, color, x, y, w, h)
  l.TextYAlignment = Enum.TextYAlignment.Top
  return l
 end
 local function matches(spec, q)
  local hay = (spec.label .. " " .. (spec.desc or "") .. " " .. spec.group .. " " .. spec.cat .. " " .. (spec.keys or "")):lower()
  for word in q:gmatch("%S+") do
   if not hay:find(word, 1, true) then return false end
  end
  return true
 end
 local function placeGroup(key, rows, y)
  label(key, Enum.Font.GothamBold, 12, SUBTLE, 6, y, COL_W - 12, 16)
  y += 24
  local panel = createInstance("Frame", {
    Parent = content,
    Name = key,
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.955,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0, y),
    ZIndex = 20,
  })
  build.corner(panel, 14)
  local h = 0
  for n, spec in rows do
   if n > 1 then
    local line = createInstance("Frame", {
      Parent = panel,
      Position = UDim2.fromOffset(14, h),
      Size = UDim2.fromOffset(COL_W - 28, 1),
      BorderSizePixel = 0,
      BackgroundColor3 = Color3.new(1, 1, 1),
      BackgroundTransparency = 0.93,
      ZIndex = 22,
    })
   end
   local ok, rh = pcall(kinds[spec.kind], panel, spec, 0, h, COL_W, false)
   if not ok then warn("Yunk settings row " .. tostring(spec.label) .. ": " .. tostring(rh)) end
   h += (ok and tonumber(rh)) or ROW_H
  end
  panel.Size = UDim2.fromOffset(COL_W, h)
  y += h
  local foot = query == "" and rows[#rows].foot
  if foot then
   local fh = textService:GetTextSize(foot, 11, Enum.Font.GothamMedium, Vector2.new(COL_W - 12, 200)).Y
   local l = label(foot, Enum.Font.GothamMedium, 11, SUBTLE, 6, y + 8, COL_W - 12, fh + 2)
   l.TextWrapped = true
   y += 8 + fh
  end
  return y
 end
 render = function(keepScroll)
  local scrollY = content.CanvasPosition.Y
  clearContent()
  local list = {}
  for _, spec in SPECS do
   if (query == "" and spec.cat == current) or (query ~= "" and matches(spec, query)) then list[#list + 1] = spec end
  end
  if query == "" then
   heroTitle.Text = current
   heroDesc.Text = CAT_DESC[current] or ""
  else
   heroTitle.Text = "Results"
   heroDesc.Text = #list == 1 and "1 setting matches your search" or (#list .. " settings match your search")
  end
  _G._nv_lazyFluent(heroIcon, query == "" and CAT_ICON[current] or "search")
  local heroTint = query == "" and CAT_TINT[current] or nil
  heroFill.Enabled = heroTint == nil
  heroTile.BackgroundColor3 = heroTint and heroTint[1] or Color3.new(1, 1, 1)
  heroIcon.ImageColor3 = heroTint and heroTint[2] or C.TEXT
  local y, i = 0, 1
  while i <= #list do
   local key = query == "" and list[i].group or list[i].cat
   local rows = {list[i]}
   while list[i + #rows] and (query == "" and list[i + #rows].group or list[i + #rows].cat) == key do rows[#rows + 1] = list[i + #rows] end
   y = placeGroup(key, rows, y > 0 and y + 20 or 0)
   i += #rows
  end
  if #list == 0 then
   local empty = label("Nothing matches that. Try another word.", Enum.Font.GothamMedium, 12, SUBTLE, 6, 4, COL_W - 12, 32)
   empty.TextWrapped = true
   y = 40
  end
  content.CanvasSize = UDim2.fromOffset(0, y + 24)
  if keepScroll then
   task.defer(function() content.CanvasPosition = Vector2.new(0, scrollY) end)
  else
   content.CanvasPosition = Vector2.zero
  end
 end
 pickCategory = function(name)
  local wasSearching = query ~= ""
  if wasSearching then query = ""; searchBox.Text = "" end
  if current == name and not wasSearching then return end
  current = name
  paintCats()
  render()
  if _G._nv_reveal then pcall(_G._nv_reveal, content, 0, 0) end
 end

 local quickCard = kit.card(deck, "QuickSettings", "br", 0, 187, 330, 173)
 kit.text(quickCard, "Quick settings", Enum.Font.GothamBold, 14, C.TEXT, 18, 16, 200, 18)
 local QUICK = {
  {"Unlock FPS", "Unlock FPS", "speed", "blue", "On", "Off"},
  {"Hide nametags", "Nametags", "eyeoff", "purple", "Hidden", "Shown"},
  {"Anti-spam bot", "Anti-spam", "shield", "teal", "On", "Off"},
 }
 for n, q in QUICK do
  local spec = specByLabel(q[1])
  if spec then
   local tint = TINT[q[4]]
   local b = kit.softButton(quickCard, 16 + (n - 1) * 102, 40, 94, 117, nil, nil, 18)
   local g = b:FindFirstChildOfClass("UIGradient")
   local i = kit.icon(b, q[3], 20, 14, 14, C.TEXT); i.ZIndex = 22
   kit.text(b, q[2], Enum.Font.GothamBold, 12, C.TEXT, 14, 74, 74, 16).ZIndex = 22
   local state = kit.text(b, "", Enum.Font.GothamMedium, 11, SUBTLE, 14, 92, 74, 14); state.ZIndex = 22
   local function paint()
    local on = spec.get() == true
    g.Enabled = not on
    b.BackgroundColor3 = on and tint[1] or Color3.new(1, 1, 1)
    tween(i, quick, {ImageColor3 = on and tint[2] or C.TEXT})
    state.Text = on and q[5] or q[6]
   end
   b.Activated:Connect(function() commit(spec, not (spec.get() == true)) end)
   build.live(b, paint)
   paint()
  end
 end

 local shortcuts = kit.card(deck, "Shortcuts", "br", 0, 0, 330, 173)
 kit.header(shortcuts, "Shortcuts", "keyboard")
 local SHORTCUTS = {"Prefix", "Toggle interface"}
 for n, name in SHORTCUTS do
  local spec = specByLabel(name)
  if spec then
   local y = 44 + (n - 1) * ROW_H
   local ok, err = pcall(kinds[spec.kind], shortcuts, spec, 4, y, 322, false)
   if not ok then warn("Yunk settings shortcut " .. name .. ": " .. tostring(err)) end
   if n < #SHORTCUTS then
    local line = createInstance("Frame", {
      Parent = shortcuts,
      Position = UDim2.fromOffset(18, y + ROW_H - 1),
      Size = UDim2.fromOffset(330 - 36, 1),
      BorderSizePixel = 0,
      BackgroundColor3 = Color3.new(1, 1, 1),
      BackgroundTransparency = 0.94,
      ZIndex = 20,
    })
   end
  end
 end

 searchBox:GetPropertyChangedSignal("Text"):Connect(function()
  local q = (searchBox.Text:match("^%s*(.-)%s*$") or ""):lower()
  clearBtn.Visible = searchBox.Text ~= ""
  if q == query then return end
  query = q
  paintCats()
  render()
 end)
 clearBtn.Activated:Connect(function() searchBox.Text = "" end)
 accountHit.Activated:Connect(function() pickCategory("Chat & Identity") end)

 paintCats(true)
 render()

 _G._nv_deckRefresh[6] = function()
  accountName.Text = lp.DisplayName
  repaint()
 end
 end
 _G._nv_queueTab(6, build)
end
