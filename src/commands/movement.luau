return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local _orbs = env._orbs
local createInstance = env.createInstance
local findPlayers = env.findPlayers
local getRootPart = env.getRootPart
local listPanel = env.listPanel
local mouse = env.mouse
local reg = env.reg
local runService = env.runService
local spec = env.spec
local stopOrbit = env.stopOrbit
local userInputService = env.userInputService
	reg("ftp",         "Teleport to mouse (F key)", "", {"mousetp"},   function()
		_cs.ftpOn = true
		if _cs.ftpConn then _cs.ftpConn:Disconnect() end
		_cs.ftpConn = userInputService.InputBegan:Connect(function(i, gp)
			if gp then return end
			if i.KeyCode == Enum.KeyCode.F then
				pcall(function()
					local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
					if hrp then hrp.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) end
				end)
			end
		end)
	end)
	reg("unftp",       "Disable FTP",               "",   function()
		_cs.ftpOn = false
		if _cs.ftpConn then _cs.ftpConn:Disconnect() ; _cs.ftpConn = nil end
	end)
	do
		local tpToolInstance = nil
		local tpToolConn = nil

		reg("tptool", "Equip click-to-teleport tool", "", {"tpt"}, function()
			if tpToolInstance and tpToolInstance.Parent then
				tpToolInstance:Destroy()
			end
			if tpToolConn then tpToolConn:Disconnect() ; tpToolConn = nil end

			local backpack = _nvL.lp:FindFirstChildWhichIsA("Backpack")
			local _char = _nvL.lp.Character
			if not backpack then return end

			local tool = createInstance("Tool", {
				Name = "TP Tool",
				RequiresHandle = false,
				ToolTip = "Click anywhere to teleport there",
				Parent = backpack,
			})
			tpToolInstance = tool

			tpToolConn = tool.Activated:Connect(function()
				pcall(function()
					local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
					if not hrp then return end
					local target = mouse.Hit.Position + Vector3.new(0, 3, 0)
					hrp.CFrame = CFrame.new(target)
				end)
			end)

			tool.AncestryChanged:Connect(function()
				if not tool.Parent then
					if tpToolConn then tpToolConn:Disconnect() ; tpToolConn = nil end
					if tpToolInstance == tool then tpToolInstance = nil end
				end
			end)

			_nvL.notify("TP Tool", "Equipped ,  click anywhere to teleport")
		end)

		reg("untptool", "Remove the teleport tool", "", {"utpt"}, function()
			if tpToolInstance and tpToolInstance.Parent then
				tpToolInstance:Destroy()
			end
			if tpToolConn then tpToolConn:Disconnect() ; tpToolConn = nil end
			tpToolInstance = nil
			_nvL.notify("TP Tool", "Removed")
		end)
	end
	do
		local WP_FILE = "Yunk/waypoints.json"
		local _nv_wps = {}
		local _nv_wpVis = {}
		local _nv_wpTool = nil
		local _nv_wpToolConn = nil
		local hs_wp = game:GetService("HttpService")

		local function wpSave()
			pcall(function()
				if not isfolder("Yunk") then makefolder("Yunk") end
				writefile(WP_FILE, hs_wp:JSONEncode(_nv_wps))
			end)
		end

		local function wpLoad()
			pcall(function()
				if not (isfile and isfile(WP_FILE)) then return end
				local ok, data = pcall(hs_wp.JSONDecode, hs_wp, readfile(WP_FILE))
				if ok and type(data) == "table" then _nv_wps = data end
			end)
		end

		local WP_FONT = "rbxasset://fonts/families/Montserrat.json"
		local function wpTint()
			return typeof(_G._nv_themeColor) == "Color3" and _G._nv_themeColor or C.ACCENT
		end
		local function wpDist(pos)
			local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
			if not hrp then return nil end
			return math.round((hrp.Position - pos).Magnitude)
		end

		local function wpDestroyVis(name)
			local vis = _nv_wpVis[name]
			if not vis then return end
			if vis.conn then vis.conn:Disconnect() end
			pcall(function() if vis.anchor and vis.anchor.Parent then vis.anchor:Destroy() end end)
			pcall(function() if vis.bb and vis.bb.Parent then vis.bb:Destroy() end end)
			_nv_wpVis[name] = nil
		end

		local function wpMakeVis(name, pos)
			wpDestroyVis(name)

			local anchor = createInstance("Attachment", { Name = "NV_WP_" .. name, Parent = workspace.Terrain })
			anchor.WorldPosition = pos

			local bb = createInstance("BillboardGui", {
				Name = "NV_WP_BB_" .. name,
				AlwaysOnTop = true,
				LightInfluence = 0,
				Size = UDim2.fromOffset(240, 60),
				SizeOffset = Vector2.new(0, 0.5),
				Adornee = anchor,
				Parent = _nvL.coreGui,
			})
			local holder = createInstance("Frame", {
				Parent = bb,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			})
			local scale = createInstance("UIScale", { Parent = holder })

			local pill = createInstance("Frame", {
				Parent = holder,
				Name = "Pill",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 26),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
			})
			createInstance("UICorner", { Parent = pill, CornerRadius = UDim.new(1, 0) })
			createInstance("UIGradient", { Parent = pill, Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28)) })
			createInstance("UIStroke", { Parent = pill, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.86 })
			createInstance("UIPadding", { Parent = pill, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 11) })
			createInstance("UIListLayout", {
				Parent = pill,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			})
			local pin = createInstance("ImageLabel", {
				Parent = pill,
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(14, 14),
				ImageColor3 = wpTint(),
				ScaleType = Enum.ScaleType.Fit,
			})
			_G._nv_lazyFluent(pin, "location")
			local function label(order, size, weight, color)
				return createInstance("TextLabel", {
					Parent = pill,
					LayoutOrder = order,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, size + 2),
					BackgroundTransparency = 1,
					FontFace = Font.new(WP_FONT, weight),
					TextSize = size,
					TextColor3 = color,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
			end
			label(2, 12, Enum.FontWeight.Bold, Color3.fromRGB(242, 242, 244)).Text = name
			local far = label(3, 11, Enum.FontWeight.Medium, Color3.fromRGB(154, 154, 162))

			local stem = createInstance("Frame", {
				Parent = holder,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 26),
				Size = UDim2.new(0, 2, 1, -32),
				BackgroundColor3 = wpTint(),
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
			})
			local dot = createInstance("Frame", {
				Parent = holder,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromOffset(8, 8),
				BackgroundColor3 = wpTint(),
				BorderSizePixel = 0,
			})
			createInstance("UICorner", { Parent = dot, CornerRadius = UDim.new(1, 0) })
			createInstance("UIStroke", { Parent = dot, Color = Color3.fromRGB(8, 8, 9), Thickness = 1.5, Transparency = 0.2 })

			local function refresh()
				local dist = wpDist(pos)
				far.Text = dist and (dist .. " studs") or ""
				scale.Scale = math.clamp(1 - ((dist or 0) - 40) / 500, 0.6, 1)
				local col = wpTint()
				pin.ImageColor3, stem.BackgroundColor3, dot.BackgroundColor3 = col, col, col
			end
			refresh()
			local acc = 0
			local conn = runService.Heartbeat:Connect(function(dt)
				acc += dt
				if acc < 0.25 then return end
				acc = 0
				if bb.Parent then refresh() end
			end)

			_nv_wpVis[name] = { anchor = anchor, bb = bb, conn = conn }
		end

		local function wpRebuildAllVis()
			for name in _nv_wpVis do wpDestroyVis(name) end
			for name, coord in _nv_wps do
				local pos = Vector3.new(coord[1] or coord.x or 0, coord[2] or coord.y or 0, coord[3] or coord.z or 0)
				wpMakeVis(name, pos)
			end
		end

		wpLoad()
		wpRebuildAllVis()

		reg("setwaypoint", "Save current position as a named waypoint", "<n>", {"swp", "savepos"}, function(a)
			local name = a[2]
			if not name or name == "" then _nvL.notify("Waypoint", "Usage: setwaypoint <name>") ; return end
			local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
			if not hrp then _nvL.notify("Waypoint", "No character found") ; return end
			local pos = hrp.Position
			_nv_wps[name] = { pos.X, pos.Y, pos.Z }
			wpSave()
			wpMakeVis(name, pos)
			_nvL.notify("Waypoint", "Saved " .. name .. " at " .. math.round(pos.X) .. ", " .. math.round(pos.Y) .. ", " .. math.round(pos.Z))
		end)

		reg("gotowaypoint", "Teleport to a saved waypoint", "<n>", {"gwp", "wp"}, function(a)
			local name = a[2]
			if not name then _nvL.notify("Waypoint", "Usage: gotowaypoint <name>") ; return end
			local coord = _nv_wps[name]
			if not coord then _nvL.notify("Waypoint", "No waypoint called " .. name) ; return end
			local hrp = _nvL.lp.Character and getRootPart(_nvL.lp.Character)
			if not hrp then return end
			local pos = Vector3.new(coord[1] or coord.x or 0, coord[2] or coord.y or 0, coord[3] or coord.z or 0)
			pcall(function()
				local h = _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
				if h and h.SeatPart then h.Sit = false ; task.wait(0.1) end
			end)
			hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
			_nvL.notify("Waypoint", "Went to " .. name)
		end)

		reg("deletewaypoint", "Delete a named waypoint", "<n>", {"dwp"}, function(a)
			local name = a[2]
			if not name then _nvL.notify("Waypoint", "Usage: deletewaypoint <name>") ; return end
			if not _nv_wps[name] then _nvL.notify("Waypoint", "No waypoint called " .. name) ; return end
			_nv_wps[name] = nil
			wpDestroyVis(name)
			wpSave()
			_nvL.notify("Waypoint", "Deleted " .. name)
		end)

		reg("clearwaypoints", "Delete all saved waypoints", "", {"cwp"}, function()
			local count = 0
			for name in _nv_wps do
				wpDestroyVis(name)
				_nv_wps[name] = nil
				count = count + 1
			end
			wpSave()
			_nvL.notify("Waypoint", "Cleared " .. count .. " waypoint" .. (count == 1 and "" or "s"))
		end)

		local wpPanel
		local function wpShowList()
			wpPanel = wpPanel or listPanel("Waypoints", {w = 320, maxH = 420, style = "inline"})
			local names = {}
			for name in _nv_wps do names[#names + 1] = name end
			table.sort(names)
			local rows = {}
			for _, name in names do
				local coord = _nv_wps[name]
				local pos = Vector3.new(coord[1] or coord.x or 0, coord[2] or coord.y or 0, coord[3] or coord.z or 0)
				local dist = wpDist(pos)
				rows[#rows + 1] = {
					title = name,
					sub = dist and (dist .. " studs away") or (math.round(pos.X) .. ", " .. math.round(pos.Y) .. ", " .. math.round(pos.Z)),
					buttons = {
						{label = "Go", icon = "goto", run = function() _nvL.execCmd("gotowaypoint " .. name) end},
						{label = "Walk", icon = "walk", run = function() _nvL.execCmd("walktowaypoint " .. name) end},
						{label = "Delete", icon = "delete", run = function()
							_nvL.execCmd("deletewaypoint " .. name)
							wpShowList()
						end},
					},
				}
			end
			wpPanel.show(rows, "Save one with setwaypoint")
		end
		reg("waypoints", "See your saved waypoints and go to them", "", wpShowList)

		reg("waypointtool", "Get a tool that drops a waypoint where you click", "", function()
			if _nv_wpTool and _nv_wpTool.Parent then _nv_wpTool:Destroy() end
			if _nv_wpToolConn then _nv_wpToolConn:Disconnect() ; _nv_wpToolConn = nil end

			local backpack = _nvL.lp:FindFirstChildWhichIsA("Backpack")
			if not backpack then return end

			local tool = createInstance("Tool", {
				Name = "WP Tool",
				RequiresHandle = false,
				ToolTip = "Click anywhere to place a waypoint",
				Parent = backpack,
			})
			_nv_wpTool = tool

			_nv_wpToolConn = tool.Activated:Connect(function()
				pcall(function()
					local pos = mouse.Hit.Position + Vector3.new(0, 0.6, 0)
					local idx = 1
					while _nv_wps["wp"..idx] do idx = idx + 1 end
					local name = "wp" .. idx
					_nv_wps[name] = { pos.X, pos.Y, pos.Z }
					wpSave()
					wpMakeVis(name, pos)
					_nvL.notify("Waypoint", "Placed " .. name .. ", click again to place another")
				end)
			end)

			tool.AncestryChanged:Connect(function()
				if not tool.Parent then
					if _nv_wpToolConn then _nv_wpToolConn:Disconnect() ; _nv_wpToolConn = nil end
					if _nv_wpTool == tool then _nv_wpTool = nil end
				end
			end)

			_nvL.notify("Waypoint tool", "Click anywhere to drop a waypoint")
		end)
	end
	reg("orbit",       "Orbit around player",       "<p>", {"orb"}, function(a)
		local targets = findPlayers(a[2]) ; if #targets == 0 then return end
		local p = targets[1]
		stopOrbit()
		local root = getRootPart(_nvL.lp.Character)
		local hum2 = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
		if not (p.Character and getRootPart(p.Character) and root and hum2) then return end
		_nvL.orbitTarget = p
		local rot = 0
		local spd = tonumber(a[3]) or 0.2
		local dist = tonumber(a[4]) or 6
		_orbs[1] = runService.Heartbeat:Connect(function()
			pcall(function()
				rot = rot + spd
				root.CFrame = CFrame.new(getRootPart(p.Character).Position) * CFrame.Angles(0, math.rad(rot), 0) * CFrame.new(dist, 0, 0)
			end)
		end)
		_orbs[2] = runService.RenderStepped:Connect(function()
			pcall(function() root.CFrame = CFrame.new(root.Position, getRootPart(p.Character).Position) end)
		end)
		local function orbitEnded()
			stopOrbit()
			local prof = _G._nv_profileRuntime
			if prof and prof.drop then prof:drop("orbit") end
		end
		_orbs[3] = hum2.Died:Connect(orbitEnded)
		_orbs[4] = hum2.Seated:Connect(function(v) if v then orbitEnded() end end)
	end)
	reg("unorbit",     "Stop orbiting",             "", {"uorb"},   function() stopOrbit() end)
	reg("walkto",      "Walk toward player",        "<p>", {"wt"}, function(a)
		local targets = findPlayers(a[2]) ; if #targets == 0 then return end
		local p = targets[1]
		_nvL.walktoActive = true
		task.spawn(function()
			local char = _nvL.lp.Character
			local hum2 = char and char:FindFirstChildOfClass("Humanoid")
			if hum2 and hum2.SeatPart then hum2.Sit = false ; task.wait(0.1) end
			repeat
				task.wait() ; char = _nvL.lp.Character ; hum2 = char and char:FindFirstChildOfClass("Humanoid")
				if p.Character and getRootPart(p.Character) and hum2 then
					hum2:MoveTo(getRootPart(p.Character).Position)
				end
			until not _nvL.walktoActive or not p.Character
			_nvL.walktoActive = false
		end)
	end)
	reg("unwalkto",    "Stop walking to player",    "", {"uwt"},   function() _nvL.walktoActive = false end)
	reg("pathfind",    "Pathfind to xyz or CFrame", "<x,y,z | CFrame.new(...)>", {"pf", "pathto"}, function(a)
		local rawArg = table.concat(a, " ", 2)
		if rawArg == "" then
			_nvL.notify("Pathfind", "Usage: pathfind <x,y,z> or pathfind CFrame.new(...)")
			return
		end
		local nums = {}
		for n in rawArg:gmatch("[-+]?%d*%.?%d+[eE]?[-+]?%d*") do
			nums[#nums + 1] = tonumber(n)
			if #nums >= 3 then break end
		end
		if #nums < 3 then
			_nvL.notify("Pathfind", "Could not parse coordinates")
			return
		end

		local char = _nvL.lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = getRootPart(char)
		if not hum or not root then _nvL.notify("Pathfind", "No character found") ; return end

		local st = _G._nvPathState or { token = 0, active = false }
		_G._nvPathState = st
		st.token = (st.token or 0) + 1
		st.active = true
		local myToken = st.token
		local dest = Vector3.new(nums[1], nums[2], nums[3])

		pcall(function()
			if hum.SeatPart then hum.Sit = false ; task.wait(0.1) end
		end)

		_nvL.notify("Pathfind", ("Routing to %.1f, %.1f, %.1f"):format(dest.X, dest.Y, dest.Z))
		task.spawn(function()
			local pfs = game:GetService("PathfindingService")
			local path = pfs:CreatePath({
				AgentRadius = 2,
				AgentHeight = 5,
				AgentCanJump = true,
				AgentCanClimb = true,
			})
			local okCompute = pcall(function()
				path:ComputeAsync(root.Position, dest)
			end)
			if myToken ~= st.token then return end

			if not okCompute or path.Status ~= Enum.PathStatus.Success then
				hum:MoveTo(dest)
				hum.MoveToFinished:Wait(6)
				if myToken == st.token then
					st.active = false
					_nvL.notify("Pathfind", "Path unavailable, moved directly")
				end
				return
			end

			local waypoints = path:GetWaypoints()
			for _, wp in waypoints do
				if myToken ~= st.token then return end
				if wp.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
				hum:MoveTo(wp.Position)
				local reached = hum.MoveToFinished:Wait(5)
				if not reached then
					hum:MoveTo(dest)
					hum.MoveToFinished:Wait(3)
					break
				end
			end
			if myToken == st.token then
				st.active = false
				_nvL.notify("Pathfind", "Arrived")
			end
		end)
	end)
	reg("unpathfind",  "Stop current pathfinding route", "", {"upf", "stoppf"}, function()
		local st = _G._nvPathState
		if st then
			st.token = (st.token or 0) + 1
			st.active = false
		end
		local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
		local root = getRootPart(_nvL.lp.Character)
		if hum and root then hum:MoveTo(root.Position) end
		_nvL.notify("Pathfind", "Stopped")
	end)
	reg("spectate",    "Spectate player camera",    "<p>", {"spec", "view"}, function(a)
		if not a[2] then _nvL.notify("Spectate", "Usage: " .. _nvL.commandPrefix .. "spectate <player>") ; return end
		local t = findPlayers(a[2])
		if #t == 0 or t[1] == _nvL.lp then _nvL.notify("Spectate", "Player not found") ; return end
		local p = t[1]
		spec.stop()
		spec.target = p ; spec.lock()
		spec.charConn = p.CharacterAdded:Connect(function() task.wait() ; spec.lock() end)
		spec.camConn = workspace.CurrentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
			if spec.target then spec.lock() end
		end)
		_nvL.notify("Spectate", "Spectating " .. p.DisplayName)
	end)
	reg("unspectate",  "Stop spectating",           "", {"uspec", "unview"},   function()
		spec.stop()
		_nvL.notify("Spectate", "Stopped spectating")
	end)
	do
	local Floating = false
	local floatName = "NV_Float_" .. tostring(math.random(100000, 999999))
	local FloatingFunc, floatDied, qUp, eUp, qDown, eDown
	reg("float",       "Spawn a platform beneath you (Q=down, E=up)", "", {}, function()
		Floating = true
		local pchar = _nvL.lp.Character
		if pchar and not pchar:FindFirstChild(floatName) then
			task.spawn(function()
				local Float = createInstance('Part', {
					Name = floatName,
					Parent = pchar,
					Transparency = 1,
					Size = Vector3.new(2, 0.2, 1.5),
					Anchored = true,
					CanCollide = true,
					CanQuery = false,
				})
				local hum = pchar:FindFirstChildOfClass('Humanoid')
				local hipOff = 3.1
				if hum and hum.RigType == Enum.HumanoidRigType.R15 then
					hipOff = (tonumber(hum.HipHeight) or 2) + 1.15
				end
				local root = getRootPart(pchar)
				local padY = root.Position.Y - hipOff
				local qHeld, eHeld = false, false
				Float.CFrame = CFrame.new(root.Position.X, padY, root.Position.Z)
				_nvL.notify('Float', 'Float Enabled (Q = down & E = up)')
				qUp = userInputService.InputEnded:Connect(function(input, processed)
					if input.KeyCode == Enum.KeyCode.Q then qHeld = false end
				end)
				eUp = userInputService.InputEnded:Connect(function(input, processed)
					if input.KeyCode == Enum.KeyCode.E then eHeld = false end
				end)
				qDown = userInputService.InputBegan:Connect(function(input, processed)
					if processed or userInputService:GetFocusedTextBox() then return end
					if input.KeyCode == Enum.KeyCode.Q then qHeld = true end
				end)
				eDown = userInputService.InputBegan:Connect(function(input, processed)
					if processed or userInputService:GetFocusedTextBox() then return end
					if input.KeyCode == Enum.KeyCode.E then eHeld = true end
				end)
				floatDied = pchar:FindFirstChildOfClass('Humanoid').Died:Connect(function()
					FloatingFunc:Disconnect()
					Float:Destroy()
					qUp:Disconnect() ; eUp:Disconnect() ; qDown:Disconnect() ; eDown:Disconnect()
					floatDied:Disconnect()
					Floating = false
					local prof = _G._nv_profileRuntime
					if prof and prof.drop then prof:drop("float") end
				end)
				local r = root
				FloatingFunc = runService.Heartbeat:Connect(function(dt)
					if not (r and r.Parent) then
						r = getRootPart(pchar)
					end
					if Float.Parent and r then
						if not userInputService:GetFocusedTextBox() then
							if eHeld then padY = padY + 24 * (dt or 0.016) end
							if qHeld then padY = padY - 8 * (dt or 0.016) end
						end
						Float.CFrame = CFrame.new(r.Position.X, padY, r.Position.Z)
					else
						FloatingFunc:Disconnect()
						Float:Destroy()
						qUp:Disconnect() ; eUp:Disconnect() ; qDown:Disconnect() ; eDown:Disconnect()
						floatDied:Disconnect()
						Floating = false
						local prof = _G._nv_profileRuntime
						if prof and prof.drop then prof:drop("float") end
					end
				end)
			end)
		end
	end)
	reg("unfloat",     "Remove the float platform",           "", {"uplat", "nofloat"},       function()
		Floating = false
		local pchar = _nvL.lp.Character
		_nvL.notify('Float', 'Float Disabled')
		if pchar and pchar:FindFirstChild(floatName) then
			pchar:FindFirstChild(floatName):Destroy()
		end
		if floatDied then
			pcall(function() FloatingFunc:Disconnect() end)
			pcall(function() qUp:Disconnect() end)
			pcall(function() eUp:Disconnect() end)
			pcall(function() qDown:Disconnect() end)
			pcall(function() eDown:Disconnect() end)
			pcall(function() floatDied:Disconnect() end)
		end
	end)
	reg("togglefloat", "Toggle float on/off",                 "", {"tfl"},       function()
		if Floating then
			if _G._nv_execCmd then _G._nv_execCmd("unfloat", false) end
		else
			if _G._nv_execCmd then _G._nv_execCmd("float", false) end
		end
	end)
	end
	local _njcConn = nil
	reg("nojumpcooldown","Remove jump cooldown in games",     "", {"njc"},       function()
		if _njcConn then _nvL.notify("NoJumpCD", "Already active") ; return end
		local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
		if not hum then _nvL.notify("NoJumpCD", "No humanoid") ; return end
		_njcConn = hum:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
			if hum.FloorMaterial == Enum.Material.Air then return end
			task.wait() ; if hum then hum.Jump = false end
		end)
		_nvL.notify("NoJumpCD", "Enabled")
	end)
	reg("unnojumpcooldown","Disable nojumpcooldown",          "",       function()
		if _njcConn then _njcConn:Disconnect() ; _njcConn = nil end
		_nvL.notify("NoJumpCD", "Disabled")
	end)
	do
	local _airwalkConn = nil
	local _airwalkCharConn = nil
	local _airwalkJumpConn = nil
	local _airwalkPart = nil
	local _airwalkFloorY = nil
	local _airwalkHoldUp = false
	local function stopAirwalk()
		if _airwalkConn then _airwalkConn:Disconnect() ; _airwalkConn = nil end
		if _airwalkCharConn then _airwalkCharConn:Disconnect() ; _airwalkCharConn = nil end
		if _airwalkJumpConn then _airwalkJumpConn:Disconnect() ; _airwalkJumpConn = nil end
		_airwalkHoldUp = false
		_airwalkFloorY = nil
		if _airwalkPart then
			pcall(function() _airwalkPart:Destroy() end)
			_airwalkPart = nil
		end
		local char = _nvL.lp.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
		if hum then
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true) end)
		end
		if root then
			local bv = root:FindFirstChild("_airwalkBV")
			if bv then pcall(function() bv:Destroy() end) end
		end
	end
	local function airwalkFootOffset(hum, root, part)
		local hip = 0
		if hum then
			local ok, h = pcall(function() return hum.HipHeight end)
			if ok and type(h) == "number" then hip = h end
		end
		local rootH = 2
		pcall(function() rootH = root.Size.Y end)
		local partH = 1
		pcall(function() partH = part.Size.Y end)
		return hip + (rootH * 0.5) + (partH * 0.5)
	end
	local function ensureAirwalkPart()
		if _airwalkPart and _airwalkPart.Parent then return _airwalkPart end
		if _airwalkPart then
			pcall(function() _airwalkPart:Destroy() end)
			_airwalkPart = nil
		end
		local p = createInstance("Part", {
			Name = "_nvAirwalk",
			Size = Vector3.new(12, 1, 12),
			Transparency = 1,
			Anchored = true,
			CanCollide = true,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Massless = true,
			Parent = workspace,
		})
		_airwalkPart = p
		return p
	end
	reg("airwalk",     "Walk on air (Space to go up)",        "", {"aw"},       function()
		if _airwalkConn then _nvL.notify("Airwalk", "Already active") ; return end
		local uis = game:GetService("UserInputService")
		_airwalkHoldUp = false
		_airwalkJumpConn = uis.JumpRequest:Connect(function()
			_airwalkHoldUp = true
		end)
		_airwalkConn = runService.Heartbeat:Connect(function(dt)
			local char = _nvL.lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
			if not root then return end
			local part = ensureAirwalkPart()
			local off = airwalkFootOffset(hum, root, part)
			local pos = root.Position
			local floorY = _airwalkFloorY
			if type(floorY) ~= "number" then
				floorY = pos.Y - off
				_airwalkFloorY = floorY
			end
			if pos.Y < (floorY - 8) then
				floorY = pos.Y - off
				_airwalkFloorY = floorY
			end
			local goingUp = _airwalkHoldUp
			_airwalkHoldUp = false
			pcall(function()
				if not uis:GetFocusedTextBox() and uis:IsKeyDown(Enum.KeyCode.Space) then goingUp = true end
			end)
			if goingUp then
				local step = 24 * (tonumber(dt) or 0)
				floorY = floorY + step
				_airwalkFloorY = floorY
			end
			part.CFrame = CFrame.new(pos.X, floorY, pos.Z)
		end)
		_airwalkCharConn = _nvL.lp.CharacterAdded:Connect(function()
			_airwalkFloorY = nil
		end)
		_nvL.notify("Airwalk", "Enabled ,  Space to go up")
	end)
	reg("unairwalk",   "Disable airwalk",                     "", {"uaw"},       function()
		stopAirwalk()
		_nvL.notify("Airwalk", "Disabled")
	end)
	end
end
