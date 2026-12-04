
-- WYX HUB | Native UI
-- Revisao de interface, diagnostico e estabilidade visual
-- Sem integracao de codigo privado do MVSD.

local Rayfield = require(script.Parent.UI)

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