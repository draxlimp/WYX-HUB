-- WYX HUB Sapphire / standalone. LocalScript in StarterPlayerScripts.
local Intro=(function()
-- WYX HUB / Sapphire intro v2
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local AssetService=game:GetService("AssetService")
local Intro={}
local W,H=144,192
local top=Color3.fromRGB(92,137,255)
local bottom=Color3.fromRGB(16,36,112)
local neon=Color3.fromRGB(141,178,255)
-- Rebuilt cubic contours, with a cutout; normalized to original silhouette.
local curves={
{{.60,0},{.84,.15},{1,.42},{1,.64},{1,.85},{.79,1},{.50,1},{.22,1},{0,.85},{0,.64},{0,.46},{.075,.32},{.20,.21},{.18,.33},{.29,.43},{.43,.40},{.64,.36},{.69,.24},{.60,0}},
{{.75,.45},{.67,.52},{.56,.55},{.43,.57},{.32,.59},{.28,.64},{.28,.72},{.28,.82},{.36,.87},{.45,.86},{.60,.86},{.77,.76},{.78,.64},{.79,.58},{.77,.50},{.75,.45}}
}
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent
 return o
end
local function tween(o,t,p)
 local a=TweenService:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),p)
 a:Play()
 return a
end
local function sample(path)
 local pts={}
 for i=1,#path-3,3 do
  local a,b,c,d=path[i],path[i+1],path[i+2],path[i+3]
  for n=0,31 do
   local t=n/32
   local u=1-t
   local function at(k) return u^3*a[k]+3*u*u*t*b[k]+3*u*t*t*c[k]+t^3*d[k] end
   table.insert(pts,Vector2.new(at(1)*W,at(2)*H))
  end
 end
 table.insert(pts,pts[1])
 return pts
end
local paths={sample(curves[1]),sample(curves[2])}
local function intersections(y)
 local xs={}
 for _,path in ipairs(paths) do
  for i=1,#path-1 do
   local a,b=path[i],path[i+1]
   if (a.Y<=y and b.Y>y) or (b.Y<=y and a.Y>y) then
    table.insert(xs,a.X+(y-a.Y)*(b.X-a.X)/(b.Y-a.Y))
   end
  end
 end
 table.sort(xs)
 return xs
end
local function gradient(y)
 return top:Lerp(bottom,math.clamp(y,0,1))
end
local function hdFill(parent)
 local rw,rh=384,512
 local image=AssetService:CreateEditableImage({Size=Vector2.new(rw,rh)})
 if not image then error("EditableImage budget unavailable") end
 local ok,result=pcall(function()
  local rgba=buffer.create(rw*rh*4)
  -- Four subpixel scanlines per row, with analytical horizontal coverage.
  for y=0,rh-1 do
   local coverage=table.create(rw,0)
   for sub=0,3 do
    local xs=intersections((y+(sub+.5)/4)*H/rh)
    for i=1,#xs-1,2 do
     local a,b=xs[i]*rw/W,xs[i+1]*rw/W
     for x=math.max(0,math.floor(a)),math.min(rw-1,math.ceil(b)-1) do
      coverage[x+1]+=math.max(0,math.min(b,x+1)-math.max(a,x))*.25
     end
    end
   end
   local c=gradient(y/(rh-1))
   for x=0,rw-1 do
    local offset=(y*rw+x)*4
    buffer.writeu8(rgba,offset,math.floor(c.R*255+.5))
    buffer.writeu8(rgba,offset+1,math.floor(c.G*255+.5))
    buffer.writeu8(rgba,offset+2,math.floor(c.B*255+.5))
    buffer.writeu8(rgba,offset+3,math.floor(math.clamp(coverage[x+1],0,1)*255+.5))
   end
   if y%64==63 then task.wait() end
  end
  image:WritePixelsBuffer(Vector2.zero,Vector2.new(rw,rh),rgba)
  local label=make("ImageLabel",parent,{Name="FlameHD",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ImageContent=Content.fromObject(image),ZIndex=12})
  parent.Destroying:Once(function() image:Destroy() end)
  return label
 end)
 if not ok then image:Destroy(); error(result) end
 return result
end
local function fallback(parent)
 -- High density vector scanlines when the experience disallows EditableImage.
 for y=0,H-1 do
  local xs=intersections(y+.5)
  local c=gradient(y/H)
  for i=1,#xs-1,2 do
   make("Frame",parent,{BackgroundColor3=c,BorderSizePixel=0,Position=UDim2.fromOffset(xs[i],y),Size=UDim2.fromOffset(xs[i+1]-xs[i],1.05),ZIndex=12})
  end
 end
end
local function line(parent,a,delta,width,c,alpha,z)
 local f=make("Frame",parent,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(a.X,a.Y),Size=UDim2.fromOffset(0,width),Rotation=math.deg(math.atan2(delta.Y,delta.X)),BackgroundColor3=c,BackgroundTransparency=alpha,BorderSizePixel=0,ZIndex=z,Visible=false})
 make("UICorner",f,{CornerRadius=UDim.new(1,0)})
 return f
end
function Intro.logo(parent,size,position)
 local root=make("Frame",parent,{Name="WYXFlame",AnchorPoint=Vector2.new(.5,.5),Position=position,Size=UDim2.fromOffset(W,H),BackgroundTransparency=1,ZIndex=12})
 local scale=make("UIScale",root,{Scale=size/H})
 local fill=make("CanvasGroup",root,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),GroupTransparency=1,ZIndex=12})
 local ready=false
 task.spawn(function()
  local ok=pcall(hdFill,fill)
  if not ok and fill.Parent then fallback(fill) end
  ready=true
 end)
 local segments={}
 local total=0
 for _,path in ipairs(paths) do
  for i=1,#path-1 do
   local a,b=path[i],path[i+1]
   local d=b-a
   local length=d.Magnitude
   if length>.01 then
    local core=line(root,a,d,1.55,neon,0,15)
    local mid=line(root,a,d,4.8,Color3.fromRGB(65,105,225),.65,14)
    local halo=line(root,a,d,9.5,Color3.fromRGB(45,82,225),.90,13)
    table.insert(segments,{a=a,dir=d.Unit,start=total,length=length,layers={{core,1.55},{mid,4.8},{halo,9.5}}})
    total+=length
   end
  end
 end
 return {root=root,scale=scale,fill=fill,segments=segments,total=total,ready=function() return ready end}
end
function Intro.play(gui,target,reducedMotion,onMove)
 local mark=Intro.logo(gui,156,UDim2.fromScale(.5,.43))
 local spinner=make("Frame",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.43,112),Size=UDim2.fromOffset(28,28),BackgroundTransparency=1,ZIndex=16})
 for i=0,23 do
  local a=i*math.pi/12
  local d=make("Frame",spinner,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(14+10*math.cos(a),14+10*math.sin(a)),Size=UDim2.fromOffset(3.1,1.8),Rotation=math.deg(a)+90,BackgroundColor3=neon,BackgroundTransparency=.08+.90*i/23,BorderSizePixel=0,ZIndex=16})
  make("UICorner",d,{CornerRadius=UDim.new(1,0)})
 end
 local duration=reducedMotion and .18 or 2.05
 local t0=os.clock()
 local previous=0
 local index=1
 local function reveal(s,amount)
  local pos=s.a+s.dir*amount*.5
  for _,layer in ipairs(s.layers) do
   local f=layer[1]
   f.Visible=amount>0
   f.Position=UDim2.fromOffset(pos.X,pos.Y)
   f.Size=UDim2.fromOffset(amount+.35,layer[2])
  end
 end
 repeat
  local dt=os.clock()-t0
  local p=math.clamp(dt/duration,0,1)
  local drawn=mark.total*(p*p*(3-2*p))
  while index<=#mark.segments do
   local s=mark.segments[index]
   local n=math.clamp(drawn-s.start,0,s.length)
   reveal(s,n)
   if n<s.length then break end
   index+=1
  end
  spinner.Rotation=dt*240
  RunService.RenderStepped:Wait()
 until os.clock()-t0>=duration or not gui.Parent
 if not gui.Parent then return end
 for i=index,#mark.segments do reveal(mark.segments[i],mark.segments[i].length) end
 local deadline=os.clock()+3
 while not mark.ready() and os.clock()<deadline and gui.Parent do
  spinner.Rotation=(os.clock()-t0)*240
  RunService.RenderStepped:Wait()
 end
 if not gui.Parent then return end
 tween(mark.fill,.55,{GroupTransparency=0})
 for _,s in ipairs(mark.segments) do
  for _,layer in ipairs(s.layers) do tween(layer[1],.6,{BackgroundTransparency=1}) end
 end
 local hold=os.clock()
 while os.clock()-hold<.68 and gui.Parent do
  spinner.Rotation=(os.clock()-t0)*240
  RunService.RenderStepped:Wait()
 end
 spinner:Destroy()
 if not gui.Parent then return end
 for _,s in ipairs(mark.segments) do for _,layer in ipairs(s.layers) do layer[1]:Destroy() end end
 if onMove then onMove() end
 local motion=tween(mark.root,.82,{Position=target()})
 tween(mark.scale,.82,{Scale=26/H})
 motion.Completed:Wait()
 return mark.root
end
return Intro

end)()
local NativeUI=(function()
-- WYX HUB native UI / Luau
-- Intro bundled above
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

end)()

-- WYX HUB | Native UI
-- Revisao de interface, diagnostico e estabilidade visual
-- Sem integracao de codigo privado do MVSD.

local Rayfield = NativeUI

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer

local Config = {
    Aimbot = false,
    FOV = 150,
    Smoothness = 50,
    ShowFOV = true,
    TeamCheck = true,
    WallCheck = true,
    AimPart = "Head",

    Triggerbot = false,
    TriggerAimMode = "Auto",
    TriggerFireMode = "Auto",
    TriggerInterval = 0.08,
    TriggerPulse = 0.035,
    TriggerRange = 1000,
    TriggerDebug = false,
    HitboxExpander = false,
    HitboxPart = "HumanoidRootPart",
    HitboxPreview = true,
    HitboxScale = 2,
    HitboxMode = "Preview",
    HitboxColor = Color3.fromRGB(65, 105, 225),
    HitboxTransparency = 0.8,
    MoveEnabled = false,
    MoveMode = "WalkSpeed",
    MoveSpeed = 24,
    CameraFOV = 70,
    CustomCameraFOV = false,

    ESP = false,
    Names = true,
    Health = true,
    Distance = true,
    ESPColor = Color3.fromRGB(255, 50, 50),
    FOVColor = Color3.fromRGB(255, 255, 255)
}

local Holding = false
local Running = true
local ESPObjects = {}
local Connections = {}

local Window = Rayfield:CreateWindow({
    Name = "WYX | Universal",
    LoadingTitle = "WYX HUB",
    LoadingSubtitle = "Native UI",
    Theme = "Default",
    ToggleUIKeybind = "K",

    ConfigurationSaving = {
        Enabled = true,
        FolderName = "WYX_HUB",
        FileName = "Universal"
    },

    Discord = {
        Enabled = false
    },

    KeySystem = false
})

local HomeTab = Window:CreateTab("Home", 0)
local AimTab = Window:CreateTab("Aimbot", 0)
local TriggerTab = Window:CreateTab("Trigger", 0)
local HitboxTab = Window:CreateTab("Hitbox", 0)
local MoveTab = Window:CreateTab("Movement", 0)
local ESPTab = Window:CreateTab("Visuals", 0)
local SettingsTab = Window:CreateTab("Settings", 0)

HomeTab:CreateSection("WYX HUB | V3")
HomeTab:CreateParagraph({
    Title = "WYX Native UI",
    Content = "K: menu | RMB: mira | preferencias de sessao."
})
HomeTab:CreateParagraph({
    Title = "Compatibilidade",
    Content = "PlaceId: " .. tostring(game.PlaceId) .. "\nA compatibilidade especifica com armas do MVSD nao foi verificada."
})

-- FOV CIRCLE

local Gui = Instance.new("ScreenGui")
Gui.Name = "WYX_FOV"
Gui.IgnoreGuiInset = true
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 100
Gui.Parent = LP:WaitForChild("PlayerGui")

local Circle = Instance.new("Frame")
Circle.AnchorPoint = Vector2.new(0.5, 0.5)
Circle.BackgroundTransparency = 1
Circle.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(1, 0)
Corner.Parent = Circle

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 1.5
Stroke.Color = Config.FOVColor
Stroke.Parent = Circle

-- TARGET CHECK

local function IsEnemy(player)
    if player == LP then
        return false
    end

    if Config.TeamCheck
        and not LP.Neutral
        and not player.Neutral
        and LP.Team
        and player.Team == LP.Team then
        return false
    end

    return true
end

local function IsVisible(character, part)
    if not Config.WallCheck then
        return true
    end

    local Camera = workspace.CurrentCamera

    local Params = RaycastParams.new()
    Params.FilterType = Enum.RaycastFilterType.Exclude

    local Ignore = {Camera}

    if LP.Character then
        table.insert(Ignore, LP.Character)
    end

    Params.FilterDescendantsInstances = Ignore

    local Origin = Camera.CFrame.Position

    local Result = workspace:Raycast(
        Origin,
        part.Position - Origin,
        Params
    )

    return Result == nil
        or Result.Instance:IsDescendantOf(character)
end

local function GetTarget()
    local Camera = workspace.CurrentCamera
    if not Camera then return nil end

    local Mouse = UIS:GetMouseLocation()
    local Closest = nil
    local BestDistance = Config.FOV

    for _, player in ipairs(Players:GetPlayers()) do
        if IsEnemy(player) then
            local Character = player.Character

            if Character then
                local Humanoid =
                    Character:FindFirstChildOfClass("Humanoid")

                local Part =
                    Character:FindFirstChild(Config.AimPart)
                    or Character:FindFirstChild("HumanoidRootPart")

                if Part and Humanoid and Humanoid.Health > 0 then
                    local Position, OnScreen =
                        Camera:WorldToViewportPoint(Part.Position)

                    if OnScreen and Position.Z > 0 then
                        local Distance = (
                            Vector2.new(Position.X, Position.Y)
                            - Mouse
                        ).Magnitude

                        if Distance < BestDistance
                            and IsVisible(Character, Part) then

                            BestDistance = Distance
                            Closest = Part
                        end
                    end
                end
            end
        end
    end

    return Closest
end

-- AIMBOT INPUT

table.insert(Connections, UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        Holding = true
    end
end))

table.insert(Connections, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        Holding = false
    end
end))

table.insert(Connections, UIS.WindowFocusReleased:Connect(function()
    Holding = false
end))

-- AIMBOT RENDER

RunService:BindToRenderStep(
    "WYX_Aimbot",
    Enum.RenderPriority.Camera.Value + 1,
    function(dt)

        if not Running then return end

        local Camera = workspace.CurrentCamera
        if not Camera then return end

        local Mouse = UIS:GetMouseLocation()

        Circle.Visible = Config.ShowFOV and Config.Aimbot

        Circle.Position = UDim2.fromOffset(
            Mouse.X,
            Mouse.Y
        )

        Circle.Size = UDim2.fromOffset(
            Config.FOV * 2,
            Config.FOV * 2
        )

        Stroke.Color = Config.FOVColor

        if Config.Aimbot and Holding then
            local Target = GetTarget()

            if Target then
                local Desired = CFrame.lookAt(
                    Camera.CFrame.Position,
                    Target.Position
                )

                local Alpha = 1 - math.exp(
                    -dt * (120 / Config.Smoothness)
                )

                if Config.Smoothness == 1 then
                    Alpha = 1
                end

                Camera.CFrame = Camera.CFrame:Lerp(
                    Desired,
                    math.clamp(Alpha, 0, 1)
                )
            end
        end
    end
)

-- TRIGGERBOT | exact ray hit + mandatory obstruction check.
local TriggerParams = RaycastParams.new()
TriggerParams.FilterType = Enum.RaycastFilterType.Exclude
TriggerParams.IgnoreWater = true
local VisibilityParams = RaycastParams.new()
VisibilityParams.FilterType = Enum.RaycastFilterType.Exclude
VisibilityParams.IgnoreWater = true
local LastShot = -math.huge
local LastTriggerWarning = -math.huge
local WindowFocused = true
local PendingRelease = nil
local TriggerGeneration = 0
local TriggerStatus = "Desativado"
local LastDiagnostic = 0

local function SetTriggerStatus(value)
    if TriggerStatus == value then return end
    TriggerStatus = value
    if Config.TriggerDebug and os.clock() - LastDiagnostic >= 0.5 then
        LastDiagnostic = os.clock()
        print("[WYX Trigger] " .. value)
    end
end

local function TriggerWarning(Message)
    if os.clock() - LastTriggerWarning >= 5 then
        LastTriggerWarning = os.clock()
        warn("[WYX Triggerbot] " .. tostring(Message))
    end
end

local function ReleaseTrigger()
    TriggerGeneration = TriggerGeneration + 1
    local Release = PendingRelease
    PendingRelease = nil
    if Release then pcall(Release) end
end

local function PulseTrigger(Press, Release)
    if Release then
        PendingRelease = Release
    end
    local OK, Error = pcall(Press)
    if not OK then
        SetTriggerStatus("Falha de entrada")
        ReleaseTrigger()
        TriggerWarning(Error)
        return false
    end
    LastShot = os.clock()
    SetTriggerStatus("Entrada enviada (disparo nao confirmado)")
    if Release then
        TriggerGeneration = TriggerGeneration + 1
        local Generation = TriggerGeneration
        task.delay(Config.TriggerPulse, function()
            if TriggerGeneration == Generation then ReleaseTrigger() end
        end)
    end
    return true
end

local function FireTrigger(Character)
    local Mode = Config.TriggerFireMode
    -- Prefer the documented Tool API when Auto is selected.
    local Equipped = Character:FindFirstChildOfClass("Tool")
    if Mode == "Auto" and Equipped then
        if not Equipped.Enabled then
            SetTriggerStatus("Tool em cooldown ou desativada")
            return false
        end
        return PulseTrigger(function() Equipped:Activate() end, function()
            if Equipped.Parent then Equipped:Deactivate() end
        end)
    end
    -- Optional input functions are environment-dependent, not Roblox APIs.
    if Mode ~= "Tool" then
        if type(mouse1press) == "function" and type(mouse1release) == "function" then
            if PulseTrigger(mouse1press, mouse1release) then return true end
        elseif type(mouse1click) == "function" then
            if PulseTrigger(mouse1click, nil) then return true end
        end
        if Mode == "Mouse" then
            SetTriggerStatus("Entrada Mouse indisponivel")
            TriggerWarning("Mouse input unavailable or failed.")
            return false
        end
    end
    local Weapon = Character:FindFirstChildOfClass("Tool")
    if Weapon and Weapon.Enabled then
        return PulseTrigger(function() Weapon:Activate() end, function()
            if Weapon.Parent then Weapon:Deactivate() end
        end)
    end
    SetTriggerStatus("Nenhuma Tool pronta ou metodo de entrada disponivel")
    TriggerWarning("No supported input method or ready equipped Tool.")
    return false
end

local function TriggerTarget(Camera, Character)
    local Point = UIS:GetMouseLocation()
    if Config.TriggerAimMode == "Center" or
        (Config.TriggerAimMode == "Auto" and (
            UIS.MouseBehavior == Enum.MouseBehavior.LockCenter
            or not UIS.MouseIconEnabled
            or (Config.Aimbot and Holding))) then
        Point = Camera.ViewportSize / 2
    end
    local Ray = Camera:ViewportPointToRay(Point.X, Point.Y)
    TriggerParams.FilterDescendantsInstances = {Character, Camera}
    local Hit = workspace:Raycast(Ray.Origin, Ray.Direction * Config.TriggerRange, TriggerParams)
    local Object = Hit and Hit.Instance
    local Target = nil
    while Object and Object ~= workspace do
        if Object:IsA("Model") then
            Target = Players:GetPlayerFromCharacter(Object)
            if Target then break end
        end
        Object = Object.Parent
    end
    local TargetCharacter = Target and Target.Character
    local TargetHumanoid = TargetCharacter and TargetCharacter:FindFirstChildOfClass("Humanoid")
    if not Target or not IsEnemy(Target) or not TargetHumanoid or TargetHumanoid.Health <= 0 then
        return nil
    end
    -- Additional wall check to the real part center: an enlarged part
    -- may protrude in front of an obstacle. Ignore the target itself here.
    local Part = Hit.Instance
    if Part:IsA("BasePart") then
        VisibilityParams.FilterDescendantsInstances = {Character, Camera, TargetCharacter}
        local Direction = Part.Position - Ray.Origin
        if Direction.Magnitude > 0.001 and workspace:Raycast(Ray.Origin, Direction, VisibilityParams) then
            return nil
        end
    end
    return Target
end

table.insert(Connections, UIS.WindowFocusReleased:Connect(function()
    WindowFocused = false
    ReleaseTrigger()
end))
table.insert(Connections, UIS.WindowFocused:Connect(function()
    WindowFocused = true
end))

RunService:BindToRenderStep(
    "WYX_Triggerbot",
    Enum.RenderPriority.Camera.Value + 2,
    function()
        if not Running or not Config.Triggerbot or not WindowFocused
            or UIS:GetFocusedTextBox() then
            SetTriggerStatus(not Config.Triggerbot and "Desativado" or "Pausado")
            if PendingRelease then ReleaseTrigger() end
            return
        end
        local Camera = workspace.CurrentCamera
        local Character = LP.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        if not Camera or not Humanoid or Humanoid.Health <= 0 then
            if PendingRelease then ReleaseTrigger() end
            return
        end
        if not TriggerTarget(Camera, Character) then
            SetTriggerStatus("Sem alvo valido na linha de visao")
            if PendingRelease then ReleaseTrigger() end
            return
        end
        if PendingRelease or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            or os.clock() - LastShot < Config.TriggerInterval then return end
        FireTrigger(Character)
    end
)

-- HITBOX | independent visual preview.
-- Physical changes are limited to Studio tests and never applied to live games.
local ExpandedHitboxes = {}

local function RestoreHitbox(Player)
    local Data = ExpandedHitboxes[Player]
    if not Data then return end
    ExpandedHitboxes[Player] = nil
    if Data.Preview then Data.Preview:Destroy() end
    local Part = Data.Part
    if Data.Modified and Part.Parent then
        pcall(function()
            Part.Size = Data.Size
            Part.CanCollide = false
            Part.CanQuery = Data.CanQuery
            Part.CanCollide = Data.CanCollide
        end)
    end
end

local function ClearHitboxes()
    for Player in pairs(ExpandedHitboxes) do RestoreHitbox(Player) end
end

local function UpdateHitboxes()
    if not Running or not Config.HitboxExpander then
        ClearHitboxes()
        return
    end

    local Physical = RunService:IsStudio() and Config.HitboxMode == "Physical (Studio)"
    for _, Player in ipairs(Players:GetPlayers()) do
        local Character = Player.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        local Part = Character and Character:FindFirstChild(Config.HitboxPart)
        if IsEnemy(Player) and Humanoid and Humanoid.Health > 0
            and Part and Part:IsA("BasePart") then
            local Data = ExpandedHitboxes[Player]
            if Data and (Data.Part ~= Part or Data.Modified ~= Physical) then
                RestoreHitbox(Player)
                Data = nil
            end
            if not Data then
                Data = {
                    Part = Part, Size = Part.Size,
                    CanCollide = Part.CanCollide, CanQuery = Part.CanQuery,
                    Modified = Physical
                }
                ExpandedHitboxes[Player] = Data
            end

            -- Never resize a live opponent. The adornment has no physical collision.
            if Physical then
                Part.CanCollide = false
                Part.CanQuery = true
                Part.Size = Data.Size * math.clamp(Config.HitboxScale, 1, 5)
            else
                Data.Size = Part.Size
            end

            if Config.HitboxPreview then
                if not Data.Preview then
                    local Preview = Instance.new("BoxHandleAdornment")
                    Preview.Name = "WYX_HitboxPreview"
                    Preview.Adornee = Part
                    Preview.AlwaysOnTop = false
                    Preview.Parent = Gui
                    Data.Preview = Preview
                end
                Data.Preview.Color3 = Config.HitboxColor
                Data.Preview.Transparency = Config.HitboxTransparency
                Data.Preview.Size = Data.Size * Config.HitboxScale
            elseif Data.Preview then
                Data.Preview:Destroy()
                Data.Preview = nil
            end
        else
            RestoreHitbox(Player)
        end
    end
end

table.insert(Connections, Players.PlayerRemoving:Connect(RestoreHitbox))
task.spawn(function()
    while Running do
        UpdateHitboxes()
        task.wait(0.15)
    end
end)

-- MOVEMENT | client-side local character controller. Server-authoritative games may override it.
local MoveBaseline = nil
local function RestoreMovement()
    local Data = MoveBaseline
    MoveBaseline = nil
    if Data and Data.Humanoid.Parent then
        pcall(function() Data.Humanoid.WalkSpeed = Data.WalkSpeed end)
    end
end

local MoveRay = RaycastParams.new()
MoveRay.FilterType = Enum.RaycastFilterType.Exclude

table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
    if not Running or not Config.MoveEnabled then
        if MoveBaseline then RestoreMovement() end
        return
    end
    local Character = LP.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    if not Humanoid or not Root or Humanoid.Health <= 0 then
        RestoreMovement()
        return
    end
    if not MoveBaseline or MoveBaseline.Humanoid ~= Humanoid then
        RestoreMovement()
        MoveBaseline = {Humanoid = Humanoid, WalkSpeed = Humanoid.WalkSpeed}
    end
    local Direction = Humanoid.MoveDirection
    if Config.MoveMode == "WalkSpeed" then
        Humanoid.WalkSpeed = Config.MoveSpeed
    elseif Direction.Magnitude > 0.001 then
        local Delta = Direction * Config.MoveSpeed * math.min(dt, 0.05)
        MoveRay.FilterDescendantsInstances = {Character}
        if Config.MoveMode == "CFrame" then
            Humanoid.WalkSpeed = 0
            if not workspace:Raycast(Root.Position, Delta, MoveRay) then
                Character:PivotTo(Character:GetPivot() + Delta)
            end
        elseif Config.MoveMode == "Velocity" then
            Humanoid.WalkSpeed = MoveBaseline.WalkSpeed
            local V = Root.AssemblyLinearVelocity
            Root.AssemblyLinearVelocity = Vector3.new(
                Direction.X * Config.MoveSpeed, V.Y, Direction.Z * Config.MoveSpeed)
        end
    elseif Config.MoveMode == "CFrame" then
        Humanoid.WalkSpeed = 0
    end
end))

-- Local camera preferences. Restore the previous camera FOV on disable/unload.
local CameraBaseline = nil
local function RestoreCameraFOV()
    local Data = CameraBaseline
    CameraBaseline = nil
    if Data then pcall(function() Data.Camera.FieldOfView = Data.FOV end) end
end
local function ApplyCameraFOV()
    local Camera = workspace.CurrentCamera
    if not Config.CustomCameraFOV or not Camera then
        RestoreCameraFOV()
        return
    end
    if not CameraBaseline or CameraBaseline.Camera ~= Camera then
        RestoreCameraFOV()
        CameraBaseline = {Camera = Camera, FOV = Camera.FieldOfView}
    end
    Camera.FieldOfView = Config.CameraFOV
end
table.insert(Connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(ApplyCameraFOV))

-- ESP SYSTEM

local function RemoveESP(player)
    local Data = ESPObjects[player]

    if Data then
        Data.Highlight:Destroy()
        Data.Billboard:Destroy()
        ESPObjects[player] = nil
    end
end

local function ClearESP()
    for player in pairs(ESPObjects) do
        RemoveESP(player)
    end
end

local function CreateESP(player)
    RemoveESP(player)

    local Character = player.Character
    if not Character then return end

    local Head = Character:FindFirstChild("Head")
    if not Head then return end

    local Highlight = Instance.new("Highlight")
    Highlight.Name = "WYX_Highlight"
    Highlight.Adornee = Character
    Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    Highlight.FillTransparency = 0.85
    Highlight.OutlineTransparency = 0
    Highlight.Parent = Character

    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "WYX_ESP"
    Billboard.Adornee = Head
    Billboard.AlwaysOnTop = true
    Billboard.Size = UDim2.fromOffset(220, 65)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.Parent = Head

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.fromScale(1, 1)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.TextStrokeTransparency = 0
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.Parent = Billboard

    ESPObjects[player] = {
        Character = Character,
        Highlight = Highlight,
        Billboard = Billboard,
        Label = Label
    }
end

table.insert(Connections,
    Players.PlayerRemoving:Connect(RemoveESP)
)

task.spawn(function()
    while Running do
        if Config.ESP then
            for _, player in ipairs(Players:GetPlayers()) do

                local Character = player.Character

                local Humanoid = Character
                    and Character:FindFirstChildOfClass("Humanoid")

                local Root = Character
                    and Character:FindFirstChild("HumanoidRootPart")

                if IsEnemy(player)
                    and Humanoid
                    and Humanoid.Health > 0
                    and Root then

                    local Data = ESPObjects[player]

                    if not Data or Data.Character ~= Character then
                        CreateESP(player)
                        Data = ESPObjects[player]
                    end

                    if Data then
                        Data.Highlight.FillColor = Config.ESPColor
                        Data.Highlight.OutlineColor = Config.ESPColor

                        local Text = {}
                        local Camera = workspace.CurrentCamera

                        if Config.Names then
                            table.insert(Text, player.DisplayName)
                        end

                        if Config.Health then
                            table.insert(Text, string.format(
                                "HP: %d/%d",
                                math.floor(Humanoid.Health),
                                math.floor(Humanoid.MaxHealth)
                            ))
                        end

                        if Config.Distance and Camera then
                            local Distance = (
                                Camera.CFrame.Position - Root.Position
                            ).Magnitude

                            table.insert(Text,
                                math.floor(Distance) .. " studs"
                            )
                        end

                        Data.Label.Text = table.concat(Text, "\n")
                    end
                else
                    RemoveESP(player)
                end
            end
        else
            ClearESP()
        end

        task.wait(0.15)
    end
end)

-- AIMBOT TAB

AimTab:CreateSection("Combat")

AimTab:CreateToggle({
    Name = "Enable Aimbot",
    CurrentValue = false,
    Flag = "Aimbot",
    Callback = function(Value)
        Config.Aimbot = Value
    end
})

AimTab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {20, 800},
    Increment = 5,
    Suffix = "px",
    CurrentValue = 150,
    Flag = "AimFOV",
    Callback = function(Value)
        Config.FOV = Value
    end
})

AimTab:CreateSlider({
    Name = "Smoothness",
    Range = {1, 100},
    Increment = 1,
    Suffix = "%",
    CurrentValue = 50,
    Flag = "Smoothness",
    Callback = function(Value)
        Config.Smoothness = Value
    end
})

AimTab:CreateDropdown({
    Name = "Target Part",
    Options = {"Head", "HumanoidRootPart"},
    CurrentOption = {"Head"},
    MultipleOptions = false,
    Flag = "AimPart",
    Callback = function(Value)
        Config.AimPart = type(Value) == "table"
            and Value[1] or Value
    end
})

AimTab:CreateToggle({
    Name = "Team Check",
    CurrentValue = true,
    Flag = "TeamCheck",
    Callback = function(Value)
        Config.TeamCheck = Value
    end
})

AimTab:CreateToggle({
    Name = "Wall Check",
    CurrentValue = true,
    Flag = "WallCheck",
    Callback = function(Value)
        Config.WallCheck = Value
    end
})

TriggerTab:CreateSection("Triggerbot")

TriggerTab:CreateToggle({
    Name = "Enable Triggerbot",
    CurrentValue = Config.Triggerbot,
    Flag = "Triggerbot",
    Callback = function(Value)
        Config.Triggerbot = Value
        LastShot = -math.huge
        if not Value then ReleaseTrigger() end
    end
})

TriggerTab:CreateDropdown({
    Name = "Trigger Aim Position",
    Options = {"Auto", "Center", "Mouse"},
    CurrentOption = {Config.TriggerAimMode},
    MultipleOptions = false,
    Flag = "TriggerAimMode",
    Callback = function(Value)
        Config.TriggerAimMode = type(Value) == "table" and Value[1] or Value
    end
})

TriggerTab:CreateDropdown({
    Name = "Trigger Fire Method",
    Options = {"Auto", "Mouse", "Tool"},
    CurrentOption = {Config.TriggerFireMode},
    MultipleOptions = false,
    Flag = "TriggerFireMode",
    Callback = function(Value)
        ReleaseTrigger()
        Config.TriggerFireMode = type(Value) == "table" and Value[1] or Value
        LastShot = -math.huge
    end
})

TriggerTab:CreateSection("Timing and diagnostics")
TriggerTab:CreateSlider({
    Name = "Fire Interval",
    Range = {0.05, 1},
    Increment = 0.01,
    Suffix = "s",
    CurrentValue = Config.TriggerInterval,
    Flag = "TriggerInterval",
    Callback = function(Value) Config.TriggerInterval = Value end
})
TriggerTab:CreateSlider({
    Name = "Input Pulse",
    Range = {0.02, 0.15},
    Increment = 0.005,
    Suffix = "s",
    CurrentValue = Config.TriggerPulse,
    Flag = "TriggerPulse",
    Callback = function(Value) Config.TriggerPulse = Value end
})
TriggerTab:CreateSlider({
    Name = "Raycast Distance",
    Range = {50, 1000},
    Increment = 25,
    Suffix = "studs",
    CurrentValue = Config.TriggerRange,
    Flag = "TriggerRange",
    Callback = function(Value) Config.TriggerRange = Value end
})
TriggerTab:CreateToggle({
    Name = "Debug Output",
    CurrentValue = Config.TriggerDebug,
    Flag = "TriggerDebug",
    Callback = function(Value) Config.TriggerDebug = Value end
})
TriggerTab:CreateButton({
    Name = "Check Trigger Status",
    Callback = function()
        local Character = LP.Character
        local Tool = Character and Character:FindFirstChildOfClass("Tool")
        Rayfield:Notify({
            Title = "Trigger diagnostic",
            Content = TriggerStatus .. " | Tool: " .. (Tool and Tool.Name or "none"),
            Duration = 5
        })
    end
})

HitboxTab:CreateSection("Visualizacao e testes")
HitboxTab:CreateParagraph({
    Title = "Modo seguro",
    Content = "Preview: amplia apenas o desenho, sem alterar a fisica. Physical: somente Studio e limitado a 5x."
})
HitboxTab:CreateDropdown({
    Name = "Hitbox Mode",
    Options = {"Preview", "Physical (Studio)"},
    CurrentOption = {Config.HitboxMode},
    MultipleOptions = false,
    Flag = "HitboxMode",
    Callback = function(Value)
        Config.HitboxMode = type(Value) == "table" and Value[1] or Value
        ClearHitboxes()
        UpdateHitboxes()
    end
})

HitboxTab:CreateToggle({
    Name = "Enable Hitbox Preview / Test",
    CurrentValue = Config.HitboxExpander,
    Flag = "HitboxExpander",
    Callback = function(Value)
        Config.HitboxExpander = Value
        UpdateHitboxes()
    end
})

HitboxTab:CreateSlider({
    Name = "Preview Size (physical max 5x)",
    Range = {1, 20},
    Increment = 0.5,
    Suffix = "x",
    CurrentValue = Config.HitboxScale,
    Flag = "HitboxScale",
    Callback = function(Value)
        Config.HitboxScale = math.clamp(Value, 1, 20)
        if Config.HitboxExpander then
            UpdateHitboxes()
        end
    end
})

HitboxTab:CreateDropdown({
    Name = "Hitbox Part",
    Options = {"HumanoidRootPart", "Head"},
    CurrentOption = {Config.HitboxPart},
    MultipleOptions = false,
    Flag = "HitboxPart",
    Callback = function(Value)
        Config.HitboxPart = type(Value) == "table" and Value[1] or Value
        ClearHitboxes()
        UpdateHitboxes()
    end
})

HitboxTab:CreateToggle({
    Name = "Show Hitbox Preview",
    CurrentValue = Config.HitboxPreview,
    Flag = "HitboxPreview",
    Callback = function(Value)
        Config.HitboxPreview = Value
        UpdateHitboxes()
    end
})

HitboxTab:CreateColorPicker({
    Name = "Preview Color",
    Color = Config.HitboxColor,
    Flag = "HitboxColor",
    Callback = function(Value) Config.HitboxColor = Value; UpdateHitboxes() end
})
HitboxTab:CreateSlider({
    Name = "Preview Transparency",
    Range = {0.1, 0.95},
    Increment = 0.05,
    CurrentValue = Config.HitboxTransparency,
    Flag = "HitboxTransparency",
    Callback = function(Value) Config.HitboxTransparency = Value; UpdateHitboxes() end
})

MoveTab:CreateSection("Movement")
MoveTab:CreateParagraph({
    Title = "Controle local",
    Content = "WalkSpeed, CFrame e Velocity atuam no personagem local. A autoridade do servidor pode limitar ou reverter alteracoes."
})
MoveTab:CreateToggle({
    Name = "Enable Movement",
    CurrentValue = Config.MoveEnabled,
    Flag = "MoveEnabled",
    Callback = function(Value)
        Config.MoveEnabled = Value
        if not Value then RestoreMovement() end
    end
})
MoveTab:CreateDropdown({
    Name = "Movement Method",
    Options = {"WalkSpeed", "CFrame", "Velocity"},
    CurrentOption = {Config.MoveMode},
    MultipleOptions = false,
    Flag = "MoveMode",
    Callback = function(Value)
        RestoreMovement()
        Config.MoveMode = type(Value) == "table" and Value[1] or Value
    end
})
MoveTab:CreateSlider({
    Name = "Movement Speed",
    Range = {8, 80},
    Increment = 1,
    Suffix = "stud/s",
    CurrentValue = Config.MoveSpeed,
    Flag = "MoveSpeed",
    Callback = function(Value) Config.MoveSpeed = Value end
})

AimTab:CreateSection("FOV Visuals")

AimTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = true,
    Flag = "ShowFOV",
    Callback = function(Value)
        Config.ShowFOV = Value
    end
})

AimTab:CreateColorPicker({
    Name = "FOV Color",
    Color = Config.FOVColor,
    Flag = "FOVColor",
    Callback = function(Value)
        Config.FOVColor = Value
    end
})

-- ESP TAB

ESPTab:CreateSection("Camera")
ESPTab:CreateToggle({
    Name = "Custom Camera FOV",
    CurrentValue = Config.CustomCameraFOV,
    Flag = "CustomCameraFOV",
    Callback = function(Value) Config.CustomCameraFOV = Value; ApplyCameraFOV() end
})
ESPTab:CreateSlider({
    Name = "Camera FOV",
    Range = {40, 100},
    Increment = 1,
    Suffix = "deg",
    CurrentValue = Config.CameraFOV,
    Flag = "CameraFOV",
    Callback = function(Value) Config.CameraFOV = Value; ApplyCameraFOV() end
})
ESPTab:CreateSection("Player ESP")

ESPTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(Value)
        Config.ESP = Value

        if not Value then
            ClearESP()
        end
    end
})

ESPTab:CreateToggle({
    Name = "Name ESP",
    CurrentValue = true,
    Flag = "Names",
    Callback = function(Value)
        Config.Names = Value
    end
})

ESPTab:CreateToggle({
    Name = "Health ESP",
    CurrentValue = true,
    Flag = "Health",
    Callback = function(Value)
        Config.Health = Value
    end
})

ESPTab:CreateToggle({
    Name = "Distance ESP",
    CurrentValue = true,
    Flag = "Distance",
    Callback = function(Value)
        Config.Distance = Value
    end
})

ESPTab:CreateColorPicker({
    Name = "ESP Color",
    Color = Config.ESPColor,
    Flag = "ESPColor",
    Callback = function(Value)
        Config.ESPColor = Value
    end
})

-- SETTINGS

SettingsTab:CreateSection("WYX HUB")

SettingsTab:CreateParagraph({
    Title = "WYX Universal",
    Content = "Aimbot & Visuals | RMB to aim | K to toggle UI"
})

SettingsTab:CreateButton({
    Name = "Session Preferences",
    Callback = function()
        local OK, Error = pcall(function() Rayfield:SaveConfiguration() end)
        if not OK then warn("[WYX Save] " .. tostring(Error)) end
    end
})
SettingsTab:CreateButton({
    Name = "Unload Script",
    Callback = function()
        Running = false
        Holding = false

        RunService:UnbindFromRenderStep("WYX_Aimbot")
        RunService:UnbindFromRenderStep("WYX_Triggerbot")
        ReleaseTrigger()

        for _, Connection in ipairs(Connections) do
            Connection:Disconnect()
        end

        ClearESP()
        ClearHitboxes()
        RestoreMovement()
        RestoreCameraFOV()
        Gui:Destroy()
        Rayfield:Destroy()
    end
})

-- CONFIGURATION: restore all registered flags after creating the UI.
local Loaded, LoadError = pcall(function() Rayfield:LoadConfiguration() end)
if not Loaded then warn("[WYX Load] " .. tostring(LoadError)) end

Rayfield:Notify({
    Title = "WYX HUB",
    Content = "Script carregado com sucesso!",
    Duration = 5
})