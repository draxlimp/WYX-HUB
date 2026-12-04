-- WYX HUB native UI / Luau
local Intro=require(script.Parent.Intro)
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
 Movement={"Movimento","Movement","Movimiento","移动"},["Enable Movement"]={"Ativar movimento","Enable movement","Activar movimiento","启用移动"},["Movement Method"]={"Método de movimento","Movement method","Método de movimiento","移动方式"},["Movement Speed"]={"Velocidade","Movement speed","Velocidad","移动速度"},["Enable Fly"]={"Ativar voo","Enable fly","Activar vuelo","启用飞行"},["Fly Speed"]={"Velocidade de voo","Fly speed","Velocidad de vuelo","飞行速度"},["FOV Visuals"]={"Visual da mira","Aim visuals","Visual de mira","瞄准显示"},["Show FOV Circle"]={"Mostrar círculo FOV","Show FOV circle","Mostrar círculo FOV","显示范围圈"},["FOV Color"]={"Cor do FOV","FOV color","Color FOV","范围颜色"},
 Camera={"Câmera","Camera","Cámara","相机"},["Custom Camera FOV"]={"FOV personalizado","Custom camera FOV","FOV personalizado","自定义视野"},["Camera FOV"]={"FOV da câmera","Camera FOV","FOV de cámara","相机视野"},["Player ESP"]={"Visualização de jogadores","Player ESP","Visualización de jugadores","玩家显示"},["Enable ESP"]={"Ativar ESP","Enable ESP","Activar ESP","启用显示"},["Name ESP"]={"Nomes","Names","Nombres","名称"},["Health ESP"]={"Vida","Health","Salud","生命值"},["Distance ESP"]={"Distância","Distance","Distancia","距离"},["ESP Color"]={"Cor ESP","ESP color","Color ESP","显示颜色"},["ESP Outline"]={"Contorno","Outline","Contorno","轮廓"},["ESP Health Bar"]={"Barra de vida","Health bar","Barra de salud","生命条"},["ESP Max Distance"]={"Distância máxima","Max distance","Distancia máxima","最大距离"},["ESP Text Size"]={"Tamanho do texto","Text size","Tamaño de texto","文字大小"},["ESP Visible Only"]={"Somente visíveis","Visible only","Solo visibles","仅可见"},
 ["Auto Save"]={"Salvamento automático","Automatic save","Guardado automático","自动保存"},["Save Now"]={"Salvar agora","Save now","Guardar ahora","立即保存"},["Language"]={"Idioma","Language","Idioma","语言"},["Background Motion"]={"Animar fundo","Background motion","Animar fondo","背景动画"},["Rejoin"]={"Reconectar","Rejoin","Reconectar","重新加入"},["New Server"]={"Novo servidor","New server","Nuevo servidor","新服务器"},["Leave Game"]={"Sair do jogo","Leave game","Salir del juego","退出游戏"},["Unload Script"]={"Fechar interface","Close interface","Cerrar interfaz","关闭界面"},["Tutorial"]={"Tutorial","Tutorial","Tutorial","教程"},["Execute"]={"Executar","Run","Ejecutar","执行"},["Search players"]={"Buscar jogadores","Search players","Buscar jugadores","搜索玩家"},["Select player"]={"Selecione um jogador","Select a player","Selecciona un jugador","选择玩家"},["Add friend"]={"Marcar como amigo","Mark as friend","Marcar como amigo","标记好友"},["Remove friend"]={"Remover amigo","Remove friend","Eliminar amigo","移除好友"},["Teleport"]={"Teleportar","Teleport","Teletransportar","传送"},["Connected"]={"Roblox conectado","Roblox connected","Roblox conectado","Roblox 已连接"},["Current game"]={"Experiência atual","Current experience","Experiencia actual","当前体验"},["Discord optional"]={"Integração externa opcional","Optional desktop integration","Integración externa opcional","可选桌面集成"}
}
local langIndex={pt=1,en=2,es=3,zh=4}
local function tr(s)
 local t=translations[s]
 return t and t[langIndex[WYX.Language] or 1] or s
end
function WYX:SetLanguage(lang)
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
local icons={
 Home={lines={{{3,11},{12,3},{21,11}},{{5.5,10},{5.5,20},{18.5,20},{18.5,10}},{{9,20},{9,14},{15,14},{15,20}}}},
 Aim={rings={{12,12,7.2}},lines={{{12,2},{12,7}},{{12,17},{12,22}},{{2,12},{7,12}},{{17,12},{22,12}}}},
 Visuals={rings={{12,12,3}},lines={{{2,12},{5,8},{9,5.8},{12,5},{15,5.8},{19,8},{22,12},{19,16},{15,18.2},{12,19},{9,18.2},{5,16},{2,12}}}},
 Misc={lines={{{4,20},{11,13}},{{9,15},{4,10},{4,6},{8,9},{11,6},{8,3},{12,3},{16,7},{15,11},{21,17},{17,21},{11,15}}}},
 Server={rings={{9,8,3},{17,10,2.3}},lines={{{3,20},{3,17},{5,14},{9,13},{13,14},{15,17},{15,20},{3,20}},{{16,14},{20,15},{22,18},{22,20},{18,20}}}},
 Settings={rings={{12,12,3.3}},lines={{{9,2},{15,2},{16,5},{19,6},{22,10},{20,13},{21,17},{17,20},{14,19},{12,22},{9,19},{5,20},{2,16},{4,12},{2,9},{5,5},{8,5},{9,2}}}}
}
local function icon(parent,name)
 local data=icons[name] or icons.Home
 local f=new("Frame",parent,{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(24,24)})
 local ok=pcall(function()
  local n=96
  local image=AssetService:CreateEditableImage({Size=Vector2.new(n,n)})
  assert(image,"image unavailable")
  local pixels=buffer.create(n*n*4)
  for y=0,n-1 do for x=0,n-1 do
   local p=Vector2.new((x+.5)*24/n,(y+.5)*24/n)
   local distance=math.huge
   for _,path in ipairs(data.lines or {}) do
    for i=1,#path-1 do
     local a=Vector2.new(path[i][1],path[i][2]);local b=Vector2.new(path[i+1][1],path[i+1][2])
     local d=b-a
     local t=math.clamp((p-a):Dot(d)/d:Dot(d),0,1)
     distance=math.min(distance,(p-a-d*t).Magnitude)
    end
   end
   for _,ring in ipairs(data.rings or {}) do distance=math.min(distance,math.abs((p-Vector2.new(ring[1],ring[2])).Magnitude-ring[3])) end
   local k=(y*n+x)*4
   buffer.writeu8(pixels,k,245);buffer.writeu8(pixels,k+1,245);buffer.writeu8(pixels,k+2,249)
   buffer.writeu8(pixels,k+3,math.floor(math.clamp((.92-distance)*4+.5,0,1)*255))
  end end
  image:WritePixelsBuffer(Vector2.zero,Vector2.new(n,n),pixels)
  new("ImageLabel",f,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ImageContent=Content.fromObject(image)})
  f.Destroying:Once(function() image:Destroy() end)
 end)
 if not ok then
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
  active=t; bindLabel(heading,t.name); t.page.Visible=true; t.page.ScrollBarImageTransparency=.2
  t.page.Position=UDim2.fromOffset(8,0); anim(t.page,{Position=UDim2.fromOffset(0,0)},.22)
  anim(t.button,{BackgroundColor3=C.blue}); anim(t.scale,{Scale=1},.2)
 end
 function win:CreateTab(name,_icon)
  local b=btn(rail,"",UDim2.new(),UDim2.fromOffset(40,40))
  icon(b,name)
  local hoverScale=new("UIScale",b,{Scale=1})
  local page=new("ScrollingFrame",body,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollBarImageColor3=C.blue,Visible=false})
  new("UIListLayout",page,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
  local t={name=name,button=b,page=page,scale=hoverScale}
  table.insert(tabs,t)
  b.Activated:Connect(function() selectTab(t) end)
  b.MouseEnter:Connect(function() anim(hoverScale,{Scale=1.08},.18); if active~=t then anim(b,{BackgroundColor3=C.hover}) end end)
  b.MouseLeave:Connect(function() anim(hoverScale,{Scale=1},.2); if active~=t then anim(b,{BackgroundColor3=C.panel}) end end)
  if not active then selectTab(t) end
  if name=="Home" then account(page) end
  if name=="Server" then WYX:BuildServer(page) end
  function t:CreateSection(s)
   return text(page,s,11,UDim2.new(),UDim2.new(1,0,0,24),C.muted,true)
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
   local b2=btn(f,"Execute",UDim2.new(1,-105,0,9),UDim2.fromOffset(91,30))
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
