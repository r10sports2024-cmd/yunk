return function(env)
local _nvL = env._nvL
local createInstance = env.createInstance
local UI_STYLES = {
	transparent = {BackgroundTransparency = 1, BorderSizePixel = 0},
	button = {BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false},
	icon = {BackgroundTransparency = 1, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit},
}
local UI_SKIP = {
	ref = true,
	children = true,
	style = true,
	scale = true,
	stroke = true,
	corner = true,
	position = true,
	size = true,
	anchor = true,
	center = true,
	icon = true,
}
local function copyBag(spec, props)
	local refName = nil
	for key, value in spec do
		if key == "ref" then
			refName = value
		elseif key ~= "children" and type(key) == "string" then
			props[key] = value
		end
	end
	return refName
end
local function adorn(className, spec, parent, refs)
	local props = {}
	local refName = copyBag(spec, props)
	props.Parent = parent
	local object = createInstance(className, props)
	if refName and refs then
		refs[refName] = object
	end
	return object
end
local mountNode = function(rootSpec, rootHost, refs)
	local stackN = 1
	local stackSpec = {rootSpec}
	local stackHost = {rootHost}
	local rootObject = nil
	while stackN > 0 do
		local node = stackSpec[stackN]
		local host = stackHost[stackN]
		stackSpec[stackN] = nil
		stackHost[stackN] = nil
		stackN -= 1
		local props = {}
		local styleName = node.style
		if type(styleName) == "string" then
			local preset = UI_STYLES[styleName]
			if preset then
				for key, value in preset do
					props[key] = value
				end
			end
		end
		if node.center then
			props.AnchorPoint = Vector2.new(0.5, 0.5)
			props.Position = UDim2.fromScale(0.5, 0.5)
		end
		if node.anchor then
			props.AnchorPoint = Vector2.new(node.anchor[1], node.anchor[2])
		end
		if node.position ~= nil then
			local position = node.position
			props.Position = typeof(position) == "UDim2" and position or UDim2.fromOffset(position[1], position[2])
		end
		if node.size ~= nil then
			local size = node.size
			props.Size = typeof(size) == "UDim2" and size or UDim2.fromOffset(size[1], size[2])
		end
		for key, value in node do
			if type(key) == "string" and not UI_SKIP[key] then
				props[key] = value
			end
		end
		props.Parent = host
		local object = createInstance(node[1], props)
		if rootObject == nil then
			rootObject = object
		end
		if node.ref and refs then
			refs[node.ref] = object
		end
		if node.corner ~= nil then
			local radius = node.corner
			createInstance("UICorner", {
				CornerRadius = typeof(radius) == "UDim" and radius or UDim.new(0, radius),
				Parent = object,
			})
		end
		if node.stroke then
			adorn("UIStroke", node.stroke, object, refs)
		end
		if node.scale then
			adorn("UIScale", node.scale, object, refs)
		end
		if node.icon ~= nil and type(_G._nv_lazyFluent) == "function" then
			_G._nv_lazyFluent(object, node.icon)
		end
		local children = node.children
		if type(children) == "table" then
			for index = #children, 1, -1 do
				stackN += 1
				stackSpec[stackN] = children[index]
				stackHost[stackN] = object
			end
		end
	end
	return rootObject
end
_nvL.ui = {
	mount = function(spec, parent, options)
		local refs = options and options.refs
		return mountNode(spec, parent, refs)
	end,
}
end
