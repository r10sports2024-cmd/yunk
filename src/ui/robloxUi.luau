return function(env)
local _nvL = env._nvL
	local gui = _G._nv_stageGui
	local tcs = game:GetService("TextChatService")
	if cloneref then
		pcall(function() tcs = cloneref(tcs) end)
	end
	local R = {saved = {}}
	local PROPS = {"BackgroundColor3", "BackgroundTransparency"}
	local function config(class)
		local ok, c = pcall(function() return tcs:FindFirstChildOfClass(class) end)
		return ok and c or nil
	end
	local function remember(c)
		local s = R.saved[c]
		if s then return s end
		s = {}
		for _, prop in PROPS do
			local ok, v = pcall(function() return c[prop] end)
			if ok then s[prop] = v end
		end
		R.saved[c] = s
		return s
	end
	local function darken(c, k)
		local s = remember(c)
		local base, goal = s.BackgroundTransparency, Color3.new(0, 0, 0)
		if base == nil or s.BackgroundColor3 == nil then return end
		pcall(function()
			local color = s.BackgroundColor3:Lerp(goal, k)
			local alpha = base + (0.05 - base) * k
			if c.BackgroundColor3 ~= color then c.BackgroundColor3 = color end
			if math.abs(c.BackgroundTransparency - alpha) > 0.001 then c.BackgroundTransparency = alpha end
		end)
	end
	local function restore(c)
		local s = R.saved[c]
		if not s then return end
		R.saved[c] = nil
		pcall(function()
			for prop, v in s do c[prop] = v end
		end)
	end
	local core = _nvL.coreGui or game:GetService("CoreGui")
	local LOGO_PATH = "Yunk/logo_white.png"
	local LOGO_DATA = "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\004\000\000\000\072\145\191\179\000\000\006\152\073\068\065\084\120\218\237\156\093\136\093\213\021\199\127\123\159\155\152\143\070\137\131\097\076\173\068\005\205\036\142\054\024\171\105\211\098\176\073\131\024\170\168\017\034\138\082\004\045\045\248\153\130\125\200\067\043\036\166\182\037\180\244\065\161\244\193\010\162\088\016\076\072\236\180\058\001\053\065\162\070\141\031\196\038\024\002\166\073\155\144\106\098\230\238\243\239\195\057\247\206\185\119\206\157\123\062\246\185\227\192\236\251\050\051\007\230\174\181\254\107\253\206\221\107\175\115\141\152\220\203\050\229\192\148\003\083\014\084\187\204\100\119\064\147\221\129\089\213\170\080\165\003\001\134\107\248\091\197\105\164\234\094\129\208\086\073\183\196\063\087\242\170\214\252\053\146\234\250\151\102\201\202\084\243\062\182\050\246\136\105\108\070\056\022\240\000\033\193\228\074\161\064\232\081\073\035\010\229\116\092\253\178\178\147\039\133\172\172\250\117\092\078\161\164\017\073\079\087\085\007\213\197\255\233\216\116\041\084\093\078\075\170\113\161\042\243\175\146\083\093\161\162\085\151\052\052\185\028\024\142\205\086\194\133\155\171\112\161\026\243\215\182\153\047\057\133\250\068\051\252\227\212\183\249\070\086\179\245\169\066\057\181\174\186\164\245\066\181\175\183\003\053\161\013\205\242\077\174\138\112\234\027\159\070\223\210\255\098\124\182\175\017\073\127\242\093\007\254\243\255\153\049\249\063\170\065\093\035\026\148\241\233\130\111\243\151\119\052\191\081\007\219\253\106\224\179\124\003\025\237\026\215\129\232\218\026\159\046\248\141\255\093\093\204\143\112\250\161\166\251\195\169\079\124\158\163\195\041\248\076\211\224\065\127\026\248\140\255\166\084\124\166\225\244\152\206\243\133\083\127\248\188\068\167\058\224\179\082\156\250\139\255\139\093\243\063\169\193\136\022\249\193\169\047\243\087\102\054\191\081\007\047\251\209\192\015\062\107\122\071\097\014\007\034\023\086\251\112\193\122\104\204\056\238\229\138\220\187\094\241\036\211\080\233\150\139\135\205\099\159\142\202\117\197\103\154\006\063\043\255\233\212\071\254\111\201\132\207\177\183\052\167\163\234\043\139\211\178\230\027\045\210\153\140\248\076\195\233\150\178\117\096\084\174\121\232\216\206\074\092\161\174\143\016\142\111\179\015\139\155\136\222\104\128\099\077\097\243\027\205\175\077\229\250\215\197\021\048\024\002\246\114\105\041\150\057\002\086\177\131\160\168\006\182\004\062\067\030\224\050\194\210\040\254\013\181\018\029\108\047\189\183\050\171\046\233\190\226\056\245\211\123\043\179\156\156\142\232\220\162\059\004\091\184\124\175\226\158\194\229\219\154\138\226\060\126\089\052\021\139\021\113\128\099\152\229\094\028\136\146\160\206\021\124\140\033\236\069\017\007\056\214\122\051\063\194\233\116\054\023\251\092\148\095\001\131\097\038\123\089\224\245\120\196\017\112\061\067\249\113\106\011\196\063\228\017\046\194\121\062\221\017\155\177\005\112\234\181\247\086\022\167\063\201\143\211\188\041\020\224\120\134\117\222\242\127\116\133\192\017\022\114\050\194\123\053\041\020\224\088\094\137\249\209\157\189\159\199\242\226\052\143\002\006\075\200\155\092\093\137\003\081\054\159\097\144\253\121\112\106\115\110\030\239\172\204\252\008\167\051\120\034\031\078\179\043\096\048\204\097\031\253\021\158\046\071\056\189\142\087\179\227\212\230\202\209\199\056\223\059\062\199\174\039\048\217\113\154\085\001\139\184\152\247\152\142\169\120\002\200\017\112\055\127\201\170\065\086\007\002\028\047\114\083\101\249\159\196\169\225\048\003\124\145\013\167\054\179\249\043\123\098\126\132\138\111\242\139\172\056\205\162\128\193\098\120\139\193\010\071\054\218\113\122\154\197\028\204\130\083\091\097\239\173\012\078\103\177\041\027\078\187\043\096\129\185\124\196\220\158\206\056\058\002\190\207\206\238\165\108\051\196\035\100\003\125\030\054\239\121\215\111\179\140\012\118\083\032\032\100\128\183\009\042\199\103\154\006\119\240\215\110\026\116\119\160\076\239\173\044\078\063\099\017\167\198\199\169\173\180\247\086\022\167\023\242\072\055\116\140\167\128\159\222\091\057\156\158\098\128\067\227\225\212\246\164\247\086\028\167\179\217\056\062\078\059\043\096\129\121\124\200\156\158\151\111\123\041\047\227\141\206\165\108\199\197\231\175\057\135\112\002\205\143\214\239\138\212\064\212\123\219\133\176\019\236\128\035\096\029\207\082\163\158\215\129\097\143\205\171\114\056\061\192\229\156\078\199\169\237\073\239\173\236\102\255\162\206\179\191\105\010\084\211\123\043\135\211\047\024\224\112\026\078\109\015\123\111\101\112\058\135\199\211\113\058\086\001\139\184\128\125\204\156\080\124\182\107\016\098\185\134\221\099\113\106\083\253\221\200\108\015\103\232\033\117\066\160\142\043\249\032\074\180\201\127\050\075\013\068\189\183\225\082\229\043\066\068\109\140\059\033\182\132\170\142\128\219\121\174\093\131\086\007\202\245\222\020\075\221\080\117\031\255\100\027\135\088\206\042\174\165\047\254\107\061\222\162\250\194\105\129\185\183\078\003\149\141\117\084\219\244\176\150\180\156\192\247\233\070\109\209\222\102\079\219\105\036\119\135\059\117\246\055\169\064\254\222\091\107\204\197\251\252\131\237\188\206\177\248\122\045\062\135\011\099\252\025\022\179\130\085\044\043\164\135\016\039\089\200\145\184\151\061\070\129\236\115\111\237\049\255\092\047\233\231\186\188\121\206\104\085\107\059\117\140\166\138\058\233\081\215\072\166\105\151\148\071\041\070\021\200\214\123\107\141\185\227\093\134\216\193\046\254\155\136\121\216\145\057\038\174\178\081\061\126\200\106\190\195\220\140\122\136\016\195\082\246\036\074\057\243\220\155\083\061\113\237\176\094\208\079\053\144\056\185\169\229\056\233\109\213\099\158\126\172\063\234\131\068\174\119\214\099\204\163\020\221\231\222\194\150\127\120\070\187\181\073\215\235\236\196\188\122\080\112\136\213\196\110\055\044\088\162\135\181\077\255\073\036\076\061\165\204\219\030\165\136\082\040\189\247\022\018\098\154\191\031\098\039\127\231\053\062\078\060\167\023\230\063\215\237\216\249\107\124\088\158\199\050\086\177\130\129\038\255\149\064\115\132\211\253\012\114\038\198\105\051\254\247\055\227\031\197\188\225\251\105\189\174\095\233\058\125\195\067\204\243\233\241\144\182\233\068\138\030\045\056\053\138\074\043\234\189\009\037\098\126\128\097\134\024\102\191\247\152\103\215\099\062\223\229\071\252\128\075\019\122\024\012\039\184\140\099\064\216\136\255\239\021\054\177\248\165\118\106\131\190\167\153\205\216\084\019\243\236\122\076\211\082\173\215\043\077\061\070\020\234\015\145\229\145\249\131\241\133\253\250\179\214\105\065\130\076\181\106\158\191\203\053\149\058\074\253\249\186\085\079\233\163\216\218\037\066\129\145\165\198\243\204\101\043\067\236\225\171\088\198\096\092\158\247\126\071\144\188\127\076\227\074\086\112\003\039\184\013\103\004\103\209\207\193\158\230\121\153\250\160\121\011\187\128\127\243\085\227\078\252\117\139\121\102\061\026\247\129\201\248\005\031\006\081\114\110\148\169\239\149\152\114\096\202\129\137\094\255\007\069\143\052\255\205\152\037\085\000\000\000\000\073\069\078\068\174\066\096\130"
	R.fills, R.icon, R.iconBase, R.iconConn, R.logo = {}, nil, nil, nil, nil
	local function surfaces()
		local out, icon = {}, nil
		pcall(function()
			local folder = core:FindFirstChild("TopBarApp")
			local gui = folder and folder:FindFirstChild("TopBarApp")
			if not gui then return end
			local holder = gui:FindFirstChild("MenuIconHolder")
			local hit = holder and holder:FindFirstChild("IconHitArea", true)
			if hit then
				out[#out + 1] = hit
				icon = hit:FindFirstChild("ScalingIcon")
			end
			local left = gui:FindFirstChild("UnibarLeftFrame")
			local unibar = left and left:FindFirstChild("Unibar", true)
			for _, c in unibar and unibar:GetChildren() or {} do
				if c:IsA("Frame") and c:FindFirstChildOfClass("UICorner") and (c.BackgroundTransparency < 1 or R.fills[c] ~= nil) then
					out[#out + 1] = c
				end
			end
		end)
		return out, icon
	end
	local function glassTop(list, k)
		local live = {}
		for _, f in list do
			live[f] = true
			if k > 0 and R.fills[f] == nil then R.fills[f] = f.BackgroundTransparency end
			local base = R.fills[f]
			if base then
				local goal = base + (1 - base) * k
				pcall(function()
					if math.abs(f.BackgroundTransparency - goal) > 0.001 then f.BackgroundTransparency = goal end
				end)
			end
		end
		for f, base in R.fills do
			if k <= 0 or not f.Parent then
				pcall(function() if f.Parent then f.BackgroundTransparency = base end end)
				R.fills[f] = nil
			elseif not live[f] then
				R.fills[f] = nil
			end
		end
	end
	local function dropLogo()
		if R.iconConn then
			R.iconConn:Disconnect()
			R.iconConn = nil
		end
		if R.icon and R.icon.Parent and R.iconBase then
			pcall(function() R.icon.TextTransparency = R.iconBase end)
		end
		R.icon, R.iconBase = nil, nil
		if R.logo then
			pcall(function() R.logo:Destroy() end)
			R.logo = nil
		end
	end
	local function logoAsset()
		if R.asset then return R.asset end
		if type(getcustomasset) ~= "function" or type(writefile) ~= "function" then return nil end
		local ok, asset = pcall(function()
			if not isfolder("Yunk") then makefolder("Yunk") end
			if not isfile(LOGO_PATH) or readfile(LOGO_PATH) ~= LOGO_DATA then writefile(LOGO_PATH, LOGO_DATA) end
			return getcustomasset(LOGO_PATH)
		end)
		if ok and type(asset) == "string" and asset ~= "" then
			R.asset = asset
			return asset
		end
		return nil
	end
	local function showLogo(icon)
		local asset = logoAsset()
		if not asset or not icon or not icon:IsA("TextLabel") then
			dropLogo()
			return
		end
		if R.icon ~= icon then
			dropLogo()
			R.icon, R.iconBase = icon, icon.TextTransparency
			R.iconConn = icon:GetPropertyChangedSignal("TextTransparency"):Connect(function()
				if icon.TextTransparency ~= 1 then icon.TextTransparency = 1 end
			end)
			icon.TextTransparency = 1
		end
		local parent = icon.Parent
		if not (R.logo and R.logo.Parent == parent) then
			if R.logo then pcall(function() R.logo:Destroy() end) end
			local logo = Instance.new("ImageLabel")
			logo.Name = "Logo"
			logo.AnchorPoint = Vector2.new(0.5, 0.5)
			logo.BackgroundTransparency = 1
			logo.Image = asset
			logo.Position = UDim2.fromScale(0.5, 0.5)
			logo.ScaleType = Enum.ScaleType.Fit
			logo.Size = UDim2.fromOffset(24, 24)
			logo.ZIndex = icon.ZIndex
			logo.Parent = parent
			R.logo = logo
		end
	end
	R.tinted = {}
	function R.colorAt(t)
		t = math.clamp(tonumber(t) or 0, 0, 1)
		if t <= 0.06 then return Color3.new(1, 1, 1) end
		return Color3.fromHSV((t - 0.06) / 0.94 * 0.97, 0.72, 1)
	end
	_G._nv_rbxTintColor = R.colorAt
	function R.mix(a, b, f)
		local ha, sa, va = a:ToHSV()
		local hb, sb, vb = b:ToHSV()
		if sa < 0.02 then ha = hb end
		if sb < 0.02 then hb = ha end
		local d = hb - ha
		if d > 0.5 then d -= 1 elseif d < -0.5 then d += 1 end
		return Color3.fromHSV((ha + d * f) % 1, sa + (sb - sa) * f, va + (vb - va) * f)
	end
	_G._nv_rbxTintMix = R.mix
	local function clearTint(d)
		local rec = R.tinted[d]
		if not rec then return end
		R.tinted[d] = nil
		if rec.grad then pcall(function() rec.grad:Destroy() end) end
		if rec.prop and d.Parent then pcall(function() d[rec.prop] = rec.base end) end
	end
	local function tintTargets()
		local out = {}
		pcall(function()
			local folder = core:FindFirstChild("TopBarApp")
			local gui = folder and folder:FindFirstChild("TopBarApp")
			if not gui then return end
			if R.logo and R.logo.Parent then
				out[#out + 1] = R.logo
			else
				local holder = gui:FindFirstChild("MenuIconHolder")
				local icon = holder and holder:FindFirstChild("ScalingIcon", true)
				if icon then out[#out + 1] = icon end
			end
			local left = gui:FindFirstChild("UnibarLeftFrame")
			local unibar = left and left:FindFirstChild("Unibar", true)
			for _, d in unibar and unibar:GetDescendants() or {} do
				local isText = d:IsA("TextLabel") and d.Text ~= ""
				local isImage = (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= ""
				if (isText or isImage) and d.Visible and d.AbsoluteSize.X > 2 and not d.Name:lower():find("badge", 1, true) then
					out[#out + 1] = d
				end
			end
		end)
		return out
	end
	function R.tint()
		if _G._nv_rbxTint ~= true then
			for d in R.tinted do clearTint(d) end
			return
		end
		local a, b = R.colorAt(_G._nv_rbxTintA), R.colorAt(_G._nv_rbxTintB)
		local list = tintTargets()
		local lo, hi = math.huge, -math.huge
		for _, d in list do
			lo = math.min(lo, d.AbsolutePosition.X)
			hi = math.max(hi, d.AbsolutePosition.X + d.AbsoluteSize.X)
		end
		local span = math.max(hi - lo, 1)
		local live = {}
		for _, d in list do
			live[d] = true
			local f0 = (d.AbsolutePosition.X - lo) / span
			local f1 = (d.AbsolutePosition.X + d.AbsoluteSize.X - lo) / span
			local rec = R.tinted[d]
			local other = d:FindFirstChildOfClass("UIGradient")
			if not rec then
				rec = {}
				if other then
					rec.prop = d:IsA("TextLabel") and "TextColor3" or "ImageColor3"
					rec.base = d[rec.prop]
				else
					rec.grad = Instance.new("UIGradient")
					rec.grad.Name = "Tint"
					rec.grad.Parent = d
				end
				R.tinted[d] = rec
			end
			if rec.grad then
				rec.grad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, R.mix(a, b, f0)),
					ColorSequenceKeypoint.new(0.5, R.mix(a, b, (f0 + f1) / 2)),
					ColorSequenceKeypoint.new(1, R.mix(a, b, f1)),
				})
			else
				d[rec.prop] = R.mix(a, b, (f0 + f1) / 2)
			end
		end
		for d in R.tinted do
			if not live[d] then clearTint(d) end
		end
	end
	_G._nv_rbxTintNow = function() pcall(R.tint) end
	function R.apply()
		local k = math.clamp(tonumber(_G._nv_rbxChatDark) or 0, 0, 100) / 100
		for _, class in {"ChatWindowConfiguration", "ChatInputBarConfiguration"} do
			local c = config(class)
			if c then
				if k > 0 then darken(c, k) else restore(c) end
			end
		end
		local list, icon = surfaces()
		glassTop(list, math.clamp(tonumber(_G._nv_rbxTopGlass) or 0, 0, 100) / 100)
		if _G._nv_rbxLogo == true then pcall(showLogo, icon) else dropLogo() end
		pcall(R.tint)
	end
	_G._nv_applyRobloxUi = R.apply
	R.apply()
	task.spawn(function()
		while not gui or gui.Parent do
			task.wait(0.5)
			R.apply()
		end
	end)
	if gui then
		gui.Destroying:Connect(function()
			for c in R.saved do restore(c) end
			glassTop({}, 0)
			dropLogo()
			for d in R.tinted do clearTint(d) end
		end)
	end
end
