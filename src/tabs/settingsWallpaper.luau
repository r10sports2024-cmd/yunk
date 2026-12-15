return function(env, scroll, startY)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local font = env.font
local makeCard = env.makeCard
local makeRow = env.makeRow
local sfx = env.sfx
	local function fileAt(path)
		if type(isfile) ~= "function" then return false end
		local ok, res = pcall(isfile, path)
		return ok and res == true
	end
	local function folderAt(path)
		if type(isfolder) ~= "function" then return false end
		local ok, res = pcall(isfolder, path)
		return ok and res == true
	end
	local function baseOf(path)
		local s = string.gsub(tostring(path), "\\", "/")
		return s:match("([^/]+)/*$") or s
	end
	local function workspacePath(path)
		local s = string.gsub(tostring(path), "\\", "/")
		if s:match("^/") or s:match("^%a:/") then
			local from = string.lower(s):find("/workspace/", 1, true)
			if from then s = s:sub(from + 11) end
		end
		s = string.gsub(s, "^%./+", "")
		s = string.gsub(s, "^/+", "")
		return s
	end
	local function listAt(dir)
		if type(listfiles) ~= "function" then return nil end
		local ok, files = pcall(listfiles, dir)
		if not ok or type(files) ~= "table" then return nil end
		local out = {}
		for _, path in files do
			if type(path) == "string" then
				local clean = workspacePath(path)
				if clean ~= path and clean ~= "" and (fileAt(clean) or folderAt(clean)) then
					out[#out + 1] = clean
				else
					out[#out + 1] = path
				end
			end
		end
		return out
	end
	local function workspaceRoot()
		for _, dir in { "", ".", "./" } do
			local files = listAt(dir)
			if files and #files > 0 then return files end
		end
		return {}
	end
	local SKIP_FOLDERS = {
		yunk = true, dex = true, client_cache = true, serverhistory = true,
		luaprot = true, luaprotv2 = true, fallen = true, ["molto-icons"] = true, ["lucide-icons"] = true,
	}
	local function skipFolder(name)
		return SKIP_FOLDERS[name] or name:find("^static_content") ~= nil or name:find("%-assets$") ~= nil
	end
	local function walkWorkspace(maxDepth, visit)
		local queue = { { workspaceRoot(), 0 } }
		local visited = {}
		local head, scanned = 1, 0
		while head <= #queue do
			local files, depth = queue[head][1], queue[head][2]
			head = head + 1
			for _, path in files do
				scanned = scanned + 1
				if scanned % 200 == 0 then task.wait() end
				local name = string.lower(baseOf(path))
				local isDir = folderAt(path)
				visit(path, name, isDir)
				local key = string.lower(path)
				if isDir and depth < maxDepth and not visited[key] and (depth == 0 or not skipFolder(name)) then
					visited[key] = true
					local inner = listAt(path)
					if inner then queue[#queue + 1] = { inner, depth + 1 } end
				end
			end
		end
	end
	local function readText(path)
		if type(readfile) ~= "function" then return nil end
		local ok, raw = pcall(readfile, path)
		if ok and type(raw) == "string" and #raw > 0 then return raw end
		return nil
	end
	local function decodeJson(raw)
		local ok, tbl = pcall(function()
			return game:GetService("HttpService"):JSONDecode(raw)
		end)
		if ok and type(tbl) == "table" then return tbl end
		return nil
	end
	local function ensureCustomFolder()
		pcall(function()
			if not isfolder("Yunk") then makefolder("Yunk") end
			if not isfolder("Yunk/custom") then makefolder("Yunk/custom") end
		end)
	end
	local function safeName(name, fallback)
		local s = type(name) == "string" and name or ""
		s = string.gsub(s, '[\\/:*?"<>|%c]', "_")
		s = string.gsub(s, "^%s+", "")
		s = string.gsub(s, "[%s%.]+$", "")
		if s == "" then return fallback end
		return s
	end
	local function nameAllocator(fallback)
		local used = {}
		return function(name)
			local base = safeName(name, fallback)
			local out = base
			local n = 2
			while used[string.lower(out)] do
				out = base .. "_" .. n
				n = n + 1
			end
			used[string.lower(out)] = true
			return out
		end
	end
	local function animSource(src)
		if src:match("^%s*return[%s{(]") then return src end
		local compile = loadstring or load
		if type(compile) ~= "function" then
			if src:match("^%s*{") then return "return " .. src end
			return src
		end
		local ok, fn = pcall(compile, "return " .. src)
		if ok and fn then return "return " .. src end
		return src
	end
	local writeFailed = false
	local function saveFile(path, src)
		local ok = pcall(writefile, path, src)
		if ok and (type(isfile) ~= "function" or fileAt(path)) then return true end
		writeFailed = true
		return false
	end
	local function saveEmote(alloc, name, src, ext)
		for _ = 1, 200 do
			local base = "Yunk/custom/" .. alloc(name)
			local path = base .. "." .. ext
			if not fileAt(path) or readText(path) == src then
				if saveFile(path, src) then return base end
				return nil
			end
		end
		return nil
	end
	local function flash(val, text)
		val.Text = text
		task.delay(3, function()
			if val and val.Parent then val.Text = "copy" end
		end)
	end
	local function finishImport(val, title, saved, fallback, hint)
		if saved == 0 and writeFailed then
			fallback, hint = "write failed", "Your executor blocked saving to Yunk/custom"
		end
		writeFailed = false
		if saved > 0 then
			if _nvL.reloadCustom then pcall(_nvL.reloadCustom) end
			pcall(_nvL.notify, title, saved .. " emote" .. (saved == 1 and "" or "s") .. " imported to Custom tab", 4)
			flash(val, saved .. " saved")
		else
			if hint then pcall(_nvL.notify, title, hint, 4) end
			flash(val, fallback)
		end
		if sfx.scroll then pcall(sfx.scroll) end
	end
	local function importFromFiles(direct, matches, importer)
		local found, decoded = false, false
		local tried = {}
		local function try(path)
			local key = string.lower(path)
			if tried[key] then return 0 end
			tried[key] = true
			local raw = readText(path)
			if not raw then return 0 end
			found = true
			local tbl = decodeJson(raw)
			if not tbl then return 0 end
			decoded = true
			return importer(tbl)
		end
		for _, path in direct do
			if fileAt(path) then
				local saved = try(path)
				if saved > 0 then return saved, true, true end
			end
		end
		local hits, loose = {}, {}
		walkWorkspace(3, function(path, name, isDir)
			if not isDir then
				local kind = matches(path, name)
				if kind == "exact" then hits[#hits + 1] = path
				elseif kind then loose[#loose + 1] = path end
			end
		end)
		for _, path in loose do hits[#hits + 1] = path end
		for _, path in hits do
			local saved = try(path)
			if saved > 0 then return saved, true, true end
		end
		return 0, found, decoded
	end
	local function finishFileImport(val, title, saved, found, decoded, fileName)
		if saved > 0 then
			finishImport(val, title, saved)
		elseif not found then
			finishImport(val, title, 0, "not found", "Put " .. fileName .. " in your executor's workspace folder")
		elseif not decoded then
			finishImport(val, title, 0, "bad json", fileName .. " could not be read")
		else
			finishImport(val, title, 0, "empty", fileName .. " has no custom emotes")
		end
	end
	local baseY = startY or 404
	local akLabelY = baseY
	local akCardY = akLabelY + 26
	createInstance("TextLabel", {
		Parent = scroll,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, akLabelY),
		Size = UDim2.new(1, -40, 0, 18),
		Font = font,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = C.SUB,
		Text = "AK ADMIN",
		ZIndex = 12,
	})

	local akCard = makeCard(scroll, akCardY, 108)
	local akVal = makeRow(akCard, 0, "Copy AK Emotes", "copy", true)
	local akBtn = createInstance("TextButton", { Parent = akVal.Parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", ZIndex = 15 })

	akBtn.MouseButton1Click:Connect(function()
		if akVal.Text ~= "copy" then return end
		akVal.Text = "searching"
		task.spawn(function()
			local saved, found, decoded = importFromFiles({
				"custom_animations.json",
				" custom_animations.json",
				"AK_ADMIN/custom_animations.json",
				"AK_ADMIN/ custom_animations.json",
				"ak/custom_animations.json",
			}, function(path, name)
				if not name:match("^%s*custom_animations%.json$") then return false end
				local low = string.lower(path)
				if low:find("slate", 1, true) or low:find("onyx", 1, true) then return false end
				return "exact"
			end, function(tbl)
				ensureCustomFolder()
				local count = 0
				local nextName = nameAllocator("ak_emote")
				for emoteName, luaSource in tbl do
					if type(luaSource) == "string" and #luaSource > 0 then
						if saveEmote(nextName, emoteName, animSource(luaSource), "lua") then
							count = count + 1
						end
					end
				end
				return count
			end)
			finishFileImport(akVal, "AK Emotes", saved, found, decoded, "custom_animations.json")
		end)
	end)

	local m7Val = makeRow(akCard, 36, "Copy M7 Emotes", "copy", true)
	local m7Btn = createInstance("TextButton", { Parent = m7Val.Parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", ZIndex = 15 })

	m7Btn.MouseButton1Click:Connect(function()
		if m7Val.Text ~= "copy" then return end
		m7Val.Text = "searching"
		task.spawn(function()
			local saved, found, decoded = importFromFiles({
				"moist_config.json",
				"Moist_config.json",
			}, function(_, name)
				if name == "moist_config.json" then return "exact" end
				return name:match("^moist_config.*%.json$") and "loose" or false
			end, function(tbl)
				local list = tbl.reanimationCustomAnims or tbl.customAnims or tbl.customAnimations
				if type(list) ~= "table" then return 0 end
				ensureCustomFolder()
				local count = 0
				local nextName = nameAllocator("m7_emote")
				for key, entry in list do
					local name, code
					if type(entry) == "table" then
						name = entry.name or entry.title or entry.label or entry.id
						code = entry.code or entry.source or entry.src or entry.script or entry.content or entry.data or entry.lua
					elseif type(key) == "string" then
						code = entry
					end
					if type(name) == "number" then name = tostring(name) end
					if type(name) ~= "string" and type(key) == "string" then name = key end
					if type(code) == "string" and #code > 0 then
						if saveEmote(nextName, name, animSource(code), "lua") then
							count = count + 1
						end
					end
				end
				return count
			end)
			finishFileImport(m7Val, "M7 Emotes", saved, found, decoded, "moist_config.json")
		end)
	end)

	local slVal = makeRow(akCard, 72, "Copy Slate/Onyx Emotes", "copy", false)
	local slBtn = createInstance("TextButton", { Parent = slVal.Parent, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", ZIndex = 15 })

	slBtn.MouseButton1Click:Connect(function()
		if slVal.Text ~= "copy" then return end
		slVal.Text = "searching"
		task.spawn(function()
			local isDir, isFile, baseName = folderAt, fileAt, baseOf
			local function pathLow(path)
				return string.lower((string.gsub(tostring(path), "\\", "/")))
			end

			local customsDirs = {}
			local jsonFiles = {}
			local seen = {}
			local function addDir(path)
				if type(path) ~= "string" or path == "" then return end
				local k = pathLow(path)
				if seen[k] then return end
				seen[k] = true
				customsDirs[#customsDirs + 1] = path
			end
			local function addJson(path)
				if type(path) ~= "string" or path == "" then return end
				local k = pathLow(path)
				if seen["j:" .. k] then return end
				seen["j:" .. k] = true
				jsonFiles[#jsonFiles + 1] = path
			end

			local direct = {
				"slate/reanimation/customs",
				"slate/reanimation/Customs",
				"Slate/reanimation/customs",
				"onyx/reanimation/customs",
				"Onyx/reanimation/customs",
				"OnyxV2Folder/customs",
				"slate/reanimation/custom_animations.json",
				"Slate/reanimation/custom_animations.json",
				"onyx/reanimation/custom_animations.json",
				"Onyx/reanimation/custom_animations.json",
			}
			for i = 1, #direct do
				local p = direct[i]
				if isDir(p) then
					addDir(p)
				elseif isFile(p) then
					addJson(p)
				end
			end

			pcall(walkWorkspace, 4, function(path, b, dir)
				if b == "customs" and dir then
					addDir(path)
				elseif b == "custom_animations.json" and not dir then
					local lp = pathLow(path)
					if lp:find("slate", 1, true) or lp:find("onyx", 1, true) or lp:find("reanimation/", 1, true) then
						addJson(path)
					end
				end
			end)

			pcall(function()
				if not isfolder("Yunk") then makefolder("Yunk") end
				if not isfolder("Yunk/custom") then makefolder("Yunk/custom") end
			end)

			local saved = 0
			local uniqueName = nameAllocator("slate_emote")
			local function looksLikeAnim(src)
				if type(src) ~= "string" or #src < 40 then return false end
				return src:find("CFrame", 1, true) or src:find("Time", 1, true) or src:find("return", 1, true)
			end
			local written = {}
			local function writeOnce(emoteName, ext, src)
				local key = tostring(emoteName) .. "\0" .. src
				if written[key] then return end
				written[key] = true
				local base = saveEmote(uniqueName, emoteName, src, ext)
				if not base then return end
				saved = saved + 1
				pcall(function()
					local n = 2
					while isfile(base .. "_" .. n .. "." .. ext) do
						local copy = base .. "_" .. n .. "." .. ext
						if readfile(copy) == src then delfile(copy) end
						n = n + 1
					end
				end)
			end
			local function writeAnim(emoteName, luaSource)
				if not looksLikeAnim(luaSource) then return end
				writeOnce(emoteName, "lua", animSource(luaSource))
			end
			local function importJsonMap(raw)
				local ok, tbl = pcall(function()
					return game:GetService("HttpService"):JSONDecode(raw)
				end)
				if not ok or type(tbl) ~= "table" then return false end
				local any = false
				if tbl.reanimationCustomAnims and type(tbl.reanimationCustomAnims) == "table" then
					for _, entry in tbl.reanimationCustomAnims do
						if type(entry) == "table" and type(entry.code) == "string" then
							writeAnim(entry.name, entry.code)
							any = true
						end
					end
				end
				for emoteName, luaSource in tbl do
					if type(emoteName) == "string" and type(luaSource) == "string" then
						writeAnim(emoteName, luaSource)
						any = true
					end
				end
				return any
			end

			for i = 1, #jsonFiles do
				local raw
				pcall(function() raw = readfile(jsonFiles[i]) end)
				if type(raw) == "string" and #raw > 0 then
					pcall(importJsonMap, raw)
				end
			end

			for i = 1, #customsDirs do
				local files = listAt(customsDirs[i])
				if files then
					for _, path in files do
						local b = baseName(path)
						local ext = string.lower((b:match("%.([^%.]+)$") or ""))
						if ext == "lua" or ext == "txt" or ext == "json" then
							local raw
							pcall(function() raw = readfile(path) end)
							if type(raw) == "string" and #raw > 0 then
								if ext == "json" then
									local decoded = false
									pcall(function()
										decoded = importJsonMap(raw)
									end)
									if not decoded then
										writeOnce(b:gsub("%.[^%.]+$", ""), "json", raw)
									end
								else
									if looksLikeAnim(raw) then
										writeAnim(b:gsub("%.[^%.]+$", ""), raw)
									else
										writeOnce(b:gsub("%.[^%.]+$", ""), ext, raw)
									end
								end
							end
						end
					end
				end
			end

			if saved > 0 then
				finishImport(slVal, "Slate/Onyx Emotes", saved)
			elseif #customsDirs == 0 and #jsonFiles == 0 then
				finishImport(slVal, "Slate/Onyx Emotes", 0, "not found", "No Slate or Onyx customs folder in your executor's workspace")
			else
				finishImport(slVal, "Slate/Onyx Emotes", 0, "empty", "Your Slate or Onyx customs folder has no emotes")
			end
		end)
	end)

	return akCardY + 108 + 16, akCard
end
