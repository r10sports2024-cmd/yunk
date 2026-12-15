return function(env)
local tween = env.tween
	local W = {file = "Yunk/windows.json", panels = setmetatable({}, {__mode = "k"}), pending = {}}
	_G._nv_windows = W
	local hs = game:GetService("HttpService")
	local function viewport()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize
		if not vp or vp.X < 1 or vp.Y < 1 then return 1280, 720 end
		return vp.X, vp.Y
	end
	local function safeTop(pnl)
		local host = pnl.Parent
		if not (host and host:IsA("ScreenGui") and host.IgnoreGuiInset) then return 8 end
		local ok, inset = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
		if ok and typeof(inset) == "Vector2" then return math.max(8, inset.Y) end
		return 8
	end
	function W.titleOf(pnl)
		local bar = pnl:FindFirstChild("TitleBar")
		local t = bar and bar:FindFirstChild("Title")
		return t and t:IsA("TextLabel") and t.Text ~= "" and t.Text or nil
	end
	function W.spotOf(pnl)
		local vx, vy = viewport()
		local p, ap = pnl.Position, pnl.AnchorPoint
		return (p.X.Scale * vx + p.X.Offset) / vx, (p.Y.Scale * vy + p.Y.Offset) / vy, ap.X, ap.Y
	end
	function W.place(pnl, e, glide)
		if not (pnl and pnl.Parent and tonumber(e.x) and tonumber(e.y)) then return end
		local vx, vy = viewport()
		local ax, ay = tonumber(e.ax) or pnl.AnchorPoint.X, tonumber(e.ay) or pnl.AnchorPoint.Y
		local sw, sh = pnl.AbsoluteSize.X, pnl.AbsoluteSize.Y
		if tonumber(e.w) and tonumber(e.h) and not _G._nv_panelZooms(pnl) then
			local dw = tonumber(pnl:GetAttribute("_nvDesignW")) or pnl.Size.X.Offset
			local dh = tonumber(pnl:GetAttribute("_nvDesignH")) or pnl.Size.Y.Offset
			local k = sw / math.max(1, pnl.Size.X.Offset)
			local _, _, capW, capH = _G._nv_panelLimits(pnl, true)
			pnl.Size = UDim2.fromOffset(math.clamp(e.w, dw, capW), math.clamp(e.h, dh, capH))
			sw, sh = pnl.Size.X.Offset * k, pnl.Size.Y.Offset * k
		end
		local us = pnl:FindFirstChildOfClass("UIScale")
		local pad = (tonumber(pnl:GetAttribute("_nvDragPadBottom")) or 0) * ((us and us.Scale) or 1)
		local minX, maxX = 8 + ax * sw, vx - 8 - (1 - ax) * sw
		local minY, maxY = safeTop(pnl) + ay * sh, vy - 8 - pad - (1 - ay) * sh
		local x = minX > maxX and minX or math.clamp(e.x * vx, minX, maxX)
		local y = minY > maxY and minY or math.clamp(e.y * vy, minY, maxY)
		local goal = UDim2.fromOffset(x, y)
		pnl.AnchorPoint = Vector2.new(ax, ay)
		if glide then
			tween(pnl, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = goal})
		else
			pnl.Position = goal
		end
	end
	function W.load()
		if W.loaded then return end
		W.loaded = true
		pcall(function()
			if type(isfile) ~= "function" or not isfile(W.file) then return end
			local data = hs:JSONDecode(readfile(W.file))
			for _, e in type(data) == "table" and type(data.windows) == "table" and data.windows or {} do
				if type(e) == "table" and type(e.cmd) == "string" and e.cmd ~= "" then
					W.pending[#W.pending + 1] = {
						cmd = e.cmd, title = tostring(e.title or e.cmd),
						x = tonumber(e.x), y = tonumber(e.y), ax = tonumber(e.ax), ay = tonumber(e.ay),
						w = tonumber(e.w), h = tonumber(e.h),
					}
				end
			end
		end)
	end
	function W.panelFor(cmd)
		for pnl in W.panels do
			if pnl.Parent and pnl:GetAttribute("NvOpenCmd") == cmd then return pnl end
		end
		return nil
	end
	function W.isOpen(cmd)
		local pnl = W.panelFor(cmd)
		return pnl ~= nil and pnl.Visible
	end
	function W.save()
		W.dirty = false
		if type(writefile) ~= "function" then return end
		W.load()
		local list, seen = {}, {}
		if _G._nv_saveWindows then
			for pnl in W.panels do
				local cmd = pnl.Parent and pnl.Visible and pnl:GetAttribute("NvOpenCmd")
				if cmd and not seen[cmd] then
					seen[cmd] = true
					local x, y, ax, ay = W.spotOf(pnl)
					list[#list + 1] = {cmd = cmd, title = W.titleOf(pnl) or cmd, x = x, y = y, ax = ax, ay = ay,
						w = pnl.Size.X.Offset, h = pnl.Size.Y.Offset}
				end
			end
		end
		for _, e in W.pending do
			if not seen[e.cmd] then seen[e.cmd] = true; list[#list + 1] = e end
		end
		pcall(function()
			local json = hs:JSONEncode({windows = list})
			if json == W.written then return end
			if isfolder and not isfolder("Yunk") and makefolder then makefolder("Yunk") end
			writefile(W.file, json)
			W.written = json
		end)
	end
	function W.changed()
		if W.dirty or not _G._nv_saveWindows then return end
		W.dirty = true
		task.delay(1, W.save)
	end
	function W.track(pnl)
		W.panels[pnl] = true
		pnl:GetPropertyChangedSignal("Visible"):Connect(function()
			if pnl.Visible and _G._nvRunningCmd and not pnl:GetAttribute("NvOpenCmd") then
				pnl:SetAttribute("NvOpenCmd", _G._nvRunningCmd)
			end
			if pnl.Visible and (W.quiet or 0) > 0 and not W.placing then
				W.tuck(pnl)
			end
			if pnl:GetAttribute("NvOpenCmd") then W.changed() end
		end)
	end
	function W.tuck(pnl)
		local dock = _G._nv_tabDock
		if not (dock and dock.parkQuiet and dock.parkQuiet(pnl)) then pnl.Visible = false end
	end
	function W.runQuiet(fn)
		W.quiet = (W.quiet or 0) + 1
		local before = W.visibleSet()
		local ok, ran = pcall(fn)
		for pnl in W.panels do
			if pnl.Parent then
				if before[pnl] then
					if not pnl.Visible then pnl.Visible = true end
				elseif pnl.Visible and not W.placing then
					W.tuck(pnl)
				end
			end
		end
		task.delay(0.6, function() W.quiet -= 1 end)
		if not ok then error(ran, 0) end
		return ran
	end
	function W.visibleSet()
		local set = {}
		for pnl in W.panels do if pnl.Visible then set[pnl] = true end end
		return set
	end
	function W.mark(before, cmd)
		for pnl in W.panels do
			if pnl.Parent and pnl.Visible and not before[pnl] and not pnl:GetAttribute("NvOpenCmd") then
				pnl:SetAttribute("NvOpenCmd", cmd)
				W.changed()
			end
		end
	end
	function W.forget(cmd)
		for i = #W.pending, 1, -1 do
			if W.pending[i].cmd == cmd then table.remove(W.pending, i) end
		end
		W.save()
	end
	function W.open(cmd)
		local entry
		for _, e in W.pending do if e.cmd == cmd then entry = e break end end
		W.forget(cmd)
		if W.isOpen(cmd) or not _G._nv_execCmd then return end
		local quiet = {}
		_G._nvQuietNotify = quiet
		W.placing = true
		pcall(_G._nv_execCmd, cmd, false)
		task.delay(0.1, function() W.placing = false end)
		task.delay(0.5, function() if _G._nvQuietNotify == quiet then _G._nvQuietNotify = nil end end)
		if not (entry and entry.x) then return end
		W.place(W.panelFor(cmd), entry, false)
		task.delay(0.3, function()
			local pnl = W.panelFor(cmd)
			if pnl and pnl.Visible then W.place(pnl, entry, true) end
		end)
	end
	task.spawn(function()
		while true do
			task.wait(45)
			if _G._nv_saveWindows and not W.dirty then W.save() end
		end
	end)
	function W.restoreAll(onDone)
		if W.restoring then return end
		W.restoring = true
		local list = table.clone(W.pending)
		task.spawn(function()
			for i, e in list do
				if i > 1 then task.wait(0.35) end
				W.open(e.cmd)
			end
			W.restoring = false
			if onDone then onDone() end
		end)
	end
end
