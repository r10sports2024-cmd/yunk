return function(env)
local C = env.C
local _cs = env._cs
local _nvL = env._nvL
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local tween = env.tween
	_G._animBundlePanel = nil

	local animBundles = {
		{
			name = "Confident",
			run = 1070001516, walk = 1070017263, fall = 1069973677,
			jump = 1069984524, idle = 1069987858, swim = 1070009914, climb = 1069946257
		},
		{
			name = "Popstar",
			run = 1212980348, walk = 1212980338, fall = 1212900995,
			jump = 1212954642, idle = 1212954651, swim = 1212852603, climb = 1213044953
		},
		{
			name = "Patrol",
			run = 1150967949, walk = 1151231493, fall = 1148863382,
			jump = 1150944216, idle = 1150842221, swim = 1151204998, climb = 1148811837
		},
		{
			name = "Sneaky",
			run = 1132494274, walk = 1132510133, fall = 1132469004,
			jump = 1132489853, idle = 1132477671, swim = 1132500520, climb = 1132461372
		},
		{
			name = "Princess",
			run = 941015281, walk = 941028902, fall = 941000007,
			jump = 941008832, idle = 941013098, swim = 941018893, climb = 940996062
		},
		{
			name = "Cowboy",
			run = 1014401683, walk = 1014421541, fall = 1014384571,
			jump = 1014394726, idle = 1014398616, swim = 1014406523, climb = 1014380606
		},
		{
			name = "Stylized Female",
			run = 4708192705, walk = 4708193840, fall = 4708186162,
			jump = 4708188025, idle = 4708192150, swim = 4708189360, climb = 4708184253
		},
		{
			name = "Oldschool ",
			run = 10921240218, walk = 10921244891, fall = 10921241244,
			jump = 10921242013, idle = 10921230744, swim = 10921243048, climb = 10921229866
		},
		{
			name = "Wicked Popular ",
			run = 72301599441680, walk = 92072849924640, fall = 121152442762481,
			jump = 104325245285198, idle = 118832222982049, swim = 99384245425157, climb = 131326830509784
		},
		{
			name = "Rthro ",
			run = 10921261968, walk = 10921269718, fall = 10921262864,
			jump = 10921263860, idle = 10921259953, swim = 10921264784, climb = 10921257536
		},
		{
			name = "Stylish ",
			run = 10921276116, walk = 10921283326, fall = 10921278648,
			jump = 10921279832, idle = 10921272275, swim = 10921281000, climb = 10921271391
		},
		{
			name = "Robot ",
			run = 10921250460, walk = 10921255446, fall = 10921251156,
			jump = 10921252123, idle = 10921248039, swim = 10921253142, climb = 10921247141
		},
		{
			name = "Toy ",
			run = 10921306285, walk = 10921312010, fall = 10921307241,
			jump = 10921308158, idle = 10921301576, swim = 10921309319, climb = 10921300839
		},
		{
			name = "Bold  by e.l.f.",
			run = 16738337225, walk = 16738340646, fall = 16738333171,
			jump = 16738336650, idle = 16738333868, swim = 16738339158, climb = 16738332169
		},
		{
			name = "adidas Sports ",
			run = 18537384940, walk = 18537392113, fall = 18537367238,
			jump = 18537380791, idle = 18537376492, swim = 18537389531, climb = 18537363391
		},
		{
			name = "Zombie ",
			run = 616163682, walk = 10921355261, fall = 10921350320,
			jump = 10921351278, idle = 10921344533, swim = 10921352344, climb = 10921343576
		},
		{
			name = "Mage ",
			run = 10921148209, walk = 10921152678, fall = 10921148939,
			jump = 10921149743, idle = 10921144709, swim = 10921150788, climb = 10921143404
		},
		{
			name = "Catwalk Glam  by e.l.f.",
			run = 81024476153754, walk = 109168724482748, fall = 92294537340807,
			jump = 116936326516985, idle = 133806214992291, swim = 134591743181628, climb = 119377220967554
		},
		{
			name = "Cartoony ",
			run = 10921076136, walk = 10921082452, fall = 10921077030,
			jump = 10921078135, idle = 10921071918, swim = 10921079380, climb = 10921070953
		},
		{
			name = "Bubbly ",
			run = 10921057244, walk = 10980888364, fall = 10921061530,
			jump = 10921062673, idle = 10921054344, swim = 10921063569, climb = 10921053544
		},
		{
			name = "Elder ",
			run = 10921104374, walk = 10921111375, fall = 10921105765,
			jump = 10921107367, idle = 10921101664, swim = 10921108971, climb = 10921100400
		},
		{
			name = "No Boundaries  by Walmart",
			run = 18747070484, walk = 18747074203, fall = 18747062535,
			jump = 18747069148, idle = 18747067405, swim = 18747073181, climb = 18747060903
		},
		{
			name = "Vampire ",
			run = 10921320299, walk = 10921326949, fall = 10921321317,
			jump = 10921322186, idle = 10921315373, swim = 10921324408, climb = 10921314188
		},
		{
			name = "Ninja ",
			run = 10921157929, walk = 10921162768, fall = 10921159222,
			jump = 10921160088, idle = 10921155160, swim = 10921161002, climb = 10921154678
		},
		{
			name = "Superhero ",
			run = 10921291831, walk = 10921298616, fall = 10921293373,
			jump = 10921294559, idle = 10921288909, swim = 10921295495, climb = 10921286911
		},
		{
			name = "Levitation ",
			run = 10921135644, walk = 10921140719, fall = 10921136539,
			jump = 10921137402, idle = 10921132962, swim = 10921138209, climb = 10921132092
		},
		{
			name = "NFL ",
			run = 117333533048078, walk = 110358958299415, fall = 129773241321032,
			jump = 119846112151352, idle = 92080889861410, swim = 132697394189921, climb = 134630013742019
		},
		{
			name = "Werewolf ",
			run = 10921336997, walk = 10921342074, fall = 10921337907,
			jump = 1083218792, idle = 10921330408, swim = 10921340419, climb = 10921329322
		},
		{
			name = "Knight ",
			run = 10921121197, walk = 10921127095, fall = 10921122579,
			jump = 10921123517, idle = 10921117521, swim = 10921125160, climb = 10921116196
		},
		{
			name = "Astronaut ",
			run = 10921039308, walk = 10921046031, fall = 10921040576,
			jump = 10921042494, idle = 10921034824, swim = 10921044000, climb = 10921032124
		},
		{
			name = "Pirate ",
			run = 750783738, walk = 750785693, fall = 750780242,
			jump = 750782230, idle = 750781874, swim = 750784579, climb = 750779899
		}
	}

	local customAnims = {}
	pcall(function()
		if readfile and isfile and isfile("Yunk/custom_anims.json") then
			customAnims = game:GetService("HttpService"):JSONDecode(readfile("Yunk/custom_anims.json"))
		end
	end)
	local function saveCustomAnims()
		pcall(function()
			if writefile then
				if not isfolder("Yunk") then makefolder("Yunk") end
				writefile("Yunk/custom_anims.json", game:GetService("HttpService"):JSONEncode(customAnims))
			end
		end)
	end

	local defaultAnims = nil

	local function spoofAnimations(bundle)
		local char = _nvL.lp.Character
		if not char then return end
		local animate = char:FindFirstChild("Animate")
		if not animate then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then return end

		if not defaultAnims then
			defaultAnims = {}
			for _, state in {"idle", "walk", "run", "jump", "fall", "swim", "climb"} do
				local stObj = animate:FindFirstChild(state)
				if stObj then
					defaultAnims[state] = {}
					for _, anim in stObj:GetChildren() do
						if anim:IsA("Animation") then
							defaultAnims[state][anim.Name] = anim.AnimationId
						end
					end
				end
			end
		end

		for _, state in {"idle", "walk", "run", "jump", "fall", "swim", "climb"} do
			local stObj = animate:FindFirstChild(state)
			if stObj then
				for _, anim in stObj:GetChildren() do
					if anim:IsA("Animation") then
						if bundle == "CUSTOM" then
							if customAnims[state] and customAnims[state] ~= "" then
								anim.AnimationId = "rbxassetid://" .. tostring(customAnims[state])
							elseif defaultAnims[state] and defaultAnims[state][anim.Name] then
								anim.AnimationId = defaultAnims[state][anim.Name]
							end
						elseif bundle then
							if bundle[state] then
								anim.AnimationId = "rbxassetid://" .. tostring(bundle[state])
							end
						else
							if defaultAnims[state] and defaultAnims[state][anim.Name] then
								anim.AnimationId = defaultAnims[state][anim.Name]
							end
						end
					end
				end
			end
		end

		for _, track in hum:GetPlayingAnimationTracks() do
			track:Stop()
		end

		animate.Disabled = true
		task.wait(0.05)
		animate.Disabled = false
	end



	local function _setup()
		local PANEL_W, PANEL_H = 280, 480
		_G._animBundlePanel = makeFloatingPanel(PANEL_W, PANEL_H, 0.5, 0.45)
		_G._animBundlePanel.Name = "AnimBundlePanel"
		_G._animBundlePanel.BackgroundTransparency = 0

		local abBar = makePanelTitleBar(_G._animBundlePanel, "Animation Bundles", function()
			_G._animBundlePanel.Visible = false
		end)
		_cs.makePanelDraggable(_G._animBundlePanel, abBar)

		local pk = _G._nv_popC
		local abBody, BW = pk.body(_G._animBundlePanel)
		local TW = math.floor((BW - 16) / 3)

		local defaultBtn = pk.tile(abBody, 0, 0, TW, 76, "Reset", "reset", "blue")
		local equipCustomBtn = pk.tile(abBody, TW + 8, 0, TW, 76, "Custom", "person", "purple")
		local editCustomBtn, editLbl, editIcon = pk.tile(abBody, (TW + 8) * 2, 0, BW - (TW + 8) * 2, 76, "Edit", "brush", "orange")

		defaultBtn.MouseButton1Click:Connect(function() spoofAnimations(nil) ; _nvL.notify("Anim Spoofer", "Restored default animations") end)
		equipCustomBtn.MouseButton1Click:Connect(function() spoofAnimations("CUSTOM") ; _nvL.notify("Anim Spoofer", "Equipped custom bundle") end)

		local listCaption = pk.caption(abBody, 90, "Bundles")
		local listCard = pk.group(abBody, 112, 0)
		listCard.Size = UDim2.new(1, 0, 1, -112)

		local scroll = createInstance("ScrollingFrame", {
			Parent = listCard,
			Size = UDim2.new(1, 0, 1, -8),
			Position = UDim2.new(0, 0, 0, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ScrollBarImageColor3 = C.TEXT,
			ZIndex = 21,
		})

		local customScroll = createInstance("ScrollingFrame", {
			Parent = listCard,
			Size = UDim2.new(1, 0, 1, -8),
			Position = UDim2.new(0, 0, 0, 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ScrollBarImageColor3 = C.TEXT,
			ZIndex = 22,
			Visible = false,
		})

		editCustomBtn.MouseButton1Click:Connect(function()
			local showCustom = not customScroll.Visible
			customScroll.Visible = showCustom
			scroll.Visible = not showCustom
			editLbl.Text = showCustom and "Presets" or "Edit"
			listCaption.Text = showCustom and "Custom bundle, blank keeps default" or "Bundles"
			_G._nv_lazyFluent(editIcon, showCustom and "library" or "brush")
		end)

		local layout = createInstance("UIListLayout", { Parent = scroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center })
		local count = 0
		for _, bundle in animBundles do
			local btn = createInstance("TextButton", {
				Parent = scroll,
				Size = UDim2.new(1, 0, 0, 44),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = count + 1,
				ZIndex = 21,
			})
			if count > 0 then pk.line(btn, 0) end
			pk.label(btn, (bundle.name:gsub("%s+$", "")), Enum.Font.GothamBold, 13, C.TEXT, UDim2.fromOffset(14, 0), UDim2.new(1, -50, 1, 0))
			local go = pk.icon(btn, "play", 14, 0, 15, pk.SUBTLE)
			go.AnchorPoint = Vector2.new(1, 0)
			go.Position = UDim2.new(1, -14, 0, 15)
			btn.MouseEnter:Connect(function() tween(go, TweenInfo.new(0.15), {ImageColor3 = C.TEXT}) end)
			btn.MouseLeave:Connect(function() tween(go, TweenInfo.new(0.2), {ImageColor3 = pk.SUBTLE}) end)
			pk.press(btn, 0.985)
			btn.MouseButton1Click:Connect(function() spoofAnimations(bundle) ; _nvL.notify("Anim Spoofer", "Equipped " .. bundle.name .. " animations") end)
			count = count + 1
		end
		scroll.CanvasSize = UDim2.new(0, 0, 0, count * 44)

		local cLayout = createInstance("UIListLayout", { Parent = customScroll, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), HorizontalAlignment = Enum.HorizontalAlignment.Center })

		local states = {"idle", "walk", "run", "jump", "fall", "climb", "swim"}
		for i, state in states do
			local entry = createInstance("Frame", { Parent = customScroll, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), LayoutOrder = i, ZIndex = 21 })
			if i > 1 then pk.line(entry, 0) end

			pk.label(entry, (state:gsub("^%l", string.upper)), Enum.Font.GothamBold, 13, C.TEXT, UDim2.fromOffset(14, 0), UDim2.new(0, 58, 1, 0))

			local box = pk.field(entry, UDim2.fromOffset(76, 6), UDim2.new(1, -88, 0, 36), "Animation ID", "")
			box.Text = customAnims[state] or ""

			box.FocusLost:Connect(function()
				local txt = box.Text
				if txt == "" then customAnims[state] = nil else customAnims[state] = tonumber(txt) or txt end
			end)
		end

		local saveWrap = createInstance("Frame", { Parent = customScroll, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56), LayoutOrder = 100, ZIndex = 21 })
		local saveBtn = pk.pill(saveWrap, 12, 8, BW - 24, 36, "Save custom bundle")

		saveBtn.MouseButton1Click:Connect(function()
			saveCustomAnims()
			_nvL.notify("Anim Spoofer", "Saved custom bundle to config!")
		end)

		customScroll.CanvasSize = UDim2.new(0, 0, 0, (#states * 48) + 64)
	end

	_setup()
	pcall(function() _nvL.applyThemeTo(_G._animBundlePanel) end)
end
