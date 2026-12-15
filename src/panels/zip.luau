return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local userInputService = env.userInputService
	local zipKey = "None"
	local zipStuds = 12
	local zipListening = false
	local zipKbBtn

	local function doZip()
		local char = _nvL.lp.Character
		if not char then return end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local look = hrp.CFrame.LookVector
		local dir = Vector3.new(look.X, 0, look.Z)
		if dir.Magnitude < 0.05 then return end
		dir = dir.Unit
		hrp.CFrame = hrp.CFrame + dir * zipStuds
	end

	local function refreshKb()
		if not zipKbBtn or zipListening then return end
		if zipKey == "None" or zipKey == "" then
			zipKbBtn.Text = "Set key"
			zipKbBtn.TextColor3 = Color3.fromRGB(150, 150, 156)
		else
			zipKbBtn.Text = zipKey
			zipKbBtn.TextColor3 = C.TEXT
		end
	end

	pcall(function()
		userInputService.InputBegan:Connect(function(inp, gp)
			if gp or zipListening then return end
			if zipKey == "None" or zipKey == "" then return end
			if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if inp.KeyCode.Name == zipKey then
				doZip()
			end
		end)
	end)

	local function _setup()
		_G._zipPanel = makeFloatingPanel(260, 156, 0.5, 0.45)
		_G._zipPanel.Name = "ZipPanel"
		_G._zipPanel.BackgroundTransparency = 0

		local bar = makePanelTitleBar(_G._zipPanel, "Zip", function()
			_G._zipPanel.Visible = false
		end)
		_cs.makePanelDraggable(_G._zipPanel, bar)

		local K = _G._nv_popKit
		local body = K.body(_G._zipPanel)
		local card = K.group(body, 18, 8, 224, 96)

		local row = createInstance("Frame", { Parent = card, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(224, 44), ZIndex = 19 })
		K.rowText(row, "Keybind", "Zips you forward", 224 - 104)
		K.line(card, 14, 44, 210)

		zipKbBtn = K.keyChip(row, 76)
		refreshKb()

		zipKbBtn.MouseButton1Click:Connect(function()
			if zipListening then return end
			zipListening = true
			zipKbBtn.Text = "..."
			zipKbBtn.TextColor3 = C.TEXT
			local conn
			conn = userInputService.InputBegan:Connect(function(inp, gp)
				if gp then return end
				local kc = inp.KeyCode
				if kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
					zipKey = "None"
					zipListening = false
					conn:Disconnect()
					refreshKb()
					_nvL.notify("Zip", "Unbound")
					return
				end
				if kc == Enum.KeyCode.Escape then
					zipListening = false
					conn:Disconnect()
					refreshKb()
					return
				end
				if kc == Enum.KeyCode.Unknown then return end
				zipKey = kc.Name
				zipListening = false
				conn:Disconnect()
				refreshKb()
				_nvL.notify("Zip", "Bound to " .. zipKey)
			end)
		end)

		K.slider(card, 0, 44, 224, "Distance", 1, 80, zipStuds, function(v)
			zipStuds = v
		end, function(v) return v .. " studs" end)
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._zipPanel) end)
end
