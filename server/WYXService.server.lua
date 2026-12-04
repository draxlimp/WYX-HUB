-- Install only in your own experience. Preferences are private per UserId.
local DataStoreService=game:GetService("DataStoreService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local TeleportService=game:GetService("TeleportService")
local RunService=game:GetService("RunService")
local CollectionService=game:GetService("CollectionService")
local store
local function dataStore()
 if not store then store=DataStoreService:GetDataStore("WYXPreferences_v1") end
 return store
end
local allowed={}
-- Add authorized developer UserIds to allowed, e.g. allowed[123456]=true.
local function authorized(p)
 return RunService:IsStudio() or allowed[p.UserId]==true or (game.CreatorType==Enum.CreatorType.User and game.CreatorId==p.UserId)
end
local remote=Instance.new("RemoteFunction")
remote.Name="WYXHubService"
local lastSave={}
local movement={}
local allowedFlags={}
for _,k in ipairs({"Aimbot","AimFOV","Smoothness","AimPart","TeamCheck","WallCheck","Triggerbot","TriggerAimMode","TriggerFireMode","TriggerInterval","TriggerPulse","TriggerRange","TriggerDebug","HitboxMode","HitboxExpander","HitboxScale","HitboxPart","HitboxPreview","HitboxColor","HitboxTransparency","MoveEnabled","MoveMode","MoveSpeed","ShowFOV","FOVColor","CustomCameraFOV","CameraFOV","ESP","Names","Health","Distance","ESPColor","ESPOutline","ESPHealthBar","ESPMaxDistance","ESPTextSize","ESPVisibleOnly","Fly","FlySpeed","AutoSave","Language","BackgroundMotion"}) do allowedFlags[k]=true end
local function clean(data)
 if type(data)~="table" then return nil end
 local out={flags={},friends={}}
 if type(data.flags)=="table" then
  for k,v in pairs(data.flags) do
   if allowedFlags[k] then
    if type(v)=="boolean" or (type(v)=="number" and v==v and math.abs(v)<=100000) or (type(v)=="string" and #v<=80) then out.flags[k]=v
    elseif type(v)=="table" and type(v.color)=="string" and #v.color==6 and v.color:match("^%x+$") then out.flags[k]={color=v.color} end
   end
  end
 end
 if type(data.friends)=="table" then
  for _,id in ipairs(data.friends) do if #out.friends>=500 then break end;if type(id)=="number" and id>0 and id%1==0 then table.insert(out.friends,id) end end
 end
 return out
end
local function restore(p)
 local d=movement[p]
 movement[p]=nil
 if d and d.humanoid.Parent then d.humanoid.WalkSpeed=d.speed end
end
-- Independent server-side query volumes for deliberately tagged non-player training targets.
-- Never resize, weld to, or change physics properties on a character's original parts.
local hitboxOwner=nil
local hitboxes={}
local hitboxScale=1
local hitboxPart="HumanoidRootPart"
local folder=Instance.new("Folder")
folder.Name="WYXTrainingVolumes"
folder.Parent=workspace
local function eligible(part)
 if not part:IsA("BasePart") or not part:IsDescendantOf(workspace) or part.Name~=hitboxPart then return false end
 local ancestor=part.Parent
 while ancestor and ancestor~=workspace do
  if ancestor:IsA("Model") and Players:GetPlayerFromCharacter(ancestor) then return false end
  ancestor=ancestor.Parent
 end
 return true
end
local function restoreHitbox(part)
 local proxy=hitboxes[part]
 hitboxes[part]=nil
 if proxy then proxy:Destroy() end
end
local function clearHitboxes()
 for part in pairs(hitboxes) do restoreHitbox(part) end
 hitboxOwner=nil;hitboxScale=1
end
local function applyHitbox(part)
 if not hitboxOwner or not eligible(part) then restoreHitbox(part);return end
 local proxy=hitboxes[part]
 if not proxy then
  proxy=Instance.new("Part")
  proxy.Name="WYXTrainingQueryVolume"
  proxy.Anchored=true;proxy.CanCollide=false;proxy.CanTouch=false
  -- Explicit game queries use the volume's CFrame and Size, not its collision state.
  proxy.CanQuery=false;proxy.Transparency=1;proxy.CastShadow=false;proxy.Massless=true
  local target=Instance.new("ObjectValue");target.Name="WYXTarget";target.Value=part;target.Parent=proxy
  proxy.CFrame=part.CFrame
  proxy.Parent=folder;hitboxes[part]=proxy
  CollectionService:AddTag(proxy,"WYXTrainingQueryVolume")
 end
 local size=part.Size*hitboxScale
 proxy.Size=Vector3.new(math.min(size.X,64),math.min(size.Y,64),math.min(size.Z,64))
 proxy.CFrame=part.CFrame
end
CollectionService:GetInstanceAddedSignal("WYXHitboxTarget"):Connect(applyHitbox)
CollectionService:GetInstanceRemovedSignal("WYXHitboxTarget"):Connect(restoreHitbox)
RunService.Heartbeat:Connect(function()
 for part,proxy in pairs(hitboxes) do
  if not eligible(part) or not CollectionService:HasTag(part,"WYXHitboxTarget") then restoreHitbox(part)
  else proxy.CFrame=part.CFrame end
 end
end)
-- Server-only point query for the experience's own training hit detection.
local query=Instance.new("BindableFunction")
query.Name="WYXTrainingContainsPoint"
query.OnInvoke=function(point)
 if typeof(point)~="Vector3" then return {} end
 local matches={}
 for target,volume in pairs(hitboxes) do
  if eligible(target) and volume.Parent then
   local localPoint=volume.CFrame:PointToObjectSpace(point)
   local half=volume.Size*.5
   if math.abs(localPoint.X)<=half.X and math.abs(localPoint.Y)<=half.Y and math.abs(localPoint.Z)<=half.Z then
    table.insert(matches,target)
   end
  end
 end
 return matches
end
query.Parent=game:GetService("ServerStorage")
-- Authorized spectator/admin locomotion. Server owns creation and cleanup.
local flightInput=Instance.new("RemoteEvent")
flightInput.Name="WYXMovementInput"
local flights,clips={},{}
local function getAvatar(p)
 local char=p.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not hum or hum.Health<=0 or not root or not root:IsA("BasePart") then return end
 return char,hum,root
end
local function stopFly(p)
 local d=flights[p];flights[p]=nil
 if not d then return end
 d.velocity:Destroy();d.attachment:Destroy()
 if d.hum.Parent then d.hum.PlatformStand=d.platform;d.hum.AutoRotate=d.rotate end
 if d.root.Parent then
  d.root.AssemblyLinearVelocity=Vector3.zero
  pcall(function() d.root:SetNetworkOwnershipAuto() end)
 end
end
local function stopClip(p)
 local d=clips[p];clips[p]=nil
 if not d then return end
 for part,original in pairs(d.parts) do
  if part.Parent then part.CanCollide=original end
 end
end
local function startFly(p)
 local char,hum,root=getAvatar(p)
 if not char or root.Anchored or hum.SeatPart then return false,"Personagem indisponível ou sentado." end
 stopFly(p)
 local attachment=Instance.new("Attachment");attachment.Name="WYXFlightAttachment";attachment.Parent=root
 local velocity=Instance.new("LinearVelocity")
 velocity.Name="WYXFlightVelocity";velocity.Attachment0=attachment
 velocity.RelativeTo=Enum.ActuatorRelativeTo.World
 velocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Vector
 velocity.ForceLimitsEnabled=true
 velocity.MaxForce=math.max(10000,root.AssemblyMass*(workspace.Gravity+400)*4)
 velocity.VectorVelocity=Vector3.zero;velocity.Parent=root
 flights[p]={char=char,hum=hum,root=root,attachment=attachment,velocity=velocity,platform=hum.PlatformStand,rotate=hum.AutoRotate,last=os.clock(),inputAt=0}
 hum.PlatformStand=true;hum.AutoRotate=false
 pcall(function() root:SetNetworkOwner(nil) end)
 return true
end
local function startClip(p)
 local char,hum=getAvatar(p)
 if not char then return false,"Personagem indisponível." end
 stopClip(p)
 clips[p]={char=char,hum=hum,parts={},last=os.clock()}
 return true
end
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
flightInput.OnServerEvent:Connect(function(p,dir,speed,clipAlive)
 if not authorized(p) then stopFly(p);stopClip(p);return end
 local now=os.clock()
 local c=clips[p]
 if c and clipAlive==true then c.last=now end
 local f=flights[p]
 if not f or now-f.inputAt<1/35 then return end
 if typeof(dir)~="Vector3" or not finite(dir.X) or not finite(dir.Y) or not finite(dir.Z) or not finite(speed) then return end
 f.inputAt=now;f.last=now
 local magnitude=dir.Magnitude
 if not finite(magnitude) then return end
 f.velocity.VectorVelocity=(magnitude>1 and dir.Unit or dir)*math.clamp(speed,10,100)
end)
RunService.PreSimulation:Connect(function()
 local now=os.clock()
 for p,d in pairs(flights) do
  if p.Character~=d.char or d.hum.Health<=0 or not d.root.Parent or not d.velocity.Parent or now-d.last>3 then stopFly(p)
  elseif now-d.last>.45 then d.velocity.VectorVelocity=Vector3.zero end
 end
 for p,d in pairs(clips) do
  if p.Character~=d.char or d.hum.Health<=0 or now-d.last>3 then stopClip(p)
  else
   for _,part in ipairs(d.char:GetDescendants()) do
    if part:IsA("BasePart") and not part:FindFirstAncestorOfClass("Tool") then
     if d.parts[part]==nil then d.parts[part]=part.CanCollide end
     if part.CanCollide then part.CanCollide=false end
    end
   end
   for part,original in pairs(d.parts) do
    if not part:IsDescendantOf(d.char) then
     if part.Parent then part.CanCollide=original end
     d.parts[part]=nil
    end
   end
  end
 end
end)
flightInput.Parent=ReplicatedStorage
remote.OnServerInvoke=function(p,action,data)
 if action=="capabilities" then
  return true,{version=4,authorized=authorized(p),physicalTargets=#CollectionService:GetTagged("WYXHitboxTarget")}
 elseif action=="fly" or action=="noclip" then
  if not authorized(p) then return false,"Recurso restrito a administradores autorizados." end
  if type(data)~="boolean" then return false,"Estado inválido." end
  if action=="fly" then
   if data then return startFly(p) else stopFly(p);return true end
  else
   if data then return startClip(p) else stopClip(p);return true end
  end
 elseif action=="hitbox" then
  if not authorized(p) then return false,"Hitbox física requer autorização do servidor." end
  if data==false then if hitboxOwner==p then clearHitboxes() end;return true end
  if hitboxOwner and hitboxOwner~=p then return false,"Outro administrador controla as hitboxes." end
  local scale=type(data)=="table" and data.scale or data
  local role=type(data)=="table" and data.part or "HumanoidRootPart"
  if type(scale)~="number" or scale~=scale or math.abs(scale)==math.huge then return false,"Escala inválida" end
  if role~="Head" and role~="HumanoidRootPart" then return false,"Parte inválida" end
  local previousRole=hitboxPart
  hitboxPart=role
  local targets={}
  for _,part in ipairs(CollectionService:GetTagged("WYXHitboxTarget")) do if eligible(part) then table.insert(targets,part) end end
  if #targets==0 then hitboxPart=previousRole;return false,"Nenhum alvo de treino autorizado com essa parte." end
  for part in pairs(hitboxes) do if not eligible(part) then restoreHitbox(part) end end
  hitboxOwner=p;hitboxScale=math.clamp(scale,1,20)
  for _,part in ipairs(targets) do applyHitbox(part) end
  return true,#targets
 elseif action=="load" then
  local ok,value=pcall(function() return dataStore():GetAsync("u:"..p.UserId) end)
  if not ok then return false,"DataStore indisponível" end
  return true,clean(value) or {flags={},friends={}}
 elseif action=="save" then
  if lastSave[p] and os.clock()-lastSave[p]<4 then return false,"Aguarde antes de salvar novamente" end
  local value=clean(data)
  if not value then return false,"Configuração inválida" end
  lastSave[p]=os.clock()
  local ok=pcall(function() dataStore():UpdateAsync("u:"..p.UserId,function() return value end) end)
  if not ok then lastSave[p]=nil;return false,"DataStore indisponível" end
  return true
 elseif action=="authorized" then
  return authorized(p),"Ação restrita a desenvolvedores autorizados"
 elseif action=="movement" then
  if not authorized(p) then return false,"Movimento requer autorização" end
  if data==false then restore(p);return true end
  if type(data)~="number" or data~=data then return false,"Velocidade inválida" end
  local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
  if not hum then return false,"Personagem indisponível" end
  if not movement[p] or movement[p].humanoid~=hum then restore(p);movement[p]={humanoid=hum,speed=hum.WalkSpeed} end
  hum.WalkSpeed=math.clamp(data,8,80)
  return true
 elseif action=="teleport" then
  if not authorized(p) then return false,"Teleporte requer autorização" end
  if type(data)~="number" then return false,"Jogador inválido" end
  local other=Players:GetPlayerByUserId(data)
  local char=p.Character
  local target=other and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
  if not char or not target or other==p then return false,"Jogador indisponível" end
  char:PivotTo(target.CFrame*CFrame.new(3,0,0));return true
 elseif action=="rejoin" or action=="newServer" then
  if RunService:IsStudio() then return false,"TeleportService exige experiência publicada" end
  local options=Instance.new("TeleportOptions")
  if action=="newServer" then options.ShouldReserveServer=true end
  local ok,err=pcall(function() TeleportService:TeleportAsync(game.PlaceId,{p},options) end)
  return ok,ok and nil or tostring(err)
 end
 return false,"Ação desconhecida"
end
Players.PlayerRemoving:Connect(function(p) stopFly(p);stopClip(p);restore(p);lastSave[p]=nil;if hitboxOwner==p then clearHitboxes() end end)
remote.Parent=ReplicatedStorage
