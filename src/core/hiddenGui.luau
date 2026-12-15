return function(env)
local _nvL = env._nvL
	local function _nv_pcallFn(fn, ...)
		if typeof(fn) ~= "function" then return nil end
		local ok, a, b, c = pcall(fn, ...)
		if ok then return a, b, c end
		return nil
	end
	local function _nv_cloneref(inst)
		if typeof(inst) ~= "Instance" then return inst end
		local cloned = _nv_pcallFn(cloneref, inst)
		return typeof(cloned) == "Instance" and cloned or inst
	end
	local function _nv_sameInst(a, b)
		if typeof(a) ~= "Instance" or typeof(b) ~= "Instance" then return false end
		if a == b then return true end
		local same = _nv_pcallFn(compareinstances, a, b)
		return same == true
	end
	_nvL.coreGui = _nv_cloneref(game:GetService("CoreGui"))
	local _nvHiddenGuis = setmetatable({}, { __mode = "k" })
	local _nvHuiCache = nil
	local function _nv_randGuiName()
		local buf = table.create(14)
		for i = 1, 14 do
			buf[i] = string.char(math.random(97, 122))
		end
		return table.concat(buf)
	end
	local function _nv_getHui()
		if typeof(_nvHuiCache) == "Instance" then
			return _nvHuiCache
		end
		local h = _nv_pcallFn(gethui)
		if typeof(h) ~= "Instance" then
			h = _nv_pcallFn(hui)
			if typeof(h) ~= "Instance" and typeof(hui) == "Instance" then
				h = hui
			end
		end
		if typeof(h) == "Instance" then
			h = _nv_cloneref(h)
		else
			h = _nvL.coreGui
		end
		_nvHuiCache = h
		return h
	end
	local function _nv_protectGui(sg)
		if not sg then return end
		_nvHiddenGuis[sg] = true
		pcall(function()
			if syn and type(syn.protect_gui) == "function" then
				syn.protect_gui(sg)
			elseif type(protect_gui) == "function" then
				protect_gui(sg)
			elseif type(protectgui) == "function" then
				protectgui(sg)
			end
		end)
	end
	local function _nv_stealthParent(sg, preferred)
		if not sg then return sg end
		_nv_protectGui(sg)
		pcall(function() sg.Name = _nv_randGuiName() end)
		local parent = preferred
		if typeof(parent) ~= "Instance" then
			parent = _nv_getHui()
		else
			parent = _nv_cloneref(parent)
		end
		if _nv_sameInst(parent, _nvL.gui) then
			local h = _nv_getHui()
			if typeof(h) == "Instance" and not _nv_sameInst(h, _nvL.gui) then
				parent = h
			end
		end
		pcall(function() sg.Parent = parent end)
		if not sg.Parent then
			pcall(function() sg.Parent = _nv_getHui() end)
		end
		if not sg.Parent then
			pcall(function() sg.Parent = _nvL.coreGui end)
		end
		if _G._nv_previewRegister then _G._nv_previewRegister(sg)end
		return sg
	end
	_nv_getHui()
	_G._nv_getHui = _nv_getHui
	_G._nv_protectGui = _nv_protectGui
	_G._nv_ownsGui = function(inst)
		local layer = typeof(inst) == "Instance" and inst:FindFirstAncestorWhichIsA("LayerCollector") or nil
		while layer do
			if _nvHiddenGuis[layer] then return true end
			layer = layer:FindFirstAncestorWhichIsA("LayerCollector")
		end
		return false
	end
	_G._nv_stealthParent = _nv_stealthParent
	_G._nv_sameInst = _nv_sameInst
	_G._nv_cloneref = _nv_cloneref
end
