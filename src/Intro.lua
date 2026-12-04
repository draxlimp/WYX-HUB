-- WYX HUB / Sapphire intro v2
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local AssetService=game:GetService("AssetService")
local Intro={}
local W,H=384,512
local top=Color3.fromRGB(245,245,249)
local bottom=Color3.fromRGB(245,245,249)
local neon=Color3.fromRGB(226,232,255)
-- Reconstructed from the supplied original flame silhouette; cubic Bézier paths.
local curves={
{{.60,0},{.84,.15},{1,.39},{1,.61},{1,.84},{.79,1},{.50,1},{.22,1},{0,.84},{0,.64},{0,.47},{.075,.32},{.20,.21},{.196,.32},{.30,.40},{.43,.40},{.60,.40},{.66,.24},{.60,0}},
{{.75,.45},{.67,.52},{.55,.55},{.43,.57},{.32,.59},{.28,.64},{.28,.72},{.28,.81},{.36,.86},{.45,.86},{.60,.86},{.77,.76},{.79,.65},{.80,.59},{.77,.50},{.75,.45}}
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
 local rw,rh=768,1024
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
  local label=make("ImageLabel",parent,{Name="FlameHD",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ImageContent=Content.fromObject(image),ImageTransparency=1,ResampleMode=Enum.ResamplerMode.Default,ZIndex=12})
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
   make("Frame",parent,{BackgroundColor3=c,BorderSizePixel=0,Position=UDim2.fromOffset(xs[i],y),Size=UDim2.fromOffset(xs[i+1]-xs[i],1.05),BackgroundTransparency=1,ZIndex=12})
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
 local fill=make("Frame",root,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=12})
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
    local core=line(root,a,d,4.8,neon,0,15)
    local mid=line(root,a,d,12,Color3.fromRGB(120,145,245),.68,14)
    local halo=line(root,a,d,23,Color3.fromRGB(90,115,230),.93,13)
    table.insert(segments,{a=a,dir=d.Unit,start=total,length=length,layers={{core,4.8},{mid,12},{halo,23}}})
    total+=length
   end
  end
 end
 return {root=root,scale=scale,fill=fill,segments=segments,total=total,ready=function() return ready end}
end
function Intro.play(gui,target,reducedMotion,onMove)
 local mark=Intro.logo(gui,150,UDim2.fromScale(.5,.43))
 local label=make("TextLabel",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.43,88),Size=UDim2.fromOffset(250,22),BackgroundTransparency=1,Text="WYX HUB",TextColor3=Color3.fromRGB(237,239,247),TextSize=15,Font=Enum.Font.GothamMedium,TextTransparency=1,ZIndex=16})
 local spinner=make("Frame",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.43,118),Size=UDim2.fromOffset(28,28),BackgroundTransparency=1,ZIndex=16})
 for i=0,23 do
  local a=i*math.pi/12
  local d=make("Frame",spinner,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(14+10*math.cos(a),14+10*math.sin(a)),Size=UDim2.fromOffset(3.1,1.8),Rotation=math.deg(a)+90,BackgroundColor3=neon,BackgroundTransparency=.08+.90*i/23,BorderSizePixel=0,ZIndex=16})
  make("UICorner",d,{CornerRadius=UDim.new(1,0)})
 end
 local duration=reducedMotion and .18 or 2.1
 local t0=os.clock()
 local previous=0
 local index=1
 local function reveal(s,amount)
  local pos=s.a+s.dir*amount*.5
  for _,layer in ipairs(s.layers) do
   local f=layer[1]
   f.Visible=amount>0
   f.Position=UDim2.fromOffset(pos.X,pos.Y)
   f.Size=UDim2.fromOffset(amount+1.1,layer[2])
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
 local deadline=os.clock()+8
 while not mark.ready() and os.clock()<deadline and gui.Parent do
  spinner.Rotation=(os.clock()-t0)*240
  RunService.RenderStepped:Wait()
 end
 if not gui.Parent then return end
 for _,child in ipairs(mark.fill:GetChildren()) do
  if child:IsA("ImageLabel") then tween(child,.55,{ImageTransparency=0}) elseif child:IsA("Frame") then tween(child,.55,{BackgroundTransparency=0}) end
 end
 tween(label,.4,{TextTransparency=0})
 for _,s in ipairs(mark.segments) do
  for _,layer in ipairs(s.layers) do tween(layer[1],.6,{BackgroundTransparency=1}) end
 end
 local hold=os.clock()
 while os.clock()-hold<.68 and gui.Parent do
  spinner.Rotation=(os.clock()-t0)*240
  RunService.RenderStepped:Wait()
 end
 spinner:Destroy();label:Destroy()
 if not gui.Parent then return end
 for _,s in ipairs(mark.segments) do for _,layer in ipairs(s.layers) do layer[1]:Destroy() end end
 if onMove then onMove() end
 local motion=tween(mark.root,.82,{Position=target()})
 tween(mark.scale,.82,{Scale=26/H})
 motion.Completed:Wait()
 return mark.root
end
return Intro
