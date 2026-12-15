return function(env, state, panel)
local C = env.C
local _nvL = env._nvL
local createInstance = env.createInstance
local tween = env.tween
local userInputService = env.userInputService
 local R={S=state,P=panel,onShow={},eqs=setmetatable({},{__mode='k'})}
 R.W,R.H=412,460
 panel.Size=UDim2.fromOffset(R.W,R.H)panel:SetAttribute('ContentRevision','Reanimate 7')
 panel:SetAttribute('_nvDesignW',R.W);panel:SetAttribute('_nvDesignH',R.H)
 R.WHITE,R.PAPER,R.INK=Color3.new(1,1,1),Color3.fromRGB(242,242,244),Color3.fromRGB(18,18,20)
 R.SUBTLE,R.HINT,R.OFF=Color3.fromRGB(150,150,156),Color3.fromRGB(118,118,124),Color3.fromRGB(58,58,62)
 R.TILE=Color3.fromRGB(44,44,47)
 R.TINT={
  blue={Color3.fromRGB(13,40,51),Color3.fromRGB(64,186,255)},
  purple={Color3.fromRGB(38,28,62),Color3.fromRGB(168,120,255)},
  teal={Color3.fromRGB(14,46,40),Color3.fromRGB(56,224,186)},
  orange={Color3.fromRGB(62,36,16),Color3.fromRGB(255,150,50)},
  red={Color3.fromRGB(62,20,24),Color3.fromRGB(255,96,96)},
  yellow={Color3.fromRGB(56,46,12),Color3.fromRGB(245,197,66)},
 }
 R.QUICK=TweenInfo.new(.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
 R.SETTLE=TweenInfo.new(.34,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
 R.FAST=TweenInfo.new(.14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
 R.Z=152
 R.EDGE=12
 R.RAIL_X,R.RAIL_W=R.EDGE,52
 R.CONTENT_X=R.RAIL_X+R.RAIL_W+10
 R.BODY_Y=60
 R.BAR_H=80
 R.SLOTS={
  {'idle','Idle','person','Plays while you stand still',R.TINT.blue},
  {'walk','Walk','walk','Plays while you move',R.TINT.teal},
  {'jump','Jump','chevronup','Plays while you are in the air',R.TINT.orange},
 }

 do (function()
  R.textService=game:GetService('TextService')
  function R.round(o,r)
   local c=o:FindFirstChildOfClass('UICorner')or createInstance('UICorner', { Parent = o })
   c.CornerRadius=r and UDim.new(0,r)or UDim.new(1,0)
   return c
  end
  function R.frame(parent,name,z)
   local f = createInstance('Frame', {
     Parent = parent,
     Name = name or 'Frame',
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     ZIndex = z or R.Z,
   })
   return f
  end
  function R.text(parent,value,font,size,color,z,align)
   local l = createInstance('TextLabel', {
     Parent = parent,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Font = font,
     TextSize = size,
     TextColor3 = color,
     Text = value,
     TextXAlignment = align or Enum.TextXAlignment.Left,
     TextTruncate = Enum.TextTruncate.AtEnd,
     ZIndex = z or R.Z+2,
   })
   return l
  end
  function R.bold(parent,value,size,z,align)return R.text(parent,value,Enum.Font.GothamBold,size or 13,C.TEXT,z,align)end
  function R.note(parent,value,size,z,align)return R.text(parent,value,Enum.Font.GothamMedium,size or 11,R.SUBTLE,z,align)end
  function R.glyph(img,name)
   if img:GetAttribute('Glyph')==name then return end
   img:SetAttribute('Glyph',name)
   pcall(_G._nv_setIcon,img,name=='record'and'video'or name)
  end
  function R.icon(parent,name,size,color,z)
   local i = createInstance('ImageLabel', {
     Parent = parent,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.fromOffset(size,size),
     ImageColor3 = color or R.SUBTLE,
     ScaleType = Enum.ScaleType.Fit,
     ZIndex = z or R.Z+3,
   })
   R.glyph(i,name)
   return i
  end
  function R.center(o)o.AnchorPoint=Vector2.new(.5,.5);o.Position=UDim2.fromScale(.5,.5);return o end
  function R.measure(s,size)
   local ok,v=pcall(function()return R.textService:GetTextSize(s,size,Enum.Font.GothamBold,Vector2.new(1000,100)).X end)
   return ok and v or #s*7
  end
  function R.soft(parent,radius,tint,z,noPress)
   local kit=_G._nv_kit
   if kit and kit.softButton then
    local d=(radius or 16)*2
    local b=kit.softButton(parent,0,0,d,d,nil,tint,radius or 16,noPress)
    b.ZIndex=z or R.Z+1
    local lift=b:FindFirstChild('Lift');if lift then lift.ZIndex=b.ZIndex+1 end
    local g=b:FindFirstChildOfClass('UIGradient');if g then g.Name='Soft'end
    return b
   end
   local b = createInstance('TextButton', {
     Parent = parent,
     Text = '',
     AutoButtonColor = false,
     BorderSizePixel = 0,
     ZIndex = z or R.Z+1,
     BackgroundColor3 = R.WHITE,
   })
   R.round(b,radius)
   local g = createInstance('UIGradient', {
     Parent = b,
     Name = 'Soft',
     Rotation = 90,
     Color = ColorSequence.new(Color3.fromRGB(46,46,49),Color3.fromRGB(32,32,35)),
   })
   if tint then b.BackgroundColor3=tint;g.Enabled=false end
   local rim = createInstance('UIStroke', {
     Parent = b,
     ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
     Color = R.WHITE,
     Thickness = 1,
   })
   if not tint and _G._nv_tone then pcall(_G._nv_tone,g,rim) end
   pcall(function()rim.BorderStrokePosition=Enum.BorderStrokePosition.Inner end)
   local rl = createInstance('UIGradient', {
     Parent = rim,
     Rotation = 90,
     Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,.86),NumberSequenceKeypoint.new(.4,.96),NumberSequenceKeypoint.new(1,.97)}),
   })
   local lift=R.frame(b,'Lift',b.ZIndex+1);lift.Size=UDim2.fromScale(1,1);lift.BackgroundColor3=R.WHITE
   R.round(lift,radius)
   b.MouseEnter:Connect(function()tween(lift,TweenInfo.new(.18),{BackgroundTransparency=.95})end)
   b.MouseLeave:Connect(function()tween(lift,TweenInfo.new(.18),{BackgroundTransparency=1})end)
   if noPress then
    b:SetAttribute('NoPress',true)
   elseif _G._nv_pressable then
    pcall(_G._nv_pressable,b,.95)
   end
   return b
  end
  R.TAP_DOWN=TweenInfo.new(.1,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
  R.TAP_UP=TweenInfo.new(.28,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
  R.TAP_SPRING=TweenInfo.new(.46,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
  function R.tap(b,rest,pressed)
   local lift=b:FindFirstChild('Lift')
   local over,down=false,false
   local function settle()
    if lift then tween(lift,R.TAP_UP,{BackgroundTransparency=over and .95 or 1})end
    if rest then tween(b,R.TAP_SPRING,{Size=rest})end
   end
   b.MouseEnter:Connect(function()over=true end)
   b.MouseLeave:Connect(function()over,down=false,false;settle()end)
   b.MouseButton1Down:Connect(function()
    down=true
    if lift then tween(lift,R.TAP_DOWN,{BackgroundTransparency=.88})end
    if pressed then tween(b,R.TAP_DOWN,{Size=pressed})end
   end)
   b.MouseButton1Up:Connect(function()
    if not down then return end
    down=false
    settle()
   end)
  end
  function R.paintSoft(b,on,label,icon)
   local g=b:FindFirstChild('Soft')
   b.BackgroundColor3=on and R.PAPER or R.WHITE
   if g then g.Enabled=not on end
   if label then label.TextColor3=on and R.INK or C.TEXT end
   if icon then icon.ImageColor3=on and R.INK or C.TEXT end
  end
  function R.rim(o,top,mid,low)
   local rim=createInstance('UIStroke',{Parent=o,Name='Rim',ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=R.WHITE,Thickness=1})
   pcall(function()rim.BorderStrokePosition=Enum.BorderStrokePosition.Inner end)
   createInstance('UIGradient',{Parent=rim,Rotation=90,
    Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,top or .84),NumberSequenceKeypoint.new(.5,mid or .95),NumberSequenceKeypoint.new(1,low or .9)})})
   return rim
  end
  function R.group(parent,z)
   local g=R.frame(parent,'Group',z or R.Z)
   g.BackgroundColor3=R.WHITE;g.BackgroundTransparency=.955
   R.round(g,20)
   R.rim(g)
   return g
  end
  function R.accent()
   local ok,c=pcall(function()return _G._nv_switchAccent()end)
   return(ok and typeof(c)=='Color3')and c or R.WHITE
  end
  function R.wash(card,radius)
   local w=R.frame(card,'Wash',card.ZIndex);w.Size=UDim2.fromScale(1,1);w.BackgroundColor3=R.WHITE;w.BackgroundTransparency=1
   w:SetAttribute('NvNoTone',true);R.round(w,radius)
   createInstance('UIGradient',{Parent=w,Rotation=0,
    Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.55,.75),NumberSequenceKeypoint.new(1,1)})})
   return w
  end
  function R.paintWash(w,on,peak)
   local a=R.accent()
   local h,s=a:ToHSV()
   local k=math.clamp(s*1.6,0,1)
   local goal={BackgroundColor3=Color3.fromHSV(h,math.min(s,.75),1),BackgroundTransparency=on and 1-(peak or .16)*math.max(k,.35)or 1}
   tween(w,R.SETTLE,goal)
  end
  function R.rule(parent,y,x,z)
   local l=R.frame(parent,'Rule',z or R.Z+1)
   l.BackgroundColor3=R.WHITE;l.BackgroundTransparency=.94
   l.Position=UDim2.new(0,x,0,y);l.Size=UDim2.new(1,-x-12,0,1)
   return l
  end
  function R.caption(parent,value,y)
   local c=R.note(parent,value,11,R.Z+3);c.Position=UDim2.fromOffset(16,y);c.Size=UDim2.new(1,-32,0,14)
   return c
  end
  function R.glassTile(tile,radius)
   tile.BackgroundTransparency=0;tile.BackgroundColor3=Color3.fromRGB(40,40,43)
   createInstance('UIGradient',{Parent=tile,Name='Body',Rotation=90,
    Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(214,214,218))})
   local lit=R.frame(tile,'Lit',tile.ZIndex);lit.Size=UDim2.fromScale(1,1);lit.BackgroundColor3=R.WHITE;lit.BackgroundTransparency=1
   lit:SetAttribute('NvNoTone',true);R.round(lit,radius or 12)
   R.rim(tile,.8,.92,.82)
   pcall(function()
    createInstance('UIShadow',{Parent=tile,Name='TileGlow',Color=R.WHITE,BlurRadius=UDim.new(0,10),Offset=UDim2.fromOffset(0,1),Transparency=1,ZIndex=-1})
   end)
  end
  function R.lightTile(tile,on,instant)
   if not tile then return end
   on=on and true or false
   local a=R.accent()
   local lit,ic,glow=tile:FindFirstChild('Lit'),tile:FindFirstChild('Glyph'),tile:FindFirstChild('TileGlow')
   local same=tile:GetAttribute('Lit')==on and tile:GetAttribute('LitColor')==a:ToHex()
   if same then return end
   tile:SetAttribute('Lit',on);tile:SetAttribute('LitColor',a:ToHex())
   local function go(o,goal)if not o then return end;if instant then for k,v in goal do o[k]=v end else tween(o,R.QUICK,goal)end end
   go(lit,{BackgroundColor3=a,BackgroundTransparency=on and .74 or 1})
   go(ic,{ImageColor3=on and R.WHITE or C.TEXT})
   go(glow,{Color=a,Transparency=on and .9 or 1})
  end
  function R.head(parent,iconName,tint,title,sub,reserve)
   local tile=R.frame(parent,'Tile',R.Z+4);R.glassTile(tile,8)
   tile.Position=UDim2.fromOffset(16,12);tile.Size=UDim2.fromOffset(36,36);R.round(tile,8)
   local ic=R.center(R.icon(tile,iconName,17,C.TEXT,R.Z+5));ic.Name='Glyph'
   local t=R.bold(parent,title,13,R.Z+4);t.Position=UDim2.fromOffset(62,13);t.Size=UDim2.new(1,-62-reserve,0,16)
   local s=R.note(parent,sub,11,R.Z+4);s.Position=UDim2.fromOffset(62,31);s.Size=UDim2.new(1,-62-reserve,0,14)
   return tile,t,s,ic
  end
  function R.switch(parent,z)
   local paint,track=_G._nv_switch(parent,false,{clickable=true,z=z or R.Z+3})
   local cur
   local function set(on)
    on=on and true or false
    if cur==on then return end
    local first=cur==nil
    cur=on
    paint(on,not first)
   end
   set(false)
   return set,track
  end
  R.KEY_SHORT={RightAlt='RAlt',LeftAlt='LAlt',RightControl='RCtrl',LeftControl='LCtrl',RightShift='RShift',LeftShift='LShift',Return='Enter'}
  function R.short(k)
   if not k or k==''or k=='None'then return 'None'end
   if k:find('+',1,true)and _G._nv_keyLabel then return _G._nv_keyLabel(k)end
   return R.KEY_SHORT[k]or(#k<=6 and k or k:sub(1,5)..'.')
  end
  function R.keyPill(parent,z)
   local b=R.soft(parent,14,nil,z,true)
   b.Name='KeyPill';b.AnchorPoint=Vector2.new(1,.5);b.Size=UDim2.fromOffset(64,28)
   local paper=R.frame(b,'Paper',b.ZIndex+1);paper.Size=UDim2.fromScale(1,1)
   paper.BackgroundColor3=R.PAPER;paper.BackgroundTransparency=1;R.round(paper,14)
   local ic=R.icon(b,'keyboard',12,C.TEXT,b.ZIndex+2);ic.AnchorPoint=Vector2.new(0,.5);ic.Position=UDim2.new(0,11,.5,0)
   local l=R.bold(b,'None',11,b.ZIndex+2);l.Position=UDim2.fromOffset(28,0);l.Size=UDim2.new(1,-36,1,0)
   R.tap(b)
   local api={button=b,label=l,icon=ic}
   function api.set(value,listening)
    l.Text=value
    local size=UDim2.fromOffset(math.clamp(R.measure(value,11)+40,56,140),28)
    local col=listening and R.INK or C.TEXT
    local fill=listening and 0 or 1
    if not api.painted then
     api.painted=true
     b.Size,paper.BackgroundTransparency,l.TextColor3,ic.ImageColor3=size,fill,col,col
     return
    end
    tween(b,R.SETTLE,{Size=size})
    tween(paper,R.QUICK,{BackgroundTransparency=fill})
    tween(l,R.QUICK,{TextColor3=col})
    tween(ic,R.QUICK,{ImageColor3=col})
   end
   return api
  end
  function R.keyChip(parent,z,bind)
   local b=R.soft(parent,13,nil,z,true)
   b.Name='KeyChip';b.AnchorPoint=Vector2.new(1,.5);b.Size=UDim2.fromOffset(26,26);b.ClipsDescendants=true
   local paper=R.frame(b,'Paper',b.ZIndex+1);paper.Size=UDim2.fromScale(1,1)
   paper.BackgroundColor3=R.PAPER;paper.BackgroundTransparency=1;R.round(paper,13)
   local ic=R.icon(b,'keyboard',12,R.SUBTLE,b.ZIndex+2);ic.AnchorPoint=Vector2.new(.5,.5);ic.Position=UDim2.new(0,13,.5,0)
   local l=R.bold(b,'',11,b.ZIndex+2);l.Position=UDim2.fromOffset(25,0);l.Size=UDim2.new(1,-31,1,0)
   R.tap(b)
   local chip={button=b,label=l,icon=ic,hover=false}
   function chip.paint()
    local L=R.listening
    local listening=L~=nil and L.bind==bind
    local key=state.playBinds and state.playBinds[bind]
    local bound=key~=nil and key~=''and key~='None'
    local text=(listening and'Press a key')or(bound and R.short(key))or(chip.hover and'Set key')or''
    local sig=text..(listening and'1'or'0')..(bound and'1'or'0')
    if sig==chip.sig then return end
    chip.sig=sig
    local size=UDim2.fromOffset(text==''and 26 or math.clamp(R.measure(text,11)+36,46,140),26)
    local col=(listening and R.INK)or(bound and C.TEXT)or R.SUBTLE
    l.Text=text
    chip.width=size.X.Offset
    if chip.onWidth then chip.onWidth(chip.width)end
    if not chip.painted then
     chip.painted=true
     b.Size,paper.BackgroundTransparency,l.TextColor3,ic.ImageColor3=size,listening and 0 or 1,col,col
     return
    end
    tween(b,R.SETTLE,{Size=size})
    tween(paper,R.QUICK,{BackgroundTransparency=listening and 0 or 1})
    tween(l,R.QUICK,{TextColor3=col})
    tween(ic,R.QUICK,{ImageColor3=col})
   end
   b.MouseEnter:Connect(function()chip.hover=true;chip.paint()end)
   b.MouseLeave:Connect(function()chip.hover=false;chip.paint()end)
   b.Activated:Connect(function()R.listenPlay(bind,true);chip.paint();R.repaint()end)
   chip.paint()
   return chip
  end
  function R.paintKey(api,bind)
   local L=R.listening
   local on=L~=nil and L.bind==bind
   local value=on and 'Press a key'or R.short(state.playBinds and state.playBinds[bind])
   if api.label.Text~=value or api.on~=on then api.on=on;api.set(value,on)end
  end
  function R.eq(parent,z)
   local f=R.frame(parent,'Equalizer',z);f.Size=UDim2.fromOffset(16,14);f.Visible=false
   local bars={}
   for i=1,3 do
    local b=R.frame(f,'Bar',z)
    b.BackgroundTransparency=0;b.BackgroundColor3=R.WHITE
    b.AnchorPoint=Vector2.new(0,1);b.Position=UDim2.new(0,(i-1)*6,1,0);b.Size=UDim2.fromOffset(4,4+i*2)
    R.round(b,2)
    bars[i]=b
   end
   local e={frame=f,bars=bars}
   function e.color(c)for _,b in bars do b.BackgroundColor3=c end end
   R.eqs[e]=true
   return e
  end
  function R.fmt(t)
   t=tonumber(t)or 0
   return string.format('%d:%02d',math.floor(t/60),math.floor(t%60))
  end
  function R.scaleOf()
   local x=R.probe and R.probe.AbsoluteSize.X or 0
   return x>0 and x/100 or 1
  end
  R.probe=R.frame(panel,'ScaleProbe',1);R.probe.Size=UDim2.fromOffset(100,100);R.probe.Active=false
 end)() end

 do (function()
  function R.favSlot(name)
   for slot,b in state.favKeybinds or {} do if b.name==name then return slot end end
   return nil
  end
  function R.isFav(name)
   for _,it in state.favsItems or {} do if it.name==name then return true end end
   return false
  end
  function R.inList(list,item)
   for _,it in list or {} do if it==item then return true end end
   return false
  end
  function R.refreshKb(name)
   local list=state.kbRefreshers and state.kbRefreshers[name]
   if list then for _,fn in list do pcall(fn)end end
  end
  R.TITLES_FILE,R.titles,R.titleVer='Yunk/reanim_names.json',{},0
  pcall(function()
   if type(isfile)~='function'or not isfile(R.TITLES_FILE)then return end
   local data=game:GetService('HttpService'):JSONDecode(readfile(R.TITLES_FILE))
   if type(data)~='table'then return end
   for k,v in data do
    if type(k)=='string'and type(v)=='string'and v~=''then R.titles[k]=v end
   end
  end)
  function R.title(name)
   return R.titles[name]or name
  end
  state.titleOf=R.title
  function R.setTitle(name,text)
   if type(name)~='string'then return end
   text=tostring(text or''):gsub('%s+',' '):gsub('^ ',''):gsub(' $',''):sub(1,40)
   R.titles[name]=(text~=''and text~=name)and text or nil
   R.titleVer+=1
   pcall(function()
    if isfolder and not isfolder('Yunk')and makefolder then makefolder('Yunk')end
    writefile(R.TITLES_FILE,game:GetService('HttpService'):JSONEncode(R.titles))
   end)
  end
  function R.kbSig()
   local parts={}
   for k,b in state.favKeybinds or {} do parts[#parts+1]=k..'='..tostring(b.name)end
   table.sort(parts)
   return table.concat(parts,',')..'#'..R.titleVer
  end
  function R.stateSig()
   local a=state.stateAnims or {}
   return tostring(a.idle and a.idle.name)..'|'..tostring(a.walk and a.walk.name)..'|'..tostring(a.jump and a.jump.name)..'#'..R.titleVer
  end
  function R.playToggle(it)
   if not _G._reanimAPI then _nvL.notify('Reanim','API not loaded yet'); return end
   if R.TR and R.TR.mimicOn and R.TR.mimicOn()then _G._reanimAPI.mimic_stop('Mimic off')end
   if state.reanimCurrentName==it.name then
    if state.stopCurrent then state.stopCurrent()end
   elseif state.playAnim then
    state.playAnim(it.name,it.url);R.last=it
   end
  end
  function R.toggleFav(it)
   local name=it.name
   for i,f in state.favsItems do
    if f.name==name then
     local slot=R.favSlot(name)
     if slot then state.favKeybinds[slot]=nil end
     state.saveReanimKeybinds()
     pcall(function()f.row:Destroy()end)
     table.remove(state.favsItems,i)
     state.saveFavsItems()
     R.refreshKb(name)
     _nvL.notify('Favs','Removed: '..name:sub(1,24))
     if state.activeTab=='favs'and state.reanimRefreshSearch then pcall(state.reanimRefreshSearch)end
     return
    end
   end
   if state.reanimAddItem then
    state.reanimAddItem(name,it.url,state.favsItems)
   else
    state.favsItems[#state.favsItems+1]={name=name,url=it.url,row=createInstance('Frame'),nameLbl=createInstance('TextLabel')}
   end
   state.saveFavsItems()
   _nvL.notify('Favs','Added: '..name:sub(1,24))
  end
  function R.deleteCustom(it)
   local name=it.name
   if state.reanimCurrentName==name and state.stopCurrent then pcall(state.stopCurrent)end
   local slot=R.favSlot(name)
   if slot then state.favKeybinds[slot]=nil;state.saveReanimKeybinds()end
   if delfile and type(it.url)=='string'then pcall(delfile,it.url)end
   for i,c in state.customItems do
    if c==it then table.remove(state.customItems,i); break end
   end
   pcall(function()it.row:Destroy()end)
   if state.activeTab=='custom'and state.reanimRefreshSearch then pcall(state.reanimRefreshSearch)end
   _nvL.notify('Reanim','Deleted: '..name:sub(1,24))
  end
  function R.assignState(slot,it)
   local label=slot:sub(1,1):upper()..slot:sub(2)
   local prev=state.stateAnims[slot]
   if not it or(prev and prev.name==it.name)then
    state.stateAnims[slot]=nil
    _nvL.notify('States',label..' cleared')
   else
    state.stateAnims[slot]={name=it.name,url=it.url}
    _nvL.notify('States',label..': '..it.name:sub(1,22))
   end
   if state.saveStateAnims then state.saveStateAnims()end
   if state.refreshStateHighlights then pcall(state.refreshStateHighlights)end
   state.manualOverride=false
   if state.startStateLoop then state.startStateLoop()end
   if not state.stateConn and state.reanimCurrentName and state.stopCurrent then state.stopCurrent()end
   if R.paintStates then R.paintStates(true)end
  end
  function R.stopListen()
   local L=R.listening
   if not L then return end
   R.listening=nil
   if L.conn then pcall(function()L.conn:Disconnect()end)end
   task.defer(function()if not R.listening then _nvL.keybindListening=false end end)
   if L.done then pcall(L.done)end
   if R.repaint then R.repaint()end
  end
  function R.begin(bind,done)
   if R.listening then R.stopListen()elseif _nvL.keybindListening then return nil end
   _nvL.keybindListening=true
   local L={bind=bind,done=done}
   R.listening=L
   if R.repaint then R.repaint()end
   return L
  end
  function R.keyWord(k)
   return _G._nv_keyLabel and _G._nv_keyLabel(k)or tostring(k)
  end
  function R.promptBind(L,title,spec)
   if not _G._nv_bindPrompt then return false end
   local function stop()
    if R.listening==L then R.stopListen()end
   end
   spec.saved,spec.closed=stop,stop
   return _G._nv_bindPrompt(title,spec)
  end
  function R.bindTitle(bind)
   local known=R.bindNames and R.bindNames[bind]
   if known then return known end
   local words=tostring(bind):gsub('(%u)',' %1')
   return words:sub(1,1):upper()..words:sub(2)
  end
  function R.listenPlay(bind,allowNone)
   local L=R.begin(bind)
   if not L then return end
   local bound=state.playBinds[bind]
   if bound=='None'or bound==''then bound=nil end
   if R.promptBind(L,R.bindTitle(bind),{
     current=bound,
     has=bound and allowNone and 1 or 0,
     verb='runs',
     apply=function(k)
      local sp=R.speedOwner and R.speedOwner(k)
      if sp then return false,R.keyWord(k)..' is used by '..sp end
      state.playBinds[bind]=k;state.savePlayBinds()
      return true
     end,
     remove=allowNone and function()
      local had=state.playBinds[bind]
      state.playBinds[bind]='None';state.savePlayBinds()
      return (had and had~='None')and 1 or 0
     end or nil,
    })then return end
   L.conn=userInputService.InputBegan:Connect(function(inp,gp)
    if gp or inp.UserInputType~=Enum.UserInputType.Keyboard then return end
    local kc=inp.KeyCode
    if kc==Enum.KeyCode.Unknown then return end
    local n=kc.Name
    if n=='None'or n:sub(1,5)=='Mouse'then return end
    if n=='Escape'then R.stopListen(); return end
    if n=='Backspace'or n=='Delete'then
     if allowNone then state.playBinds[bind]='None';state.savePlayBinds()end
     R.stopListen(); return
    end
    local sp=R.speedOwner and R.speedOwner(n)
    if sp then
     if _G._nv_haptic then _G._nv_haptic('error')end
     _nvL.notify('Keys',n..' is already used by '..sp..'. Pick another key.'); return
    end
    state.playBinds[bind]=n;state.savePlayBinds()
    if _G._nv_haptic then _G._nv_haptic('success')end
    R.stopListen()
   end)
  end
  function R.listenAnim(it,done)
   local name,url=it.name,it.url
   local L=R.begin('anim:'..name,done)
   if not L then return end
   local slot=R.favSlot(name)
   if R.promptBind(L,name,{
     current=slot,
     has=slot and 1 or 0,
     verb='plays',
     apply=function(k)
      local sp=R.speedOwner and R.speedOwner(k)
      if sp then return false,R.keyWord(k)..' is used by '..sp end
      local owner=state.favKeybinds[k]
      local prev=R.favSlot(name)
      if prev then state.favKeybinds[prev]=nil end
      state.favKeybinds[k]={name=name,url=url}
      state.saveReanimKeybinds()
      if owner then R.refreshKb(owner.name)end
      R.refreshKb(name)
      return true,(owner and owner.name~=name)and tostring(owner.name)or nil
     end,
     remove=function()
      local at=R.favSlot(name)
      if at then state.favKeybinds[at]=nil end
      state.saveReanimKeybinds();R.refreshKb(name)
      return at and 1 or 0
     end,
    })then return end
   L.conn=userInputService.InputBegan:Connect(function(inp,gp)
    if gp then return end
    local kc=inp.KeyCode
    if kc==Enum.KeyCode.Backspace or kc==Enum.KeyCode.Delete then
     local slot=R.favSlot(name)
     if slot then state.favKeybinds[slot]=nil;_nvL.notify('Favs',name:sub(1,18)..' unbound')end
     state.saveReanimKeybinds();R.stopListen();R.refreshKb(name)
     return
    end
    if kc==Enum.KeyCode.Escape then R.stopListen(); return end
    if kc==Enum.KeyCode.Unknown then return end
    local kcName=kc.Name
    local sp=R.speedOwner and R.speedOwner(kcName)
    if sp then
     if _G._nv_haptic then _G._nv_haptic('error')end
     _nvL.notify('Favs',kcName..' is already used by '..sp..'. Pick another key.'); return
    end
    local owner=state.favKeybinds[kcName]
    local prev=R.favSlot(name)
    if prev then state.favKeybinds[prev]=nil end
    state.favKeybinds[kcName]={name=name,url=url}
    state.saveReanimKeybinds()
    if _G._nv_haptic then _G._nv_haptic('success')end
    R.stopListen()
    if owner then R.refreshKb(owner.name)end
    R.refreshKb(name)
    _nvL.notify('Favs',name:sub(1,18)..' - '..kcName)
   end)
  end
  R.LIVE_GROUPS={{'larm','L Arm'},{'head','Head'},{'rarm','R Arm'},{'lleg','L Leg'},{'torso','Torso'},{'rleg','R Leg'}}
  R.PARTS15={
   head={{'Head','Head'}},torso={{'UpperTorso','Upper'},{'LowerTorso','Lower'}},
   larm={{'LeftUpperArm','Upper'},{'LeftLowerArm','Lower'},{'LeftHand','Hand'}},
   rarm={{'RightUpperArm','Upper'},{'RightLowerArm','Lower'},{'RightHand','Hand'}},
   lleg={{'LeftUpperLeg','Upper'},{'LeftLowerLeg','Lower'},{'LeftFoot','Foot'}},
   rleg={{'RightUpperLeg','Upper'},{'RightLowerLeg','Lower'},{'RightFoot','Foot'}},
  }
  R.PARTS6={head={{'Head','Head'}},torso={{'Torso','Torso'}},larm={{'Left Arm','Arm'}},rarm={{'Right Arm','Arm'}},lleg={{'Left Leg','Leg'}},rleg={{'Right Leg','Leg'}}}
  function R.liveSegs()
   local t=state.liveIsR6 and R.PARTS6 or R.PARTS15
   return t[state.liveGroup or'rarm']or t.rarm
  end
  function R.livePart()
   local s=R.liveSegs()
   local e=s[math.clamp(state.liveSeg or 1,1,#s)]
   return e and e[1],e and e[2]
  end
  function R.liveName()
   local _,seg=R.livePart()
   local gl='Limb'
   for _,g in R.LIVE_GROUPS do if g[1]==state.liveGroup then gl=g[2]end end
   return(seg and seg~=gl)and(gl..' / '..seg)or gl
  end
  function R.zeroPart()
   local part=R.livePart()
   if not part or type(state.livePose)~='table'then return end
   state.livePose[part]=Vector3.zero
   if state.liveMirror then
    local opp=(part:sub(1,4)=='Left'and'Right'..part:sub(5))or(part:sub(1,5)=='Right'and'Left'..part:sub(6))or nil
    if opp then state.livePose[opp]=Vector3.zero end
   end
  end
  function R.zeroAll()
   for k in state.livePose or {} do state.livePose[k]=Vector3.zero end
  end
  function R.recElapsed()
   local f=state.recordFrames
   if type(f)=='table'and #f>0 then return f[#f].Time or 0 end
   return 0
  end
  function R.inCustom(rec)
   for _,it in state.customItems or {} do if it.category=='Recorded'and it.name==rec.name then return true end end
   if type(isfile)=='function'then
    local ok,e=pcall(isfile,(state.REANIM_RECORDED_CUSTOM_DIR or'Yunk/custom/Recorded')..'/'..tostring(rec.name)..(tostring(rec.path):match('%.%w+$')or'.json'))
    if ok and e then return true end
   end
   return false
  end
  function R.libraryError()
   local sc=state.reanimScroll
   if not sc then return false end
   for _,c in sc:GetChildren() do
    if c:IsA('TextLabel')and c~=state.customLoadLbl and c.Visible and(c.Text=='Failed to load list'or c.Text=='Bad response')then return true end
   end
   return false
  end
 end)() end

 do (function()
  local KEEP={TitleBar=true,ResizeHandle=true,ResizeGrip=true,UtilitySurface=true,Wallpaper=true,WpOverlay=true,PanelOverlay=true,
   BlueCornerGlow=true,SurfaceShine=true,Surface=true,DarkGlow=true,ScaleProbe=true,Legacy=true,ReanimLayer=true}
  local legacy=R.frame(panel,'Legacy',151)
  legacy.Size=UDim2.fromScale(1,1);legacy.Visible=false
  function R.park(ch)
   if ch.Parent==panel and ch:IsA('GuiObject')and not KEEP[ch.Name]and ch.Name:sub(1,3)~='_nv'then ch.Parent=legacy end
  end
  for _,ch in panel:GetChildren() do R.park(ch)end
  panel.ChildAdded:Connect(function(ch)task.defer(function()pcall(R.park,ch)end)end)
  local layer=R.frame(panel,'ReanimLayer',R.Z)
  layer.Size=UDim2.fromScale(1,1);layer.Visible=false
  R.layer=layer
  local bar=panel:FindFirstChild('TitleBar')
  local t=bar and bar:FindFirstChild('Title')
  if t then t.Text='Reanimate'end
  local sec=R.text(layer,'',Enum.Font.GothamMedium,18,R.SUBTLE,R.Z+2)
  sec.AnchorPoint=Vector2.new(0,.5);sec.Position=UDim2.new(0,18+R.measure('Reanimate',18)+8,0,29);sec.Size=UDim2.new(0,170,0,24)
  sec.TextTruncate=Enum.TextTruncate.None
  R.secLabel=sec
 end)() end

 do (function()
  local dock=R.group(R.layer,R.Z);dock.Name='Playback'
  dock.AnchorPoint=Vector2.new(0,1);dock.Position=UDim2.new(0,R.CONTENT_X,1,-R.EDGE);dock.Size=UDim2.new(1,-(R.CONTENT_X+R.EDGE),0,R.BAR_H);R.round(dock,16)
  dock.ClipsDescendants=false
  R.bar=dock
  local wash=R.wash(dock,16)
  local tile=R.frame(dock,'Status',R.Z+1);R.glassTile(tile,8)
  tile.Position=UDim2.fromOffset(8,8);tile.Size=UDim2.fromOffset(40,40);R.round(tile,8)
  local glyph=R.center(R.icon(tile,'person',18,C.TEXT,R.Z+4));glyph.Name='Glyph'
  local eq=R.eq(tile,R.Z+4);R.center(eq.frame)
  local title=R.bold(dock,'Nothing playing',13,R.Z+2);title.Position=UDim2.fromOffset(58,12);title.Size=UDim2.new(1,-58-118,0,16)
  local sub=R.note(dock,'Not reanimated',11,R.Z+2);sub.Position=UDim2.fromOffset(58,30);sub.Size=UDim2.new(1,-58-118,0,14)
  local H={}
  function R.paintHero()
   local active=state.reanimActive==true
   local name=state.reanimCurrentName
   local live=state.liveActive==true
   local mapi=_G._reanimAPI
   local mimic=mapi~=nil and mapi.mimic_active~=nil and mapi.mimic_active()==true
   local mode=(not active and'off')or(mimic and'mimic')or(live and'live')or(name and'play')or'on'
   local t,s
   if mimic then
    local tp=mapi.mimic_target and mapi.mimic_target()
    t,s='Mimic','Moving with '..(tp and tp.DisplayName or'them')
   elseif live then
    t,s='Live mode',(state.liveDriving and'Moving your 'or'Ready to move your ')..R.limbWords()
   elseif name then
    t=R.title(name)
    s=(state.reanimPaused and'Paused'or(state.reanimDir==-1 and'Reversing'or'Playing'))
   else
    t,s='Nothing playing',active and'Pick an animation'or'Reanimate is off'
   end
   if state.recordActive then s='Recording '..R.fmt(R.recElapsed())end
   local kr=R.KP and R.KP.rows
   if kr and #kr==1 then s='Copying '..R.fmt(kr[1].s.elapsed)..' @'..kr[1].s.player.Name elseif kr and #kr>1 then s='Copying '..#kr..' players'end
   if title.Text~=t then title.Text=t end
   if sub.Text~=s then sub.Text=s end
   if R.setPower then R.setPower(active)end
   local a=R.accent()
   local hex=a:ToHex()
   if H.mode~=mode or H.hex~=hex then
    H.mode,H.hex=mode,hex
    R.glyph(glyph,(mode=='mimic'and'mimic')or(mode=='live'and'live')or(mode=='on'and'walk')or'person')
    glyph.Visible=mode~='play'
    eq.frame.Visible=mode=='play'
    eq.color(a:Lerp(R.WHITE,.2))
    R.lightTile(tile,mode=='play'or mode=='live'or mode=='mimic')
    R.paintWash(wash,mode=='play'or mode=='live'or mode=='mimic',.1)
   end
  end
 end)() end

 do (function()
  local rail=R.group(R.layer,R.Z+3);rail.Name='Sections'
  rail.Position=UDim2.fromOffset(R.RAIL_X,R.BODY_Y);rail.Size=UDim2.new(0,R.RAIL_W,1,-(R.BODY_Y+R.EDGE));R.round(rail,16)
  local body=R.frame(R.layer,'Body',R.Z);body.Position=UDim2.fromOffset(R.CONTENT_X,R.BODY_Y);body.Size=UDim2.new(1,-(R.CONTENT_X+R.EDGE),1,-(R.BODY_Y+R.EDGE+R.BAR_H+10))
  R.chipRow,R.body,R.pages,R.chips=rail,body,{},{}
  R.CHIPS={{'library','Library','library'},{'states','States','walk'},{'record','Record','record'},{'copy','Copy','spectate'},{'live','Live','live'},
   {'tricks','Tricks','sparkle'},{'keys','Keys','keyboard'}}
  local SLOT,PITCH,TOP,RAD,IN=40,44,52,12,4
  local function iconGlow(ic)
   local g
   pcall(function()
    g=createInstance('UIShadow',{Parent=ic,Name='IconGlow',Color=R.WHITE,BlurRadius=UDim.new(0,8),Offset=UDim2.fromOffset(0,0),Transparency=1,ZIndex=-1})
   end)
   return g
  end
  function R.selInk()
   local a=R.accent()
   local _,sat=a:ToHSV()
   return sat<.12 and R.WHITE or a:Lerp(R.WHITE,.3)
  end
  local railHex
  function R.paintRail()
   local a=R.accent()
   local hex=a:ToHex()
   if railHex==hex then return end
   railHex=hex
   for _,c in R.chips or {} do if c.glow then c.glow.Color=a end end
   local e=R.chips and R.chips[R.chipKey]
   if e then tween(e.icon,R.QUICK,{ImageColor3=R.selInk()})end
  end
  local function item(name,icon,y)
   local b = createInstance('TextButton', {
     Parent = rail,
     Name = name,
     Text = '',
     AutoButtonColor = false,
     BackgroundColor3 = R.WHITE,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Position = UDim2.fromOffset(IN,y),
     Size = UDim2.new(1,-IN*2,0,SLOT),
     ZIndex = R.Z+5,
   });R.round(b,RAD)
   local ic=R.center(R.icon(b,icon,17,R.SUBTLE,R.Z+6))
   return b,ic
  end
  local pwr,pIcon=item('Power','power',IN)
  local pLit=R.frame(pwr,'Lit',R.Z+5);pLit.Size=UDim2.fromScale(1,1);pLit.BackgroundColor3=R.WHITE;pLit.BackgroundTransparency=1
  pLit:SetAttribute('NvNoTone',true);R.round(pLit,RAD)
  local pGlow
  pcall(function()
   pGlow=createInstance('UIShadow',{Parent=pwr,Name='ButtonGlow',Color=R.WHITE,BlurRadius=UDim.new(0,4),Offset=UDim2.fromOffset(0,1),Transparency=1,ZIndex=-1})
  end)
  local rule=R.frame(rail,'Rule',R.Z+4);rule.BackgroundTransparency=.92;rule.BackgroundColor3=R.WHITE
  rule.Position=UDim2.fromOffset(12,TOP-4);rule.Size=UDim2.new(1,-24,0,1)
  local P={}
  local function paintPower(animate)
   local on=P.on==true
   local a=R.accent()
   local ink=on and R.WHITE or(P.over and C.TEXT or R.SUBTLE)
   local function go(o,goal)if not o then return end;if animate then tween(o,R.QUICK,goal)else for k,v in goal do o[k]=v end end end
   go(pLit,{BackgroundColor3=a,BackgroundTransparency=on and .78 or(P.over and .95 or 1)})
   go(pIcon,{ImageColor3=ink})
   go(pGlow,{Color=a,Transparency=on and(P.over and .82 or .88)or 1})
  end
  pwr.MouseEnter:Connect(function()P.over=true;paintPower(true)end)
  pwr.MouseLeave:Connect(function()P.over=false;paintPower(true)end)
  pwr.Activated:Connect(function()
   if _G._nv_haptic then pcall(_G._nv_haptic,'toggle')end
   if state.toggleReanim then state.toggleReanim()else _nvL.notify('Reanim','Reanimate is not ready yet')end
   if R.repaint then R.repaint()end
  end)
  function R.setPower(on)
   R.paintRail()
   on=on and true or false
   local hex=R.accent():ToHex()
   if P.on==on and P.hex==hex then return end
   local first=P.on==nil
   P.on,P.hex=on,hex
   paintPower(not first)
  end
  if _G._nv_pressable then pcall(_G._nv_pressable,pwr,.94)end
  R.power=pwr
  local shown
  local function titleName(name,animate)
   local sl=R.secLabel
   if not sl or shown==name then return end
   shown=name
   sl.Text=name
   if animate then
    local x=18+R.measure('Reanimate',18)+8
    sl.TextTransparency=1;sl.Position=UDim2.new(0,x+4,0,29)
    tween(sl,R.QUICK,{TextTransparency=0,Position=UDim2.new(0,x,0,29)})
   end
  end
  local function activeName()
   local e=R.chips[R.chipKey]
   return e and e.name
  end
  for i,c in R.CHIPS do
   local y=TOP+(i-1)*PITCH
   local b,ic=item(c[1],c[3],y)
   b:SetAttribute('NoPress',true)
   b.MouseEnter:Connect(function()
    titleName(c[2],true)
    if R.chipKey~=c[1]then tween(ic,R.FAST,{ImageColor3=C.TEXT})end
   end)
   b.MouseLeave:Connect(function()
    local n=activeName()
    if n then titleName(n,true)end
    if R.chipKey~=c[1]then tween(ic,R.FAST,{ImageColor3=R.SUBTLE})end
   end)
   b.Activated:Connect(function()
    if _G._nv_haptic then pcall(_G._nv_haptic,'tick')end
    if R.section~=c[1]then R.show(c[1])end
   end)
   ic:SetAttribute('NvNoTone',true)
   R.chips[c[1]]={button=b,icon=ic,y=y,name=c[2],glow=iconGlow(ic)}
  end
  function R.layoutChips(sel,animate)
   R.chipKey=sel
   local e=R.chips[sel]
   if e then titleName(e.name,animate)end
   for k,c in R.chips do
    if c.glow then
     local goal={Color=R.accent(),Transparency=k==sel and .45 or 1}
     if animate then tween(c.glow,R.QUICK,goal)else c.glow.Color,c.glow.Transparency=goal.Color,goal.Transparency end
    end
   end
   for k,c in R.chips do
    local ink=k==sel and R.selInk()or R.SUBTLE
    if animate then tween(c.icon,R.QUICK,{ImageColor3=ink})else c.icon.ImageColor3=ink end
   end
  end
  function R.newPage(key)
   local p = createInstance('CanvasGroup', {
     Parent = body,
     Name = key,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.fromScale(1,1),
     ZIndex = R.Z+1,
     Visible = false,
     GroupTransparency = 1,
   })
   R.pages[key]=p
   return p
  end
  function R.scrollPage(page)
   local sc = createInstance('ScrollingFrame', {
     Parent = page,
     Name = 'Scroll',
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.fromScale(1,1),
     ScrollBarThickness = 0,
     ScrollingDirection = Enum.ScrollingDirection.Y,
     CanvasSize = UDim2.new(),
     AutomaticCanvasSize = Enum.AutomaticSize.Y,
     ZIndex = R.Z+2,
   })
   local pad = createInstance('UIPadding', { Parent = sc, PaddingBottom = UDim.new(0,8) })
   return sc
  end
  function R.show(key,instant)
   local pageKey=(key=='library'or key=='favs'or key=='custom'or key=='pick')and'list'or key
   local chipKey=(key=='pick'and'states')or((key=='favs'or key=='custom')and'library')or key
   R.layoutChips(chipKey,not instant)
   local prevPage=R.pageKey
   R.section,R.pageKey=key,pageKey
   if R.closeMenu then R.closeMenu(true)end
   local page=R.pages[pageKey]
   local function enter()
    if R.onShow[pageKey]then pcall(R.onShow[pageKey],key)end
    page.Visible=true
    if instant then page.GroupTransparency=0;page.Position=UDim2.new(); return end
    page.GroupTransparency=1;page.Position=UDim2.fromOffset(0,8)
    tween(page,TweenInfo.new(.38,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{GroupTransparency=0,Position=UDim2.new()})
   end
   R.token=(R.token or 0)+1
   local tok=R.token
   local old=prevPage and R.pages[prevPage]
   if old and old.Visible and not instant then
    if old==page then
     if R.onShow[pageKey]then pcall(R.onShow[pageKey],key)end
    else
     tween(old,R.FAST,{GroupTransparency=1,Position=UDim2.fromOffset(0,-6)})
     task.delay(.14,function()if R.pageKey~=prevPage then old.Visible=false end end)
     enter()
    end
   else
    if old and old~=page then old.Visible=false end
    enter()
   end
   if R.repaint then R.repaint()end
  end
 end)() end

 do (function()
  local G={free={},shown={},items={},query='',ROW=44,customSet={}}
  R.G=G
  local page=R.newPage('list')
  local top = createInstance('CanvasGroup', {
    Parent = page,
    Name = 'Top',
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(1,0,0,34),
    ZIndex = R.Z+2,
  })
  local back=R.soft(top,17,nil,R.Z+3);back.Name='Back';back.Size=UDim2.fromOffset(34,34)
  R.center(R.icon(back,'back',15,C.TEXT,R.Z+5))
  back.Activated:Connect(function()R.show('states')end)
  local search=R.frame(top,'Search',R.Z+3);search.BackgroundColor3=R.WHITE;search.BackgroundTransparency=.94;R.round(search,17)
  local searchRim=R.rim(search,.86,.95,.92)
  local sIcon=R.icon(search,'search',14,R.SUBTLE,R.Z+4);sIcon.AnchorPoint=Vector2.new(0,.5);sIcon.Position=UDim2.new(0,13,.5,0)
  local box = createInstance('TextBox', {
    Parent = search,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(36,0),
    Size = UDim2.new(1,-48,1,0),
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = C.TEXT,
    PlaceholderColor3 = R.HINT,
    PlaceholderText = 'Search animations',
    Text = '',
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = R.Z+5,
  })
  local rimLight=searchRim:FindFirstChildOfClass('UIGradient')
  box.Focused:Connect(function()
   tween(search,TweenInfo.new(.15),{BackgroundTransparency=.9})
   if rimLight then rimLight.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.62),NumberSequenceKeypoint.new(.5,.82),NumberSequenceKeypoint.new(1,.72)})end
   tween(sIcon,R.FAST,{ImageColor3=C.TEXT})
  end)
  box.FocusLost:Connect(function()
   tween(search,TweenInfo.new(.15),{BackgroundTransparency=.94})
   if rimLight then rimLight.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.86),NumberSequenceKeypoint.new(.5,.95),NumberSequenceKeypoint.new(1,.92)})end
   tween(sIcon,R.FAST,{ImageColor3=R.SUBTLE})
  end)
  local import=R.soft(top,17,nil,R.Z+3);import.Name='Import'
  import.AnchorPoint=Vector2.new(1,0);import.Position=UDim2.new(1,0,0,0);import.Size=UDim2.fromOffset(34,34)
  R.center(R.icon(import,'import',15,C.TEXT,R.Z+5))
  local run = createInstance('CanvasGroup', {
    Parent = page,
    Name = 'ImportBar',
    BorderSizePixel = 0,
    Size = UDim2.new(1,0,0,34),
    ZIndex = R.Z+2,
    BackgroundColor3 = R.WHITE,
    BackgroundTransparency = .93,
    Visible = false,
    GroupTransparency = 1,
  });R.round(run,17)
  local runTile=R.frame(run,'Tile',R.Z+3);R.glassTile(runTile,13)
  runTile.Position=UDim2.fromOffset(4,4);runTile.Size=UDim2.fromOffset(26,26);R.round(runTile,13)
  R.center(R.icon(runTile,'import',13,C.TEXT,R.Z+4))
  local field=R.frame(run,'Field',R.Z+3);field.Position=UDim2.fromOffset(40,0);field.Size=UDim2.new(1,-146,1,0);field.ClipsDescendants=true
  local data = createInstance('TextBox', {
    Parent = field,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1,1),
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = C.TEXT,
    PlaceholderColor3 = R.HINT,
    PlaceholderText = 'Paste keyframe JSON or Lua',
    Text = '',
    ClearTextOnFocus = false,
    MultiLine = true,
    TextWrapped = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
    ZIndex = R.Z+4,
  })
  local save=R.soft(run,14,nil,R.Z+3);save.AnchorPoint=Vector2.new(1,.5);save.Position=UDim2.new(1,-4,.5,0);save.Size=UDim2.fromOffset(60,28)
  local saveText=R.bold(save,'Save',12,R.Z+5,Enum.TextXAlignment.Center);saveText.Size=UDim2.fromScale(1,1);saveText.TextColor3=C.TEXT
  local close=R.soft(run,14,nil,R.Z+3);close.AnchorPoint=Vector2.new(1,.5);close.Position=UDim2.new(1,-70,.5,0);close.Size=UDim2.fromOffset(28,28)
  R.center(R.icon(close,'clear',12,C.TEXT,R.Z+5))
  local function setImport(on,instant)
   G.importing=on
   local a,b=on and run or top,on and top or run
   a.Visible=true
   if instant then a.GroupTransparency=0;a.Position=UDim2.new();b.Visible=false;b.GroupTransparency=1; return end
   a.GroupTransparency=1;a.Position=UDim2.fromOffset(0,4)
   tween(a,R.QUICK,{GroupTransparency=0,Position=UDim2.new()})
   tween(b,R.FAST,{GroupTransparency=1})
   task.delay(.15,function()if G.importing==on then b.Visible=false end end)
   if on then task.defer(function()pcall(function()data:CaptureFocus()end)end)end
  end
  G.setImport=setImport
  import.Activated:Connect(function()setImport(true)end)
  close.Activated:Connect(function()setImport(false)end)
  save.Activated:Connect(function()
   local raw=tostring(data.Text or''):gsub('^%s+',''):gsub('%s+$','')
   if raw==''then _nvL.notify('Reanim','Paste keyframe data first'); return end
   if not writefile then _nvL.notify('Reanim','writefile not available'); return end
   local function write(nm)
    nm=tostring(nm or''):gsub('[^%w %-_]',''):gsub('^%s+',''):gsub('%s+$','')
    if nm==''then nm='pasted'end
    local ext='lua'
    local okJson,decoded=pcall(function()return game:GetService('HttpService'):JSONDecode(raw)end)
    if okJson and type(decoded)=='table'then ext='json'
    elseif state.loadAnim then
     local data,text=state.loadAnim(raw)
     if not data then _nvL.notify('Reanim','Not saved: '..text); return end
     raw=text
    end
    if isfolder and makefolder then
     if not isfolder('Yunk')then makefolder('Yunk')end
     if not isfolder('Yunk/custom')then makefolder('Yunk/custom')end
    end
    local base,n=nm,2
    while isfile and isfile('Yunk/custom/'..nm..'.'..ext)do nm=base..' '..n;n+=1 end
    local path='Yunk/custom/'..nm..'.'..ext
    local wok,werr=pcall(writefile,path,raw)
    if not wok then _nvL.notify('Reanim','Save failed: '..tostring(werr)); return end
    data.Text=''
    setImport(false)
    if _nvL.reloadCustom then task.spawn(_nvL.reloadCustom)end
    _nvL.notify('Reanim','Saved: '..nm:sub(1,24))
   end
   write(raw:match('%[%s*["\']([^"\']+)["\']%s*%]'))
  end)

  local scroll = createInstance('ScrollingFrame', {
    Parent = page,
    Name = 'List',
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(0,44),
    Size = UDim2.new(1,0,1,-44),
    ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    CanvasSize = UDim2.new(),
    ZIndex = R.Z+2,
  })
  G.scroll=scroll
  scroll:SetAttribute('_nvFade',true)
  local edge = createInstance('UIGradient', { Parent = page, Rotation = 90 })
  function G.edge()
   local H=page.AbsoluteSize.Y
   local view=scroll.AbsoluteWindowSize.Y
   if H<=1 or view<=1 or not scroll.Visible then edge.Enabled=false; return end
   local y,_,s=_G._nv_scrollView(scroll)
   local a=math.clamp((scroll.AbsolutePosition.Y-page.AbsolutePosition.Y)/H,0,.9)
   local above=y*s
   local below=math.max(scroll.CanvasSize.Y.Offset*s-view-above,0)
   local room=(1-a)*.45
   local topLen=math.min(math.min(above,36*s)/H,room)
   local bottomLen=math.min(math.min(below,36*s)/H,room)
   local K=NumberSequenceKeypoint.new
   local keys={K(0,0)}
   if topLen>.002 then
    if a>.002 then keys[#keys+1]=K(a-.001,0);keys[#keys+1]=K(a,1)else keys[1]=K(0,1)end
    keys[#keys+1]=K(a+topLen,0)
   end
   if bottomLen>.002 then keys[#keys+1]=K(1-bottomLen,0)end
   keys[#keys+1]=K(1,bottomLen>.002 and 1 or 0)
   edge.Enabled=#keys>2 or bottomLen>.002
   edge.Transparency=NumberSequence.new(keys)
  end
  for _,prop in {'AbsoluteCanvasSize','CanvasSize','Visible'}do
   scroll:GetPropertyChangedSignal(prop):Connect(G.edge)
  end
  _G._nv_onScrollMoved(scroll,G.edge)
  page:GetPropertyChangedSignal('AbsoluteSize'):Connect(G.edge)
  local empty=R.frame(page,'Empty',R.Z+2);empty.Position=UDim2.fromOffset(0,44);empty.Size=UDim2.new(1,0,1,-44);empty.Visible=false
  local eIcon=R.icon(empty,'library',22,R.SUBTLE,R.Z+3);eIcon.AnchorPoint=Vector2.new(.5,1);eIcon.Position=UDim2.new(.5,0,.5,-10)
  local eText=R.note(empty,'',12,R.Z+3,Enum.TextXAlignment.Center);eText.AnchorPoint=Vector2.new(.5,0)
  eText.Position=UDim2.new(.5,0,.5,0);eText.Size=UDim2.new(1,-48,0,32);eText.TextWrapped=true;eText.TextYAlignment=Enum.TextYAlignment.Top

  function G.newRow()
   local t={}
   local b = createInstance('TextButton', {
     Parent = scroll,
     Name = 'Row',
     Text = '',
     AutoButtonColor = false,
     BorderSizePixel = 0,
     BackgroundColor3 = R.WHITE,
     BackgroundTransparency = 1,
     Size = UDim2.new(1,0,0,44),
     ZIndex = R.Z+3,
   });R.round(b,12)
   b:SetAttribute('NvNoTone',true)
   t.button=b
   t.glow=R.wash(b,12);t.glow.ZIndex=R.Z+3
   t.wash=R.frame(b,'Hold',R.Z+3);t.wash.Size=UDim2.fromScale(1,1);t.wash.BackgroundColor3=R.TINT.red[1];R.round(t.wash,12)
   t.tile=R.frame(b,'Lead',R.Z+4);t.tile.Position=UDim2.fromOffset(0,0);t.tile.Size=UDim2.new(0,30,1,0)
   t.icon=R.center(R.icon(t.tile,'sparkle',13,R.SUBTLE,R.Z+5))
   t.eq=R.eq(t.tile,R.Z+5);R.center(t.eq.frame)
   t.name=R.text(b,'',Enum.Font.GothamMedium,13,C.TEXT,R.Z+5);t.name.Size=UDim2.new(1,-30-96,0,16)
   t.sep=R.frame(b,'Sep',R.Z+4);t.sep.BackgroundTransparency=.94;t.sep.BackgroundColor3=R.WHITE;t.sep.AnchorPoint=Vector2.new(0,1);t.sep.Position=UDim2.new(0,30,1,0);t.sep.Size=UDim2.new(1,-38,0,1)
   t.sub=R.note(b,'',11,R.Z+5);t.sub.Position=UDim2.fromOffset(30,23);t.sub.Size=UDim2.new(1,-30-96,0,14)
   local star = createInstance('ImageButton', {
     Parent = b,
     Name = 'Star',
     BackgroundTransparency = 1,
     AutoButtonColor = false,
     Image = '',
     BorderSizePixel = 0,
     AnchorPoint = Vector2.new(1,.5),
     Position = UDim2.new(1,-6,.5,0),
     Size = UDim2.fromOffset(28,28),
     ZIndex = R.Z+6,
   })
   t.star=R.center(R.icon(star,'star',15,R.SUBTLE,R.Z+7))
   local more = createInstance('ImageButton', {
     Parent = b,
     Name = 'More',
     BackgroundTransparency = 1,
     AutoButtonColor = false,
     Image = '',
     BorderSizePixel = 0,
     AnchorPoint = Vector2.new(1,.5),
     Position = UDim2.new(1,-34,.5,0),
     Size = UDim2.fromOffset(28,28),
     ZIndex = R.Z+6,
   })
   t.more=R.center(R.icon(more,'more',15,C.TEXT,R.Z+7));t.more.ImageTransparency=1
   t.key=R.frame(b,'Key',R.Z+5);t.key.AnchorPoint=Vector2.new(1,.5);t.key.Position=UDim2.new(1,-66,.5,0)
   t.key.Size=UDim2.fromOffset(30,20);t.key.BackgroundColor3=R.WHITE;t.key.BackgroundTransparency=.9;R.round(t.key,10)
   t.keyText=R.bold(t.key,'',10,R.Z+6,Enum.TextXAlignment.Center);t.keyText.Size=UDim2.fromScale(1,1)
   b.MouseEnter:Connect(function()
    t.over=true
    tween(b,R.FAST,{BackgroundTransparency=.96})
    tween(t.more,R.FAST,{ImageTransparency=0})
    if not t.fav then tween(t.star,R.FAST,{ImageTransparency=.35})end
   end)
   b.MouseLeave:Connect(function()
    t.over=false
    tween(b,R.FAST,{BackgroundTransparency=1})
    if not(R.M and R.M.tile==t)then tween(t.more,R.FAST,{ImageTransparency=1})end
    if not t.fav then tween(t.star,R.FAST,{ImageTransparency=.86})end
    if t.hold then t.hold=nil;G.paintRow(t,true)end
   end)
   star.Activated:Connect(function()
    if not t.item then return end
    R.toggleFav(t.item)
    if G.source=='favs'then G.refilter(true)else G.paintAll()end
   end)
   more.Activated:Connect(function()if t.item then R.openMenu(t,more)end end)
   b.MouseButton2Click:Connect(function()if t.item then R.openMenu(t,more)end end)
   b.Activated:Connect(function()
    if t.suppress then t.suppress=false; return end
    if t.item then G.activate(t.item)end
   end)
   b.MouseButton1Down:Connect(function()
    t.suppress=false
    local it=t.item
    if not(it and G.source=='custom')then return end
    local tok={};t.hold=tok
    t.wash.BackgroundColor3=R.TINT.red[1]
    tween(t.wash,TweenInfo.new(.45,Enum.EasingStyle.Linear,Enum.EasingDirection.In,0,false,.15),{BackgroundTransparency=0})
    task.delay(.6,function()
     if t.hold~=tok or t.item~=it then return end
     t.hold=nil;t.suppress=true
     R.deleteCustom(it)
     G.refilter(true)
    end)
   end)
   b.MouseButton1Up:Connect(function()if t.hold then t.hold=nil;G.paintRow(t,true)end end)
   return t
  end
  function G.subOf(it)
   if it.category=='Recorded'then return'Recorded'end
   if G.source=='custom'or G.customSet[it]then return'Custom'end
   if type(it.category)=='string'and it.category~=''then return it.category end
   return''
  end
  function G.paintRow(t,animate)
   local it=t.item
   if not it then return end
   local picking=G.source=='pick'
   local on
   if picking then local a=state.stateAnims[G.slot];on=a~=nil and a.name==it.name
   else on=state.reanimCurrentName==it.name end
   if animate then tween(t.wash,R.FAST,{BackgroundTransparency=1})else t.wash.BackgroundTransparency=1 end
   local shown=R.title(it.name)
   if t.name.Text~=shown then t.name.Text=shown end
   local playing=on and not picking
   local a=R.accent()
   local _,asat=a:ToHSV()
   t.name.TextColor3=on and(asat>.15 and a:Lerp(R.WHITE,.35)or R.WHITE)or C.TEXT
   local s=G.subOf(it)
   if t.sub.Text~=s then t.sub.Text=s end
   t.sub.Visible=s~=''
   t.name.Position=UDim2.fromOffset(30,s~=''and 6 or 14)
   local fav=R.isFav(it.name)
   t.fav=fav
   t.star.ImageColor3=fav and R.TINT.yellow[2]or R.SUBTLE
   t.star.ImageTransparency=fav and 0 or(t.over and .35 or .86)
   local slot=R.favSlot(it.name)
   t.key.Visible=slot~=nil
   if slot then
    local k=R.short(slot)
    t.keyText.Text=k;t.key.Size=UDim2.fromOffset(math.max(22,R.measure(k,10)+14),20)
   end
   if t.lit~=on or t.litHex~=a:ToHex()then
    t.lit,t.litHex=on,a:ToHex()
    if animate then R.paintWash(t.glow,on,.1)else
     local h,sat=a:ToHSV()
     t.glow.BackgroundColor3=Color3.fromHSV(h,math.min(sat,.75),1)
     t.glow.BackgroundTransparency=on and 1-.1*math.max(math.clamp(sat*1.6,0,1),.35)or 1
    end
   end
   t.eq.color(a:Lerp(R.WHITE,.2))
   t.eq.frame.Visible=playing
   local glyph=(picking and on and'check')or(it.category=='Recorded'and'record')or(s=='Custom'and'doclist')or nil
   t.icon.Visible=not playing and glyph~=nil
   if glyph then R.glyph(t.icon,glyph)end
   t.icon.ImageColor3=on and R.WHITE or R.SUBTLE
   t.icon.ImageTransparency=on and 0 or .35
  end
  function G.paintAll()for _,t in G.shown do G.paintRow(t,true)end end
  function G.render(force)
   local y,win=_G._nv_scrollView(scroll)
   local view=math.max(win,480)
   local lo=math.max(1,math.floor(y/G.ROW))
   local hi=math.min(#G.items,math.floor((y+view)/G.ROW)+2)
   if not force and lo==G.lo and hi==G.hi then return end
   G.lo,G.hi=lo,hi
   for i,t in G.shown do
    if i<lo or i>hi then t.button.Visible=false;t.item=nil;t.hold=nil;G.shown[i]=nil;G.free[#G.free+1]=t end
   end
   for i=lo,hi do
    local t=G.shown[i]
    local it=G.items[i]
    if not t then t=table.remove(G.free)or G.newRow();G.shown[i]=t end
    t.button.Position=UDim2.fromOffset(0,(i-1)*G.ROW)
    if force or t.item~=it then t.item=it;G.paintRow(t,false)end
    t.button.Visible=true
   end
  end
  _G._nv_onScrollMoved(scroll,function()G.render(false)end)
  scroll:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()G.render(false)end)
  function G.sourceList()
   if G.source=='favs'then return state.favsItems or {}end
   if G.source=='custom'then return state.customItems or {}end
   if G.source=='pick'then
    local out={}
    for _,it in state.customItems or {} do out[#out+1]=it end
    for _,it in state.globalItems or {} do out[#out+1]=it end
    return out
   end
   return state.globalItems or {}
  end
  local function one(l)return #l..':'..tostring(l[1])..':'..tostring(l[#l])end
  function G.sig()
   if G.source=='pick'then return one(state.customItems or {})..'|'..one(state.globalItems or {})end
   return one(G.sourceList())
  end
  function G.paintEmpty()
   local show=#G.items==0
   empty.Visible=show
   if not show then return end
   local icon,line='search','Nothing matches your search'
   if G.query==''then
    if G.source=='favs'then icon,line='star','No favorites yet. Tap the star on any animation to keep it here.'
    elseif G.source=='custom'then icon,line='doclist','No custom animations yet. Import one or add files to Yunk/custom.'
    elseif R.libraryError()then icon,line='library','Could not load the library. Reopen the panel to try again.'
    else icon,line='library','Loading animations'end
   end
   R.glyph(eIcon,icon)
   if eText.Text~=line then eText.Text=line end
  end
  function G.refilter(keepScroll)
   local q=G.query
   local out={}
   table.clear(G.customSet)
   if G.source=='pick'then for _,it in state.customItems or {} do G.customSet[it]=true end end
   for _,it in G.sourceList() do
    if type(it)=='table'and not it.isHeader and type(it.name)=='string'and(q==''or it.name:lower():find(q,1,true)or R.title(it.name):lower():find(q,1,true))then out[#out+1]=it end
   end
   G.items=out
   G.lastSig=G.sig()
   if not keepScroll then scroll.CanvasPosition=Vector2.zero end
   scroll.CanvasSize=UDim2.fromOffset(0,math.max(0,#out*G.ROW+4))
   G.render(true)
   G.paintEmpty()
   task.defer(G.edge)
  end
  function G.activate(it)
   if G.source=='pick'then
    R.assignState(G.slot,it)
    R.show('states')
    return
   end
   R.playToggle(it)
   G.paintAll()
  end
  box:GetPropertyChangedSignal('Text'):Connect(function()
   local q=box.Text:lower()
   if q==G.query then return end
   G.query=q
   G.refilter(false)
  end)
  local PLACEHOLDER={favs='Search favorites',custom='Search your animations'}
  function G.placeholder()
   local p=PLACEHOLDER[G.source]
   if G.source=='pick'then
    for _,s in R.SLOTS do if s[1]==G.slot then p='Pick one for '..s[2]:lower()end end
   elseif not p then
    local n=#(state.globalItems or {})
    p=n>0 and('Search '..n..' animations')or'Search animations'
   end
   if box.PlaceholderText~=p then box.PlaceholderText=p end
  end
  function G.poll()
   if G.sig()~=G.lastSig then G.refilter(true)end
   local vs=tostring(state.reanimCurrentName)..'|'..one(state.favsItems or {})..'|'..R.kbSig()..'|'..R.stateSig()..'|'..R.accent():ToHex()
   if vs~=G.vs then G.vs=vs;G.paintAll()end
   if #G.items==0 then G.paintEmpty()end
   G.placeholder()
  end
  local filt=R.group(page,R.Z+2);filt.Name='Filter';filt.Position=UDim2.fromOffset(0,42);filt.Size=UDim2.new(1,0,0,28);R.round(filt,14)
  local FILT={{'library','All'},{'favs','Favorites'},{'custom','Custom'}}
  local thumb=R.frame(filt,'Thumb',R.Z+3);thumb.BackgroundTransparency=.86;thumb.BackgroundColor3=R.WHITE;thumb:SetAttribute('NvNoTone',true)
  R.round(thumb,11);R.rim(thumb,.7,.9,.86)
  pcall(function()
   createInstance('UIShadow',{Parent=thumb,Name='KnobShadow',Color=Color3.new(0,0,0),BlurRadius=UDim.new(0,6),Offset=UDim2.fromOffset(0,1),Transparency=.8,ZIndex=-1})
  end)
  local fpills={}
  for i,f in FILT do
   local b = createInstance('TextButton', {
     Parent = filt,
     Name = f[1],
     Text = '',
     AutoButtonColor = false,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Position = UDim2.fromScale((i-1)/#FILT,0),
     Size = UDim2.fromScale(1/#FILT,1),
     ZIndex = R.Z+4,
   })
   b:SetAttribute('NoPress',true)
   local l=R.text(b,f[2],Enum.Font.GothamMedium,12,R.SUBTLE,R.Z+5,Enum.TextXAlignment.Center);l.Size=UDim2.fromScale(1,1);l.TextTruncate=Enum.TextTruncate.None
   b.MouseEnter:Connect(function()if G.source~=f[1]then tween(l,R.FAST,{TextColor3=C.TEXT})end end)
   b.MouseLeave:Connect(function()if G.source~=f[1]then tween(l,R.FAST,{TextColor3=R.SUBTLE})end end)
   b.Activated:Connect(function()if R.section~=f[1]then R.show(f[1])end end)
   fpills[f[1]]={button=b,label=l,i=i}
  end
  function G.paintFilter(key,instant)
   local p=fpills[key]
   if p then
    local goal={Position=UDim2.new((p.i-1)/#FILT,3,0,3),Size=UDim2.new(1/#FILT,-6,1,-6)}
    if instant or not thumb:GetAttribute('Placed')then thumb:SetAttribute('Placed',true);thumb.Position,thumb.Size=goal.Position,goal.Size else tween(thumb,R.SETTLE,goal)end
   end
   for k,pl in fpills do pl.label.TextColor3=k==key and C.TEXT or R.SUBTLE end
  end
  R.onShow.list=function(key)
   G.source=key;G.slot=R.pickSlot or'idle'
   local picking=key=='pick'
   filt.Visible=not picking
   local off=picking and 42 or 78
   scroll.Position=UDim2.fromOffset(0,off);scroll.Size=UDim2.new(1,0,1,-off)
   empty.Position=UDim2.fromOffset(0,off);empty.Size=UDim2.new(1,0,1,-off)
   G.paintFilter(key)
   back.Visible=picking;import.Visible=key=='custom'
   search.Position=UDim2.fromOffset(picking and 42 or 0,0)
   search.Size=UDim2.new(1,-((picking and 42 or 0)+(key=='custom'and 42 or 0)),0,34)
   if G.importing or not top.Visible then setImport(false,true)end
   G.query='';box.Text=''
   G.placeholder()
   G.refilter(false)
  end
 end)() end

 do (function()
  local M={rows={}}
  R.M=M
  local catcher = createInstance('TextButton', {
    Parent = R.layer,
    Name = 'MenuCatcher',
    Text = '',
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1,1),
    ZIndex = 400,
    Visible = false,
  })
  local menu = createInstance('CanvasGroup', {
    Parent = R.layer,
    Name = 'Menu',
    BackgroundColor3 = Color3.fromRGB(30,30,33),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(212,0),
    ZIndex = 401,
    Visible = false,
    GroupTransparency = 1,
  })
  M.menu=menu
  local backing=R.frame(menu,'Backing',1);backing.Size=UDim2.fromScale(1,1)
  backing.BackgroundColor3=Color3.fromRGB(10,10,12);backing:SetAttribute('NvNoTone',true);R.round(backing,16)
  if not(_G._nv_glass and pcall(_G._nv_glass,menu,16))then
   menu.BackgroundTransparency=0;R.round(menu,16)
   createInstance('UIStroke',{Parent=menu,Color=R.WHITE,Transparency=.9,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
  end
  if _nvL.popRoots then _nvL.popRoots[menu]=true end
  function M.rename(row,label,it)
   if M.editing then return end
   local ed={row=row}
   M.editing=ed
   if R.listening then R.stopListen()end
   tween(label,R.FAST,{TextTransparency=1})
   local box = createInstance('TextBox', {
     Parent = row,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     ClipsDescendants = true,
     Position = UDim2.fromOffset(34,0),
     Size = UDim2.new(1,-128,1,0),
     Font = Enum.Font.GothamBold,
     TextSize = 12,
     TextColor3 = C.TEXT,
     PlaceholderText = it.name,
     PlaceholderColor3 = R.HINT,
     Text = R.title(it.name),
     ClearTextOnFocus = false,
     TextXAlignment = Enum.TextXAlignment.Left,
     TextTransparency = 1,
     ZIndex = 404,
   })
   ed.box=box
   local hint=R.note(row,'Enter to save',11,403,Enum.TextXAlignment.Right)
   hint.AnchorPoint=Vector2.new(1,0);hint.Position=UDim2.new(1,-10,0,0);hint.Size=UDim2.new(0,84,1,0);hint.TextTransparency=1
   local rim = createInstance('UIStroke', {
     Parent = row,
     Color = R.WHITE,
     Transparency = 1,
     ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
   })
   tween(row,R.FAST,{BackgroundTransparency=.92})
   tween(rim,R.QUICK,{Transparency=.84})
   tween(box,R.QUICK,{TextTransparency=0})
   tween(hint,R.QUICK,{TextTransparency=0})
   box:GetPropertyChangedSignal('Text'):Connect(function()
    if #box.Text>40 then box.Text=box.Text:sub(1,40)end
   end)
   function ed.finish(save)
    if ed.done then return end
    ed.done=true
    if M.editing==ed then M.editing=nil end
    if save then
     local before=R.title(it.name)
     R.setTitle(it.name,box.Text)
     local after=R.title(it.name)
     R.closeMenu()
     if R.G then R.G.paintAll()end
     R.repaint()
     if after~=before then _nvL.notify('Reanim',after==it.name and'Name reset to '..after:sub(1,24)or'Renamed to '..after:sub(1,24))end
     return
    end
    tween(box,R.FAST,{TextTransparency=1})
    tween(hint,R.FAST,{TextTransparency=1})
    tween(rim,R.FAST,{Transparency=1})
    tween(label,R.QUICK,{TextTransparency=0})
    tween(row,R.FAST,{BackgroundTransparency=1})
    task.delay(.2,function()box:Destroy();hint:Destroy();rim:Destroy()end)
   end
   box.FocusLost:Connect(function(enter)ed.finish(enter)end)
   task.defer(function()
    if ed.done or not box.Parent then return end
    box:CaptureFocus()
    box.SelectionStart=1
    box.CursorPosition=#box.Text+1
   end)
  end
  function R.closeMenu(instant)
   local ed=M.editing
   if ed then
    M.editing=nil
    ed.done=true
    if ed.box then pcall(function()ed.box:ReleaseFocus()end)end
   end
   if R.listening and tostring(R.listening.bind):sub(1,5)=='anim:'then R.stopListen()end
   local t=M.tile
   M.tile=nil
   if t and t.more then tween(t.more,R.FAST,{ImageTransparency=1})end
   catcher.Visible=false
   if not menu.Visible then return end
   local tok={}
   M.tok=tok
   if instant then menu.Visible=false;menu.GroupTransparency=1; return end
   tween(menu,R.FAST,{GroupTransparency=1})
   task.delay(.15,function()if M.tok==tok then menu.Visible=false end end)
  end
  catcher.Activated:Connect(function()R.closeMenu()end)
  catcher.MouseButton2Click:Connect(function()R.closeMenu()end)
  function R.openMenu(t,anchor)
   local it=t.item
   if not it then return end
   R.closeMenu(true)
   M.tile=t;M.tok={}
   for _,r in M.rows do r:Destroy()end
   table.clear(M.rows)
   local G=R.G
   local entries={}
   local playing=state.reanimCurrentName==it.name
   local fav=R.isFav(it.name)
   entries[#entries+1]={playing and'stop'or'play',playing and'Stop'or'Play',function()R.playToggle(it)end,nil,nil,R.TINT.teal[2]}
   entries[#entries+1]={'star',fav and'Remove from favorites'or'Add to favorites',function()
    R.toggleFav(it)
    if G.source=='favs'then G.refilter(true)end
   end,nil,nil,fav and R.TINT.yellow[2]or nil}
   local slot=R.favSlot(it.name)
   entries[#entries+1]={'keyboard','Set key',nil,slot and R.short(slot)or'None','key'}
   entries[#entries+1]={'edit','Rename',nil,nil,'rename'}
   if R.titles[it.name]then
    entries[#entries+1]={'reset','Reset name',function()
     R.setTitle(it.name,nil)
     _nvL.notify('Reanim','Name reset to '..it.name:sub(1,24))
    end}
   end
   entries[#entries+1]={sep=true}
   for _,s in R.SLOTS do
    local cur=state.stateAnims[s[1]]
    local isOn=cur~=nil and cur.name==it.name
    entries[#entries+1]={isOn and'check'or s[3],(isOn and'Stop using for 'or'Use for ')..s[2]:lower(),function()R.assignState(s[1],it)end,nil,nil,s[5][2]}
   end
   if R.inList(state.customItems,it)then
    entries[#entries+1]={sep=true}
    entries[#entries+1]={'clear','Delete file',function()R.deleteCustom(it);G.refilter(true)end,nil,'danger'}
   end
   M.render(entries,anchor,it)
  end
  function R.openList(anchor,entries)
   R.closeMenu(true)
   M.tok={}
   for _,r in M.rows do r:Destroy()end
   table.clear(M.rows)
   M.render(entries,anchor,nil)
  end
  function M.render(entries,anchor,it)
   local G=R.G
   local y=6
   for _,e in entries do
    if e.sep then
     local rule=R.frame(menu,'Divider',402)
     rule.BackgroundColor3=R.WHITE;rule.BackgroundTransparency=.93
     rule.Position=UDim2.fromOffset(16,y+4);rule.Size=UDim2.new(1,-32,0,1)
     M.rows[#M.rows+1]=rule
     y+=9
     continue
    end
    local b = createInstance('TextButton', {
      Parent = menu,
      Text = '',
      AutoButtonColor = false,
      BackgroundColor3 = R.WHITE,
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Position = UDim2.fromOffset(6,y),
      Size = UDim2.new(1,-12,0,32),
      ZIndex = 402,
    });R.round(b,10)
    local danger=e[5]=='danger'
    local col=danger and R.TINT.red[2]or C.TEXT
    local iconRest=danger and col or e[6]or R.SUBTLE
    local iconHover=danger and col or e[6]or C.TEXT
    if danger then b.BackgroundColor3=R.TINT.red[2]end
    local ic=R.icon(b,e[1],14,iconRest,403);ic.AnchorPoint=Vector2.new(0,.5);ic.Position=UDim2.new(0,10,.5,0)
    local l=R.bold(b,e[2],12,403);l.TextColor3=col;l.Position=UDim2.fromOffset(34,0);l.Size=UDim2.new(1,-44,1,0)
    local v
    if e[4]then
     v=R.note(b,e[4],11,403,Enum.TextXAlignment.Right);v.AnchorPoint=Vector2.new(1,0);v.Position=UDim2.new(1,-10,0,0);v.Size=UDim2.new(0,80,1,0)
     l.Size=UDim2.new(1,-124,1,0)
    end
    b.MouseEnter:Connect(function()
     tween(b,R.FAST,{BackgroundTransparency=danger and .86 or .93})
     tween(ic,R.FAST,{ImageColor3=iconHover})
    end)
    b.MouseLeave:Connect(function()
     if M.editing and M.editing.row==b then return end
     tween(b,R.FAST,{BackgroundTransparency=1})
     tween(ic,R.FAST,{ImageColor3=iconRest})
    end)
    b.Activated:Connect(function()
     if e[5]=='key'then
      if v then v.Text='Press a key';v.TextColor3=C.TEXT end
      R.listenAnim(it,function()R.closeMenu();G.paintAll()end)
      return
     end
     if e[5]=='rename'then
      M.rename(b,l,it)
      return
     end
     R.closeMenu()
     if e[3]then pcall(e[3])end
     if G then G.paintAll()end
     R.repaint()
    end)
    M.rows[#M.rows+1]=b
    y+=32
   end
   local h=y+6
   menu.Size=UDim2.fromOffset(212,h)
   local s=R.scaleOf()
   local rel=(anchor.AbsolutePosition-panel.AbsolutePosition)/s
   local pw,ph=panel.AbsoluteSize.X/s,panel.AbsoluteSize.Y/s
   local x=math.clamp(rel.X+anchor.AbsoluteSize.X/s-212,10,math.max(10,pw-222))
   local yy=rel.Y+anchor.AbsoluteSize.Y/s+4
   if yy+h>ph-10 then yy=rel.Y-h-4 end
   yy=math.clamp(yy,10,math.max(10,ph-h-10))
   local op=_G._nv_getUiOpacity and _G._nv_getUiOpacity('pop')or 1
   backing.BackgroundTransparency=op>=.999 and 1 or .38
   menu.Position=UDim2.fromOffset(x,yy+(yy<rel.Y and 6 or -6))
   menu.Visible=true;catcher.Visible=true;menu.GroupTransparency=1
   tween(menu,R.QUICK,{GroupTransparency=0,Position=UDim2.fromOffset(x,yy)})
  end
 end)() end

 do (function()
  local page=R.newPage('states')
  local sc=R.scrollPage(page)
  local grp=R.group(sc,R.Z+2);grp.Size=UDim2.new(1,0,0,3*60)
  local rows={}
  for i,s in R.SLOTS do
   local row = createInstance('TextButton', {
     Parent = grp,
     Name = s[1],
     Text = '',
     AutoButtonColor = false,
     BorderSizePixel = 0,
     BackgroundColor3 = R.WHITE,
     BackgroundTransparency = 1,
     Position = UDim2.fromOffset(0,(i-1)*60),
     Size = UDim2.new(1,0,0,60),
     ZIndex = R.Z+3,
   });R.round(row,20)
   local tile,t,sub=R.head(row,s[3],s[5],s[2],s[4],76)
   tile.Position=UDim2.fromOffset(16,12);t.Position=UDim2.fromOffset(62,13);sub.Position=UDim2.fromOffset(62,31)
   t.Size=UDim2.new(1,-62-76,0,16);sub.Size=UDim2.new(1,-62-76,0,14)
   local chev=R.icon(row,'chevronright',12,R.SUBTLE,R.Z+5);chev.AnchorPoint=Vector2.new(1,.5);chev.Position=UDim2.new(1,-16,.5,0)
   local clr=R.soft(row,13,nil,R.Z+5);clr.AnchorPoint=Vector2.new(1,.5);clr.Position=UDim2.new(1,-38,.5,0);clr.Size=UDim2.fromOffset(26,26);clr.Visible=false
   R.center(R.icon(clr,'clear',11,C.TEXT,R.Z+7))
   row.MouseEnter:Connect(function()tween(row,R.FAST,{BackgroundTransparency=.96})end)
   row.MouseLeave:Connect(function()tween(row,R.FAST,{BackgroundTransparency=1})end)
   row.Activated:Connect(function()R.pickSlot=s[1];R.show('pick')end)
   clr.Activated:Connect(function()R.assignState(s[1],nil)end)
   if i<#R.SLOTS then R.rule(grp,i*60,62,R.Z+4)end
   rows[s[1]]={sub=sub,clear=clr,desc=s[4],tile=tile}
  end
  local note=R.note(sc,'States play on their own while you are reanimated. Anything you play from the library takes over until you stop it.',11,R.Z+2)
  note.Position=UDim2.fromOffset(16,3*60+10);note.Size=UDim2.new(1,-32,0,44);note.TextWrapped=true;note.TextYAlignment=Enum.TextYAlignment.Top
  local T={}
  do
   local y=3*60+52
   R.caption(sc,'Transitions',y)
   local g=R.group(sc,R.Z+2);g.Position=UDim2.fromOffset(0,y+22);g.Size=UDim2.new(1,0,0,60+48)
   local hit = createInstance('TextButton', {
     Parent = g,
     Name = 'Hit',
     Text = '',
     AutoButtonColor = false,
     BackgroundColor3 = R.WHITE,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.new(1,0,0,60),
     ZIndex = R.Z+3,
   });R.round(hit,20)
   hit.MouseEnter:Connect(function()tween(hit,R.FAST,{BackgroundTransparency=.97})end)
   hit.MouseLeave:Connect(function()tween(hit,R.FAST,{BackgroundTransparency=1})end)
   T.tile=R.head(g,'transition',R.TINT.purple,'Smooth transitions','Ease into the next animation',84)
   local setSw,track=R.switch(g,R.Z+5);track.Position=UDim2.new(1,-16,0,30)
   T.setSw=setSw
   local function flip()
    if state.setBlend then state.setBlend(not state.blendOn)end
    R.paintStates(true)
   end
   hit.Activated:Connect(flip);track.Activated:Connect(flip)
   local r=R.frame(g,'Style',R.Z+3);r.Position=UDim2.fromOffset(0,60);r.Size=UDim2.new(1,0,0,48)
   local t=R.bold(r,'Style',13,R.Z+4);t.Position=UDim2.fromOffset(16,8);t.Size=UDim2.new(1,-16-150,0,16)
   local n=R.note(r,'How moves blend together',11,R.Z+4);n.Position=UDim2.fromOffset(16,26);n.Size=UDim2.new(1,-16-150,0,14)
   R.rule(g,60,16,R.Z+4)
   local rest,down=UDim2.fromOffset(112,28),UDim2.fromOffset(106,26)
   local b=R.soft(r,14,nil,R.Z+5,true);b.AnchorPoint=Vector2.new(.5,.5);b.Position=UDim2.new(1,-16-56,.5,0);b.Size=rest
   R.tap(b,rest,down)
   local l=R.bold(b,'Smooth',11,R.Z+7);l.Position=UDim2.fromOffset(12,0);l.Size=UDim2.new(1,-36,1,0)
   local chev=R.icon(b,'chevrondown',11,R.SUBTLE,R.Z+7);chev.AnchorPoint=Vector2.new(1,.5);chev.Position=UDim2.new(1,-10,.5,0)
   T.style={button=b,label=l,title=t,note=n,chev=chev}
   b.Activated:Connect(function()
    local entries={}
    for _,st in state.BLEND_STYLES or {}do
     local on=state.blendStyle==st[1]
     entries[#entries+1]={on and'check'or st[4]or'transition',st[2],function()
      if state.setBlend then state.setBlend(true,st[1])end
      R.paintStates(true)
     end,nil,nil,on and R.accent()or nil}
    end
    R.openList(b,entries)
   end)
  end
  local function styleOf()
   for _,st in state.BLEND_STYLES or {}do if st[1]==state.blendStyle then return st end end
   return nil
  end
  local lastSig
  function R.paintStates(force)
   local on=state.blendOn==true
   local sig=R.stateSig()..R.accent():ToHex()..tostring(on)..tostring(state.blendStyle)
   if sig==lastSig and not force then return end
   lastSig=sig
   for _,s in R.SLOTS do
    local r=rows[s[1]]
    local a=state.stateAnims and state.stateAnims[s[1]]
    r.sub.Text=a and R.title(a.name)or r.desc
    r.sub.TextColor3=a and C.TEXT or R.SUBTLE
    r.clear.Visible=a~=nil
    R.lightTile(r.tile,a~=nil)
   end
   T.setSw(on)
   R.lightTile(T.tile,on)
   local st=styleOf()
   local name=st and st[2]or'Smooth'
   local desc=st and st[3]or'How moves blend together'
   if T.style.label.Text~=name then T.style.label.Text=name end
   if T.style.note.Text~=desc then T.style.note.Text=desc end
   T.style.label.TextColor3=on and C.TEXT or R.SUBTLE
   T.style.title.TextColor3=on and C.TEXT or R.SUBTLE
  end
  R.onShow.states=function()R.paintStates(true)end
 end)() end

 do (function()
  local page=R.newPage('record')
  local sc=R.scrollPage(page)
  local P={}
  R.RP=P
  local top=R.group(sc,R.Z+2);top.Size=UDim2.new(1,0,0,104)
  local recTile,_,sub=R.head(top,'record',R.TINT.red,'Record motion','',94)
  P.tile=recTile
  P.sub=sub
  local go=R.soft(top,15,nil,R.Z+4);go.AnchorPoint=Vector2.new(1,.5);go.Position=UDim2.new(1,-16,0,30);go.Size=UDim2.fromOffset(72,30)
  local goText=R.bold(go,'Start',12,R.Z+6,Enum.TextXAlignment.Center);goText.Size=UDim2.fromScale(1,1);goText.TextColor3=C.TEXT
  go.Activated:Connect(function()
   if not state.recordActive and R.TR and R.TR.blockedByMimic and R.TR.blockedByMimic()then return end
   if state.toggleRecording then pcall(state.toggleRecording)end;R.repaint()
  end)
  P.go,P.goText=go,goText
  R.rule(top,60,16,R.Z+3)
  local kl=R.bold(top,'Shortcut key',13,R.Z+4);kl.Position=UDim2.fromOffset(16,60);kl.Size=UDim2.new(1,-134,0,44)
  local key=R.keyPill(top,R.Z+4);key.button.Position=UDim2.new(1,-16,0,82)
  key.button.Activated:Connect(function()R.listenPlay('record',true)end)
  P.key=key
  R.caption(sc,'Recent recordings',118)
  local list=R.group(sc,R.Z+2);list.Position=UDim2.fromOffset(0,140);list.Size=UDim2.new(1,0,0,76)
  function R.recentSig()
   local parts={#(state.customItems or {})}
   for _,rec in state.recentRecordings or {} do parts[#parts+1]=tostring(rec.path)end
   return table.concat(parts,'|')
  end
  function R.refreshRecent()
   for _,c in list:GetChildren() do if c:IsA('GuiObject')then c:Destroy()end end
   P.sig=R.recentSig()
   local recs=state.recentRecordings or {}
   local n=math.min(3,#recs)
   if n==0 then
    list.Size=UDim2.new(1,0,0,76)
    local ic=R.icon(list,'record',20,R.SUBTLE,R.Z+3);ic.AnchorPoint=Vector2.new(.5,0);ic.Position=UDim2.new(.5,0,0,16)
    local l=R.note(list,'Nothing recorded yet',12,R.Z+3,Enum.TextXAlignment.Center);l.Position=UDim2.fromOffset(0,44);l.Size=UDim2.new(1,0,0,16)
    return
   end
   list.Size=UDim2.new(1,0,0,n*52)
   for i=1,n do
    local rec=recs[i]
    local row = createInstance('TextButton', {
      Parent = list,
      Text = '',
      AutoButtonColor = false,
      BackgroundColor3 = R.WHITE,
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Position = UDim2.fromOffset(0,(i-1)*52),
      Size = UDim2.new(1,0,0,52),
      ZIndex = R.Z+3,
    });R.round(row,20)
    row.MouseEnter:Connect(function()tween(row,R.FAST,{BackgroundTransparency=.95})end)
    row.MouseLeave:Connect(function()tween(row,R.FAST,{BackgroundTransparency=1})end)
    local play=R.soft(row,8,nil,R.Z+4);play.Position=UDim2.fromOffset(16,10);play.Size=UDim2.fromOffset(32,32)
    R.center(R.icon(play,'play',12,C.TEXT,R.Z+6))
    local nm=R.bold(row,tostring(rec.name or'Recording'),13,R.Z+4);nm.Position=UDim2.fromOffset(60,10);nm.Size=UDim2.new(1,-144,0,16)
    local inC=R.inCustom(rec)
    local meta=R.note(row,R.fmt(rec.duration)..(inC and', in Custom'or''),11,R.Z+4);meta.Position=UDim2.fromOffset(60,28);meta.Size=UDim2.new(1,-144,0,14)
    local add=R.soft(row,15,nil,R.Z+4);add.AnchorPoint=Vector2.new(1,.5);add.Position=UDim2.new(1,-52,.5,0);add.Size=UDim2.fromOffset(30,30)
    R.center(R.icon(add,inC and'check'or'add',13,inC and R.TINT.teal[2]or C.TEXT,R.Z+6))
    local del=R.soft(row,15,nil,R.Z+4);del.AnchorPoint=Vector2.new(1,.5);del.Position=UDim2.new(1,-16,.5,0);del.Size=UDim2.fromOffset(30,30)
    local di=R.center(R.icon(del,'clear',12,C.TEXT,R.Z+6))
    del.MouseEnter:Connect(function()tween(di,R.FAST,{ImageColor3=R.TINT.red[2]})end)
    del.MouseLeave:Connect(function()tween(di,R.FAST,{ImageColor3=C.TEXT})end)
    local function playIt()
     if R.TR and R.TR.mimicOn and R.TR.mimicOn()then _G._reanimAPI.mimic_stop('Mimic off')end
     pcall(function()
      if state.playAnim then state.playAnim(rec.name,rec.path)elseif state.reanimPlayLocal then state.reanimPlayLocal(rec.path)end
     end)
    end
    row.Activated:Connect(playIt);play.Activated:Connect(playIt)
    add.Activated:Connect(function()if state.addRecordingToCustom then state.addRecordingToCustom(rec)end end)
    del.Activated:Connect(function()if state.deleteRecentRecording then state.deleteRecentRecording(rec)end end)
    if i<n then R.rule(list,i*52,56,R.Z+4)end
   end
  end
  local orig=state.refreshRecordedList
  state.refreshRecordedList=function(...)
   if orig then pcall(orig,...)end
   pcall(R.refreshRecent)
  end
  function R.paintRecord()
   local rec=state.recordActive==true
   R.lightTile(P.tile,rec)
   if P.on~=rec then
    P.on=rec;goText.Text=rec and'Stop'or'Start'
    tween(goText,R.QUICK,{TextColor3=rec and R.TINT.red[2]or C.TEXT})
   end
   local s=rec and('Recording '..R.fmt(R.recElapsed()))or(state.reanimActive and'Saves up to one minute'or'Reanimate first')
   if sub.Text~=s then sub.Text=s end
   R.paintKey(key,'record')
   if R.recentSig()~=P.sig then R.refreshRecent()end
  end
  R.onShow.record=function()R.refreshRecent();R.paintRecord()end
 end)() end

 do (function()
  local K=require('../features/keyframeRecorder')()
  _G._nv_keyframeRecorder=K
  local page=R.newPage('copy')
  local sc=R.scrollPage(page)
  local P={ver=0}
  R.KP=P
  local top=R.group(sc,R.Z+2);top.Size=UDim2.new(1,0,0,120)
  local copyTile,title,sub=R.head(top,'spectate',R.TINT.purple,'Keyframe recorder','',94)
  P.tile=copyTile
  local go=R.soft(top,15,nil,R.Z+4);go.AnchorPoint=Vector2.new(1,.5);go.Position=UDim2.new(1,-16,0,30);go.Size=UDim2.fromOffset(72,30)
  local goText=R.bold(go,'Record',12,R.Z+6,Enum.TextXAlignment.Center);goText.Size=UDim2.fromScale(1,1);goText.TextColor3=C.TEXT
  R.rule(top,60,16,R.Z+3)
  local field=R.frame(top,'Player',R.Z+3);field.BackgroundColor3=R.WHITE;field.BackgroundTransparency=.93;R.round(field,8)
  field.Position=UDim2.fromOffset(16,72);field.Size=UDim2.new(1,-32,0,36)
  local fIcon=R.icon(field,'person',15,R.SUBTLE,R.Z+4);fIcon.AnchorPoint=Vector2.new(.5,.5);fIcon.Position=UDim2.new(0,18,.5,0)
  local box = createInstance('TextBox', {
    Parent = field,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.fromOffset(46,0),
    Size = UDim2.new(1,-58,1,0),
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = C.TEXT,
    PlaceholderColor3 = R.HINT,
    PlaceholderText = 'Names, separated by commas',
    Text = '',
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = R.Z+5,
  })
  P.box,P.go=box,go
  P.rows,P.MAX=({}),8
  local liveCap=R.caption(sc,'Recording now',134);liveCap.TextTransparency=1
  local live=R.group(sc,R.Z+2);live.Position=UDim2.fromOffset(0,156);live.Size=UDim2.new(1,0,0,0);live.ClipsDescendants=true;live.Visible=false
  local savedCap=R.caption(sc,'Saved recordings',134)
  local list=R.group(sc,R.Z+2);list.Position=UDim2.fromOffset(0,156);list.Size=UDim2.new(1,0,0,76)
  local function put(o,props,animated)
   if animated then tween(o,R.SETTLE,props)else for k,v in props do o[k]=v end end
  end
  function P.flow(animated)
   local n=#P.rows
   for i,r in P.rows do
    put(r.row,{Position=UDim2.fromOffset(0,(i-1)*48)},animated)
    r.rule.Visible=i<n
   end
   put(liveCap,{TextTransparency=n>0 and 0 or 1},animated)
   if n>0 then live.Visible=true
   else task.delay(animated and .36 or 0,function()if #P.rows==0 then live.Visible=false end end)end
   put(live,{Size=UDim2.new(1,0,0,n*48)},animated)
   local y=n>0 and 156+n*48+14 or 134
   put(savedCap,{Position=UDim2.fromOffset(16,y)},animated)
   put(list,{Position=UDim2.fromOffset(0,y+22)},animated)
  end
  function P.recording(plr)
   for _,r in P.rows do if r.s.player==plr then return true end end
   return false
  end
  function P.targets(text)
   local Players=game:GetService('Players')
   local out,seen={},{}
   local raw=tostring(text or'')
   if raw:lower():match('^%s*all%s*$')or raw:lower():match('^%s*everyone%s*$')then
    for _,plr in Players:GetPlayers() do if plr~=Players.LocalPlayer then out[#out+1]=plr end end
    return out
   end
   for piece in raw:gmatch('[^,]+')do
    local plr=K.findPlayer(piece)
    if plr and not seen[plr]then seen[plr]=true;out[#out+1]=plr end
   end
   return out
  end
  function P.fresh(text)
   local out={}
   for _,plr in P.targets(text) do if not P.recording(plr)then out[#out+1]=plr end end
   return out
  end
  function P.addRow(s)
   local row = createInstance('CanvasGroup', {
     Parent = live,
     Name = 'Live',
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.new(1,0,0,48),
     ZIndex = R.Z+3,
     GroupTransparency = 1,
   })
   row.Position=UDim2.fromOffset(0,#P.rows*48-8)
   local dot=R.frame(row,'Dot',R.Z+4);dot.BackgroundTransparency=0;dot.BackgroundColor3=R.TINT.red[2]
   dot.AnchorPoint=Vector2.new(.5,.5);dot.Position=UDim2.new(0,24,.5,0);dot.Size=UDim2.fromOffset(8,8);R.round(dot)
   local nm=R.bold(row,'@'..s.player.Name,13,R.Z+4);nm.Position=UDim2.fromOffset(42,8);nm.Size=UDim2.new(1,-100,0,16)
   local meta=R.note(row,'0:00',11,R.Z+4);meta.Position=UDim2.fromOffset(42,26);meta.Size=UDim2.new(1,-100,0,14)
   local rest,down=UDim2.fromOffset(30,30),UDim2.fromOffset(27,27)
   local stop=R.soft(row,15,nil,R.Z+4,true);stop.AnchorPoint=Vector2.new(.5,.5);stop.Position=UDim2.new(1,-29,.5,0);stop.Size=rest
   R.tap(stop,rest,down)
   local si=R.center(R.icon(stop,'stop',12,C.TEXT,R.Z+6))
   stop.MouseEnter:Connect(function()tween(si,R.FAST,{ImageColor3=R.TINT.red[2]})end)
   stop.MouseLeave:Connect(function()tween(si,R.FAST,{ImageColor3=C.TEXT})end)
   stop.Activated:Connect(function()s.stop()end)
   local rule=R.rule(row,47,42,R.Z+4)
   P.rows[#P.rows+1]={s=s,row=row,meta=meta,rule=rule}
   P.flow(true)
   tween(row,TweenInfo.new(.36,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,0,false,.05),{GroupTransparency=0})
  end
  function P.dropRow(s)
   for i,r in P.rows do
    if r.s==s then
     table.remove(P.rows,i)
     tween(r.row,R.FAST,{GroupTransparency=1,Position=r.row.Position-UDim2.fromOffset(0,6)})
     task.delay(.1,function()P.flow(true)end)
     task.delay(.5,function()r.row:Destroy()end)
     return
    end
   end
  end
  local function sig()return P.ver..'|'..#(state.customItems or {})end
  function P.refresh()
   for _,c in list:GetChildren() do if c:IsA('GuiObject')then c:Destroy()end end
   P.sig=sig()
   local recs=K.list()
   P.recs=recs
   local n=#recs
   if n==0 then
    list.Size=UDim2.new(1,0,0,76)
    local ic=R.icon(list,'spectate',20,R.SUBTLE,R.Z+3);ic.AnchorPoint=Vector2.new(.5,0);ic.Position=UDim2.new(.5,0,0,16)
    local l=R.note(list,'Nothing copied yet',12,R.Z+3,Enum.TextXAlignment.Center);l.Position=UDim2.fromOffset(0,44);l.Size=UDim2.new(1,0,0,16)
    return
   end
   list.Size=UDim2.new(1,0,0,n*52)
   for i,rec in recs do
    local row = createInstance('TextButton', {
      Parent = list,
      Text = '',
      AutoButtonColor = false,
      BackgroundColor3 = R.WHITE,
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      Position = UDim2.fromOffset(0,(i-1)*52),
      Size = UDim2.new(1,0,0,52),
      ZIndex = R.Z+3,
    });R.round(row,20)
    row.MouseEnter:Connect(function()tween(row,R.FAST,{BackgroundTransparency=.95})end)
    row.MouseLeave:Connect(function()tween(row,R.FAST,{BackgroundTransparency=1})end)
    local play=R.soft(row,8,nil,R.Z+4);play.Position=UDim2.fromOffset(16,10);play.Size=UDim2.fromOffset(32,32)
    R.center(R.icon(play,'play',12,C.TEXT,R.Z+6))
    local nm=R.bold(row,rec.name,13,R.Z+4);nm.Position=UDim2.fromOffset(60,10);nm.Size=UDim2.new(1,-144,0,16)
    local inC=R.inCustom(rec)
    local meta=R.fmt(rec.duration)..(rec.player and(', @'..tostring(rec.player))or'')..(rec.rig=='R6'and', R6'or'')..(inC and', in Custom'or'')
    local mt=R.note(row,meta,11,R.Z+4);mt.Position=UDim2.fromOffset(60,28);mt.Size=UDim2.new(1,-144,0,14)
    local add=R.soft(row,15,nil,R.Z+4);add.AnchorPoint=Vector2.new(1,.5);add.Position=UDim2.new(1,-52,.5,0);add.Size=UDim2.fromOffset(30,30)
    R.center(R.icon(add,inC and'check'or'add',13,inC and R.TINT.teal[2]or C.TEXT,R.Z+6))
    local del=R.soft(row,15,nil,R.Z+4);del.AnchorPoint=Vector2.new(1,.5);del.Position=UDim2.new(1,-16,.5,0);del.Size=UDim2.fromOffset(30,30)
    local di=R.center(R.icon(del,'clear',12,C.TEXT,R.Z+6))
    del.MouseEnter:Connect(function()tween(di,R.FAST,{ImageColor3=R.TINT.red[2]})end)
    del.MouseLeave:Connect(function()tween(di,R.FAST,{ImageColor3=C.TEXT})end)
    local function playIt()
     if not state.reanimActive then _nvL.notify('Reanim','Reanimate first'); return end
     R.playToggle({name=rec.name,url=rec.path})
    end
    row.Activated:Connect(playIt);play.Activated:Connect(playIt)
    add.Activated:Connect(function()if state.addRecordingToCustom then state.addRecordingToCustom(rec)end end)
    del.Activated:Connect(function()
     if state.reanimCurrentName==rec.name and state.stopCurrent then pcall(state.stopCurrent)end
     if R.last and R.last.url==rec.path then R.last=nil end
     K.remove(rec)
     if state.localAnimCache then state.localAnimCache[rec.path]=nil end
     P.ver+=1;P.refresh()
     _nvL.notify('Reanim','Deleted '..rec.name:sub(1,24))
    end)
    if i<n then R.rule(list,i*52,56,R.Z+4)end
   end
  end
  local function finish(s)
   P.dropRow(s)
   local kfs,why=s.build()
   if not kfs then _nvL.notify('Reanim','@'..s.player.Name..': '..(why or'Recording too short'));R.repaint(); return end
   local rec,err=K.save(s.player.Name..' '..os.date('%H-%M-%S'),kfs,{player=s.player.Name,rig=s.rig})
   if not rec then _nvL.notify('Reanim','Save failed: '..tostring(err));R.repaint(); return end
   if state.localAnimCache then state.localAnimCache[rec.path]=nil end
   P.ver+=1;P.refresh()
   _nvL.notify('Reanim','Saved '..rec.name:sub(1,24))
   R.repaint()
  end
  function P.go()
   local text=box.Text
   local typed=text:match('%S')~=nil
   local fresh=P.fresh(text)
   if #fresh>0 and R.TR and R.TR.blockedByMimic and R.TR.blockedByMimic()then return end
   if #fresh==0 then
    if not typed and #P.rows>0 then
     for _,r in table.clone(P.rows) do r.s.stop()end
     return
    end
    _nvL.notify('Reanim',(not typed and'Type a username first')or(#P.targets(text)>0 and'Already recording them')or'No player matches')
    return
   end
   local started=0
   for _,plr in fresh do
    if #P.rows>=P.MAX then _nvL.notify('Reanim','Up to '..P.MAX..' players at once'); break end
    local s,err=K.start(plr)
    if s then
     s.onStop=finish
     P.addRow(s)
     started+=1
    else
     _nvL.notify('Reanim','@'..plr.Name..': '..tostring(err))
    end
   end
   if started>0 then box.Text=''end
   R.repaint()
  end
  go.Activated:Connect(P.go)
  box.FocusLost:Connect(function(enter)
   if enter then P.go(); return end
   local names={}
   for _,plr in P.targets(box.Text) do names[#names+1]=plr.Name end
   if #names>0 and not box.Text:lower():match('^%s*all%s*$')and not box.Text:lower():match('^%s*everyone%s*$')then box.Text=table.concat(names,', ')end
  end)
  function R.paintCopy()
   local n=#P.rows
   R.lightTile(P.tile,n>0)
   local text=box.Text
   local typed=text:match('%S')~=nil
   local fresh=typed and P.fresh(text)or {}
   local stopAll=n>0 and not typed
   local label=stopAll and'Stop all'or'Record'
   if goText.Text~=label then
    goText.Text=label
    tween(goText,R.QUICK,{TextColor3=stopAll and R.TINT.red[2]or C.TEXT})
   end
   local t=(n==1 and'Recording '..R.fmt(P.rows[1].s.elapsed))or(n>1 and'Recording '..n..' players')or'Keyframe recorder'
   local u
   if typed then
    if #fresh>0 then
     local names={}
     for i,plr in fresh do if i<=3 then names[#names+1]='@'..plr.Name end end
     u='Ready: '..table.concat(names,', ')..(#fresh>3 and(' and '..(#fresh-3)..' more')or'')
    else
     u=#P.targets(text)>0 and'Already recording them'or'No player matches'
    end
   else
    u=n>0 and'Add more names anytime'or'Type one or more names'
   end
   if title.Text~=t then title.Text=t end
   if sub.Text~=u then sub.Text=u end
   for _,r in P.rows do
    local m=R.fmt(r.s.elapsed)..(r.s.rig=='R6'and', R6'or'')..(K.protected(r.s)and', protector ignored'or'')
    if r.meta.Text~=m then r.meta.Text=m end
   end
   if P.sig~=sig()then P.refresh()end
  end
  R.onShow.copy=function()P.refresh();R.paintCopy()end
 end)() end

 do (function()
  R.LIMB={larm={'left','arm','target'},rarm={'right','arm','target'},lleg={'left','leg','walk'},rleg={'right','leg','walk'},
   head={'','head','person'},torso={'','body','personheart'}}
  function R.limbWords()
   local g=R.LIMB[state.liveGroup or'rarm']or R.LIMB.rarm
   local segs=R.liveSegs()
   local _,seg=R.livePart()
   local w
   if #segs<=1 or not seg then w=g[2]
   elseif seg=='Hand'or seg=='Foot'then w=seg:lower()
   else w=seg:lower()..' '..g[2]end
   return g[1]~=''and(g[1]..' '..w)or w
  end
  local page=R.newPage('live')
  local sc=R.scrollPage(page)
  local L={cells={},segs={},open=false}
  R.LV=L
  local top=R.group(sc,R.Z+2);top.Size=UDim2.new(1,0,0,60)
  local function toggle()
   if not state.liveActive and R.TR and R.TR.blockedByMimic and R.TR.blockedByMimic()then return end
   if state.toggleLive then pcall(state.toggleLive)end;R.repaint()
  end
  local hit = createInstance('TextButton', {
    Parent = top,
    Name = 'Hit',
    Text = '',
    AutoButtonColor = false,
    BackgroundColor3 = R.WHITE,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1,1),
    ZIndex = R.Z+3,
  });R.round(hit,16)
  hit.MouseEnter:Connect(function()tween(hit,R.FAST,{BackgroundTransparency=.97})end)
  hit.MouseLeave:Connect(function()tween(hit,R.FAST,{BackgroundTransparency=1})end)
  hit.Activated:Connect(toggle)
  L.tile=R.head(top,'live',R.TINT.purple,'Live mode','Move your limbs with the mouse',64)
  local setSw,track=R.switch(top,R.Z+5);track.Position=UDim2.new(1,-16,.5,0)
  track.Activated:Connect(toggle)
  L.setSw=setSw
  L.hint=R.note(sc,'',12,R.Z+3);L.hint.Position=UDim2.fromOffset(16,70);L.hint.Size=UDim2.new(1,-32,0,32)
  L.hint.TextWrapped=true;L.hint.TextYAlignment=Enum.TextYAlignment.Top;L.hint.TextTruncate=Enum.TextTruncate.None
  L.limbCap=R.caption(sc,'Pick a limb',0)
  L.limbs=R.frame(sc,'Limbs',R.Z+2);L.limbs.Size=UDim2.new(1,0,0,76)
  local ORDER={'larm','head','rarm','lleg','torso','rleg'}
  local NAMES={larm='L Arm',head='Head',rarm='R Arm',lleg='L Leg',torso='Body',rleg='R Leg'}
  for i,id in ORDER do
   local c,r=(i-1)%3,math.floor((i-1)/3)
   local b=R.soft(L.limbs,12,nil,R.Z+3);b.Position=UDim2.new(c/3,c*8/3,0,r*42);b.Size=UDim2.new(1/3,-16/3,0,34)
   local ic=R.icon(b,R.LIMB[id][3],14,C.TEXT,R.Z+5);ic.AnchorPoint=Vector2.new(0,.5);ic.Position=UDim2.new(0,12,.5,0)
   local l=R.bold(b,NAMES[id],12,R.Z+5);l.Position=UDim2.fromOffset(32,0);l.Size=UDim2.new(1,-38,1,0)
   b.Activated:Connect(function()if state.setLiveGroup then state.setLiveGroup(id)end;R.repaint()end)
   L.cells[id]={button=b,label=l,icon=ic}
  end
  L.segCap=R.caption(sc,'Which part',0)
  L.segRow=R.frame(sc,'Parts',R.Z+2);L.segRow.Size=UDim2.new(1,0,0,30)
  for i=1,3 do
   local b=R.soft(L.segRow,12,nil,R.Z+3);b.Size=UDim2.fromOffset(10,30);b.Visible=false
   local l=R.bold(b,'',12,R.Z+5,Enum.TextXAlignment.Center);l.Size=UDim2.fromScale(1,1)
   b.Activated:Connect(function()if state.setLiveSeg then state.setLiveSeg(i)end;R.repaint()end)
   L.segs[i]={button=b,label=l}
  end
  local more=R.soft(sc,14,nil,R.Z+2);more.Name='MoreOptions';more.Size=UDim2.new(1,0,0,44)
  local mi=R.icon(more,'settings',15,R.SUBTLE,R.Z+4);mi.AnchorPoint=Vector2.new(0,.5);mi.Position=UDim2.new(0,14,.5,0)
  local ml=R.bold(more,'More options',13,R.Z+4);ml.Position=UDim2.fromOffset(40,0);ml.Size=UDim2.new(1,-80,1,0)
  L.chev=R.icon(more,'chevrondown',12,R.SUBTLE,R.Z+4);L.chev.AnchorPoint=Vector2.new(1,.5);L.chev.Position=UDim2.new(1,-16,.5,0)
  L.more=more
  local opts=R.group(sc,R.Z+2);opts.Size=UDim2.new(1,0,0,0);opts.ClipsDescendants=true;opts.Visible=false
  L.opts=opts
  L.OPT_H=7*48
  more.Activated:Connect(function()
   L.open=not L.open
   R.glyph(L.chev,L.open and'chevronup'or'chevrondown')
   local tok={};L.tok=tok
   if L.open then
    opts.Visible=true
    tween(opts,R.SETTLE,{Size=UDim2.new(1,0,0,L.OPT_H)})
    task.delay(.12,function()
     if L.tok==tok then tween(sc,R.SETTLE,{CanvasPosition=Vector2.new(0,math.max(0,more.Position.Y.Offset-8))})end
    end)
   else
    tween(opts,R.QUICK,{Size=UDim2.new(1,0,0,0)})
    task.delay(.23,function()if L.tok==tok then opts.Visible=false end end)
   end
  end)
  function L.row(i,title,note,reserve)
   local r=R.frame(opts,title,R.Z+3);r.Position=UDim2.fromOffset(0,(i-1)*48);r.Size=UDim2.new(1,0,0,48)
   local t=R.bold(r,title,13,R.Z+4);t.Position=UDim2.fromOffset(16,8);t.Size=UDim2.new(1,-16-reserve,0,16)
   local n=R.note(r,note,11,R.Z+4);n.Position=UDim2.fromOffset(16,26);n.Size=UDim2.new(1,-16-reserve,0,14)
   if i<7 then R.rule(opts,i*48,16,R.Z+4)end
   return r
  end
 end)() end
 do (function()
  local L=R.LV
  local r2=L.row(1,'Mirror','The other side copies you',64)
  local setMir,t2=R.switch(r2,R.Z+5);t2.Position=UDim2.new(1,-16,.5,0)
  t2.Activated:Connect(function()if state.setLiveMirror then state.setLiveMirror(not state.liveMirror)end;R.repaint()end)
  L.setMir=setMir
  local r3=L.row(2,'Follow speed','How fast the limb follows',122)
  local function stepper(xr,glyph,delta)
   local b=R.soft(r3,14,nil,R.Z+5);b.AnchorPoint=Vector2.new(1,.5);b.Position=UDim2.new(1,xr,.5,0);b.Size=UDim2.fromOffset(28,28)
   R.center(R.icon(b,glyph,12,C.TEXT,R.Z+7))
   b.Activated:Connect(function()
    state.liveSens=math.clamp(math.round(((state.liveSens or 1)+delta)*10)/10,.2,3)
    R.repaint()
   end)
  end
  stepper(-92,'subtract',-.2);stepper(-14,'add',.2)
  L.sens=R.bold(r3,'1.0x',12,R.Z+5,Enum.TextXAlignment.Center)
  L.sens.AnchorPoint=Vector2.new(1,.5);L.sens.Position=UDim2.new(1,-42,.5,0);L.sens.Size=UDim2.fromOffset(50,20)
  local r4=L.row(3,'Hold key','Hold it, then move the mouse',110)
  L.drive=R.keyPill(r4,R.Z+5);L.drive.button.Position=UDim2.new(1,-16,.5,0)
  L.drive.button.Activated:Connect(function()R.listenPlay('drive',false)end)
  local r5=L.row(4,'On and off key','Turns live mode on or off',110)
  L.key=R.keyPill(r5,R.Z+5);L.key.button.Position=UDim2.new(1,-16,.5,0)
  L.key.button.Activated:Connect(function()R.listenPlay('live',true)end)
  local r6=L.row(5,'Reset pose','Tap: this limb. Hold: every limb',88)
  local rs=R.soft(r6,14,nil,R.Z+5);rs.AnchorPoint=Vector2.new(1,.5);rs.Position=UDim2.new(1,-16,.5,0);rs.Size=UDim2.fromOffset(68,28)
  local fill=R.frame(rs,'Hold',R.Z+6);fill.BackgroundColor3=R.TINT.red[1];fill.Size=UDim2.fromScale(0,1);fill.BackgroundTransparency=0;R.round(fill,14)
  local rl=R.bold(rs,'Reset',12,R.Z+7,Enum.TextXAlignment.Center);rl.Size=UDim2.fromScale(1,1)
  L.resetLabel=rl
  local function holdOff()
   R.lvHold=nil
   tween(fill,R.FAST,{Size=UDim2.fromScale(0,1)})
   tween(rl,R.FAST,{TextColor3=C.TEXT})
  end
  rs.MouseButton1Down:Connect(function()
   if not state.liveActive then return end
   local tok={};R.lvHold=tok
   fill.Size=UDim2.fromScale(0,1)
   tween(fill,TweenInfo.new(.6,Enum.EasingStyle.Linear),{Size=UDim2.fromScale(1,1)})
   tween(rl,R.QUICK,{TextColor3=R.TINT.red[2]})
   task.delay(.6,function()
    if R.lvHold==tok and state.liveActive then holdOff();R.zeroAll();_nvL.notify('Reanim','All limbs reset')end
   end)
  end)
  rs.MouseButton1Up:Connect(function()if R.lvHold then holdOff();if state.liveActive then R.zeroPart()end end end)
  rs.MouseLeave:Connect(function()if R.lvHold then holdOff()end end)
  local r8=L.row(6,'Full rotation','Head and body turn all the way around',64)
  local setFull,t8=R.switch(r8,R.Z+5);t8.Position=UDim2.new(1,-16,.5,0)
  t8.Activated:Connect(function()if state.setLiveFull then state.setLiveFull(not state.liveFull)end;R.repaint()end)
  local r9=L.row(7,'Keep animations','Walk and emotes keep playing',64)
  local setKeep,t9=R.switch(r9,R.Z+5);t9.Position=UDim2.new(1,-16,.5,0)
  t9.Activated:Connect(function()if state.setLiveKeepAnim then state.setLiveKeepAnim(not state.liveKeepAnim)end;R.repaint()end)
  L.setFull,L.setKeep=setFull,setKeep
  function L.place(showSeg)
   local y=70+32+8
   L.limbCap.Position=UDim2.fromOffset(16,y);y+=22
   L.limbs.Position=UDim2.fromOffset(0,y);y+=76+12
   L.segCap.Visible=showSeg;L.segRow.Visible=showSeg
   if showSeg then
    L.segCap.Position=UDim2.fromOffset(16,y);y+=22
    L.segRow.Position=UDim2.fromOffset(0,y);y+=30+12
   end
   L.more.Position=UDim2.fromOffset(0,y);y+=44+8
   L.opts.Position=UDim2.fromOffset(0,y)
  end
  function R.paintLive()
   local on=state.liveActive==true
   L.setSw(on)
   R.lightTile(L.tile,on)
   local key=R.short(state.playBinds and state.playBinds.drive)
   local limb=R.limbWords()
   local hint
   if not on then
    hint=state.reanimActive and'Turn it on, pick a limb, then hold the hold key and move your mouse.'
     or'Reanimate first, then turn this on.'
   elseif key=='None'then hint='Set a hold key under More options, then hold it and move your mouse.'
   elseif state.liveDriving then hint='Moving your '..limb..'. Let go of '..key..' to stop.'
   else hint='Hold '..key..' and move your mouse to move your '..limb..'.'end
   if L.hint.Text~=hint then L.hint.Text=hint end
   L.hint.TextColor3=on and C.TEXT or R.SUBTLE
   R.paintKey(L.key,'live');R.paintKey(L.drive,'drive')
   for id,c in L.cells do R.paintSoft(c.button,id==state.liveGroup,c.label,c.icon)end
   local segs=R.liveSegs()
   local n=#segs
   local showSeg=n>1
   for i=1,3 do
    local s=L.segs[i]
    local vis=showSeg and i<=n
    s.button.Visible=vis
    if vis then
     s.button.Size=UDim2.new(1/n,-(n-1)*8/n,0,30);s.button.Position=UDim2.new((i-1)/n,(i-1)*8/n,0,0)
     s.label.Text=segs[i][2]
     R.paintSoft(s.button,i==(state.liveSeg or 1),s.label)
    end
   end
   if L.shown~=showSeg then L.shown=showSeg;L.place(showSeg)end
   L.setMir(state.liveMirror==true)
   L.setFull(state.liveFull==true);L.setKeep(state.liveKeepAnim==true)
   L.sens.Text=string.format('%.1fx',state.liveSens or 1)
   L.resetLabel.TextTransparency=on and 0 or .4
  end
  R.onShow.live=function()R.paintLive()end
 end)() end

 do (function()
  local page=R.newPage('tricks')
  local sc=R.scrollPage(page)
  local P={pick={}}
  R.PL=P
  local TR={limb={}}
  R.TR=TR
  local y=0
  local function card(n)
   local g=R.group(sc,R.Z+2);g.Position=UDim2.fromOffset(0,y);g.Size=UDim2.new(1,0,0,60+n*48)
   y+=60+n*48
   return g
  end
  local function header(g,icon,tint,title,sub,onToggle,bind)
   local hit = createInstance('TextButton', {
     Parent = g,
     Name = 'Hit',
     Text = '',
     AutoButtonColor = false,
     BackgroundColor3 = R.WHITE,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.new(1,0,0,60),
     ZIndex = R.Z+3,
   });R.round(hit,20)
   hit.MouseEnter:Connect(function()tween(hit,R.FAST,{BackgroundTransparency=.97})end)
   hit.MouseLeave:Connect(function()tween(hit,R.FAST,{BackgroundTransparency=1})end)
   local tile,tl,sl=R.head(g,icon,tint,title,sub,84)
   local setSw,track=R.switch(g,R.Z+5);track.Position=UDim2.new(1,-16,0,30)
   local chip
   if bind then
    local fixed=16+math.max(track.Size.X.Offset,44)+10
    chip=R.keyChip(g,R.Z+5,bind)
    chip.button.Position=UDim2.new(1,-fixed,0,30)
    chip.onWidth=function(w)
     for _,lbl in {tl,sl}do lbl.Size=UDim2.new(1,-62-fixed-w-8,0,lbl.Size.Y.Offset)end
    end
    chip.onWidth(chip.width or 26)
   end
   local function go()pcall(onToggle);R.repaint()end
   hit.Activated:Connect(go);track.Activated:Connect(go)
   return function(on,...)
    R.lightTile(tile,on)
    return setSw(on,...)
   end,chip
  end
  local function row(g,i,title,note,reserve)
   local r=R.frame(g,title,R.Z+3);r.Position=UDim2.fromOffset(0,60+(i-1)*48);r.Size=UDim2.new(1,0,0,48)
   local t,n
   if title~=''then
    t=R.bold(r,title,13,R.Z+4);t.Position=UDim2.fromOffset(16,8);t.Size=UDim2.new(1,-16-reserve,0,16)
    n=R.note(r,note,11,R.Z+4);n.Position=UDim2.fromOffset(16,26);n.Size=UDim2.new(1,-16-reserve,0,14)
   end
   R.rule(g,60+(i-1)*48,16,R.Z+4)
   return r,t,n
  end
  local function chips(r,list,w,onPick)
   local out={}
   local rest,down=UDim2.fromOffset(w,28),UDim2.fromOffset(w-4,26)
   for i,c in list do
    local b=R.soft(r,14,nil,R.Z+5,true);b.AnchorPoint=Vector2.new(.5,.5);b.Size=rest
    b.Position=UDim2.new(1,-16-(#list-i)*(w+4)-w/2,.5,0)
    R.tap(b,rest,down)
    local l=R.bold(b,c[2],11,R.Z+7,Enum.TextXAlignment.Center);l.Size=UDim2.fromScale(1,1)
    b.Activated:Connect(function()pcall(onPick,c[1]);R.repaint()end)
    out[c[1]]={button=b,label=l}
   end
   return out
  end
  local function stepper(r,onDelta)
   local icons={}
   local rest,down=UDim2.fromOffset(28,28),UDim2.fromOffset(25,25)
   for _,s in {{-108,'subtract',-1},{-30,'add',1}} do
    local b=R.soft(r,14,nil,R.Z+5,true);b.AnchorPoint=Vector2.new(.5,.5);b.Position=UDim2.new(1,s[1],.5,0);b.Size=rest
    R.tap(b,rest,down)
    icons[#icons+1]=R.center(R.icon(b,s[2],12,C.TEXT,R.Z+7))
    b.Activated:Connect(function()pcall(onDelta,s[3]);R.repaint()end)
   end
   local l=R.bold(r,'',12,R.Z+5,Enum.TextXAlignment.Center)
   l.AnchorPoint=Vector2.new(1,.5);l.Position=UDim2.new(1,-44,.5,0);l.Size=UDim2.fromOffset(50,20)
   return l,icons
  end
  local function hint()
   local h=R.note(sc,'',12,R.Z+3);h.Position=UDim2.fromOffset(16,y+8);h.Size=UDim2.new(1,-32,0,32)
   h.TextWrapped=true;h.TextYAlignment=Enum.TextYAlignment.Top;h.TextTruncate=Enum.TextTruncate.None
   y+=48
   return h
  end
  local function unlockRow(g,i,title,note,onToggle,bind)
   local r,tl,nl=row(g,i,title,note,84)
   local set,tr=R.switch(r,R.Z+5);tr.Position=UDim2.new(1,-16,.5,0)
   tr.Activated:Connect(function()pcall(onToggle);R.repaint()end)
   local chip
   if bind then
    local fixed=16+math.max(tr.Size.X.Offset,44)+10
    chip=R.keyChip(r,R.Z+5,bind)
    chip.button.Position=UDim2.new(1,-fixed,.5,0)
    chip.onWidth=function(w)
     for _,lbl in {tl,nl}do if lbl then lbl.Size=UDim2.new(1,-16-fixed-w-8,0,lbl.Size.Y.Offset)end end
    end
    chip.onWidth(chip.width or 26)
   end
   return set,chip
  end

  local g=card(0)
  TR.setNoclip=header(g,'walk',R.TINT.orange,'Noclip','Walk through walls',function()state.setNoclip(not state.noclipOn)end)
  y+=12

  g=card(3)
  TR.setSync,TR.syncKey=header(g,'rejoin',R.TINT.blue,'Sync',"Copy someone's emote live",function()
   if not(state.isSyncing and state.isSyncing())and TR.blockedByMimic()then return end
   if state.toggleSync then state.toggleSync()end
  end,'sync')
  do
   local r=row(g,1,'Player','Who you copy',150)
   local rest,down=UDim2.fromOffset(132,28),UDim2.fromOffset(126,26)
   local b=R.soft(r,14,nil,R.Z+5,true);b.AnchorPoint=Vector2.new(.5,.5);b.Position=UDim2.new(1,-16-66,.5,0);b.Size=rest
   R.tap(b,rest,down)
   local ic=R.icon(b,'people',12,R.SUBTLE,R.Z+7);ic.AnchorPoint=Vector2.new(0,.5);ic.Position=UDim2.new(0,10,.5,0)
   local l=R.bold(b,'Pick a player',11,R.Z+7);l.Position=UDim2.fromOffset(28,0);l.Size=UDim2.new(1,-36,1,0)
   b.Activated:Connect(function()TR.pickSync(b)end)
   TR.sync={button=b,label=l,icon=ic}
  end
  do
   local r=row(g,2,'Delay','Seconds behind them',176)
   local v=R.bold(r,'',11,R.Z+5,Enum.TextXAlignment.Right);v.AnchorPoint=Vector2.new(1,.5);v.Position=UDim2.new(1,-16,.5,0);v.Size=UDim2.fromOffset(40,20)
   function TR.delayText(sec)return sec<=0 and'Off'or string.format('%.1fs',sec)end
   local s=(_G._nv_appleSlider or _G._nv_glassSlider)({parent=r,anchor=Vector2.new(1,.5),position=UDim2.new(1,-62,.5,0),width=UDim.new(0,110),z=R.Z+5,
    min=0,max=(state.SYNC_DELAY_MAX or 5)*10,value=math.round((state.syncDelay or 0)*10),
    onChange=function(n)
     if state.pairHost then return end
     if state.syncPaired and state.isSyncing and state.isSyncing()then n=math.min(n,1)end
     if state.setSyncDelay then state.setSyncDelay(n/10)end
     v.Text=TR.delayText(n/10)
    end,
    onRelease=function()R.repaint()end})
   if s.fill then s.fill.BackgroundTransparency=.32 end
   v.Text=TR.delayText(state.syncDelay or 0)
   local note
   for _,c in r:GetChildren()do if c:IsA('TextLabel')and c.Text=='Seconds behind them'then note=c end end
   TR.delay={slider=s,label=v,note=note}
  end
  TR.pairSw=unlockRow(g,3,'Pair mode','Let Yunk users sync to you',function()if state.setPairHost then state.setPairHost(not state.pairHost)end end)
  TR.syncHint=hint()

  g=card(1)
  TR.setMimic,TR.mimicKey=header(g,'mimic',R.TINT.blue,'Mimic','Move exactly like someone',function()TR.toggleMimic()end,'mimic')
  do
   local r=row(g,1,'Player','Who you follow',150)
   local rest,down=UDim2.fromOffset(132,28),UDim2.fromOffset(126,26)
   local b=R.soft(r,14,nil,R.Z+5,true);b.AnchorPoint=Vector2.new(.5,.5);b.Position=UDim2.new(1,-16-66,.5,0);b.Size=rest
   R.tap(b,rest,down)
   local ic=R.icon(b,'people',12,R.SUBTLE,R.Z+7);ic.AnchorPoint=Vector2.new(0,.5);ic.Position=UDim2.new(0,10,.5,0)
   local l=R.bold(b,'Pick a player',11,R.Z+7);l.Position=UDim2.fromOffset(28,0);l.Size=UDim2.new(1,-36,1,0)
   b.Activated:Connect(function()TR.pickMimic(b)end)
   TR.mimic={button=b,label=l,icon=ic}
  end
  TR.mimicHint=hint()

  g=card(2)
  TR.setHead,TR.headKey=header(g,'eyetracking',R.TINT.blue,'Head tracking','Look around during animations',function()state.setHeadTrack(not state.headTrack)end,'headTrack')
  TR.headModes=chips(row(g,1,'Follow','What your head follows',150),{{'camera','Camera'},{'mouse','Mouse'}},64,function(id)state.setHeadMode(id)end)
  TR.headFree=unlockRow(g,2,'Unlock head rotation','Look anywhere, even mid animation',function()state.setHeadFree(not state.headFree)end)
  y+=12

  g=card(2)
  TR.setTorso,TR.torsoKey=header(g,'rotate',R.TINT.purple,'Torso control','Lean and turn with the camera',function()state.setTorso(not state.torsoOn)end,'torso')
  TR.torsoChips=chips(row(g,1,'Strength','How far it goes',196),{{.5,'Subtle'},{1,'Normal'},{1.5,'Strong'}},58,function(k)state.setTorsoStrength(k)end)
  TR.torsoFree=unlockRow(g,2,'Unlock torso rotation','Face anywhere, even mid animation',function()state.setTorsoFree(not state.torsoFree)end)
  y+=12

  g=card(2)
  TR.setFly,TR.flyKey=header(g,'move',R.TINT.teal,'Body part fly','Fly only the parts you pick',function()state.setFly(not state.flyOn)end,'fly')
  TR.flyParts=chips(row(g,1,'','',0),{{'head','Head'},{'torso','Torso'},{'rightArm','R arm'},{'leftArm','L arm'},{'rightLeg','R leg'},{'leftLeg','L leg'}},46,function(id)state.toggleFlyPart(id)end)
  TR.flySpeed=stepper(row(g,2,'Speed','Studs per second',122),function(d)state.setFlySpeed((state.flySpeed or 40)+d*10)end)
  TR.flyHint=hint()

  g=card(2)
  TR.setLegs,TR.legsKey=header(g,'run',R.TINT.purple,'Long legs','Stand tall on stretched legs',function()state.setLegs(not state.legsOn)end,'legs')
  do
   local r=row(g,1,'Length','How far your legs stretch',176)
   local v=R.bold(r,'',11,R.Z+5,Enum.TextXAlignment.Right);v.AnchorPoint=Vector2.new(1,.5);v.Position=UDim2.new(1,-16,.5,0);v.Size=UDim2.fromOffset(40,20)
   local function lenText(n)return string.format('%.1fx',n/10)end
   local s=(_G._nv_appleSlider or _G._nv_glassSlider)({parent=r,anchor=Vector2.new(1,.5),position=UDim2.new(1,-62,.5,0),width=UDim.new(0,110),z=R.Z+5,
    min=15,max=60,value=math.round((state.legsLength or 2.5)*10),
    onChange=function(n)
     if state.setLegsLength then state.setLegsLength(n/10)end
     v.Text=lenText(n)
    end,
    onRelease=function()R.repaint()end})
   if s.fill then s.fill.BackgroundTransparency=.32 end
   v.Text=lenText(math.round((state.legsLength or 2.5)*10))
   TR.legsLen={slider=s,label=v,text=lenText}
  end
  TR.legsWobble,TR.wobbleKey=unlockRow(g,2,'Wobbly legs','Noodle walk, needs Long legs',function()state.setLegsWobble(not state.legsWobble)end,'wobble')
  y+=12

  g=card(2)
  TR.setSpider,TR.spiderKey=header(g,'bug',R.TINT.red,'Spider mode','Crawl on arched legs',function()state.setSpider(not state.spiderOn)end,'spider')
  do
   local r=row(g,1,'Height','How high your body hangs',176)
   local v=R.bold(r,'',11,R.Z+5,Enum.TextXAlignment.Right);v.AnchorPoint=Vector2.new(1,.5);v.Position=UDim2.new(1,-16,.5,0);v.Size=UDim2.fromOffset(40,20)
   local function hText(n)return string.format('%.1fx',n/10)end
   local s=(_G._nv_appleSlider or _G._nv_glassSlider)({parent=r,anchor=Vector2.new(1,.5),position=UDim2.new(1,-62,.5,0),width=UDim.new(0,110),z=R.Z+5,
    min=2,max=20,value=math.round((state.spiderHeight or .4)*10),
    onChange=function(n)
     if state.setSpiderHeight then state.setSpiderHeight(n/10)end
     v.Text=hText(n)
    end,
    onRelease=function()R.repaint()end})
   if s.fill then s.fill.BackgroundTransparency=.32 end
   v.Text=hText(math.round((state.spiderHeight or .4)*10))
   TR.spiderHeight={slider=s,label=v,text=hText}
  end
  do
   local r=row(g,2,'Reach','How far your legs crawl out',176)
   local v=R.bold(r,'',11,R.Z+5,Enum.TextXAlignment.Right);v.AnchorPoint=Vector2.new(1,.5);v.Position=UDim2.new(1,-16,.5,0);v.Size=UDim2.fromOffset(40,20)
   local function rText(n)return string.format(n%2==0 and'%dx'or'%.1fx',n/2)end
   local s=(_G._nv_appleSlider or _G._nv_glassSlider)({parent=r,anchor=Vector2.new(1,.5),position=UDim2.new(1,-62,.5,0),width=UDim.new(0,110),z=R.Z+5,
    min=2,max=50,value=math.round((state.spiderSpan or 1)*2),
    onChange=function(n)
     if state.setSpiderSpan then state.setSpiderSpan(n/2)end
     v.Text=rText(n)
    end,
    onRelease=function()R.repaint()end})
   if s.fill then s.fill.BackgroundTransparency=.32 end
   v.Text=rText(math.round((state.spiderSpan or 1)*2))
   TR.spiderSpan={slider=s,label=v,text=rText}
  end
  y+=12

  g=card(4)
  TR.attachTile=R.head(g,'link',R.TINT.red,'Limb attachment','Hold on to other players',104)
  local clr=R.soft(g,14,nil,R.Z+5,true);clr.AnchorPoint=Vector2.new(.5,.5);clr.Position=UDim2.new(1,-16-42,0,30);clr.Size=UDim2.fromOffset(84,28)
  R.tap(clr,UDim2.fromOffset(84,28),UDim2.fromOffset(80,26))
  TR.clearLabel=R.bold(clr,'Let go all',11,R.Z+7,Enum.TextXAlignment.Center);TR.clearLabel.Size=UDim2.fromScale(1,1)
  clr.Activated:Connect(function()state.clearAttach();R.repaint()end)
  for i,c in {{'rightArm','Right arm','Grabs on and holds'},{'leftArm','Left arm','Grabs on and holds'},{'rightLeg','Right leg','Hooks on and follows'},{'leftLeg','Left leg','Hooks on and follows'}} do
   local r=row(g,i,c[2],c[3],150)
   local rest,down=UDim2.fromOffset(132,28),UDim2.fromOffset(126,26)
   local b=R.soft(r,14,nil,R.Z+5,true);b.AnchorPoint=Vector2.new(.5,.5);b.Position=UDim2.new(1,-16-66,.5,0);b.Size=rest
   R.tap(b,rest,down)
   local ic=R.icon(b,'people',12,R.SUBTLE,R.Z+7);ic.AnchorPoint=Vector2.new(0,.5);ic.Position=UDim2.new(0,10,.5,0)
   local l=R.bold(b,'Pick a player',11,R.Z+7);l.Position=UDim2.fromOffset(28,0);l.Size=UDim2.new(1,-36,1,0)
   b.Activated:Connect(function()TR.pick(c[1],b)end)
   TR.limb[c[1]]={button=b,label=l,icon=ic}
  end
  TR.attachHint=hint()
  function TR.nearby()
   local players=game:GetService('Players')
   local lp=players.LocalPlayer
   local api=_G._reanimAPI
   local cc=api and api.get_clone and api.get_clone()
   local from=(cc and cc:FindFirstChild('HumanoidRootPart'))or(lp and lp.Character and lp.Character:FindFirstChild('HumanoidRootPart'))
   local list={}
   for _,p in players:GetPlayers()do
    if p~=lp then
     local ch=p.Character
     local hrp=ch and ch:FindFirstChild('HumanoidRootPart')
     list[#list+1]={p=p,d=(from and hrp)and(hrp.Position-from.Position).Magnitude or math.huge}
    end
   end
   table.sort(list,function(a,b)return a.d<b.d end)
   return list
  end
  function TR.pickSync(anchor)
   local entries={}
   local cur=state.syncTarget
   if cur and cur.Parent then
    entries[#entries+1]={'dismiss','Clear '..cur.DisplayName,function()state.setSyncTarget(nil)end,nil,'danger'}
    entries[#entries+1]={sep=true}
   end
   local list=TR.nearby()
   for i=1,math.min(#list,9)do
    local it=list[i]
    entries[#entries+1]={'person',it.p.DisplayName,function()state.setSyncTarget(it.p)end,
     it.d<math.huge and string.format('%d st',math.floor(it.d+.5))or'Away',nil,it.p==cur and R.TINT.blue[2]or nil}
   end
   if #list==0 then entries[#entries+1]={'people','Nobody else is here'}end
   R.openList(anchor,entries)
  end
  function TR.mimicApi()
   local api=_G._reanimAPI
   return(api and api.mimic_start)and api or nil
  end
  function TR.mimicOn()
   local api=TR.mimicApi()
   return api~=nil and api.mimic_active()==true
  end
  function TR.blockedByMimic()
   if not TR.mimicOn()then return false end
   _nvL.notify('Reanim','Turn off Mimic first')
   return true
  end
  function TR.mimicBusy()
   if state.isSyncing and state.isSyncing()then return'Sync'end
   if state.recordActive then return'Record'end
   if R.KP and R.KP.rows and #R.KP.rows>0 then return'Copy'end
   if state.liveActive then return'Live mode'end
   return nil
  end
  function TR.startMimic()
   local api=TR.mimicApi()
   if not(api and state.reanimActive)then _nvL.notify('Mimic','Reanimate first');return end
   local busy=TR.mimicBusy()
   if busy then _nvL.notify('Mimic','Turn off '..busy..' first');return end
   local plr=state.mimicTarget
   if not(plr and plr.Parent)then _nvL.notify('Mimic','Pick a player first');return end
   if state.reanimCurrentName and state.stopCurrent then pcall(state.stopCurrent)end
   local ok,err=api.mimic_start(plr)
   if ok then state.manualOverride=true;_nvL.notify('Mimic','Moving with '..plr.DisplayName)else _nvL.notify('Mimic',tostring(err or'Could not start'))end
  end
  function TR.hookMimic()
   local mapi=TR.mimicApi()
   if not mapi or TR.mimicHooked or not mapi.mimic_on_stop then return end
   TR.mimicHooked=true
   mapi.mimic_on_stop(function(reason)
    if not state.reanimCurrentName and not state.liveActive then
     state.manualOverride=false
     if state.startStateLoop then pcall(state.startStateLoop)end
    end
    if reason then _nvL.notify('Mimic',reason)end
    R.repaint()
   end)
  end
  if not state._mimicWrapped then
   state._mimicWrapped=true
   for k,flag in{toggleRecording='recordActive',toggleLive='liveActive'}do
    local f=state[k]
    if f then state[k]=function(...)if not state[flag]and R.TR.blockedByMimic()then return end;return f(...)end end
   end
  end
  function R.guard()
   TR.hookMimic()
   local syncing=state.isSyncing~=nil and state.isSyncing()==true
   if syncing and state.syncPaired and(state.syncDelay or 0)>.1 and state.setSyncDelay then state.setSyncDelay(.1)end
   if TR.mimicOn()and(state.reanimCurrentName or state.liveActive or syncing)then TR.mimicApi().mimic_stop('Mimic off')end
  end
  function TR.toggleMimic()
   local api=TR.mimicApi()
   if api and api.mimic_active()then api.mimic_stop('Mimic off')else TR.startMimic()end
   R.repaint()
  end
  state.toggleMimic=TR.toggleMimic
  function TR.pickMimic(anchor)
   local entries={}
   local cur=state.mimicTarget
   if cur and cur.Parent then
    entries[#entries+1]={'dismiss','Clear '..cur.DisplayName,function()
     state.mimicTarget=nil
     if TR.mimicOn()then TR.mimicApi().mimic_stop('Mimic off')end
     R.repaint()
    end,nil,'danger'}
    entries[#entries+1]={sep=true}
   end
   local list=TR.nearby()
   for i=1,math.min(#list,9)do
    local it=list[i]
    entries[#entries+1]={'person',it.p.DisplayName,function()
     if not it.p.Parent then return end
     state.mimicTarget=it.p
     if TR.mimicOn()then TR.startMimic()end
     R.repaint()
    end,it.d<math.huge and string.format('%d st',math.floor(it.d+.5))or'Away',nil,it.p==cur and R.TINT.blue[2]or nil}
   end
   if #list==0 then entries[#entries+1]={'people','Nobody else is here'}end
   R.openList(anchor,entries)
  end
  function TR.pick(limb,anchor)
   local entries={}
   local cur=state.attach and state.attach[limb]
   if cur and cur.Parent then
    entries[#entries+1]={'dismiss','Let go of '..cur.DisplayName,function()state.setAttach(limb,nil)end,nil,'danger'}
    entries[#entries+1]={sep=true}
   end
   local list=TR.nearby()
   for i=1,math.min(#list,9)do
    local it=list[i]
    entries[#entries+1]={'person',it.p.DisplayName,function()state.setAttach(limb,it.p)end,
     it.d<math.huge and string.format('%d st',math.floor(it.d+.5))or'Away',nil,it.p==cur and R.TINT.red[2]or nil}
   end
   if #list==0 then entries[#entries+1]={'people','Nobody else is here'}end
   R.openList(anchor,entries)
  end

  g=card(2)
  local setStretch=header(g,'goto',R.TINT.yellow,'Stretchy arms','Hold a click to grab things',function()if state.toggleStretch then state.toggleStretch()end end)
  local reachLbl=stepper(row(g,1,'Reach','How far your arms go',122),function(d)if state.setStretchReach then state.setStretchReach((state.stretchReach or 60)+d*10)end end)
  local fr=row(g,2,'Free reach','Aim with the mouse, scroll to stretch',84)
  local setFree,ft=R.switch(fr,R.Z+5);ft.Position=UDim2.new(1,-16,.5,0)
  ft.Activated:Connect(function()if state.setStretchFree then pcall(state.setStretchFree,not state.stretchFree)end;R.repaint()end)
  local shint=hint()

  g=card(0)
  local setPoint,pointKey=header(g,'target',R.TINT.yellow,'Point','Hold a click to point at things',function()if state.togglePoint then state.togglePoint()end end,'point')
  local phint=hint()

  g=card(3)
  P.setSw,P.key=header(g,'resize',R.TINT.orange,'Pole','Stretch a limb into a pole',function()if state.togglePole then state.togglePole()end end,'pole')
  P.pick=chips(row(g,1,'Limbs','Pick one or more',210),{{'rightArm','R arm'},{'leftArm','L arm'},{'rightLeg','R leg'},{'leftLeg','L leg'}},46,function(id)if state.setPoleLimbs then state.setPoleLimbs(id)end end)
  P.height,P.steps=stepper(row(g,2,'Height','How tall it stretches',122),function(d)if state.setPoleHeight then state.setPoleHeight((state.poleHeight or 16)+d*2)end end)
  local pr=row(g,3,'Place poles','Drop the picked limbs with a click',90)
  local mv=R.soft(pr,14,nil,R.Z+5,true);mv.AnchorPoint=Vector2.new(.5,.5);mv.Position=UDim2.new(1,-16-32,.5,0);mv.Size=UDim2.fromOffset(64,28)
  R.tap(mv,UDim2.fromOffset(64,28),UDim2.fromOffset(60,26))
  local mvl=R.bold(mv,'Place',11,R.Z+7,Enum.TextXAlignment.Center);mvl.Size=UDim2.fromScale(1,1)
  mv.Activated:Connect(function()if state.movePole then pcall(state.movePole)end;R.repaint()end)
  P.move,P.moveLabel=mv,mvl
  P.hint=hint()

  R.caption(sc,'Settings',y)
  local xg=R.group(sc,R.Z+2);xg.Position=UDim2.fromOffset(0,y+22);xg.Size=UDim2.new(1,0,0,2*48)
  local function xrow(i,title,note)
   local r=R.frame(xg,title,R.Z+3);r.Position=UDim2.fromOffset(0,(i-1)*48);r.Size=UDim2.new(1,0,0,48)
   local t=R.bold(r,title,13,R.Z+4);t.Position=UDim2.fromOffset(16,8);t.Size=UDim2.new(1,-78,0,16)
   local n=R.note(r,note,11,R.Z+4);n.Position=UDim2.fromOffset(16,26);n.Size=UDim2.new(1,-78,0,14)
   if i<2 then R.rule(xg,i*48,16,R.Z+4)end
   local set,tr=R.switch(r,R.Z+5);tr.Position=UDim2.new(1,-16,.5,0)
   return set,tr
  end
  local setRange,rangeTrack=xrow(1,'Unlimited range','Reach anywhere, poles go max height')
  rangeTrack.Activated:Connect(function()if state.setTrickUnlimited then pcall(state.setTrickUnlimited,not state.trickUnlimited)end;R.repaint()end)
  local setBlock,blockTrack=xrow(2,'Block click menus',"The game's player menu stays shut")
  blockTrack.Activated:Connect(function()if state.setBlockClicks then pcall(state.setBlockClicks,not state.blockClicks)end;R.repaint()end)

  local function say(label,text,on)
   if label.Text~=text then label.Text=text end
   label.TextColor3=on and C.TEXT or R.SUBTLE
  end
  function R.paintTricks()
   if state.syncTricks then pcall(state.syncTricks)end
   local active=state.reanimActive==true
   TR.setNoclip(state.noclipOn~=false)
   local syncing=state.isSyncing~=nil and state.isSyncing()==true
   TR.setSync(syncing)
   local st=state.syncTarget
   local picked=st~=nil and st.Parent~=nil
   local who=picked and st.DisplayName or'Pick a player'
   if TR.sync.label.Text~=who then TR.sync.label.Text=who end
   local hosting=state.pairHost==true
   local paired=syncing and state.syncPaired==true
   if paired and(state.syncDelay or 0)>.1 and state.setSyncDelay then state.setSyncDelay(.1)end
   local d=state.syncDelay or 0
   local DL=TR.delay
   if not DL.slider.dragging()then DL.slider.set(math.round(d*10))end
   local dl=TR.delayText(d)
   if DL.label.Text~=dl then DL.label.Text=dl end
   local locked=hosting
   if DL.slider.hit and DL.slider.hit.Visible==locked then DL.slider.hit.Visible=not locked end
   DL.slider.track.BackgroundTransparency=locked and .94 or .86
   if DL.note then
    local nt=(hosting and'Locked while hosting')or(paired and'Up to 0.1s while paired')or'Seconds behind them'
    if DL.note.Text~=nt then DL.note.Text=nt end
   end
   TR.pairSw(hosting)
   TR.syncKey.paint()
   local lead=string.format('%.2fs',state.PAIR_LEAD or .35)
   local sh
   if not active then sh='Reanimate first, then turn this on.'
   elseif syncing and state.syncPaired and state.syncPairLate then sh='Paired with '..who..'. They are lagging, so you may trail a little.'
   elseif syncing and state.syncPaired then sh='Paired with '..who..'. Everyone sees you both in sync.'
   elseif syncing and d>0 then sh='Copying '..who..' '..dl..' behind. Turn it off or play something else to stop.'
   elseif syncing then sh='Copying '..who..' live. Turn it off or play something else to stop.'
   elseif hosting then sh='Pair mode is on. Your dance runs '..lead..' behind so Yunk users who sync you match it exactly.'
   elseif picked then sh='Turn it on to copy '..who..' as they emote.'
   else sh='Pick a player, then turn this on to copy their emote live.'end
   say(TR.syncHint,sh,syncing or hosting)
   local mapi=TR.mimicApi()
   R.guard()
   local mimicking=TR.mimicOn()
   TR.setMimic(mimicking)
   TR.mimicKey.paint()
   local mt=(mimicking and mapi.mimic_target and mapi.mimic_target())or state.mimicTarget
   local mpicked=mt~=nil and mt.Parent~=nil
   local mwho=mpicked and mt.DisplayName or'Pick a player'
   if TR.mimic.label.Text~=mwho then TR.mimic.label.Text=mwho end
   local mh
   if not active then mh='Reanimate first, then turn this on.'
   elseif mimicking then mh='Moving with '..mwho..'. You keep your spot beside them and copy every move.'
   elseif mpicked then mh='Turn it on to move exactly like '..mwho..'.'
   else mh='Pick a player, then turn this on to copy how they move.'end
   say(TR.mimicHint,mh,mimicking)
   TR.setHead(state.headTrack==true)
   for id,c in TR.headModes do R.paintSoft(c.button,state.headMode==id,c.label)end
   TR.headFree(state.headFree==true)
   TR.headKey.paint()
   TR.setTorso(state.torsoOn==true)
   for k,c in TR.torsoChips do R.paintSoft(c.button,math.abs((state.torsoStrength or 1)-k)<.01,c.label)end
   TR.torsoFree(state.torsoFree==true)
   TR.torsoKey.paint()
   TR.setLegs(state.legsOn==true)
   TR.legsWobble(state.legsWobble==true)
   TR.legsKey.paint()
   TR.wobbleKey.paint()
   TR.setSpider(state.spiderOn==true)
   TR.spiderKey.paint()
   local flying=state.flyOn==true
   TR.setFly(flying)
   for id,c in TR.flyParts do R.paintSoft(c.button,state.flyParts~=nil and state.flyParts[id]==true,c.label)end
   local sp=tostring(state.flySpeed or 40)
   if TR.flySpeed.Text~=sp then TR.flySpeed.Text=sp end
   TR.flyKey.paint()
   say(TR.flyHint,(not active and'Reanimate first, then turn this on.')
    or(flying and'Flying. W A S D to move, Space or E to rise, Ctrl or Q to sink. Your camera follows.')
    or'Pick the parts, then turn it on. The rest of you stays where you are.',flying)
   local any=false
   for id,c in TR.limb do
    local p=state.attach and state.attach[id]
    if p and not p.Parent then p=nil end
    any=any or p~=nil
    local t=p and p.DisplayName or'Pick a player'
    if c.label.Text~=t then c.label.Text=t end
    c.label.TextColor3=p and C.TEXT or R.SUBTLE
    R.glyph(c.icon,p and'link'or'people')
    c.icon.ImageColor3=p and R.TINT.red[2]or R.SUBTLE
   end
   TR.clearLabel.TextTransparency=any and 0 or .55
   R.lightTile(TR.attachTile,any)
   say(TR.attachHint,(not active and'Reanimate first, then pick someone for any limb.')
    or(any and'Your limbs hold on and follow them around. Tap a name to let go.')
    or'Pick a player for any limb. It reaches out and holds on to them.',any)
  end
  function R.paintPoles()
   local up=state.poleActive==true
   local picking=state.polePicking==true
   P.setSw(up or picking)
   local api=_G._reanimAPI
   local mode=api and api.pole_mode and api.pole_mode()
   local stiff=up and api and api.pole_stretchable and not api.pole_stretchable()
   local h
   if not state.reanimActive then h='Reanimate first, then turn this on.'
   elseif picking and up then h='Click where the picked limbs should go. Press Place again to cancel.'
   elseif picking then h='Click where the pole should stand. Turn it off to cancel.'
   elseif up and mode=='local'then h=stiff and'Your pole is up, but only you can see it. One-piece limbs, so the height is fixed.'or'Your pole is up, but only you can see it. This game does not ragdoll you.'
   elseif up then h=stiff and'Your pole is up and everyone can see it. One-piece limbs, so the height is fixed.'or'Your pole is up and everyone can see it. Turn it off to get your limb back.'
   else h='Turn it on, then click anywhere. Your limb stretches up into a pole there.'end
   say(P.hint,h,up or picking)
   local sel=state.poleLimbs or {}
   local real=up and state.poleRealHeight
   local ht=state.trickUnlimited and'Max'or(real and string.format('%.0f st',real))or(tostring(state.poleHeight or 16)..' st')
   if P.height.Text~=ht then P.height.Text=ht end
   for _,ic in P.steps do ic.ImageTransparency=(stiff or state.trickUnlimited)and .55 or 0 end
   for id,c in P.pick do
    local on=sel[id]==true
    R.paintSoft(c.button,on,c.label)
    if not on and api and api.pole_active and api.pole_active(id)then c.label.TextColor3=R.TINT.orange[2]end
   end
   P.moveLabel.TextTransparency=state.reanimActive and 0 or .55
   R.paintSoft(P.move,picking,P.moveLabel)
   P.key.paint()
  end
  function R.paintStretch()
   local on=state.stretchOn==true
   setStretch(on)
   setFree(state.stretchFree==true)
   local r=tostring(state.stretchReach or 60)..' st'
   if reachLbl.Text~=r then reachLbl.Text=r end
   local h
   if not state.reanimActive then h='Reanimate first, then turn this on.'
   elseif on and state.stretchFree then h='Hold left or right click and aim with your mouse. Scroll up to stretch further, down to pull back.'
   elseif on then h='Hold left click for your left arm, right click for your right. Let go and it snaps back.'
   else h='Your arms shoot out and stick to whatever you click, stretching as you move.'end
   say(shint,h,on)
   setRange(state.trickUnlimited==true)
   setBlock(state.blockClicks==true)
  end
  function R.paintPoint()
   local on=state.pointOn==true
   setPoint(on)
   pointKey.paint()
   local h
   if not state.reanimActive then h='Reanimate first, then turn this on.'
   elseif on then h='Hold left click to point your left arm, right click for your right. Drag to aim, let go and it drops.'
   else h='Your arm points at whatever you hold a click on.'end
   say(phint,h,on)
  end
  R.onShow.tricks=function()R.paintTricks();R.paintPoles();R.paintStretch();R.paintPoint()end
 end)() end

 do (function()
  local page=R.newPage('keys')
  local sc=R.scrollPage(page)
  local K={pills={},anim={}}
  local intro=R.note(sc,'Click a key, then press the one you want. Backspace clears it, Esc cancels.',11,R.Z+3)
  intro.Position=UDim2.fromOffset(16,0);intro.Size=UDim2.new(1,-32,0,28);intro.TextWrapped=true;intro.TextYAlignment=Enum.TextYAlignment.Top
  local y=36
  K.blocks,K.names,K.speedRows={},{},{}
  R.bindNames=K.names
  function K.put(o,props,animated)
   if animated then tween(o,R.SETTLE,props)else for k,v in props do o[k]=v end end
  end
  function K.flow(animated)
   local fy=36
   for _,b in K.blocks do
    K.put(b.cap,{Position=UDim2.fromOffset(16,fy)},animated);fy+=22
    K.put(b.group,{Position=UDim2.fromOffset(0,fy)},animated)
    fy+=(b.group==K.pg and K.pgH or b.group.Size.Y.Offset)+14
   end
  end
  local function section(title,rows)
   local cap=R.caption(sc,title,y);y+=22
   local g=R.group(sc,R.Z+2);g.Position=UDim2.fromOffset(0,y);g.Size=UDim2.new(1,0,0,#rows*48)
   for i,r in rows do
    local row=R.frame(g,r[1],R.Z+3);row.Position=UDim2.fromOffset(0,(i-1)*48);row.Size=UDim2.new(1,0,0,48)
    local t=R.bold(row,r[2],13,R.Z+4);t.Position=UDim2.fromOffset(16,8);t.Size=UDim2.new(1,-124,0,16)
    local n=R.note(row,r[3],11,R.Z+4);n.Position=UDim2.fromOffset(16,26);n.Size=UDim2.new(1,-124,0,14)
    local p=R.keyPill(row,R.Z+5);p.button.Position=UDim2.new(1,-16,.5,0)
    p.button.Activated:Connect(function()R.listenPlay(r[1],r[4])end)
    K.pills[r[1]]=p
    K.names[r[1]]=r[2]
    if i<#rows then R.rule(g,i*48,16,R.Z+4)end
   end
   y+=#rows*48+14
   K.blocks[#K.blocks+1]={cap=cap,group=g}
   return g
  end
  local pg=section('Playback',{{'pause','Pause','Tap to toggle, hold to pause',true},{'rewind','Rewind','Hold to play backwards, let go to resume',true},
   {'speedUp','Faster','Hold to speed up',true},{'speedDown','Slower','Hold to slow down',true}})
  K.pg=pg
  R.rule(pg,4*48,16,R.Z+4)
  K.ADD_REST,K.ADD_DOWN=UDim2.new(1,-32,0,36),UDim2.new(1,-38,0,33)
  local add=R.soft(pg,8,nil,R.Z+5,true)
  add.Name='BindSpeeds';add.AnchorPoint=Vector2.new(.5,.5);add.Size=K.ADD_REST;add.Position=UDim2.new(.5,0,0,4*48+30)
  R.tap(add,K.ADD_REST,K.ADD_DOWN)
  do
   local label='Bind specific speeds'
   local w=R.measure(label,13)+22
   local ic=R.icon(add,'add',14,C.TEXT,add.ZIndex+2);ic.AnchorPoint=Vector2.new(0,.5);ic.Position=UDim2.new(.5,-w/2,.5,0)
   local l=R.bold(add,label,13,add.ZIndex+2);l.AnchorPoint=Vector2.new(0,.5);l.Position=UDim2.new(.5,-w/2+22,.5,0);l.Size=UDim2.fromOffset(w-18,20)
  end
  K.pgH=4*48+60
  pg.Size=UDim2.new(1,0,0,K.pgH)
  y+=54
  section('Studio',{{'record','Record','Start or stop recording',true},{'live','Live mode','Turn live mode on or off',true},
   {'drive','Hold to move','Hold it to move a limb in live mode',false}})
  section('Tricks',{{'sync','Sync','Turn sync on or off',true},{'mimic','Mimic','Turn mimic on or off',true},{'headTrack','Head tracking','Turn head tracking on or off',true},{'torso','Torso control','Turn torso control on or off',true},{'fly','Body part fly','Start or stop flying your picked parts',true},
   {'legs','Long legs','Turn long legs on or off',true},{'wobble','Wobbly legs','Turn wobbly legs on or off',true},
   {'spider','Spider mode','Turn spider mode on or off',true},
   {'pole','Poles on or off','Off brings every limb back',true},{'poleHere','Pole here','Drops your picked limbs at your feet',true},
   {'stretch','Stretchy arms','Turn grabbing on or off',true},
   {'point','Point','Turn pointing on or off',true}})
  local acap=R.caption(sc,'Animations',y)
  local ag=R.group(sc,R.Z+2);ag.Position=UDim2.fromOffset(0,y+22);ag.Size=UDim2.new(1,0,0,48)
  K.blocks[#K.blocks+1]={cap=acap,group=ag}
  local function speedText(sb)return string.format('%.1fx',sb.speed/10)end
  function R.speedOwner(n,except)
   for _,sb in state.speedBinds or {} do
    if sb~=except and sb.key==n then return speedText(sb)..' speed'end
   end
   return nil
  end
  function R.keyOwner(n,except)
   for id,v in state.playBinds or {} do
    if v==n then return K.names[id]or id end
   end
   local f=state.favKeybinds and state.favKeybinds[n]
   if f then return tostring(f.name)end
   return R.speedOwner(n,except)
  end
  function K.paintSpeeds()
   local L=R.listening
   for _,r in K.speedRows do
    local s=speedText(r.bind)
    if r.label.Text~=s then r.label.Text=s end
    local on=L~=nil and L.bind==r.id
    local value=on and'Press a key'or R.short(r.bind.key)
    if r.pill.label.Text~=value or r.pill.on~=on then r.pill.on=on;r.pill.set(value,on)end
   end
  end
  function K.roll(lbl,text,dir)
   lbl.Text=text
   lbl.Position=UDim2.new(0,74,.5,7*dir)
   lbl.TextTransparency=1
   tween(lbl,R.QUICK,{Position=UDim2.new(0,74,.5,0),TextTransparency=0})
  end
  function K.layoutSpeeds(animated)
   local top=4*48
   for i,r in K.speedRows do K.put(r.row,{Position=UDim2.fromOffset(0,top+(i-1)*48)},animated)end
   local n=#K.speedRows
   K.pgH=top+n*48+60
   K.put(add,{Position=UDim2.new(.5,0,0,top+n*48+30)},animated)
   K.put(pg,{Size=UDim2.new(1,0,0,K.pgH)},animated)
   K.flow(animated)
  end
  function R.removeSpeed(sb)
   if sb.removed then return end
   sb.removed=true
   local L=R.listening
   if L and L.bind=='speed:'..tostring(sb)then R.stopListen()end
   for i,v in state.speedBinds do
    if v==sb then table.remove(state.speedBinds,i); break end
   end
   state.saveSpeedBinds()
   for i,r in K.speedRows do
    if r.bind==sb then
     table.remove(K.speedRows,i)
     tween(r.row,R.FAST,{GroupTransparency=1,Position=r.row.Position-UDim2.fromOffset(0,6)})
     task.delay(.1,function()K.layoutSpeeds(true)end)
     task.delay(.5,function()r.row:Destroy()end)
     return
    end
   end
   K.layoutSpeeds(true)
  end
  function R.listenSpeed(sb)
   local L=R.begin('speed:'..tostring(sb),function()
    if sb.fresh and not sb.key then R.removeSpeed(sb)end
   end)
   if not L then return end
   if R.promptBind(L,speedText(sb)..' speed',{
     current=sb.key,
     has=sb.key and 1 or 0,
     verb='sets',
     apply=function(k)
      local owner=R.keyOwner(k,sb)
      if owner then return false,R.keyWord(k)..' is used by '..owner end
      sb.key,sb.fresh=k,nil
      state.saveSpeedBinds()
      return true
     end,
     remove=function()
      local had=sb.key
      sb.key=nil;state.saveSpeedBinds()
      return had and 1 or 0
     end,
    })then return end
   L.conn=userInputService.InputBegan:Connect(function(inp,gp)
    if gp or inp.UserInputType~=Enum.UserInputType.Keyboard then return end
    local kc=inp.KeyCode
    if kc==Enum.KeyCode.Unknown then return end
    local n=kc.Name
    if n=='Escape'then R.stopListen(); return end
    if n=='Backspace'or n=='Delete'then
     sb.key=nil;state.saveSpeedBinds();R.stopListen(); return
    end
    local owner=R.keyOwner(n,sb)
    if owner then
     if _G._nv_haptic then _G._nv_haptic('error')end
     _nvL.notify('Speeds',n..' is already used by '..owner..'. Pick another key.'); return
    end
    sb.key,sb.fresh=n,nil
    state.saveSpeedBinds()
    if _G._nv_haptic then _G._nv_haptic('success')end
    R.stopListen()
    _nvL.notify('Speeds',n..' switches to '..speedText(sb)..'. Press it again to go back.')
   end)
  end
  function K.makeRow(sb)
   local row = createInstance('CanvasGroup', {
     Parent = pg,
     Name = 'Speed',
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     Size = UDim2.new(1,0,0,48),
     ZIndex = R.Z+3,
   })
   local lbl=R.bold(row,speedText(sb),13,R.Z+5,Enum.TextXAlignment.Center)
   lbl.AnchorPoint=Vector2.new(.5,.5);lbl.Position=UDim2.new(0,74,.5,0);lbl.Size=UDim2.fromOffset(48,20)
   local rest,down=UDim2.fromOffset(28,28),UDim2.fromOffset(25,25)
   local function glassButton(pos,glyph)
    local b=R.soft(row,14,nil,R.Z+5,true);b.AnchorPoint=Vector2.new(.5,.5);b.Position=pos;b.Size=rest
    R.tap(b,rest,down)
    R.center(R.icon(b,glyph,12,C.TEXT,R.Z+7))
    return b
   end
   for _,s in {{30,'subtract',-1},{118,'add',1}} do
    glassButton(UDim2.new(0,s[1],.5,0),s[2]).Activated:Connect(function()
     local nxt=math.clamp(sb.speed+s[3],1,30)
     if nxt==sb.speed then return end
     sb.speed=nxt
     state.saveSpeedBinds()
     K.roll(lbl,speedText(sb),s[3])
    end)
   end
   local p=R.keyPill(row,R.Z+5);p.button.Position=UDim2.new(1,-50,.5,0)
   p.button.Activated:Connect(function()R.listenSpeed(sb)end)
   glassButton(UDim2.new(1,-30,.5,0),'clear').Activated:Connect(function()R.removeSpeed(sb)end)
   R.rule(row,47,16,R.Z+4)
   return {row=row,label=lbl,pill=p,bind=sb,id='speed:'..tostring(sb)}
  end
  add.Activated:Connect(function()
   if _nvL.keybindListening and not R.listening then return end
   local cur=state.speedStep and state.speedStep()or 10
   local sb={speed=cur~=10 and cur or 20,fresh=true}
   state.speedBinds[#state.speedBinds+1]=sb
   local r=K.makeRow(sb)
   r.row.GroupTransparency=1
   r.row.Position=UDim2.fromOffset(0,4*48+#K.speedRows*48-8)
   K.speedRows[#K.speedRows+1]=r
   K.layoutSpeeds(true)
   tween(r.row,TweenInfo.new(.36,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,0,false,.05),{GroupTransparency=0})
   R.listenSpeed(sb)
  end)
  for _,sb in state.speedBinds or {} do K.speedRows[#K.speedRows+1]=K.makeRow(sb)end
  K.layoutSpeeds(false)
  K.paintSpeeds()
  function R.refreshAnimKeys()
   for _,c in ag:GetChildren() do if c:IsA('GuiObject')then c:Destroy()end end
   table.clear(K.anim)
   K.sig=R.kbSig()
   local list={}
   for k,b in state.favKeybinds or {} do list[#list+1]={k,b}end
   table.sort(list,function(a,b)return tostring(a[2].name):lower()<tostring(b[2].name):lower()end)
   if #list==0 then
    ag.Size=UDim2.new(1,0,0,48)
    local l=R.note(ag,'Bind keys from any animation menu in the library',12,R.Z+3);l.Position=UDim2.fromOffset(16,0);l.Size=UDim2.new(1,-32,1,0)
    return
   end
   ag.Size=UDim2.new(1,0,0,#list*48)
   for i,e in list do
    local k,b=e[1],e[2]
    local row=R.frame(ag,'Anim',R.Z+3);row.Position=UDim2.fromOffset(0,(i-1)*48);row.Size=UDim2.new(1,0,0,48)
    local t=R.bold(row,R.title(tostring(b.name)),13,R.Z+4);t.Position=UDim2.fromOffset(16,0);t.Size=UDim2.new(1,-154,1,0)
    local p=R.keyPill(row,R.Z+5);p.button.Position=UDim2.new(1,-50,.5,0)
    p.button.Activated:Connect(function()R.listenAnim({name=b.name,url=b.url})end)
    local x=R.soft(row,14,nil,R.Z+5);x.AnchorPoint=Vector2.new(1,.5);x.Position=UDim2.new(1,-16,.5,0);x.Size=UDim2.fromOffset(28,28)
    R.center(R.icon(x,'clear',12,C.TEXT,R.Z+7))
    x.Activated:Connect(function()
     if state.favKeybinds[k]==b then
      state.favKeybinds[k]=nil;state.saveReanimKeybinds();R.refreshKb(b.name)
      _nvL.notify('Favs',tostring(b.name):sub(1,18)..' unbound')
     end
     R.refreshAnimKeys()
    end)
    K.anim[#K.anim+1]={pill=p,key=k,name=b.name}
    if i<#list then R.rule(ag,i*48,16,R.Z+4)end
   end
  end
  function R.paintKeys()
   for k,p in K.pills do R.paintKey(p,k)end
   K.paintSpeeds()
   if R.kbSig()~=K.sig then R.refreshAnimKeys()end
   for _,a in K.anim do
    local L=R.listening
    local on=L~=nil and L.bind=='anim:'..tostring(a.name)
    local value=on and'Press a key'or R.short(a.key)
    if a.pill.label.Text~=value or a.pill.on~=on then a.pill.on=on;a.pill.set(value,on)end
   end
  end
  R.onShow.keys=function()R.refreshAnimKeys();R.paintKeys()end
 end)() end

 do (function()
  local bar=R.bar
  local B={}
  local function disc(name,icon,size,x)
   local b = createInstance('TextButton', {
     Parent = bar,
     Name = name,
     Text = '',
     AutoButtonColor = false,
     BackgroundColor3 = R.WHITE,
     BackgroundTransparency = 1,
     BorderSizePixel = 0,
     AnchorPoint = Vector2.new(1,.5),
     Position = UDim2.new(1,x,0,28),
     Size = UDim2.fromOffset(32,32),
     ZIndex = R.Z+2,
   });R.round(b,16)
   local ic=R.center(R.icon(b,icon,size,C.TEXT,R.Z+4))
   local function rest()return(b.Name=='Reverse'and B.rev)and .86 or 1 end
   b.MouseEnter:Connect(function()tween(b,R.FAST,{BackgroundTransparency=math.min(rest(),.92)})end)
   b.MouseLeave:Connect(function()tween(b,R.FAST,{BackgroundTransparency=rest()})end)
   if _G._nv_pressable then pcall(_G._nv_pressable,b,.9)end
   return b,ic
  end
  local rev,play,stop
  rev,B.revIcon=disc('Reverse','previous',16,-8)
  stop,B.stopIcon=disc('Stop','stop',15,-42)
  play,B.playIcon=disc('Play','play',22,-76)
  play.Activated:Connect(function()
   if state.reanimCurrentName then state.togglePause()
   elseif state.reanimPaused then state.setPause(false)
   elseif R.last then R.playToggle(R.last)
   else _nvL.notify('Reanim','Pick an animation first')end
   R.repaint()
  end)
  stop.Activated:Connect(function()if state.stopCurrent and state.reanimCurrentName then state.stopCurrent()end;R.repaint()end)
  rev.Activated:Connect(function()if state.toggleRewind then state.toggleRewind()end;R.repaint()end)
  local srow=R.frame(bar,'Speed',R.Z+2);srow.AnchorPoint=Vector2.new(0,.5);srow.Position=UDim2.new(0,8,0,64);srow.Size=UDim2.new(1,-16,0,18)
  local si=R.icon(srow,'speed',13,R.SUBTLE,R.Z+3);si.AnchorPoint=Vector2.new(.5,.5);si.Position=UDim2.new(0,20,.5,0)
  local sv=R.bold(srow,'1.0x',11,R.Z+3,Enum.TextXAlignment.Right);sv.AnchorPoint=Vector2.new(1,.5);sv.Position=UDim2.new(1,-4,.5,0);sv.Size=UDim2.fromOffset(40,16)
  local function stepText(n)return(state.reanimDir==-1 and'-'or'')..string.format('%.1fx',n/10)end
  local sp
  if _G._nv_appleSlider then
   sp=_G._nv_appleSlider({parent=srow,anchor=Vector2.new(0,.5),position=UDim2.new(0,50,.5,0),width=UDim.new(1,-50-52),z=R.Z+3,
    min=1,max=30,value=state.speedStep and state.speedStep()or 10,
    onChange=function(n)
     if state.setReanimSpeedStep then state.setReanimSpeedStep(n)end
     sv.Text=stepText(n)
    end,
    onRelease=function(n)
     local cfg=_G._nv_cfg
     if cfg and cfg.write then pcall(cfg.write,'ReanimPanel/Speed',n)end
    end})
  end
  if sp and sp.fill then sp.fill.BackgroundTransparency=.32 end
  R.speedBar={slider=sp,label=sv,text=stepText}
  function R.paintBar()
   local name=state.reanimCurrentName
   R.glyph(B.playIcon,(name and not state.reanimPaused)and'pause'or'play')
   B.stopIcon.ImageTransparency=name and 0 or .5
   local r=state.reanimDir==-1
   local a=R.accent()
   local hex=a:ToHex()
   if B.rev~=r or B.hex~=hex then
    B.rev,B.hex=r,hex
    tween(B.revIcon,R.QUICK,{ImageColor3=r and a:Lerp(R.WHITE,.25)or C.TEXT})
    tween(rev,R.QUICK,{BackgroundTransparency=r and .86 or 1})
    local sbf=R.speedBar and R.speedBar.slider and R.speedBar.slider.fill
    if sbf then
     local _,s=a:ToHSV()
     sbf.BackgroundColor3=s<.15 and R.WHITE or a:Lerp(R.WHITE,.2)
     sbf.BackgroundTransparency=s<.15 and .32 or .2
    end
   end
   local sb=R.speedBar
   if sb and state.speedStep then
    local n=state.speedStep()
    if sb.slider and not sb.slider.dragging()and sb.slider.get()~=n then sb.slider.set(n,true)end
    local txt=sb.text(n)
    if sb.label.Text~=txt then sb.label.Text=txt end
   end
  end
 end)() end

 do (function()
  function R.intro()
   R.introTok=(R.introTok or 0)+1
   local tok=R.introTok
   R.layer.Visible=false
   task.spawn(function()
    task.wait()
    local surf=panel:FindFirstChild('UtilitySurface')
    local t0=os.clock()
    while R.introTok==tok and panel.Visible and os.clock()-t0<1 do
     if os.clock()-t0>.1 and not(surf and surf.Parent and not surf.Visible)then break end
     task.wait()
    end
    if R.introTok~=tok or not panel.Visible then return end
    if R.pageKey=='list'then pcall(R.G.render,true)end
    local page=R.pages[R.pageKey]
    if page then page.GroupTransparency=1;page.Position=UDim2.fromOffset(0,8)end
    R.layer.Visible=true
    if _G._nv_reveal then
     pcall(_G._nv_reveal,R.chipRow,0,6)
     pcall(_G._nv_reveal,R.bar,.14,6)
    end
    pcall(R.sync)
    if page then
     tween(page,TweenInfo.new(.4,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,0,false,.12),{GroupTransparency=0,Position=UDim2.new()})
    end
   end)
  end
 end)() end

 do (function()
  function R.sync()
   R.paintHero()
   R.paintBar()
   local pk=R.pageKey
   if pk=='list'then R.G.poll()
   elseif pk=='states'then R.paintStates()
   elseif pk=='record'then R.paintRecord()
   elseif pk=='copy'then R.paintCopy()
   elseif pk=='live'then R.paintLive()
   elseif pk=='tricks'then R.paintTricks();R.paintPoles();R.paintStretch();R.paintPoint()
   elseif pk=='keys'then R.paintKeys()end
  end
  function R.repaint()pcall(R.sync)end
  task.spawn(function()
   while panel.Parent do
    if R.guard then pcall(R.guard)end
    if panel.Visible and R.layer.Visible then pcall(R.sync)end
    task.wait(.1)
   end
  end)
  task.spawn(function()
   local rng=Random.new()
   local info=TweenInfo.new(.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
   while panel.Parent do
    if panel.Visible and R.layer.Visible then
     local moving=state.reanimCurrentName~=nil and not state.reanimPaused
     for e in R.eqs do
      if e.frame.Parent and e.frame.Visible then
       for i,b in e.bars do
        tween(b,info,{Size=UDim2.fromOffset(4,moving and rng:NextInteger(4,14)or(2+i*2))})
       end
      end
     end
    end
    task.wait(.22)
   end
  end)
  panel:GetPropertyChangedSignal('Visible'):Connect(function()
   if panel.Visible then R.intro()
   else R.introTok=(R.introTok or 0)+1;R.layer.Visible=false;R.closeMenu(true);R.stopListen()end
  end)
  R.show('library',true)
  R.repaint()
  R.intro()
 end)() end
end
