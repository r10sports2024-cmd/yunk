return function(env)
local C = env.C
local _nvClear = env._nvClear
local _nvL = env._nvL
local logo = env.logo
local main = env.main
local screen = env.screen
local tabWindows = env.tabWindows
local tween = env.tween
	local function ck(c)
		return math.round(c.R*255)*65536 + math.round(c.G*255)*256 + math.round(c.B*255)
	end

	local BASE = {
		bg = Color3.fromRGB(18,  18,  20),
		panel = Color3.fromRGB(23,  23,  26),
		card = Color3.fromRGB(29,  29,  33),
		elevated = Color3.fromRGB(40, 40, 44),
		shine = Color3.fromRGB(255, 255, 255),
		stroke = Color3.fromRGB(55,  55,  61),
		div = Color3.fromRGB(44,  44,  50),
		accent = Color3.fromRGB(230,  30,  30),
		action = Color3.fromRGB(255,  60,  60),
		danger = Color3.fromRGB(239,  68,  68),
	}

	local _sideSnap = {
		bg = main.BackgroundColor3,
		str = Color3.fromRGB(72, 72, 78),
		cpSeq = _nvL.cpGradient.Color,
	}

	local btnSnap = {}
	for _n, _b in _nvL.buttons do
		local _g = _b:FindFirstChild("UIGradient")
		local _st = _b:FindFirstChild("UIStroke")
		local _sg = _st and _st:FindFirstChild("UIGradient")
		btnSnap[_n] = {
			grad = _g  and _g.Color  or ColorSequence.new(Color3.new(1, 1, 1)),
			stroke = _st and _st.Color or Color3.fromRGB(40, 40, 40),
			sgColor = _sg and _sg.Color or nil,
			bg = _g and Color3.new(1, 1, 1) or _b.BackgroundColor3,
		}
	end

local function makeTheme(pal, overrides)
		return {
			pal = pal,
			btn = overrides and overrides.btn,
			sb = overrides and overrides.sb,
			sliderAccent = overrides and overrides.sliderAccent,
			hideWallpaper = overrides and overrides.hideWallpaper,
			logoColor = overrides and overrides.logoColor,
			textColor = overrides and overrides.textColor,
			dimColor = overrides and overrides.dimColor,
			subColor = overrides and overrides.subColor,
			timeColor = overrides and overrides.timeColor,
		}
	end

	local THEMES = {
		Fluent = makeTheme({
			bg = Color3.fromRGB(18, 18, 18),
			panel = Color3.fromRGB(23, 23, 23),
			card = Color3.fromRGB(29, 29, 29),
			elevated = Color3.fromRGB(40, 40, 40),
			overlay = Color3.fromRGB(15, 15, 15),
			shine = Color3.fromRGB(255, 255, 255),
			stroke = Color3.fromRGB(55, 55, 55),
			div = Color3.fromRGB(44, 44, 44),
			accent = Color3.fromRGB(226, 226, 226),
			action = Color3.fromRGB(238, 238, 238),
			glow = Color3.fromRGB(110, 110, 110),
			danger = Color3.fromRGB(239, 68, 68),
		}, {
			textColor = Color3.fromRGB(244, 244, 244),
			dimColor = Color3.fromRGB(160, 160, 160),
			subColor = Color3.fromRGB(205, 205, 205),
			timeColor = Color3.fromRGB(190, 190, 190),
			sliderAccent = Color3.fromRGB(226, 226, 226),
			btn = {
				grad = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 40)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 18)),
				}),
				stroke = Color3.fromRGB(55, 55, 55),
				bg = Color3.fromRGB(29, 29, 29),
			},
			sb = {
				bg = Color3.fromRGB(23, 23, 23),
				str = Color3.fromRGB(55, 55, 55),
				cpSeq = ColorSequence.new({
					ColorSequenceKeypoint.new(0,   Color3.fromRGB(34, 34, 34)),
					ColorSequenceKeypoint.new(0.4, Color3.fromRGB(23, 23, 23)),
					ColorSequenceKeypoint.new(1,   Color3.fromRGB(18, 18, 18)),
				}),
			},
		}),
		Modern = makeTheme({
			bg = Color3.fromRGB(16, 16, 16),
			panel = Color3.fromRGB(18, 18, 18),
			card = Color3.fromRGB(28, 28, 28),
			elevated = Color3.fromRGB(40, 40, 40),
			overlay = Color3.fromRGB(12, 12, 12),
			shine = Color3.fromRGB(255, 255, 255),
			stroke = Color3.fromRGB(55, 55, 55),
			div = Color3.fromRGB(44, 44, 44),
			accent = Color3.fromRGB(226, 226, 226),
			action = Color3.fromRGB(238, 238, 238),
			glow = Color3.fromRGB(110, 110, 110),
			danger = Color3.fromRGB(239, 68, 68),
		}, {
			hideWallpaper = true,
			textColor = Color3.fromRGB(244, 244, 244),
			dimColor = Color3.fromRGB(160, 160, 160),
			subColor = Color3.fromRGB(205, 205, 205),
			timeColor = Color3.fromRGB(190, 190, 190),
			sliderAccent = Color3.fromRGB(226, 226, 226),
			btn = {
				grad = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 40)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 16, 16)),
				}),
				stroke = Color3.fromRGB(55, 55, 55),
				bg = Color3.fromRGB(28, 28, 28),
			},
			sb = {
				bg = Color3.fromRGB(18, 18, 18),
				str = Color3.fromRGB(55, 55, 55),
				cpSeq = ColorSequence.new({
					ColorSequenceKeypoint.new(0,   Color3.fromRGB(28, 28, 28)),
					ColorSequenceKeypoint.new(0.4, Color3.fromRGB(18, 18, 18)),
					ColorSequenceKeypoint.new(1,   Color3.fromRGB(16, 16, 16)),
				}),
			},
		}),
	}
	THEMES.Dark = THEMES.Fluent

	local curPalKeys = {}
	for _role, _c in BASE do curPalKeys[ck(_c)] = _role end
	curPalKeys[ck(C.BG)] = "bg"
	curPalKeys[ck(C.PANEL)] = "panel"
	curPalKeys[ck(C.CARD)] = "card"
	curPalKeys[ck(C.ELEVATED)] = "elevated"
	curPalKeys[ck(C.STROKE)] = "stroke"
	curPalKeys[ck(C.DIV)] = "div"
	if C.OVERLAY then curPalKeys[ck(C.OVERLAY)] = "overlay" end

	local liveCmap = {}

	local function walkAndRemap(root, cmap)
		for _, d in root:GetDescendants() do
			pcall(function()
				local cls = d.ClassName
				if cls == "Frame" or cls == "TextButton" or cls == "ImageButton"
				or cls == "TextLabel" or cls == "ScrollingFrame" then
					local nc = cmap[ck(d.BackgroundColor3)]
					if nc then d.BackgroundColor3 = nc end
					if cls == "ScrollingFrame" then
						local nc2 = cmap[ck(d.ScrollBarImageColor3)]
						if nc2 then d.ScrollBarImageColor3 = nc2 end
					end
				if cls == "TextLabel" or cls == "TextButton" then
					local tc = cmap[ck(d.TextColor3)]
					if tc then d.TextColor3 = tc end
				end
				if cls == "ImageButton" then
					local ic = cmap[ck(d.ImageColor3)]
					if ic then d.ImageColor3 = ic end
				end
			elseif cls == "TextBox" then
					local nc = cmap[ck(d.BackgroundColor3)]
					if nc then d.BackgroundColor3 = nc end
					local tc = cmap[ck(d.TextColor3)]
					if tc then d.TextColor3 = tc end
					local pc = cmap[ck(d.PlaceholderColor3)]
					if pc then d.PlaceholderColor3 = pc end
				elseif cls == "UIStroke" then
					local nc = cmap[ck(d.Color)]
					if nc then d.Color = nc end
				elseif cls == "ImageLabel" or cls == "ImageButton" then
					if d.Name ~= "Wallpaper" and d.Name ~= "NavBg" and d.Name ~= "HomeBg" and d.Name ~= "GlobalTabBg" then
						local ic = cmap[ck(d.ImageColor3)]
						if ic then d.ImageColor3 = ic end
					end
				elseif cls == "UIGradient" then
					local kps = d.Color.Keypoints
					local changed = false
					local newKps = {}
					for _, kp in kps do
						local nc = cmap[ck(kp.Value)]
						newKps[#newKps + 1] = ColorSequenceKeypoint.new(kp.Time, nc or kp.Value)
						if nc then changed = true end
					end
					if changed then d.Color = ColorSequence.new(newKps) end
				end
			end)
		end
	end

	_nvL.applyThemeTo = function(root)
		if not root or not root.Parent then return end
		pcall(function()
			local cls = root.ClassName
			if cls == "Frame" or cls == "TextButton" or cls == "ImageButton"
			or cls == "TextLabel" or cls == "ScrollingFrame" then
				local nc = liveCmap[ck(root.BackgroundColor3)]
				if nc then root.BackgroundColor3 = nc end
				if cls == "ScrollingFrame" then
					local nc2 = liveCmap[ck(root.ScrollBarImageColor3)]
					if nc2 then root.ScrollBarImageColor3 = nc2 end
				end
				if cls == "TextLabel" or cls == "TextButton" then
					local tc = liveCmap[ck(root.TextColor3)]
					if tc then root.TextColor3 = tc end
				end
				if cls == "ImageButton" then
					local ic = liveCmap[ck(root.ImageColor3)]
					if ic then root.ImageColor3 = ic end
				end
			elseif cls == "TextBox" then
				local nc = liveCmap[ck(root.BackgroundColor3)]
				if nc then root.BackgroundColor3 = nc end
				local tc = liveCmap[ck(root.TextColor3)]
				if tc then root.TextColor3 = tc end
				local pc = liveCmap[ck(root.PlaceholderColor3)]
				if pc then root.PlaceholderColor3 = pc end
			elseif cls == "UIStroke" then
				local nc = liveCmap[ck(root.Color)]
				if nc then root.Color = nc end
			elseif cls == "ImageLabel" or cls == "ImageButton" then
				if root.Name ~= "Wallpaper" and root.Name ~= "NavBg" and root.Name ~= "HomeBg" and root.Name ~= "GlobalTabBg" then
					local ic = liveCmap[ck(root.ImageColor3)]
					if ic then root.ImageColor3 = ic end
				end
			end
		end)
		walkAndRemap(root, liveCmap)
	end

	_nvL.applyTheme = function(themeName)
		if themeName == "Dark" then themeName = "Fluent" end
		_nvL.currentThemeName = themeName
		_G._nvThemeName = themeName
		local t = THEMES[themeName] or THEMES.Fluent or THEMES.Dark
		local newP = t.pal

		local cmap = {}
		for _k, _role in curPalKeys do cmap[_k] = newP[_role] end
		for _role, _c  in BASE do
			local _bk = ck(_c)
			if not cmap[_bk] then cmap[_bk] = newP[_role] end
		end

		local newText = t.textColor or Color3.new(1, 1, 1)
		local newSub = t.subColor or Color3.fromRGB(
			math.min(255, math.round(newP.stroke.R * 255) + 110),
			math.min(255, math.round(newP.stroke.G * 255) + 110),
			math.min(255, math.round(newP.stroke.B * 255) + 110)
		)
		local newTime = t.timeColor or Color3.fromRGB(
			math.min(255, math.round(newP.stroke.R * 255) + 130),
			math.min(255, math.round(newP.stroke.G * 255) + 130),
			math.min(255, math.round(newP.stroke.B * 255) + 130)
		)
		cmap[ck(C.SUB)] = newSub
		cmap[ck(C.TIME)] = newTime
		cmap[ck(C.TEXT)] = newText
		cmap[ck(C.BG)] = newP.bg
		cmap[ck(C.PANEL)] = newP.panel
		cmap[ck(C.CARD)] = newP.card
		cmap[ck(C.ELEVATED)] = newP.elevated
		cmap[ck(C.STROKE)] = newP.stroke
		cmap[ck(C.DIV)] = newP.div
		if C.OVERLAY and newP.overlay then cmap[ck(C.OVERLAY)] = newP.overlay end
		if C.SHINE and newP.shine then cmap[ck(C.SHINE)] = newP.shine end
		cmap[ck(Color3.fromRGB(22, 22, 24))] = newP.panel
		cmap[ck(Color3.fromRGB(22, 22, 26))] = newP.panel

		_nvClear(liveCmap)
		for _role, _c in BASE do liveCmap[ck(_c)] = newP[_role] end
		liveCmap[ck(C.SUB)] = newSub
		liveCmap[ck(C.TIME)] = newTime
		liveCmap[ck(C.TEXT)] = newText
		liveCmap[ck(C.BG)] = newP.bg
		liveCmap[ck(C.PANEL)] = newP.panel
		liveCmap[ck(C.CARD)] = newP.card
		liveCmap[ck(C.ELEVATED)] = newP.elevated
		liveCmap[ck(C.STROKE)] = newP.stroke
		liveCmap[ck(C.DIV)] = newP.div
		if C.OVERLAY and newP.overlay then liveCmap[ck(C.OVERLAY)] = newP.overlay end

		local newDim = t.dimColor or Color3.fromRGB(
			math.min(255, math.round(newP.stroke.R * 255) + 60),
			math.min(255, math.round(newP.stroke.G * 255) + 60),
			math.min(255, math.round(newP.stroke.B * 255) + 60)
		)
		cmap[ck(C.DIM)] = newDim
		liveCmap[ck(C.DIM)] = newDim
		cmap[ck(C.ACCENT)] = newP.accent
		cmap[ck(C.ACTION)] = newP.action
		cmap[ck(C.GLOW)] = newP.glow or newP.accent
		cmap[ck(Color3.new(C.ACCENT.R * 0.78, C.ACCENT.G * 0.78, C.ACCENT.B * 0.78))] = Color3.new(newP.accent.R * 0.78, newP.accent.G * 0.78, newP.accent.B * 0.78)
		liveCmap[ck(C.ACCENT)] = newP.accent
		liveCmap[ck(C.ACTION)] = newP.action
		liveCmap[ck(C.GLOW)] = newP.glow or newP.accent

		walkAndRemap(screen, cmap)
		pcall(function()
			if _nvL.wrap then walkAndRemap(_nvL.wrap, cmap) end
			local extra = _G._nvThemeRoots
			if type(extra) == "table" then
				for i = 1, #extra do
					local r = extra[i]
					if r and r ~= screen and r ~= _nvL.wrap and r.Parent then
						walkAndRemap(r, cmap)
					end
				end
			end
		end)

		_nvClear(curPalKeys)
		for _role, _c in newP  do curPalKeys[ck(_c)] = _role end
		for _role, _c in BASE  do curPalKeys[ck(_c)] = _role end

		for _n, _b in _nvL.buttons do
			local _g = _b:FindFirstChild("UIGradient")
			local _st = _b:FindFirstChild("UIStroke")
			local _sg = _st and _st:FindFirstChild("UIGradient")
			if t.btn then
				if _g  then _g.Color = t.btn.grad   end
				if _st then _st.Color = t.btn.stroke  end
				if _sg then _sg.Color = ColorSequence.new(t.btn.stroke) end
				_b.BackgroundColor3 = Color3.new(1, 1, 1)
			else
				local _d = btnSnap[_n]
				if _d then
					if _g  then _g.Color = _d.grad   end
					if _st then _st.Color = _d.stroke  end
					if _sg and _d.sgColor then _sg.Color = _d.sgColor end
					_b.BackgroundColor3 = (_g and _d.grad) and Color3.new(1, 1, 1) or _d.bg
				end
			end
		end

		local newGradSeq
		if t.sb then
			main.BackgroundColor3 = t.sb.bg
			newGradSeq = t.sb.cpSeq
		else
			main.BackgroundColor3 = newP.bg
			newGradSeq = ColorSequence.new({
				ColorSequenceKeypoint.new(0,   newP.bg),
				ColorSequenceKeypoint.new(0.4, newP.panel),
				ColorSequenceKeypoint.new(1,   newP.bg),
			})
		end
		for _, win in tabWindows do
			win.gradient.Color = newGradSeq
			win.stroke.Color = newP.stroke
		end
		_nvL.cpGradient.Color = newGradSeq
		_nvL.cpStroke.Color = newP.stroke
		_nvL.grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, newP.panel),
			ColorSequenceKeypoint.new(1, newP.bg),
		})

		local sliderCol = t.sliderAccent or C.ACCENT
		for _, s in _nvL.sliderRegistry do
			if s.progGrad then
				s.progGrad.Color = ColorSequence.new(sliderCol, Color3.new(sliderCol.R * 0.78, sliderCol.G * 0.78, sliderCol.B * 0.78))
			else
				tween(s.progress, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {BackgroundColor3 = sliderCol})
			end
		end

		if logo then logo.ImageColor3 = t.logoColor or Color3.new(1, 1, 1) end

		C.BG = newP.bg
		C.PANEL = newP.panel
		C.CARD = newP.card
		C.ELEVATED = newP.elevated
		C.OVERLAY = newP.overlay
		C.SHINE = newP.shine
		C.STROKE = newP.stroke
		C.DIV = newP.div
		C.ACCENT = newP.accent
		C.ACTION = newP.action
		C.GLOW = newP.glow or newP.accent
		C.DANGER = newP.danger or Color3.fromRGB(190, 55, 55)
		C.DIM = newDim or Color3.fromRGB(
			math.min(255, math.round(newP.stroke.R * 255) + 60),
			math.min(255, math.round(newP.stroke.G * 255) + 60),
			math.min(255, math.round(newP.stroke.B * 255) + 60)
		)
		C.SUB = newSub or Color3.fromRGB(
			math.min(255, math.round(newP.stroke.R * 255) + 110),
			math.min(255, math.round(newP.stroke.G * 255) + 110),
			math.min(255, math.round(newP.stroke.B * 255) + 110)
		)
		C.TIME = newTime or Color3.fromRGB(
			math.min(255, math.round(newP.stroke.R * 255) + 130),
			math.min(255, math.round(newP.stroke.G * 255) + 130),
			math.min(255, math.round(newP.stroke.B * 255) + 130)
		)
		C.TEXT = newText
		liveCmap[ck(C.ACCENT)] = C.ACCENT
		liveCmap[ck(C.ACTION)] = C.ACTION
		liveCmap[ck(C.GLOW)] = C.GLOW

		pcall(function()
			local hideWp = t.hideWallpaper and true or false
			local frost = hideWp and 0.82 or 0.88
			local frostH = 22
			local bag = _G._nvShines
			if type(bag) == "table" then
				for i = #bag, 1, -1 do
					local sh = bag[i]
					if not (sh and sh.Parent) then
						table.remove(bag, i)
					else
						local isBar = false
						pcall(function() isBar = sh:GetAttribute("nvBar") == true end)
						local fill = sh:FindFirstChild("Fill")
						local paint = fill or sh
						paint.BackgroundColor3 = Color3.new(1, 1, 1)
						if isBar then
							paint.BackgroundTransparency = hideWp and 0.88 or 0.92
							sh.Position = UDim2.new(0, 0, 0, 0)
							sh.Size = UDim2.new(1, 0, 1, 0)
							if fill then fill.Size = UDim2.new(1, 0, 0, 6) end
						else
							paint.BackgroundTransparency = frost
							local rad = 14
							pcall(function()
								rad = tonumber(sh:GetAttribute("nvRad")) or 14
							end)
							local h = rad + rad
							if h < frostH then h = frostH end
							sh.Position = UDim2.new(0, 0, 0, 0)
							sh.Size = UDim2.new(1, 0, 0, h)
							if fill then fill.Size = UDim2.new(1, 0, 1, 0) end
						end
						local g = (fill and fill:FindFirstChildOfClass("UIGradient")) or sh:FindFirstChildOfClass("UIGradient")
						if g then
							if isBar then
								g.Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 0.16),
									NumberSequenceKeypoint.new(0.42, 0.72),
									NumberSequenceKeypoint.new(1, 1),
								})
							else
								g.Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 0.14),
									NumberSequenceKeypoint.new(0.30, 0.62),
									NumberSequenceKeypoint.new(0.62, 0.94),
									NumberSequenceKeypoint.new(1, 1),
								})
							end
						end
					end
				end
			end
			local cg = _G._nvCornerGlows
			if type(cg) == "table" then
				for i = #cg, 1, -1 do
					local gl = cg[i]
					if not (gl and gl.Parent) then
						table.remove(cg, i)
					else
						gl.Visible = not hideWp
					end
				end
			end
			local edgeBag = _G._nvEdgeFades
			if type(edgeBag) == "table" then
				local seq = ColorSequence.new(C.PANEL)
				for i = #edgeBag, 1, -1 do
					local f = edgeBag[i]
					if not (f and f.Parent) then
						table.remove(edgeBag, i)
					else
						local g = f:FindFirstChildOfClass("UIGradient")
						if g then g.Color = seq end
					end
				end
			end
			local colorBag = _G._nvColorGradients
			if type(colorBag) == "table" then
				local hi = C.ACCENT
				local lo = hi:Lerp(Color3.new(0, 0, 0), 0.22)
				local seq = ColorSequence.new({
					ColorSequenceKeypoint.new(0, hi),
					ColorSequenceKeypoint.new(1, lo),
				})
				for i = #colorBag, 1, -1 do
					local w = colorBag[i]
					if not (w and w.Parent) then
						table.remove(colorBag, i)
					else
						local g = w:FindFirstChildOfClass("UIGradient")
						if g then g.Color = seq end
					end
				end
			end
			local sw = _G._nvSwitchReg
			if type(sw) == "table" then
				for i = #sw, 1, -1 do
					local fn = sw[i]
					if type(fn) == "function" then
						pcall(fn)
					else
						table.remove(sw, i)
					end
				end
			end
		end)

		if type(_G._nvRefreshMusicPlaceholder) == "function" then
			pcall(_G._nvRefreshMusicPlaceholder)
		end
		if type(_G._nvRefreshMusicTheme) == "function" then
			pcall(_G._nvRefreshMusicTheme)
		end
		if type(_G._nv_refreshPageGlows) == "function" then
			pcall(_G._nv_refreshPageGlows)
		end
	end
end
