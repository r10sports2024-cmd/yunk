return function(env, panel, library, nowPlaying, header, subtitle, onOpen)
local C = env.C
local createInstance = env.createInstance
local tween = env.tween
 library.Parent=panel;library.Name='MusicLibrary';library.AnchorPoint=Vector2.zero
 library.Position=UDim2.fromScale(0,0)library.Size=UDim2.fromScale(1,1)
 library.BackgroundTransparency=1;library.BorderSizePixel=0;library.ZIndex=18;library.Visible=false
 for _,name in {'TitleBar','UtilitySurface','Wallpaper','WpOverlay','ResizeHandle','ResizeGrip'} do
  local node=library:FindFirstChild(name)if node then node:Destroy()end
 end
 for _,node in library:GetChildren() do
  if node:IsA('UIScale')or node:IsA('UIStroke')or node:IsA('UIGradient')then node:Destroy()end
 end
 local old=nowPlaying:FindFirstChild('OpenLibrary',true)if old then old:Destroy()end
 local WHITE=Color3.new(1,1,1)
 local fluent=_G._nv_fluentIcon or function()return''end
 local function pill(o)local c=o:FindFirstChildOfClass('UICorner')or createInstance('UICorner', { Parent = o })c.CornerRadius=UDim.new(1,0)end
 local sec=library:FindFirstChild('Mp3Sec')
 sec.Position=UDim2.fromOffset(2,78)sec.Size=UDim2.new(1,-4,1,-78)
 local sources=sec.SrcTabBar
 sources.Position=UDim2.fromOffset(10,0)sources.Size=UDim2.fromOffset(232,30)sources.BackgroundTransparency=1
 local srcStroke=sources:FindFirstChildOfClass('UIStroke')if srcStroke then srcStroke.Enabled=false end
 for _,child in sources:GetDescendants() do
  if child:IsA('Frame')and child.BackgroundTransparency<1 then child.BackgroundColor3=WHITE;child.BackgroundTransparency=.88;pill(child)end
  if child:IsA('TextButton')then child.Font=Enum.Font.GothamBold;child.TextSize=12 end
  if child:IsA('TextLabel')then child.Font=Enum.Font.GothamBold;child.TextSize=12 end
 end
 for _,name in {'ScSearchCard','PlHeaderCard'} do
  local field=sec[name]field.AnchorPoint=Vector2.new(1,0)field.Position=UDim2.new(1,-10,0,0)field.Size=UDim2.fromOffset(220,30)
  local input=field:FindFirstChildOfClass('TextBox')
  if input then _G._nv_pageSearch(field,input)end
  pill(field)
 end
 local list=sec.TrackList
 list.Position=UDim2.fromOffset(8,40)list.Size=UDim2.new(1,-16,1,-(40+70))
 sec.EmptyLbl.AnchorPoint=Vector2.zero;sec.EmptyLbl.Position=UDim2.fromOffset(22,60)
 sec.EmptyLbl.Size=UDim2.new(1,-44,0,64)sec.EmptyLbl.TextSize=12
 local function styleRow(row)
  if not row:IsA('TextButton')or row:GetAttribute('_nvRow')then return end
  row:SetAttribute('_nvRow',true)
  row.Size=UDim2.new(row.Size.X.Scale,row.Size.X.Offset,0,50)row.BackgroundColor3=WHITE
  local c=row:FindFirstChildOfClass('UICorner')or createInstance('UICorner', { Parent = row })c.CornerRadius=UDim.new(0,10)
  for _,child in row:GetChildren() do
   if child:IsA('TextLabel')and child.Position.X.Scale==0 and child.Position.X.Offset<54 then
    if child.Text:match('^%d+$')then
     child.Visible=false
    else
     local dx=54-child.Position.X.Offset
     if child.Size.Y.Scale>0 then
      child.Position=UDim2.new(0,54,child.Position.Y.Scale,child.Position.Y.Offset)
      child.Font=Enum.Font.GothamBold;child.TextSize=13
     else
      local isTitle=child.Position.Y.Offset<12
      child.Position=UDim2.fromOffset(54,isTitle and 9 or 27)
      child.Size=UDim2.new(child.Size.X.Scale,child.Size.X.Offset,0,isTitle and 18 or 14)
      child.Font=isTitle and Enum.Font.GothamBold or Enum.Font.GothamMedium;child.TextSize=isTitle and 13 or 11
     end
     child.Size=UDim2.new(child.Size.X.Scale,child.Size.X.Offset-dx,child.Size.Y.Scale,child.Size.Y.Offset)
    end
   end
  end
  local tile = createInstance('Frame', {
  	Parent = row,
  	Name = 'Cover',
  	BackgroundColor3 = Color3.fromRGB(44,44,48),
  	BorderSizePixel = 0,
  	AnchorPoint = Vector2.new(0,.5),
  	Position = UDim2.new(0,8,.5,0),
  	Size = UDim2.fromOffset(36,36),
  	ZIndex = row.ZIndex+1,
  })
  createInstance('UICorner', { Parent = tile, CornerRadius = UDim.new(0,8) })
  local note = createInstance('ImageLabel', {
  	Parent = tile,
  	BackgroundTransparency = 1,
  	ImageColor3 = WHITE,
  	ImageTransparency = .45,
  	AnchorPoint = Vector2.new(.5,.5),
  	Position = UDim2.fromScale(.5,.5),
  	Size = UDim2.fromOffset(16,16),
  	ZIndex = tile.ZIndex+1,
  })
  _G._nv_setIcon(note,'note')
  local idx=tonumber(row.Name:match('^Track_(%d+)$'))
  local art=idx and _G._nv_musicTrackArt and _G._nv_musicTrackArt(idx)
  if art then
   local img = createInstance('ImageLabel', { Parent = tile, BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), ScaleType = Enum.ScaleType.Crop, Image = art, ZIndex = tile.ZIndex+2 })
   createInstance('UICorner', { Parent = img, CornerRadius = UDim.new(0,8) })
  end
 end
 for _,row in list:GetChildren() do styleRow(row)end
 list.ChildAdded:Connect(function(row)task.defer(styleRow,row)end)
 local player=sec.Mp3Player
 player.AnchorPoint=Vector2.new(0,1)player.Position=UDim2.new(0,8,1,-8)player.Size=UDim2.new(1,-16,0,56)
 player.BackgroundColor3=Color3.fromRGB(34,34,38)player.BackgroundTransparency=.04;player.ClipsDescendants=false
 local round=player:FindFirstChildOfClass('UICorner')or createInstance('UICorner', { Parent = player })round.CornerRadius=UDim.new(0,16)
 local edge=player:FindFirstChildOfClass('UIStroke')or createInstance('UIStroke', { Parent = player })
 edge.Color=WHITE;edge.Transparency=.9;edge.Thickness=1;edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 local cover=player:FindFirstChild('LibraryArt')or createInstance('ImageLabel', { Parent = player })
 cover.Name='LibraryArt';cover.BackgroundColor3=Color3.fromRGB(44,44,48)cover.BackgroundTransparency=0;cover.BorderSizePixel=0
 cover.AnchorPoint=Vector2.new(0,.5)cover.Position=UDim2.new(0,8,.5,0)cover.Size=UDim2.fromOffset(40,40)cover.ScaleType=Enum.ScaleType.Crop;cover.ZIndex=player.ZIndex+1
 local coverCorner=cover:FindFirstChildOfClass('UICorner')or createInstance('UICorner', { Parent = cover })coverCorner.CornerRadius=UDim.new(0,9)
 local source=nowPlaying:FindFirstChild('AlbumArt',true)
 if source then
  local function mirror()cover.Image=source.Image;cover.ImageColor3=source.ImageColor3;cover.ImageTransparency=source.ImageTransparency end
  source:GetPropertyChangedSignal('Image'):Connect(mirror)source:GetPropertyChangedSignal('ImageColor3'):Connect(mirror)mirror()
 end
 local function keepIcon(button,name)
  if fluent(name)==''then return end
  _G._nv_setIcon(button,name)
  local sheet=button.Image
  button:GetPropertyChangedSignal('Image'):Connect(function()
   if button.Image==sheet and button:GetAttribute('NvIcon')==name then return end
   _G._nv_setIcon(button,name)
   if button.Image~=''then sheet=button.Image end
  end)
 end
 for _,child in player:GetChildren() do
  if child:IsA('TextLabel')then
   local y=child.Position.Y.Offset
   if y==10 then
    child.AnchorPoint=Vector2.zero;child.Position=UDim2.fromOffset(58,10)child.Size=UDim2.fromOffset(168,18)
    child.TextSize=13;child.TextXAlignment=Enum.TextXAlignment.Left;child.TextWrapped=false;child.TextTruncate=Enum.TextTruncate.AtEnd
   elseif y==32 then
    child.AnchorPoint=Vector2.zero;child.Position=UDim2.fromOffset(58,29)child.Size=UDim2.fromOffset(168,14)
    child.TextSize=11;child.TextXAlignment=Enum.TextXAlignment.Left;child.TextTruncate=Enum.TextTruncate.AtEnd
   else child.Visible=false end
  elseif child:IsA('ImageButton')then
   local x=child.Position.X.Offset
   child.AnchorPoint=Vector2.new(.5,.5)
   if x==0 then
    child.Position=UDim2.new(1,-86,.5,0)child.Size=UDim2.fromOffset(28,28)
   elseif x<-65 then child.Position=UDim2.new(1,-152,.5,0)child.Size=UDim2.fromOffset(16,16)keepIcon(child,'shuffle')
   elseif x<0 then child.Position=UDim2.new(1,-120,.5,0)child.Size=UDim2.fromOffset(20,20)keepIcon(child,'previous')
   elseif x<=65 then child.Position=UDim2.new(1,-52,.5,0)child.Size=UDim2.fromOffset(20,20)keepIcon(child,'next')
   else child.Position=UDim2.new(1,-22,.5,0)child.Size=UDim2.fromOffset(16,16)end
   if _G._nv_pressable then _G._nv_pressable(child,.86)end
  end
 end
 player.TrackSlider.AnchorPoint=Vector2.new(0,.5)player.TrackSlider.Position=UDim2.new(0,236,.5,0)player.TrackSlider.Size=UDim2.new(1,-(236+176),0,24)
 local volume=library.Mp3SliderPanel;volume.Visible=false
 if header then
  local title=header:FindFirstChild('Title')
  if title then title.Position=UDim2.fromOffset(14,9)title.Size=UDim2.new(1,-200,0,28)title.TextSize=23 end
 end
 if subtitle then
  subtitle.Position=UDim2.fromOffset(14,39)subtitle.Size=UDim2.new(1,-200,0,18)subtitle.TextSize=12;subtitle.TextColor3=C.SUB
 end
 local switch = createInstance('TextButton', {
 	Parent = panel,
 	Name = 'LibraryButton',
 	AnchorPoint = Vector2.new(1,0),
 	Position = UDim2.new(1,-12,0,16),
 	Size = UDim2.fromOffset(0,28),
 	AutomaticSize = Enum.AutomaticSize.X,
 	Text = '',
 	AutoButtonColor = false,
 	BackgroundColor3 = WHITE,
 	BackgroundTransparency = .92,
 	BorderSizePixel = 0,
 	ZIndex = 40,
 })
 pill(switch)
 local switchPad = createInstance('UIPadding', { Parent = switch, PaddingLeft = UDim.new(0,12), PaddingRight = UDim.new(0,13) })
 local switchFlow = createInstance('UIListLayout', {
 	Parent = switch,
 	FillDirection = Enum.FillDirection.Horizontal,
 	VerticalAlignment = Enum.VerticalAlignment.Center,
 	SortOrder = Enum.SortOrder.LayoutOrder,
 	Padding = UDim.new(0,6),
 })
 local icon = createInstance('ImageLabel', { Parent = switch, Name = 'Icon', BackgroundTransparency = 1, Size = UDim2.fromOffset(14,14), ImageColor3 = C.TEXT, LayoutOrder = 1, ZIndex = 41 })
 local label = createInstance('TextLabel', {
 	Parent = switch,
 	Name = 'Label',
 	BackgroundTransparency = 1,
 	Size = UDim2.new(0,0,1,0),
 	AutomaticSize = Enum.AutomaticSize.X,
 	Font = Enum.Font.GothamBold,
 	TextSize = 12,
 	TextColor3 = C.TEXT,
 	LayoutOrder = 2,
 	ZIndex = 41,
 })
 if _G._nv_pressable then _G._nv_pressable(switch,.94)end
 switch.MouseEnter:Connect(function()tween(switch,TweenInfo.new(.12),{BackgroundTransparency=.86})end)
 switch.MouseLeave:Connect(function()tween(switch,TweenInfo.new(.18),{BackgroundTransparency=.92})end)
 local open=false
 local function setOpen(value)
  local was=open
  open=value==true;library.Visible=open;nowPlaying.Visible=not open
  switch:SetAttribute('Selected',open)
  label.Text=open and 'Now playing'or 'Library'
  local key=open and 'record'or 'library';_G._nv_setIcon(icon,key)icon.Visible=fluent(key)~=''
  if subtitle then subtitle.Text=open and 'Your library' or 'Now playing' end
  panel:SetAttribute('MusicLibraryOpen',open)_G._nv_mp3PlayerOpen=open
  if was~=open and _G._nv_cascade then pcall(_G._nv_cascade,open and sec or nowPlaying,{step=.03})end
 end
 switch.Activated:Connect(function()
  if not open and onOpen then onOpen()else setOpen(not open)end
 end)
 setOpen(false)
 return {setOpen=setOpen,button=switch}
end
