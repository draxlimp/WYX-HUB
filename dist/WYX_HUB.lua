-- WYX HUB Horizon / authorized movement update. LocalScript in StarterPlayerScripts.
local Intro=(function()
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
local WYX={Flags={},Friends={},_connections={},_controls={},_ready=false,Language="pt",AutoSave=false,_revision=0,_labels={}}
local C={bg=Color3.fromRGB(11,11,13),panel=Color3.fromRGB(23,23,27),hover=Color3.fromRGB(36,36,43),line=Color3.fromRGB(55,55,63),blue=Color3.fromRGB(65,105,225),text=Color3.fromRGB(243,243,247),muted=Color3.fromRGB(154,157,170),green=Color3.fromRGB(57,211,145)}
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local AssetService=game:GetService("AssetService")
local translations={
 Home={"Início","Home","Inicio","主页"}, Aim={"Mira","Aim","Puntería","瞄准"}, Visuals={"Visuais","Visuals","Visuales","视觉"}, Misc={"Misc","Misc","Varios","杂项"}, Server={"Servidor","Server","Servidor","服务器"}, Settings={"Configurações","Settings","Ajustes","设置"},
 ["Combat"]={"Mira assistida","Aim","Puntería","瞄准"},["Triggerbot"]={"Disparo automático","Trigger","Disparo automático","自动触发"},["Timing and diagnostics"]={"Tempo e diagnóstico","Timing and diagnostics","Tiempo y diagnóstico","时间与诊断"},["Visualizacao e testes"]={"Hitbox","Hitbox","Hitbox","碰撞箱"},
 ["Enable Aimbot"]={"Ativar mira","Enable aim","Activar puntería","启用瞄准"},["Aimbot FOV"]={"Campo da mira","Aim FOV","Campo de mira","瞄准范围"},["Smoothness"]={"Suavidade","Smoothness","Suavidad","平滑度"},["Target Part"]={"Parte do alvo","Target part","Parte del objetivo","目标部位"},["Team Check"]={"Verificar equipe","Team check","Comprobar equipo","队伍检测"},["Wall Check"]={"Verificar paredes","Wall check","Comprobar paredes","墙体检测"},
 ["Enable Triggerbot"]={"Ativar disparo","Enable trigger","Activar disparo","启用触发"},["Trigger Aim Position"]={"Posição da mira","Aim position","Posición de mira","瞄准位置"},["Trigger Fire Method"]={"Método de disparo","Fire method","Método de disparo","触发方式"},["Fire Interval"]={"Intervalo de disparo","Fire interval","Intervalo de disparo","触发间隔"},["Input Pulse"]={"Pulso de entrada","Input pulse","Pulso de entrada","输入脉冲"},["Raycast Distance"]={"Distância do raio","Raycast distance","Distancia del rayo","射线距离"},["Debug Output"]={"Diagnóstico","Debug output","Diagnóstico","调试输出"},["Check Trigger Status"]={"Ver status","Check status","Ver estado","检查状态"},
 ["Hitbox Mode"]={"Modo de hitbox","Hitbox mode","Modo hitbox","碰撞箱模式"},["Enable Hitbox Preview / Test"]={"Ativar prévia","Enable preview","Activar vista previa","启用预览"},["Preview Size (physical max 5x)"]={"Tamanho da prévia","Preview size","Tamaño de vista","预览尺寸"},["Hitbox Part"]={"Parte da hitbox","Hitbox part","Parte hitbox","碰撞部位"},["Show Hitbox Preview"]={"Exibir prévia","Show preview","Mostrar vista","显示预览"},["Preview Color"]={"Cor da prévia","Preview color","Color de vista","预览颜色"},["Preview Transparency"]={"Transparência","Transparency","Transparencia","透明度"},
 Movement={"Movimento","Movement","Movimiento","移动"},["Enable Movement"]={"Ativar movimento","Enable movement","Activar movimiento","启用移动"},["Movement Method"]={"Método de movimento","Movement method","Método de movimiento","移动方式"},["Movement Speed"]={"Velocidade","Movement speed","Velocidad","移动速度"},["Enable Fly"]={"Ativar voo","Enable fly","Activar vuelo","启用飞行"},["Fly Speed"]={"Velocidade de voo","Fly speed","Velocidad de vuelo","飞行速度"},["NoClip"]={"NoClip","NoClip","NoClip","无碰撞"},["FOV Visuals"]={"Visual da mira","Aim visuals","Visual de mira","瞄准显示"},["Show FOV Circle"]={"Mostrar círculo FOV","Show FOV circle","Mostrar círculo FOV","显示范围圈"},["FOV Color"]={"Cor do FOV","FOV color","Color FOV","范围颜色"},
 Camera={"Câmera","Camera","Cámara","相机"},["Custom Camera FOV"]={"FOV personalizado","Custom camera FOV","FOV personalizado","自定义视野"},["Camera FOV"]={"FOV da câmera","Camera FOV","FOV de cámara","相机视野"},["Player ESP"]={"Visualização de jogadores","Player ESP","Visualización de jugadores","玩家显示"},["Enable ESP"]={"Ativar ESP","Enable ESP","Activar ESP","启用显示"},["Name ESP"]={"Nomes","Names","Nombres","名称"},["Health ESP"]={"Vida","Health","Salud","生命值"},["Distance ESP"]={"Distância","Distance","Distancia","距离"},["ESP Color"]={"Cor ESP","ESP color","Color ESP","显示颜色"},["ESP Outline"]={"Contorno","Outline","Contorno","轮廓"},["ESP Health Bar"]={"Barra de vida","Health bar","Barra de salud","生命条"},["ESP Max Distance"]={"Distância máxima","Max distance","Distancia máxima","最大距离"},["ESP Text Size"]={"Tamanho do texto","Text size","Tamaño de texto","文字大小"},["ESP Visible Only"]={"Somente visíveis","Visible only","Solo visibles","仅可见"},
 ["Auto Save"]={"Salvamento automático","Automatic save","Guardado automático","自动保存"},["Save Now"]={"Salvar agora","Save now","Guardar ahora","立即保存"},["Language"]={"Idioma","Language","Idioma","语言"},["Background Motion"]={"Animar fundo","Background motion","Animar fondo","背景动画"},["Rejoin"]={"Reconectar","Rejoin","Reconectar","重新加入"},["New Server"]={"Novo servidor","New server","Nuevo servidor","新服务器"},["Leave Game"]={"Sair do jogo","Leave game","Salir del juego","退出游戏"},["Unload Script"]={"Fechar interface","Close interface","Cerrar interfaz","关闭界面"},["Tutorial"]={"Tutorial","Tutorial","Tutorial","教程"}, ["Fly"]={"Voo","Fly","Vuelo","飞行"},["K: abrir/fechar • Mira: RMB • Fly: WASD, Espaço e Ctrl • Servidor: selecione um jogador • Clique na cor para abrir a roda HSV."]={"K: abrir/fechar • Mira: RMB • Fly: WASD, Espaço e Ctrl • Servidor: selecione um jogador • Clique na cor para abrir a roda HSV.","K: toggle menu • Aim: RMB • Fly: WASD, Space and Ctrl • Server: select a player • Click a color for HSV wheel.","K: abrir/cerrar • Mira: RMB • Vuelo: WASD, Espacio y Ctrl • Servidor: selecciona un jugador • Pulsa un color para la rueda HSV.","K：打开/关闭 • 瞄准：右键 • 飞行：WASD、空格和Ctrl • 服务器：选择玩家 • 点击颜色打开HSV色轮。"},["Execute"]={"Executar","Run","Ejecutar","执行"},["Search players"]={"Buscar jogadores","Search players","Buscar jugadores","搜索玩家"},["Select player"]={"Selecione um jogador","Select a player","Selecciona un jugador","选择玩家"},["Add friend"]={"Marcar como amigo","Mark as friend","Marcar como amigo","标记好友"},["Remove friend"]={"Remover amigo","Remove friend","Eliminar amigo","移除好友"},["Teleport"]={"Teleportar","Teleport","Teletransportar","传送"},["Connected"]={"Roblox conectado","Roblox connected","Roblox conectado","Roblox 已连接"},["Current game"]={"Experiência atual","Current experience","Experiencia actual","当前体验"},["Discord optional"]={"Integração externa opcional","Optional desktop integration","Integración externa opcional","可选桌面集成"}
}
local langIndex={pt=1,en=2,es=3,zh=4}
local function tr(s)
 local t=translations[s]
 return t and t[langIndex[WYX.Language] or 1] or s
end
function WYX:SetLanguage(lang)
 local names={["Português"]="pt",English="en",["Español"]="es",["简体中文"]="zh"}
 lang=names[lang] or lang
 self.Language=langIndex[lang] and lang or "pt"
 for label,key in pairs(self._labels) do
  if label.Parent then label.Text=tr(key) else self._labels[label]=nil end
 end
end
local function bindLabel(label,key)
 WYX._labels[label]=key
 label.Text=tr(key)
 return label
end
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
 local label=new("TextLabel",p,{BackgroundTransparency=1,Text=tostring(s),TextSize=size,TextColor3=color or C.text,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,Position=pos,Size=dim,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
 if translations[s] then bindLabel(label,s) end
 return label
end
local function btn(p,s,pos,dim)
 local b=new("TextButton",p,{AutoButtonColor=false,Text=s,TextSize=13,Font=Enum.Font.GothamMedium,TextColor3=C.text,BackgroundColor3=C.panel,Position=pos,Size=dim})
 round(b,9)
 if translations[s] then bindLabel(b,s) end
 b.MouseEnter:Connect(function() if b.Parent then anim(b,{TextColor3=Color3.new(1,1,1)},.15) end end)
 b.MouseLeave:Connect(function() if b.Parent then anim(b,{TextColor3=C.text},.18) end end)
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
-- Rounded geometric icons; rasterized with analytic antialiasing when supported.
local function curve(a,b,c,d)
 local points={}
 for i=0,12 do
  local t=i/12;local u=1-t
  table.insert(points,{u^3*a[1]+3*u*u*t*b[1]+3*u*t*t*c[1]+t^3*d[1],u^3*a[2]+3*u*u*t*b[2]+3*u*t*t*c[2]+t^3*d[2]})
 end
 return points
end
local function join(...)
 local result={}
 for _,segment in ipairs({...}) do
  for i,p in ipairs(segment) do if i>1 or #result==0 then table.insert(result,p) end end
 end
 return result
end
local icons={
 Home={lines={{{3,10.5},{12,3.5},{21,10.5}},join({{5.5,9},{5.5,19}},curve({5.5,19},{5.5,20.1},{6.4,20.5},{7,20.5}),{{7,20.5},{10,20.5},{10,14.5},{14,14.5},{14,20.5},{17,20.5}},curve({17,20.5},{18.1,20.5},{18.5,20},{18.5,19}),{{18.5,19},{18.5,9}})}},
 Aim={rings={{12,12,7}},lines={{{12,2.5},{12,7}},{{12,17},{12,21.5}},{{2.5,12},{7,12}},{{17,12},{21.5,12}}}},
 Visuals={rings={{12,12,2.6}},lines={join(curve({2,12},{4.5,8.4},{8,5.6},{12,5.6}),curve({12,5.6},{16,5.6},{19.5,8.4},{22,12}),curve({22,12},{19.5,15.6},{16,18.4},{12,18.4}),curve({12,18.4},{8,18.4},{4.5,15.6},{2,12}))}},
 Misc={lines={join({{4,19},{8.5,14.5}},curve({8.5,14.5},{5.5,13},{4.3,10.2},{5,7}),{{5,7},{8.7,10.7},{11.4,8},{7.7,4.3}},curve({7.7,4.3},{12.5,3},{16,6.5},{15,11.5}),{{15,11.5},{20,16.5},{16.5,20},{11.5,15},{7,19.5}},curve({7,19.5},{6,20.7},{4.8,20.4},{4,19}))}},
 Server={rings={{8.5,7.3,3},{17,8.7,2.3}},lines={join({{2.5,20},{2.5,17.4}},curve({2.5,17.4},{2.5,14.5},{5.3,13},{8.5,13}),curve({8.5,13},{11.8,13},{14.5,14.5},{14.5,17.4}),{{14.5,17.4},{14.5,20}}),join(curve({17,13.8},{20.2,13.8},{21.5,15.4},{21.5,17.5}),{{21.5,17.5},{21.5,20}})}},
 Settings={rings={{12,12,3.2}},lines={{{9.5,2.5},{14.5,2.5},{15.1,5},{17,6},{19.4,5.5},{21.5,9},{19.7,10.7},{19.7,13.3},{21.5,15},{19.4,18.5},{17,18},{15.1,19},{14.5,21.5},{9.5,21.5},{8.9,19},{7,18},{4.6,18.5},{2.5,15},{4.3,13.3},{4.3,10.7},{2.5,9},{4.6,5.5},{7,6},{8.9,5},{9.5,2.5}}}}
}
local function icon(parent,name)
 local data=icons[name] or icons.Home
 local f=new("Frame",parent,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(22,22)})
 local iconImage
 local ok=pcall(function()
  local n=128
  local image=AssetService:CreateEditableImage({Size=Vector2.new(n,n)})
  assert(image,"image unavailable")
  iconImage=image
  local pixels=buffer.create(n*n*4)
  for y=0,n-1 do for x=0,n-1 do
   local p=Vector2.new((x+.5)*24/n,(y+.5)*24/n)
   local distance=math.huge
   for _,path in ipairs(data.lines or {}) do
    for i=1,#path-1 do
     local a=Vector2.new(path[i][1],path[i][2]);local b=Vector2.new(path[i+1][1],path[i+1][2])
     local d=b-a
     local t=d:Dot(d)>0 and math.clamp((p-a):Dot(d)/d:Dot(d),0,1) or 0
     distance=math.min(distance,(p-a-d*t).Magnitude)
    end
   end
   for _,ring in ipairs(data.rings or {}) do distance=math.min(distance,math.abs((p-Vector2.new(ring[1],ring[2])).Magnitude-ring[3])) end
   local k=(y*n+x)*4
   buffer.writeu8(pixels,k,245);buffer.writeu8(pixels,k+1,245);buffer.writeu8(pixels,k+2,249)
   buffer.writeu8(pixels,k+3,math.floor(math.clamp((.78-distance)*(n/24)+.5,0,1)*255))
  end end
  image:WritePixelsBuffer(Vector2.zero,Vector2.new(n,n),pixels)
  new("ImageLabel",f,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ImageContent=Content.fromObject(image),ResampleMode=Enum.ResamplerMode.Default})
  f.Destroying:Once(function() image:Destroy() end)
 end)
 if not ok then
  if iconImage then iconImage:Destroy() end
  local function stroke(a,b)
   local dx,dy=b[1]-a[1],b[2]-a[2]
   local l=new("Frame",f,{BackgroundColor3=C.text,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset((a[1]+b[1])/2,(a[2]+b[2])/2),Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+.6,1.7),Rotation=math.deg(math.atan2(dy,dx))})
   round(l,2)
  end
  for _,path in ipairs(data.lines or {}) do for i=1,#path-1 do stroke(path[i],path[i+1]) end end
  for _,r in ipairs(data.rings or {}) do
   local q=new("Frame",f,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(r[1],r[2]),Size=UDim2.fromOffset(r[3]*2,r[3]*2),BackgroundTransparency=1})
   round(q,24);new("UIStroke",q,{Color=C.text,Thickness=1.6})
  end
 end
end
local function card(p,h)
 local f=new("Frame",p,{BackgroundColor3=C.panel,BackgroundTransparency=.20,Size=UDim2.new(1,-4,0,h),BorderSizePixel=0})
 round(f,12); edge(f)
 f.MouseEnter:Connect(function() anim(f,{BackgroundTransparency=.08},.18) end)
 f.MouseLeave:Connect(function() anim(f,{BackgroundTransparency=.20},.24) end)
 return f
end
local function row(p,name,h)
 local height=h or 38
 local f=new("Frame",p,{BackgroundColor3=C.panel,BackgroundTransparency=.48,Size=UDim2.new(1,-4,0,height),BorderSizePixel=0})
 round(f,7)
 f.MouseEnter:Connect(function() anim(f,{BackgroundTransparency=.18},.14) end)
 f.MouseLeave:Connect(function() anim(f,{BackgroundTransparency=.48},.20) end)
 text(f,name,12,UDim2.fromOffset(11,0),UDim2.new(.53,-11,0,height),C.text,false)
 return f
end
local function account(p)
 local f=card(p,91)
 local avatar=new("ImageLabel",f,{BackgroundColor3=C.hover,Position=UDim2.fromOffset(14,14),Size=UDim2.fromOffset(62,62),Image=""})
 round(avatar,31)
 text(f,LocalPlayer.DisplayName,17,UDim2.fromOffset(90,10),UDim2.new(1,-103,0,26),C.text,true)
 text(f,"@"..LocalPlayer.Name,12,UDim2.fromOffset(90,35),UDim2.new(1,-103,0,19),C.muted)
 text(f,"Connected",12,UDim2.fromOffset(90,56),UDim2.new(1,-103,0,18),C.green)
 task.spawn(function()
  local ok,image=pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
  if ok and avatar.Parent then avatar.Image=image end
 end)
 local g=card(p,72)
 text(g,"Current game",10,UDim2.fromOffset(15,10),UDim2.new(1,-30,0,15),C.muted,true)
 local title=text(g,"Place "..tostring(game.PlaceId),16,UDim2.fromOffset(15,28),UDim2.new(1,-30,0,23),C.text,true)
 task.spawn(function()
  local ok,info=pcall(function() return Marketplace:GetProductInfo(game.PlaceId,Enum.InfoType.Asset) end)
  if ok and info and info.Name and title.Parent then title.Text=info.Name; WYX.GameName=info.Name end
 end)
 local d=card(p,76)
 text(d,"DISCORD RICH PRESENCE",10,UDim2.fromOffset(15,10),UDim2.new(1,-30,0,16),C.muted,true)
 text(d,"WYX HUB  /  Desktop companion",14,UDim2.fromOffset(15,29),UDim2.new(1,-30,0,20),C.text,true)
 text(d,"Discord optional",11,UDim2.fromOffset(15,50),UDim2.new(1,-30,0,16),C.muted)
end
local function remoteCall(action,data)
 local remote=ReplicatedStorage:FindFirstChild("WYXHubService")
 if not remote and action=="load" then remote=ReplicatedStorage:WaitForChild("WYXHubService",4) end
 if not remote or not remote:IsA("RemoteFunction") then return false,"Recurso exige WYXService instalado no servidor da sua experiência." end
 local ok,a,b=pcall(function() return remote:InvokeServer(action,data) end)
 if not ok then return false,tostring(a) end
 return a,b
end
function WYX:ServerAction(action,data,silent)
 if (action=="rejoin" or action=="newServer") and self.AutoSave then self:SaveConfiguration(true) end
 local ok,result=remoteCall(action,data)
 if not silent then self:Notify({Title="WYX HUB",Content=ok and "Solicitação aceita." or tostring(result)}) end
 return ok,result
end
function WYX:BuildServer(page)
 local shell=card(page,316)
 local query=new("TextBox",shell,{BackgroundColor3=C.hover,Text="",PlaceholderText=tr("Search players"),TextColor3=C.text,PlaceholderColor3=C.muted,Font=Enum.Font.Gotham,TextSize=12,Position=UDim2.fromOffset(12,12),Size=UDim2.new(.53,-16,0,34),ClearTextOnFocus=false})
 round(query,8)
 local list=new("ScrollingFrame",shell,{BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(12,54),Size=UDim2.new(.53,-16,1,-66),AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),ScrollBarThickness=3})
 new("UIListLayout",list,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
 local detail=new("Frame",shell,{BackgroundColor3=C.bg,BackgroundTransparency=.25,Position=UDim2.new(.53,4,0,12),Size=UDim2.new(.47,-16,1,-24)})
 round(detail,12);edge(detail)
 local avatar=new("ImageLabel",detail,{BackgroundColor3=C.hover,AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,15),Size=UDim2.fromOffset(80,80),Image=""})
 round(avatar,40)
 local name=text(detail,"Select player",14,UDim2.fromOffset(6,104),UDim2.new(1,-12,0,23),C.text,true);name.TextXAlignment=Enum.TextXAlignment.Center
 local handle=text(detail,"",11,UDim2.fromOffset(6,129),UDim2.new(1,-12,0,20),C.muted);handle.TextXAlignment=Enum.TextXAlignment.Center
 local friend=btn(detail,"Add friend",UDim2.new(0,10,0,165),UDim2.new(1,-20,0,38))
 local teleport=btn(detail,"Teleport",UDim2.new(0,10,0,211),UDim2.new(1,-20,0,38))
 friend.Visible=false;teleport.Visible=false
 local selected
 local function thumbnail(plr,label)
  task.spawn(function()
   local ok,url=pcall(function() return Players:GetUserThumbnailAsync(plr.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
   if ok and label.Parent and label:GetAttribute("UserId")==plr.UserId then label.Image=url end
  end)
 end
 local function setSelected(plr)
  selected=plr
  avatar.Image="";avatar:SetAttribute("UserId",plr and plr.UserId or 0)
  friend.Visible=plr~=nil and plr~=LocalPlayer
  teleport.Visible=friend.Visible
  if not plr then bindLabel(name,"Select player");handle.Text="";return end
  WYX._labels[name]=nil;name.Text=plr.DisplayName;handle.Text="@"..plr.Name
  bindLabel(friend,WYX.Friends[plr.UserId] and "Remove friend" or "Add friend")
  thumbnail(plr,avatar)
 end
 local function refresh()
  for _,child in ipairs(list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
  local roster=Players:GetPlayers()
  table.sort(roster,function(a,b) return a.Name:lower()<b.Name:lower() end)
  local q=query.Text:lower()
  for _,plr in ipairs(roster) do
   if q=="" or (plr.Name.." "..plr.DisplayName):lower():find(q,1,true) then
    local entry=btn(list,"",UDim2.new(),UDim2.new(1,-5,0,47))
    entry.BackgroundColor3=selected==plr and C.blue or C.hover
    local pic=new("ImageLabel",entry,{BackgroundColor3=C.bg,Position=UDim2.fromOffset(7,6),Size=UDim2.fromOffset(34,34),Image=""});round(pic,17)
    pic:SetAttribute("UserId",plr.UserId);thumbnail(plr,pic)
    text(entry,plr.DisplayName,12,UDim2.fromOffset(48,5),UDim2.new(1,-54,0,20),C.text,true)
    text(entry,"@"..plr.Name..(WYX.Friends[plr.UserId] and "  •" or ""),10,UDim2.fromOffset(48,24),UDim2.new(1,-54,0,17),C.muted)
    entry.Activated:Connect(function() setSelected(plr);refresh() end)
   end
  end
 end
 friend.Activated:Connect(function()
  if not selected or selected==LocalPlayer then return end
  WYX.Friends[selected.UserId]=not WYX.Friends[selected.UserId] or nil
  setSelected(selected);refresh();WYX:Changed()
 end)
 teleport.Activated:Connect(function() if selected and selected.Parent==Players then WYX:ServerAction("teleport",selected.UserId) end end)
 connect(query:GetPropertyChangedSignal("Text"),refresh)
 connect(Players.PlayerAdded,refresh)
 connect(Players.PlayerRemoving,function(plr) if selected==plr then setSelected(nil) end;task.defer(function() if list.Parent then refresh() end end) end)
 self._refreshRoster=refresh
 refresh()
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
 local panel=new("Frame",gui,{Name="Window",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(760,470),BackgroundColor3=C.bg,BackgroundTransparency=1,BorderSizePixel=0,Visible=false})
 round(panel,15)
 -- Obsidian black; faint neutral particles only within the window.
 local glass=new("Frame",panel,{Name="Obsidian",Size=UDim2.fromScale(1,1),BackgroundColor3=C.bg,BackgroundTransparency=.05,BorderSizePixel=0,Active=false,ClipsDescendants=true})
 round(glass,15);edge(glass)
 local particles={}
 for i=1,22 do
  local dot=new("Frame",glass,{BackgroundColor3=Color3.fromRGB(105,116,141),BackgroundTransparency=.82,BorderSizePixel=0,Size=UDim2.fromOffset(i%3+1,i%3+1),Position=UDim2.fromScale((i*.618)%1,(i*.382)%1)})
  round(dot,4);particles[i]=dot
 end
 local elapsed=0
 connect(RunService.RenderStepped,function(dt)
  if not panel.Visible or not WYX._ready or WYX.Flags.BackgroundMotion==false then return end
  elapsed+=math.min(dt,.05)
  for i,dot in ipairs(particles) do dot.Position=UDim2.fromScale((i*.618+elapsed*.006)%1,(i*.382-elapsed*(.009+i%3*.002))%1) end
 end)
 local scale=new("UIScale",panel,{Scale=1})
 local function resize()
  local v=gui.AbsoluteSize
  scale.Scale=math.clamp(math.min((v.X-24)/760,(v.Y-24)/470),.25,1)
 end
 resize(); connect(gui:GetPropertyChangedSignal("AbsoluteSize"),resize)
 local top=new("Frame",panel,{Name="TopBar",BackgroundTransparency=1,Size=UDim2.new(1,0,0,58),Active=true})
 text(top,"WYX",14,UDim2.fromOffset(46,0),UDim2.fromOffset(33,58),C.text,true)
 text(top,"HUB",14,UDim2.fromOffset(80,0),UDim2.fromOffset(34,58),C.muted,true)
 new("Frame",top,{BackgroundColor3=C.line,BackgroundTransparency=.35,BorderSizePixel=0,Position=UDim2.new(0,12,1,-1),Size=UDim2.new(1,-24,0,1)})
 local rail=new("Frame",top,{BackgroundTransparency=1,Position=UDim2.fromOffset(126,10),Size=UDim2.fromOffset(300,38)})
 new("UIListLayout",rail,{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
 local fps=text(top,"-- fps",11,UDim2.new(1,-229,0,0),UDim2.fromOffset(55,58),C.muted)
 local chip=new("Frame",top,{BackgroundColor3=C.panel,Position=UDim2.new(1,-171,0,16),Size=UDim2.fromOffset(117,26),BorderSizePixel=0});round(chip,13);edge(chip)
 local dot=new("Frame",chip,{BackgroundColor3=Color3.fromRGB(238,177,77),Size=UDim2.fromOffset(6,6),Position=UDim2.fromOffset(10,10),BorderSizePixel=0});round(dot,6)
 local status=text(chip,"Local",11,UDim2.fromOffset(22,0),UDim2.new(1,-28,1,0),C.text)
 local function refreshStatus()
  local service=ReplicatedStorage:FindFirstChild("WYXHubService")
  local ready=service and service:IsA("RemoteFunction")
  status.Text=ready and "Servidor WYX" or "Modo local"
  dot.BackgroundColor3=ready and C.green or Color3.fromRGB(238,177,77)
 end
 refreshStatus();connect(ReplicatedStorage.ChildAdded,refreshStatus);connect(ReplicatedStorage.ChildRemoved,refreshStatus)
 local sample,frames=0,0
 connect(RunService.RenderStepped,function(dt)
  sample+=dt;frames+=1
  if sample>=.5 then fps.Text=tostring(math.floor(frames/sample+.5)).." fps";sample=0;frames=0 end
 end)
 local mini=btn(top,"−",UDim2.new(1,-44,0,13),UDim2.fromOffset(31,31))
 mini.Activated:Connect(function() panel.Visible=false end)
 local heading=text(panel,"Home",21,UDim2.fromOffset(22,68),UDim2.new(1,-44,0,31),C.text,true)
 local body=new("Frame",panel,{BackgroundTransparency=1,Position=UDim2.fromOffset(20,110),Size=UDim2.new(1,-40,1,-128)})
 local tabs={}
 local win={}
 local active
 local function selectTab(t)
  if active then active.page.Visible=false; anim(active.button,{BackgroundColor3=C.panel,BackgroundTransparency=1}); active.indicator.Visible=false end
  active=t; bindLabel(heading,t.name); t.page.Visible=true; t.page.ScrollBarImageTransparency=.2
  t.page.Position=UDim2.fromOffset(8,0); anim(t.page,{Position=UDim2.fromOffset(0,0)},.22)
  anim(t.button,{BackgroundColor3=C.hover,BackgroundTransparency=0});t.indicator.Visible=true; anim(t.scale,{Scale=1},.2)
 end
 function win:CreateTab(name,_icon)
  local b=btn(rail,"",UDim2.new(),UDim2.fromOffset(39,36))
  b.BackgroundTransparency=1;b.LayoutOrder=#tabs+1
  icon(b,name)
  local indicator=new("Frame",b,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-1),Size=UDim2.fromOffset(14,2),BackgroundColor3=Color3.fromRGB(224,226,239),BorderSizePixel=0,Visible=false});round(indicator,2)
  local hoverScale=new("UIScale",b,{Scale=1})
  local page=new("ScrollingFrame",body,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollBarImageColor3=C.blue,Visible=false})
  new("UIListLayout",page,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
  local t={name=name,button=b,page=page,scale=hoverScale,indicator=indicator}
  table.insert(tabs,t)
  b.Activated:Connect(function() selectTab(t) end)
  b.MouseEnter:Connect(function() anim(hoverScale,{Scale=1.08},.18); if active~=t then anim(b,{BackgroundColor3=C.hover,BackgroundTransparency=.3}) end end)
  b.MouseLeave:Connect(function() anim(hoverScale,{Scale=1},.2); if active~=t then anim(b,{BackgroundColor3=C.panel,BackgroundTransparency=1}) end end)
  if not active then selectTab(t) end
  if name=="Home" then account(page) end
  if name=="Server" then WYX:BuildServer(page) end
  function t:CreateSection(s)
   return text(page,s,11,UDim2.new(),UDim2.new(1,0,0,22),C.muted,true)
  end
  function t:CreateParagraph(o)
   local f=card(page,90)
   text(f,o.Title,13,UDim2.fromOffset(13,6),UDim2.new(1,-26,0,20),C.text,true)
   local l=text(f,o.Content,12,UDim2.fromOffset(13,28),UDim2.new(1,-26,0,57),C.muted)
   l.TextWrapped=true; l.TextTruncate=Enum.TextTruncate.None
   return f
  end
  function t:CreateButton(o)
   local f=row(page,o.Name)
   local b2=btn(f,"Execute",UDim2.new(1,-91,.5,-12),UDim2.fromOffset(80,24)); b2.BackgroundColor3=C.hover
   b2.Activated:Connect(function() invoke(o.Callback) end)
   return f
  end
  function t:CreateToggle(o)
   local f=row(page,o.Name)
   local track=btn(f,"",UDim2.new(1,-48,.5,-9),UDim2.fromOffset(36,18));round(track,9)
   local knob=new("Frame",track,{BackgroundColor3=C.text,Size=UDim2.fromOffset(12,12),Position=UDim2.fromOffset(3,3)})
   round(knob,8)
   local value=o.CurrentValue==true
   local control={}
   function control:Set(v,silent)
    value=v==true; anim(track,{BackgroundColor3=value and C.blue or C.line}); anim(knob,{Position=UDim2.fromOffset(value and 21 or 3,3)}); WYX.Flags[o.Flag or o.Name]=value; if not silent then invoke(o.Callback,value); WYX:Changed() end
   end
   track.BackgroundColor3=value and C.blue or C.line; knob.Position=UDim2.fromOffset(value and 21 or 3,3)
   track.Activated:Connect(function() control:Set(not value) end)
   WYX._controls[o.Flag or o.Name]=control; WYX.Flags[o.Flag or o.Name]=value
   return control
  end
  function t:CreateSlider(o)
   local f=row(page,o.Name,44)
   local min,max=o.Range[1],o.Range[2]
   local value=o.CurrentValue or min
   local label=text(f,tostring(value).." "..(o.Suffix or ""),12,UDim2.new(1,-63,.5,-10),UDim2.fromOffset(52,20),C.muted)
   label.TextXAlignment=Enum.TextXAlignment.Right
   local track=btn(f,"",UDim2.new(.55,0,.5,-8),UDim2.new(.45,-69,0,16));track.BackgroundTransparency=1
   local rail=new("Frame",track,{BackgroundColor3=C.line,Position=UDim2.new(0,0,.5,-2),Size=UDim2.new(1,0,0,4),BorderSizePixel=0});round(rail,2)
   local fill=new("Frame",rail,{Size=UDim2.fromScale(math.clamp((value-min)/(max-min),0,1),1),BackgroundColor3=C.blue,BorderSizePixel=0});round(fill,2)
   local thumb=new("Frame",rail,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(math.clamp((value-min)/(max-min),0,1),.5),Size=UDim2.fromOffset(10,10),BackgroundColor3=C.text,BorderSizePixel=0});round(thumb,5)
   local control={}
   function control:Set(v)
    local step=o.Increment or 1
    value=math.clamp(min+math.floor((v-min)/step+.5)*step,min,max)
    fill.Size=UDim2.fromScale((value-min)/(max-min),1); thumb.Position=UDim2.fromScale((value-min)/(max-min),.5); label.Text=string.format("%.3g %s",value,o.Suffix or "")
    WYX.Flags[o.Flag or o.Name]=value; invoke(o.Callback,value); WYX:Changed()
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
   local b2=btn(f,tostring(val or "Selecionar").."  ▾",UDim2.new(.57,0,0,7),UDim2.new(.43,-10,0,24));b2.BackgroundColor3=C.hover
   local options=o.Options or {}
   local expanded=false
   local menu=new("Frame",f,{BackgroundTransparency=1,Position=UDim2.fromOffset(12,40),Size=UDim2.new(1,-24,0,0),Visible=false})
   new("UIListLayout",menu,{Padding=UDim.new(0,4)})
   local control={}
   local function close() expanded=false; menu.Visible=false; f.Size=UDim2.new(1,-4,0,38) end
   function control:Set(v)
    val=type(v)=="table" and v[1] or v; b2.Text=tostring(val).."  ▾"; WYX.Flags[o.Flag or o.Name]=val; close(); invoke(o.Callback,{val}); WYX:Changed()
   end
   for _,v in ipairs(options) do
    local option=btn(menu,tostring(v),UDim2.new(),UDim2.new(1,0,0,28))
    option.Activated:Connect(function() control:Set(v) end)
   end
   b2.Activated:Connect(function()
    if expanded then close() else expanded=true; menu.Visible=true; menu.Size=UDim2.new(1,-24,0,#options*32); f.Size=UDim2.new(1,-4,0,44+#options*32) end
   end)
   WYX._controls[o.Flag or o.Name]=control; WYX.Flags[o.Flag or o.Name]=val
   return control
  end
  function t:CreateColorPicker(o)
   local f=row(page,o.Name,54)
   local value=o.Color or C.blue
   local swatch=btn(f,"",UDim2.new(1,-143,0,11),UDim2.fromOffset(32,32))
   swatch.BackgroundColor3=value;edge(swatch)
   local hex=new("TextBox",f,{BackgroundColor3=C.hover,Text="#"..value:ToHex(),TextColor3=C.text,TextSize=12,Font=Enum.Font.Gotham,ClearTextOnFocus=false,Position=UDim2.new(1,-104,0,12),Size=UDim2.fromOffset(91,30)})
   round(hex,8)
   local popup=new("Frame",f,{BackgroundTransparency=1,Position=UDim2.fromOffset(14,56),Size=UDim2.new(1,-28,0,158),Visible=false})
   local wheel=new("ImageButton",popup,{BackgroundTransparency=1,AutoButtonColor=false,Position=UDim2.fromOffset(4,2),Size=UDim2.fromOffset(150,150)})
   local h,sat,v=value:ToHSV()
   local wheelImage
   local ok=pcall(function()
    local n=192
    local im=AssetService:CreateEditableImage({Size=Vector2.new(n,n)})
    assert(im,"wheel unavailable")
    wheelImage=im
    local pixels=buffer.create(n*n*4)
    for y=0,n-1 do for x=0,n-1 do
     local dx,dy=(x+.5-n/2)/(n/2),(y+.5-n/2)/(n/2)
     local radius=math.sqrt(dx*dx+dy*dy)
     local hue=(math.atan2(dy,dx)/(2*math.pi))%1
     local c=Color3.fromHSV(hue,math.min(radius,1),1)
     local k=(y*n+x)*4
     buffer.writeu8(pixels,k,math.floor(c.R*255+.5));buffer.writeu8(pixels,k+1,math.floor(c.G*255+.5));buffer.writeu8(pixels,k+2,math.floor(c.B*255+.5));buffer.writeu8(pixels,k+3,math.floor(math.clamp((1-radius)*n/2+.5,0,1)*255))
    end end
    im:WritePixelsBuffer(Vector2.zero,Vector2.new(n,n),pixels)
    wheel.ImageContent=Content.fromObject(im)
    wheel.Destroying:Once(function() im:Destroy() end)
   end)
   if not ok then
    if wheelImage then wheelImage:Destroy() end
    for ring=0,8 do
     local n=ring==0 and 1 or ring*8
     for i=0,n-1 do
      local angle=i/n*math.pi*2;local radius=ring/8*66
      local dot=new("Frame",wheel,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(75+math.cos(angle)*radius,75+math.sin(angle)*radius),Size=UDim2.fromOffset(19,19),BackgroundColor3=Color3.fromHSV(i/n,ring/8,1),BorderSizePixel=0})
      round(dot,10)
     end
    end
   end
   local marker=new("Frame",wheel,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(12,12),BackgroundTransparency=1,ZIndex=5});round(marker,6);new("UIStroke",marker,{Color=Color3.new(1,1,1),Thickness=2})
   local bar=btn(popup,"",UDim2.fromOffset(177,13),UDim2.new(1,-189,0,24))
   local grad=new("UIGradient",bar,{Color=ColorSequence.new(Color3.new(0,0,0),Color3.fromHSV(h,sat,1))})
   bar.BackgroundColor3=Color3.new(1,1,1)
   local handle=new("Frame",bar,{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(7,24),BackgroundColor3=C.text});round(handle,3)
   local preview=new("Frame",popup,{BackgroundColor3=value,Position=UDim2.fromOffset(177,52),Size=UDim2.new(1,-189,0,55)});round(preview,10)
   local control={}
   local function sync()
    swatch.BackgroundColor3=value;preview.BackgroundColor3=value;hex.Text="#"..value:ToHex()
    grad.Color=ColorSequence.new(Color3.new(),Color3.fromHSV(h,sat,1))
    marker.Position=UDim2.fromScale(.5+math.cos(h*2*math.pi)*sat*.5,.5+math.sin(h*2*math.pi)*sat*.5)
    handle.Position=UDim2.fromScale(v,.5)
   end
   function control:Set(c)
    if typeof(c)~="Color3" then return end
    value=c;h,sat,v=c:ToHSV();sync();WYX.Flags[o.Flag or o.Name]=c;invoke(o.Callback,c);WYX:Changed()
   end
   local function choose(kind,pos)
    if kind=="wheel" then
     local d=(Vector2.new(pos.X,pos.Y)-wheel.AbsolutePosition-wheel.AbsoluteSize/2)/(wheel.AbsoluteSize.X/2)
     h=(math.atan2(d.Y,d.X)/(2*math.pi))%1;sat=math.clamp(d.Magnitude,0,1)
    else v=math.clamp((pos.X-bar.AbsolutePosition.X)/math.max(1,bar.AbsoluteSize.X),0,1) end
    value=Color3.fromHSV(h,sat,v);sync();WYX.Flags[o.Flag or o.Name]=value;invoke(o.Callback,value);WYX:Changed()
   end
   local drag
   for kind,object in pairs({wheel=wheel,bar=bar}) do
    object.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=kind;choose(kind,i.Position) end end)
   end
   connect(Input.InputChanged,function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then choose(drag,i.Position) end end)
   connect(Input.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=nil end end)
   swatch.Activated:Connect(function() popup.Visible=not popup.Visible;anim(f,{Size=UDim2.new(1,-4,0,popup.Visible and 220 or 54)},.22) end)
   hex.FocusLost:Connect(function()
    local raw=hex.Text:gsub("#","")
    if #raw==6 and raw:match("^%x+$") then control:Set(Color3.fromHex(raw)) else sync() end
   end)
   sync()
   WYX._controls[o.Flag or o.Name]=control;WYX.Flags[o.Flag or o.Name]=value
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
  end,false,function()
   panel.Visible=true
   local natural=scale.Scale
   scale.Scale=natural*.94
   anim(scale,{Scale=natural},.55)
  end)
  if not gui.Parent then return end
  if ok and logo then logo.Parent=top; logo.Position=UDim2.fromOffset(26,27) elseif not ok then warn('[WYX Intro]',logo) end
  panel.Visible=true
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
-- Server-owned DataStore, with an explicitly session-only fallback.
local function encode(flags)
 local out={}
 for k,v in pairs(flags) do
  if typeof(v)=="Color3" then out[k]={color=v:ToHex()} elseif type(v)=="boolean" or type(v)=="number" or type(v)=="string" then out[k]=v end
 end
 return out
end
function WYX:SaveConfiguration(silent)
 if self._loading then return false end
 local pg=LocalPlayer:WaitForChild("PlayerGui")
 for name,value in pairs(self.Flags) do pg:SetAttribute("WYX_"..name,value) end
 local friends={}
 for id in pairs(self.Friends) do table.insert(friends,id) end
 local ok,msg=remoteCall("save",{flags=encode(self.Flags),friends=friends})
 if not silent or not ok then self:Notify({Title="WYX HUB",Content=ok and "Configuração persistida." or ("Somente sessão: "..tostring(msg))}) end
 return ok
end
function WYX:Changed()
 if self._loading or not self.AutoSave then return end
 self._revision+=1
 local current=self._revision
 task.delay(6,function()
  if not self.Gui or not self.AutoSave or self._revision~=current then return end
  local ok=self:SaveConfiguration(true)
  if not ok and ReplicatedStorage:FindFirstChild("WYXHubService") then
   task.delay(12,function() if self.Gui and self.AutoSave and self._revision==current then self:SaveConfiguration(true) end end)
  end
 end)
end
function WYX:LoadConfiguration()
 self._loading=true
 local pg=LocalPlayer:WaitForChild("PlayerGui")
 local ok,data=remoteCall("load")
 if ok and type(data)=="table" then
  for _,id in ipairs(data.friends or {}) do self.Friends[id]=true end
 end
 for name,control in pairs(self._controls) do
  local value
  if ok and type(data)=="table" and type(data.flags)=="table" then value=data.flags[name] end
  if type(value)=="table" and type(value.color)=="string" then
   local valid,color=pcall(Color3.fromHex,value.color);value=valid and color or nil
  end
  if value==nil then value=pg:GetAttribute("WYX_"..name) end
  if name=="Fly" or name=="NoClip" then value=false end
  if value~=nil then pcall(function() control:Set(value) end) end
 end
 self._loading=false
 if self._refreshRoster then self._refreshRoster() end
end
function WYX:Destroy()
 for _,c in ipairs(self._connections) do c:Disconnect() end
 table.clear(self._connections)
 self._refreshRoster=nil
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
    HitboxMode = "Physical",
    HitboxColor = Color3.fromRGB(65, 105, 225),
    HitboxTransparency = 0.8,
    MoveEnabled = false,
    MoveMode = "WalkSpeed",
    MoveSpeed = 24,
    Fly = false,
    NoClip = false,
    FlySpeed = 40,
    CameraFOV = 70,
    CustomCameraFOV = false,

    ESP = false,
    ESPOutline = true,
    ESPHealthBar = false,
    ESPVisibleOnly = false,
    ESPMaxDistance = 1000,
    ESPTextSize = 13,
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
local AimTab = Window:CreateTab("Aim", 0)
local TriggerTab = AimTab
local HitboxTab = AimTab
local ESPTab = Window:CreateTab("Visuals", 0)
local MoveTab = Window:CreateTab("Misc", 0)
local ServerTab = Window:CreateTab("Server", 0)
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
    if player == LP or Rayfield.Friends[player.UserId] then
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

-- HITBOX | independent training query volumes (server) and non-physical preview (client).
local CollectionService=game:GetService("CollectionService")
local ExpandedHitboxes={}
local sentKey=nil
local requestRunning=false
local lastRequest=0
local function RestoreHitbox(part)
 local preview=ExpandedHitboxes[part]
 ExpandedHitboxes[part]=nil
 if preview then preview:Destroy() end
end
local function ClearHitboxes()
 for part in pairs(ExpandedHitboxes) do RestoreHitbox(part) end
end
local function UpdateHitboxes()
 local enabled=Running and Config.HitboxExpander and Config.HitboxMode=="Physical"
 local scale=math.clamp(Config.HitboxScale,1,20)
 local key=enabled and (Config.HitboxPart..":"..tostring(scale)) or "off"
 if sentKey==nil and not enabled then sentKey="off" end
 if key~=sentKey and not requestRunning and os.clock()-lastRequest>.5 then
  local desired=enabled and {scale=scale,part=Config.HitboxPart} or false
  sentKey=key;requestRunning=true;lastRequest=os.clock()
  task.spawn(function()
   local ok=Rayfield:ServerAction("hitbox",desired,desired==false)
   requestRunning=false
   if not Running and desired~=false and ok then Rayfield:ServerAction("hitbox",false,true) end
  end)
 end
 if not Running or not Config.HitboxExpander or not Config.HitboxPreview then ClearHitboxes();return end
 local live={}
 local physical=Config.HitboxMode=="Physical"
 local tag=physical and "WYXTrainingQueryVolume" or "WYXHitboxTarget"
 for _,part in ipairs(CollectionService:GetTagged(tag)) do
  if part:IsA("BasePart") and part:IsDescendantOf(workspace) and (physical or part.Name==Config.HitboxPart) then
   live[part]=true
   local adorn=ExpandedHitboxes[part]
   if not adorn then
    adorn=Instance.new("BoxHandleAdornment");adorn.Name="WYX_Hitbox";adorn.Adornee=part;adorn.AlwaysOnTop=false;adorn.Parent=Gui;ExpandedHitboxes[part]=adorn
   end
   adorn.Color3=Config.HitboxColor
   adorn.Transparency=Config.HitboxTransparency
   adorn.Size=physical and part.Size or part.Size*scale
  end
 end
 for part in pairs(ExpandedHitboxes) do if not live[part] then RestoreHitbox(part) end end
end
table.insert(Connections,CollectionService:GetInstanceRemovedSignal("WYXHitboxTarget"):Connect(RestoreHitbox))
table.insert(Connections,CollectionService:GetInstanceRemovedSignal("WYXTrainingQueryVolume"):Connect(RestoreHitbox))
task.spawn(function()
 while Running do UpdateHitboxes();task.wait(.15) end
 if sentKey and sentKey~="off" then Rayfield:ServerAction("hitbox",false,true) end
 ClearHitboxes()
end)

-- MOVEMENT | client-side local character controller. Server-authoritative games may override it.
local MoveBaseline = nil
local function RestoreMovement()
    local Data = MoveBaseline
    MoveBaseline = nil
    if Data and Data.Humanoid.Parent then
        pcall(function() Data.Humanoid.WalkSpeed = Data.WalkSpeed end)
    end
    if Data then task.spawn(function() Rayfield:ServerAction("movement",false,true) end) end
end

local MoveRay = RaycastParams.new()
MoveRay.FilterType = Enum.RaycastFilterType.Exclude

table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
    if not Running or not Config.MoveEnabled or Config.Fly then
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
        if MoveBaseline.sent ~= Config.MoveSpeed then
            MoveBaseline.sent=Config.MoveSpeed
            task.spawn(function() Rayfield:ServerAction("movement",Config.MoveSpeed,true) end)
        end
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

-- Authorized flight and collision-free spectator modes.
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local locomotion={Fly={wanted=false,active=false,busy=false,action="fly"},NoClip={wanted=false,active=false,busy=false,action="noclip"}}
local function requestMode(name,enabled)
 local mode=locomotion[name]
 mode.wanted=enabled==true and Running
 if mode.busy then return end
 mode.busy=true
 task.spawn(function()
  while mode.wanted~=mode.active do
   local target=mode.wanted
   local ok,result=Rayfield:ServerAction(mode.action,target,true)
   if not ok then
    mode.wanted=false;mode.active=false;Config[name]=false
    local control=Rayfield._controls[name]
    if Running and control then control:Set(false,true) end
    if Running then Rayfield:Notify({Title="WYX HUB",Content=tostring(result)}) end
    break
   end
   mode.active=target;Config[name]=target
   if not Running then mode.wanted=false end
  end
  mode.busy=false
 end)
end
local function StopFlight()
 requestMode("Fly",false)
 requestMode("NoClip",false)
end
local function SetFlight(enabled) requestMode("Fly",enabled) end
local function SetNoClip(enabled) requestMode("NoClip",enabled) end
local lastSend=0
table.insert(Connections,RunService.Heartbeat:Connect(function()
 if not Running or not (Config.Fly or Config.NoClip) then return end
 local char=LP.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not hum or hum.Health<=0 then
  StopFlight()
  for name in pairs(locomotion) do
   local ctrl=Rayfield._controls[name];if ctrl then ctrl:Set(false,true) end
  end
  return
 end
 local event=ReplicatedStorage:FindFirstChild("WYXMovementInput")
 if not event or not event:IsA("RemoteEvent") then
  StopFlight()
  for name in pairs(locomotion) do
   local ctrl=Rayfield._controls[name];if ctrl then ctrl:Set(false,true) end
  end
  return
 end
 local now=os.clock()
 if now-lastSend<1/20 then return end
 lastSend=now
 local direction=Vector3.zero
 local cam=workspace.CurrentCamera
 if Config.Fly and cam and not UIS:GetFocusedTextBox() then
  local look=cam.CFrame.LookVector
  local flat=Vector3.new(look.X,0,look.Z)
  if flat.Magnitude>.001 then flat=flat.Unit else flat=Vector3.new(0,0,-1) end
  local right=flat:Cross(Vector3.yAxis)
  if UIS:IsKeyDown(Enum.KeyCode.W) then direction+=flat end
  if UIS:IsKeyDown(Enum.KeyCode.S) then direction-=flat end
  if UIS:IsKeyDown(Enum.KeyCode.D) then direction+=right end
  if UIS:IsKeyDown(Enum.KeyCode.A) then direction-=right end
  if UIS:IsKeyDown(Enum.KeyCode.Space) then direction+=Vector3.yAxis end
  if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl) then direction-=Vector3.yAxis end
  if direction.Magnitude>1 then direction=direction.Unit end
 end
 event:FireServer(direction,Config.FlySpeed,Config.NoClip)
end))
table.insert(Connections,LP.CharacterRemoving:Connect(function()
 StopFlight()
 for name in pairs(locomotion) do
  local ctrl=Rayfield._controls[name];if ctrl then ctrl:Set(false,true) end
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

    local Bar=Instance.new("Frame")
    Bar.Size=UDim2.fromOffset(80,4);Bar.Position=UDim2.new(.5,-40,1,-5);Bar.BackgroundColor3=Color3.fromRGB(30,30,35);Bar.BorderSizePixel=0;Bar.Parent=Billboard
    local Fill=Instance.new("Frame");Fill.Size=UDim2.fromScale(1,1);Fill.BackgroundColor3=Color3.fromRGB(55,210,105);Fill.BorderSizePixel=0;Fill.Parent=Bar
    ESPObjects[player] = {
        Bar=Bar,Fill=Fill,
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
                    and Root and workspace.CurrentCamera
                    and (workspace.CurrentCamera.CFrame.Position-Root.Position).Magnitude<=Config.ESPMaxDistance then

                    local Data = ESPObjects[player]

                    if not Data or Data.Character ~= Character then
                        CreateESP(player)
                        Data = ESPObjects[player]
                    end

                    if Data then
                        Data.Highlight.Enabled=Config.ESPOutline
                        Data.Highlight.DepthMode=Config.ESPVisibleOnly and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
                        Data.Billboard.AlwaysOnTop=not Config.ESPVisibleOnly
                        Data.Bar.Visible=Config.ESPHealthBar
                        Data.Fill.Size=UDim2.fromScale(math.clamp(Humanoid.Health/math.max(1,Humanoid.MaxHealth),0,1),1)
                        Data.Label.TextSize=Config.ESPTextSize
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

HitboxTab:CreateSection("Hitbox")
HitboxTab:CreateParagraph({
    Title = "Hitbox de treino",
    Content = "Volume independente de 1–20x em alvos NPC autorizados; não altera cabeça ou raiz. A integração de acertos é do jogo."
})
HitboxTab:CreateDropdown({
    Name = "Hitbox Mode",
    Options = {"Physical", "Preview"},
    CurrentOption = {Config.HitboxMode},
    MultipleOptions = false,
    Flag = "HitboxMode",
    Callback = function(Value)
        local mode=type(Value) == "table" and Value[1] or Value
        Config.HitboxMode = mode=="Physical (Studio)" and "Physical" or mode
        ClearHitboxes()
        UpdateHitboxes()
    end
})

HitboxTab:CreateToggle({
    Name = "Enable Hitbox",
    CurrentValue = Config.HitboxExpander,
    Flag = "HitboxExpander",
    Callback = function(Value)
        Config.HitboxExpander = Value
        UpdateHitboxes()
    end
})

HitboxTab:CreateSlider({
    Name = "Hitbox Size",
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

MoveTab:CreateSection("Fly")
MoveTab:CreateToggle({Name="Enable Fly",CurrentValue=false,Flag="Fly",Callback=SetFlight})
MoveTab:CreateSlider({Name="Fly Speed",Range={10,100},Increment=1,CurrentValue=Config.FlySpeed,Flag="FlySpeed",Callback=function(v) Config.FlySpeed=v end})
MoveTab:CreateToggle({Name="NoClip",CurrentValue=false,Flag="NoClip",Callback=SetNoClip})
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

ESPTab:CreateToggle({Name="ESP Outline",CurrentValue=true,Flag="ESPOutline",Callback=function(v) Config.ESPOutline=v end})
ESPTab:CreateToggle({Name="ESP Health Bar",CurrentValue=false,Flag="ESPHealthBar",Callback=function(v) Config.ESPHealthBar=v end})
ESPTab:CreateToggle({Name="ESP Visible Only",CurrentValue=false,Flag="ESPVisibleOnly",Callback=function(v) Config.ESPVisibleOnly=v end})
ESPTab:CreateSlider({Name="ESP Max Distance",Range={50,2000},Increment=25,CurrentValue=1000,Flag="ESPMaxDistance",Callback=function(v) Config.ESPMaxDistance=v end})
ESPTab:CreateSlider({Name="ESP Text Size",Range={10,22},Increment=1,CurrentValue=13,Flag="ESPTextSize",Callback=function(v) Config.ESPTextSize=v end})

-- SETTINGS

SettingsTab:CreateSection("WYX HUB")

SettingsTab:CreateParagraph({
    Title = "Tutorial",
    Content = "K: abrir/fechar • Mira: RMB • Fly: WASD, Espaço e Ctrl • Servidor: selecione um jogador • Clique na cor para abrir a roda HSV."
})

SettingsTab:CreateButton({
    Name = "Save Now",
    Callback = function()
        local OK, Error = pcall(function() Rayfield:SaveConfiguration() end)
        if not OK then warn("[WYX Save] " .. tostring(Error)) end
    end
})
SettingsTab:CreateToggle({Name="Auto Save",CurrentValue=false,Flag="AutoSave",Callback=function(v) Rayfield.AutoSave=v; if v then Rayfield:Changed() elseif not Rayfield._loading then task.spawn(function() Rayfield:SaveConfiguration(true) end) end end})
SettingsTab:CreateToggle({Name="Background Motion",CurrentValue=true,Flag="BackgroundMotion",Callback=function() end})
SettingsTab:CreateDropdown({Name="Language",Options={"Português","English","Español","简体中文"},CurrentOption={"Português"},Flag="Language",Callback=function(v) Rayfield:SetLanguage(v[1]) end})
SettingsTab:CreateButton({Name="Rejoin",Callback=function() Rayfield:ServerAction("rejoin") end})
SettingsTab:CreateButton({Name="New Server",Callback=function() Rayfield:ServerAction("newServer") end})
local leaveConfirm=0
SettingsTab:CreateButton({Name="Leave Game",Callback=function()
 if os.clock()-leaveConfirm<5 and leaveConfirm>0 then if Rayfield.AutoSave then Rayfield:SaveConfiguration(true) end; LP:Kick("WYX HUB: sessão encerrada.") else leaveConfirm=os.clock();Rayfield:Notify({Title="WYX HUB",Content="Clique novamente em Sair do jogo para confirmar."}) end
end})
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
        StopFlight()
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