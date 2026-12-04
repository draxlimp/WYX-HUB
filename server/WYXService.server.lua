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
remote.OnServerInvoke=function(p,action,data)
 if action=="capabilities" then
  return true,{version=3,authorized=authorized(p),physicalTargets=#CollectionService:GetTagged("WYXHitboxTarget")}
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
Players.PlayerRemoving:Connect(function(p) restore(p);lastSave[p]=nil;if hitboxOwner==p then clearHitboxes() end end)
remote.Parent=ReplicatedStorage
