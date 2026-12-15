return function(env, parent, label, initial, minimum, maximum, onChange, formatValue)
local createInstance = env.createInstance
 local cfg=_G._nv_cfg
 local cfgKey=cfg and cfg.key(parent,label)
 local userChange=onChange
 local original=initial
 if cfgKey then
  initial=math.clamp(tonumber(cfg.read(cfgKey,initial)) or initial,minimum,maximum)
  onChange=function(v)
   if userChange then userChange(v) end
   cfg.write(cfgKey,v)
  end
 end
 local value=math.clamp(math.round(initial),minimum,maximum)
 local card = createInstance('Frame', { Parent = parent, Name = label, Position = UDim2.fromOffset(16,6), Size = UDim2.new(1,-32,0,48), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 161 })
 local title = createInstance('TextLabel', {
 	Parent = card,
 	Name = 'Label',
 	BackgroundTransparency = 1,
 	Position = UDim2.fromOffset(4,4),
 	Size = UDim2.fromOffset(76,20),
 	Font = Enum.Font.GothamMedium,
 	TextSize = 13,
 	TextColor3 = Color3.fromRGB(235,235,235),
 	TextXAlignment = Enum.TextXAlignment.Left,
 	Text = label,
 	ZIndex = 162,
 })
 local info = createInstance('TextLabel', {
 	Parent = card,
 	Name = 'Value',
 	BackgroundTransparency = 1,
 	Position = UDim2.fromOffset(4,24),
 	Size = UDim2.fromOffset(76,16),
 	Font = Enum.Font.Gotham,
 	TextSize = 12,
 	TextColor3 = Color3.fromRGB(158,158,158),
 	TextXAlignment = Enum.TextXAlignment.Left,
 	ZIndex = 162,
 })
 local function render()
  info.Text=formatValue and formatValue(value) or tostring(value)
 end
 local engine=_G._nv_glassSlider({parent=card,position=UDim2.new(0,94,.5,0),width=UDim.new(1,-106),z=162,min=minimum,max=maximum,value=value,
  onChange=function(v)
   value=v
   render()
   if onChange then onChange(value) end
  end})
 local track,progress,thumb=engine.track,engine.fill,engine.thumb
 local function set(v,notifyChange)
  v=math.clamp(math.round(tonumber(v) or minimum),minimum,maximum)
  if v==value then return end
  value=v
  engine.set(v,true)
  render()
  if notifyChange and onChange then onChange(value)end
 end
 render()
 local handle={card=card,track=track,progress=progress,thumb=thumb,titleLbl=title,info=info,
  setValue=function(v,silent)
   set(v,false)
  end,
  isDragging=function()
   return engine.dragging()
  end}
 if cfgKey then
  cfg.bind(cfgKey,function(v)
   set(v,false)
   if userChange then userChange(value) end
   cfg.write(cfgKey,value)
  end)
  if value~=original and userChange then cfg.quiet(userChange,value) end
 end
 return handle
end
