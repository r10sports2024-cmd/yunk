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

		-- flowing waves inside the card (clipped to the card shape)
		local waveMask = createInstance("Frame", {
			Parent = card,
			Name = "CardWaves",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 3,
			Active = false,
		})
		createInstance("UICorner", { Parent = waveMask, CornerRadius = UDim.new(0, radius) })
		local function waveBand(colorA, colorB, colorC, yFrac, heightScale, rotation, duration, peakAlpha)
			local band = createInstance("Frame", {
				Parent = waveMask,
				Name = "CardWave",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, yFrac),
				Size = UDim2.new(1.55, 0, heightScale, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Rotation = rotation,
				ZIndex = 3,
				Active = false,
			})
			local grad = createInstance("UIGradient", {
				Parent = band,
				Rotation = 0,
				Offset = Vector2.new(-0.3, 0),
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, colorA),
					ColorSequenceKeypoint.new(0.5, colorB),
					ColorSequenceKeypoint.new(1, colorC),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.82),
					NumberSequenceKeypoint.new(0.5, peakAlpha),
					NumberSequenceKeypoint.new(0.8, 0.82),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			local tw = tweenService:Create(
				grad,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Offset = Vector2.new(0.3, 0) }
			)
			pcall(function() tw:Play() end)
			tweens[#tweens + 1] = tw
			local moveTw = tweenService:Create(
				band,
				TweenInfo.new(duration * 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Rotation = rotation + 9, Position = UDim2.fromScale(0.5, yFrac - 0.06) }
			)
			pcall(function() moveTw:Play() end)
			tweens[#tweens + 1] = moveTw
			return band
		end
		local cardH = tonumber(card.Size.Y.Offset) or 0
		if cardH >= 80 then
			waveBand(ca, cb, cc, 0.9, 0.62, -10, 8.5 + (counter % 3), 0.62)
			waveBand(cb, cc, ca, 1.04, 0.42, 9, 10 + (counter % 4), 0.72)
		end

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
			Thickness = 1.35,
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
				NumberSequenceKeypoint.new(0, 0.42),
				NumberSequenceKeypoint.new(0.5, 0.14),
				NumberSequenceKeypoint.new(1, 0.42),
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
			createInstance("UIGradient", {
				Parent = line,
				Rotation = 0,
				Color = ColorSequence.new(cb, cc),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.22),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
		end

		stopOnDestroy(card, tweens)
	end

	return API
end
