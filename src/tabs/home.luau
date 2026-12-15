return function(env, panel)
local C = env.C
local _genv = env._genv
local _nvL = env._nvL
local createInstance = env.createInstance
local players = env.players
local sg = env.sg
local tween = env.tween
 local landing = createInstance('Frame', { Parent = panel, Name = 'HomeLanding' })landing:SetAttribute('ContentRevision','Panoramic Home 4')
 landing.BackgroundTransparency=1;landing.BorderSizePixel=0
 landing.Size=UDim2.fromScale(1,1)landing.ClipsDescendants=true;landing.ZIndex=30
 local function text(parent,name,value,size,color,position,dimensions)
  local label = createInstance('TextLabel', {
  	Parent = parent,
  	Name = name,
  	BackgroundTransparency = 1,
  	BorderSizePixel = 0,
  	TextStrokeTransparency = 1,
  	Position = position,
  	Size = dimensions,
  	Font = Enum.Font.GothamMedium,
  	TextSize = size,
  	TextColor3 = color,
  	TextXAlignment = Enum.TextXAlignment.Left,
  	TextTruncate = Enum.TextTruncate.AtEnd,
  	Text = value,
  	ZIndex = parent.ZIndex+4,
  })
  return label
 end
 local banner=_G._nv_mountArtwork(landing,'Home',UDim2.fromOffset(0,0),UDim2.new(1,0,0,210),31)
 local avatar = createInstance('ImageLabel', {
 	Parent = banner,
 	Name = 'ProfileAvatar',
 	BorderSizePixel = 0,
 	BackgroundTransparency = .4,
 	BackgroundColor3 = C.CARD,
 	Position = UDim2.fromOffset(12,150),
 	Size = UDim2.fromOffset(44,44),
 	ZIndex = 35,
 	Image = 'rbxthumb://type=AvatarHeadShot&id='.._nvL.lp.UserId..'&w=150&h=150',
 })
 createInstance('UICorner', { Parent = avatar, CornerRadius = UDim.new(1,0) })
 local greeting=text(banner,'Greeting','Welcome, '.._nvL.lp.DisplayName,22,Color3.new(1,1,1),
  UDim2.fromOffset(70,149),UDim2.new(1,-132,0,24))
 greeting.Font=Enum.Font.GothamBold;greeting.TextYAlignment=Enum.TextYAlignment.Top
 _G._nv_micro.gradientText(greeting)
 local identity=text(banner,'Identity','@'.._nvL.lp.Name,13,Color3.fromRGB(211,211,211),
  UDim2.fromOffset(70,175),UDim2.new(1,-132,0,16))
 identity.TextYAlignment=Enum.TextYAlignment.Top
 local tiles = createInstance('Frame', {
 	Parent = landing,
 	Name = 'HomeTiles',
 	BackgroundTransparency = 1,
 	BorderSizePixel = 0,
 	Position = UDim2.fromOffset(1,222),
 	Size = UDim2.new(1,-2,0,80),
 	ZIndex = 32,
 })
 local function action(name,subtitle,id,x,width,activate)
  local button = createInstance('TextButton', {
  	Parent = tiles,
  	Name = 'Tile_'..name,
  	Text = '',
  	AutoButtonColor = false,
  	Position = UDim2.new(x,x>0 and 5 or 0,0,0),
  	Size = UDim2.new(width,-5,1,0),
  	BorderSizePixel = 0,
  	ClipsDescendants = true,
  	ZIndex = 33,
  })
  _G._nv_pageSurface(button,false)
  button:FindFirstChildOfClass('UICorner').CornerRadius=UDim.new(0,16)
  local icon = createInstance('ImageLabel', {
  	Parent = button,
  	Name = 'Icon',
  	BackgroundTransparency = 1,
  	Icon = id,
  	ImageColor3 = Color3.new(1,1,1),
  	Position = UDim2.fromOffset(16,28),
  	Size = UDim2.fromOffset(24,24),
  	ZIndex = 35,
  })
  local title=text(button,'Title',name,17,C.TEXT,UDim2.fromOffset(52,16),UDim2.new(1,-64,0,24))
  title.Font=Enum.Font.GothamBold
  local sub=text(button,'Subtitle',subtitle,12,Color3.fromRGB(205,205,205),UDim2.fromOffset(52,45),UDim2.new(1,-64,0,18))
  local hoverTween
  local function hover(on)
   if hoverTween then hoverTween:Cancel() end
   hoverTween=tween(button,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=on and .92 or .965})
  end
  button.MouseEnter:Connect(function()hover(true)end)
  button.MouseLeave:Connect(function()hover(false)end)
  button.SelectionGained:Connect(function()hover(true)end)
  button.SelectionLost:Connect(function()hover(false)end)
  button.Activated:Connect(activate)
  return button,title,sub
 end
 local commands,commandTitle=action('Commands','Browse all commands','code',0,.6,function()_nvL.setActiveTab(2,false)end)
 commandTitle.Size=UDim2.new(1,-146,0,24)
 local commandBadge=text(commands,'CommandCount','',22,C.TEXT,UDim2.new(1,-82,0,16),UDim2.fromOffset(68,26))
 commandBadge.Font=Enum.Font.GothamBold;commandBadge.TextXAlignment=Enum.TextXAlignment.Right
 action('Discord','Prism Softworks','discord',.6,.4,function()
  local copy=type(setclipboard)=='function' and setclipboard or(type(toclipboard)=='function' and toclipboard)
  local ok=copy and pcall(copy,'https://discord.gg/prismsoftworks')
  _nvL.notify('Discord',ok and 'Invite copied to clipboard.' or 'Join at discord.gg/prismsoftworks',5)
 end)
 local function info(name,id,x,interactive)
  local item = createInstance(interactive and 'TextButton' or 'Frame', {
  	Parent = landing,
  	Name = 'Info_'..name,
  	BackgroundTransparency = 1,
  	BorderSizePixel = 0,
  	Position = UDim2.new(x,x>0 and 5 or 1,0,314),
  	Size = UDim2.new(.5,-6,0,30),
  	ZIndex = 33,
  })
  if interactive then item.Text='';item.AutoButtonColor=false;item.Activated:Connect(function()_nvL.setActiveTab(3,false)end) end
  local icon = createInstance('ImageLabel', {
  	Parent = item,
  	Name = 'Icon',
  	BackgroundTransparency = 1,
  	Icon = id,
  	ImageColor3 = C.SUB,
  	Position = UDim2.fromOffset(10,7),
  	Size = UDim2.fromOffset(16,16),
  	ZIndex = 35,
  })
  return text(item,'Value','',12,C.SUB,UDim2.fromOffset(34,0),UDim2.new(1,-44,1,0))
 end
 local serverInfo=info('Server','people',0,true)
 local executorInfo=info('Executor','docsearch',.5,false)
 local executorName='Unknown executor'
 do
  local detector=type(identifyexecutor)=='function' and identifyexecutor or(type(getexecutorname)=='function' and getexecutorname)
  if not detector and type(_genv)=='table' then
   detector=type(_genv.identifyexecutor)=='function' and _genv.identifyexecutor or(type(_genv.getexecutorname)=='function' and _genv.getexecutorname)
  end
  if detector then
   local ok,name=pcall(detector)
   if ok and type(name)=='string' and name:match('%S') then executorName=name:match('^%s*(.-)%s*$') end
  end
 end
 executorInfo.Text=executorName
 local function refresh()
  if not landing.Parent then return end
  local count=sg:GetAttribute('CommandCount')
  commandBadge.Text=type(count)=='number' and tostring(count) or ''
  serverInfo.Text=tostring(#players:GetPlayers())..' / '..tostring(players.MaxPlayers)..' players'
 end
 local countChanged=sg:GetAttributeChangedSignal('CommandCount'):Connect(refresh)
 local added=players.PlayerAdded:Connect(refresh)
 local removed=players.PlayerRemoving:Connect(function()task.defer(refresh)end)
 local visibilityChanged
 landing.Destroying:Connect(function()
  added:Disconnect();removed:Disconnect();countChanged:Disconnect()
  if visibilityChanged then visibilityChanged:Disconnect() end
 end)
 visibilityChanged=panel:GetPropertyChangedSignal('Visible'):Connect(function()if panel.Visible then refresh()end end)
 _G._nv_resetHomeLanding=function()landing.Visible=true;refresh()end
 refresh()
end
