-- WYX HUB native UI / Luau
local Intro=require(script.Parent.Intro)
local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local Marketplace=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
local LocalPlayer=Players.LocalPlayer
local WYX={Flags={},_connections={},_controls={},_ready=false}
local C={bg=Color3.fromRGB(21,34,86),panel=Color3.fromRGB(18,29,65),hover=Color3.fromRGB(39,63,123),line=Color3.fromRGB(85,117,202),blue=Color3.fromRGB(65,105,225),text=Color3.fromRGB(239,242,249),muted=Color3.fromRGB(170,190,226),green=Color3.fromRGB(57,211,145)}
local function new(class,p,props)
 local x=Instance.new(class)
 for k,v in pairs(props or {}) do x[k]=v end
 x.Parent=p
 return x
end
local function round(p,r) new("UICorner",p,{CornerRadius=UDim.new(0,r or 8)}) end
local function edge(p) new("UIStroke",p,{Color=C.line,Transparency=.25,Thickness=1}) end
local function anim(x,props,t)
 local a=Tween:Create(x,TweenInfo.new(t or .18,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props)
 a:Play()
 return a
end
local function text(p,s,size,pos,dim,color,bold)
 return new("TextLabel",p,{BackgroundTransparency=1,Text=tostring(s),TextSize=size,TextColor3=color or C.text,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,Position=pos,Size=dim,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function btn(p,s,pos,dim)
 local b=new("TextButton",p,{AutoButtonColor=false,Text=s,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=C.text,BackgroundColor3=C.panel,Position=pos,Size=dim})
 round(b,7)
 return b
end
local function connect(signal,fn)
 local c=signal:Connect(fn)
 table.insert(WYX._connections,c)
 return c
end
local function invoke(callback,value)
 if callback then
  local ok,err=pcall(callback,value)
  if not ok then warn("[WYX callback]",err) end
 end
end
-- Stroke icons, not emoji or glyph placeholders.
local icons={
 Home={{{3,11},{12,3},{21,11}},{{6,9},{6,21},{18,21},{18,9}},{{10,21},{10,15},{14,15},{14,21}}},
 Aimbot={{{12,2},{12,8}},{{12,16},{12,22}},{{2,12},{8,12}},{{16,12},{22,12}},{{8,5},{16,5},{19,8},{19,16},{16,19},{8,19},{5,16},{5,8},{8,5}}},
 Trigger={{{13,2},{5,14},{11,14},{10,22},{20,9},{13,9},{13,2}}},
 Hitbox={{{3,8},{3,3},{8,3}},{{16,3},{21,3},{21,8}},{{21,16},{21,21},{16,21}},{{8,21},{3,21},{3,16}},{{8,12},{16,12}},{{12,8},{12,16}}},
 Movement={{{12,2},{12,22}},{{2,12},{22,12}},{{8,6},{12,2},{16,6}},{{8,18},{12,22},{16,18}},{{6,8},{2,12},{6,16}},{{18,8},{22,12},{18,16}}},
 Visuals={{{2,12},{6,7},{12,5},{18,7},{22,12},{18,17},{12,19},{6,17},{2,12}},{{12,8},{16,12},{12,16},{8,12},{12,8}}},
 Settings={{{9,2},{15,2},{16,5},{19,6},{22,10},{20,13},{21,17},{17,20},{14,19},{12,22},{9,19},{5,20},{2,16},{4,12},{2,9},{5,5},{8,5},{9,2}},{{9,9},{15,9},{15,15},{9,15},{9,9}}}
}
local function icon(parent,name)
 local f=new("Frame",parent,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(24,24)})
 for _,path in ipairs(icons[name] or icons.Home) do
  for i=1,#path-1 do
   local a,b=path[i],path[i+1]
   local dx,dy=b[1]-a[1],b[2]-a[2]
   local line=new("Frame",f,{BackgroundColor3=C.text,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset((a[1]+b[1])/2,(a[2]+b[2])/2),Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+.6,1.6),Rotation=math.deg(math.atan2(dy,dx))})
   round(line,2)
  end
 end
end
local function card(p,h)
 local f=new("Frame",p,{BackgroundColor3=C.panel,BackgroundTransparency=.20,Size=UDim2.new(1,-4,0,h),BorderSizePixel=0})
 round(f,9); edge(f)
 return f
end
local function row(p,name,h)
 local f=card(p,h or 48)
 text(f,name,13,UDim2.fromOffset(13,0),UDim2.new(.56,-13,1,0),C.text,true)
 return f
end
local function account(p)
 local f=card(p,91)
 local avatar=new("ImageLabel",f,{BackgroundColor3=C.hover,Position=UDim2.fromOffset(14,14),Size=UDim2.fromOffset(62,62),Image=""})
 round(avatar,31)
 text(f,LocalPlayer.DisplayName,17,UDim2.fromOffset(90,10),UDim2.new(1,-103,0,26),C.text,true)
 text(f,"@"..LocalPlayer.Name,12,UDim2.fromOffset(90,35),UDim2.new(1,-103,0,19),C.muted)
 text(f,"●  Roblox conectado",12,UDim2.fromOffset(90,56),UDim2.new(1,-103,0,18),C.green)
 task.spawn(function()
  local ok,image=pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
  if ok and avatar.Parent then avatar.Image=image end
 end)
 local g=card(p,72)
 text(g,"EXPERIÊNCIA ATUAL",10,UDim2.fromOffset(15,10),UDim2.new(1,-30,0,15),C.muted,true)
 local title=text(g,"Place "..tostring(game.PlaceId),16,UDim2.fromOffset(15,28),UDim2.new(1,-30,0,23),C.text,true)
 task.spawn(function()
  local ok,info=pcall(function() return Marketplace:GetProductInfo(game.PlaceId,Enum.InfoType.Asset) end)
  if ok and info and info.Name and title.Parent then title.Text=info.Name; WYX.GameName=info.Name end
 end)
 local d=card(p,76)
 text(d,"DISCORD RICH PRESENCE",10,UDim2.fromOffset(15,10),UDim2.new(1,-30,0,16),C.muted,true)
 text(d,"WYX HUB  /  Desktop companion",14,UDim2.fromOffset(15,29),UDim2.new(1,-30,0,20),C.text,true)
 text(d,"Integração opcional • conexão não verificada",11,UDim2.fromOffset(15,50),UDim2.new(1,-30,0,16),C.muted)
end
function WYX:CreateWindow(opts)
 local pg=LocalPlayer:WaitForChild("PlayerGui")
 local old=pg:FindFirstChild("WYXHub")
 if old then old:Destroy() end
 local gui=new("ScreenGui",pg,{Name="WYXHub",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=80,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 self.Gui=gui
 self._ready=false
 table.clear(self._controls)
 table.clear(self.Flags)
 local panel=new("CanvasGroup",gui,{Name="Window",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(700,440),BackgroundColor3=C.bg,BackgroundTransparency=1,BorderSizePixel=0,GroupTransparency=1})
 round(panel,15)
 -- Local frosted-glass appearance: no global Lighting blur or camera modification.
 local glass=new("Frame",panel,{Name="SapphireGlass",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=.14,BorderSizePixel=0,Active=false})
 round(glass,15)
 new("UIGradient",glass,{Rotation=126,Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(45,74,151)),
  ColorSequenceKeypoint.new(.38,Color3.fromRGB(25,43,100)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(9,17,43))
 })})
 local rim=new("UIStroke",glass,{Color=Color3.fromRGB(120,155,255),Transparency=.45,Thickness=1})
 new("UIGradient",rim,{Rotation=115,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(1,.65)})})
 local scale=new("UIScale",panel,{Scale=1})
 local function resize()
  local v=gui.AbsoluteSize
  scale.Scale=math.clamp(math.min((v.X-24)/700,(v.Y-24)/440),.25,1)
 end
 resize(); connect(gui:GetPropertyChangedSignal("AbsoluteSize"),resize)
 local top=new("Frame",panel,{BackgroundTransparency=1,Size=UDim2.new(1,0,0,54),Active=true})
 text(top,"WYX",18,UDim2.fromOffset(48,0),UDim2.fromOffset(48,54),C.text,true)
 text(top,"HUB",18,UDim2.fromOffset(94,0),UDim2.fromOffset(48,54),Color3.fromRGB(139,170,255),true)
 local separator=new("Frame",top,{BackgroundColor3=Color3.fromRGB(115,145,225),BackgroundTransparency=.62,BorderSizePixel=0,Position=UDim2.new(0,12,1,-1),Size=UDim2.new(1,-24,0,1)})
 local mini=btn(top,"−",UDim2.new(1,-43,0,12),UDim2.fromOffset(30,30))
 mini.Activated:Connect(function() panel.Visible=false end)
 local rail=new("Frame",panel,{BackgroundColor3=C.panel,BackgroundTransparency=.28,Position=UDim2.fromOffset(10,58),Size=UDim2.new(0,54,1,-68)})
 round(rail,9)
 new("UIListLayout",rail,{HorizontalAlignment=Enum.HorizontalAlignment.Center,Padding=UDim.new(0,5)})
 new("UIPadding",rail,{PaddingTop=UDim.new(0,7)})
 local heading=text(panel,"Home",20,UDim2.fromOffset(82,58),UDim2.new(1,-104,0,32),C.text,true)
 local body=new("Frame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(82,99),Size=UDim2.new(1,-97,1,-114)})
 local tabs={}
 local win={}
 local active
 local function selectTab(t)
  if active then active.page.Visible=false; anim(active.button,{BackgroundColor3=C.panel}) end
  active=t; heading.Text=t.name; t.page.Visible=true; t.page.ScrollBarImageTransparency=.2
  anim(t.button,{BackgroundColor3=C.blue})
 end
 function win:CreateTab(name,_icon)
  local b=btn(rail,"",UDim2.new(),UDim2.fromOffset(40,40))
  icon(b,name)
  local page=new("ScrollingFrame",body,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollBarImageColor3=C.blue,Visible=false})
  new("UIListLayout",page,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
  local t={name=name,button=b,page=page}
  table.insert(tabs,t)
  b.Activated:Connect(function() selectTab(t) end)
  b.MouseEnter:Connect(function() if active~=t then anim(b,{BackgroundColor3=C.hover}) end end)
  b.MouseLeave:Connect(function() if active~=t then anim(b,{BackgroundColor3=C.panel}) end end)
  if not active then selectTab(t) end
  if name=="Home" then account(page) end
  function t:CreateSection(s)
   return text(page,string.upper(s),11,UDim2.new(),UDim2.new(1,0,0,24),C.muted,true)
  end
  function t:CreateParagraph(o)
   local f=card(page,74)
   text(f,o.Title,13,UDim2.fromOffset(13,6),UDim2.new(1,-26,0,20),C.text,true)
   local l=text(f,o.Content,12,UDim2.fromOffset(13,28),UDim2.new(1,-26,0,40),C.muted)
   l.TextWrapped=true; l.TextTruncate=Enum.TextTruncate.None
   return f
  end
  function t:CreateButton(o)
   local f=row(page,o.Name)
   local b2=btn(f,"Executar",UDim2.new(1,-105,0,9),UDim2.fromOffset(91,30))
   b2.Activated:Connect(function() invoke(o.Callback) end)
   return f
  end
  function t:CreateToggle(o)
   local f=row(page,o.Name)
   local track=btn(f,"",UDim2.new(1,-64,.5,-12),UDim2.fromOffset(47,24))
   local knob=new("Frame",track,{BackgroundColor3=C.text,Size=UDim2.fromOffset(16,16),Position=UDim2.fromOffset(4,4)})
   round(knob,8)
   local value=o.CurrentValue==true
   local control={}
   function control:Set(v)
    value=v==true; anim(track,{BackgroundColor3=value and C.blue or C.line}); anim(knob,{Position=UDim2.fromOffset(value and 27 or 4,4)}); WYX.Flags[o.Flag or o.Name]=value; invoke(o.Callback,value)
   end
   track.BackgroundColor3=value and C.blue or C.line; knob.Position=UDim2.fromOffset(value and 27 or 4,4)
   track.Activated:Connect(function() control:Set(not value) end)
   WYX._controls[o.Flag or o.Name]=control; WYX.Flags[o.Flag or o.Name]=value
   return control
  end
  function t:CreateSlider(o)
   local f=row(page,o.Name,62)
   local min,max=o.Range[1],o.Range[2]
   local value=o.CurrentValue or min
   local label=text(f,tostring(value).." "..(o.Suffix or ""),12,UDim2.new(1,-112,0,5),UDim2.fromOffset(100,20),C.muted)
   label.TextXAlignment=Enum.TextXAlignment.Right
   local track=btn(f,"",UDim2.new(.52,0,0,36),UDim2.new(.45,0,0,8))
   track.BackgroundColor3=C.line
   local fill=new("Frame",track,{Size=UDim2.fromScale(math.clamp((value-min)/(max-min),0,1),1),BackgroundColor3=C.blue,BorderSizePixel=0}); round(fill,4)
   local control={}
   function control:Set(v)
    local step=o.Increment or 1
    value=math.clamp(min+math.floor((v-min)/step+.5)*step,min,max)
    fill.Size=UDim2.fromScale((value-min)/(max-min),1); label.Text=string.format("%.3g %s",value,o.Suffix or "")
    WYX.Flags[o.Flag or o.Name]=value; invoke(o.Callback,value)
   end
   local drag=false
   local function update(x) control:Set(min+math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)*(max-min)) end
   track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=true; update(i.Position.X) end end)
   connect(Input.InputChanged,function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then update(i.Position.X) end end)
   connect(Input.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end end)
   WYX._controls[o.Flag or o.Name]=control; WYX.Flags[o.Flag or o.Name]=value
   return control
  end
  function t:CreateDropdown(o)
   local f=row(page,o.Name)
   local val=type(o.CurrentOption)=="table" and o.CurrentOption[1] or o.CurrentOption
   local b2=btn(f,tostring(val or "Selecionar").."  ▾",UDim2.new(.57,0,0,9),UDim2.new(.40,0,0,30))
   local options=o.Options or {}
   local expanded=false
   local menu=new("Frame",f,{BackgroundTransparency=1,Position=UDim2.fromOffset(12,49),Size=UDim2.new(1,-24,0,0),Visible=false})
   new("UIListLayout",menu,{Padding=UDim.new(0,4)})
   local control={}
   local function close() expanded=false; menu.Visible=false; f.Size=UDim2.new(1,-4,0,48) end
   function control:Set(v)
    val=type(v)=="table" and v[1] or v; b2.Text=tostring(val).."  ▾"; WYX.Flags[o.Flag or o.Name]=val; close(); invoke(o.Callback,{val})
   end
   for _,v in ipairs(options) do
    local option=btn(menu,tostring(v),UDim2.new(),UDim2.new(1,0,0,28))
    option.Activated:Connect(function() control:Set(v) end)
   end
   b2.Activated:Connect(function()
    if expanded then close() else expanded=true; menu.Visible=true; f.Size=UDim2.new(1,-4,0,54+#options*32) end
   end)
   WYX._controls[o.Flag or o.Name]=control; WYX.Flags[o.Flag or o.Name]=val
   return control
  end
  function t:CreateColorPicker(o)
   local f=row(page,o.Name,64)
   local swatch=btn(f,"",UDim2.new(.58,0,0,12),UDim2.fromOffset(26,26))
   local value=o.Color or C.blue
   swatch.BackgroundColor3=value
   local field=new("TextBox",f,{BackgroundColor3=C.hover,Text="#"..value:ToHex(),TextColor3=C.text,TextSize=12,Font=Enum.Font.Gotham,ClearTextOnFocus=false,Position=UDim2.new(.65,0,0,12),Size=UDim2.new(.32,0,0,28)})
   round(field,6)
   local control={}
   function control:Set(v)
    value=v; swatch.BackgroundColor3=v; field.Text="#"..v:ToHex(); WYX.Flags[o.Flag or o.Name]=v; invoke(o.Callback,v)
   end
   field.FocusLost:Connect(function()
    local hex=field.Text:gsub("#","")
    if #hex==6 and hex:match("^%x+$") then control:Set(Color3.fromHex(hex)) else field.Text="#"..value:ToHex() end
   end)
   WYX._controls[o.Flag or o.Name]=control; WYX.Flags[o.Flag or o.Name]=value
   return control
  end
  return t
 end
 connect(Input.InputBegan,function(i,processed) if not processed and i.KeyCode==Enum.KeyCode.K then panel.Visible=not panel.Visible end end)
 local moving,start,initial=false,nil,nil
 top.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then moving=true; start=i.Position; initial=panel.Position end end)
 connect(Input.InputChanged,function(i)
  if moving and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
   local d=i.Position-start; panel.Position=UDim2.new(initial.X.Scale,initial.X.Offset+d.X,initial.Y.Scale,initial.Y.Offset+d.Y)
  end
 end)
 connect(Input.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then moving=false end end)
 task.spawn(function()
  RunService.RenderStepped:Wait()
  local ok,logo=pcall(Intro.play,gui,function()
   local p=panel.AbsolutePosition+Vector2.new(26,27)*scale.Scale
   return UDim2.fromOffset(p.X,p.Y)
  end,false,function() anim(panel,{GroupTransparency=0},.65) end)
  if not gui.Parent then return end
  if ok and logo then logo.Parent=top; logo.Position=UDim2.fromOffset(26,27) elseif not ok then warn('[WYX Intro]',logo) end
  panel.GroupTransparency=0
  WYX._ready=true
 end)
 return win
end
function WYX:Notify(o)
 if not self.Gui then return end
 if not self._ready then
  task.delay(.2,function() if self.Gui then self:Notify(o) end end)
  return
 end
 local f=new("Frame",self.Gui,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-16,1,-16),Size=UDim2.fromOffset(300,78),BackgroundColor3=C.panel,ZIndex=30})
 round(f,9);edge(f)
 text(f,o.Title or "WYX HUB",14,UDim2.fromOffset(12,6),UDim2.new(1,-24,0,22),C.text,true).ZIndex=31
 local l=text(f,o.Content or "",12,UDim2.fromOffset(12,30),UDim2.new(1,-24,0,40),C.muted);l.TextWrapped=true;l.ZIndex=31
 task.delay(o.Duration or 4,function() if f.Parent then f:Destroy() end end)
end
-- Only a session cache in Studio; no executor filesystem dependency.
function WYX:SaveConfiguration()
 local pg=LocalPlayer:WaitForChild("PlayerGui")
 for name,value in pairs(self.Flags) do
  pg:SetAttribute("WYX_"..name,value)
 end
 self:Notify({Title="WYX HUB",Content="Preferências salvas nesta sessão."})
end
function WYX:LoadConfiguration()
 local pg=LocalPlayer:WaitForChild("PlayerGui")
 for name,control in pairs(self._controls) do
  local value=pg:GetAttribute("WYX_"..name)
  if value~=nil then control:Set(value) end
 end
end
function WYX:Destroy()
 for _,c in ipairs(self._connections) do c:Disconnect() end
 table.clear(self._connections)
 if self.Gui then self.Gui:Destroy(); self.Gui=nil end
end
return WYX
