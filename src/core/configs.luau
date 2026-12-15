return function(env)
local _nvL = env._nvL
local PATH="Yunk/configs.json"
 local MAX=12
 local SKIP={["RadarPanel/Radar"]=true,["FakelagPanel/Fakelag"]=true,["AimbotPanel/EspMode"]=true,["EspPanel/Hitboxes"]=true,["EspPanel/Tracers"]=true,["AimbotPanel/Tracers"]=true}
 local store={values={},list={},last=nil}
 pcall(function()
  if not (isfile and isfile(PATH)) then return end
  local ok,d=pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(PATH)) end)
  if not (ok and type(d)=="table") then return end
  store.values=type(d.values)=="table" and d.values or {}
  store.list=type(d.list)=="table" and d.list or {}
  store.last=type(d.last)=="string" and d.last or nil
 end)
 local pending=false
 local function save()
  if pending then return end
  pending=true
  task.delay(0.5,function()
   pending=false
   pcall(function()
    if not isfolder("Yunk") then makefolder("Yunk") end
    writefile(PATH,game:GetService("HttpService"):JSONEncode(store))
   end)
  end)
 end
 local bound,defaults={},{}
 local cfg={}
 function cfg.key(anchor,label)
  if typeof(anchor)~="Instance" or type(label)~="string" or label=="" then return nil end
  local p=anchor
  while p and not p:GetAttribute("_nvDesignW") do p=p.Parent end
  if not p then return nil end
  local key=p.Name.."/"..label
  if SKIP[key] then return nil end
  return key
 end
 function cfg.read(key,default)
  defaults[key]=default
  local v=store.values[key]
  if v==nil or type(v)~=type(default) then return default end
  return v
 end
 function cfg.write(key,value)
  if value==defaults[key] then store.values[key]=nil else store.values[key]=value end
  save()
 end
 function cfg.bind(key,setter) bound[key]=setter end
 function cfg.quiet(fn,...)
  local was=_G._nvQuietNotify
  _G._nvQuietNotify=true
  pcall(fn,...)
  _G._nvQuietNotify=was
 end
 local function applyAll(values)
  store.values={}
  for k,v in values do store.values[k]=v end
  for key,setter in bound do
   local v=store.values[key]
   if v==nil then v=defaults[key] end
   if v~=nil then cfg.quiet(setter,v) end
  end
  save()
 end
 local function clean(name) return (tostring(name or ""):match("^%s*(.-)%s*$")):sub(1,24) end
 local function find(name)
  local n=clean(name):lower()
  for i,e in store.list do if tostring(e.name):lower()==n then return i end end
  return nil
 end
 local function reserved(name) return clean(name):lower()=="default" end
 _G._nv_cfg=cfg
 _G._nv_configs={
  max=MAX,
  dateText=function(at) return type(at)=="number" and os.date("%b %d, %H:%M",at) or "" end,
  list=function() return store.list end,
  last=function() return store.last end,
  has=function(name) return find(name)~=nil end,
  reserved=reserved,
  save=function(name)
   name=clean(name)
   if name=="" or reserved(name) then return false end
   local snap={}
   for k,v in store.values do snap[k]=v end
   local entry={name=name,at=os.time(),values=snap}
   local i=find(name)
   if i then store.list[i]=entry
   elseif #store.list>=MAX then return false
   else table.insert(store.list,1,entry) end
   store.last=name
   save()
   if _nvL.notify then pcall(_nvL.notify,"Configs","Saved "..name,3) end
   return true
  end,
  apply=function(name)
   local i=find(name)
   if not i then return false end
   local entry=store.list[i]
   applyAll(type(entry.values)=="table" and entry.values or {})
   store.last=entry.name
   save()
   if _nvL.notify then pcall(_nvL.notify,"Configs","Loaded "..entry.name,3) end
   return true
  end,
  reset=function()
   applyAll({})
   store.last=nil
   save()
   if _nvL.notify then pcall(_nvL.notify,"Configs","Back to defaults",3) end
  end,
  remove=function(name)
   local i=find(name)
   if not i then return end
   local gone=table.remove(store.list,i)
   if store.last==gone.name then store.last=nil end
   save()
  end,
 }
end
