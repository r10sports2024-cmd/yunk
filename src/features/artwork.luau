return function(env)
local _genv = env._genv
local createInstance = env.createInstance
local sg = env.sg
local config = type(_genv.YunkArtwork) == "table" and _genv.YunkArtwork or {}
 if config.Home == nil or tostring(config.Home)=="89236563974501" then config.Home = "85244670418453" end
 if config.Commands == nil then config.Commands = "120223375054209" end
 if config.Players == nil then config.Players = "114083460578812" end
 if config.Scripts == nil or tostring(config.Scripts)=="135455094990784" then config.Scripts = "136676339842489" end
 if config.Music == nil then config.Music = "128097812233685" end
 if config.Plus == nil then config.Plus = "127643409918546" end
 if config.Settings == nil then config.Settings = "134506767373593" end
 _genv.YunkArtwork = config
 local cache = {}
 local function resolve(source)
  if type(source) ~= "string" and type(source) ~= "number" then return nil end
  source = tostring(source):match("^%s*(.-)%s*$")
  if source == "" then return nil end
  local id = source:match("^%d+$") or source:match("^rbxassetid://(%d+)$")
  if id then return "rbxassetid://" .. id end
  if not source:match("^https://") then return nil end
  if cache[source] then return cache[source] end
  local asset = _genv.getcustomasset or getcustomasset
  local write = _genv.writefile or writefile
  local exists = _genv.isfile or isfile
  local mkdir = _genv.makefolder or makefolder
  if type(asset) ~= "function" or type(write) ~= "function" or type(exists) ~= "function" then return nil end
  local hash = 5381
  for i = 1, #source do hash = (hash * 33 + source:byte(i)) % 4294967296 end
  local prefix = "Yunk/artwork_" .. string.format("%08x", hash)
  for _, ext in {"png", "jpg", "webp"} do
   local path = prefix .. "." .. ext
   if exists(path) then cache[source] = asset(path) return cache[source] end
  end
  local body = game:HttpGet(source)
  if type(body) ~= "string" or #body > 16 * 1024 * 1024 then return nil end
  local ext = body:sub(1,8) == "\137PNG\r\n\26\n" and "png"
   or body:sub(1,3) == "\255\216\255" and "jpg"
   or body:sub(1,4) == "RIFF" and body:sub(9,12) == "WEBP" and "webp"
  if not ext then return nil end
  if type(mkdir) == "function" then pcall(mkdir, "Yunk") end
  local path = prefix .. "." .. ext
  write(path, body)
  cache[source] = asset(path)
  return cache[source]
 end
 local entries={}
 local retained = createInstance("Folder", { Parent = sg, Name = "ArtworkCache" })
 local stopped=false
 sg.Destroying:Connect(function()
  stopped=true
  for _,entry in entries do
   entry.listeners={}
   if entry.connection then entry.connection:Disconnect()end
  end
 end)
 local function publish(entry)
  if stopped then return end
  entry.probe:SetAttribute("ArtworkState",entry.state)
  for _,listener in entry.listeners do listener(entry)end
 end
 local startLoad
 startLoad=function(entry)
  if stopped or entry.pending or entry.state=="Loaded" then return end
  entry.pending=true;entry.attempts+=1;entry.state="Loading";publish(entry)
  task.spawn(function()
   if stopped then return end
   local ok,asset=pcall(resolve,entry.source)
   if stopped then return end
   if ok and asset then
    entry.asset=asset;entry.probe.Image=asset;publish(entry)
    local fetched=false
    local success=pcall(function()
     game:GetService("ContentProvider"):PreloadAsync({asset},function(_,status)
      if status==Enum.AssetFetchStatus.Success then fetched=true end
     end)
    end)
    if stopped then return end
    entry.state=(entry.probe.IsLoaded or entry.state=="Loaded" or(success and fetched)) and "Loaded" or "Unavailable"
   else entry.state="Unavailable"end
   entry.pending=false
   if entry.state=="Unavailable"then entry.retryAfter=os.clock()+15 end
   publish(entry)
   if entry.state~="Loaded" and entry.attempts<3 then
    task.delay(entry.attempts*2,function()startLoad(entry)end)
   end
  end)
 end
 local function request(source)
  if source==nil or tostring(source):match("^%s*$")then return nil end
  local key=tostring(source):match("^%s*(.-)%s*$")
  local id=key:match("^%d+$")or key:match("^rbxassetid://(%d+)$")
  if id then key="rbxassetid://"..id end
  local entry=entries[key]
  if not entry then
   local probe = createInstance("ImageLabel", { Parent = retained, Name = "PreloadedArtwork", Visible = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(1,1) })
   local id=key:match("^%d+$")or key:match("^rbxassetid://(%d+)$")
   entry={source=key,asset=id and("rbxassetid://"..id)or nil,state="Loading",probe=probe,listeners={},attempts=0}
   entries[key]=entry
   if entry.asset then probe.Image=entry.asset end
   entry.connection=probe:GetPropertyChangedSignal("IsLoaded"):Connect(function()
    if not stopped and probe.IsLoaded then entry.state="Loaded";publish(entry)end
   end)
   startLoad(entry)
  elseif entry.state=="Unavailable"and not entry.pending and os.clock()>=(entry.retryAfter or 0)then
   entry.attempts=0;startLoad(entry)
  end
  return entry
 end
 for _,key in {"Home","Commands","Players","Scripts","Music","Plus","Settings"} do request(config[key])end
 function _G._nv_mountArtwork(parent, key, position, size, z, tint)
  local banner = createInstance("Frame", {
  	Parent = parent,
  	Name = key .. "Banner",
  	Position = position,
  	Size = size,
  	ZIndex = z,
  	BorderSizePixel = 0,
  	ClipsDescendants = true,
  	BackgroundColor3 = Color3.new(1,1,1),
  })
  banner:SetAttribute("ArtworkState", "Fallback")
  createInstance("UICorner", { Parent = banner, CornerRadius = UDim.new(0,18) })
  local base = createInstance("UIGradient", { Parent = banner, Rotation = 25, Color = ColorSequence.new(tint or Color3.fromRGB(32,41,56),Color3.fromRGB(15,17,22)) })
  local image = createInstance("ImageLabel", {
  	Parent = banner,
  	Name = "Artwork",
  	BackgroundTransparency = 1,
  	Size = UDim2.fromScale(1,1),
  	ScaleType = Enum.ScaleType.Crop,
  	ImageColor3 = Color3.new(1,1,1),
  	ImageTransparency = 0,
  	ZIndex = z+1,
  })
  createInstance("UICorner", { Parent = image, CornerRadius = UDim.new(0,18) })
  local home = key=="Home"
  local atmospheric = not home
  if atmospheric then
   banner.BackgroundTransparency=1
   image.ImageTransparency=.28
   base.Rotation=90
   base.Color=ColorSequence.new(Color3.fromRGB(24,24,24),Color3.fromRGB(20,20,20))
   local edgeFade = createInstance("UIGradient", {
   	Parent = image,
   	Name = "ArtworkEdgeFade",
   	Rotation = 90,
   	Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.25,.04),
    NumberSequenceKeypoint.new(.46,.28),NumberSequenceKeypoint.new(.64,.6),
    NumberSequenceKeypoint.new(.80,.86),NumberSequenceKeypoint.new(.92,.97),NumberSequenceKeypoint.new(1,1),
   }),
   })
  end
  local artworkSurface, visibilityConnection
  local owner=parent.Name=="HomeLanding" and parent.Parent or parent
  local area=owner.Parent
  local shell=area and area.Name=="ContentArea" and area.Parent
  if shell and shell.Name=="ContentPanel" then
   artworkSurface = createInstance("Frame", {
   	Parent = shell,
   	Name = key.."HeaderArtwork",
   	BackgroundTransparency = 1,
   	BorderSizePixel = 0,
   	ClipsDescendants = true,
   	Size = UDim2.new(1,0,0,home and 270 or 212),
   	ZIndex = 13,
   })
   createInstance("UICorner", { Parent = artworkSurface, CornerRadius = UDim.new(0,26) })
   image.Parent=artworkSurface;image.ZIndex=13
   image:FindFirstChildOfClass("UICorner"):Destroy()
   if home then
    banner.BackgroundTransparency=1
    image.ImageTransparency=.06
    local homeFade = createInstance("UIGradient", {
    	Parent = image,
    	Name = "ArtworkEdgeFade",
    	Rotation = 90,
    	Transparency = NumberSequence.new({
     NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,0),
     NumberSequenceKeypoint.new(.72,.25),NumberSequenceKeypoint.new(.88,.7),NumberSequenceKeypoint.new(1,1),
    }),
    })
   end
   local function syncVisible()artworkSurface.Visible=owner.Visible end
   syncVisible()visibilityConnection=owner:GetPropertyChangedSignal("Visible"):Connect(syncVisible)
  end
  local scrim = createInstance("Frame", {
  	Parent = banner,
  	Name = "TextScrim",
  	BackgroundColor3 = Color3.fromRGB(12,12,12),
  	BackgroundTransparency = (atmospheric or artworkSurface) and 1 or 0,
  	Size = UDim2.fromScale(1,1),
  	BorderSizePixel = 0,
  	ZIndex = z+2,
  })
  createInstance("UICorner", { Parent = scrim, CornerRadius = UDim.new(0,18) })
  local fade = createInstance("UIGradient", {
  	Parent = scrim,
  	Rotation = 90,
  	Transparency = NumberSequence.new({
   NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.48,1),
   NumberSequenceKeypoint.new(.72,.65),NumberSequenceKeypoint.new(1,.08),
  }),
  })
  local entry=request(config[key])
  local subscription={}
  local assignedAsset
  local function sync(entry)
   if not banner.Parent then return end
   if entry.asset and entry.asset~=assignedAsset then
    if not assignedAsset or image.Image==assignedAsset then image.Image=entry.asset end
    assignedAsset=entry.asset
   end
   banner:SetAttribute("ArtworkState",image.IsLoaded and "Loaded" or entry.state)
  end
  local loadedConnection=image:GetPropertyChangedSignal("IsLoaded"):Connect(function()
   if banner.Parent and image.IsLoaded then banner:SetAttribute("ArtworkState","Loaded")end
  end)
  if entry then entry.listeners[subscription]=sync;sync(entry)end
  banner.Destroying:Connect(function()
   if entry then entry.listeners[subscription]=nil end
   loadedConnection:Disconnect()
   if visibilityConnection then visibilityConnection:Disconnect()end
   if artworkSurface then artworkSurface:Destroy()end
  end)
  return banner
 end
end
