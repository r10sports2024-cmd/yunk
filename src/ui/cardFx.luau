return function(env)
	local createInstance = env.createInstance
	local tweenService = game:GetService("TweenService")

	local VIOLET = Color3.fromRGB(154, 112, 255)
	local CYAN = Color3.fromRGB(84, 198, 255)
	local PINK = Color3.fromRGB(255, 108, 190)
	local PALETTE = { VIOLET, CYAN, PINK }

	local counter = 0
	local API = {}

	local function stopOnDestroy(card, tweens)
		card.Destroying:Connect(function()
			for _, tw in tweens do
				pcall(function() tw:Cancel() end)
			end
		end)
	end

	function API.attach(card, radius)
		if typeof(card) ~= "Instance" then return end
		counter += 1
		local idx = (counter - 1) % #PALETTE + 1
		local ca = PALETTE[idx]
		local cb = PALETTE[idx % #PALETTE + 1]
		local cc = PALETTE[(idx + 1) % #PALETTE + 1]
		radius = tonumber(radius) or 28
		local tweens = {}

		-- soft colored glow in the upper part of the card
		local aura = createInstance("Frame", {
			Parent = card,
			Name = "CardAura",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 3,
			Active = false,
		})
		createInstance("UICorner", { Parent = aura, CornerRadius = UDim.new(0, radius) })
		createInstance("UIGradient", {
			Parent = aura,
			Rotation = 90,
			Color = ColorSequence.new(ca, cb),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.86),
				NumberSequenceKeypoint.new(0.42, 0.96),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})

		-- slow diagonal light sweep
		local sheen = createInstance("Frame", {
			Parent = card,
			Name = "CardSheen",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 3,
			Active = false,
		})
		createInstance("UICorner", { Parent = sheen, CornerRadius = UDim.new(0, radius) })
		local sheenGrad = createInstance("UIGradient", {
			Parent = sheen,
			Rotation = 35,
			Offset = Vector2.new(-0.75, 0),
			Color = ColorSequence.new(Color3.new(1, 1, 1)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.36, 1),
				NumberSequenceKeypoint.new(0.47, 0.91),
				NumberSequenceKeypoint.new(0.53, 0.91),
				NumberSequenceKeypoint.new(0.64, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
		local sheenTw = tweenService:Create(
			sheenGrad,
			TweenInfo.new(5 + (counter % 4) * 0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Offset = Vector2.new(0.75, 0) }
		)
		pcall(function() sheenTw:Play() end)
		tweens[#tweens + 1] = sheenTw

		-- flowing neon rim
		local edge = createInstance("Frame", {
			Parent = card,
			Name = "CardEdge",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
			Active = false,
		})
		createInstance("UICorner", { Parent = edge, CornerRadius = UDim.new(0, radius) })
		local stroke = createInstance("UIStroke", {
			Parent = edge,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = 1.2,
			Color = Color3.new(1, 1, 1),
			Transparency = 0,
		})
		pcall(function() stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
		local edgeGrad = createInstance("UIGradient", {
			Parent = stroke,
			Rotation = 0,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, ca),
				ColorSequenceKeypoint.new(0.33, cb),
				ColorSequenceKeypoint.new(0.66, cc),
				ColorSequenceKeypoint.new(1, ca),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.5),
				NumberSequenceKeypoint.new(0.5, 0.22),
				NumberSequenceKeypoint.new(1, 0.5),
			}),
		})
		local edgeTw = tweenService:Create(
			edgeGrad,
			TweenInfo.new(8 + (counter % 3) * 1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false),
			{ Rotation = 360 }
		)
		pcall(function() edgeTw:Play() end)
		tweens[#tweens + 1] = edgeTw

		-- crisp highlight line on taller cards
		local height = tonumber(card.Size.Y.Offset) or 0
		if height >= 80 then
			local line = createInstance("Frame", {
				Parent = card,
				Name = "CardTopLine",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(0.5, 0, 0, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 4,
				Active = false,
			})
			local lineGrad = createInstance("UIGradient", {
				Parent = line,
				Rotation = 0,
				Color = ColorSequence.new(cb, cc),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.22),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			local lineTw = tweenService:Create(
				lineGrad,
				TweenInfo.new(10 + (counter % 3) * 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Offset = Vector2.new(0.25, 0) }
			)
			pcall(function() lineTw:Play() end)
			tweens[#tweens + 1] = lineTw
		end

		stopOnDestroy(card, tweens)
	end

	return API
end
