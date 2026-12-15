return function(env)
local _nvL = env._nvL
	local wrap = _nvL.wrap
	local gui = _G._nv_stageGui
	if not (wrap and gui) then return end
	local starter = game:GetService("StarterGui")
	local guiService = game:GetService("GuiService")
	local coreGui = _nvL.coreGui or game:GetService("CoreGui")
	local KINDS = {"PlayerList", "Chat", "Backpack", "EmotesMenu", "Health", "SelfView", "Captures"}
	local MARKERS = {UnibarLeftFrame = true, MenuIconHolder = true, UnibarMenu = true}
	local C = {applied = false, offAt = nil, checkAt = 0, scanAt = -9, gap = 3, found = nil}

	local function scan()
		local guis, frames, seen = {}, {}, {}
		pcall(function()
			for _, g in coreGui:GetChildren() do
				if g:IsA("LayerCollector") and string.sub(g.Name, 1, 6) == "TopBar" and not seen[g] then
					seen[g] = true
					guis[#guis + 1] = g
				end
			end
		end)
		pcall(function()
			for _, d in coreGui:GetDescendants() do
				if MARKERS[d.Name] and d:IsA("GuiObject") then
					local g = d:FindFirstAncestorWhichIsA("LayerCollector")
					if g and string.sub(g.Name, 1, 6) == "TopBar" then
						if not seen[g] then
							seen[g] = true
							guis[#guis + 1] = g
						end
					elseif g then
						local top = d
						while top.Parent and top.Parent ~= g do top = top.Parent end
						if top:IsA("GuiObject") and not seen[top] then
							seen[top] = true
							frames[#frames + 1] = top
						end
					end
				end
			end
		end)
		return {guis = guis, frames = frames}
	end
	local function targets(now)
		local f = C.found
		local stale = not f
		if f then
			for _, g in f.guis do if not g.Parent then stale = true end end
			for _, g in f.frames do if not g.Parent then stale = true end end
			if #f.guis + #f.frames == 0 and now - C.scanAt > C.gap then stale = true end
		end
		if stale then
			C.found, C.scanAt = scan(), now
			C.gap = #C.found.guis + #C.found.frames == 0 and math.min(C.gap * 2, 30) or 3
		end
		return C.found
	end
	local function restore(saved)
		if type(saved) ~= "table" then return end
		for _, f in saved.kids or {} do
			pcall(function() if f.Parent then f.Visible = true end end)
		end
		for _, g in saved.tops or {} do
			pcall(function() if g.Parent then g.Enabled = true end end)
		end
		for name in saved.core or {} do
			pcall(function() starter:SetCoreGuiEnabled(Enum.CoreGuiType[name], true) end)
		end
		if saved.touch then pcall(function() guiService.TouchControlsEnabled = true end) end
	end
	local function hideTopbars(saved, now)
		local t = targets(now)
		for _, g in t.guis do
			local okE, on = pcall(function() return g.Enabled end)
			if okE and on then
				if not table.find(saved.tops, g) then saved.tops[#saved.tops + 1] = g end
				pcall(function() g.Enabled = false end)
			end
			pcall(function()
				for _, f in g:GetChildren() do
					if f:IsA("GuiObject") and f.Visible then
						if not table.find(saved.kids, f) then saved.kids[#saved.kids + 1] = f end
						f.Visible = false
					end
				end
			end)
		end
		for _, f in t.frames do
			pcall(function()
				if f.Visible then
					if not table.find(saved.kids, f) then saved.kids[#saved.kids + 1] = f end
					f.Visible = false
				end
			end)
		end
	end
	local function hide(now)
		local saved = {core = {}, tops = {}, kids = {}}
		hideTopbars(saved, now)
		for _, name in KINDS do
			local ok, kind = pcall(function() return Enum.CoreGuiType[name] end)
			if ok and kind then
				local okG, on = pcall(function() return starter:GetCoreGuiEnabled(kind) end)
				if okG and on then
					saved.core[name] = true
					pcall(function() starter:SetCoreGuiEnabled(kind, false) end)
				end
			end
		end
		local okT, touch = pcall(function() return guiService.TouchControlsEnabled end)
		if okT and touch then
			saved.touch = true
			pcall(function() guiService.TouchControlsEnabled = false end)
		end
		_G._nv_robloxUiSaved = saved
		C.applied = true
	end
	local function show()
		local saved = _G._nv_robloxUiSaved
		_G._nv_robloxUiSaved = nil
		C.applied, C.offAt = false, nil
		restore(saved)
	end
	local function wanted()
		return _G._nv_hideRobloxUi ~= false and _G._nv_rbxPeek ~= true and wrap.Parent ~= nil and wrap.Visible and wrap:GetAttribute("Expanded") == true
	end

	if _G._nv_robloxUiSaved then show() end
	local conn
	local function tick()
		if not gui.Parent then
			conn:Disconnect()
			if C.applied then show() end
			return
		end
		local now = os.clock()
		local ok, want = pcall(wanted)
		want = ok and want == true
		if want then
			C.offAt = nil
			if not C.applied then
				hide(now)
			elseif now - C.checkAt > 0.5 then
				C.checkAt = now
				local saved = _G._nv_robloxUiSaved
				if saved then
					hideTopbars(saved, now)
					if saved.touch then
						pcall(function() if guiService.TouchControlsEnabled then guiService.TouchControlsEnabled = false end end)
					end
				end
			end
		elseif C.applied then
			C.offAt = C.offAt or now
			if now - C.offAt >= 0.12 then show() end
		end
	end
	conn = game:GetService("RunService").Heartbeat:Connect(function() pcall(tick) end)
	gui.Destroying:Connect(function()
		pcall(function()
			if conn then conn:Disconnect() end
			if C.applied then show() end
		end)
	end)
end
