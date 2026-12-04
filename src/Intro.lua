-- WYX HUB / Transparent vector intro
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local Intro={}
local W,H=72,96
local White=Color3.fromRGB(248,249,255)
local Blue=Color3.fromRGB(89,125,255)
local curves={
{{43,0},{61,12},{72,39},{72,61},{72,81},{56,96},{36,96},{16,96},{0,81},{0,61},{0,45},{5,30},{14,20},{13,33},{25,43},{37,36},{51,29},{46,10},{43,0}},
{{53,42},{48,48},{40,52},{32,54},{23,56},{19,61},{20,70},{20,79},{29,83},{38,82},{50,81},{57,73},{56,61},{56,54},{55,48},{53,42}}
}
local function make(class,parent,props)
 local obj=Instance.new(class)
 for k,v in pairs(props or {}) do obj[k]=v end
 obj.Parent=parent
 return obj
end
local function tween(obj,t,props)
 local a=TweenService:Create(obj,TweenInfo.new(t,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props)
 a:Play()
 return a
end
local function sample(path)
 local pts={}
 for i=1,#path-1,3 do
  if not path[i+3] then break end
  local a,b,c,d=path[i],path[i+1],path[i+2],path[i+3]
  for n=0,11 do
   local t=n/12
   local u=1-t
   table.insert(pts,Vector2.new(u^3*a[1]+3*u*u*t*b[1]+3*u*t*t*c[1]+t^3*d[1],u^3*a[2]+3*u*u*t*b[2]+3*u*t*t*c[2]+t^3*d[2]))
  end
 end
 if #pts>0 then table.insert(pts,pts[1]) end
 return pts
end
local paths={sample(curves[1]),sample(curves[2])}
function Intro.logo(parent,size,position)
 local root=make("Frame",parent,{Name="WYXFlame",AnchorPoint=Vector2.new(.5,.5),Position=position,Size=UDim2.fromOffset(W,H),BackgroundTransparency=1,ZIndex=12})
 local scale=make("UIScale",root,{Scale=size/H})
 local fill=make("CanvasGroup",root,{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),GroupTransparency=1,ZIndex=12})
 -- Even-odd scanline rasterization preserves the inner cutout.
 for y=0,H-1 do
  local xs={}
  for _,path in ipairs(paths) do
   for i=1,#path-1 do
    local a,b=path[i],path[i+1]
    local sy=y+.5
    if (a.Y<=sy and b.Y>sy) or (b.Y<=sy and a.Y>sy) then
     table.insert(xs,a.X+(sy-a.Y)*(b.X-a.X)/(b.Y-a.Y))
    end
   end
  end
  table.sort(xs)
  for i=1,#xs-1,2 do
   make("Frame",fill,{BackgroundColor3=White,BorderSizePixel=0,Position=UDim2.fromOffset(xs[i],y),Size=UDim2.fromOffset(xs[i+1]-xs[i],1.05),ZIndex=12})
  end
 end
 local segments={}
 local total=0
 for _,path in ipairs(paths) do
  for i=1,#path-1 do
   local a,b=path[i],path[i+1]
   local delta=b-a
   local length=delta.Magnitude
   if length>.001 then
    local line=make("Frame",root,{AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromOffset(a.X,a.Y),Size=UDim2.fromOffset(0,1.2),Rotation=math.deg(math.atan2(delta.Y,delta.X)),BackgroundColor3=Blue,BorderSizePixel=0,ZIndex=13})
    table.insert(segments,{line=line,start=total,length=length})
    total+=length
   end
  end
 end
 return {root=root,scale=scale,fill=fill,segments=segments,total=total}
end
function Intro.play(gui,target,reducedMotion,onMove)
 local mark=Intro.logo(gui,136,UDim2.fromScale(.5,.43))
 local spinner=make("Frame",gui,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.43,108),Size=UDim2.fromOffset(32,32),BackgroundTransparency=1,ZIndex=15})
 for i=0,11 do
  local a=i*math.pi/6
  local dot=make("Frame",spinner,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(16+12*math.cos(a),16+12*math.sin(a)),Size=UDim2.fromOffset(3.5,3.5),BackgroundColor3=White,BackgroundTransparency=.12+.75*i/11,BorderSizePixel=0,ZIndex=15})
  make("UICorner",dot,{CornerRadius=UDim.new(1,0)})
 end
 local t0=os.clock()
 local duration=reducedMotion and .15 or 1.7
 repeat
  local dt=os.clock()-t0
  local p=math.clamp(dt/duration,0,1)
  local drawn=mark.total*(p*p*(3-2*p))
  for _,s in ipairs(mark.segments) do
   s.line.Size=UDim2.fromOffset(math.clamp(drawn-s.start,0,s.length),1.2)
  end
  spinner.Rotation=dt*300
  RunService.RenderStepped:Wait()
 until os.clock()-t0>=duration or not gui.Parent
 if not gui.Parent then return end
 tween(mark.fill,reducedMotion and .08 or .48,{GroupTransparency=0})
 for _,s in ipairs(mark.segments) do tween(s.line,.42,{BackgroundTransparency=1}) end
 local hold=os.clock()
 while os.clock()-hold<(reducedMotion and .1 or .55) and gui.Parent do
  spinner.Rotation=(os.clock()-t0)*300
  RunService.RenderStepped:Wait()
 end
 spinner:Destroy()
 if not gui.Parent then return end
 if onMove then onMove() end
 local motion=tween(mark.root,reducedMotion and .1 or .75,{Position=target()})
 tween(mark.scale,reducedMotion and .1 or .75,{Scale=24/H})
 motion.Completed:Wait()
 return mark.root
end
return Intro
