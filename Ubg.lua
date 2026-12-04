pcall(function()
    local setIdentity = setthreadidentity or setthreadcontext
    if type(setIdentity) == "function" then
        setIdentity(8)
    end
end)

do
    local environment = getgenv and getgenv() or _G
    local previousLibrary = environment._UBG
    if type(previousLibrary) == "table" and not previousLibrary.Unloaded then
        pcall(previousLibrary.Unload, previousLibrary)
    end
end

loadstring(game:HttpGet("https://eltonshub-loader.netlify.app/Bypass.lua"))()
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()
local ThemeManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/SaveManager.lua"))()
local Options = Library.Options
local IsMobileDevice = Library.IsMobile == true
do
    local environment = getgenv and getgenv() or _G
    environment._UBG = Library
end

local Window = Library:CreateWindow({
    Title = "Ultimate Battlegrounds",
    Footer = "By @CodeVedox_Yt | Vedant Anthwal",
    NotifySide = "Right",
    ShowCustomCursor = true,
	ShowMobileButtons = false,
    Size = IsMobileDevice
        and UDim2.fromOffset(811, 462)
        or UDim2.fromOffset(760, 520),
    CornerRadius = 15,
    Font = Enum.Font.Fantasy,
})

if IsMobileDevice then
    local mainFrame = Window.MainFrame
    mainFrame.Size = UDim2.fromOffset(811, 462)
    Library:SetDPIScale(65)

    task.defer(function()
        if not mainFrame.Parent then return end
        local viewportSize = workspace.CurrentCamera.ViewportSize
        local absoluteSize = mainFrame.AbsoluteSize
        mainFrame.Position = UDim2.fromOffset(
            math.floor((viewportSize.X - absoluteSize.X) * 0.5),
            math.floor((viewportSize.Y - absoluteSize.Y) * 0.5) - 8
        )
    end)
end

local TabPages = {
    Main = Window:AddTab("Main", "house"),
    Legit = Window:AddTab("Legit", "shield"),
    Rage = Window:AddTab("Rage", "skull"),
    Movement = Window:AddTab("Movement", "activity"),
    Farm = Window:AddTab("Farm", "list"),
    Cosmetics = Window:AddTab("Cosmetics", "palette"),
    Visual = Window:AddTab("Visual", "eye"),
    Misc = Window:AddTab("Misc", "box"),
    Settings = Window:AddTab("Settings", "settings"),
}

local Groups = {
    MainHitbox = TabPages.Main:AddGroupbox({ Side = "Left", Name = "Hitbox Settings", PopOut = false }),
    MainOther = TabPages.Main:AddGroupbox({ Side = "Right", Name = "Other Settings", PopOut = false }),
    LegitCounter = TabPages.Legit:AddGroupbox({ Side = "Left", Name = "M1s", PopOut = false }),
    LegitFinishers = TabPages.Legit:AddGroupbox({ Side = "Right", Name = "Techs", PopOut = false }),
    LegitBoneDash = TabPages.Legit:AddGroupbox({ Side = "Right", Name = "Bone Dash", PopOut = false }),
    LegitLoopDash = TabPages.Legit:AddGroupbox({ Side = "Right", Name = "Loop Dash", PopOut = false }),
    LegitDefense = TabPages.Legit:AddGroupbox({ Side = "Left", Name = "Defense", PopOut = false }),
    LegitLockOn = TabPages.Legit:AddGroupbox({ Side = "Left", Name = "Lock On", PopOut = false }),
    LegitCooldowns = TabPages.Legit:AddGroupbox({ Side = "Right", Name = "Cooldown Tracker", PopOut = false }),
    RageKillAura = TabPages.Rage:AddGroupbox({ Side = "Left", Name = "Kill Aura Settings", PopOut = false }),
    RageDamage = TabPages.Rage:AddGroupbox({ Side = "Right", Name = "Damage Multiplier Settings", PopOut = false }),
    RageGodMode = TabPages.Rage:AddGroupbox({ Side = "Left", Name = "God Mode", PopOut = false }),
    RageCombat = TabPages.Rage:AddGroupbox({ Side = "Right", Name = "Combat Exploits", PopOut = false }),
    RageLagServer = TabPages.Rage:AddGroupbox({ Side = "Left", Name = "Server Lag", PopOut = false }),
    RageFakeLag = TabPages.Rage:AddGroupbox({ Side = "Right", Name = "Fake Lag", PopOut = false }),
    RageAntiLag = TabPages.Rage:AddGroupbox({ Side = "Right", Name = "Anti Lag", PopOut = false }),
    RageWallCombo = TabPages.Rage:AddGroupbox({ Side = "Left", Name = "WallCombo", PopOut = false }),
    RageSpamAbility = TabPages.Rage:AddGroupbox({ Side = "Right", Name = "Spam Ability", PopOut = false }),
    Movement = TabPages.Movement:AddGroupbox({ Side = "Left", Name = "Movement", PopOut = false }),
    FarmPlayerTeleport = TabPages.Farm:AddGroupbox({ Side = "Left", Name = "Player Teleport", PopOut = false }),
    FarmAutoFarm = TabPages.Farm:AddGroupbox({ Side = "Right", Name = "Auto Farm", PopOut = false }),
    FarmServerHop = TabPages.Farm:AddGroupbox({ Side = "Left", Name = "Server Hop", PopOut = false }),
    CosmeticsItems = TabPages.Cosmetics:AddGroupbox({ Side = "Left", Name = "Cosmetics", PopOut = false }),
    VisualEnvironment = TabPages.Visual:AddGroupbox({ Side = "Left", Name = "Environment", PopOut = false }),
    VisualCharacter = TabPages.Visual:AddGroupbox({ Side = "Right", Name = "Character Colors", PopOut = false }),
    VisualAura = TabPages.Visual:AddGroupbox({ Side = "Left", Name = "Transform Aura", PopOut = false }),
    VisualTrails = TabPages.Visual:AddGroupbox({ Side = "Right", Name = "Trails", PopOut = false }),
    MiscGeneral = TabPages.Misc:AddGroupbox({ Side = "Left", Name = "Miscellaneous", PopOut = false }),
    MiscESP = TabPages.Misc:AddGroupbox({ Side = "Right", Name = "ESP Settings", PopOut = false }),
    Settings = TabPages.Settings:AddGroupbox({ Side = "Left", Name = "Script", PopOut = false }),
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local LocalPlayer = Players.LocalPlayer
local Folders = {
    Toggles = ReplicatedStorage:WaitForChild("Settings"):WaitForChild("Toggles"),
    Multipliers = ReplicatedStorage:WaitForChild("Settings"):WaitForChild("Multipliers"),
    Cooldowns = ReplicatedStorage:WaitForChild("Settings"):WaitForChild("Cooldowns")
}

local KillAuraConfig = {
    KillAuraEnabled = false,
    KillAuraRangeEnabled = false,
    KillAuraDistance = 67.5,
    KillAuraV2Enabled = false,
    KillAuraV2Distance = 67.5,
    TargetSelection = "Closest",
    IgnoreFriends = false,
    IgnoreDeadPlayers = true,
    KillAuraLoop = nil,
    AttackLoop = nil,
    FriendCache = {},
    KillAuraInterval = 0.1,
    TargetRefreshInterval = 0.2,
    LastTargetRefresh = 0,
    CachedTargets = {},
    CachedSelection = nil,
    CachedCharacter = nil,
    HitBuffer = {},
    RangeVisualEnabled = false,
    RangeVisualPart = nil,
    RangeVisualConnection = nil,
    RangeVisualElapsed = 0,
    RangeVisualRadius = 0,
    RangeVisualVisible = false,
    RangeVisualAttachments = {},
    RangeVisualBeams = {},
}

local RemoteCache = {
    CharactersFolder = nil,
    RemotesFolder = nil,
    AbilitiesRemote = nil,
    CombatRemote = nil,
    Core = nil,
    RemoteLibrary = nil,
    RageAutoBlockEnabled = false,
}

local GrabSpin = {
    Enabled = false,
    Speed = 1440,
    Connection = nil,
    GrabModule = nil,
    FaceModule = nil,
    ValidateModule = nil,
    FacingLocked = false,
    Target = nil,
}

local function getGrabModules()
    if GrabSpin.GrabModule and GrabSpin.FaceModule and GrabSpin.ValidateModule then
        return GrabSpin.GrabModule, GrabSpin.FaceModule, GrabSpin.ValidateModule
    end

    local ok, grab, face, validate = pcall(function()
        local core = RemoteCache.Core or require(ReplicatedStorage:WaitForChild("Core"))
        RemoteCache.Core = core
        return core.Get("Combat", "Grab"),
            core.Get("Character", "Face"),
            core.Get("Character", "Validate")
    end)
    if ok and type(grab) == "table" and type(grab.GetGrabbing) == "function"
        and type(face) == "table" and type(face.AutoRotate) == "function"
        and type(validate) == "table" and type(validate.CFrame) == "function" then
        GrabSpin.GrabModule = grab
        GrabSpin.FaceModule = face
        GrabSpin.ValidateModule = validate
        return grab, face, validate
    end
end

local function releaseGrabSpinFacing()
    if not GrabSpin.FacingLocked then return end
    GrabSpin.FacingLocked = false
    local face = GrabSpin.FaceModule
    if face then
        pcall(face.AutoRotate, "GrabSpin", true)
    end
end

local function stopGrabSpin()
    if GrabSpin.Connection then
        GrabSpin.Connection:Disconnect()
        GrabSpin.Connection = nil
    end
    releaseGrabSpinFacing()
    GrabSpin.Target = nil
end

local function startGrabSpin()
    stopGrabSpin()
    if not GrabSpin.Enabled then return end

    GrabSpin.Connection = RunService.Heartbeat:Connect(function(deltaTime)
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local grab, face, validate = getGrabModules()
        if not root or not humanoid or humanoid.Health <= 0 or not grab then
            releaseGrabSpinFacing()
            GrabSpin.Target = nil
            return
        end

        local ok, target = pcall(grab.GetGrabbing, character)
        if not ok or typeof(target) ~= "Instance" or not target:IsDescendantOf(workspace) then
            releaseGrabSpinFacing()
            GrabSpin.Target = nil
            return
        end

        GrabSpin.Target = target
        if not GrabSpin.FacingLocked then
            GrabSpin.FacingLocked = true
            face.AutoRotate("GrabSpin", false)
        end

        local angle = math.rad(GrabSpin.Speed) * math.min(deltaTime, 1 / 20)
        local spinCFrame = root.CFrame * CFrame.Angles(0, angle, 0)
        local moved = pcall(validate.CFrame, spinCFrame)
        if not moved then
            root.CFrame = spinCFrame
        end
    end)
end

task.spawn(function()

    repeat task.wait() until game:IsLoaded()
    repeat task.wait() until Window

    if Library.Unloaded then
        return
    end

    local player = game:GetService("Players").LocalPlayer
    local PlayerGui = player:WaitForChild("PlayerGui")
    local UIS = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")

    if Library.Unloaded then
        return
    end

    if PlayerGui:FindFirstChild("ControlButtonGUI") then
        PlayerGui.ControlButtonGUI:Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ControlButtonGUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.DisplayOrder = 999999999
    ScreenGui.Parent = PlayerGui
    Library.ControlButtonGui = ScreenGui

local ControlButton = Instance.new("ImageButton")
ControlButton.Name = "CodeVedoxButton"
ControlButton.Size = UDim2.new(0, 50, 0, 50)
ControlButton.Position = UDim2.new(0.10, -70, 0.22, -25)

ControlButton.BackgroundTransparency = 1
ControlButton.Image = "rbxassetid://127010512322594"
ControlButton.ImageTransparency = 0
ControlButton.ScaleType = Enum.ScaleType.Fit

ControlButton.Visible = true
ControlButton.Active = true
ControlButton.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1,0)
    corner.Parent = ControlButton

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Color3.fromRGB(70,70,70)
    stroke.Parent = ControlButton

    local isMinimized = false

    Library:GiveSignal(ControlButton.MouseButton1Down:Connect(function()
        TweenService:Create(ControlButton, TweenInfo.new(0.1), {
            Size = UDim2.new(0, 48, 0, 48)
        }):Play()
    end))

    Library:GiveSignal(ControlButton.MouseButton1Up:Connect(function()
        TweenService:Create(ControlButton, TweenInfo.new(0.1), {
            Size = UDim2.new(0, 40, 0, 40)
        }):Play()
    end))

    Library:GiveSignal(ControlButton.MouseEnter:Connect(function()
        TweenService:Create(ControlButton, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(45,45,45)
        }):Play()
    end))

    Library:GiveSignal(ControlButton.MouseLeave:Connect(function()
        TweenService:Create(ControlButton, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(35,35,35)
        }):Play()
    end))

    Library:GiveSignal(ControlButton.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        Library:Toggle(not isMinimized)
    end))

    local dragging
    local dragStart
    local startPos

    Library:GiveSignal(ControlButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPos = ControlButton.Position
        end
    end))

    Library:GiveSignal(ControlButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    Library:GiveSignal(UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then

            local delta = input.Position - dragStart

            ControlButton.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))

    Library:OnUnload(function()
        dragging = false
        if ScreenGui.Parent then
            ScreenGui:Destroy()
        end
    end)

end)

local getThreadIdentity = getthreadidentity or getthreadcontext
local setThreadIdentity = setthreadidentity or setthreadcontext

local function RunWithIdentity(identity, callback, ...)
    local originalIdentity = 8
    if type(getThreadIdentity) == "function" then
        local success, currentIdentity = pcall(getThreadIdentity)
        if success and type(currentIdentity) == "number" then
            originalIdentity = currentIdentity
        end
    end

    if type(setThreadIdentity) == "function" then
        pcall(setThreadIdentity, identity)
    end

    local results = table.pack(pcall(callback, ...))

    if type(setThreadIdentity) == "function" then
        pcall(setThreadIdentity, originalIdentity)
    end

    return table.unpack(results, 1, results.n)
end

local SharedRuntime = {
    PlayerData = {},
    PlayerOrder = {},
    PlayerConnections = {},
    SchedulerJobs = {
        Heartbeat = {},
        Render = {},
    },
    SchedulerConnections = {},
}

function SharedRuntime:RefreshCharacter(player, character)
    local data = self.PlayerData[player]
    if not data then
        data = {}
        self.PlayerData[player] = data
    end

    character = character or player.Character
    data.Character = character
    data.Humanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
    data.Root = character and character:FindFirstChild("HumanoidRootPart") or nil
    return data
end

function SharedRuntime:GetCharacterData(player)
    if not player then return nil end
    local data = self.PlayerData[player]
    local character = player.Character
    if not data or data.Character ~= character then
        data = self:RefreshCharacter(player, character)
    elseif character then
        if not data.Humanoid or data.Humanoid.Parent ~= character then
            data.Humanoid = character:FindFirstChildOfClass("Humanoid")
        end
        if not data.Root or data.Root.Parent ~= character then
            data.Root = character:FindFirstChild("HumanoidRootPart")
        end
    end
    return data
end

function SharedRuntime:BindPlayer(player)
    if self.PlayerData[player] then return end
    self.PlayerOrder[#self.PlayerOrder + 1] = player
    self:RefreshCharacter(player, player.Character)
    self.PlayerConnections[player] = player.CharacterAdded:Connect(function(character)
        self:RefreshCharacter(player, character)
    end)
end

function SharedRuntime:UnbindPlayer(player)
    local connection = self.PlayerConnections[player]
    if connection then
        connection:Disconnect()
        self.PlayerConnections[player] = nil
    end
    self.PlayerData[player] = nil
    local index = table.find(self.PlayerOrder, player)
    if index then table.remove(self.PlayerOrder, index) end
end

function SharedRuntime:ForEachPlayer(callback, includeLocalPlayer)
    for index = 1, #self.PlayerOrder do
        local player = self.PlayerOrder[index]
        if player and player.Parent and (includeLocalPlayer or player ~= LocalPlayer) then
            callback(player, self:GetCharacterData(player))
        end
    end
end

function SharedRuntime:GetCharacterHealth(data)
    local humanoid = data and data.Humanoid
    if not humanoid or not humanoid.Parent then return 0 end
    local attributeHealth = humanoid:GetAttribute("Health")
    if typeof(attributeHealth) == "number" then
        return attributeHealth
    end
    return humanoid.Health
end

function SharedRuntime:ForEachAliveTarget(callback, originRoot, maxDistance)
    local originPosition = originRoot and originRoot.Position
    local distanceLimit = tonumber(maxDistance) or math.huge

    for index = 1, #self.PlayerOrder do
        local player = self.PlayerOrder[index]
        if player and player ~= LocalPlayer and player.Parent then
            local data = self:GetCharacterData(player)
            local root = data and data.Root
            local health = self:GetCharacterHealth(data)
            if data and data.Character and root and health > 0 then
                local distance = originPosition
                    and (root.Position - originPosition).Magnitude
                    or 0
                if distance <= distanceLimit then
                    callback(player, data, distance, health)
                end
            end
        end
    end
end

function SharedRuntime:GetPlayerByName(name)
    for index = 1, #self.PlayerOrder do
        local player = self.PlayerOrder[index]
        if player and player.Parent and player.Name == name then
            return player
        end
    end
end

function SharedRuntime:_DisconnectSchedulerIfIdle(mode)
    if next(self.SchedulerJobs[mode]) ~= nil then return end
    local connection = self.SchedulerConnections[mode]
    if connection then
        connection:Disconnect()
        self.SchedulerConnections[mode] = nil
    end
end

function SharedRuntime:_EnsureScheduler(mode)
    if self.SchedulerConnections[mode] then return end
    local signal = mode == "Render" and RunService.RenderStepped or RunService.Heartbeat
    self.SchedulerConnections[mode] = signal:Connect(function(deltaTime)
        for _, job in pairs(self.SchedulerJobs[mode]) do
            job.Elapsed = job.Elapsed + deltaTime
            if job.Interval <= 0 or job.Elapsed >= job.Interval then
                local elapsed = job.Elapsed
                job.Elapsed = 0
                pcall(job.Callback, elapsed)
            end
        end
    end)
end

function SharedRuntime:AddJob(name, mode, interval, callback)
    mode = mode == "Render" and "Render" or "Heartbeat"
    self.SchedulerJobs[mode][name] = {
        Interval = math.max(tonumber(interval) or 0, 0),
        Elapsed = 0,
        Callback = callback,
    }
    self:_EnsureScheduler(mode)
end

function SharedRuntime:RemoveJob(name, mode)
    mode = mode == "Render" and "Render" or "Heartbeat"
    self.SchedulerJobs[mode][name] = nil
    self:_DisconnectSchedulerIfIdle(mode)
end

do
    local environment = getgenv and getgenv() or _G
    local broker = environment.__CFrameValidationBroker
    if type(broker) ~= "table" then
        broker = {
            Installed = false,
            Consumers = {},
            ConsumerOrder = {},
        }
        environment.__CFrameValidationBroker = broker
    end
    broker.Consumers = broker.Consumers or {}
    broker.ConsumerOrder = broker.ConsumerOrder or {}
    table.clear(broker.Consumers)
    table.clear(broker.ConsumerOrder)
    SharedRuntime.ValidateBroker = broker
end

function SharedRuntime:EnsureValidateHook(core)
    local broker = self.ValidateBroker
    if broker.Installed then return true end
    if type(hookfunction) ~= "function" or type(core) ~= "table" then return false end

    local success, validate = RunWithIdentity(8, function()
        return core.Get("Character", "Validate")
    end)
    local target = success and validate and validate.CFrame
    if type(target) ~= "function" then return false end

    local original
    local protectedReplacement = function(cframe, ...)
        if typeof(cframe) == "CFrame" then
            for index = 1, #broker.ConsumerOrder do
                local consumer = broker.Consumers[broker.ConsumerOrder[index]]
                if consumer then
                    local transformed, result = pcall(consumer, cframe)
                    if transformed and typeof(result) == "CFrame" then
                        cframe = result
                    end
                end
            end
        end
        return original(cframe, ...)
    end
    local replacement = function(cframe, ...)
        return protectedReplacement(cframe, ...)
    end
    if type(newcclosure) == "function" then
        replacement = newcclosure(replacement)
    end

    local hooked, previous = pcall(hookfunction, target, replacement)
    if not hooked or type(previous) ~= "function" then return false end
    original = previous
    broker.Target = target
    broker.Original = previous
    broker.Installed = true
    return true
end

function SharedRuntime:SetValidateConsumer(name, callback)
    local broker = self.ValidateBroker
    if broker.Consumers[name] == nil then
        broker.ConsumerOrder[#broker.ConsumerOrder + 1] = name
    end
    broker.Consumers[name] = callback
end

function SharedRuntime:RemoveValidateConsumer(name)
    local broker = self.ValidateBroker
    broker.Consumers[name] = nil
    for index = #broker.ConsumerOrder, 1, -1 do
        if broker.ConsumerOrder[index] == name then
            table.remove(broker.ConsumerOrder, index)
        end
    end
end

function SharedRuntime:Destroy()
    for mode, jobs in pairs(self.SchedulerJobs) do
        table.clear(jobs)
        local connection = self.SchedulerConnections[mode]
        if connection then connection:Disconnect() end
        self.SchedulerConnections[mode] = nil
    end
    for player in pairs(self.PlayerData) do
        self:UnbindPlayer(player)
    end
    table.clear(self.ValidateBroker.Consumers)
    table.clear(self.ValidateBroker.ConsumerOrder)
end

for _, player in ipairs(Players:GetPlayers()) do
    SharedRuntime:BindPlayer(player)
end
SharedRuntime.PlayerAddedConnection = Players.PlayerAdded:Connect(function(player)
    SharedRuntime:BindPlayer(player)
end)
SharedRuntime.PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
    SharedRuntime:UnbindPlayer(player)
end)

Library:OnUnload(function()
    if SharedRuntime.PlayerAddedConnection then SharedRuntime.PlayerAddedConnection:Disconnect() end
    if SharedRuntime.PlayerRemovingConnection then SharedRuntime.PlayerRemovingConnection:Disconnect() end
    SharedRuntime:Destroy()
end)

local function InitializeRemoteCache()
    task.spawn(function()
        RemoteCache.CharactersFolder = ReplicatedStorage:WaitForChild("Characters")
        RemoteCache.RemotesFolder = ReplicatedStorage:WaitForChild("Remotes")
        RemoteCache.AbilitiesRemote = RemoteCache.RemotesFolder:WaitForChild("Abilities"):WaitForChild("Ability")
        RemoteCache.CombatRemote = RemoteCache.RemotesFolder:WaitForChild("Combat"):WaitForChild("Action")
        local coreModule = ReplicatedStorage:WaitForChild("Core")
        local success, core = pcall(require, coreModule)
        if success and type(core) == "table" then
            RemoteCache.Core = core
            local remoteSuccess, remoteLibrary = pcall(core.Library, "Remote")
            if remoteSuccess and type(remoteLibrary) == "table" then
                RemoteCache.RemoteLibrary = remoteLibrary
            end
        end
    end)
end

InitializeRemoteCache()

do
    local runtime = {
        Enabled = false,
        Connection = nil,
        LastPunch = 0,
        Generation = 0,
        Debounce = 0.12,
        PunchCount = 1,
        PunchInterval = 0.24,
        Busy = false,
    }

    function runtime:ContainsLocalCharacter(blockedCharacters)
        local character = LocalPlayer.Character
        if type(blockedCharacters) ~= "table" or not character then
            return false
        end

        for _, blockedCharacter in pairs(blockedCharacters) do
            if blockedCharacter == character then
                return true
            end
        end

        return false
    end

    function runtime:Punch(core, generation)
        if not self.Enabled or self.Generation ~= generation then
            self.Busy = false
            return
        end

        RunWithIdentity(8, function()
            local input = core.Library("Input")
            if not input or type(input.KeyDownInput) ~= "function" then return end

            local character = LocalPlayer.Character
            local wasBlocking = _G.Block == true
                or _G.BlockActive == true
                or character and (
                    character:GetAttribute("LocalBlock") == true
                    or character:GetAttribute("Block") == true
                )

            if wasBlocking and type(input.KeyUpInput) == "function" then
                input.KeyUpInput("Block")

                local timeout = os.clock() + 0.15
                repeat
                    task.wait()
                until not runtime.Enabled
                    or runtime.Generation ~= generation
                    or _G.BlockActive ~= true
                    or os.clock() >= timeout
            end

            if not runtime.Enabled or runtime.Generation ~= generation then return end

            local punchCount = runtime.PunchCount
            for punchIndex = 1, punchCount do
                if not runtime.Enabled or runtime.Generation ~= generation then return end

                input.KeyDownInput("Melee")
                if type(input.KeyUpInput) == "function" then
                    task.wait(0.03)
                    input.KeyUpInput("Melee")
                end

                if punchIndex < punchCount then
                    task.wait(runtime.PunchInterval)
                end
            end

        end)

        self.Busy = false
    end

    function runtime:Start()
        if self.Connection then return end

        self.Enabled = true
        self.Generation = self.Generation + 1
        self.LastPunch = 0
        self.Busy = false

        local success, core = RunWithIdentity(8, function()
            return RemoteCache.Core or require(ReplicatedStorage:WaitForChild("Core"))
        end)
        if not success or type(core) ~= "table" then
            self.Enabled = false
            return
        end

        RemoteCache.Core = RemoteCache.Core or core

        local signalSuccess, actionSignal = pcall(function()
            return core.Library("Remote").Get("Action")
        end)
        if not signalSuccess or not actionSignal then
            self.Enabled = false
            return
        end

        self.Connection = actionSignal:Connect(function(...)
            if not runtime.Enabled then return end

            local data = select(5, ...)
            if type(data) ~= "table"
                or not runtime:ContainsLocalCharacter(data.BlockedCharacters) then
                return
            end

            if runtime.Busy then return end

            local now = os.clock()
            if now - runtime.LastPunch < runtime.Debounce then return end
            runtime.LastPunch = now
            runtime.Busy = true

            local generation = runtime.Generation
            task.defer(runtime.Punch, runtime, core, generation)
        end)
    end

    function runtime:Stop()
        self.Enabled = false
        self.Generation = self.Generation + 1
        self.Busy = false
        if self.Connection then
            self.Connection:Disconnect()
            self.Connection = nil
        end
    end

    Groups.LegitCounter:AddToggle("BlockCounterToggle", {
        Text = "M1 Punish",
        Default = false,
        Callback = function(value)
            if value then
                runtime:Start()
            else
                runtime:Stop()
            end
        end,
    }):AddKeyPicker("BlockCounterKeybind", {
        Text = "M1 Punish Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Groups.LegitCounter:AddDropdown("BlockCounterPunchCount", {
        Text = "M1s",
        Values = { "1", "2", "3", "4" },
        Multi = false,
        Default = 1,
        Callback = function(value)
            runtime.PunchCount = tonumber(value) or 1
        end,
    })

    Library:OnUnload(function()
        runtime:Stop()
    end)
end

do
    local runtime = {
        Enabled = false,
        AnimationConnection = nil,
        CharacterConnection = nil,
        Input = nil,
        Move = nil,
        Busy = false,
        Mode = nil,
        FinisherOnHitOnly = false,
        FinisherPending = false,
        FinisherGateGeneration = 0,
        OriginalKeyDownInput = nil,
        WrappedKeyDownInput = nil,
        DownslamToggle = nil,
        UppercutToggle = nil,
        UpdatingToggles = false,
        Generation = 0,
        LastTrigger = 0,
        TriggerDebounce = 0.35,
        Core = nil,
        HitModule = nil,
        MeleeEvents = nil,
    }
    local thirdPunchAnimations = {
        ["15264726664"] = true,
        ["16348999613"] = true,
        ["17236202520"] = true,
        ["17358465981"] = true,
        ["19001388467"] = true,
        ["121652485274014"] = true,
        ["127332468407749"] = true,
        ["139181088940711"] = true,
    }
    local finisherAnimations = {
        ["15264728589"] = true,
        ["16349001071"] = true,
        ["17236207711"] = true,
        ["17358467074"] = true,
        ["19001389751"] = true,
        ["120985360461565"] = true,
        ["96297927444888"] = true,
        ["15149724716"] = true,
        ["16672913300"] = true,
        ["15367882043"] = true,
        ["16458244045"] = true,
        ["15027653191"] = true,
    }

    function runtime:GetAnimationId(track)
        local animation = track and track.Animation
        local animationId = animation and animation.AnimationId
        return type(animationId) == "string"
            and string.match(animationId, "%d+$")
            or nil
    end

    function runtime:IsThirdPunch(track)
        local numericId = self:GetAnimationId(track)
        return numericId ~= nil and thirdPunchAnimations[numericId] == true
    end

    function runtime:IsFinisher(track)
        local numericId = self:GetAnimationId(track)
        return numericId ~= nil and finisherAnimations[numericId] == true
    end

    function runtime:ReleaseInputs(input)
        if not input or type(input.KeyUpInput) ~= "function" then return end
        pcall(input.KeyUpInput, "Melee")
        pcall(input.KeyUpInput, "Jump")
    end

    function runtime:HasFinisherTarget(mode)
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not character or not humanoid or humanoid.Health <= 0 then
            return false
        end

        local hitModule = self.HitModule
        local events = self.MeleeEvents
        if not hitModule or type(hitModule.Box) ~= "function" or type(events) ~= "table" then
            return true
        end

        local eventNames
        if mode == "Downslam" then
            eventNames = { "SlamDown" }
        elseif mode == "Uppercut" then
            eventNames = { "Uppercut" }
        elseif humanoid:GetState() == Enum.HumanoidStateType.Freefall then
            eventNames = { "SlamDown", "Uppercut" }
        else
            eventNames = { "PunchKnockback" }
        end

        for _, eventName in ipairs(eventNames) do
            local event = events[eventName]
            local hit = event and event.Hit
            if type(hit) == "table" then
                local hitSettings = table.clone(hit)
                hitSettings.Reattempt = nil

                local success, bestTarget, hitCharacters = pcall(
                    hitModule.Box,
                    nil,
                    character,
                    hitSettings
                )
                if not success then
                    return true
                end
                if bestTarget or type(hitCharacters) == "table" and #hitCharacters > 0 then
                    return true
                end
            end
        end
        return false
    end

    function runtime:ClearFinisherGate()
        self.FinisherPending = false
        self.FinisherGateGeneration = self.FinisherGateGeneration + 1
    end

    function runtime:InstallInputGate()
        local input = self.Input
        if not input or self.WrappedKeyDownInput then
            return
        end

        local original = input.KeyDownInput
        if type(original) ~= "function" then
            return
        end

        self.OriginalKeyDownInput = original
        self.WrappedKeyDownInput = function(key, ...)
            local keyName = type(key) == "string"
                and key
                or typeof(key) == "InputObject" and key.KeyCode.Name

            if keyName == "Melee"
                and runtime.FinisherOnHitOnly
                and runtime.FinisherPending
                and not runtime:HasFinisherTarget(runtime.Mode) then
                return
            end

            return original(key, ...)
        end
        input.KeyDownInput = self.WrappedKeyDownInput
    end

    function runtime:RestoreInputGate()
        local input = self.Input
        if input and self.OriginalKeyDownInput
            and input.KeyDownInput == self.WrappedKeyDownInput then
            input.KeyDownInput = self.OriginalKeyDownInput
        end
        self.OriginalKeyDownInput = nil
        self.WrappedKeyDownInput = nil
    end

    function runtime:ArmFinisherGate()
        self:ClearFinisherGate()
        self.FinisherPending = true
        self.FinisherGateGeneration = self.FinisherGateGeneration + 1
        local generation = self.FinisherGateGeneration

        if self.Input and type(self.Input.KeyUpInput) == "function" then
            pcall(self.Input.KeyUpInput, "Melee")
        end

        task.delay(1.25, function()
            if runtime.FinisherGateGeneration == generation then
                runtime:ClearFinisherGate()
            end
        end)
    end

    function runtime:Trigger()
        if not self.Enabled or self.Busy or not self.Mode then return end

        local now = os.clock()
        if now - self.LastTrigger < self.TriggerDebounce then return end

        self.LastTrigger = now
        self.Busy = true
        local generation = self.Generation
        local mode = self.Mode
        task.defer(self.Perform, self, generation, mode)
    end

    function runtime:BindCharacter(character)
        if self.AnimationConnection then
            self.AnimationConnection:Disconnect()
            self.AnimationConnection = nil
        end
        if not self.Enabled or not character then return end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 5)
        if not humanoid then return end

        self.AnimationConnection = humanoid.AnimationPlayed:Connect(function(track)
            if not runtime.Enabled then return end

            if runtime:IsThirdPunch(track) then
                if runtime.FinisherOnHitOnly then
                    runtime:ArmFinisherGate()
                end
                if runtime.Mode then
                    runtime:Trigger()
                end
            elseif runtime.FinisherPending and runtime:IsFinisher(track) then
                runtime:ClearFinisherGate()
            end
        end)
    end

    function runtime:Perform(generation, mode)
        local input = self.Input
        if not self.Enabled or self.Generation ~= generation
            or self.Mode ~= mode
            or not input or type(input.KeyDownInput) ~= "function" then
            self.Busy = false
            return
        end

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            self.Busy = false
            return
        end

        if mode == "Uppercut" then
            if self.FinisherOnHitOnly and not self:HasFinisherTarget(mode) then
                self.Busy = false
                return
            end
            input.KeyDownInput("Jump")
            input.KeyDownInput("Melee")
            task.wait(0.05)
            self:ReleaseInputs(input)
            self.Busy = false
            return
        end

        local move = self.Move
        if move and type(move.SetJumpOverride) == "function" then
            RunWithIdentity(8, move.SetJumpOverride, "Melee", nil)
        end

        input.KeyDownInput("Jump")
        local jumpStarted = os.clock()
        local deadline = jumpStarted + 0.4

        repeat
            RunService.Heartbeat:Wait()
        until not self.Enabled
            or self.Generation ~= generation
            or self.Mode ~= mode
            or humanoid.Parent == nil
            or humanoid.Health <= 0
            or (
                os.clock() - jumpStarted > 0.075
                and humanoid:GetState() == Enum.HumanoidStateType.Freefall
            )
            or os.clock() >= deadline

        local canSlam = self.Enabled
            and self.Generation == generation
            and self.Mode == mode
            and humanoid.Parent ~= nil
            and humanoid.Health > 0
            and os.clock() - jumpStarted > 0.075
            and humanoid:GetState() == Enum.HumanoidStateType.Freefall

        if canSlam and (
            not self.FinisherOnHitOnly
            or self:HasFinisherTarget(mode)
        ) then
            input.KeyDownInput("Melee")
            task.wait(0.05)
        end

        self:ReleaseInputs(input)
        self.Busy = false
    end

    function runtime:Start()
        if self.CharacterConnection then return end

        self.Enabled = true
        self.Generation = self.Generation + 1
        self.Busy = false
        self.LastTrigger = 0

        local success, core = RunWithIdentity(8, function()
            return RemoteCache.Core or require(ReplicatedStorage:WaitForChild("Core"))
        end)
        if not success or type(core) ~= "table" then
            self.Enabled = false
            return
        end

        RemoteCache.Core = RemoteCache.Core or core
        self.Core = core

        local hitSuccess, hitModule = pcall(core.Get, "Combat", "Hit")
        self.HitModule = hitSuccess and hitModule or nil

        local meleeSuccess, meleeShared = pcall(core.Shared, "Melee")
        self.MeleeEvents = meleeSuccess
            and type(meleeShared) == "table"
            and meleeShared.Events
            or nil

        local inputSuccess, input = pcall(core.Library, "Input")
        if not inputSuccess or type(input) ~= "table" then
            self.Enabled = false
            return
        end

        self.Input = input
        if self.FinisherOnHitOnly then
            self:InstallInputGate()
        end
        local moveSuccess, move = RunWithIdentity(8, function()
            return core.Get("Character", "Move")
        end)
        self.Move = moveSuccess and move or nil
        self:BindCharacter(LocalPlayer.Character)
        self.CharacterConnection = LocalPlayer.CharacterAdded:Connect(function(character)
            runtime:BindCharacter(character)
        end)
    end

    function runtime:Stop()
        self.Enabled = false
        self.Generation = self.Generation + 1
        self.Busy = false
        self:ClearFinisherGate()

        if self.AnimationConnection then
            self.AnimationConnection:Disconnect()
            self.AnimationConnection = nil
        end
        if self.CharacterConnection then
            self.CharacterConnection:Disconnect()
            self.CharacterConnection = nil
        end

        if self.Input then
            self:RestoreInputGate()
            RunWithIdentity(8, self.ReleaseInputs, self, self.Input)
            self.Input = nil
        end
        self.Move = nil
        self.Core = nil
        self.HitModule = nil
        self.MeleeEvents = nil

    end

    function runtime:SetMode(mode, enabled)
        if self.UpdatingToggles then return end

        if enabled then
            if self.Mode ~= mode then
                self.Generation = self.Generation + 1
                self.Busy = false
                if self.Input then
                    self:ReleaseInputs(self.Input)
                end
            end

            self.Mode = mode
            self.Enabled = true

            local otherToggle = mode == "Downslam"
                and self.UppercutToggle
                or self.DownslamToggle
            if otherToggle and otherToggle.Value then
                local expectedMode = mode
                task.defer(function()
                    if runtime.Mode ~= expectedMode or not otherToggle.Value then
                        return
                    end

                    runtime.UpdatingToggles = true
                    local success = RunWithIdentity(
                        8,
                        otherToggle.SetValue,
                        otherToggle,
                        false
                    )
                    runtime.UpdatingToggles = false

                    if not success then
                        otherToggle.Value = false
                    end
                end)
            end

            self:Start()
        elseif self.Mode == mode then
            self.Mode = nil
            if not self.FinisherOnHitOnly then
                self:Stop()
            end
        end
    end

    function runtime:SetFinisherOnHitOnly(enabled)
        self.FinisherOnHitOnly = enabled
        if enabled then
            self.Enabled = true
            self:Start()
            self:InstallInputGate()
        else
            self:ClearFinisherGate()
            self:RestoreInputGate()
            if not self.Mode then
                self:Stop()
            end
        end
    end

    Groups.LegitFinishers:AddToggle("FinisherOnHitOnlyToggle", {
        Text = "Hit Check",
        Default = false,
        Callback = function(value)
            runtime:SetFinisherOnHitOnly(value)
        end,
    }):AddKeyPicker("HitCheckKeybind", {
        Text = "Hit Check Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    runtime.DownslamToggle = Groups.LegitFinishers:AddToggle("AutoDownslamToggle", {
        Text = "Auto Downslam",
        Default = false,
        Callback = function(value)
            runtime:SetMode("Downslam", value)
        end,
    })

    runtime.DownslamToggle:AddKeyPicker("AutoDownslamKeybind", {
        Text = "Auto Downslam Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    runtime.UppercutToggle = Groups.LegitFinishers:AddToggle("AutoUppercutToggle", {
        Text = "Auto Uppercut",
        Default = false,
        Callback = function(value)
            runtime:SetMode("Uppercut", value)
        end,
    })

    runtime.UppercutToggle:AddKeyPicker("AutoUppercutKeybind", {
        Text = "Auto Uppercut Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Library:OnUnload(function()
        runtime:Stop()
    end)
end

do
    local runtime = {
        Enabled = false,
        TrackLocal = true,
        TrackOthers = true,
        ShowReady = false,
        DisplayMode = "ESP",
        TextSize = 14,
        UpdateInterval = 1 / 30,
        Accumulator = 0,
        Players = {},
        Connections = {},
        AbilityConnection = nil,
        ClearConnection = nil,
        ListText = nil,
        ListBackground = nil,
        ListBorder = nil,
        RemoteLibrary = nil,
        RemoteRetryAt = 0,
    }

    local function disconnect(connection)
        if connection and connection.Connected then
            connection:Disconnect()
        end
    end

    local function removeDrawing(drawing)
        if drawing then
            drawing.Visible = false
            pcall(drawing.Remove, drawing)
        end
    end

    local function createText(centered)
        local text = Drawing.new("Text")
        text.Center = centered
        text.Font = 2
        text.Size = 14
        text.Color = Color3.fromRGB(245, 245, 245)
        text.Outline = true
        text.OutlineColor = Color3.new(0, 0, 0)
        text.ZIndex = 3
        text.Visible = false
        return text
    end

    local function createSquare(filled)
        local square = Drawing.new("Square")
        square.Filled = filled
        square.Color = filled
            and Color3.fromRGB(12, 14, 18)
            or Color3.fromRGB(105, 115, 135)
        square.Transparency = filled and 0.82 or 0.95
        square.Thickness = 1
        square.ZIndex = filled and 1 or 2
        square.Visible = false
        return square
    end

    local function createDisplay()
        return createText(false), createSquare(true), createSquare(false)
    end

    local function hideDisplay(data)
        data.Text.Visible = false
        data.Background.Visible = false
        data.Border.Visible = false
    end

    function runtime:IsTracked(player)
        return player == LocalPlayer and self.TrackLocal
            or player ~= LocalPlayer and self.TrackOthers
    end

    function runtime:SetDisplaySize(value)
        self.TextSize = value
    end

    function runtime:GetAbilityFolder(player)
        local data = player:FindFirstChild("Data")
        local characterValue = data and data:FindFirstChild("Character")
        local characterName = characterValue and characterValue.Value
        local characterFolder = characterName
            and ReplicatedStorage:FindFirstChild("Characters")
            and ReplicatedStorage.Characters:FindFirstChild(characterName)
        if not characterFolder then
            return nil
        end

        local info = player:FindFirstChild("Info")
        local transform = info and info:FindFirstChild("Transform")
        local folderName = transform and transform.Value and "Ultimates" or "Abilities"
        return characterFolder:FindFirstChild(folderName)
    end

    function runtime:GetAbilityModules(player)
        local folder = self:GetAbilityFolder(player)
        local modules = {}
        if not folder then
            return modules
        end

        for _, child in ipairs(folder:GetChildren()) do
            local slot = tonumber(child.Name)
            if slot and slot >= 1 and slot <= 4 then
                modules[slot] = child
            end
        end
        return modules
    end

    function runtime:ResolveAbilityModule(player, abilityName)
        local folder = self:GetAbilityFolder(player)
        if not folder then
            return nil
        end
        return folder:FindFirstChild(tostring(abilityName))
    end

    function runtime:GetAbilityInfo(module)
        if typeof(module) ~= "Instance" then
            return nil
        end

        local characters = ReplicatedStorage:FindFirstChild("Characters")
        if not characters or not module:IsDescendantOf(characters) then
            return nil
        end

        local current = module
        local slot
        local cooldown
        local displayName
        while current and current ~= characters do
            cooldown = cooldown or tonumber(current:GetAttribute("Cooldown"))
            displayName = displayName or current:GetAttribute("Name")

            local parent = current.Parent
            if parent and (parent.Name == "Abilities" or parent.Name == "Ultimates") then
                slot = tonumber(current.Name)
                break
            end
            current = parent
        end

        if not slot or slot < 1 or slot > 4 or not cooldown or cooldown <= 0 then
            return nil
        end
        return slot, cooldown, tostring(displayName or module.Name)
    end

    function runtime:TrackAbility(player, module)
        local playerData = self.Players[player]
        if not playerData then
            return
        end

        local slot, cooldown, displayName = self:GetAbilityInfo(module)
        if not slot then
            return
        end

        local now = os.clock()
        local previous = playerData.Cooldowns[slot]
        if previous and now - previous.StartedAt < 0.2 then
            return
        end

        local multiplierValue = Folders.Cooldowns:FindFirstChild("Ability")
        local multiplier = multiplierValue and tonumber(multiplierValue.Value) or 100
        playerData.Cooldowns[slot] = {
            StartedAt = now,
            EndsAt = now + cooldown * math.max(multiplier, 0) / 100,
            Name = displayName,
        }
    end

    function runtime:ClearCooldowns(player, module)
        local data = self.Players[player]
        if not data then
            return
        end

        local slot = module and self:GetAbilityInfo(module)
        if slot then
            data.Cooldowns[slot] = nil
        else
            table.clear(data.Cooldowns)
        end
    end

    function runtime:BindCharacter(player, character)
        local data = self.Players[player]
        if not data then
            return
        end

        disconnect(data.AbilityAttributeConnection)
        data.AbilityAttributeConnection = nil
        data.Character = character
        table.clear(data.Cooldowns)

        if not character then
            return
        end

        local function onAbilityChanged()
            local abilityName = character:GetAttribute("Ability")
            if abilityName == nil then
                return
            end

            local module = runtime:ResolveAbilityModule(player, abilityName)
            if module then
                runtime:TrackAbility(player, module)
            end
        end

        data.AbilityAttributeConnection = character
            :GetAttributeChangedSignal("Ability")
            :Connect(onAbilityChanged)
        onAbilityChanged()
    end

    function runtime:AddPlayer(player)
        if self.Players[player] then
            return
        end

        local text, background, border = createDisplay()
        local data = {
            Character = nil,
            Cooldowns = {},
            Text = text,
            Background = background,
            Border = border,
            CharacterAddedConnection = nil,
            AbilityAttributeConnection = nil,
        }
        self.Players[player] = data
        data.CharacterAddedConnection = player.CharacterAdded:Connect(function(character)
            runtime:BindCharacter(player, character)
        end)
        self:BindCharacter(player, player.Character)
    end

    function runtime:RemovePlayer(player)
        local data = self.Players[player]
        if not data then
            return
        end

        disconnect(data.CharacterAddedConnection)
        disconnect(data.AbilityAttributeConnection)
        removeDrawing(data.Text)
        removeDrawing(data.Background)
        removeDrawing(data.Border)
        self.Players[player] = nil
    end

    function runtime:BuildStatus(player, data, now)
        local modules = self.ShowReady and self:GetAbilityModules(player) or nil
        local lines = { player.DisplayName }
        local hasActiveCooldown = false

        for slot = 1, 4 do
            local cooldown = data.Cooldowns[slot]
            local remaining = cooldown and cooldown.EndsAt - now or 0
            if remaining > 0 then
                hasActiveCooldown = true
                lines[#lines + 1] = string.format(
                    "[%d] %s - %.1fs",
                    slot,
                    cooldown.Name,
                    remaining
                )
            else
                data.Cooldowns[slot] = nil
                local module = modules and modules[slot]
                if module then
                    lines[#lines + 1] = string.format(
                        "[%d] %s - READY",
                        slot,
                        tostring(module:GetAttribute("Name") or module.Name)
                    )
                end
            end
        end

        if #lines == 1 then
            return nil, false, nil
        end
        local status = table.concat(lines, "\n")
        return status, hasActiveCooldown, status
    end

    function runtime:Update(deltaTime)
        self.Accumulator = self.Accumulator + deltaTime
        if self.Accumulator < self.UpdateInterval then
            return
        end
        self.Accumulator = 0

        local camera = workspace.CurrentCamera
        if not camera then
            return
        end

        local now = os.clock()
        local showESP = self.DisplayMode == "ESP" or self.DisplayMode == "Both"
        local showList = self.DisplayMode == "List" or self.DisplayMode == "Both"
        local listLines = {}
        local listEntryCount = 0

        if (not self.AbilityConnection or not self.ClearConnection)
            and now >= self.RemoteRetryAt then
            self.RemoteRetryAt = now + 1
            self:ConnectRemoteSignals()
        end

        for player, data in pairs(self.Players) do
            if player.Parent then
                local status, active, detailedStatus
                if self:IsTracked(player) then
                    status, active, detailedStatus = self:BuildStatus(player, data, now)
                end

                if detailedStatus and showList and listEntryCount < 8 then
                    listEntryCount = listEntryCount + 1
                    listLines[#listLines + 1] = detailedStatus
                end

                local text = data.Text
                if status and showESP then
                    local characterData = SharedRuntime:GetCharacterData(player)
                    local root = characterData and characterData.Root
                    if root then
                        local rootPosition, onScreen = camera:WorldToViewportPoint(root.Position)
                        local feetPosition = camera:WorldToViewportPoint(
                            root.Position - Vector3.new(0, 3, 0)
                        )

                        if onScreen and rootPosition.Z > 0 then
                            local userScale = self.TextSize / 14
                            local finalScale = userScale
                            local padding = math.max(2, 6 * finalScale)

                            text.Text = status
                            text.Size = math.max(6, 14 * finalScale)
                            text.Color = active
                                and Color3.fromRGB(255, 205, 80)
                                or Color3.fromRGB(110, 235, 155)
                            text.Position = Vector2.new(
                                rootPosition.X - text.TextBounds.X * 0.5,
                                feetPosition.Y + padding
                            )
                            text.Visible = true

                            local panelPosition = Vector2.new(
                                text.Position.X - padding,
                                text.Position.Y - padding
                            )
                            local panelSize = Vector2.new(
                                text.TextBounds.X + padding * 2,
                                text.TextBounds.Y + padding * 2
                            )
                            data.Background.Position = panelPosition
                            data.Background.Size = panelSize
                            data.Background.Visible = true
                            data.Border.Position = panelPosition
                            data.Border.Size = panelSize
                            data.Border.Visible = true
                        else
                            hideDisplay(data)
                        end
                    else
                        hideDisplay(data)
                    end
                else
                    hideDisplay(data)
                end
            end
        end

        if showList and #listLines > 0 and self.ListText then
            local text = self.ListText
            text.Text = table.concat(listLines, "\n\n")
            text.Size = self.TextSize
            text.Position = Vector2.new(
                camera.ViewportSize.X - text.TextBounds.X - 20,
                100
            )
            text.Visible = true

            local panelPosition = text.Position - Vector2.new(8, 6)
            local panelSize = text.TextBounds + Vector2.new(16, 12)
            self.ListBackground.Position = panelPosition
            self.ListBackground.Size = panelSize
            self.ListBackground.Visible = true
            self.ListBorder.Position = panelPosition
            self.ListBorder.Size = panelSize
            self.ListBorder.Visible = true
        elseif self.ListText then
            self.ListText.Visible = false
            self.ListBackground.Visible = false
            self.ListBorder.Visible = false
        end
    end

    function runtime:ConnectRemoteSignals()
        if self.AbilityConnection and self.ClearConnection then
            return
        end

        local core = RemoteCache.Core
        local remoteLibrary = RemoteCache.RemoteLibrary
        if core and not remoteLibrary then
            local success, result = pcall(core.Library, "Remote")
            if success and result then
                remoteLibrary = result
                RemoteCache.RemoteLibrary = result
            end
        end
        if not remoteLibrary or type(remoteLibrary.Get) ~= "function" then
            return
        end
        self.RemoteLibrary = remoteLibrary

        if not self.AbilityConnection then
            local success, signal = pcall(remoteLibrary.Get, "Ability")
            if success and signal then
                local connected, connection = pcall(function()
                    return signal:Connect(function(character, module)
                        local player = typeof(character) == "Instance"
                            and Players:GetPlayerFromCharacter(character)
                        if player and typeof(module) == "Instance" then
                            runtime:TrackAbility(player, module)
                        end
                    end)
                end)
                if connected then
                    self.AbilityConnection = connection
                end
            end
        end

        if not self.ClearConnection then
            local success, signal = pcall(remoteLibrary.Get, "ClearCooldowns")
            if success and signal then
                local connected, connection = pcall(function()
                    return signal:Connect(function(module)
                        runtime:ClearCooldowns(LocalPlayer, module)
                    end)
                end)
                if connected then
                    self.ClearConnection = connection
                end
            end
        end
    end

    function runtime:Start()
        if self.Enabled then return end
        self.Enabled = true
        self.Accumulator = 0
        self.RemoteRetryAt = 0
        local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

        if playerGui then
            for _, child in ipairs(playerGui:GetChildren()) do
                if child.Name == "AbilityCooldownTrackerGUI"
                    or child.Name == "AbilityCooldownESP" then
                    child:Destroy()
                end
            end
        end

        self.ListText = createText(false)
        self.ListBackground = createSquare(true)
        self.ListBorder = createSquare(false)

        for _, player in ipairs(Players:GetPlayers()) do
            self:AddPlayer(player)
        end
        self.Connections.PlayerAdded = Players.PlayerAdded:Connect(function(player)
            runtime:AddPlayer(player)
        end)
        self.Connections.PlayerRemoving = Players.PlayerRemoving:Connect(function(player)
            runtime:RemovePlayer(player)
        end)

        self:ConnectRemoteSignals()

        SharedRuntime:AddJob("AbilityCooldownTracker", "Render", self.UpdateInterval, function(deltaTime)
            runtime:Update(deltaTime)
        end)
    end

    function runtime:Stop()
        self.Enabled = false
        disconnect(self.Connections.PlayerAdded)
        disconnect(self.Connections.PlayerRemoving)
        disconnect(self.AbilityConnection)
        disconnect(self.ClearConnection)
        SharedRuntime:RemoveJob("AbilityCooldownTracker", "Render")
        table.clear(self.Connections)
        self.AbilityConnection = nil
        self.ClearConnection = nil
        self.RemoteLibrary = nil
        self.RemoteRetryAt = 0
        self.Accumulator = 0

        local playersToRemove = {}
        for player in pairs(self.Players) do
            playersToRemove[#playersToRemove + 1] = player
        end
        for _, player in ipairs(playersToRemove) do
            self:RemovePlayer(player)
        end
        removeDrawing(self.ListText)
        removeDrawing(self.ListBackground)
        removeDrawing(self.ListBorder)
        self.ListText = nil
        self.ListBackground = nil
        self.ListBorder = nil
    end

    Groups.LegitCooldowns:AddToggle("AbilityCooldownTrackerToggle", {
        Text = "Ability Cooldown Tracker",
        Default = false,
        Callback = function(value)
            if value then
                runtime:Start()
            else
                runtime:Stop()
            end
        end,
    }):AddKeyPicker("AbilityCooldownTrackerKeybind", {
        Text = "Cooldown Tracker Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Groups.LegitCooldowns:AddToggle("CooldownTrackerLocalToggle", {
        Text = "Track Local Player",
        Default = true,
        Callback = function(value)
            runtime.TrackLocal = value
        end,
    }):AddKeyPicker("CooldownTrackerLocalKeybind", {
        Text = "Track Local Player Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Groups.LegitCooldowns:AddToggle("CooldownTrackerOthersToggle", {
        Text = "Track Other Players",
        Default = true,
        Callback = function(value)
            runtime.TrackOthers = value
        end,
    }):AddKeyPicker("CooldownTrackerOthersKeybind", {
        Text = "Track Other Players Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Groups.LegitCooldowns:AddToggle("CooldownTrackerReadyToggle", {
        Text = "Show Ready Abilities",
        Default = false,
        Callback = function(value)
            runtime.ShowReady = value
        end,
    }):AddKeyPicker("CooldownTrackerReadyKeybind", {
        Text = "Show Ready Abilities Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Groups.LegitCooldowns:AddDropdown("CooldownTrackerDisplayMode", {
        Text = "Display Mode",
        Values = { "ESP", "List", "Both" },
        Multi = false,
        Default = 1,
        Callback = function(value)
            runtime.DisplayMode = value
        end,
    })

    Groups.LegitCooldowns:AddSlider("CooldownTrackerTextSize", {
        Text = "Text Size",
        Default = 14,
        Min = 10,
        Max = 22,
        Rounding = 0,
        Callback = function(value)
            runtime:SetDisplaySize(value)
        end,
    })

    Library:OnUnload(function()
        runtime:Stop()
    end)
end

local function startKillAuraRange()
    if KillAuraConfig.KillAuraLoop then return end

    KillAuraConfig.KillAuraLoop = task.spawn(function()
        while KillAuraConfig.KillAuraRangeEnabled do
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local remoteLibrary = RemoteCache.RemoteLibrary
            if root and remoteLibrary and type(remoteLibrary.Send) == "function" then
                pcall(remoteLibrary.Send, "Dash", root.CFrame, "L", 1)
            end
            task.wait(0.1)
        end

        KillAuraConfig.KillAuraLoop = nil
    end)
end

local function stopKillAuraRange()
    KillAuraConfig.KillAuraRangeEnabled = false
    if KillAuraConfig.KillAuraLoop then
        task.cancel(KillAuraConfig.KillAuraLoop)
        KillAuraConfig.KillAuraLoop = nil
    end
end

local function destroyKillAuraRangeVisual()
    if KillAuraConfig.RangeVisualConnection then
        KillAuraConfig.RangeVisualConnection:Disconnect()
        KillAuraConfig.RangeVisualConnection = nil
    end

    if KillAuraConfig.RangeVisualPart then
        KillAuraConfig.RangeVisualPart:Destroy()
        KillAuraConfig.RangeVisualPart = nil
    end

    KillAuraConfig.RangeVisualElapsed = 0
    KillAuraConfig.RangeVisualRadius = 0
    KillAuraConfig.RangeVisualVisible = false
    table.clear(KillAuraConfig.RangeVisualAttachments)
    table.clear(KillAuraConfig.RangeVisualBeams)
end

local function updateKillAuraRangeGeometry(radius)
    if KillAuraConfig.RangeVisualRadius == radius then return end

    local attachments = KillAuraConfig.RangeVisualAttachments
    local segmentCount = #attachments
    for index = 1, segmentCount do
        local angle = ((index - 1) / segmentCount) * math.pi * 2
        attachments[index].Position = Vector3.new(
            math.cos(angle) * radius,
            0,
            math.sin(angle) * radius
        )
    end

    KillAuraConfig.RangeVisualRadius = radius
end

local function setKillAuraRangeVisualVisible(visible)
    if KillAuraConfig.RangeVisualVisible == visible then return end
    KillAuraConfig.RangeVisualVisible = visible

    local beams = KillAuraConfig.RangeVisualBeams
    for index = 1, #beams do
        beams[index].Enabled = visible
    end
end

local function getKillAuraRangeVisualRadius()
    if KillAuraConfig.KillAuraV2Enabled then
        return KillAuraConfig.KillAuraV2Distance
    end
    return KillAuraConfig.KillAuraDistance
end

local function createKillAuraRangeVisual()
    local currentPart = KillAuraConfig.RangeVisualPart
    if currentPart and currentPart.Parent then
        return currentPart
    end

    table.clear(KillAuraConfig.RangeVisualAttachments)
    table.clear(KillAuraConfig.RangeVisualBeams)

    local anchor = Instance.new("Part")
    anchor.Name = "_KillAuraRangeVisual"
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.CanQuery = false
    anchor.CanTouch = false
    anchor.CastShadow = false
    anchor.Transparency = 1
    anchor.Size = Vector3.new(0.05, 0.05, 0.05)

    local segmentCount = 48
    local attachments = KillAuraConfig.RangeVisualAttachments
    local beams = KillAuraConfig.RangeVisualBeams
    for index = 1, segmentCount do
        local attachment = Instance.new("Attachment")
        attachment.Name = "Point" .. index
        attachment.Parent = anchor
        attachments[index] = attachment
    end

    for index = 1, segmentCount do
        local beam = Instance.new("Beam")
        beam.Name = "Segment" .. index
        beam.Attachment0 = attachments[index]
        beam.Attachment1 = attachments[(index % segmentCount) + 1]
        beam.Color = ColorSequence.new(Color3.fromRGB(255, 70, 70))
        beam.Transparency = NumberSequence.new(0.15)
        beam.Width0 = 0.22
        beam.Width1 = 0.22
        beam.LightEmission = 1
        beam.LightInfluence = 0
        beam.FaceCamera = true
        beam.Parent = anchor
        beams[index] = beam
    end

    anchor.Parent = workspace
    KillAuraConfig.RangeVisualPart = anchor
    KillAuraConfig.RangeVisualRadius = 0
    updateKillAuraRangeGeometry(getKillAuraRangeVisualRadius())
    return anchor
end

local function updateKillAuraRangeVisual(forceSizeUpdate)
    if not KillAuraConfig.RangeVisualEnabled then return end

    local characterData = SharedRuntime:GetCharacterData(LocalPlayer)
    local root = characterData and characterData.Root
    local anchor = createKillAuraRangeVisual()
    if not root then
        setKillAuraRangeVisualVisible(false)
        return
    end

    local visualRadius = getKillAuraRangeVisualRadius()
    if forceSizeUpdate or KillAuraConfig.RangeVisualRadius ~= visualRadius then
        updateKillAuraRangeGeometry(visualRadius)
    end

    anchor.CFrame = CFrame.new(root.Position)
    setKillAuraRangeVisualVisible(true)
end

local function startKillAuraRangeVisual()
    KillAuraConfig.RangeVisualEnabled = true
    updateKillAuraRangeVisual(true)
    if KillAuraConfig.RangeVisualConnection then return end

    KillAuraConfig.RangeVisualElapsed = 0
    KillAuraConfig.RangeVisualConnection = RunService.Heartbeat:Connect(function(deltaTime)
        KillAuraConfig.RangeVisualElapsed = KillAuraConfig.RangeVisualElapsed + deltaTime
        if KillAuraConfig.RangeVisualElapsed < (1 / 30) then return end
        KillAuraConfig.RangeVisualElapsed = 0
        updateKillAuraRangeVisual(false)
    end)
end

local function stopKillAuraRangeVisual()
    KillAuraConfig.RangeVisualEnabled = false
    destroyKillAuraRangeVisual()
end


local function isCachedFriend(player)
    local userId = player.UserId
    local cached = KillAuraConfig.FriendCache[userId]
    if cached ~= nil then return cached end

    local success, result = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, userId)
    cached = success and result == true
    KillAuraConfig.FriendCache[userId] = cached
    return cached
end

Library:GiveSignal(Players.PlayerRemoving:Connect(function(player)
    KillAuraConfig.FriendCache[player.UserId] = nil
end))

local function getKillAuraHealth(humanoid)
    if not humanoid then return 0, 0 end

    local health = humanoid:GetAttribute("Health") or humanoid.Health or 0
    local maximumHealth = humanoid:GetAttribute("MaxHealth") or humanoid.MaxHealth or 0
    return health, maximumHealth
end

local function getKillAuraRepetitions(characterName, health, maximumHealth)
    local maximumRepetitions = characterName == "Gon" and 20 or 50
    if health <= 0 or maximumHealth <= 0 or health >= maximumHealth then
        return maximumRepetitions
    end

    local proportional = math.ceil(maximumRepetitions * (health / maximumHealth)) + 2
    local minimum = math.ceil(maximumRepetitions * 0.25)
    return math.clamp(proportional, minimum, maximumRepetitions)
end

local function isValidKillAuraTarget(player, targetData, character, localPosition, maximumDistanceSquared)
    if not targetData or not targetData.Character then return false end

    local targetCharacter = targetData.Character
    local targetHumanoid = targetData.Humanoid
    local targetRoot = targetData.Root
    if not targetRoot or not targetRoot.Parent or not targetHumanoid then return false end

    local health = getKillAuraHealth(targetHumanoid)
    local targetCutscene = targetCharacter:GetAttribute("Cutscene")
    local sameCutscene = targetCutscene == character:GetAttribute("Cutscene") or targetCutscene == nil
    local grabbedBy = targetCharacter:GetAttribute("Grabbed")
    local victimOf = targetCharacter:GetAttribute("Victim")
    local validState = not targetCharacter:GetAttribute("Ignore")
        and sameCutscene
        and (not grabbedBy or grabbedBy == character.Name)
        and (not victimOf or victimOf == character.Name)
        and not targetCharacter:GetAttribute("Invincible")
        and not targetCharacter:GetAttribute("Grabbing")

    if (KillAuraConfig.IgnoreDeadPlayers and health <= 0)
        or not validState
        or (KillAuraConfig.IgnoreFriends and isCachedFriend(player)) then
        return false
    end

    local offset = targetRoot.Position - localPosition
    return offset:Dot(offset) < maximumDistanceSquared, health
end

local function refreshKillAuraTargets(character, localPosition, maximumDistanceSquared, selection)
    local cachedTargets = KillAuraConfig.CachedTargets
    table.clear(cachedTargets)

    local bestTarget
    local bestMetric = math.huge
    for index = 1, #SharedRuntime.PlayerOrder do
        local player = SharedRuntime.PlayerOrder[index]
        local targetData = player ~= LocalPlayer and SharedRuntime:GetCharacterData(player) or nil
        local valid, health = isValidKillAuraTarget(
            player,
            targetData,
            character,
            localPosition,
            maximumDistanceSquared
        )

        if valid then
            if selection == "All-in-range" then
                cachedTargets[#cachedTargets + 1] = { Player = player, Data = targetData }
            else
                local offset = targetData.Root.Position - localPosition
                local distanceSquared = offset:Dot(offset)
                local metric = selection == "Lowest" and health or distanceSquared
                if metric < bestMetric then
                    bestMetric = metric
                    bestTarget = { Player = player, Data = targetData }
                end
            end
        end
    end

    if bestTarget then
        cachedTargets[1] = bestTarget
    end

    KillAuraConfig.LastTargetRefresh = os.clock()
    KillAuraConfig.CachedSelection = selection
    KillAuraConfig.CachedCharacter = character
end

local function executeKillAuraAttack()
    if not KillAuraConfig.KillAuraEnabled then return end

    local localData = SharedRuntime:GetCharacterData(LocalPlayer)
    local character = localData and localData.Character
    local localRoot = localData and localData.Root
    local humanoid = localData and localData.Humanoid
    if not localRoot or not humanoid or humanoid.Health <= 0 then return end

    local data = LocalPlayer:FindFirstChild("Data")
    local characterValue = data and data:FindFirstChild("Character")
    local characterName = characterValue and characterValue.Value
    local characterFolder = characterName
        and RemoteCache.CharactersFolder
        and RemoteCache.CharactersFolder:FindFirstChild(characterName)
    local wallCombo = characterFolder and characterFolder:FindFirstChild("WallCombo")
    if not wallCombo or not RemoteCache.AbilitiesRemote or not RemoteCache.CombatRemote then return end

    local selection = KillAuraConfig.TargetSelection
    local localPosition = localRoot.Position
    local maximumDistanceSquared = KillAuraConfig.KillAuraDistance ^ 2
    local now = os.clock()
    if KillAuraConfig.CachedSelection ~= selection
        or KillAuraConfig.CachedCharacter ~= character
        or now - KillAuraConfig.LastTargetRefresh >= KillAuraConfig.TargetRefreshInterval then
        refreshKillAuraTargets(character, localPosition, maximumDistanceSquared, selection)
    end

    local hitCharacters = KillAuraConfig.HitBuffer
    table.clear(hitCharacters)
    local cachedTargets = KillAuraConfig.CachedTargets
    for index = 1, #cachedTargets do
        local cachedTarget = cachedTargets[index]
        local targetData = cachedTarget.Data
        local valid, health = isValidKillAuraTarget(
            cachedTarget.Player,
            targetData,
            character,
            localPosition,
            maximumDistanceSquared
        )

        if valid then
            local _, maximumHealth = getKillAuraHealth(targetData.Humanoid)
            local repetitions = getKillAuraRepetitions(characterName, health, maximumHealth)
            for _ = 1, repetitions do
                hitCharacters[#hitCharacters + 1] = targetData.Character
            end
        end
    end

    if #hitCharacters == 0 then return end
    RunWithIdentity(5, function()
        RemoteCache.AbilitiesRemote:FireServer(wallCombo, 69)
        RemoteCache.CombatRemote:FireServer(wallCombo, "", 4, 69, {
            BestHitCharacter = nil,
            HitCharacters = hitCharacters,
            Ignore = {},
            Actions = {},
        })
    end)
end

local function startKillAuraAttack()
    if KillAuraConfig.AttackLoop then return end
    KillAuraConfig.LastTargetRefresh = 0
    KillAuraConfig.AttackLoop = task.spawn(function()
        while KillAuraConfig.KillAuraEnabled do
            executeKillAuraAttack()
            task.wait(KillAuraConfig.KillAuraInterval)
        end
        KillAuraConfig.AttackLoop = nil
    end)
end

local function stopKillAuraAttack()
    if KillAuraConfig.AttackLoop then
        task.cancel(KillAuraConfig.AttackLoop)
        KillAuraConfig.AttackLoop = nil
    end
    KillAuraConfig.LastTargetRefresh = 0
    KillAuraConfig.CachedSelection = nil
    KillAuraConfig.CachedCharacter = nil
    table.clear(KillAuraConfig.CachedTargets)
    table.clear(KillAuraConfig.HitBuffer)
end

do
    local runtime = {
        Enabled = false,
        Thread = nil,
        Interval = 0.03,
    }

    function runtime:Execute()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local health = humanoid and (humanoid:GetAttribute("Health") or humanoid.Health) or 0
        if not character or health <= 0 then return end

        local data = LocalPlayer:FindFirstChild("Data")
        local characterValue = data and data:FindFirstChild("Character")
        local characterName = characterValue and characterValue.Value
        local charactersFolder = RemoteCache.CharactersFolder
        local characterFolder = characterName and charactersFolder
            and charactersFolder:FindFirstChild(characterName)
        local wallCombo = characterFolder and characterFolder:FindFirstChild("WallCombo")
        local abilityRemote = RemoteCache.AbilitiesRemote
        local combatRemote = RemoteCache.CombatRemote
        if not wallCombo or not abilityRemote or not combatRemote then return end

        local repetitions = characterName == "Gon" and 20 or 50
        local hitCharacters = table.create(repetitions, character)

        RunWithIdentity(5, function()
            abilityRemote:FireServer(wallCombo, 69)
            combatRemote:FireServer(wallCombo, "", 4, 69, {
                BestHitCharacter = character,
                HitCharacters = hitCharacters,
                Ignore = {},
                Actions = {},
            })
        end)
    end

    function runtime:Start()
        if self.Thread then return end
        self.Enabled = true
        self.Thread = task.spawn(function()
            while runtime.Enabled do
                runtime:Execute()
                task.wait(runtime.Interval)
            end
            runtime.Thread = nil
        end)
    end

    function runtime:Stop()
        self.Enabled = false
        if self.Thread then
            task.cancel(self.Thread)
            self.Thread = nil
        end
    end

    Groups.FarmAutoFarm:AddToggle("SelfKillAuraToggle", {
        Text = "Auto farm v2",
        Default = false,
        Callback = function(value)
            if value then
                runtime:Start()
            else
                runtime:Stop()
            end
        end,
    })

    Library:OnUnload(function()
        runtime:Stop()
    end)
end


local state = {
    enabled = false,
    method = "Override",
    sizeX = 40,
    sizeY = 40,
    sizeZ = 40,
    legitify = false,
    hitboxVisualizer = false,
    enhancerEnabled = false,
    enhancerMultiplier = 0,
    core = nil,
    originalHitBox = nil,
    hitboxWrapper = nil,
    originalHitProcess = nil,
    hitProcessWrapper = nil,
    originalHitProjectile = nil,
    hitProjectileWrapper = nil,
    antiCounterEnabled = false,
    countering = {},
    counterConnections = {},
    counterHooksInstalled = false,
    visualCleanup = nil,
    initialized = false,
    initializing = false,
    shutdown = false,
}

local function doDash()
    if state.legitify then
        return
    end

    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local root = character:FindFirstChild("HumanoidRootPart")
    local remoteLibrary = RemoteCache.RemoteLibrary
    if root and remoteLibrary and type(remoteLibrary.Send) == "function" then
        pcall(remoteLibrary.Send, "Dash", root.CFrame, "L", 1)
    end
end

local function getCombatModule()
    if not state.core or type(state.core.Get) ~= "function" then
        return nil
    end

    local ok, combat = pcall(state.core.Get, "Combat", "Hit")
    if not ok or type(combat) ~= "table" then
        return nil
    end
    return combat
end

local function getHitModule()
    local ok, hit = RunWithIdentity(5, function()
        return require(LocalPlayer.PlayerScripts.Combat.Hit)
    end)
    if not ok or type(hit) ~= "table" then
        return nil
    end
    return hit
end

local function filterExcluded(bestTarget, validTargets)
    local excludedCharacter = getgenv().isExcludedCharacter
    local function shouldExclude(character)
        if state.antiCounterEnabled then
            local player = Players:GetPlayerFromCharacter(character)
            if player and state.countering[player] then
                return true
            end
        end
        return excludedCharacter and excludedCharacter(character) or false
    end

    if bestTarget and shouldExclude(bestTarget) then
        bestTarget = nil
    end

    if validTargets and type(validTargets) == "table" then
        for i = #validTargets, 1, -1 do
            if shouldExclude(validTargets[i]) then
                table.remove(validTargets, i)
            end
        end
    end

    return bestTarget, validTargets
end

local function getNewSize(originalArg)
    if state.method == "Add" then
        local originalSize = (originalArg and originalArg.Size) or Vector3.new(0, 0, 0)
        return Vector3.new(
            originalSize.X + state.sizeX,
            originalSize.Y + state.sizeY,
            originalSize.Z + state.sizeZ
        )
    end

    return Vector3.new(
        state.sizeX,
        state.sizeY,
        state.sizeZ
    )
end

local function visualizeHitbox(args, size)
    if not state.hitboxVisualizer then
        return
    end

    local hitData = args[3]
    local hitboxCFrame = hitData.CFrame or hitData.cf or hitData.Frame
    if not hitboxCFrame and typeof(args[2]) == "CFrame" then
        hitboxCFrame = args[2]
    elseif not hitboxCFrame and typeof(args[2]) == "Instance" and args[2]:IsA("BasePart") then
        hitboxCFrame = args[2].CFrame
    end

    if not hitboxCFrame then
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        hitboxCFrame = root and root.CFrame or CFrame.new()
    end

    local visual = Instance.new("Part")
    visual.Name = "HitboxVisualizer"
    visual.Anchored = true
    visual.CanCollide = false
    visual.CanQuery = false
    visual.CanTouch = false
    visual.Material = Enum.Material.ForceField
    visual.Color = Color3.fromRGB(255, 0, 0)
    visual.Transparency = 0.7
    visual.Size = size
    visual.CFrame = hitboxCFrame
    visual.CastShadow = false
    visual.Parent = workspace
    Debris:AddItem(visual, 0.08)
end

local function initializeCombatHooks()
    if state.shutdown or state.initialized or state.initializing then return end
    state.initializing = true

    local CoreModule = ReplicatedStorage:WaitForChild("Core", 10)
    if not CoreModule then
        state.initializing = false
        return
    end

    local coreModule = RemoteCache.Core
    for _ = 1, 30 do
        if state.shutdown then
            state.initializing = false
            return
        end
        if coreModule and type(coreModule.Get) == "function" then break end
        local success, result = pcall(function()
            return require(CoreModule)
        end)

        if success and result and type(result.Get) == "function" then
            coreModule = result
            break
        end

        task.wait(0.25)
    end

    if not coreModule then
        state.initializing = false
        return
    end
    state.core = coreModule
    RemoteCache.Core = coreModule
    if not RemoteCache.RemoteLibrary then
        local success, remoteLibrary = pcall(coreModule.Library, "Remote")
        if success and type(remoteLibrary) == "table" then
            RemoteCache.RemoteLibrary = remoteLibrary
        end
    end

    local combat
    for _ = 1, 30 do
        if state.shutdown then
            state.initializing = false
            return
        end
        local success, result = pcall(function()
            return coreModule.Get("Combat", "Hit")
        end)

        if success and result and type(result.Box) == "function" then
            combat = result
            break
        end

        task.wait(0.25)
    end

    if not combat then
        state.initializing = false
        return
    end

    state.originalHitBox = state.originalHitBox or combat.Box

    state.hitboxWrapper = function(...)
        local args = { ... }
        if not state.enabled then
            local bestTarget, validTargets = state.originalHitBox(...)
            return filterExcluded(bestTarget, validTargets)
        end

        if not args[3] or type(args[3]) ~= "table" then
            return state.originalHitBox(...)
        end

        local newSize = getNewSize(args[3])
        visualizeHitbox(args, newSize)
        if state.legitify then
            local modifiedArg3 = {}
            for key, value in pairs(args[3]) do
                modifiedArg3[key] = value
            end
            modifiedArg3.Size = newSize
            local bestTarget, validTargets = state.originalHitBox(args[1], args[2], modifiedArg3)
            return filterExcluded(bestTarget, validTargets)
        else
            local bestTarget, validTargets = state.originalHitBox(args[1], args[2], { Size = newSize })
            return filterExcluded(bestTarget, validTargets)
        end
    end
    if state.enabled or state.antiCounterEnabled then
        combat.Box = state.hitboxWrapper
    end

    local hit = getHitModule()
    if hit and type(hit.Process) == "function" then
        state.originalHitProcess = state.originalHitProcess or hit.Process
        state.hitProcessWrapper = function(...)
            if not state.enhancerEnabled then
                return state.originalHitProcess(...)
            end

            local bestTarget, validTargets, blockedTargets = state.originalHitProcess(...)
            bestTarget, validTargets = filterExcluded(bestTarget, validTargets)

            if not validTargets or #validTargets == 0 then
                return bestTarget, validTargets, blockedTargets
            end

            doDash()

            RunWithIdentity(5, function()
                local dataFolder = LocalPlayer:WaitForChild("Data", 5)
                if not dataFolder then
                    return
                end

                local characterValue = dataFolder:WaitForChild("Character", 5)
                if not characterValue then
                    return
                end

                local charValue = characterValue.Value
                if not charValue then
                    return
                end

                local charactersFolder = ReplicatedStorage:WaitForChild("Characters", 5)
                if not charactersFolder then
                    return
                end

                local characterData = charactersFolder:FindFirstChild(charValue)
                if not characterData then
                    return
                end

                local abilityRemote = ReplicatedStorage.Remotes.Abilities.Ability
                local actionRemote = ReplicatedStorage.Remotes.Combat.Action

                if state.enhancerMultiplier == 0 then
                    abilityRemote:FireServer(nil, 69)
                    actionRemote:FireServer(nil, "", 4, 69, {
                        BestHitCharacter = nil,
                        HitCharacters = validTargets,
                        Ignore = {},
                        Actions = {},
                    })
                    return
                end

                local wallCombo = characterData:FindFirstChild("WallCombo")
                if wallCombo then
                    for _ = 1, state.enhancerMultiplier do
                        abilityRemote:FireServer(wallCombo, 69)
                        actionRemote:FireServer(wallCombo, "", 4, 69, {
                            BestHitCharacter = nil,
                            HitCharacters = validTargets,
                            Ignore = {},
                            Actions = {},
                        })
                    end
                end
            end)

            return bestTarget, validTargets, blockedTargets
        end
        if state.enhancerEnabled then
            hit.Process = state.hitProcessWrapper
        end

        if type(hit.Projectile) == "function" then
            state.originalHitProjectile = state.originalHitProjectile or hit.Projectile
            state.hitProjectileWrapper = function(...)
                local targets, result2, result3, result4 = state.originalHitProjectile(...)
                if state.antiCounterEnabled and type(targets) == "table" then
                    for index = #targets, 1, -1 do
                        local player = Players:GetPlayerFromCharacter(targets[index])
                        if player and state.countering[player] then
                            table.remove(targets, index)
                        end
                    end
                end
                return targets, result2, result3, result4
            end
            if state.antiCounterEnabled then
                hit.Projectile = state.hitProjectileWrapper
            end
        end
    end
    state.initialized = state.hitboxWrapper ~= nil and state.hitProcessWrapper ~= nil
    state.initializing = false
end

state.restore = function()
    state.shutdown = true
    state.enabled = false
    state.enhancerEnabled = false
    state.antiCounterEnabled = false
    local currentCombat = getCombatModule()
    if currentCombat and state.originalHitBox then
        currentCombat.Box = state.originalHitBox
    end

    local currentHit = getHitModule()
    if currentHit and state.originalHitProcess then
        currentHit.Process = state.originalHitProcess
    end
    if currentHit and state.originalHitProjectile
        and currentHit.Projectile == state.hitProjectileWrapper then
        currentHit.Projectile = state.originalHitProjectile
    end
    for _, connection in ipairs(state.counterConnections) do
        pcall(connection.Disconnect, connection)
    end
    table.clear(state.counterConnections)
    table.clear(state.countering)
    state.initialized = false
    state.initializing = false
end

local function enableHitbox()
    state.enabled = true
    local combat = getCombatModule()
    if combat and state.hitboxWrapper then
        combat.Box = state.hitboxWrapper
    else
        task.spawn(initializeCombatHooks)
    end
end

local function disableHitbox()
    state.enabled = false
    local combat = getCombatModule()
    if not state.antiCounterEnabled
        and combat and state.originalHitBox and combat.Box == state.hitboxWrapper then
        combat.Box = state.originalHitBox
    end
end

local function setDamageMultiplierEnabled(enabled)
    state.enhancerEnabled = enabled
    local hit = getHitModule()
    if enabled then
        if hit and state.hitProcessWrapper then
            hit.Process = state.hitProcessWrapper
        else
            task.spawn(initializeCombatHooks)
        end
    elseif hit and state.originalHitProcess and hit.Process == state.hitProcessWrapper then
        hit.Process = state.originalHitProcess
    end
end

state.BeginTemporaryHitbox = function(size)
    local combat = getCombatModule()
    if not combat or not state.hitboxWrapper then
        task.spawn(initializeCombatHooks)
        return nil
    end

    local numericSize = math.max(tonumber(size) or 11, 1)
    local token = {
        Enabled = state.enabled,
        Method = state.method,
        SizeX = state.sizeX,
        SizeY = state.sizeY,
        SizeZ = state.sizeZ,
        CombatBox = combat.Box,
    }

    state.enabled = true
    state.method = "Override"
    state.sizeX = numericSize
    state.sizeY = numericSize
    state.sizeZ = numericSize
    combat.Box = state.hitboxWrapper
    return token
end

state.EndTemporaryHitbox = function(token)
    if type(token) ~= "table" then return end

    state.enabled = token.Enabled == true
    state.method = token.Method or "Override"
    state.sizeX = token.SizeX or state.sizeX
    state.sizeY = token.SizeY or state.sizeY
    state.sizeZ = token.SizeZ or state.sizeZ

    local combat = getCombatModule()
    if combat and combat.Box == state.hitboxWrapper and type(token.CombatBox) == "function" then
        combat.Box = token.CombatBox
    end
end


local HitboxToggle = Groups.MainHitbox:AddToggle("HitboxToggle", {
    Text = "Hitbox Extender",
    Default = false,
    Callback = function(Value)
        if Value then
            enableHitbox()
        else
            disableHitbox()
        end
    end
})

Groups.MainHitbox:AddToggle("LegitifyToggle", {
    Text = "Legitify",
    Default = false,
    Callback = function(Value)
        state.legitify = Value
    end
})

Groups.MainHitbox:AddDropdown("HitboxMethod", {
    Text = "Hitbox Method",
    Values = { "Override", "Add" },
    Multi = false,
    Default = 1,
    Callback = function(Value)
        state.method = Value
    end,
})

Groups.MainHitbox:AddSlider("HitboxSizeX", {
    Text = "X Size",
    Default = 40,
    Min = 1,
    Max = 250,
    Rounding = 0,
    Callback = function(Value)
        state.sizeX = Value
    end,
})

Groups.MainHitbox:AddSlider("HitboxSizeY", {
    Text = "Y Size",
    Default = 40,
    Min = 1,
    Max = 250,
    Rounding = 0,
    Callback = function(Value)
        state.sizeY = Value
    end,
})

Groups.MainHitbox:AddSlider("HitboxSizeZ", {
    Text = "Z Size",
    Default = 40,
    Min = 1,
    Max = 250,
    Rounding = 0,
    Callback = function(Value)
        state.sizeZ = Value
    end,
})

Groups.MainHitbox:AddToggle("HitboxVisualizer", {
    Text = "Hitbox Visualizer",
    Default = false,
    Callback = function(Value)
        state.hitboxVisualizer = Value
    end,
})

HitboxToggle:AddKeyPicker("HitboxKeybind", {
    Text = "Hitbox Keybind",
    NoUI = true,
    Mode = "Toggle",
    Default = "None",
    SyncToggleState = true,
})

Groups.MainHitbox:AddButton("Reset Hitbox Keybind", function()
    Options.HitboxKeybind:SetValue({ "None", "Toggle", {} })
end)

Groups.MainOther:AddToggle("DisableCombatTimer", {
    Text = "Disable Combat Timer",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("DisableCombatTimer").Value = state
    end
})

Groups.MainOther:AddToggle("DisableFinishers", {
    Text = "Disable Finishers",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("DisableFinishers").Value = state
    end
})

Groups.MainOther:AddToggle("DisableHitStun", {
    Text = "Disable Hit Stun",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("DisableHitStun").Value = state
    end
})

Groups.MainOther:AddToggle("Longerultimate", {
    Text = "Longer ultimate",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("Endless").Value = state
    end
})

Groups.MainOther:AddToggle("Instantultimate", {
    Text = "Instant ultimate",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("InstantTransformation").Value = state
    end
})

Groups.MainOther:AddToggle("MultiCutscene", {
    Text = "Multi Cutscene",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("MultiUseCutscenes").Value = state
    end
})

Groups.MainOther:AddToggle("NoJumpFatigue", {
    Text = "No Jump Fatigue",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("NoJumpFatigue").Value = state
    end
})

Groups.MainOther:AddToggle("NoSlowdowns", {
    Text = "No Slowdowns",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("NoSlowdowns").Value = state
    end
})

Groups.MainOther:AddToggle("NoStunOnMiss", {
    Text = "No Stun On Miss",
    Default = false,
    Callback = function(state)
        Folders.Toggles:WaitForChild("NoStunOnMiss").Value = state
    end
})


-- ========== RAGE TAB ==========

Groups.RageCombat:AddToggle("GrabSpinToggle", {
    Text = "Grab Spin",
    Default = false,
    Callback = function(Value)
        GrabSpin.Enabled = Value
        if Value then
            startGrabSpin()
        else
            stopGrabSpin()
        end
    end,
})

Groups.RageCombat:AddSlider("GrabSpinSpeed", {
    Text = "Grab Spin Speed",
    Default = 1440,
    Min = 180,
    Max = 3600,
    Rounding = 0,
    Suffix = "°/s",
    Callback = function(Value)
        GrabSpin.Speed = Value
    end,
})

Library:OnUnload(function()
    GrabSpin.Enabled = false
    stopGrabSpin()
end)

local KillAuraToggle = Groups.RageKillAura:AddToggle("KillAuraToggle", {
    Text = "Kill Aura",
    Default = false,
    Callback = function(Value)
        KillAuraConfig.KillAuraEnabled = Value
        if Value then
            KillAuraConfig.KillAuraRangeEnabled = true
            startKillAuraRange()
            startKillAuraAttack()
        else
            KillAuraConfig.KillAuraRangeEnabled = false
            stopKillAuraRange()
            stopKillAuraAttack()
        end
    end
})

Groups.RageKillAura:AddDropdown("KillAuraTargetSelection", {
    Text = "Target Selection",
    Values = { "Closest", "Lowest", "All-in-range" },
    Multi = false,
    Default = 1,
    Callback = function(Value)
        KillAuraConfig.TargetSelection = Value
    end,
})

Groups.RageKillAura:AddSlider("KillAuraRange", {
    Text = "Range",
    Default = 67.5,
    Min = 1,
    Max = 67.5,
    Rounding = 1,
    Suffix = " studs",
    Callback = function(Value)
        KillAuraConfig.KillAuraDistance = Value
        updateKillAuraRangeVisual(true)
    end,
})

Groups.RageKillAura:AddToggle("KillAuraRangeVisualToggle", {
    Text = "Show Range",
    Tooltip = "Displays the Kill Aura range around your character.",
    Default = false,
    Callback = function(Value)
        if Value then
            startKillAuraRangeVisual()
        else
            stopKillAuraRangeVisual()
        end
    end,
})

Groups.RageKillAura:AddToggle("IgnoreFriendsToggle", {
    Text = "Ignore Friends",
    Default = false,
    Callback = function(Value)
        KillAuraConfig.IgnoreFriends = Value
    end
})

Groups.RageKillAura:AddToggle("IgnoreDeadPlayerToggle", {
    Text = "Ignore dead player",
    Default = true,
    Callback = function(Value)
        KillAuraConfig.IgnoreDeadPlayers = Value
    end,
})

do
    local runtime = {
        Enabled = false,
        Thread = nil,
        Delay = 0.01,
        Range = 67.5,
        RangeSquared = 67.5 ^ 2,
        TargetScanInterval = 0.1,
        NextTargetScan = 0,
        CurrentTarget = nil,
        CurrentTargetData = nil,
        CurrentTargetPlayer = nil,
        CurrentTargets = {},
        CachedSelection = nil,
        CachedCharacterName = nil,
        CachedAbility = nil,
        CachedAbilityName = nil,
        CharacterValue = nil,
        CancelRemote = nil,
        EmptyPayloadTable = {},
        DefaultHitInfo = { IsFacing = true, IsInFront = true, Blocked = false },
    }

    function runtime:IsTargetValid(player, targetData)
        local localData = SharedRuntime:GetCharacterData(LocalPlayer)
        local root = localData and localData.Root
        local character = localData and localData.Character
        local target = targetData and targetData.Character
        local targetRoot = targetData and targetData.Root
        local humanoid = targetData and targetData.Humanoid
        if not character or not root or not target or not target.Parent
            or not targetRoot or not targetRoot.Parent or not humanoid then
            return false
        end

        return isValidKillAuraTarget(
            player,
            targetData,
            character,
            root.Position,
            self.RangeSquared
        )
    end

    function runtime:FindTargets()
        local localData = SharedRuntime:GetCharacterData(LocalPlayer)
        local character = localData and localData.Character
        local root = localData and localData.Root
        local humanoid = localData and localData.Humanoid
        local targets = self.CurrentTargets
        table.clear(targets)
        if not character or not root or not humanoid or humanoid.Health <= 0 then
            return targets
        end

        local selection = KillAuraConfig.TargetSelection
        local bestTarget
        local bestMetric = math.huge
        local rootPosition = root.Position
        for index = 1, #SharedRuntime.PlayerOrder do
            local player = SharedRuntime.PlayerOrder[index]
            local targetData = player ~= LocalPlayer and SharedRuntime:GetCharacterData(player) or nil
            local valid, health = isValidKillAuraTarget(
                player,
                targetData,
                character,
                rootPosition,
                self.RangeSquared
            )
            if valid then
                local entry = {
                    Target = targetData.Character,
                    Data = targetData,
                    Player = player,
                }
                if selection == "All-in-range" then
                    targets[#targets + 1] = entry
                else
                    local offset = targetData.Root.Position - rootPosition
                    local distanceSquared = offset:Dot(offset)
                    local metric = selection == "Lowest" and health or distanceSquared
                    if metric < bestMetric then
                        bestMetric = metric
                        bestTarget = entry
                    end
                end
            end
        end
        if bestTarget then
            targets[1] = bestTarget
        end
        self.CachedSelection = selection
        return targets
    end

    function runtime:GetTargets()
        local now = os.clock()
        local targets = self.CurrentTargets
        if now < self.NextTargetScan and self.CachedSelection == KillAuraConfig.TargetSelection then
            local valid = #targets > 0
            for index = 1, #targets do
                local entry = targets[index]
                if not self:IsTargetValid(entry.Player, entry.Data) then
                    valid = false
                    break
                end
            end
            if valid then
                return targets
            end
        end

        targets = self:FindTargets()
        self.NextTargetScan = now + self.TargetScanInterval
        return targets
    end

    function runtime:GetAbility(characterName)
        if self.CachedCharacterName == characterName
            and self.CachedAbility
            and self.CachedAbility.Parent then
            return self.CachedAbility, self.CachedAbilityName
        end

        local characters = RemoteCache.CharactersFolder
            or ReplicatedStorage:FindFirstChild("Characters")
        local characterFolder = characters and characters:FindFirstChild(characterName)
        if not characterFolder then return nil end

        local abilities = characterFolder:FindFirstChild("Abilities")
        local ability = characterFolder:FindFirstChild("SlamDown")
            or characterFolder:FindFirstChild("Melee")
            or abilities and abilities:FindFirstChild("SlamDown")
            or characterFolder:FindFirstChild("WallCombo")
        if not ability then return nil end

        self.CachedCharacterName = characterName
        self.CachedAbility = ability
        self.CachedAbilityName = "Characters:" .. characterName .. ":SlamDown"
        return ability, self.CachedAbilityName
    end

    function runtime:CreateAction(target, targetCFrame, targetPosition, finishing, actionKey)
        return {
            [actionKey] = {
                [target.Name] = {
                    StartCFrameStr = tostring(targetCFrame),
                    Local = true,
                    Collision = false,
                    Animation = finishing and "Ragdoll" or "SlamDown",
                    Preset = finishing and "PoundHeavy" or "Pound",
                    Velocity = finishing
                        and Vector3.new(999999, 999999, 999999)
                        or Vector3.new(1901, -25000, 291),
                    FromPosition = targetPosition,
                    Seed = math.random(1, 1000000000),
                    Damage = finishing and 999 or 5,
                    Heal = finishing and 15 or nil,
                    Instakill = finishing or nil,
                    Duration = finishing and 0.01 or 2,
                    Rocks = finishing and "PoundHeavy" or nil,
                    ImpulseVelocity = finishing
                        and Vector3.new(999999, -999999, 999999)
                        or Vector3.new(1901, -25000, 291),
                    RotImpulseVelocity = finishing
                        and Vector3.new(999999, 999999, 999999)
                        or Vector3.new(5868, -6649, -7414),
                    VelocityStr = finishing
                        and "999999,999999,999999"
                        or "1.900635,0.010867,0.291061",
                    RotVelocityStr = finishing and "999999,999999,999999" or "0,0,0",
                },
            },
        }
    end

    function runtime:Attack(target, targetData)
        local characterValue = self.CharacterValue
        if not characterValue or not characterValue.Parent then
            local data = LocalPlayer:FindFirstChild("Data")
            characterValue = data and data:FindFirstChild("Character")
            self.CharacterValue = characterValue
        end
        local characterName = characterValue and characterValue.Value
        local targetRoot = targetData and targetData.Root
            or target and target:FindFirstChild("HumanoidRootPart")
        local ability, abilityName
        if characterName then
            ability, abilityName = self:GetAbility(characterName)
        end
        if not targetRoot or not ability then return end

        local abilityRemote = RemoteCache.AbilitiesRemote
        local actionRemote = RemoteCache.CombatRemote
        local cancelRemote = self.CancelRemote
        if not cancelRemote or not cancelRemote.Parent then
            local remotes = RemoteCache.RemotesFolder
            local abilitiesRemote = remotes and remotes:FindFirstChild("Abilities")
            cancelRemote = abilitiesRemote and abilitiesRemote:FindFirstChild("AbilityCanceled")
            self.CancelRemote = cancelRemote
        end
        if not abilityRemote or not cancelRemote or not actionRemote then return end

        local targetCFrame = targetRoot.CFrame
        local targetPosition = targetRoot.Position
        local randomId = math.random(100000, 999999)
        local actionKey = "Action" .. tostring(math.random(1000, 9999))
        local serverTime = tick()
        local hitboxCFrames3 = table.create(3, targetCFrame)
        local hitCharacters3 = table.create(3, target)
        local hitboxCFrames5 = table.create(5, targetCFrame)
        local hitCharacters5 = table.create(5, target)
        local normalAction = self:CreateAction(target, targetCFrame, targetPosition, false, actionKey)
        local finishingAction = self:CreateAction(target, targetCFrame, targetPosition, true, actionKey)
        local emptyTable = self.EmptyPayloadTable
        local hitInfo = self.DefaultHitInfo

        RunWithIdentity(5, function()
            abilityRemote:FireServer(
                ability,
                randomId,
                nil,
                target,
                targetPosition + Vector3.new(0, 2.5, 0)
            )

            for eventNumber = 1, 3 do
                local finishing = eventNumber == 3
                actionRemote:FireServer(
                    ability,
                    abilityName,
                    eventNumber,
                    randomId,
                    {
                        HitboxCFrames = hitboxCFrames3,
                        BestHitCharacter = target,
                        HitCharacters = hitCharacters3,
                        Ignore = emptyTable,
                        DeathInfo = emptyTable,
                        Actions = finishing and finishingAction or normalAction,
                        BlockedCharacters = emptyTable,
                        HitInfo = hitInfo,
                        ServerTime = serverTime,
                        FromCFrame = targetCFrame,
                    },
                    "Action" .. tostring(140 + eventNumber)
                )
            end

            actionRemote:FireServer(
                ability,
                abilityName,
                7,
                999999999,
                {
                    HitboxCFrames = hitboxCFrames5,
                    BestHitCharacter = target,
                    HitCharacters = hitCharacters5,
                    Ignore = emptyTable,
                    DeathInfo = emptyTable,
                    Actions = finishingAction,
                    BlockedCharacters = emptyTable,
                    HitInfo = hitInfo,
                    ServerTime = serverTime,
                    FromCFrame = targetCFrame,
                    RockCFrame = targetCFrame,
                },
                "Action147"
            )

            cancelRemote:FireServer(ability)
        end)
    end

    function runtime:Start()
        if self.Thread then return end
        self.Enabled = true
        self.NextTargetScan = 0
        self.Thread = task.spawn(function()
            while runtime.Enabled do
                local started = os.clock()
                local targets = runtime:GetTargets()
                for index = 1, #targets do
                    local entry = targets[index]
                    if runtime:IsTargetValid(entry.Player, entry.Data) then
                        runtime:Attack(entry.Target, entry.Data)
                    end
                end
                task.wait(math.max(runtime.Delay - (os.clock() - started), 0))
            end
            runtime.Thread = nil
        end)
    end

    function runtime:Stop()
        self.Enabled = false
        if self.Thread then
            task.cancel(self.Thread)
            self.Thread = nil
        end
        self.NextTargetScan = 0
        self.CurrentTarget = nil
        self.CurrentTargetData = nil
        self.CurrentTargetPlayer = nil
        table.clear(self.CurrentTargets)
        self.CachedSelection = nil
    end

    Groups.RageKillAura:AddToggle("KillAuraV2Toggle", {
        Text = "Kill Aura V2",
        Default = false,
        Callback = function(value)
            KillAuraConfig.KillAuraV2Enabled = value
            updateKillAuraRangeVisual(true)
            if value then
                runtime:Start()
            else
                runtime:Stop()
            end
        end,
    })

    Groups.RageKillAura:AddSlider("KillAuraV2Range", {
        Text = "Kill Aura V2 Range",
        Default = 67.5,
        Min = 1,
        Max = 1000,
        Rounding = 1,
        Suffix = " studs",
        Callback = function(value)
            runtime.Range = value
            runtime.RangeSquared = value * value
            KillAuraConfig.KillAuraV2Distance = value
            runtime.NextTargetScan = 0
            updateKillAuraRangeVisual(true)
        end,
    })

    Library:OnUnload(function()
        runtime:Stop()
    end)
end


Groups.RageDamage:AddToggle("KillAuraOnHitToggle", {
    Text = "Damage Multiplier",
    Default = false,
    Callback = function(Value)
        setDamageMultiplierEnabled(Value)
    end
})

Groups.RageDamage:AddSlider("Input", {
    Text = "Multiplier",
    Default = 0,
    Min = 0,
    Max = 30,
    Rounding = 0,
    Callback = function(Value)
        state.enhancerMultiplier = Value
    end,
})



	do
		local DEBUG = false
		local originalRunAttack = nil
		local runAttackHooked = false
		local dashPatcherActive = false
		local dashPatcherInstalling = false
		local dashPatcherLastError = nil

		local function normalizeDashFunction(value)
			if typeof(value) == "function" then
				return value
			end
			if type(value) ~= "table" then
				return nil
			end

			for _, candidate in pairs(value) do
				if typeof(candidate) == "function" then
					return candidate
				end
			end
			return nil
		end

		local function scanner()
			local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
			local combat = playerScripts and playerScripts:FindFirstChild("Combat")
			local targetScript = combat and combat:FindFirstChild("Dash")
			if not targetScript then
				return nil
			end

			local signatures = {
				runAttack = { "DashPunch", "SetJumpOverride" },
				punchAnimation = { "StopAnimation", "PunchDash", "Action4" },
				vfx = { "PlayAtCFrame", "Heartbeat", "Ragdoll" },
			}
			local getEnvironment = getfenv or (debug and debug.getfenv)
			local getConstants = (debug and debug.getconstants) or getconstants
			local runAttackFunction
			local punchAnimationFunction
			local vfxFunction
			local runAttackMatches = {}
			local dashOwnedFunctions = {}

			if type(getgc) == "function"
				and type(getEnvironment) == "function"
				and debug and type(debug.getinfo) == "function" then
				local success, candidates = pcall(getgc, true)
				if success and type(candidates) == "table" then
					for _, candidate in pairs(candidates) do
						if typeof(candidate) == "function" then
							local environmentSuccess, environment = pcall(getEnvironment, candidate)
							if environmentSuccess and environment
								and environment.script == targetScript then
								dashOwnedFunctions[#dashOwnedFunctions + 1] = candidate
								local infoSuccess, info = pcall(debug.getinfo, candidate)
								local name = infoSuccess and info and info.name
								if name == "runAttack" then
									runAttackMatches[#runAttackMatches + 1] = candidate
								elseif name == "punchAnimation" and not punchAnimationFunction then
									punchAnimationFunction = candidate
								elseif name == "vfx" and not vfxFunction then
									vfxFunction = candidate
								end
							end
						end
					end

					if #runAttackMatches == 1 then
						runAttackFunction = runAttackMatches[1]
					elseif #runAttackMatches > 1 then
						local referenceCounts = table.create(#runAttackMatches, 0)
						for _, owner in ipairs(dashOwnedFunctions) do
							if typeof(owner) == "function"
								and debug and type(debug.getupvalues) == "function" then
								local upvalueSuccess, upvalues = pcall(debug.getupvalues, owner)
								if upvalueSuccess and type(upvalues) == "table" then
									for _, upvalue in pairs(upvalues) do
										for index, match in ipairs(runAttackMatches) do
											if upvalue == match then
												referenceCounts[index] += 1
											end
										end
									end
								end
							end
						end

						local bestIndex = 1
						for index = 2, #runAttackMatches do
							if referenceCounts[index] > referenceCounts[bestIndex] then
								bestIndex = index
							end
						end
						runAttackFunction = runAttackMatches[bestIndex]
					end
				end
			end

			if runAttackFunction and punchAnimationFunction and vfxFunction then
				return runAttackFunction, punchAnimationFunction, vfxFunction
			end

			local function belongsToDash(candidate)
				if type(getEnvironment) == "function" then
					local success, environment = pcall(getEnvironment, candidate)
					if success and environment and environment.script == targetScript then
						return true
					end
				end 

				if debug and type(debug.getinfo) == "function" then
					local success, info = pcall(debug.getinfo, candidate)
					local source = success and info and info.source
					if type(source) == "string"
						and string.find(source, targetScript:GetFullName(), 1, true) then
						return true
					end
				end

				if debug and type(debug.info) == "function" then
					local success, source = pcall(debug.info, candidate, "s")
					if success and type(source) == "string"
						and string.find(source, targetScript:GetFullName(), 1, true) then
						return true
					end
				end
				return false
			end

			local function hasSignature(candidate, signature)
				if type(getConstants) ~= "function" then return false end
				local success, constants = pcall(getConstants, candidate)
				if not success or type(constants) ~= "table" then return false end
				for _, expected in ipairs(signature) do
					if not table.find(constants, expected) then
						return false
					end
				end
				return true
			end

			local function getFunctionName(candidate)
				if debug and type(debug.getinfo) == "function" then
					local success, info = pcall(debug.getinfo, candidate)
					if success and info and type(info.name) == "string" then
						return info.name
					end
				end
				if debug and type(debug.info) == "function" then
					local success, name = pcall(debug.info, candidate, "n")
					if success and type(name) == "string" then
						return name
					end
				end
				return nil
			end

			local function findFiltered(name, signature)
				if type(filtergc) ~= "function" then return nil end
				local signatureFallback
				for _, filter in ipairs({
					{ Name = name, IgnoreExecutor = true },
					{ Constants = signature, IgnoreExecutor = true },
				}) do
					local success, matches = pcall(filtergc, "function", filter, false)
					if success then
						local candidates = typeof(matches) == "function" and { matches } or matches
						if type(candidates) == "table" then
							for _, candidate in pairs(candidates) do
								if typeof(candidate) == "function" then
									if belongsToDash(candidate) then
										return candidate
									end
									if not signatureFallback and hasSignature(candidate, signature) then
										signatureFallback = candidate
									end
								end
							end
						end
					end
				end
				return signatureFallback
			end

			runAttackFunction = runAttackFunction
				or findFiltered("runAttack", signatures.runAttack)
			punchAnimationFunction = punchAnimationFunction
				or findFiltered("punchAnimation", signatures.punchAnimation)
			vfxFunction = vfxFunction or findFiltered("vfx", signatures.vfx)

			if (not runAttackFunction or not punchAnimationFunction or not vfxFunction)
				and type(getgc) == "function" then
				local success, candidates = pcall(getgc, true)
				if success and type(candidates) == "table" then
					for _, candidate in pairs(candidates) do
						if typeof(candidate) == "function" then
							local name = getFunctionName(candidate)
							local sourceMatched = belongsToDash(candidate)
							local namesOnly = type(getConstants) ~= "function"
							if not runAttackFunction
								and ((name == "runAttack" and (sourceMatched or namesOnly))
									or hasSignature(candidate, signatures.runAttack)) then
								runAttackFunction = candidate
							elseif not punchAnimationFunction
								and ((name == "punchAnimation" and (sourceMatched or namesOnly))
									or hasSignature(candidate, signatures.punchAnimation)) then
								punchAnimationFunction = candidate
							elseif not vfxFunction
								and ((name == "vfx" and (sourceMatched or namesOnly))
									or hasSignature(candidate, signatures.vfx)) then
								vfxFunction = candidate
							end
						end
						if runAttackFunction and punchAnimationFunction and vfxFunction then
							break
						end
					end
				end
			end
			return normalizeDashFunction(runAttackFunction),
				normalizeDashFunction(punchAnimationFunction),
				normalizeDashFunction(vfxFunction)
		end
		
		local punchAnimation = nil
		local vfx = nil
		local dashCore = nil
		
		local protectedPatchedRunAttack = function(p_u_105, p_u_106, p107, p108)
			if not dashPatcherActive and type(originalRunAttack) == "function" then
				return originalRunAttack(p_u_105, p_u_106, p107, p108)
			end

			local v_u_1 = dashCore
			local v109 = v_u_1.Services.Camera.CFrame
			local v110 = os.clock()
			local v_u_111 = tostring(v110)
			local v112 = 0
			local v_u_113 = 0
			local v_u_114 = 0
			local v_u_115 = 0
			local v_u_116, v_u_117, v_u_118, v_u_119, v_u_120
			local v121, v122
			local v_u_13, v_u_12 = false, false
		
			local function v_u_135(p123, p124, p125, p126, p127)
				local v128 = v_u_1.Get("Combat", "Ragdoll").GetRagdollFrame(p123)
				local v129 = v_u_1.Get("Character", "FullCustomReplication").GetCFrame(p_u_105)
				local v130 = v_u_1.Get("Character", "FullCustomReplication").GetCFrame(p123)
				local v131 = not p125
				if not v131 then
					if v129 and v130 then
						local v132 = p124 + v129.Position.Y - v130.Position.Y
						v131 = math.abs(v132) < p125
					end
				end
				local v133 = not p126dw 
				if v133 then
					v128 = v133
				elseif v128 then
					v128 = v128.Velocity.Y < 0
				end
				local v134 = not p127
				if v134 then
					v130 = v134
				elseif v129 and v130 then
					v130 = v130.Position.Y > v129.Position.Y
				end
				if v131 then
					if not v128 then
						v130 = v128
					end
				else
					v130 = v131
				end
				v_u_120 = v130
				return v_u_120
			end
		
			local function v140(p136, p137)
				local v138 = v_u_1.Get("Combat", "Ragdoll").GetRagdollFrame(p136)
				local v139 = v_u_1.Get("Combat", "Ragdoll").UpVelocities[p136]
				if v138 then
					if v138.Velocity.Y < 0 and v139 then
						v139 = v139 > 1 and p137.CollisionGroup ~= "NoCharacterCollisions"
					else
						v139 = false
					end
				end
				return v139
			end
		
			local function v148(p141, p142, p143)
				if v_u_1.Library("Instance").Exists(p_u_106) then
					local v144, v145 = v_u_1.Get("Combat", "Hit").Box(nil, p_u_105, {
						Size = p141,
						Offset = p142,
						IgnoreJump = true,
						IgnoreRagdolls = "Ground",
						IgnoreKnockback = true,
						NoBaseValidation = true,
						RequireInFront = true,
						BlockHitsThroughWalls = true,
						CustomValidation = p143
					})
					v_u_117, v_u_116 = v144, v145
					local v146, v147 = v_u_1.Get("Combat", "Hit").Box(nil, p_u_105, {
						Size = p141,
						Offset = p142,
						IgnoreJump = true,
						IgnoreRagdolls = "Ground",
						IgnoreKnockback = true,
						RequireInFront = true,
						BlockHitsThroughWalls = true,
						CustomValidation = p143
					})
					v_u_119, v_u_118 = v146, v147
					return #v_u_116 > 0
				end
			end
		
			local v_u_149, v150, v151, v152 = v_u_119, v_u_114, v_u_113, v122
			local v_u_153, v_u_154, v155 = v_u_120, v121, nil
			
			local function v159(p156, p157)
				local v158 = not p156:GetAttribute("Ragdoll") or v_u_135(p156, 2, 0.25, true)
				if v158 then
					v158 = p157.CollisionGroup ~= "NoCharacterCollisions"
				end
				return v158
			end
		
			while true do
				task.wait()
				local v160 = v_u_1.Services.Camera.CFrame
				local _, v161, _ = v109:ToOrientation()
				local _, v162, _ = v160:ToOrientation()
				local v163 = v161 - v162
				local v164 = math.deg(v163)
				if v164 > 180 then
					v164 = v164 - 360
				elseif v164 < -180 then
					v164 = v164 + 360
				end
		
				v112 += v164
				v_u_113 = math.max(v151, v112)
				v_u_114 = math.min(v150, v112)
				v_u_115 = os.clock() - v110
				local v165 = p107 - v_u_115
		
				if v_u_115 > 0.2125 then
					v121 = v148(Vector3.new(1, 1, 1), CFrame.new(0, 7.5, -0.5), v140)
					v155 = v121 or v148(Vector3.new(5, 5, 4.5), CFrame.new(0, 0, -2), v159)
					v_u_154 = v121
				end
		
				if v155 or p108 < v_u_115 then
					local v_u_166 = v165 > 0 and true or v152
					local v167 = v155 or v148(Vector3.new(7.5, 5, 7), CFrame.new(0, 0, -2.75), v159)
					if v167 then
						v_u_1.Get("Character", "Move").SetJumpOverride("DashPunch", 0)
						task.delay(0.5, v_u_1.Get("Character", "Move").SetJumpOverride, "DashPunch", nil)
					end
		
					local function v188()
						local v182 = {
							Guarantees = v_u_149,
							Replace = function(p168)
								local v169 = v_u_1.Get("Combat", "Knockback").CharacterPresets[p168] == "Uppercut" and 0.375 or 0.2625
		
								local ok1, v170 = pcall(function() return v_u_1.Get("Combat", "Ragdoll").GetRagdoll(p168) end)
								if not ok1 then v170 = nil end
								local ok2, v170Frame = pcall(function() return v_u_1.Get("Combat", "Ragdoll").GetRagdollFrame(p168) end)
								if not ok2 then v170Frame = nil end
		
								local attrRagdoll = false
								if p168 and p168.GetAttribute then
									pcall(function() attrRagdoll = p168:GetAttribute("Ragdoll") end)
								end
		
								local isRagdolled = (v170 ~= nil) or (v170Frame ~= nil) or (attrRagdoll == true)
		
								local v172 = nil
								local ok4, gotCFrame = pcall(function() return p168 and v_u_1.Get("Character", "FullCustomReplication").GetCFrame(p168) end)
								if ok4 and gotCFrame then
									local tmp = p_u_106.CFrame:PointToObjectSpace(gotCFrame.Position)
									local v174 = tmp.X * 180 / 2
									v172 = p_u_106.CFrame * CFrame.Angles(0, math.rad(-math.clamp(v174, -180, 180)), 0)
								end
		
								local hasKB = false
								if p168 and p168.GetAttribute then
									local okKB, kbVal = pcall(function() return p168:GetAttribute("Knockback") end)
									if okKB and kbVal then hasKB = true end
								end
		
								if isRagdolled then
									if DEBUG then
										pcall(function()
											null(string.format("[Replace] RAGDOLL -> forcing {2,6} | elapsed=%.4f thr=%.4f hasKB=%s isRagdolled=%s", v_u_115, v169, tostring(hasKB), tostring(isRagdolled)))
										end)
									end
									return { ActionNumbers = {2, 6}, ForceDirection = v172 }
								end
		
								if v_u_115 < v169 then
									if p168 and p168.SetAttribute then
										pcall(function() p168:SetAttribute("Knockback", false) end)
									end
									if DEBUG then
										pcall(function()
											null(string.format("[Replace] EARLY non-ragdoll -> forcing {1,6} (no KB) | elapsed=%.4f thr=%.4f hasKB=%s", v_u_115, v169, tostring(hasKB)))
										end)
									end
									return { ActionNumbers = {1, 6}, ForceDirection = nil }
								end
		
								local v179
								if v_u_113 - v_u_114 > 180 then
									v179 = not v170 or v_u_135(p168, 0, 2, nil, true)
								else
									v179 = false
								end
								local v180 = false
								local v181 = v_u_166
								if v181 then v181 = not v170 end
		
								if v180 then
									if v170 then v170 = v_u_154 end
								else
									v170 = v180
								end
								if v180 then v180 = not v170 end
		
								if v_u_115 >= v169 then
									pcall(function()
										if p168 and p168.SetAttribute then p168:SetAttribute("Knockback", false) end
									end)
								end
		
								local pick = 1
								if hasKB then pick = 5
								elseif v181 then pick = 4
								elseif v180 then pick = 3
								elseif v170 then pick = 2
								else pick = 1
								end
		
								if DEBUG then
									pcall(function()
										null(string.format("[Replace] FALLBACK -> pick=%d | elapsed=%.4f thr=%.4f hasKB=%s isRagdolled=%s", pick, v_u_115, v169, tostring(hasKB), tostring(isRagdolled)))
									end)
								end
		
								return { ActionNumbers = { pick, 6 }, ForceDirection = v181 and v172 }
							end,
							UseFromCFrame = v_u_166 and p_u_106.CFrame * CFrame.new(0, 0, -2) or nil
						}
		
						task.wait(0.15)
						v_u_12 = true
						local v183, v184, _, _, v185 = v_u_1.Get("Combat", "Action").Event(nil, p_u_105, "PunchDash", v_u_111, v182, 0)
						if v183 then
							vfx("DashHit", v183, p_u_106.Position)
							v_u_1.Get("Camera", "Shake").Shake(nil, nil, {
								Amplitude = 1.25,
								Frequency = 0.0875,
								FadeInTime = 0.025,
								FadeOutTime = 0.5
							}, nil, p_u_105, table.unpack(v184))
						end
						local v186 = false
						for _, v187 in v185 and (v185.BlockedCharacters or {}) or {} do
							if not table.find(v185.HitCharacters, v187) then
								v186 = true
							end
						end
						v_u_13 = v186
						v_u_12 = false
					end
		
					task.spawn(v188)
					if v165 > 0 then
						v_u_1.Services.Run.Heartbeat:Wait()
						task.wait(v165 + 0.025)
					end
					task.spawn(punchAnimation, p_u_105, v_u_111)
					return v165 > 0, v167
				end
				v150, v151, v109 = v_u_114, v_u_113, v160
			end
		end
		local patchedRunAttack = function(p_u_105, p_u_106, p107, p108)
			return protectedPatchedRunAttack(p_u_105, p_u_106, p107, p108)
		end
		
		local targetRunAttackFunc = nil
	
	local function enableLegitKombat()
		if runAttackHooked then
			dashPatcherActive = true
			return true
		end
		if type(hookfunction) ~= "function" then
			dashPatcherLastError = "hookfunction is unavailable"
			return false
		end

		if dashPatcherInstalling then
			local deadline = os.clock() + 2
			repeat
				task.wait()
			until runAttackHooked or not dashPatcherInstalling or os.clock() >= deadline
			return runAttackHooked
		end

		dashPatcherInstalling = true
		dashPatcherLastError = nil
		if not dashCore then
			local loaded, core = RunWithIdentity(8, function()
				local module = ReplicatedStorage:WaitForChild("Core", 10)
				assert(module, "Core module is unavailable")
				return require(module)
			end)
			if not loaded or type(core) ~= "table" or type(core.Services) ~= "table"
				or type(core.Get) ~= "function" or type(core.Library) ~= "function" then
				dashPatcherLastError = "Core initialization failed: " .. (not loaded and tostring(core) or "invalid module interface")
				dashPatcherInstalling = false
				return false
			end
			dashCore = core
		end

		for attempt = 1, 15 do
			targetRunAttackFunc, punchAnimation, vfx = scanner()
			targetRunAttackFunc = normalizeDashFunction(targetRunAttackFunc)
			punchAnimation = normalizeDashFunction(punchAnimation)
			vfx = normalizeDashFunction(vfx)
			if targetRunAttackFunc and punchAnimation and vfx then
				local hookTarget = targetRunAttackFunc
				local hookReplacement = patchedRunAttack
				if typeof(hookTarget) ~= "function"
					or typeof(hookReplacement) ~= "function" then
					dashPatcherLastError = "invalid Dash hook closure"
					break
				end

				local environment = getgenv and getgenv() or _G
				if type(isfunctionhooked) == "function"
					and type(restorefunction) == "function" then
					local statusSuccess, alreadyHooked = pcall(isfunctionhooked, hookTarget)
					if statusSuccess and alreadyHooked then
						local restoreSuccess = pcall(restorefunction, hookTarget)
						if restoreSuccess then
							environment.LegitKombatEnabled = false
						end
					end
				end

				local hookSuccess, returnedOriginal = pcall(function()
					return hookfunction(hookTarget, hookReplacement)
				end)
				if hookSuccess then
					originalRunAttack = normalizeDashFunction(returnedOriginal)
					if originalRunAttack then
						runAttackHooked = true
						break
					end
					if type(restorefunction) == "function" then
						pcall(restorefunction, hookTarget)
					end
					dashPatcherLastError = "hookfunction did not return the original closure"
				else
					dashPatcherLastError = tostring(returnedOriginal)
				end
			else
				local missing = {}
				if not targetRunAttackFunc then missing[#missing + 1] = "runAttack" end
				if not punchAnimation then missing[#missing + 1] = "punchAnimation" end
				if not vfx then missing[#missing + 1] = "vfx" end
				dashPatcherLastError = "missing Dash closures: " .. table.concat(missing, ", ")
			end

			if attempt < 15 then
				task.wait(0.1)
			end
		end

		dashPatcherInstalling = false
		if runAttackHooked then
			dashPatcherActive = true
			if getgenv then
				getgenv().LegitKombatEnabled = true
			end
		end
		return runAttackHooked
	end
	
	local function disableLegitKombat()
		dashPatcherActive = false
		if not runAttackHooked or not originalRunAttack or not targetRunAttackFunc then return end
		local hookTarget = normalizeDashFunction(targetRunAttackFunc)
		local restoreClosure = normalizeDashFunction(originalRunAttack)
		if not hookTarget or not restoreClosure then return end
		local success = pcall(function()
			return hookfunction(hookTarget, restoreClosure)
		end)
		if not success then return end
		runAttackHooked = false
		if getgenv then
			getgenv().LegitKombatEnabled = false
		end
		targetRunAttackFunc = nil
		originalRunAttack = nil
	end

	state.EnableDashPatcher = function()
		return enableLegitKombat()
	end
	state.DisableDashPatcher = disableLegitKombat
	state.IsDashPatcherEnabled = function()
		return runAttackHooked and dashPatcherActive
	end
	state.GetDashPatcherError = function()
		return dashPatcherLastError
	end
	local dashPatcherConsumers = {}
	state.AcquireDashPatcher = function(owner)
		local key = tostring(owner or "Anonymous")
		dashPatcherConsumers[key] = true
		enableLegitKombat()
		if runAttackHooked then return true end
		dashPatcherConsumers[key] = nil
		return false
	end
	state.ReleaseDashPatcher = function(owner)
		dashPatcherConsumers[tostring(owner or "Anonymous")] = nil
		if next(dashPatcherConsumers) ~= nil then return end

		local helperToggle = Library.Toggles and Library.Toggles.DashPatcherHelperToggle
		if helperToggle and helperToggle.Value == true then return end
		dashPatcherActive = false
	end
	state.HasDashPatcherConsumers = function()
		return next(dashPatcherConsumers) ~= nil
	end

	local function getSharedDashRuntime()
		local cached = state.DashRuntimeCache
		if type(cached) == "table"
			and type(cached.Core) == "table"
			and type(cached.Input) == "table" then
			return cached.Core, cached.Input
		end

		local success, core = RunWithIdentity(8, function()
			return require(ReplicatedStorage:WaitForChild("Core"))
		end)
		if not success or type(core) ~= "table" then return nil end

		local inputSuccess, input = pcall(core.Library, "Input")
		if not inputSuccess or type(input) ~= "table" then return nil end

		state.DashRuntimeCache = {
			Core = core,
			Input = input,
		}
		return core, input
	end

	local function getSharedDashCooldowns()
		local getEnvironment = getsenv or (debug and debug.getsafeenv)
		local getUpvalue = debug and debug.getupvalue
		if type(getUpvalue) ~= "function" then
			state.DashCooldownCache = nil
			state.DashCooldownSourceScript = nil
			state.DashCooldownSourceFunction = nil
			return nil
		end

		local combat = LocalPlayer:FindFirstChild("PlayerScripts")
		combat = combat and combat:FindFirstChild("Combat")
		local dashScript = combat and combat:FindFirstChild("Dash")
		if not dashScript then
			state.DashCooldownCache = nil
			state.DashCooldownSourceScript = nil
			state.DashCooldownSourceFunction = nil
			return nil
		end

		local environmentSuccess, useCooldown = pcall(function()
			if type(getEnvironment) ~= "function" then return nil end
			local environment = getEnvironment(dashScript)
			return environment and environment.useCooldown
		end)
		if not environmentSuccess or type(useCooldown) ~= "function" then
			if state.DashCooldownSourceScript == dashScript
				and state.DashCooldownLookupCharacter == LocalPlayer.Character
				and type(state.DashCooldownSourceFunction) == "function" then
				useCooldown = state.DashCooldownSourceFunction
				environmentSuccess = true
			elseif type(filtergc) == "function" and type(getfenv) == "function"
				and os.clock() >= (state.DashCooldownNextLookup or 0) then
				state.DashCooldownNextLookup = os.clock() + 1
				local found, matches = pcall(filtergc, "function", {
					Name = "useCooldown",
					Constants = { "Dash", "Evasive" },
				}, false)
				if found and type(matches) == "table" then
					for _, candidate in ipairs(matches) do
						local valid, environment = pcall(getfenv, candidate)
						if valid and type(environment) == "table" and environment.script == dashScript then
							useCooldown = candidate
							environmentSuccess = true
							break
						end
					end
				end
			end
		end
		if not environmentSuccess or type(useCooldown) ~= "function" then
			state.DashCooldownCache = nil
			state.DashCooldownSourceScript = nil
			state.DashCooldownSourceFunction = nil
			return nil
		end

		local success, cooldowns = pcall(getUpvalue, useCooldown, 3)
		if success and type(cooldowns) == "table" then
			state.DashCooldownCache = cooldowns
			state.DashCooldownSourceScript = dashScript
			state.DashCooldownSourceFunction = useCooldown
			state.DashCooldownLookupCharacter = LocalPlayer.Character
			return cooldowns
		end
		state.DashCooldownCache = nil
		state.DashCooldownSourceScript = nil
		state.DashCooldownSourceFunction = nil
		return nil
	end

	state.DashCooldownFallbacks = state.DashCooldownFallbacks or {}

	local function getSharedDashCooldownDuration(cooldownName)
		local baseDuration = cooldownName == "Side" and 2 or 5
		local cooldownSetting = Folders.Cooldowns:FindFirstChild("Dash")
		local multiplier = cooldownSetting and tonumber(cooldownSetting.Value) or 100
		return baseDuration * math.max(multiplier, 0) / 100
	end

	local function markSharedDashCooldown(cooldownName, duration)
		cooldownName = cooldownName or "Action"
		local expiresAt = os.clock()
			+ (tonumber(duration) or getSharedDashCooldownDuration(cooldownName))
		state.DashCooldownFallbacks[cooldownName] = math.max(
			state.DashCooldownFallbacks[cooldownName] or 0,
			expiresAt
		)
	end

	local function isSharedDashCooldownActive(cooldownName)
		cooldownName = cooldownName or "Action"
		local cooldowns = getSharedDashCooldowns()
		local value = type(cooldowns) == "table" and cooldowns[cooldownName] or nil
		local active = type(value) == "number" and value > 0
			or value ~= nil and value ~= false

		if active then
			return true, true
		end

		local fallbackUntil = state.DashCooldownFallbacks[cooldownName] or 0
		if os.clock() < fallbackUntil then
			return true, type(cooldowns) == "table"
		end
		state.DashCooldownFallbacks[cooldownName] = nil
		if type(cooldowns) ~= "table" then
			return true, false
		end
		return false, type(cooldowns) == "table"
	end

	state.MarkDashCooldown = markSharedDashCooldown
	state.IsDashCooldownActive = isSharedDashCooldownActive
	state.GetDashRuntime = getSharedDashRuntime
	state.GetDashCooldowns = getSharedDashCooldowns

		local autoBoneDash = {
		Enabled = false,
		Range = 11,
		TriggerPunch = 2,
		Busy = false,
		Generation = 0,
		LastAttempt = 0,
		Input = nil,
		Core = nil,
		AimMethod = "Character",
		CameraBindingName = "BoneDashRotation",
		TargetLockBindingName = "BoneDashTargetLock",
		PreSpinTime = 0.06,
		SpinTime = 0.50,
		TargetLockTime = 0.30,
		SpinSpeed = math.rad(2880),
		SpinHookActive = false,
		SpinHookRotation = CFrame.identity,
		SpinHookLockPosition = false,
		SpinHookPosition = nil,
		LockHumanoid = nil,
		PreviousAutoRotate = nil,
		ValidateHookInstalled = false,
		AnimationConnection = nil,
		CharacterConnection = nil,
		CharacterRemovingConnection = nil,
		DashCooldowns = nil,
		LastCooldownNotification = -math.huge,
			OwnsDashPatcher = false,
		}
		local autoBoneDashToggle

		local function resetAutoBoneDashToggle()
			task.defer(function()
				if autoBoneDashToggle and autoBoneDashToggle.Value == true then
					pcall(autoBoneDashToggle.SetValue, autoBoneDashToggle, false)
				end
			end)
		end

	local boneDashPunchAnimations = {
		["15264724956"] = 2,
		["16348998201"] = 2,
		["17236199537"] = 2,
		["17358464854"] = 2,
		["19001387048"] = 2,
		["77014026651037"] = 2,
		["107537565801912"] = 2,
		["91933199624121"] = 2,
		["15264726664"] = 3,
		["16348999613"] = 3,
		["17236202520"] = 3,
		["17358465981"] = 3,
		["19001388467"] = 3,
		["121652485274014"] = 3,
		["127332468407749"] = 3,
		["139181088940711"] = 3,
	}

	local boneDashHitFrames = {
		Gon = { [2] = 10, [3] = 11 },
		Nanami = { [2] = 13, [3] = 11 },
		Mob = { [2] = 11, [3] = 14 },
		Sukuna = { [2] = 10, [3] = 13 },
		SukunaUltimate = { [2] = 12, [3] = 8 },
		Stark = { [2] = 17, [3] = 17 },
	}

	local function getBoneDashAnimationIndex(track)
		local animation = track and track.Animation
		local animationId = animation and animation.AnimationId
		local numericId = type(animationId) == "string"
			and string.match(animationId, "%d+$")
			or nil
		return numericId and boneDashPunchAnimations[numericId] or nil
	end

	local function getBoneDashImpactDelay(punchIndex)
		local characterName = "Gon"
		local data = LocalPlayer:FindFirstChild("Data")
		local characterValue = data and data:FindFirstChild("Character")
		if characterValue and type(characterValue.Value) == "string" then
			characterName = characterValue.Value
		end

		local info = LocalPlayer:FindFirstChild("Info")
		local transform = info and info:FindFirstChild("Transform")
		if characterName == "Sukuna" and transform and transform.Value then
			characterName = "SukunaUltimate"
		end

		local frameData = boneDashHitFrames[characterName]
		local hitFrame = frameData and frameData[punchIndex]
			or (punchIndex == 3 and 13 or 12)

		local meleeMultiplier = 100
		local settings = ReplicatedStorage:FindFirstChild("Settings")
		local multipliers = settings and settings:FindFirstChild("Multipliers")
		local meleeSpeed = multipliers and multipliers:FindFirstChild("MeleeSpeed")
		if meleeSpeed and type(meleeSpeed.Value) == "number" then
			meleeMultiplier = meleeSpeed.Value
		end

		local animationSpeed = math.max((meleeMultiplier / 100) * 1.1, 0.1)
		return math.clamp(hitFrame / animationSpeed / 60 + 0.015, 0.08, 0.3)
	end

	local function getBoneDashCooldowns()
		local cooldowns = getSharedDashCooldowns()
		autoBoneDash.DashCooldowns = cooldowns
		return cooldowns
	end

	local function isBoneDashCooldownActive(value)
		if type(value) == "number" then
			return value > 0
		end
		return value ~= nil and value ~= false
	end

	local function isBoneDashOnCooldown(includeSide)
		local checker = state.IsDashCooldownActive
		if type(checker) == "function" then
			local actionActive = checker("Action")
			local sideActive = includeSide and checker("Side") or false
			return actionActive or sideActive
		end
		local cooldowns = getBoneDashCooldowns()
		if not cooldowns then return true end
		return isBoneDashCooldownActive(cooldowns.Action)
			or (includeSide and isBoneDashCooldownActive(cooldowns.Side))
	end

	local function notifyBoneDashCooldown()
		local now = os.clock()
		if now - autoBoneDash.LastCooldownNotification < 1 then return end
		autoBoneDash.LastCooldownNotification = now
		Library:Notify("Bone Dash cancelled: dash is on cooldown.", 3)
	end

	local function acquireBoneDashPatcher()
		if autoBoneDash.OwnsDashPatcher then
			local isEnabled = state.IsDashPatcherEnabled
			if type(isEnabled) == "function" and isEnabled() == true then
				return true
			end
			autoBoneDash.OwnsDashPatcher = false
		end

		local acquire = state.AcquireDashPatcher
		if type(acquire) ~= "function" then return false end
		local success, enabled = pcall(acquire, "BoneDash")
		if success and enabled == true then
			autoBoneDash.OwnsDashPatcher = true
			return true
		end
		return false
	end

	local function releaseBoneDashPatcher()
		if not autoBoneDash.OwnsDashPatcher then return end
		autoBoneDash.OwnsDashPatcher = false
		local release = state.ReleaseDashPatcher
		if type(release) == "function" then
			pcall(release, "BoneDash")
		end
	end

	local function getBoneDistance(firstRoot, secondRoot)
		if not firstRoot or not secondRoot then return math.huge end
		local firstPosition = firstRoot.Position
		local secondPosition = secondRoot.Position
		if typeof(firstPosition) ~= "Vector3"
			or typeof(secondPosition) ~= "Vector3" then
			return math.huge
		end
		return (firstPosition - secondPosition).Magnitude
	end

	local function getBoneFlatDirection(fromRoot, toRoot)
		if not fromRoot or not toRoot then return nil end
		local delta = toRoot.Position - fromRoot.Position
		local flat = Vector3.new(delta.X, 0, delta.Z)
		return flat.Magnitude > 0.001 and flat.Unit or nil
	end

	local function installBoneDashValidateHook(core)
		if autoBoneDash.ValidateHookInstalled then return true end
		if not SharedRuntime:EnsureValidateHook(core) then return false end

		SharedRuntime:SetValidateConsumer("BoneDash", function(cframe)
			if autoBoneDash.Enabled
				and autoBoneDash.SpinHookActive
				and autoBoneDash.AimMethod == "Character"
				and typeof(cframe) == "CFrame" then
				local position = cframe.Position
				if autoBoneDash.SpinHookLockPosition
					and typeof(autoBoneDash.SpinHookPosition) == "Vector3" then
					position = autoBoneDash.SpinHookPosition
				end
				cframe = CFrame.new(position) * autoBoneDash.SpinHookRotation
			end
			return cframe
		end)
		autoBoneDash.ValidateHookInstalled = true
		return true
	end

	local function restoreBoneDashValidateHook()
		autoBoneDash.SpinHookActive = false
		autoBoneDash.SpinHookRotation = CFrame.identity
		autoBoneDash.SpinHookLockPosition = false
		autoBoneDash.SpinHookPosition = nil
		SharedRuntime:RemoveValidateConsumer("BoneDash")
		autoBoneDash.ValidateHookInstalled = false
	end

	local function ensureBoneDashValidateHook()
		if autoBoneDash.ValidateHookInstalled then return true end

		local core = autoBoneDash.Core
		if type(core) ~= "table" then
			local success, result = RunWithIdentity(8, function()
				return require(ReplicatedStorage:WaitForChild("Core"))
			end)
			if not success or type(result) ~= "table" then return false end
			core = result
			autoBoneDash.Core = result
		end

		return installBoneDashValidateHook(core)
	end

	local function getBoneTargetParts(character)
		if not character or character == LocalPlayer.Character then return nil end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		local health = humanoid and (humanoid:GetAttribute("Health") or humanoid.Health) or 0
		if not humanoid or not root or health <= 0 then return nil end
		return humanoid, root
	end

	local function findBoneDashTarget(localRoot)
		local closestCharacter
		local closestRoot
		local maximumDistance = math.clamp(autoBoneDash.Range, 5, 14)
		local closestDistanceSquared = maximumDistance * maximumDistance
		local characters = workspace:FindFirstChild("Characters")
		if not characters then return nil end
		local lookVector = localRoot.CFrame.LookVector
		local facing = Vector3.new(lookVector.X, 0, lookVector.Z)
		local facingUnit = facing.Magnitude > 0.001 and facing.Unit or nil

		local function consider(character)
			local _, targetRoot = getBoneTargetParts(character)
			if not targetRoot then return end

			local offset = targetRoot.Position - localRoot.Position
			local distanceSquared = offset:Dot(offset)
			if distanceSquared > closestDistanceSquared then return end
			local flat = Vector3.new(offset.X, 0, offset.Z)
			if flat.Magnitude <= 0.001 then return end
			if facingUnit and facingUnit:Dot(flat.Unit) < 0.1 then return end

			closestCharacter = character
			closestRoot = targetRoot
			closestDistanceSquared = distanceSquared
		end

		for _, folderName in ipairs({ "Players", "NPCs" }) do
			local folder = characters:FindFirstChild(folderName)
			if folder then
				for _, character in ipairs(folder:GetChildren()) do
					if character:IsA("Model") then
						consider(character)
					end
				end
			end
		end

		return closestCharacter, closestRoot, math.sqrt(closestDistanceSquared)
	end

	local function releaseBoneDashInput()
		local input = autoBoneDash.Input
		if input and type(input.KeyUpInput) == "function" then
			pcall(input.KeyUpInput, "Dash")
			pcall(input.KeyUpInput, "W")
		end
	end

	local function dispatchBoneDash(input)
		pcall(input.KeyDownInput, "Dash")
		RunService.Heartbeat:Wait()
		pcall(input.KeyUpInput, "Dash")
	end

	local function waitForBoneDashTime(valid, duration)
		local deadline = os.clock() + duration
		while valid() and os.clock() < deadline do
			RunService.Heartbeat:Wait()
		end
		return valid()
	end

	local function stopBoneDashCamLock()
		pcall(RunService.UnbindFromRenderStep, RunService, autoBoneDash.CameraBindingName)
		pcall(RunService.UnbindFromRenderStep, RunService, autoBoneDash.TargetLockBindingName)
		autoBoneDash.SpinHookActive = false
		autoBoneDash.SpinHookRotation = CFrame.identity
		autoBoneDash.SpinHookLockPosition = false
		autoBoneDash.SpinHookPosition = nil
		if autoBoneDash.LockHumanoid and autoBoneDash.LockHumanoid.Parent
			and autoBoneDash.PreviousAutoRotate ~= nil then
			pcall(function()
				autoBoneDash.LockHumanoid.AutoRotate = autoBoneDash.PreviousAutoRotate
			end)
		end
		autoBoneDash.LockHumanoid = nil
		autoBoneDash.PreviousAutoRotate = nil
	end

	local function performAutoBoneDash(generation, target, targetRoot)
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local localRoot = character and character:FindFirstChild("HumanoidRootPart")
		local input = autoBoneDash.Input
		if not humanoid or not localRoot or not input
			or type(input.KeyDownInput) ~= "function"
			or type(input.KeyUpInput) ~= "function" then
			autoBoneDash.Busy = false
			return
		end

		local function valid()
			local targetHumanoid, currentTargetRoot = getBoneTargetParts(target)
			return autoBoneDash.Enabled
				and autoBoneDash.Generation == generation
				and character == LocalPlayer.Character
				and humanoid.Parent ~= nil
				and (humanoid:GetAttribute("Health") or humanoid.Health) > 0
				and targetHumanoid ~= nil
				and currentTargetRoot == targetRoot
		end

		if not valid() or _G.Dash or _G.Block or _G.AbilityActive then
			humanoid:Move(Vector3.zero, false)
			autoBoneDash.Busy = false
			return
		end
		if isBoneDashOnCooldown(false) then
			notifyBoneDashCooldown()
			humanoid:Move(Vector3.zero, false)
			autoBoneDash.Busy = false
			return
		end

		stopBoneDashCamLock()
		local camera = workspace.CurrentCamera
		if not camera then
			autoBoneDash.Busy = false
			return
		end

		local spinMethod = autoBoneDash.AimMethod
		if spinMethod == "Character" and not ensureBoneDashValidateHook() then
			Library:Notify("Bone Dash cancelled: rotation hook is unavailable.", 3)
			humanoid:Move(Vector3.zero, false)
			autoBoneDash.Busy = false
			return
		end
		local baseCameraRotation = camera.CFrame.Rotation
		local _, baseRootYaw = localRoot.CFrame:ToOrientation()
		local spinAngle = 0
		local forceForward = false
		local spinStartedAt = os.clock()

		if spinMethod == "Character" then
			autoBoneDash.LockHumanoid = humanoid
			autoBoneDash.PreviousAutoRotate = humanoid.AutoRotate
			humanoid.AutoRotate = false
			autoBoneDash.SpinHookActive = autoBoneDash.ValidateHookInstalled
		end

		local spinPriority = spinMethod == "Character"
			and Enum.RenderPriority.Last.Value
			or Enum.RenderPriority.Camera.Value + 2
		local bindSuccess = pcall(
			RunService.BindToRenderStep,
			RunService,
			autoBoneDash.CameraBindingName,
			spinPriority,
			function(deltaTime)
				if not valid() then return end
				spinAngle += autoBoneDash.SpinSpeed * deltaTime

				local lookVector
				if spinMethod == "Character" then
					local currentCamera = workspace.CurrentCamera
					if not currentCamera then return end
					local cameraLook = currentCamera.CFrame.LookVector
					local flatCameraLook = Vector3.new(cameraLook.X, 0, cameraLook.Z)
					if flatCameraLook.Magnitude <= 0.001 then return end
					flatCameraLook = flatCameraLook.Unit

					if forceForward then
						local forwardCFrame = CFrame.lookAt(
							localRoot.Position,
							localRoot.Position + flatCameraLook,
							Vector3.yAxis
						)
						autoBoneDash.SpinHookRotation = forwardCFrame.Rotation
						localRoot.CFrame = forwardCFrame
					else
						local rotation = CFrame.Angles(0, baseRootYaw + spinAngle, 0)
						autoBoneDash.SpinHookRotation = rotation
						localRoot.CFrame = CFrame.new(localRoot.Position) * rotation
					end
					lookVector = flatCameraLook
				else
					local currentCamera = workspace.CurrentCamera
					if not currentCamera then return end
					currentCamera.CFrame = CFrame.new(currentCamera.CFrame.Position)
						* CFrame.Angles(0, spinAngle, 0)
						* baseCameraRotation
					lookVector = currentCamera.CFrame.LookVector
				end

				local flatDirection = Vector3.new(lookVector.X, 0, lookVector.Z)
				if flatDirection.Magnitude > 0.001 then
					humanoid:Move(flatDirection.Unit, false)
				end
			end
		)
		if not bindSuccess then
			stopBoneDashCamLock()
			humanoid:Move(Vector3.zero, false)
			autoBoneDash.Busy = false
			return
		end

		if not waitForBoneDashTime(valid, autoBoneDash.PreSpinTime) then
			stopBoneDashCamLock()
			humanoid:Move(Vector3.zero, false)
			autoBoneDash.Busy = false
			return
		end
		if isBoneDashOnCooldown(false) then
			notifyBoneDashCooldown()
			stopBoneDashCamLock()
			humanoid:Move(Vector3.zero, false)
			autoBoneDash.Busy = false
			return
		end

		if spinMethod == "Character" then
			forceForward = true
			RunService.RenderStepped:Wait()
			RunService.RenderStepped:Wait()
			autoBoneDash.SpinHookPosition = localRoot.Position
			autoBoneDash.SpinHookLockPosition = autoBoneDash.ValidateHookInstalled
		end
		pcall(input.KeyDownInput, "W")
		local dashDeadline = os.clock() + 0.20
		repeat
			dispatchBoneDash(input)
			RunService.Heartbeat:Wait()
		until not valid()
			or _G.Dash
			or character:GetAttribute("Dash") ~= nil
			or os.clock() >= dashDeadline
		pcall(input.KeyUpInput, "W")
		forceForward = false

		local remainingSpinTime = math.max(
			0,
			autoBoneDash.SpinTime - (os.clock() - spinStartedAt)
		)
		waitForBoneDashTime(valid, remainingSpinTime)
		stopBoneDashCamLock()
		humanoid:Move(Vector3.zero, false)

		if spinMethod == "Character" and targetRoot.Parent then
			local direction = getBoneFlatDirection(localRoot, targetRoot)
			if direction then
				localRoot.CFrame = CFrame.lookAt(
					localRoot.Position,
					localRoot.Position + direction,
					Vector3.yAxis
				)
			end
		elseif valid() then
			local lockSuccess = pcall(
				RunService.BindToRenderStep,
				RunService,
				autoBoneDash.TargetLockBindingName,
				Enum.RenderPriority.Camera.Value + 2,
				function()
					if not valid() then return end
					local currentCamera = workspace.CurrentCamera
					if not currentCamera then return end
					local direction = targetRoot.Position - currentCamera.CFrame.Position
					if direction.Magnitude > 0.001 then
						currentCamera.CFrame = CFrame.lookAt(
							currentCamera.CFrame.Position,
							targetRoot.Position,
							Vector3.yAxis
						)
					end
				end
			)
			if lockSuccess then
				waitForBoneDashTime(valid, autoBoneDash.TargetLockTime)
			end
		end

		pcall(RunService.UnbindFromRenderStep, RunService, autoBoneDash.TargetLockBindingName)
		autoBoneDash.Busy = false
	end

	local function onBoneDashAnimation(track)
		if not autoBoneDash.Enabled or autoBoneDash.Busy then return end
		local punchIndex = getBoneDashAnimationIndex(track)
		if punchIndex ~= autoBoneDash.TriggerPunch then return end
		if not acquireBoneDashPatcher() then
			Library:Notify("Bone Dash cancelled: Dash Patcher is unavailable.", 3)
			return
		end
		if isBoneDashOnCooldown(false) then
			notifyBoneDashCooldown()
			return
		end

		local now = os.clock()
		if now - autoBoneDash.LastAttempt < 0.65 then return end
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local localRoot = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not localRoot
			or (humanoid:GetAttribute("Health") or humanoid.Health) <= 0
			or character:GetAttribute("Ragdoll") or character:GetAttribute("Knockback")
			or _G.Dash or _G.Block or _G.AbilityActive then
			return
		end

		autoBoneDash.LastAttempt = now
		autoBoneDash.Busy = true
		local generation = autoBoneDash.Generation
		local impactDelay = getBoneDashImpactDelay(punchIndex)

		task.spawn(function()
			local deadline = os.clock() + impactDelay
			while autoBoneDash.Enabled
				and autoBoneDash.Generation == generation
				and character == LocalPlayer.Character
				and os.clock() < deadline do
				RunService.Heartbeat:Wait()
			end

			if not autoBoneDash.Enabled
				or autoBoneDash.Generation ~= generation
				or character ~= LocalPlayer.Character then
				autoBoneDash.Busy = false
				return
			end

			local currentHumanoid = character:FindFirstChildOfClass("Humanoid")
			local currentRoot = character:FindFirstChild("HumanoidRootPart")
			if not currentHumanoid or not currentRoot
				or (currentHumanoid:GetAttribute("Health") or currentHumanoid.Health) <= 0 then
				autoBoneDash.Busy = false
				return
			end

			local target, targetRoot = findBoneDashTarget(currentRoot)
			if not targetRoot then
				autoBoneDash.Busy = false
				return
			end

			local success = pcall(performAutoBoneDash, generation, target, targetRoot)
			if not success then
				releaseBoneDashInput()
				stopBoneDashCamLock()
				pcall(currentHumanoid.Move, currentHumanoid, Vector3.zero, false)
			end
			autoBoneDash.Busy = false
		end)
	end

	local function bindAutoBoneDashCharacter(character)
		if autoBoneDash.AnimationConnection then
			autoBoneDash.AnimationConnection:Disconnect()
			autoBoneDash.AnimationConnection = nil
		end
		if not autoBoneDash.Enabled or not character then return end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
			or character:WaitForChild("Humanoid", 5)
		if humanoid then
			autoBoneDash.AnimationConnection = humanoid.AnimationPlayed:Connect(onBoneDashAnimation)
		end
	end

	local function setAutoBoneDash(enabled)
		autoBoneDash.Enabled = enabled
		autoBoneDash.Generation += 1
		autoBoneDash.Busy = false
		releaseBoneDashInput()
		stopBoneDashCamLock()

		if enabled then
			getBoneDashCooldowns()
			local core, input = getSharedDashRuntime()
			if not core or not input then
				autoBoneDash.Enabled = false
				resetAutoBoneDashToggle()
				return
			end
			autoBoneDash.Core = core
			if not acquireBoneDashPatcher() then
				autoBoneDash.Enabled = false
				resetAutoBoneDashToggle()
				local getError = state.GetDashPatcherError
				local reason = type(getError) == "function" and getError() or nil
				Library:Notify(
					"Bone Dash unavailable: " .. tostring(reason or "Dash Patcher could not be installed"),
					4
				)
				return
			end
			installBoneDashValidateHook(core)

			autoBoneDash.Input = input
			bindAutoBoneDashCharacter(LocalPlayer.Character)
			if not autoBoneDash.CharacterConnection then
				autoBoneDash.CharacterConnection = LocalPlayer.CharacterAdded:Connect(function(character)
					stopBoneDashCamLock()
					autoBoneDash.Busy = false
					bindAutoBoneDashCharacter(character)
				end)
			end
			if not autoBoneDash.CharacterRemovingConnection then
				autoBoneDash.CharacterRemovingConnection = LocalPlayer.CharacterRemoving:Connect(function()
					local cooldowns = getBoneDashCooldowns()
					if cooldowns and isBoneDashCooldownActive(cooldowns.Action) then
						markSharedDashCooldown("Action")
					end
				end)
			end
		else
			restoreBoneDashValidateHook()
			releaseBoneDashPatcher()
			if autoBoneDash.AnimationConnection then
				autoBoneDash.AnimationConnection:Disconnect()
				autoBoneDash.AnimationConnection = nil
			end
			if autoBoneDash.CharacterConnection then
				autoBoneDash.CharacterConnection:Disconnect()
				autoBoneDash.CharacterConnection = nil
			end
			if autoBoneDash.CharacterRemovingConnection then
				autoBoneDash.CharacterRemovingConnection:Disconnect()
				autoBoneDash.CharacterRemovingConnection = nil
			end
			autoBoneDash.Input = nil
		end
	end
		
	local dashPatcherHelperToggle
	dashPatcherHelperToggle = Groups.LegitFinishers:AddToggle("DashPatcherHelperToggle", {
		Text = "Dash Patcher helper",
		Default = false,
		Callback = function(value)
			if value then
				enableLegitKombat()
				if not runAttackHooked then
					task.defer(function()
						if dashPatcherHelperToggle
							and dashPatcherHelperToggle.Value == true then
							pcall(
								dashPatcherHelperToggle.SetValue,
								dashPatcherHelperToggle,
								false
							)
						end
					end)
				end
			elseif not state.HasDashPatcherConsumers
				or not state.HasDashPatcherConsumers() then
				dashPatcherActive = false
			end
		end,
	}):AddKeyPicker("DashPatcherHelperKeybind", {
		Text = "Dash Patcher Helper Keybind",
		NoUI = true,
		Mode = "Toggle",
		Default = "None",
		SyncToggleState = true,
	})

	autoBoneDashToggle = Groups.LegitBoneDash:AddToggle("AutoBoneDashToggle", {
		Text = "Auto Bone Dash",
		Default = false,
		Callback = setAutoBoneDash,
	}):AddKeyPicker("AutoBoneDashKeybind", {
		Text = "Auto Bone Dash Keybind",
		NoUI = true,
		Mode = "Toggle",
		Default = "None",
		SyncToggleState = true,
	})

	Groups.LegitBoneDash:AddDropdown("AutoBoneDashVariant", {
		Text = "Trigger Hit",
		Values = { "Second M1", "Third M1" },
		Multi = false,
		Default = 1,
		Callback = function(value)
			autoBoneDash.TriggerPunch = value == "Third M1" and 3 or 2
		end,
	})

	Groups.LegitBoneDash:AddDropdown("AutoBoneDashAimMethod", {
		Text = "Aim Method",
		Values = { "Camera", "Character" },
		Multi = false,
		Default = 2,
		Callback = function(value)
			autoBoneDash.AimMethod = value == "Character" and "Character" or "Camera"
		end,
	})

	Library:OnUnload(function()
		setAutoBoneDash(false)
		disableLegitKombat()
	end)
end

do
	local loopDash = {
		Enabled = false,
		Busy = false,
		AttemptStartedAt = 0,
		Generation = 0,
		Input = nil,
		Core = nil,
		AnimationConnection = nil,
		CharacterConnection = nil,
		CharacterRemovingConnection = nil,
		AirRagdollConnection = nil,
		UppercutOnly = true,
		LastAirRagdollCheck = 0,
		SpinHumanoid = nil,
		PreviousAutoRotate = nil,
		ValidateHooked = false,
		HookActive = false,
		HookRotation = CFrame.identity,
		HookLockPosition = false,
		HookPosition = nil,
		SpinBindingName = "LoopDashRotation",
		CamLockBindingName = "LoopDashCameraLock",
		DetectionRange = 12,
		PostImpactDelay = 0.2,
		PreSpinTime = 0.06,
		CharacterPreSpinTime = 0.06,
		DashSpinTime = 0.60,
		CharacterSpinTime = 0.60,
		CamLockTime = 0.3,
		SpinSpeed = math.rad(2880),
		SpinMethod = "Character",
		LastCooldownNotification = -math.huge,
		LastCooldownStateNotification = -math.huge,
		OwnsDashPatcher = false,
		TemporaryHitboxToken = nil,
	}
	local autoLoopDashToggle

	local function resetAutoLoopDashToggle()
		task.defer(function()
			if autoLoopDashToggle and autoLoopDashToggle.Value == true then
				pcall(autoLoopDashToggle.SetValue, autoLoopDashToggle, false)
			end
		end)
	end

	local loopDashUppercutAnimations = {
		["15367882043"] = true,
		["16458244045"] = true,
	}

	local function restoreLoopDashValidateHook()
		loopDash.HookActive = false
		loopDash.HookRotation = CFrame.identity
		loopDash.HookLockPosition = false
		loopDash.HookPosition = nil
		SharedRuntime:RemoveValidateConsumer("LoopDash")
		loopDash.ValidateHooked = false
	end

	local function installLoopDashValidateHook(core)
		if loopDash.ValidateHooked then return true end
		if not SharedRuntime:EnsureValidateHook(core) then return false end

		SharedRuntime:SetValidateConsumer("LoopDash", function(cframe)
			if loopDash.HookActive and typeof(cframe) == "CFrame" then
				local position = cframe.Position
				if loopDash.HookLockPosition
					and typeof(loopDash.HookPosition) == "Vector3" then
					position = loopDash.HookPosition
				end
				cframe = CFrame.new(position) * loopDash.HookRotation
			end
			return cframe
		end)
		loopDash.ValidateHooked = true
		return true
	end

	local function ensureLoopDashValidateHook()
		if loopDash.ValidateHooked then return true end
		local core = loopDash.Core
		if type(core) ~= "table" then
			local success, result = RunWithIdentity(8, function()
				return require(ReplicatedStorage:WaitForChild("Core"))
			end)
			if not success or type(result) ~= "table" then return false end
			core = result
			loopDash.Core = result
		end
		return installLoopDashValidateHook(core)
	end

	local function isLoopDashUppercut(track)
		local animation = track and track.Animation
		local combinedName = string.lower(
			tostring(track and track.Name or "")
				.. " "
				.. tostring(animation and animation.Name or "")
		)
		if string.find(combinedName, "uppercut", 1, true) then
			return true
		end

		local animationId = animation and animation.AnimationId
		local numericId = type(animationId) == "string"
			and string.match(animationId, "%d+$")
			or nil
		return numericId ~= nil and loopDashUppercutAnimations[numericId] == true
	end

	local function getLoopDashUppercutImpactDelay()
		local meleeMultiplier = 100
		local settings = ReplicatedStorage:FindFirstChild("Settings")
		local multipliers = settings and settings:FindFirstChild("Multipliers")
		local meleeSpeed = multipliers and multipliers:FindFirstChild("MeleeSpeed")
		if meleeSpeed and type(meleeSpeed.Value) == "number" then
			meleeMultiplier = meleeSpeed.Value
		end

		local animationSpeed = math.max((meleeMultiplier / 100) * 1.1, 0.1)
		return math.clamp(26 / animationSpeed / 60, 0.18, 0.55)
	end

	local function getLoopDashCooldowns()
		local getter = state.GetDashCooldowns
		return type(getter) == "function" and getter() or nil
	end

	local function isLoopDashOnCooldown()
		local checker = state.IsDashCooldownActive
		if type(checker) == "function" then
			return checker("Action")
		end
		local cooldowns = getLoopDashCooldowns()
		if type(cooldowns) ~= "table" then
			return true, false
		end
		local actionCooldown = cooldowns and cooldowns.Action
		if type(actionCooldown) == "number" then
			return actionCooldown > 0, true
		end
		return actionCooldown ~= nil and actionCooldown ~= false, true
	end

	local function notifyLoopDashCooldown()
		local now = os.clock()
		if now - loopDash.LastCooldownNotification < 1 then return end
		loopDash.LastCooldownNotification = now
		Library:Notify("Loop Dash cancelled: dash is on cooldown.", 3)
	end

	local function shouldCancelLoopDashForCooldown()
		local onCooldown, stateAvailable = isLoopDashOnCooldown()
		if not onCooldown then return false end

		if stateAvailable then
			notifyLoopDashCooldown()
		else
			local now = os.clock()
			if now - loopDash.LastCooldownStateNotification >= 1 then
				loopDash.LastCooldownStateNotification = now
				Library:Notify("Loop Dash cancelled: dash state is unavailable.", 3)
			end
		end
		return true
	end

	local function ensureLoopDashPatcher()
		if loopDash.OwnsDashPatcher then
			local isEnabled = state.IsDashPatcherEnabled
			if type(isEnabled) == "function" and isEnabled() == true then
				return true
			end
			loopDash.OwnsDashPatcher = false
		end

		local acquire = state.AcquireDashPatcher
		if type(acquire) ~= "function" then return false end
		local success, enabled = pcall(acquire, "LoopDash")
		if success and enabled == true then
			loopDash.OwnsDashPatcher = true
			return true
		end
		return false
	end

	local function releaseLoopDashPatcher()
		if not loopDash.OwnsDashPatcher then return end
		loopDash.OwnsDashPatcher = false
		local release = state.ReleaseDashPatcher
		if type(release) == "function" then
			pcall(release, "LoopDash")
		end
	end

	local function getLoopDashTargetParts(character)
		if not character or character == LocalPlayer.Character then return nil end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart")
		local health = humanoid and (humanoid:GetAttribute("Health") or humanoid.Health) or 0
		if not humanoid or not root or health <= 0 then return nil end
		return humanoid, root
	end

	local function findLoopDashCandidate(localRoot)
		local characters = workspace:FindFirstChild("Characters")
		if not characters then return nil end

		local closestCharacter
		local closestRoot
		local closestDistanceSquared = loopDash.DetectionRange * loopDash.DetectionRange
		for _, folderName in ipairs({ "Players", "NPCs" }) do
			local folder = characters:FindFirstChild(folderName)
			if folder then
				for _, character in ipairs(folder:GetChildren()) do
					if character:IsA("Model") then
						local humanoid, root = getLoopDashTargetParts(character)
						if humanoid and root then
							local offset = root.Position - localRoot.Position
							local distanceSquared = offset:Dot(offset)
							if distanceSquared <= closestDistanceSquared then
								closestCharacter = character
								closestRoot = root
								closestDistanceSquared = distanceSquared
							end
						end
					end
				end
			end
		end
		return closestCharacter, closestRoot
	end

	local function hasConfirmedLoopDashUppercut(character, uppercutStartedAt)
		if not character then return false end
		local core = loopDash.Core or RemoteCache.Core
		if type(core) == "table" and type(core.Get) == "function" then
			local success, preset = pcall(function()
				local knockback = core.Get("Combat", "Knockback")
				local presets = knockback and knockback.CharacterPresets
				return type(presets) == "table" and presets[character] or nil
			end)
			if success and preset == "Uppercut" then
				return true
			end
		end

		local ragdollStartedAt = character:GetAttribute("Ragdoll")
		return type(ragdollStartedAt) == "number"
			and type(uppercutStartedAt) == "number"
			and ragdollStartedAt >= uppercutStartedAt - 0.1
	end

	local function findConfirmedLoopDashUppercut(localRoot, uppercutStartedAt)
		local characters = workspace:FindFirstChild("Characters")
		if not characters then return nil end

		local closestCharacter, closestRoot
		local closestDistanceSquared = loopDash.DetectionRange * loopDash.DetectionRange
		for _, folderName in ipairs({ "Players", "NPCs" }) do
			local folder = characters:FindFirstChild(folderName)
			if folder then
				for _, character in ipairs(folder:GetChildren()) do
					if character:IsA("Model")
						and hasConfirmedLoopDashUppercut(character, uppercutStartedAt) then
						local humanoid, root = getLoopDashTargetParts(character)
						if humanoid and root then
							local offset = root.Position - localRoot.Position
							local horizontalOffset = Vector3.new(offset.X, 0, offset.Z)
							local distanceSquared = horizontalOffset:Dot(horizontalOffset)
							if distanceSquared <= closestDistanceSquared then
								closestCharacter = character
								closestRoot = root
								closestDistanceSquared = distanceSquared
							end
						end
					end
				end
			end
		end
		return closestCharacter, closestRoot
	end

	local function isAirborneRagdoll(character, humanoid, root)
		local humanoidState = humanoid:GetState()
		local characterRagdoll = character:GetAttribute("Ragdoll")
		local humanoidRagdoll = humanoid:GetAttribute("Ragdoll")
		local ragdolled = characterRagdoll ~= nil and characterRagdoll ~= false
			or humanoidRagdoll ~= nil and humanoidRagdoll ~= false
			or humanoidState == Enum.HumanoidStateType.Ragdoll
			or humanoidState == Enum.HumanoidStateType.Physics
			or humanoid.PlatformStand
		if not ragdolled then return false end

		local parameters = RaycastParams.new()
		parameters.FilterType = Enum.RaycastFilterType.Exclude
		parameters.FilterDescendantsInstances = { character }
		parameters.IgnoreWater = true
		local groundDistance = math.max(4, humanoid.HipHeight + 2.5)
		return workspace:Raycast(
			root.Position,
			Vector3.new(0, -groundDistance, 0),
			parameters
		) == nil
	end

	local function findAirRagdollCandidate(localRoot)
		local characters = workspace:FindFirstChild("Characters")
		if not characters then return nil end

		local closestCharacter, closestRoot
		local closestDistanceSquared = loopDash.DetectionRange * loopDash.DetectionRange
		for _, folderName in ipairs({ "Players", "NPCs" }) do
			local folder = characters:FindFirstChild(folderName)
			if folder then
				for _, character in ipairs(folder:GetChildren()) do
					if character:IsA("Model") then
						local humanoid, root = getLoopDashTargetParts(character)
						if humanoid and root and isAirborneRagdoll(character, humanoid, root) then
							local offset = root.Position - localRoot.Position
							local distanceSquared = offset:Dot(offset)
							if distanceSquared <= closestDistanceSquared then
								closestCharacter = character
								closestRoot = root
								closestDistanceSquared = distanceSquared
							end
						end
					end
				end
			end
		end
		return closestCharacter, closestRoot
	end

	local function releaseLoopDashInput()
		local input = loopDash.Input
		if input and type(input.KeyUpInput) == "function" then
			pcall(input.KeyUpInput, "Dash")
			pcall(input.KeyUpInput, "W")
		end
	end

	local function stopLoopDashSpin()
		pcall(RunService.UnbindFromRenderStep, RunService, loopDash.SpinBindingName)
		pcall(RunService.UnbindFromRenderStep, RunService, loopDash.CamLockBindingName)
		loopDash.HookActive = false
		loopDash.HookLockPosition = false
		loopDash.HookPosition = nil
		if loopDash.SpinHumanoid and loopDash.SpinHumanoid.Parent
			and loopDash.PreviousAutoRotate ~= nil then
			pcall(function()
				loopDash.SpinHumanoid.AutoRotate = loopDash.PreviousAutoRotate
			end)
		end
		loopDash.SpinHumanoid = nil
		loopDash.PreviousAutoRotate = nil
	end

	local function beginLoopDashTemporaryHitbox()
		if loopDash.TemporaryHitboxToken then return true end
		local beginTemporaryHitbox = state.BeginTemporaryHitbox
		if type(beginTemporaryHitbox) ~= "function" then return false end

		local success, token = pcall(beginTemporaryHitbox, 11)
		if success and type(token) == "table" then
			loopDash.TemporaryHitboxToken = token
			return true
		end
		return false
	end

	local function endLoopDashTemporaryHitbox()
		local token = loopDash.TemporaryHitboxToken
		loopDash.TemporaryHitboxToken = nil
		if not token then return end

		local endTemporaryHitbox = state.EndTemporaryHitbox
		if type(endTemporaryHitbox) == "function" then
			pcall(endTemporaryHitbox, token)
		end
	end

	local function cleanupLoopDashAttempt(humanoid)
		releaseLoopDashInput()
		stopLoopDashSpin()
		endLoopDashTemporaryHitbox()
		if humanoid and humanoid.Parent then
			pcall(humanoid.Move, humanoid, Vector3.zero, false)
		end
	end

	local function waitForLoopDashTarget(generation, character, localRoot)
		local deadline = os.clock() + 0.25
		repeat
			local target, targetRoot = findLoopDashCandidate(localRoot)
			if targetRoot then
				return target, targetRoot
			end
			RunService.Heartbeat:Wait()
		until not loopDash.Enabled
			or loopDash.Generation ~= generation
			or character ~= LocalPlayer.Character
			or os.clock() >= deadline
		return nil
	end

	local function performLoopDash(
		generation,
		character,
		target,
		targetRoot,
		uppercutStartedAt,
		impactDelay,
		skipPostImpactDelay,
		requireConfirmedUppercut
	)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local localRoot = character and character:FindFirstChild("HumanoidRootPart")
		local input = loopDash.Input
		if not humanoid or not localRoot or not input then
			loopDash.Busy = false
			return
		end

		if not targetRoot then
			target, targetRoot = waitForLoopDashTarget(generation, character, localRoot)
		end
		if not targetRoot then
			loopDash.Busy = false
			return
		end

		local impactDeadline = uppercutStartedAt + impactDelay
		while loopDash.Enabled
			and loopDash.Generation == generation
			and character == LocalPlayer.Character
			and targetRoot.Parent ~= nil
			and os.clock() < impactDeadline do
			RunService.Heartbeat:Wait()
		end

		if requireConfirmedUppercut then
			local confirmationDeadline = os.clock() + 0.18
			repeat
				target, targetRoot = findConfirmedLoopDashUppercut(
					localRoot,
					uppercutStartedAt
				)
				if targetRoot then break end
				RunService.Heartbeat:Wait()
			until not loopDash.Enabled
				or loopDash.Generation ~= generation
				or character ~= LocalPlayer.Character
				or os.clock() >= confirmationDeadline

			if not targetRoot then
				loopDash.Busy = false
				return
			end
		end

		local postImpactDeadline = os.clock()
			+ (skipPostImpactDelay and 0 or loopDash.PostImpactDelay)
		while loopDash.Enabled
			and loopDash.Generation == generation
			and character == LocalPlayer.Character
			and targetRoot.Parent ~= nil
			and os.clock() < postImpactDeadline do
			RunService.Heartbeat:Wait()
		end
		local function valid()
			return loopDash.Enabled
				and loopDash.Generation == generation
				and character == LocalPlayer.Character
				and humanoid.Parent ~= nil
				and (humanoid:GetAttribute("Health") or humanoid.Health) > 0
				and targetRoot.Parent ~= nil
		end

		if not valid() or _G.Block or _G.AbilityActive then
			loopDash.Busy = false
			return
		end
		if shouldCancelLoopDashForCooldown() then
			loopDash.Busy = false
			return
		end

		stopLoopDashSpin()
		local camera = workspace.CurrentCamera
		if not camera then
			loopDash.Busy = false
			return
		end
		beginLoopDashTemporaryHitbox()

		local baseRotation = camera.CFrame.Rotation
		local spinAngle = 0
		local spinMethod = loopDash.SpinMethod
		if spinMethod == "Character" and not ensureLoopDashValidateHook() then
			Library:Notify("Loop Dash cancelled: rotation hook is unavailable.", 3)
			cleanupLoopDashAttempt(humanoid)
			loopDash.Busy = false
			return
		end
		local forceForward = false
		local _, baseRootYaw = localRoot.CFrame:ToOrientation()
		if spinMethod == "Character" then
			loopDash.SpinHumanoid = humanoid
			loopDash.PreviousAutoRotate = humanoid.AutoRotate
			humanoid.AutoRotate = false
			loopDash.HookActive = loopDash.ValidateHooked
		end
		local spinPriority = spinMethod == "Character"
			and Enum.RenderPriority.Last.Value
			or Enum.RenderPriority.Camera.Value + 2
		local bindSuccess = pcall(
			RunService.BindToRenderStep,
			RunService,
			loopDash.SpinBindingName,
			spinPriority,
			function(deltaTime)
				if not valid() then return end
				spinAngle += loopDash.SpinSpeed * deltaTime

				local lookVector
				if spinMethod == "Character" then
					local currentCamera = workspace.CurrentCamera
					if not currentCamera then return end
					local cameraLook = currentCamera.CFrame.LookVector
					local flatCameraLook = Vector3.new(cameraLook.X, 0, cameraLook.Z)
					if flatCameraLook.Magnitude <= 0.001 then return end
					flatCameraLook = flatCameraLook.Unit

					if forceForward then
						local forwardCFrame = CFrame.lookAt(
							localRoot.Position,
							localRoot.Position + flatCameraLook,
							Vector3.yAxis
						)
						loopDash.HookRotation = forwardCFrame.Rotation
						localRoot.CFrame = forwardCFrame
					else
						local targetRotation = CFrame.Angles(0, baseRootYaw + spinAngle, 0)
						loopDash.HookRotation = targetRotation
						localRoot.CFrame = CFrame.new(localRoot.Position)
							* targetRotation
					end
					lookVector = flatCameraLook
				else
					local currentCamera = workspace.CurrentCamera
					if not currentCamera then return end
					currentCamera.CFrame = CFrame.new(currentCamera.CFrame.Position)
						* CFrame.Angles(0, spinAngle, 0)
						* baseRotation
					lookVector = currentCamera.CFrame.LookVector
				end

				local flatDirection = Vector3.new(lookVector.X, 0, lookVector.Z)
				if flatDirection.Magnitude > 0.001 then
					humanoid:Move(flatDirection.Unit, false)
				end
			end
		)
		if not bindSuccess then
			cleanupLoopDashAttempt(humanoid)
			loopDash.Busy = false
			return
		end

		local activePreSpinTime = spinMethod == "Character"
			and loopDash.CharacterPreSpinTime
			or loopDash.PreSpinTime
		local preSpinDeadline = os.clock() + activePreSpinTime
		while valid() and os.clock() < preSpinDeadline do
			RunService.Heartbeat:Wait()
		end

		if valid() then
			if shouldCancelLoopDashForCooldown() then
				cleanupLoopDashAttempt(humanoid)
				loopDash.Busy = false
				return
			end
			if spinMethod == "Character" then
				forceForward = true
				RunService.RenderStepped:Wait()
				RunService.RenderStepped:Wait()
				loopDash.HookPosition = localRoot.Position
				loopDash.HookLockPosition = loopDash.ValidateHooked
			end
			pcall(input.KeyDownInput, "W")
			pcall(input.KeyDownInput, "Dash")
			RunService.Heartbeat:Wait()
			pcall(input.KeyUpInput, "Dash")
			forceForward = false

			local activeSpinTime = spinMethod == "Character"
				and loopDash.CharacterSpinTime
				or loopDash.DashSpinTime
			local spinDeadline = os.clock() + activeSpinTime
			while valid() and os.clock() < spinDeadline do
				RunService.Heartbeat:Wait()
			end
		end

		cleanupLoopDashAttempt(humanoid)
		if spinMethod == "Character" and targetRoot.Parent then
			local targetDelta = targetRoot.Position - localRoot.Position
			local flatTarget = Vector3.new(targetDelta.X, 0, targetDelta.Z)
			if flatTarget.Magnitude > 0.001 then
				localRoot.CFrame = CFrame.lookAt(
					localRoot.Position,
					localRoot.Position + flatTarget.Unit,
					Vector3.yAxis
				)
			end
		end

		if valid() and spinMethod ~= "Character" then
			local camLockSuccess = pcall(
				RunService.BindToRenderStep,
				RunService,
				loopDash.CamLockBindingName,
				Enum.RenderPriority.Camera.Value + 2,
				function()
					if not valid() then return end
					local currentCamera = workspace.CurrentCamera
					if not currentCamera then return end
					local direction = targetRoot.Position - currentCamera.CFrame.Position
					if direction.Magnitude > 0.001 then
						currentCamera.CFrame = CFrame.lookAt(
							currentCamera.CFrame.Position,
							targetRoot.Position,
							Vector3.yAxis
						)
					end
				end
			)

			if camLockSuccess then
				local camLockDeadline = os.clock() + loopDash.CamLockTime
				while valid() and os.clock() < camLockDeadline do
					RunService.Heartbeat:Wait()
				end
			end
		end
		pcall(RunService.UnbindFromRenderStep, RunService, loopDash.CamLockBindingName)
		loopDash.Busy = false
	end

	local function runLoopDashSafely(...)
		local arguments = table.pack(...)
		local character = arguments[2]
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local success = xpcall(function()
			performLoopDash(table.unpack(arguments, 1, arguments.n))
		end, function()
			return nil
		end)

		if not success then
			cleanupLoopDashAttempt(humanoid)
		end
		loopDash.Busy = false
		loopDash.AttemptStartedAt = 0
	end

	local function onLoopDashAnimation(track)
		if not loopDash.Enabled or not isLoopDashUppercut(track) then return end
		if loopDash.Busy then
			if os.clock() - loopDash.AttemptStartedAt < 3 then return end
			local character = LocalPlayer.Character
			cleanupLoopDashAttempt(character and character:FindFirstChildOfClass("Humanoid"))
			loopDash.Busy = false
			loopDash.AttemptStartedAt = 0
		end
		if not ensureLoopDashPatcher() then
			Library:Notify("Loop Dash cancelled: Dash Patcher is unavailable.", 3)
			return
		end
		if shouldCancelLoopDashForCooldown() then
			return
		end
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not character or not humanoid
			or (humanoid:GetAttribute("Health") or humanoid.Health) <= 0 then
			return
		end

		loopDash.Busy = true
		loopDash.AttemptStartedAt = os.clock()
		local uppercutStartedAt = os.clock()
		local impactDelay = getLoopDashUppercutImpactDelay()
		local localRoot = character:FindFirstChild("HumanoidRootPart")
		local target, targetRoot
		if localRoot then
			target, targetRoot = findLoopDashCandidate(localRoot)
		end
		task.spawn(
			runLoopDashSafely,
			loopDash.Generation,
			character,
			target,
			targetRoot,
			uppercutStartedAt,
			impactDelay,
			false,
			true
		)
	end

	local updateAirRagdollLoopDash = function()
		if not loopDash.Enabled or loopDash.UppercutOnly or loopDash.Busy then return end
		local now = os.clock()
		if now - loopDash.LastAirRagdollCheck < 0.05 then return end
		loopDash.LastAirRagdollCheck = now

		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local localRoot = character and character:FindFirstChild("HumanoidRootPart")
		if not character or not humanoid or not localRoot
			or (humanoid:GetAttribute("Health") or humanoid.Health) <= 0
			or _G.Block or _G.AbilityActive then
			return
		end

		local target, targetRoot = findAirRagdollCandidate(localRoot)
		if not targetRoot or shouldCancelLoopDashForCooldown() then return end

		loopDash.Busy = true
		loopDash.AttemptStartedAt = now
		task.spawn(
			runLoopDashSafely,
			loopDash.Generation,
			character,
			target,
			targetRoot,
			now,
			0,
			true,
			false
		)
	end

	local function bindLoopDashCharacter(character)
		if loopDash.AnimationConnection then
			loopDash.AnimationConnection:Disconnect()
			loopDash.AnimationConnection = nil
		end
		if not loopDash.Enabled or not character then return end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
			or character:WaitForChild("Humanoid", 5)
		if humanoid then
			loopDash.AnimationConnection = humanoid.AnimationPlayed:Connect(onLoopDashAnimation)
		end
	end

	local function setAutoLoopDash(enabled)
		loopDash.Enabled = enabled
		loopDash.Generation += 1
		loopDash.Busy = false
		loopDash.AttemptStartedAt = 0
		local currentCharacter = LocalPlayer.Character
		cleanupLoopDashAttempt(currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid"))

		if enabled then
			task.spawn(initializeCombatHooks)
			getLoopDashCooldowns()
			local runtimeGetter = state.GetDashRuntime
			local core, input
			if type(runtimeGetter) == "function" then
				core, input = runtimeGetter()
			end
			if not core or not input then
				loopDash.Enabled = false
				resetAutoLoopDashToggle()
				return
			end
			if not ensureLoopDashPatcher() then
				loopDash.Enabled = false
				resetAutoLoopDashToggle()
				local getError = state.GetDashPatcherError
				local reason = type(getError) == "function" and getError() or nil
				Library:Notify(
					"Loop Dash unavailable: " .. tostring(reason or "Dash Patcher could not be installed"),
					4
				)
				return
			end
			loopDash.Input = input
			loopDash.Core = core
			installLoopDashValidateHook(core)
			bindLoopDashCharacter(LocalPlayer.Character)
			if not loopDash.AirRagdollConnection then
				loopDash.AirRagdollConnection = RunService.Heartbeat:Connect(updateAirRagdollLoopDash)
			end
			if not loopDash.CharacterConnection then
				loopDash.CharacterConnection = LocalPlayer.CharacterAdded:Connect(function(character)
					loopDash.Generation += 1
					cleanupLoopDashAttempt(nil)
					loopDash.Busy = false
					loopDash.AttemptStartedAt = 0
					bindLoopDashCharacter(character)
				end)
			end
			if not loopDash.CharacterRemovingConnection then
				loopDash.CharacterRemovingConnection = LocalPlayer.CharacterRemoving:Connect(function()
					local cooldowns = getLoopDashCooldowns()
					local actionCooldown = cooldowns and cooldowns.Action
					local active = type(actionCooldown) == "number" and actionCooldown > 0
						or actionCooldown ~= nil and actionCooldown ~= false
					if active and type(state.MarkDashCooldown) == "function" then
						state.MarkDashCooldown("Action")
					end
				end)
			end
		else
			if loopDash.AnimationConnection then
				loopDash.AnimationConnection:Disconnect()
				loopDash.AnimationConnection = nil
			end
			if loopDash.CharacterConnection then
				loopDash.CharacterConnection:Disconnect()
				loopDash.CharacterConnection = nil
			end
			if loopDash.CharacterRemovingConnection then
				loopDash.CharacterRemovingConnection:Disconnect()
				loopDash.CharacterRemovingConnection = nil
			end
			if loopDash.AirRagdollConnection then
				loopDash.AirRagdollConnection:Disconnect()
				loopDash.AirRagdollConnection = nil
			end
			loopDash.Input = nil
			restoreLoopDashValidateHook()
			releaseLoopDashPatcher()
		end
	end

	autoLoopDashToggle = Groups.LegitLoopDash:AddToggle("AutoLoopDashToggle", {
		Text = "Auto Loop Dash",
		Default = false,
		Callback = setAutoLoopDash,
	}):AddKeyPicker("AutoLoopDashKeybind", {
		Text = "Auto Loop Dash Keybind",
		NoUI = true,
		Mode = "Toggle",
		Default = "None",
		SyncToggleState = true,
	})

	Groups.LegitLoopDash:AddToggle("AutoLoopDashUppercutOnly", {
		Text = "Uppercut Only",
		Default = true,
		Callback = function(value)
			loopDash.UppercutOnly = value
			loopDash.LastAirRagdollCheck = 0
		end,
	})

	Groups.LegitLoopDash:AddDropdown("AutoLoopDashSpinMethod", {
		Text = "Rotation Method",
		Values = { "Camera", "Character" },
		Multi = false,
		Default = 2,
		Callback = function(value)
			loopDash.SpinMethod = value == "Character" and "Character" or "Camera"
		end,
	})

	Library:OnUnload(function()
		setAutoLoopDash(false)
	end)
end

do
    local LockOnState = {
        Enabled = false,
        Target = nil,
        TargetPart = nil,
        BindingName = "LockOnCameraUpdate",
        MaximumDistance = 150,
        MobileGui = nil,
        MobileButton = nil,
    }

    local function getLockOnTargetParts(character)
        if not character or character == LocalPlayer.Character then return nil end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        local aimPart = character:FindFirstChild("Head") or root
        local health = humanoid and (humanoid:GetAttribute("Health") or humanoid.Health) or 0
        if not humanoid or not root or not aimPart or health <= 0 then return nil end
        return root, aimPart
    end

    local function isLockOnTargetValid()
        local target = LockOnState.Target
        local part = LockOnState.TargetPart
        if not target or not target.Parent or not part or not part.Parent then return false end

        local root = getLockOnTargetParts(target)
        local localRoot = LocalPlayer.Character
            and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        return root ~= nil
            and localRoot ~= nil
            and (root.Position - localRoot.Position).Magnitude <= LockOnState.MaximumDistance
    end

    local function acquireLockOnTarget(camera)
        local localRoot = LocalPlayer.Character
            and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local characters = workspace:FindFirstChild("Characters")
        if not localRoot or not characters then return end

        local viewportCenter = camera.ViewportSize * 0.5
        local closestScreenDistance = math.huge
        local closestCharacter
        local closestPart

        for _, folderName in ipairs({ "Players", "NPCs" }) do
            local folder = characters:FindFirstChild(folderName)
            if folder then
                for _, character in ipairs(folder:GetChildren()) do
                    if character:IsA("Model") then
                        local root, aimPart = getLockOnTargetParts(character)
                        if root then
                            local worldOffset = root.Position - localRoot.Position
                            if worldOffset:Dot(worldOffset)
                                <= LockOnState.MaximumDistance * LockOnState.MaximumDistance then
                                local screenPoint, visible = camera:WorldToViewportPoint(aimPart.Position)
                                if visible and screenPoint.Z > 0 then
                                    local screenOffset = Vector2.new(screenPoint.X, screenPoint.Y)
                                        - viewportCenter
                                    local screenDistance = screenOffset:Dot(screenOffset)
                                    if screenDistance < closestScreenDistance then
                                        closestScreenDistance = screenDistance
                                        closestCharacter = character
                                        closestPart = aimPart
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        LockOnState.Target = closestCharacter
        LockOnState.TargetPart = closestPart
    end

    local updateLockOn = function()
        if not LockOnState.Enabled then return end
        local camera = workspace.CurrentCamera
        if not camera then return end

        if not isLockOnTargetValid() then
            LockOnState.Target = nil
            LockOnState.TargetPart = nil
            acquireLockOnTarget(camera)
        end

        local targetPart = LockOnState.TargetPart
        if targetPart and targetPart.Parent then
            local cameraPosition = camera.CFrame.Position
            local direction = targetPart.Position - cameraPosition
            if direction.Magnitude > 0.001 then
                camera.CFrame = CFrame.lookAt(
                    cameraPosition,
                    targetPart.Position,
                    Vector3.yAxis
                )
            end
        end
    end

    local function setLockOn(enabled)
        LockOnState.Enabled = enabled == true
        if LockOnState.MobileButton then
            LockOnState.MobileButton.Text = LockOnState.Enabled and "LOCK ON: ON" or "LOCK ON: OFF"
            LockOnState.MobileButton.BackgroundColor3 = LockOnState.Enabled
                and Color3.fromRGB(99, 79, 220) or Color3.fromRGB(30, 30, 38)
        end
        LockOnState.Target = nil
        LockOnState.TargetPart = nil
        pcall(RunService.UnbindFromRenderStep, RunService, LockOnState.BindingName)

        if LockOnState.Enabled then
            RunService:BindToRenderStep(
                LockOnState.BindingName,
                Enum.RenderPriority.Camera.Value + 2,
                updateLockOn
            )
        end
    end

    LockOnState.Toggle = Groups.LegitLockOn:AddToggle("LegitLockOnToggle", {
        Text = "Lock On",
        Default = false,
        Callback = setLockOn,
    })

    Groups.LegitLockOn:AddToggle("LockOnMobileButton", {
        Text = "Lock On Mobile Button",
        Default = IsMobileDevice,
        Callback = function(visible)
            if visible and not LockOnState.MobileGui then
                local inputService = game:GetService("UserInputService")
                local gui = Instance.new("ScreenGui")
                gui.Name = "LockOnTouchControl"
                gui.ResetOnSpawn = false
                gui.DisplayOrder = 100
                local button = Instance.new("TextButton")
                button.Name = "LockOn"
                button.AnchorPoint = Vector2.new(0, 0.5)
                button.Position = UDim2.new(0, 16, 0.45, 0)
                button.Size = UDim2.fromOffset(120, 46)
                button.Font = Enum.Font.GothamMedium
                button.TextSize = 14
                button.TextColor3 = Color3.new(1, 1, 1)
                button.BorderSizePixel = 0
                button.Text = LockOnState.Enabled and "LOCK ON: ON" or "LOCK ON: OFF"
                button.BackgroundColor3 = LockOnState.Enabled
                    and Color3.fromRGB(99, 79, 220) or Color3.fromRGB(30, 30, 38)
                button.Parent = gui
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 10)
                corner.Parent = button
                LockOnState.MobileGui = gui
                LockOnState.MobileButton = button
                local drag = { Input = nil, SuppressUntil = 0 }
                Library:GiveSignal(button.InputBegan:Connect(function(input)
                    if drag.Input then return end
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        drag.Input = input
                        drag.Start = input.Position
                        drag.Position = button.Position
                        drag.Moved = false
                    end
                end))
                Library:GiveSignal(inputService.InputChanged:Connect(function(input)
                    if not drag.Input or not gui.Enabled then return end
                    local touch = drag.Input.UserInputType == Enum.UserInputType.Touch
                    if (touch and input ~= drag.Input)
                        or (not touch and input.UserInputType ~= Enum.UserInputType.MouseMovement) then return end
                    local delta = input.Position - drag.Start
                    if delta.Magnitude > 6 then drag.Moved = true end
                    if not drag.Moved then return end
                    drag.SuppressUntil = os.clock() + 0.25
                    button.Position = UDim2.new(
                        drag.Position.X.Scale, drag.Position.X.Offset + delta.X,
                        drag.Position.Y.Scale, drag.Position.Y.Offset + delta.Y
                    )
                end))
                Library:GiveSignal(inputService.InputEnded:Connect(function(input)
                    if input == drag.Input then
                        if drag.Moved then drag.SuppressUntil = os.clock() + 0.25 end
                        drag.Input = nil
                    end
                end))
                button.Activated:Connect(function()
                    if drag.Moved or os.clock() < drag.SuppressUntil then return end
                    if LockOnState.Toggle then
                        LockOnState.Toggle:SetValue(not LockOnState.Enabled)
                    end
                end)
                gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
            end
            if LockOnState.MobileGui then LockOnState.MobileGui.Enabled = visible == true end
        end,
    })

    Library:OnUnload(function()
        setLockOn(false)
        if LockOnState.MobileGui then LockOnState.MobileGui:Destroy() end
        LockOnState.MobileGui = nil
        LockOnState.MobileButton = nil
    end)
end

do
    local GodModeState = {
        Method1Enabled = false,
        Method2Enabled = false,
        Method1Thread = nil,
        Method2Thread = nil,
    }

    local function getGodModeWallCombo()
        local data = LocalPlayer:FindFirstChild("Data")
        local characterValue = data and data:FindFirstChild("Character")
        local characterName = characterValue and characterValue.Value
        local characterFolder = characterName
            and ReplicatedStorage:FindFirstChild("Characters")
            and ReplicatedStorage.Characters:FindFirstChild(characterName)
        return characterName, characterFolder and characterFolder:FindFirstChild("WallCombo")
    end

    local function applyGodModeToCharacter(targetCharacter)
        local localCharacter = LocalPlayer.Character
        if not localCharacter or not localCharacter:FindFirstChild("Head") or not targetCharacter then
            return false
        end

        local characterName, wallCombo = getGodModeWallCombo()
        if not characterName or not wallCombo then return false end

        local actionNumber = "Action" .. math.random(1000, 9999)
        local randomId = math.random(100000, 999999)
        local payload = {
            HitboxCFrames = { nil },
            BestHitCharacter = targetCharacter,
            HitCharacters = { targetCharacter },
            Ignore = { [actionNumber] = { targetCharacter } },
            DeathInfo = {},
            Actions = { [actionNumber] = {} },
            HitInfo = {
                Blocked = false,
                IsFacing = true,
                IsInFront = true,
            },
            BlockedCharacters = {},
            ServerTime = tick(),
            FromCFrame = nil,
        }

        local success = RunWithIdentity(5, function()
            RemoteCache.AbilitiesRemote:FireServer(wallCombo, randomId)
            RemoteCache.CombatRemote:FireServer(
                wallCombo,
                "Characters:" .. characterName .. ":WallCombo",
                1,
                randomId,
                payload,
                actionNumber
            )
        end)
        return success == true
    end

    local function getUltimateBum()
        local characters = workspace:FindFirstChild("Characters")
        local npcs = characters and characters:FindFirstChild("NPCs")
        local target = npcs and npcs:FindFirstChild("The Ultimate Bum")
        return target and target:IsA("Model") and target or nil
    end

    local function setGodModeMethod1(enabled)
        GodModeState.Method1Enabled = enabled
        if not enabled or GodModeState.Method1Thread then return end

        GodModeState.Method1Thread = task.spawn(function()
            while GodModeState.Method1Enabled do
                pcall(applyGodModeToCharacter, getUltimateBum())
                task.wait(1)
            end
            GodModeState.Method1Thread = nil
        end)
    end

    local function setGodModeMethod2(enabled)
        GodModeState.Method2Enabled = enabled
        if not enabled or GodModeState.Method2Thread then return end

        GodModeState.Method2Thread = task.spawn(function()
            while GodModeState.Method2Enabled do
                pcall(applyGodModeToCharacter, LocalPlayer.Character)
                task.wait(0.01)
            end
            GodModeState.Method2Thread = nil
        end)
    end

    Groups.RageGodMode:AddToggle("GodModeToggle", {
        Text = "God Mode 1",
        Default = false,
        Callback = setGodModeMethod1,
    })

    Groups.RageGodMode:AddToggle("AutoTargetToggle", {
        Text = "God Mode 2",
        Default = false,
        Callback = setGodModeMethod2,
    })
end

do
    local multipliers = Folders.Multipliers

    local VoidKillState = {
        Enabled = false,
        Installed = false,
        OriginalProcess = nil,
        RestoreGeneration = 0,
        NormalPower = 100,
    }

    local function installTargetOnlyVoidKill()
        if VoidKillState.Installed then return true end
        if type(hookfunction) ~= "function" then return false end

        local combat = LocalPlayer:FindFirstChild("PlayerScripts")
        combat = combat and combat:FindFirstChild("Combat")
        local ragdollModule = combat and combat:FindFirstChild("Ragdoll")
        if not ragdollModule or not ragdollModule:IsA("ModuleScript") then
            return false
        end

        local success, ragdoll = RunWithIdentity(8, function()
            return require(ragdollModule)
        end)
        if not success or type(ragdoll) ~= "table"
            or type(ragdoll.Process) ~= "function" then
            return false
        end

        local originalProcess
        local protectedReplacement = function(victim, ragdollData, attacker, ...)
            local localCharacter = LocalPlayer.Character
            local shouldAmplify = VoidKillState.Enabled
                and localCharacter ~= nil
                and attacker == localCharacter
                and victim ~= localCharacter

            if not shouldAmplify then
                return originalProcess(victim, ragdollData, attacker, ...)
            end

            local ragdollPower = multipliers:FindFirstChild("RagdollPower")
            if not ragdollPower then
                return originalProcess(victim, ragdollData, attacker, ...)
            end

            local previousValue = ragdollPower.Value
            if previousValue < 1e12 then
                VoidKillState.NormalPower = previousValue
            end
            VoidKillState.RestoreGeneration += 1
            local generation = VoidKillState.RestoreGeneration
            ragdollPower.Value = 1e14

            task.defer(function()
                if VoidKillState.RestoreGeneration == generation
                    and ragdollPower.Parent then
                    ragdollPower.Value = VoidKillState.NormalPower
                end
            end)

            return originalProcess(victim, ragdollData, attacker, ...)
        end
        local replacement = function(victim, ragdollData, attacker, ...)
            return protectedReplacement(victim, ragdollData, attacker, ...)
        end
        if type(newcclosure) == "function" then
            replacement = newcclosure(replacement)
        end

        local hooked, previous = pcall(hookfunction, ragdoll.Process, replacement)
        if not hooked or type(previous) ~= "function" then return false end
        originalProcess = previous
        VoidKillState.OriginalProcess = previous
        VoidKillState.Installed = true
        return true
    end

    Groups.RageCombat:AddToggle("VoidKillToggle", {
        Text = "Void Kill",
        Default = false,
        Callback = function(value)
            VoidKillState.Enabled = value == true
            local ragdollPower = multipliers:FindFirstChild("RagdollPower")
            if ragdollPower and ragdollPower.Value >= 1e12 then
                ragdollPower.Value = VoidKillState.NormalPower
            elseif ragdollPower then
                VoidKillState.NormalPower = ragdollPower.Value
            end
            if VoidKillState.Enabled and not installTargetOnlyVoidKill() then
                VoidKillState.Enabled = false
                Library:Notify("Void Kill unavailable: Ragdoll.Process could not be hooked.", 4)
            end
        end,
    })

    Library:OnUnload(function()
        VoidKillState.Enabled = false
        VoidKillState.RestoreGeneration += 1
        local ragdollPower = multipliers:FindFirstChild("RagdollPower")
        if ragdollPower and ragdollPower.Value >= 1e12 then
            ragdollPower.Value = VoidKillState.NormalPower
        end
    end)

    local blockRemote = ReplicatedStorage
        :WaitForChild("Remotes")
        :WaitForChild("Combat")
        :WaitForChild("Block")
    local BlockState = {
        SimpleEnabled = false,
        SimpleThread = nil,
        PredictiveEnabled = false,
        PredictiveWanted = false,
        PredictiveJobActive = false,
        PredictiveJobName = "PredictiveBlockUpdate",
        FallbackRange = 15,
        MeleeRange = 10,
        MeleeRangePadding = 2,
        FacingDotThreshold = 0.1,
        DashRange = 22,
        DashMinSpeed = 12,
        DashApproachDot = 0.3,
        PingMultiplier = 1.25,
        MaxPingCompensation = 0.3,
        BlockTimer = 0,
        BlockDurationExtend = 0.12,
        AnimationCache = setmetatable({}, { __mode = "k" }),
        AbilityThreats = setmetatable({}, { __mode = "k" }),
        AbilityModuleCache = setmetatable({}, { __mode = "k" }),
        AbilityConnection = nil,
        FastThreatConnections = {},
        HazardConnection = nil,
        PersistentHazards = setmetatable({}, { __mode = "k" }),
        NextAbilityConnectAt = 0,
        RotationHumanoid = nil,
        PreviousAutoRotate = nil,
        RotationRoot = nil,
        ValidateRotation = nil,
        ValidateHookInstalled = false,
        ValidateConsumerName = "AutoBlock",
        LastSent = nil,
        LastSendTime = 0,
        ZeroPingModel = nil,
        LastZeroPingBlock = false,
        ActionModule = nil,
        OriginalActionEvent = nil,
        ActionEventWrapper = nil,
        ActionHookMode = nil,
        DebugHookRestorers = {},
        DebugHookedFunctions = setmetatable({}, { __mode = "k" }),
    }
    local attackAnimations = {
        ["rbxassetid://15264723185"] = true,
        ["rbxassetid://15367882043"] = true,
        ["rbxassetid://15264724956"] = true,
        ["rbxassetid://15264726664"] = true,
        ["rbxassetid://15264728589"] = true,
        ["rbxassetid://15149724716"] = true,
        ["rbxassetid://14964097240"] = true,
        ["rbxassetid://14990027290"] = true,
        ["rbxassetid://14964164848"] = true,
        ["rbxassetid://14964173880"] = true,
        ["rbxassetid://14964163956"] = true,
        ["rbxassetid://16348996987"] = true,
        ["rbxassetid://16348998201"] = true,
        ["rbxassetid://16348999613"] = true,
        ["rbxassetid://16349001071"] = true,
        ["rbxassetid://17358462625"] = true,
        ["rbxassetid://17358464854"] = true,
        ["rbxassetid://17358465981"] = true,
        ["rbxassetid://17358467074"] = true,
        ["rbxassetid://19001385862"] = true,
        ["rbxassetid://19001387048"] = true,
        ["rbxassetid://19001388467"] = true,
        ["rbxassetid://19001389751"] = true,
        ["rbxassetid://93077762063817"] = true,
        ["rbxassetid://91933199624121"] = true,
        ["rbxassetid://139181088940711"] = true,
        ["rbxassetid://96297927444888"] = true,
    }
    local noTurnAnimations = {
        ["rbxassetid://17827546062"] = true,
        ["rbxassetid://15139727493"] = true,
        ["rbxassetid://15139729788"] = true,
        ["rbxassetid://15564404362"] = true,
        ["rbxassetid://15027653191"] = true,
    }
    local noTurnAbilities = {
        ["1"] = true,
        ["2"] = true,
        ["3"] = true,
        ["4"] = true,
        WallCombo = true,
        Transform = true,
    }
    local persistentHazardNames = {
        suppression = { Range = 24, Duration = 1.1 },
    }

    local function setZeroPingBlock(wanted)
        if not BlockState.PredictiveEnabled and not BlockState.LastZeroPingBlock then return end

        local characters = workspace:FindFirstChild("Characters")
        local playersFolder = characters and characters:FindFirstChild("Players")
        local playerModel = playersFolder and playersFolder:FindFirstChild(LocalPlayer.Name)
        if not playerModel then
            BlockState.ZeroPingModel = nil
            BlockState.LastZeroPingBlock = false
            return
        end

        local desired = wanted == true
        if BlockState.ZeroPingModel ~= playerModel
            or BlockState.LastZeroPingBlock ~= desired
            or playerModel:GetAttribute("Block") ~= desired then
            pcall(playerModel.SetAttribute, playerModel, "Block", desired)
            BlockState.ZeroPingModel = playerModel
            BlockState.LastZeroPingBlock = desired
        end
    end

    local function sendCoordinatedBlock(wanted, force, updateLocalState)
        local desired = BlockState.SimpleEnabled or wanted == true
        local now = os.clock()
        setZeroPingBlock(wanted == true)
        if force or desired ~= BlockState.LastSent
            or (desired and now - BlockState.LastSendTime >= 0.1) then
            pcall(blockRemote.FireServer, blockRemote, desired)
            if updateLocalState then
                local character = LocalPlayer.Character
                if character then
                    pcall(character.SetAttribute, character, "LocalBlock", wanted == true)
                end
            end
            BlockState.LastSent = desired
            BlockState.LastSendTime = now
        end
    end

    local function installAutoBlockValidateHook()
        if BlockState.ValidateHookInstalled then
            return true
        end

        local core = RemoteCache.Core
        if type(core) ~= "table" then
            local coreModule = ReplicatedStorage:FindFirstChild("Core")
            if not coreModule then
                return false
            end

            local success, result = RunWithIdentity(8, require, coreModule)
            if not success or type(result) ~= "table" then
                return false
            end
            core = result
            RemoteCache.Core = result
        end

        if not SharedRuntime:EnsureValidateHook(core) then
            return false
        end

        SharedRuntime:SetValidateConsumer(BlockState.ValidateConsumerName, function(cframe)
            local rotation = BlockState.ValidateRotation
            if BlockState.PredictiveEnabled
                and typeof(cframe) == "CFrame"
                and typeof(rotation) == "CFrame" then
                return CFrame.new(cframe.Position) * rotation
            end
            return cframe
        end)
        BlockState.ValidateHookInstalled = true
        return true
    end

    local function removeAutoBlockValidateHook()
        BlockState.ValidateRotation = nil
        SharedRuntime:RemoveValidateConsumer(BlockState.ValidateConsumerName)
        BlockState.ValidateHookInstalled = false
    end

    local function getRootDistance(firstRoot, secondRoot)
        if not firstRoot or not secondRoot then return math.huge end
        local firstPosition = firstRoot.Position
        local secondPosition = secondRoot.Position
        if typeof(firstPosition) ~= "Vector3" or typeof(secondPosition) ~= "Vector3" then
            return math.huge
        end
        return (firstPosition - secondPosition).Magnitude
    end

    local function getPingCompensation()
        local success, ping = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
        if not success or type(ping) ~= "number" then return 0 end
        return math.clamp(
            ping * BlockState.PingMultiplier,
            0,
            BlockState.MaxPingCompensation
        )
    end

    local function isFacingLocalCharacter(localRoot, targetRoot)
        if not localRoot or not targetRoot then return false end
        local toLocal = localRoot.Position - targetRoot.Position
        local look = targetRoot.CFrame.LookVector
        toLocal = Vector3.new(toLocal.X, 0, toLocal.Z)
        look = Vector3.new(look.X, 0, look.Z)
        if toLocal.Magnitude <= 0.001 or look.Magnitude <= 0.001 then return true end
        return look.Unit:Dot(toLocal.Unit) >= BlockState.FacingDotThreshold
    end

    local function isDashingTowardLocal(localRoot, targetRoot)
        if not localRoot or not targetRoot then return false end
        local toLocal = localRoot.Position - targetRoot.Position
        local velocity = targetRoot.AssemblyLinearVelocity
        toLocal = Vector3.new(toLocal.X, 0, toLocal.Z)
        velocity = Vector3.new(velocity.X, 0, velocity.Z)
        if toLocal.Magnitude <= 0.001 or velocity.Magnitude < BlockState.DashMinSpeed then
            return false
        end
        return velocity.Unit:Dot(toLocal.Unit) >= BlockState.DashApproachDot
    end

    local function getAttackRangeFromData(value)
        local maxDistance = type(value.MaxDistance) == "number" and value.MaxDistance or 0
        local maxDistanceXZ = type(value.MaxDistanceXZ) == "number" and value.MaxDistanceXZ or 0
        local range = math.max(
            maxDistance,
            maxDistanceXZ
        )
        local size = value.Size
        if typeof(size) == "Vector3" then
            local offset = typeof(value.Offset) == "CFrame"
                and value.Offset.Position
                or Vector3.zero
            local horizontalX = math.abs(offset.X) + size.X * 0.5
            local horizontalZ = math.abs(offset.Z) + size.Z * 0.5
            range = math.max(
                range,
                math.sqrt(horizontalX * horizontalX + horizontalZ * horizontalZ) + 2.5
            )
        end
        return range
    end

    local function inspectBlockableData(value, depth, visited, containerKey)
        if type(value) ~= "table" or depth > 5 or visited[value] then
            return false, 0, false, 0
        end
        visited[value] = true

        local blockable = value.RespectBlock == true
        local ranged = blockable
            and (containerKey == "Projectile" or containerKey == "Validate")
        local attackRange = blockable and getAttackRangeFromData(value) or 0
        local duration = math.max(
            tonumber(value.NormalDuration) or 0,
            tonumber(value.FinisherDuration) or 0,
            tonumber(value.Duration) or 0
        )

        for key, child in pairs(value) do
            if type(child) == "table"
                and key ~= "Actions"
                and key ~= "DeathInfo" then
                local childBlockable, childDuration, childRanged, childRange = inspectBlockableData(
                    child,
                    depth + 1,
                    visited,
                    key
                )
                blockable = blockable or childBlockable
                ranged = ranged or childRanged
                duration = math.max(duration, childDuration)
                if childBlockable and key == "Validate" then
                    childRange = math.max(childRange, getAttackRangeFromData(value))
                end
                attackRange = math.max(attackRange, childRange)
            end
        end

        return blockable, duration, ranged, attackRange
    end

    local function getBlockableAbilityInfo(module)
        if typeof(module) ~= "Instance" or not module:IsA("ModuleScript") then
            return false, 0, false, 0
        end

        local cached = BlockState.AbilityModuleCache[module]
        if cached then
            return cached.Blockable, cached.Duration, cached.Ranged, cached.Range
        end

        local blockable, duration, ranged, attackRange = false, 0, false, 0
        local success, moduleData = pcall(require, module)
        if success and type(moduleData) == "table" then
            blockable, duration, ranged, attackRange = inspectBlockableData(
                moduleData.Events or moduleData,
                1,
                {},
                nil
            )
        end

        duration = math.clamp(duration > 0 and duration or 0.75, 0.25, 3)
        attackRange = math.clamp(
            attackRange > 0 and attackRange
                or (ranged and 20 or BlockState.FallbackRange),
            5,
            200
        )
        BlockState.AbilityModuleCache[module] = {
            Blockable = blockable,
            Duration = duration,
            Ranged = ranged,
            Range = attackRange,
        }
        return blockable, duration, ranged, attackRange
    end

    local function refreshMeleeRange()
        local shared = ReplicatedStorage:FindFirstChild("Shared")
        local meleeModule = shared and shared:FindFirstChild("Melee")
        if not meleeModule then return end

        local success, meleeData = pcall(require, meleeModule)
        if not success or type(meleeData) ~= "table" then return end

        local _, _, _, meleeRange = inspectBlockableData(
            meleeData.Events or meleeData,
            1,
            {},
            nil
        )
        if meleeRange > 0 then
            BlockState.MeleeRange = math.clamp(
                meleeRange + BlockState.MeleeRangePadding,
                5,
                22
            )
        end
    end

    refreshMeleeRange()

    local function disconnectAbilityThreatSignal()
        if BlockState.AbilityConnection then
            BlockState.AbilityConnection:Disconnect()
            BlockState.AbilityConnection = nil
        end
        if BlockState.HazardConnection then
            BlockState.HazardConnection:Disconnect()
            BlockState.HazardConnection = nil
        end
        for _, connection in ipairs(BlockState.FastThreatConnections) do
            connection:Disconnect()
        end
        table.clear(BlockState.FastThreatConnections)
        table.clear(BlockState.AbilityThreats)
        table.clear(BlockState.PersistentHazards)
    end

    local function armImmediateBlock(character, range, duration, requireFacing)
        if not BlockState.PredictiveEnabled or character == LocalPlayer.Character then return end

        local localCharacter = LocalPlayer.Character
        local localRoot = localCharacter and localCharacter:FindFirstChild("HumanoidRootPart")
        local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
        if not localRoot or not targetRoot
            or getRootDistance(localRoot, targetRoot) > range
            or requireFacing and not isFacingLocalCharacter(localRoot, targetRoot) then
            return
        end

        local now = os.clock()
        local pingCompensation = getPingCompensation()
        BlockState.BlockTimer = math.max(
            BlockState.BlockTimer,
            now + math.max(duration or BlockState.BlockDurationExtend, 0.1)
                + pingCompensation
        )
        BlockState.PredictiveWanted = true
        sendCoordinatedBlock(true, false, true)
    end

    local function bindFastThreatCharacter(character)
        if not character or character == LocalPlayer.Character then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 5)
        if not humanoid or not BlockState.PredictiveEnabled then return end

        BlockState.FastThreatConnections[#BlockState.FastThreatConnections + 1] =
            humanoid.AnimationPlayed:Connect(function(track)
                if not BlockState.PredictiveEnabled then return end
                local animationId = track.Animation and track.Animation.AnimationId
                if animationId and attackAnimations[animationId] then
                    armImmediateBlock(character, BlockState.MeleeRange, 0.18, true)
                end
            end)

        BlockState.FastThreatConnections[#BlockState.FastThreatConnections + 1] =
            character:GetAttributeChangedSignal("Melee"):Connect(function()
                if character:GetAttribute("Melee") == true then
                    armImmediateBlock(character, BlockState.MeleeRange, 0.18, true)
                end
            end)

        local function checkDashThreat()
            if not BlockState.PredictiveEnabled then return end
            local dashAttribute = character:GetAttribute("Dash")
            if dashAttribute ~= nil and dashAttribute ~= false
                or character:GetAttribute("DashLocked") == true then
                local localCharacter = LocalPlayer.Character
                local localRoot = localCharacter and localCharacter:FindFirstChild("HumanoidRootPart")
                local targetRoot = character:FindFirstChild("HumanoidRootPart")
                if localRoot and targetRoot
                    and getRootDistance(localRoot, targetRoot) <= BlockState.DashRange
                    and isDashingTowardLocal(localRoot, targetRoot) then
                    armImmediateBlock(character, BlockState.DashRange, 0.24, false)
                end
            end
        end
        BlockState.FastThreatConnections[#BlockState.FastThreatConnections + 1] =
            character:GetAttributeChangedSignal("Dash"):Connect(checkDashThreat)
        BlockState.FastThreatConnections[#BlockState.FastThreatConnections + 1] =
            character:GetAttributeChangedSignal("DashLocked"):Connect(checkDashThreat)
    end

    local function connectFastThreatSignals()
        if #BlockState.FastThreatConnections > 0 then return end

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if player.Character then bindFastThreatCharacter(player.Character) end
                BlockState.FastThreatConnections[#BlockState.FastThreatConnections + 1] =
                    player.CharacterAdded:Connect(bindFastThreatCharacter)
            end
        end
        BlockState.FastThreatConnections[#BlockState.FastThreatConnections + 1] =
            Players.PlayerAdded:Connect(function(player)
                if player ~= LocalPlayer then
                    BlockState.FastThreatConnections[#BlockState.FastThreatConnections + 1] =
                        player.CharacterAdded:Connect(bindFastThreatCharacter)
                    if player.Character then bindFastThreatCharacter(player.Character) end
                end
            end)
    end

    local function isMeleeActionName(value)
        if type(value) ~= "string" then return false end
        local name = string.lower(value)
        return string.find(name, "punch", 1, true) ~= nil
            or string.find(name, "melee", 1, true) ~= nil
            or string.find(name, "uppercut", 1, true) ~= nil
            or string.find(name, "slamdown", 1, true) ~= nil
            or string.find(name, "downslam", 1, true) ~= nil
    end

    local function installCombatActionHook()
        if BlockState.ActionEventWrapper then return true end
        local core = RemoteCache.Core
        if type(core) ~= "table" or type(core.Get) ~= "function" then return false end

        local success, actionModule = pcall(core.Get, "Combat", "Action")
        if not success or type(actionModule) ~= "table"
            or type(actionModule.Event) ~= "function" then
            return false
        end

        local original
        local protectedWrapper = function(...)
            if BlockState.PredictiveEnabled then
                local arguments = table.pack(...)
                local attacker, actionName
                for index = 1, arguments.n do
                    local value = arguments[index]
                    if not attacker and typeof(value) == "Instance"
                        and value:IsA("Model")
                        and value:FindFirstChild("HumanoidRootPart") then
                        attacker = value
                    elseif not actionName and isMeleeActionName(value) then
                        actionName = value
                    end
                end
                if attacker and attacker ~= LocalPlayer.Character and actionName then
                    armImmediateBlock(attacker, BlockState.MeleeRange, 0.2, true)
                end
            end
            return original(...)
        end
        local wrapper = function(...)
            return protectedWrapper(...)
        end

        if type(hookfunction) == "function" then
            local hooked, previous = pcall(hookfunction, actionModule.Event, wrapper)
            if not hooked or type(previous) ~= "function" then return false end
            original = previous
            BlockState.ActionHookMode = "HookFunction"
        else
            original = actionModule.Event
            actionModule.Event = wrapper
            BlockState.ActionHookMode = "Replace"
        end

        BlockState.ActionModule = actionModule
        BlockState.OriginalActionEvent = original
        BlockState.ActionEventWrapper = wrapper
        return true
    end

    local function removeCombatActionHook()
        local actionModule = BlockState.ActionModule
        local original = BlockState.OriginalActionEvent
        local wrapper = BlockState.ActionEventWrapper
        if actionModule and original and wrapper then
            if BlockState.ActionHookMode == "HookFunction" and type(hookfunction) == "function" then
                pcall(hookfunction, actionModule.Event, original)
            elseif BlockState.ActionHookMode == "Replace" and actionModule.Event == wrapper then
                actionModule.Event = original
            end
        end
        BlockState.ActionModule = nil
        BlockState.OriginalActionEvent = nil
        BlockState.ActionEventWrapper = nil
        BlockState.ActionHookMode = nil
    end

    local function callbackReferencesCombat(callback, actionModule)
        if type(callback) ~= "function" then return false end

        if type(getupvalues) == "function" then
            local success, upvalues = pcall(getupvalues, callback)
            if success and type(upvalues) == "table" then
                for _, value in pairs(upvalues) do
                    if value == actionModule
                        or type(value) == "table" and value.Event == actionModule.Event then
                        return true
                    end
                end
            end
        elseif debug and type(debug.getupvalue) == "function" then
            for index = 1, 32 do
                local success, name, value = pcall(debug.getupvalue, callback, index)
                if not success or name == nil then break end
                local captured = value ~= nil and value or name
                if captured == actionModule
                    or type(captured) == "table" and captured.Event == actionModule.Event then
                    return true
                end
            end
        end

        if type(getconstants) == "function" then
            local success, constants = pcall(getconstants, callback)
            if success and type(constants) == "table" then
                for _, value in ipairs(constants) do
                    if type(value) == "string" then
                        local lower = string.lower(value)
                        if lower == "combat" or lower == "action"
                            or string.find(lower, "punch", 1, true)
                            or string.find(lower, "melee", 1, true)
                            or string.find(lower, "dash", 1, true) then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    local function processEarlyCombatArguments(...)
        if not BlockState.PredictiveEnabled then return end
        local arguments = table.pack(...)
        local attacker, actionName
        for index = 1, arguments.n do
            local value = arguments[index]
            if not attacker and typeof(value) == "Instance"
                and value:IsA("Model")
                and value:FindFirstChild("HumanoidRootPart") then
                attacker = value
            elseif not actionName and type(value) == "string" then
                local lower = string.lower(value)
                if isMeleeActionName(value) or string.find(lower, "dash", 1, true) then
                    actionName = lower
                end
            end
        end
        if not attacker or attacker == LocalPlayer.Character or not actionName then return end

        if string.find(actionName, "dash", 1, true) then
            local localCharacter = LocalPlayer.Character
            local localRoot = localCharacter and localCharacter:FindFirstChild("HumanoidRootPart")
            local targetRoot = attacker:FindFirstChild("HumanoidRootPart")
            if localRoot and targetRoot
                and getRootDistance(localRoot, targetRoot) <= BlockState.DashRange
                and (isDashingTowardLocal(localRoot, targetRoot)
                    or isFacingLocalCharacter(localRoot, targetRoot)) then
                armImmediateBlock(attacker, BlockState.DashRange, 0.24, false)
            end
        else
            armImmediateBlock(attacker, BlockState.MeleeRange, 0.2, true)
        end
    end

    local function installDebugCombatHooks()
        if type(getconnections) ~= "function" or type(hookfunction) ~= "function" then return false end
        local combatFolder = ReplicatedStorage:FindFirstChild("Remotes")
        combatFolder = combatFolder and combatFolder:FindFirstChild("Combat")
        local actionModule = BlockState.ActionModule
        if not combatFolder or not actionModule then return false end

        local installed = false
        for _, remote in ipairs(combatFolder:GetChildren()) do
            if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
                local success, connections = pcall(getconnections, remote.OnClientEvent)
                if success and type(connections) == "table" then
                    for _, connection in ipairs(connections) do
                        local callback = connection.Function
                        if type(callback) == "function"
                            and not BlockState.DebugHookedFunctions[callback]
                            and callbackReferencesCombat(callback, actionModule) then
                            local original
                            local protectedWrapper = function(...)
                                processEarlyCombatArguments(...)
                                return original(...)
                            end
                            local wrapper = function(...)
                                return protectedWrapper(...)
                            end
                            local hooked, previous = pcall(hookfunction, callback, wrapper)
                            if hooked and type(previous) == "function" then
                                original = previous
                                BlockState.DebugHookedFunctions[callback] = true
                                BlockState.DebugHookRestorers[#BlockState.DebugHookRestorers + 1] = function()
                                    pcall(hookfunction, callback, previous)
                                end
                                installed = true
                            end
                        end
                    end
                end
            end
        end
        return installed
    end

    local function removeDebugCombatHooks()
        for index = #BlockState.DebugHookRestorers, 1, -1 do
            pcall(BlockState.DebugHookRestorers[index])
        end
        table.clear(BlockState.DebugHookRestorers)
        BlockState.DebugHookedFunctions = setmetatable({}, { __mode = "k" })
    end

    local function registerPersistentHazard(instance)
        if not instance then return end

        local lowerName = string.lower(instance.Name)
        for nameFragment, settings in pairs(persistentHazardNames) do
            if string.find(lowerName, nameFragment, 1, true) then
                local range = type(settings) == "table" and settings.Range or settings
                local duration = type(settings) == "table" and settings.Duration or nil
                BlockState.PersistentHazards[instance] = {
                    Range = range,
                    ExpiresAt = duration and os.clock() + duration or math.huge,
                }
                return
            end
        end
    end

    local function connectPersistentHazards()
        if BlockState.HazardConnection then return end

        local misc = workspace:FindFirstChild("Misc")
        local effects = misc and misc:FindFirstChild("Effects")
        if not effects then return end

        for _, instance in ipairs(effects:GetChildren()) do
            registerPersistentHazard(instance)
        end
        BlockState.HazardConnection = effects.ChildAdded:Connect(registerPersistentHazard)
    end

    local function connectAbilityThreatSignal()
        if BlockState.AbilityConnection then return true end

        connectPersistentHazards()

        local remoteLibrary = RemoteCache.RemoteLibrary
        if not remoteLibrary and RemoteCache.Core then
            local success, result = pcall(RemoteCache.Core.Library, "Remote")
            if success and type(result) == "table" then
                remoteLibrary = result
                RemoteCache.RemoteLibrary = result
            end
        end
        if not remoteLibrary or type(remoteLibrary.Get) ~= "function" then
            return false
        end

        local success, signal = pcall(remoteLibrary.Get, "Ability")
        if not success or not signal then return false end

        local connected, connection = pcall(function()
            return signal:Connect(function(character, module)
                if not BlockState.PredictiveEnabled
                    or typeof(character) ~= "Instance"
                    or character == LocalPlayer.Character then
                    return
                end

                local blockable, duration, ranged, attackRange = getBlockableAbilityInfo(module)
                if blockable then
                    BlockState.AbilityThreats[character] = {
                        StartedAt = os.clock(),
                        ExpiresAt = os.clock() + duration,
                        SeenActive = false,
                        Ranged = ranged,
                        Range = attackRange,
                    }
                    armImmediateBlock(character, attackRange, math.min(duration, 0.3), false)
                end
            end)
        end)
        if connected then
            BlockState.AbilityConnection = connection
            return true
        end
        return false
    end

    local function evaluateThreats(localRoot, now)
        local foundThreat = false
        local closestRoot = nil
        local closestDistance = math.huge

        local function evaluateCharacter(character, targetRoot, humanoid)
            if not character or character == LocalPlayer.Character then return end
            if not targetRoot or not humanoid then return end

            local health = humanoid:GetAttribute("Health") or humanoid.Health
            if health <= 0 then return end

            local distance = getRootDistance(localRoot, targetRoot)
            local abilityThreat = BlockState.AbilityThreats[character]
            if abilityThreat then
                if character:GetAttribute("Ability") ~= nil then
                    abilityThreat.SeenActive = true
                elseif abilityThreat.SeenActive
                    and now - abilityThreat.StartedAt >= 0.08 then
                    BlockState.AbilityThreats[character] = nil
                    abilityThreat = nil
                end
            end
            if abilityThreat and abilityThreat.ExpiresAt <= now then
                BlockState.AbilityThreats[character] = nil
                abilityThreat = nil
            end

            local abilityInRange = abilityThreat
                and distance <= (abilityThreat.Range or BlockState.FallbackRange)
            local inMeleeRange = distance <= BlockState.MeleeRange
            local facingLocal = isFacingLocalCharacter(localRoot, targetRoot)
            local dashAttribute = character:GetAttribute("Dash")
            local dashActive = distance <= BlockState.DashRange
                and (dashAttribute ~= nil and dashAttribute ~= false
                    or character:GetAttribute("DashLocked") == true)
                and isDashingTowardLocal(localRoot, targetRoot)
            local meleeActive = inMeleeRange
                and facingLocal
                and character:GetAttribute("Melee") == true
            local attackTrack = nil

            if inMeleeRange and facingLocal and not abilityInRange and not meleeActive then
                for _, track in ipairs(humanoid:GetPlayingAnimationTracks()) do
                    local animationId = track.Animation and track.Animation.AnimationId
                    if track.IsPlaying and animationId and attackAnimations[animationId] then
                        attackTrack = track
                        break
                    end
                end
            end

            if not attackTrack and not abilityInRange and not meleeActive and not dashActive then return end

            foundThreat = true
            local pingCompensation = getPingCompensation()
            if distance < closestDistance then
                closestDistance = distance
                closestRoot = targetRoot
            end

            if attackTrack then
                BlockState.BlockTimer = math.max(
                    BlockState.BlockTimer,
                    now + BlockState.BlockDurationExtend + pingCompensation
                )
            end
            if abilityInRange then
                BlockState.BlockTimer = math.max(
                    BlockState.BlockTimer,
                    now + BlockState.BlockDurationExtend + pingCompensation
                )
            end
            if meleeActive then
                BlockState.BlockTimer = math.max(
                    BlockState.BlockTimer,
                    now + 0.08 + pingCompensation
                )
            end
            if dashActive then
                BlockState.BlockTimer = math.max(
                    BlockState.BlockTimer,
                    now + 0.14 + pingCompensation
                )
            end
        end

        SharedRuntime:ForEachPlayer(function(_, targetData)
            if not targetData then return end
            evaluateCharacter(targetData.Character, targetData.Root, targetData.Humanoid)
        end, false)

        local characters = workspace:FindFirstChild("Characters")
        local npcs = characters and characters:FindFirstChild("NPCs")
        if npcs then
            for _, character in ipairs(npcs:GetChildren()) do
                if character:IsA("Model") then
                    evaluateCharacter(
                        character,
                        character:FindFirstChild("HumanoidRootPart"),
                        character:FindFirstChildOfClass("Humanoid")
                    )
                end
            end
        end

        for hazard, hazardInfo in pairs(BlockState.PersistentHazards) do
            if not hazard.Parent or now >= hazardInfo.ExpiresAt then
                BlockState.PersistentHazards[hazard] = nil
            else
                local success, pivot = pcall(function()
                    if hazard:IsA("Model") then
                        return hazard:GetPivot()
                    end
                    if hazard:IsA("BasePart") then
                        return hazard.CFrame
                    end
                    local part = hazard:FindFirstChildWhichIsA("BasePart", true)
                    return part and part.CFrame
                end)
                local position = success and pivot and pivot.Position
                if typeof(position) == "Vector3" then
                    local distance = (localRoot.Position - position).Magnitude
                    if distance <= hazardInfo.Range then
                        foundThreat = true
                        BlockState.BlockTimer = math.max(
                            BlockState.BlockTimer,
                            now + BlockState.BlockDurationExtend
                        )
                        if distance < closestDistance then
                            closestDistance = distance
                            closestRoot = { Position = position }
                        end
                    end
                end
            end
        end

        return foundThreat, closestRoot
    end

    local function getLocalBlockingRestriction(character, humanoid)
        if character:GetAttribute("CanBlock") ~= true
            or character:GetAttribute("Pending")
            or character:GetAttribute("Pushback")
            or character:GetAttribute("Knockback")
            or character:GetAttribute("Ragdoll")
            or character:GetAttribute("Grabbed")
            or character:GetAttribute("Stop")
            or character:GetAttribute("Invalidated")
            or character:GetAttribute("Stun")
            or character:GetAttribute("Stunned")
            or character:GetAttribute("Lock") then
            return true
        end

        local humanoidState = humanoid:GetState()
        if humanoid.PlatformStand
            or humanoidState == Enum.HumanoidStateType.Dead
            or humanoidState == Enum.HumanoidStateType.Physics
            or humanoidState == Enum.HumanoidStateType.Ragdoll then
            return true
        end

        local ability = character:GetAttribute("Ability")
        if type(ability) == "string" and noTurnAbilities[ability] then
            return true
        end
        for _, track in ipairs(humanoid:GetPlayingAnimationTracks()) do
            local animationId = track.Animation and track.Animation.AnimationId
            if track.IsPlaying and animationId
                and (noTurnAnimations[animationId] or attackAnimations[animationId]) then
                return true
            end
        end
        return false
    end

    local function restorePredictiveRotation()
        local humanoid = BlockState.RotationHumanoid
        if humanoid and humanoid.Parent and BlockState.PreviousAutoRotate ~= nil then
            humanoid.AutoRotate = BlockState.PreviousAutoRotate
        end
        BlockState.RotationHumanoid = nil
        BlockState.PreviousAutoRotate = nil
        BlockState.RotationRoot = nil
        BlockState.ValidateRotation = nil
    end

    local function facePredictiveThreat(root, humanoid, targetRoot)
        if BlockState.RotationHumanoid ~= humanoid
            or BlockState.RotationRoot ~= root then
            restorePredictiveRotation()
            BlockState.RotationHumanoid = humanoid
            BlockState.PreviousAutoRotate = humanoid.AutoRotate
            BlockState.RotationRoot = root
        end

        humanoid.AutoRotate = false
        local direction = targetRoot.Position - root.Position
        direction = Vector3.new(direction.X, 0, direction.Z)
        if direction.Magnitude > 0.001 then
            root.AssemblyAngularVelocity = Vector3.zero
            local facingCFrame = CFrame.lookAt(
                root.Position,
                root.Position + direction.Unit,
                Vector3.yAxis
            )
            BlockState.ValidateRotation = facingCFrame.Rotation
            root.CFrame = facingCFrame
        else
            BlockState.ValidateRotation = nil
        end
    end

    local function resetPredictiveBlock(force)
        BlockState.PredictiveWanted = false
        BlockState.BlockTimer = 0
        BlockState.AnimationCache = setmetatable({}, { __mode = "k" })
        restorePredictiveRotation()
        sendCoordinatedBlock(false, force == true, true)
    end

    local updatePredictiveBlock = function()
        if not BlockState.PredictiveEnabled then
            resetPredictiveBlock(false)
            return
        end

        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or humanoid.Health <= 0
            or getLocalBlockingRestriction(character, humanoid) then
            resetPredictiveBlock(false)
            return
        end

        local now = os.clock()
        if not BlockState.AbilityConnection and now >= BlockState.NextAbilityConnectAt then
            BlockState.NextAbilityConnectAt = now + 1
            connectAbilityThreatSignal()
        end
        local foundThreat, closestRoot = evaluateThreats(root, now)
        if closestRoot then
            facePredictiveThreat(root, humanoid, closestRoot)
        else
            restorePredictiveRotation()
        end

        BlockState.PredictiveWanted = foundThreat or now < BlockState.BlockTimer
        if BlockState.PredictiveWanted then
            sendCoordinatedBlock(true, false, true)
        else
            BlockState.AnimationCache = setmetatable({}, { __mode = "k" })
            sendCoordinatedBlock(false, false, true)
        end
    end

    Groups.RageCombat:AddToggle("AutoBlockToggle", {
        Text = "Auto Block",
        Default = false,
        Callback = function(Value)
            BlockState.SimpleEnabled = Value
            RemoteCache.RageAutoBlockEnabled = Value
            if Value and not BlockState.SimpleThread then
                BlockState.SimpleThread = task.spawn(function()
                    while BlockState.SimpleEnabled do
                        sendCoordinatedBlock(true, true, false)
                        task.wait(0.1)
                    end
                    BlockState.SimpleThread = nil
                end)
            end
            sendCoordinatedBlock(BlockState.PredictiveWanted, true, false)
        end,
    })

    Groups.LegitDefense:AddToggle("AutoBlockV2Toggle", {
        Text = "Legit Auto Block",
        Default = false,
        Callback = function(Value)
            BlockState.PredictiveEnabled = Value
            if Value then
                installAutoBlockValidateHook()
                BlockState.NextAbilityConnectAt = 0
                connectAbilityThreatSignal()
                connectFastThreatSignals()
                installCombatActionHook()
                installDebugCombatHooks()
                refreshMeleeRange()
                if not BlockState.PredictiveJobActive then
                    BlockState.PredictiveJobActive = true
                    SharedRuntime:AddJob(
                        BlockState.PredictiveJobName,
                        "Heartbeat",
                        1 / 60,
                        updatePredictiveBlock
                    )
                end
            else
                if BlockState.PredictiveJobActive then
                    SharedRuntime:RemoveJob(BlockState.PredictiveJobName, "Heartbeat")
                    BlockState.PredictiveJobActive = false
                end
                disconnectAbilityThreatSignal()
                removeDebugCombatHooks()
                removeCombatActionHook()
                resetPredictiveBlock(true)
                removeAutoBlockValidateHook()
            end
        end,
    }):AddKeyPicker("LegitAutoBlockKeybind", {
        Text = "Legit Auto Block Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    local createLegitAutoBlockV2 = function(remote)
        local controller = {
            Enabled = false,
            DetectRange = 15,
            BlockExtend = 0.85,
            BlockUntil = 0,
            LastSent = nil,
            LastSendAt = 0,
            Connection = nil,
            AnimationCache = setmetatable({}, { __mode = "k" }),
        }
        local threatAnimations = {
            ["rbxassetid://15264723185"] = true,
            ["rbxassetid://15367882043"] = true,
            ["rbxassetid://15264724956"] = true,
            ["rbxassetid://15264726664"] = true,
            ["rbxassetid://15264728589"] = true,
            ["rbxassetid://15149724716"] = true,
            ["rbxassetid://14964097240"] = true,
            ["rbxassetid://14990027290"] = true,
            ["rbxassetid://14964164848"] = true,
            ["rbxassetid://14964173880"] = true,
            ["rbxassetid://14964163956"] = true,
            ["rbxassetid://16348996987"] = true,
            ["rbxassetid://16348998201"] = true,
            ["rbxassetid://16348999613"] = true,
            ["rbxassetid://16349001071"] = true,
            ["rbxassetid://17358462625"] = true,
            ["rbxassetid://17358464854"] = true,
            ["rbxassetid://17358465981"] = true,
            ["rbxassetid://17358467074"] = true,
            ["rbxassetid://19001385862"] = true,
            ["rbxassetid://19001387048"] = true,
            ["rbxassetid://19001388467"] = true,
            ["rbxassetid://19001389751"] = true,
            ["rbxassetid://93077762063817"] = true,
            ["rbxassetid://91933199624121"] = true,
            ["rbxassetid://139181088940711"] = true,
            ["rbxassetid://96297927444888"] = true,
        }
        local noTurnAnimations = {
            ["rbxassetid://17827546062"] = true,
            ["rbxassetid://15139727493"] = true,
            ["rbxassetid://15139729788"] = true,
            ["rbxassetid://15564404362"] = true,
            ["rbxassetid://15027653191"] = true,
        }
        local noTurnAbilities = {
            ["1"] = true,
            ["2"] = true,
            ["3"] = true,
            ["4"] = true,
            WallCombo = true,
            Transform = true,
        }

        local function clearAnimationCache()
            for track in pairs(controller.AnimationCache) do
                controller.AnimationCache[track] = nil
            end
        end

        local function sendBlock(wanted, force)
            local now = os.clock()
            if force or wanted ~= controller.LastSent
                or (wanted and now - controller.LastSendAt >= 0.08) then
                pcall(remote.FireServer, remote, wanted)
                local character = LocalPlayer.Character
                if character then
                    pcall(character.SetAttribute, character, "LocalBlock", wanted)
                end
                controller.LastSent = wanted
                controller.LastSendAt = now
            end
        end

        local function isLocalActionBlocking(character, humanoid)
            local ability = character:GetAttribute("Ability")
            if type(ability) == "string" and noTurnAbilities[ability] then
                return true
            end
            local playingTracks = humanoid:GetPlayingAnimationTracks()
            for index = 1, #playingTracks do
                local track = playingTracks[index]
                local animationId = track.Animation and track.Animation.AnimationId
                if track.IsPlaying and animationId then
                    if noTurnAnimations[animationId]
                        or threatAnimations[animationId] then
                        return true
                    end
                end
            end
            return false
        end

        local function getThreats(myRoot)
            local threats = {}
            local function collectThreat(_, data, distance)
                local attackTrack
                local playingTracks = data.Humanoid:GetPlayingAnimationTracks()
                for index = 1, #playingTracks do
                    local track = playingTracks[index]
                    local animationId = track.Animation
                        and track.Animation.AnimationId
                    if track.IsPlaying and threatAnimations[animationId] then
                        attackTrack = track
                        break
                    end
                end
                threats[#threats + 1] = {
                    Root = data.Root,
                    Track = attackTrack,
                    Distance = distance,
                }
            end
            SharedRuntime:ForEachAliveTarget(collectThreat, myRoot, controller.DetectRange)
            table.sort(threats, function(first, second)
                return first.Distance < second.Distance
            end)
            return threats
        end

        local step = function()
            if not controller.Enabled then return end
            local character = LocalPlayer.Character
            local humanoid = character
                and character:FindFirstChildOfClass("Humanoid")
            local root = character
                and character:FindFirstChild("HumanoidRootPart")
            if not character or not humanoid or humanoid.Health <= 0 or not root then
                sendBlock(false, false)
                return
            end
            if isLocalActionBlocking(character, humanoid) then
                controller.BlockUntil = 0
                clearAnimationCache()
                sendBlock(false, false)
                return
            end

            local threats = getThreats(root)
            local closest = threats[1]
            if closest then
                local direction = closest.Root.Position - root.Position
                direction = Vector3.new(direction.X, 0, direction.Z)
                if direction.Magnitude > 0.001 then
                    root.CFrame = CFrame.lookAt(
                        root.Position,
                        root.Position + direction.Unit
                    )
                end
            end

            local now = os.clock()
            local shouldBlock = false
            for index = 1, #threats do
                local threat = threats[index]
                if threat.Track then
                    shouldBlock = true
                    if not controller.AnimationCache[threat.Track] then
                        controller.AnimationCache[threat.Track] = true
                        controller.BlockUntil = math.max(
                            controller.BlockUntil,
                            now + math.max(threat.Track.Length, 0.2)
                                + controller.BlockExtend
                        )
                    end
                elseif threat.Distance <= controller.DetectRange then
                    shouldBlock = true
                    controller.BlockUntil = math.max(controller.BlockUntil, now + 0.15)
                end
            end
            shouldBlock = shouldBlock or now < controller.BlockUntil
            if not shouldBlock then
                clearAnimationCache()
            end
            sendBlock(shouldBlock, false)
        end

        local function setEnabled(enabled)
            enabled = enabled == true
            if enabled == controller.Enabled then return end
            controller.Enabled = enabled
            if enabled then
                controller.Connection = RunService.RenderStepped:Connect(step)
            else
                if controller.Connection then
                    controller.Connection:Disconnect()
                    controller.Connection = nil
                end
                controller.BlockUntil = 0
                clearAnimationCache()
                if not BlockState.SimpleEnabled and not BlockState.PredictiveEnabled then
                    sendBlock(false, true)
                end
            end
        end

        controller.Send = function(_, wanted, force)
            return sendBlock(wanted, force)
        end
        controller.Step = function()
            return step()
        end
        controller.SetEnabled = function(_, enabled)
            return setEnabled(enabled)
        end

        return controller
    end
    local LegitAutoBlockV2 = createLegitAutoBlockV2(blockRemote)

    Groups.LegitDefense:AddToggle("LegitAutoBlockV2Toggle", {
        Text = "Legit Auto Block V2",
        Default = false,
        Callback = function(Value)
            if Value then
                local rageToggle = Options.AutoBlockToggle
                if rageToggle and rageToggle.Value then
                    rageToggle:SetValue(false)
                end
                local oldToggle = Options.AutoBlockV2Toggle
                if oldToggle and oldToggle.Value then
                    oldToggle:SetValue(false)
                end
            end
            LegitAutoBlockV2:SetEnabled(Value)
        end,
    }):AddKeyPicker("LegitAutoBlockV2Keybind", {
        Text = "Legit Auto Block V2 Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Groups.LegitDefense:AddSlider("LegitAutoBlockV2Range", {
        Text = "V2 Detect Range",
        Default = LegitAutoBlockV2.DetectRange,
        Min = 5,
        Max = 40,
        Rounding = 1,
        Callback = function(Value)
            LegitAutoBlockV2.DetectRange = Value
        end,
    })

    Groups.LegitDefense:AddButton("Reset All Legit Keybinds", function()
        for _, keybindId in ipairs({
            "BlockCounterKeybind",
            "HitCheckKeybind",
            "AutoDownslamKeybind",
            "AutoUppercutKeybind",
            "AbilityCooldownTrackerKeybind",
            "CooldownTrackerLocalKeybind",
            "CooldownTrackerOthersKeybind",
            "CooldownTrackerReadyKeybind",
            "DashPatcherHelperKeybind",
            "AutoBoneDashKeybind",
            "AutoLoopDashKeybind",
            "LegitAutoBlockKeybind",
            "LegitAutoBlockV2Keybind",
            "AutoWallComboKeybind",
        }) do
            local keybind = Options[keybindId]
            if keybind then
                keybind:SetValue({ "None", "Toggle", {} })
            end
        end
    end)

    local CounterAnimations = {
        ["rbxassetid://15853335966"] = true,
        ["rbxassetid://17561546657"] = true,
    }

    local function hookCounterCharacter(character, player)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 5)
        if not humanoid then return end

        local connection = humanoid.AnimationPlayed:Connect(function(track)
            if not state.antiCounterEnabled then return end
            local animationId = track.Animation and track.Animation.AnimationId
            if animationId and CounterAnimations[animationId] then
                state.countering[player] = true
                local stoppedConnection
                stoppedConnection = track.Stopped:Connect(function()
                    state.countering[player] = nil
                    if stoppedConnection then stoppedConnection:Disconnect() end
                end)
            end
        end)
        state.counterConnections[#state.counterConnections + 1] = connection
    end

    local function installCounterTracking()
        if state.counterHooksInstalled then return end
        state.counterHooksInstalled = true

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if player.Character then
                    hookCounterCharacter(player.Character, player)
                end
                state.counterConnections[#state.counterConnections + 1] = player.CharacterAdded:Connect(function(character)
                    hookCounterCharacter(character, player)
                end)
            end
        end

        state.counterConnections[#state.counterConnections + 1] = Players.PlayerAdded:Connect(function(player)
            state.counterConnections[#state.counterConnections + 1] = player.CharacterAdded:Connect(function(character)
                hookCounterCharacter(character, player)
            end)
        end)
    end

    Groups.RageCombat:AddToggle("AntiCounterToggle", {
        Text = "Anti Counter",
        Default = false,
        Callback = function(Value)
            state.antiCounterEnabled = Value
            if Value then
                installCounterTracking()
                local combat = getCombatModule()
                if combat and state.hitboxWrapper then
                    combat.Box = state.hitboxWrapper
                else
                    task.spawn(initializeCombatHooks)
                end
                local hit = getHitModule()
                if hit and state.hitProjectileWrapper then
                    hit.Projectile = state.hitProjectileWrapper
                end
            else
                table.clear(state.countering)
                if not state.enabled then
                    local combat = getCombatModule()
                    if combat and state.originalHitBox and combat.Box == state.hitboxWrapper then
                        combat.Box = state.originalHitBox
                    end
                end
                local hit = getHitModule()
                if hit and state.originalHitProjectile
                    and hit.Projectile == state.hitProjectileWrapper then
                    hit.Projectile = state.originalHitProjectile
                end
            end
        end,
    })

    Library:OnUnload(function()
        BlockState.SimpleEnabled = false
        BlockState.PredictiveEnabled = false
        RemoteCache.RageAutoBlockEnabled = false
        if BlockState.SimpleThread then
            pcall(task.cancel, BlockState.SimpleThread)
            BlockState.SimpleThread = nil
        end
        if BlockState.PredictiveJobActive then
            SharedRuntime:RemoveJob(BlockState.PredictiveJobName, "Heartbeat")
            BlockState.PredictiveJobActive = false
        end
        disconnectAbilityThreatSignal()
        removeDebugCombatHooks()
        removeCombatActionHook()
        resetPredictiveBlock(true)
        removeAutoBlockValidateHook()
        LegitAutoBlockV2:SetEnabled(false)
    end)
end

do
    local BringAllConfig = {
        Enabled = false,
        PullInterval = 5.0,
        AbilityRepeatCount = 1,
        DamageMultiplier = 3,
        Generation = 0,
        PullLoopThread = nil,
        AbilityLoopThread = nil,
        ActiveTasks = {},
        TargetMode = "All",
        SelectedPlayers = {},
    }

    local bringAllDependencies = {}
    bringAllDependencies.Remotes = ReplicatedStorage:FindFirstChild("Remotes")
    bringAllDependencies.AbilitiesRemotes = bringAllDependencies.Remotes and bringAllDependencies.Remotes:FindFirstChild("Abilities")
    bringAllDependencies.CombatRemotes = bringAllDependencies.Remotes and bringAllDependencies.Remotes:FindFirstChild("Combat")
    bringAllDependencies.AbilityRemote = bringAllDependencies.AbilitiesRemotes
        and bringAllDependencies.AbilitiesRemotes:FindFirstChild("Ability")
    bringAllDependencies.AbilityCanceledRemote = bringAllDependencies.AbilitiesRemotes
        and bringAllDependencies.AbilitiesRemotes:FindFirstChild("AbilityCanceled")
    bringAllDependencies.ActionRemote = bringAllDependencies.CombatRemotes
        and bringAllDependencies.CombatRemotes:FindFirstChild("Action")
    bringAllDependencies.GonAbilities = ReplicatedStorage:FindFirstChild("Characters")
    bringAllDependencies.GonAbilities = bringAllDependencies.GonAbilities and bringAllDependencies.GonAbilities:FindFirstChild("Gon")
    bringAllDependencies.GonAbilities = bringAllDependencies.GonAbilities and bringAllDependencies.GonAbilities:FindFirstChild("Abilities")
    bringAllDependencies.RemoteLibrary = RemoteCache.RemoteLibrary

    local function getLocalRootPart()
        return LocalPlayer.Character
            and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    end

    local function getBringTargets()
        local targets = table.create(math.max(#SharedRuntime.PlayerOrder - 1, 0))
        SharedRuntime:ForEachAliveTarget(function(player, data)
            if BringAllConfig.TargetMode == "All"
                or BringAllConfig.SelectedPlayers[player.Name] == true then
                targets[#targets + 1] = data.Character
            end
        end)
        return targets
    end

    local function getBringPlayerNames()
        local names = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                names[#names + 1] = player.Name
            end
        end
        table.sort(names, function(first, second)
            return first:lower() < second:lower()
        end)
        if #names == 0 then
            names[1] = "No players"
        end
        return names
    end

    local function sendBringDash()
        local rootPart = getLocalRootPart()
        if rootPart then
            pcall(function()
                if not bringAllDependencies.RemoteLibrary then
                    local core = RemoteCache.Core or require(ReplicatedStorage:WaitForChild("Core"))
                    bringAllDependencies.RemoteLibrary = core.Library("Remote")
                    RemoteCache.RemoteLibrary = bringAllDependencies.RemoteLibrary
                end
                bringAllDependencies.RemoteLibrary.Send("Dash", rootPart.CFrame, "L", 1)
            end)
        end
    end

    local function sendBringAbility(abilityNumber, targets, generation)
        if not BringAllConfig.Enabled or generation ~= BringAllConfig.Generation then return end
        local character = LocalPlayer.Character
        if not character then return end
        local rootPart = getLocalRootPart()
        if not rootPart then return end
        targets = targets or getBringTargets()
        if #targets == 0 then return end

        local ability = bringAllDependencies.GonAbilities and bringAllDependencies.GonAbilities:FindFirstChild(abilityNumber)
        if not ability
            or not bringAllDependencies.AbilityRemote
            or not bringAllDependencies.ActionRemote
            or not bringAllDependencies.AbilityCanceledRemote then
            return
        end

        for _, targetCharacter in ipairs(targets) do
            if not BringAllConfig.Enabled or generation ~= BringAllConfig.Generation then return end
            local targetRootPart = targetCharacter:FindFirstChild("HumanoidRootPart")
            if targetRootPart then
                local hitboxCFrame = targetRootPart.CFrame * CFrame.new(
                    math.random(-300, 300),
                    math.random(-30, 30),
                    math.random(-300, 300)
                )

                local actionId = math.random(100000, 9999999)
                local actionNumber = "Action" .. math.random(1000, 9999)
                local damageMultiplier = math.max(
                    math.floor(tonumber(BringAllConfig.DamageMultiplier) or 1),
                    1
                )
                local repeatedHitCharacters = table.create(damageMultiplier, targetCharacter)

                pcall(function()
                    if not BringAllConfig.Enabled or generation ~= BringAllConfig.Generation then return end
                    bringAllDependencies.AbilityRemote:FireServer(ability, actionId)
                    bringAllDependencies.ActionRemote:FireServer(
                        ability,
                        "Gon:Abilities:" .. abilityNumber,
                        1,
                        actionId,
                        {
                            HitboxCFrames = { hitboxCFrame },
                            BestHitCharacter = targetCharacter,
                            HitCharacters = repeatedHitCharacters,
                            Ignore = { [actionNumber] = { targetCharacter } },
                            DeathInfo = {},
                            Actions = { [actionNumber] = {} },
                            HitInfo = { Blocked = false, IsFacing = true, IsInFront = true },
                            BlockedCharacters = {},
                            ServerTime = tick(),
                            FromCFrame = hitboxCFrame,
                        },
                        actionNumber
                    )

                    task.wait(0.1)
                    if not BringAllConfig.Enabled or generation ~= BringAllConfig.Generation then return end
                    pcall(function()
                        bringAllDependencies.AbilityCanceledRemote:FireServer(ability)
                    end)
                end)
            end
        end
    end

    local function startBringAllTask(generation, callback)
        if not BringAllConfig.Enabled or generation ~= BringAllConfig.Generation then return end

        local activeTask
        activeTask = coroutine.create(function()
            if BringAllConfig.Enabled and generation == BringAllConfig.Generation then
                pcall(callback)
            end
            BringAllConfig.ActiveTasks[activeTask] = nil
        end)
        BringAllConfig.ActiveTasks[activeTask] = true
        task.spawn(activeTask)
    end

    local function pullBringTargets(generation)
        if not BringAllConfig.Enabled or generation ~= BringAllConfig.Generation then return end
        local character = LocalPlayer.Character
        if not character then return end

        local targets = getBringTargets()
        if #targets == 0 then return end

        startBringAllTask(generation, function()
            sendBringAbility("1", targets, generation)
            task.wait(0.05)
            sendBringAbility("1", targets, generation)
        end)
    end

    local function stopBringAll()
        BringAllConfig.Enabled = false
        BringAllConfig.Generation = BringAllConfig.Generation + 1

        if BringAllConfig.PullLoopThread then
            pcall(task.cancel, BringAllConfig.PullLoopThread)
            BringAllConfig.PullLoopThread = nil
        end
        if BringAllConfig.AbilityLoopThread then
            pcall(task.cancel, BringAllConfig.AbilityLoopThread)
            BringAllConfig.AbilityLoopThread = nil
        end

        for activeTask in pairs(BringAllConfig.ActiveTasks) do
            pcall(task.cancel, activeTask)
        end
        table.clear(BringAllConfig.ActiveTasks)
    end

    local function startBringAll(targetMode)
        if BringAllConfig.Enabled then return end
        BringAllConfig.TargetMode = targetMode or "All"
        BringAllConfig.Enabled = true
        BringAllConfig.Generation = BringAllConfig.Generation + 1
        local generation = BringAllConfig.Generation

        BringAllConfig.PullLoopThread = task.spawn(function()
            while BringAllConfig.Enabled and generation == BringAllConfig.Generation do
                pullBringTargets(generation)
                task.wait(BringAllConfig.PullInterval)
            end
        end)

        BringAllConfig.AbilityLoopThread = task.spawn(function()
            while BringAllConfig.Enabled and generation == BringAllConfig.Generation do
                local targets = getBringTargets()
                for _ = 1, BringAllConfig.AbilityRepeatCount do
                    startBringAllTask(generation, function()
                        sendBringAbility("1", targets, generation)
                    end)
                    startBringAllTask(generation, function()
                        sendBringAbility("1", targets, generation)
                    end)
                end
                if BringAllConfig.Enabled and generation == BringAllConfig.Generation then
                    sendBringDash()
                end
                task.wait(0.5)
            end
        end)
    end

    local BringAllToggle
    local BringSelectedToggle

    local BringPlayersDropdown = Groups.RageCombat:AddDropdown("BringSelectedPlayers", {
        Text = "Bring Players",
        Values = getBringPlayerNames(),
        Multi = true,
        Default = {},
        Searchable = true,
        Callback = function(value)
            BringAllConfig.SelectedPlayers = {}
            if type(value) == "table" then
                for playerName, selected in pairs(value) do
                    if selected and playerName ~= "No players" then
                        BringAllConfig.SelectedPlayers[playerName] = true
                    end
                end
            end
        end,
    })

    BringAllToggle = Groups.RageCombat:AddToggle("BringAllToggle", {
        Text = "Bring All",
        Default = false,
        Callback = function(value)
            if value then
                if BringSelectedToggle and BringSelectedToggle.Value then
                    BringSelectedToggle:SetValue(false)
                end
                startBringAll("All")
            elseif BringAllConfig.TargetMode == "All" then
                stopBringAll()
            end
        end,
    })

    BringSelectedToggle = Groups.RageCombat:AddToggle("BringSelectedToggle", {
        Text = "Bring Selected",
        Default = false,
        Callback = function(value)
            if value then
                if BringAllToggle and BringAllToggle.Value then
                    BringAllToggle:SetValue(false)
                end
                startBringAll("Selected")
            elseif BringAllConfig.TargetMode == "Selected" then
                stopBringAll()
            end
        end,
    })

    Library:GiveSignal(Players.PlayerAdded:Connect(function()
        task.wait(0.5)
        BringPlayersDropdown:SetValues(getBringPlayerNames())
        BringPlayersDropdown:SetValue(BringAllConfig.SelectedPlayers)
    end))

    Library:GiveSignal(Players.PlayerRemoving:Connect(function(player)
        BringAllConfig.SelectedPlayers[player.Name] = nil
        task.defer(function()
            BringPlayersDropdown:SetValues(getBringPlayerNames())
            BringPlayersDropdown:SetValue(BringAllConfig.SelectedPlayers)
        end)
    end))

    Library:OnUnload(function()
        stopBringAll()
    end)
end



local LagServerConfig = {
    LagServer = false
}

local LagServerToggle = Groups.RageLagServer:AddToggle("LagServerToggle", {
    Text = "Server Lag V1",
    Tooltip = "If you keep this enabled for too long, your ping might increase",
    Default = false,
    Callback = function(Value)
        LagServerConfig.LagServer = Value
        if LagServerConfig.LagServer then
            task.spawn(function()
                while LagServerConfig.LagServer do
                    local npcNames = {"Attacking Bum", "The Ultimate Bum"}
                    
                    for _, npcName in ipairs(npcNames) do
                        local targetNPC = workspace.Characters.NPCs:FindFirstChild(npcName)
                        if targetNPC then
                            local combatArgs = {
                                [1] = ReplicatedStorage.Characters.Gon.WallCombo,
                                [2] = "Characters:Gon:WallCombo",
                                [3] = 1,
                                [4] = 33036,
                                [5] = {
                                    HitboxCFrames = {},
                                    BestHitCharacter = targetNPC,
                                    HitCharacters = {targetNPC},
                                    Ignore = {},
                                    DeathInfo = {},
                                    Actions = {},
                                    HitInfo = {
                                        IsFacing = true,
                                        IsInFront = true
                                    },
                                    BlockedCharacters = {},
                                    FromCFrame = CFrame.new(534.693, 5.532, 79.486)
                                },
                                [6] = "Action651",
                                [7] = 0
                            }

                            local abilityArgs = {
                                [1] = ReplicatedStorage.Characters.Gon.WallCombo,
                                [2] = 33036,
                                [4] = targetNPC,
                                [5] = Vector3.new(527.693, 4.532, 79.978)
                            }

                            pcall(function()
                                ReplicatedStorage.Remotes.Abilities.Ability:FireServer(unpack(abilityArgs))
                                ReplicatedStorage.Remotes.Combat.Action:FireServer(unpack(combatArgs))
                            end)
                        end
                    end

                    task.wait()
                end
            end)
        end
    end 
})

local ServerLagV3Controller
do
    local ServerLagV3State = {
        Enabled = false,
        Thread = nil,
        SavedCFrame = nil,
        Generation = 0,
    }

    local function getServerLagV3Root()
        local character = LocalPlayer.Character
        return character and character:FindFirstChild("HumanoidRootPart")
    end

    local function moveServerLagV3Root(targetCFrame)
        local root = getServerLagV3Root()
        if not root then return nil end
        local moved = pcall(function()
            root.CollisionGroup = "None"
            root.CFrame = targetCFrame
        end)
        return moved and root or nil
    end

    local function stopServerLagV3()
        ServerLagV3State.Enabled = false
        ServerLagV3State.Generation = ServerLagV3State.Generation + 1
        local generation = ServerLagV3State.Generation
        local savedCFrame = ServerLagV3State.SavedCFrame
        ServerLagV3State.SavedCFrame = nil

        task.spawn(function()
            local root = getServerLagV3Root()
            if root then
                root.CFrame = CFrame.new(0, -120, 0)
                root.CollisionGroup = "None"
            end
            task.wait(0.2)
            if ServerLagV3State.Enabled or ServerLagV3State.Generation ~= generation then return end

            root = getServerLagV3Root()
            if not root then return end
            if savedCFrame then
                root.CFrame = savedCFrame
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
            root.CollisionGroup = "Characters"
        end)
    end

    local function startServerLagV3()
        if ServerLagV3State.Enabled then return end
        ServerLagV3State.Enabled = true
        ServerLagV3State.Generation = ServerLagV3State.Generation + 1
        local generation = ServerLagV3State.Generation

        ServerLagV3State.Thread = task.spawn(function()
            local remotes = ReplicatedStorage:WaitForChild("Remotes")
            local characterRemotes = remotes:WaitForChild("Character")
            local dashRemote = characterRemotes:WaitForChild("Dash")
            local dashArguments = {
                [1] = CFrame.new(0, 0, 0),
                [2] = "R",
                [3] = nil,
                [5] = nil,
            }

            while ServerLagV3State.Enabled
                and ServerLagV3State.Generation == generation do
                local currentRoot = getServerLagV3Root()
                if currentRoot then
                    if not ServerLagV3State.SavedCFrame then
                        ServerLagV3State.SavedCFrame = currentRoot.CFrame
                    end
                    currentRoot.CollisionGroup = "None"
                    pcall(function()
                        dashRemote:FireServer(table.unpack(dashArguments))
                    end)
                    task.wait()
                    if not ServerLagV3State.Enabled
                        or ServerLagV3State.Generation ~= generation then
                        break
                    end
                    moveServerLagV3Root(CFrame.new(870, 4.6, 460))
                    task.wait()
                    if not ServerLagV3State.Enabled
                        or ServerLagV3State.Generation ~= generation then
                        break
                    end
                    moveServerLagV3Root(CFrame.new(9e9, 4.6, 9e9))
                else
                    task.wait()
                end
            end
            if ServerLagV3State.Generation == generation then
                ServerLagV3State.Thread = nil
            end
        end)
    end

    ServerLagV3Controller = {
        Start = startServerLagV3,
        Stop = stopServerLagV3,
    }
end

local FakeLagController
do
    local environment = getgenv and getgenv() or _G
    local fakeLagState = environment.__FakeLagRuntime
    if type(fakeLagState) ~= "table" then
        fakeLagState = {}
        environment.__FakeLagRuntime = fakeLagState
    end

    if fakeLagState.Installed and fakeLagState.HookVersion ~= 2
        and type(hookfunction) == "function"
        and type(fakeLagState.HookTarget) == "function"
        and type(fakeLagState.OriginalSend) == "function" then
        pcall(hookfunction, fakeLagState.HookTarget, fakeLagState.OriginalSend)
        fakeLagState.Installed = false
        fakeLagState.OriginalSend = nil
        fakeLagState.HookTarget = nil
    end

    fakeLagState.Enabled = false
    fakeLagState.Interval = tonumber(fakeLagState.Interval) or 0.2
    fakeLagState.Generation = tonumber(fakeLagState.Generation) or 0
    fakeLagState.Pending = nil
    fakeLagState.PendingCFrame = nil
    fakeLagState.ExtraUpdates = fakeLagState.ExtraUpdates or {}
    fakeLagState.GhostEnabled = false
    if fakeLagState.GhostConnection then
        pcall(fakeLagState.GhostConnection.Disconnect, fakeLagState.GhostConnection)
        fakeLagState.GhostConnection = nil
    end
    if fakeLagState.GhostModel then
        pcall(fakeLagState.GhostModel.Destroy, fakeLagState.GhostModel)
    end
    fakeLagState.GhostModel = nil
    fakeLagState.GhostSource = nil
    fakeLagState.GhostSourceRoot = nil
    fakeLagState.GhostUpdateAccumulator = 0
    fakeLagState.GhostUpdateInterval = 1 / 30
    fakeLagState.GhostLastTargetCFrame = nil
    fakeLagState.LastSentCFrame = nil
    fakeLagState.LastSentCharacter = nil
    fakeLagState.LastRealCFrame = nil
    fakeLagState.InvisibleEnabled = false
    fakeLagState.InvisibleDepth = 100

    local function clearPending()
        fakeLagState.Pending = nil
        fakeLagState.PendingCFrame = nil
        table.clear(fakeLagState.ExtraUpdates)
    end

    local function canBufferReplication(character)
        if not character or character ~= LocalPlayer.Character or not character.Parent then
            return false
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        local health = humanoid and (humanoid:GetAttribute("Health") or humanoid.Health) or 0
        return root ~= nil and health > 0
            and character:GetAttribute("Cutscene") == nil
            and character:GetAttribute("Grabbed") == nil
            and character:GetAttribute("Victim") == nil
    end

    local function getInvisibleCFrame(realCFrame)
        if typeof(realCFrame) ~= "CFrame" then return realCFrame end
        return realCFrame + Vector3.new(0, -fakeLagState.InvisibleDepth, 0)
    end

    local function isDashActive(character)
        return _G.Dash ~= nil and _G.Dash ~= false
            or character ~= nil and character:GetAttribute("Dash") ~= nil
    end

    local function buildExtraUpdates()
        if next(fakeLagState.ExtraUpdates) == nil then return nil end
        local result = {}
        for key, value in pairs(fakeLagState.ExtraUpdates) do
            result[#result + 1] = { key, value }
        end
        return result
    end

    local function flushPending()
        local pending = fakeLagState.Pending
        local original = fakeLagState.OriginalSend
        if not pending or type(original) ~= "function" then
            clearPending()
            return false
        end

        pending[2] = workspace:GetServerTimeNow()
        pending[3] = fakeLagState.PendingCFrame or pending[3]
        pending[5] = buildExtraUpdates()
        local sentCFrame = pending[3]
        local sentCharacter = pending[6]
        clearPending()
        local success, result = pcall(original, table.unpack(pending, 1, pending.n or 6))
        if success and typeof(sentCFrame) == "CFrame" then
            fakeLagState.LastSentCFrame = sentCFrame
            fakeLagState.LastSentCharacter = sentCharacter
        end
        return success, result
    end

    local function destroyServerPositionGhost()
        local ghost = fakeLagState.GhostModel
        fakeLagState.GhostModel = nil
        fakeLagState.GhostSource = nil
        fakeLagState.GhostSourceRoot = nil
        fakeLagState.GhostPivotOffset = nil
        fakeLagState.GhostMotorPairs = nil
        fakeLagState.GhostUpdateAccumulator = 0
        fakeLagState.GhostLastTargetCFrame = nil
        if ghost then
            pcall(ghost.Destroy, ghost)
        end
    end

    local function createServerPositionGhost(character)
        destroyServerPositionGhost()
        if not character or not character.Parent then return nil end

        local previousArchivable = character.Archivable
        character.Archivable = true
        local success, ghost = pcall(character.Clone, character)
        character.Archivable = previousArchivable
        if not success or not ghost then return nil end

        ghost.Name = "ServerPositionPreview"
        local availableMotors = {}
        for _, descendant in ipairs(ghost:GetDescendants()) do
            if descendant:IsA("Script") or descendant:IsA("LocalScript")
                or descendant:IsA("ModuleScript") or descendant:IsA("Tool") then
                descendant:Destroy()
            elseif descendant:IsA("Humanoid") or descendant:IsA("Animator") then
                descendant:Destroy()
            elseif descendant:IsA("BasePart") then
                descendant.Anchored = descendant.Name == "HumanoidRootPart"
                descendant.CanCollide = false
                descendant.CanTouch = false
                descendant.CanQuery = false
                descendant.Massless = true
                descendant.CastShadow = false
                descendant.Material = Enum.Material.ForceField
                descendant.Color = Color3.fromRGB(60, 190, 255)
                descendant.Transparency = math.max(descendant.Transparency, 0.55)
            elseif descendant:IsA("Motor6D") then
                local part0 = descendant.Part0 and descendant.Part0.Name or ""
                local part1 = descendant.Part1 and descendant.Part1.Name or ""
                local key = descendant.Name .. "\0" .. part0 .. "\0" .. part1
                availableMotors[key] = availableMotors[key] or {}
                availableMotors[key][#availableMotors[key] + 1] = descendant
            elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
                descendant.Transparency = math.max(descendant.Transparency, 0.55)
            elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail")
                or descendant:IsA("Beam") then
                descendant.Enabled = false
            end
        end

        local motorPairs = {}
        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:IsA("Motor6D") then
                local part0 = descendant.Part0 and descendant.Part0.Name or ""
                local part1 = descendant.Part1 and descendant.Part1.Name or ""
                local key = descendant.Name .. "\0" .. part0 .. "\0" .. part1
                local matches = availableMotors[key]
                local mirror = matches and table.remove(matches, 1)
                if mirror then
                    motorPairs[#motorPairs + 1] = { descendant, mirror }
                end
            end
        end

        local highlight = Instance.new("Highlight")
        highlight.Name = "ServerPositionHighlight"
        highlight.Adornee = ghost
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = Color3.fromRGB(40, 170, 255)
        highlight.FillTransparency = 0.72
        highlight.OutlineColor = Color3.fromRGB(160, 225, 255)
        highlight.OutlineTransparency = 0.15
        highlight.Parent = ghost

        local sourceRoot = character:FindFirstChild("HumanoidRootPart")
        if not sourceRoot then
            ghost:Destroy()
            return nil
        end

        ghost.Parent = workspace
        fakeLagState.GhostModel = ghost
        fakeLagState.GhostSource = character
        fakeLagState.GhostSourceRoot = sourceRoot
        fakeLagState.GhostMotorPairs = motorPairs
        fakeLagState.GhostUpdateAccumulator = 0
        fakeLagState.GhostLastTargetCFrame = nil
        fakeLagState.GhostPivotOffset = sourceRoot
            and sourceRoot.CFrame:ToObjectSpace(character:GetPivot())
            or CFrame.identity
        return ghost
    end

    local updateServerPositionGhost = function(deltaTime)
        if not fakeLagState.GhostEnabled then return end
        local character = LocalPlayer.Character
        local root = fakeLagState.GhostSource == character
            and fakeLagState.GhostSourceRoot
            or character and character:FindFirstChild("HumanoidRootPart")
        if not character or not root then
            destroyServerPositionGhost()
            return
        end

        local ghost = fakeLagState.GhostModel
        if not ghost or not ghost.Parent or fakeLagState.GhostSource ~= character then
            ghost = createServerPositionGhost(character)
        end
        if not ghost then return end

        fakeLagState.GhostUpdateAccumulator =
            fakeLagState.GhostUpdateAccumulator + (tonumber(deltaTime) or 0)
        local updateInterval = fakeLagState.GhostUpdateInterval or (1 / 30)
        if fakeLagState.GhostUpdateAccumulator < updateInterval then
            return
        end
        fakeLagState.GhostUpdateAccumulator = 0

        local motorPairs = fakeLagState.GhostMotorPairs
        if motorPairs then
            for index = #motorPairs, 1, -1 do
                local pair = motorPairs[index]
                local sourceMotor = pair[1]
                local ghostMotor = pair[2]
                if sourceMotor.Parent and ghostMotor.Parent then
                    ghostMotor.Transform = sourceMotor.Transform
                else
                    table.remove(motorPairs, index)
                end
            end
        end

        local targetCFrame = fakeLagState.LastSentCharacter == character
            and fakeLagState.LastSentCFrame
            or root.CFrame
        if typeof(targetCFrame) == "CFrame"
            and targetCFrame ~= fakeLagState.GhostLastTargetCFrame then
            fakeLagState.GhostLastTargetCFrame = targetCFrame
            ghost:PivotTo(
                targetCFrame * (fakeLagState.GhostPivotOffset or CFrame.identity)
            )
        end
    end

    local function installFakeLagHook()
        if fakeLagState.Installed and type(fakeLagState.OriginalSend) == "function" then
            return true
        end
        if type(hookfunction) ~= "function" then return false, "hookfunction unavailable" end

        local remoteLibrary = RemoteCache.RemoteLibrary
        if not remoteLibrary then
            local core = RemoteCache.Core
            if not core then
                local success, result = RunWithIdentity(8, function()
                    return require(ReplicatedStorage:WaitForChild("Core"))
                end)
                core = success and result or nil
                if type(core) == "table" then
                    RemoteCache.Core = core
                end
            end
            if type(core) == "table" then
                local success, result = pcall(core.Library, "Remote")
                if success and type(result) == "table" then
                    remoteLibrary = result
                    RemoteCache.RemoteLibrary = result
                end
            end
        end

        local target = remoteLibrary and remoteLibrary.Send
        if type(target) ~= "function" then return false, "Remote.Send unavailable" end

        local original
        local protectedWrapper = function(remoteName, ...)
            if remoteName ~= "FullCustomReplicationUnreliable" then
                return original(remoteName, ...)
            end

            local arguments = table.pack(remoteName, ...)
            if typeof(arguments[3]) == "CFrame" then
                fakeLagState.LastRealCFrame = arguments[3]
            end
            local character = arguments[6]
            if fakeLagState.InvisibleEnabled and canBufferReplication(character)
                and typeof(arguments[3]) == "CFrame" then
                arguments[3] = getInvisibleCFrame(arguments[3])
            end

            if fakeLagState.Enabled and isDashActive(character) then
                flushPending()
                local success, result = pcall(
                    original,
                    table.unpack(arguments, 1, arguments.n)
                )
                if success and typeof(arguments[3]) == "CFrame" then
                    fakeLagState.LastSentCFrame = arguments[3]
                    fakeLagState.LastSentCharacter = character
                end
                return result
            end

            if not fakeLagState.Enabled then
                if typeof(arguments[3]) == "CFrame" then
                    fakeLagState.LastSentCFrame = arguments[3]
                    fakeLagState.LastSentCharacter = arguments[6]
                end
                return original(table.unpack(arguments, 1, arguments.n))
            end

            if not canBufferReplication(character) then
                clearPending()
                return original(table.unpack(arguments, 1, arguments.n))
            end

            fakeLagState.Pending = arguments
            if typeof(arguments[3]) == "CFrame" then
                fakeLagState.PendingCFrame = arguments[3]
            end
            local extras = arguments[5]
            if type(extras) == "table" then
                for index = 1, #extras do
                    local update = extras[index]
                    if type(update) == "table" and update[1] ~= nil then
                        fakeLagState.ExtraUpdates[update[1]] = update[2]
                    end
                end
            end
            return nil
        end
        local wrapper = function(remoteName, ...)
            return protectedWrapper(remoteName, ...)
        end

        local replacement = type(newcclosure) == "function" and newcclosure(wrapper) or wrapper
        local success, previous = pcall(hookfunction, target, replacement)
        if not success or type(previous) ~= "function" then
            return false, tostring(previous)
        end
        original = previous
        fakeLagState.OriginalSend = previous
        fakeLagState.HookTarget = target
        fakeLagState.Installed = true
        fakeLagState.HookVersion = 2
        return true
    end

    local function stopFakeLag()
        fakeLagState.Enabled = false
        fakeLagState.Generation = fakeLagState.Generation + 1
        flushPending()
    end

    local function setGhostEnabled(enabled)
        fakeLagState.GhostEnabled = enabled == true
        if not fakeLagState.GhostEnabled then
            if fakeLagState.GhostConnection then
                fakeLagState.GhostConnection:Disconnect()
                fakeLagState.GhostConnection = nil
            end
            destroyServerPositionGhost()
            return true
        end

        local installed, reason = installFakeLagHook()
        if not installed then
            fakeLagState.GhostEnabled = false
            destroyServerPositionGhost()
            Library:Notify("Server Position unavailable: " .. tostring(reason), 4)
            return false
        end
        if not fakeLagState.GhostConnection then
            fakeLagState.GhostConnection = RunService.Heartbeat:Connect(updateServerPositionGhost)
        end
        updateServerPositionGhost(fakeLagState.GhostUpdateInterval)
        return true
    end

    local function sendRealReplication()
        local original = fakeLagState.OriginalSend
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local realCFrame = fakeLagState.LastRealCFrame or (root and root.CFrame)
        if type(original) ~= "function" or not character or typeof(realCFrame) ~= "CFrame" then
            return false
        end

        clearPending()
        local success = pcall(
            original,
            "FullCustomReplicationUnreliable",
            workspace:GetServerTimeNow(),
            realCFrame,
            false,
            nil,
            character
        )
        if success then
            fakeLagState.LastSentCFrame = realCFrame
            fakeLagState.LastSentCharacter = character
        end
        return success
    end

    local function setInvisibleEnabled(enabled)
        enabled = enabled == true
        if enabled then
            local installed, reason = installFakeLagHook()
            if not installed then
                Library:Notify("Replication Invisible unavailable: " .. tostring(reason), 4)
                return false
            end
            fakeLagState.InvisibleEnabled = true
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local realCFrame = fakeLagState.LastRealCFrame or (root and root.CFrame)
            if character and typeof(realCFrame) == "CFrame"
                and type(fakeLagState.OriginalSend) == "function" then
                local invisibleCFrame = getInvisibleCFrame(realCFrame)
                pcall(
                    fakeLagState.OriginalSend,
                    "FullCustomReplicationUnreliable",
                    workspace:GetServerTimeNow(),
                    invisibleCFrame,
                    false,
                    nil,
                    character
                )
                fakeLagState.LastSentCFrame = invisibleCFrame
                fakeLagState.LastSentCharacter = character
            end
            return true
        end

        fakeLagState.InvisibleEnabled = false
        sendRealReplication()
        return true
    end

    local function startFakeLag()
        if fakeLagState.Enabled then return true end
        local installed, reason = installFakeLagHook()
        if not installed then
            Library:Notify("Fake Lag unavailable: " .. tostring(reason), 4)
            return false
        end

        fakeLagState.Enabled = true
        fakeLagState.Generation = fakeLagState.Generation + 1
        local generation = fakeLagState.Generation
        task.spawn(function()
            while fakeLagState.Enabled and fakeLagState.Generation == generation do
                task.wait(math.max(fakeLagState.Interval, 0.05))
                if not fakeLagState.Enabled or fakeLagState.Generation ~= generation then break end
                local pending = fakeLagState.Pending
                if pending and canBufferReplication(pending[6]) then
                    flushPending()
                else
                    clearPending()
                end
            end
        end)
        return true
    end

    FakeLagController = {
        Start = startFakeLag,
        Stop = stopFakeLag,
        SetInterval = function(value)
            fakeLagState.Interval = math.clamp(tonumber(value) or 0.2, 0.05, 1)
        end,
        SetGhostEnabled = setGhostEnabled,
        SetInvisibleEnabled = setInvisibleEnabled,
        DestroyGhost = function()
            fakeLagState.GhostEnabled = false
            if fakeLagState.GhostConnection then
                fakeLagState.GhostConnection:Disconnect()
                fakeLagState.GhostConnection = nil
            end
            destroyServerPositionGhost()
        end,
        DisableInvisible = function()
            fakeLagState.InvisibleEnabled = false
            sendRealReplication()
        end,
    }
end

do
local antiLagEnvironment = getgenv and getgenv() or _G
local antiLagState = antiLagEnvironment.__ServerLagGuardState

if type(antiLagState) ~= "table" then
    antiLagState = {
        Installed = false,
        ActionHookInstalled = false,
        DashHookInstalled = false,
        ReplicationHookInstalled = false,
        Sources = setmetatable({}, {__mode = "k"}),
        DashSources = setmetatable({}, {__mode = "k"}),
        ProtectedModuleCache = setmetatable({}, {__mode = "k"}),
        SuppressedPackets = {},
        SuppressedActionIds = {},
        SuppressedPacketOrder = {},
        SuppressedActionOrder = {},
    }
    antiLagEnvironment.__ServerLagGuardState = antiLagState
end

if antiLagState.Version ~= 12 then
    if antiLagState.DescendantConnection then
        pcall(antiLagState.DescendantConnection.Disconnect, antiLagState.DescendantConnection)
        antiLagState.DescendantConnection = nil
    end
    antiLagState.Sources = setmetatable({}, {__mode = "k"})
    antiLagState.ProtectedModuleCache = setmetatable({}, {__mode = "k"})
    antiLagState.SuppressedPackets = {}
    antiLagState.SuppressedActionIds = {}
    antiLagState.SuppressedPacketOrder = {}
    antiLagState.SuppressedActionOrder = {}
    antiLagState.SuppressedPacketHead = 1
    antiLagState.SuppressedPacketTail = 0
    antiLagState.SuppressedActionHead = 1
    antiLagState.SuppressedActionTail = 0
end

antiLagState.Version = 12
antiLagState.Enabled = false
antiLagState.StrictEnabled = false
antiLagState.MinimumAbilityInterval = 2.5
antiLagState.MinimumDashInterval = 0.75
antiLagState.MaximumCoordinate = 1000000
antiLagState.PacketLifetime = 3
antiLagState.MaximumSuppressedEntries = 512
antiLagState.GenericWindowDuration = 0.75
antiLagState.GenericWindowLimit = 8
antiLagState.GenericRapidInterval = 0.06
antiLagState.GenericRapidLimit = 3
antiLagState.GenericQuarantineDuration = 2.5
antiLagState.FallbackWindowDuration = 0.25
antiLagState.FallbackBurstLimit = 10
antiLagState.FallbackQuarantineDuration = 1.5
antiLagState.FallbackWindowStarted = 0
antiLagState.FallbackWindowCount = 0
antiLagState.FallbackQuarantinedUntil = 0
antiLagState.Sources = antiLagState.Sources or setmetatable({}, {__mode = "k"})
antiLagState.DashSources = antiLagState.DashSources or setmetatable({}, {__mode = "k"})
antiLagState.ProtectedModuleCache = antiLagState.ProtectedModuleCache or setmetatable({}, {__mode = "k"})
antiLagState.SuppressedPackets = antiLagState.SuppressedPackets or antiLagState.SuppressedIDs or {}
antiLagState.SuppressedActionIds = antiLagState.SuppressedActionIds or antiLagState.SuppressedActionIDs or {}
antiLagState.SuppressedPacketOrder = antiLagState.SuppressedPacketOrder or {}
antiLagState.SuppressedActionOrder = antiLagState.SuppressedActionOrder or {}
antiLagState.SuppressedPacketHead = antiLagState.SuppressedPacketHead or 1
antiLagState.SuppressedPacketTail = antiLagState.SuppressedPacketTail or 0
antiLagState.SuppressedActionHead = antiLagState.SuppressedActionHead or 1
antiLagState.SuppressedActionTail = antiLagState.SuppressedActionTail or 0
antiLagState.TransientFolders = {}

local strictFolderNames = {
    Effects = true,
    Rocks = true,
    Local = true,
    Physics = true,
    Simulation = true,
}

local strictEffectClasses = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Smoke = true,
    Fire = true,
    Sparkles = true,
    Explosion = true,
    Sound = true,
    Highlight = true,
}

local function antiLagPacketKey(owner, actionId)
    return tostring(owner or "") .. "\0" .. tostring(actionId or "")
end

local function refreshStrictFolders()
    table.clear(antiLagState.TransientFolders)

    local misc = workspace:FindFirstChild("Misc")
    if not misc then return end

    for folderName in pairs(strictFolderNames) do
        local folder = misc:FindFirstChild(folderName)
        if folder then
            antiLagState.TransientFolders[#antiLagState.TransientFolders + 1] = folder
        end
    end
    antiLagState.EffectsFolder = misc:FindFirstChild("Effects")
end

local function isStrictTransientInstance(instance)
    if not instance or not instance.Parent then return false end

    for _, folder in ipairs(antiLagState.TransientFolders) do
        if folder.Parent and instance ~= folder and instance:IsDescendantOf(folder) then
            if folder.Name == "Simulation"
                and instance.Parent == folder
                and instance:IsA("Folder") then
                return false
            end
            return true
        end
    end

    return strictEffectClasses[instance.ClassName] == true
        and instance:IsDescendantOf(workspace)
end

local function clearStrictTransientFolders()
    refreshStrictFolders()
    for _, folder in ipairs(antiLagState.TransientFolders) do
        if folder.Name == "Simulation" then
            for _, bucket in ipairs(folder:GetChildren()) do
                if bucket:IsA("Folder") then
                    for _, instance in ipairs(bucket:GetChildren()) do
                        pcall(instance.Destroy, instance)
                    end
                else
                    pcall(bucket.Destroy, bucket)
                end
            end
        else
            for _, instance in ipairs(folder:GetChildren()) do
                pcall(instance.Destroy, instance)
            end
        end
    end
end

local function shouldDestroyFallbackTransient(instance)
    if not antiLagState.Enabled or antiLagState.StrictEnabled
        or not instance or not instance.Parent then
        return false
    end
    if #antiLagState.TransientFolders == 0 then
        refreshStrictFolders()
    end
    if not isStrictTransientInstance(instance) then
        return false
    end

    local now = os.clock()
    if now - antiLagState.FallbackWindowStarted >= antiLagState.FallbackWindowDuration then
        antiLagState.FallbackWindowStarted = now
        antiLagState.FallbackWindowCount = 0
    end
    antiLagState.FallbackWindowCount = antiLagState.FallbackWindowCount + 1

    if antiLagState.FallbackWindowCount >= antiLagState.FallbackBurstLimit then
        antiLagState.FallbackQuarantinedUntil = now + antiLagState.FallbackQuarantineDuration
    end
    return now < antiLagState.FallbackQuarantinedUntil
end

local function cleanAntiLagCache(now)
    for key, expiresAt in pairs(antiLagState.SuppressedPackets) do
        if expiresAt <= now then
            antiLagState.SuppressedPackets[key] = nil
        end
    end
    for actionId, expiresAt in pairs(antiLagState.SuppressedActionIds) do
        if expiresAt <= now then
            antiLagState.SuppressedActionIds[actionId] = nil
        end
    end
end

local function classifyLagAbility(abilityModule)
    if typeof(abilityModule) ~= "Instance" then
        return false
    end

    local cached = antiLagState.ProtectedModuleCache[abilityModule]
    if cached ~= nil then
        return cached
    end

    local characters = antiLagState.CharactersFolder
    local isCharacterModule = abilityModule:IsA("ModuleScript")
        and characters ~= nil
        and abilityModule:IsDescendantOf(characters)
    local isWallCombo = isCharacterModule and abilityModule.Name == "WallCombo"
    local isLagServerV2 = abilityModule == antiLagState.LagServerV2Module
    local classification

    if isLagServerV2 then
        classification = "AlwaysBlock"
    elseif isWallCombo then
        classification = "KnownLagger"
    elseif isCharacterModule then
        classification = "Ability"
    else
        classification = false
    end

    antiLagState.ProtectedModuleCache[abilityModule] = classification
    return classification
end

local function storeBoundedSuppression(map, order, headField, tailField, key, expiresAt)
    if map[key] == nil then
        local tail = antiLagState[tailField] + 1
        antiLagState[tailField] = tail
        order[tail] = key
    end
    map[key] = expiresAt

    local head = antiLagState[headField]
    local tail = antiLagState[tailField]
    local maximum = antiLagState.MaximumSuppressedEntries

    while tail - head + 1 > maximum do
        local oldestKey = order[head]
        order[head] = nil
        head = head + 1
        if oldestKey ~= nil then
            map[oldestKey] = nil
        end
    end

    if head > 1024 then
        local remaining = tail - head + 1
        if remaining > 0 then
            table.move(order, head, tail, 1, order)
        end
        for index = math.max(remaining + 1, 1), tail do
            order[index] = nil
        end
        head = 1
        tail = math.max(remaining, 0)
    end

    antiLagState[headField] = head
    antiLagState[tailField] = tail
end

local function suppressLagPacket(sourceCharacter, actionId, now)
    local expiresAt = now + antiLagState.PacketLifetime
    local packetKey = antiLagPacketKey(sourceCharacter and sourceCharacter.Name or "", actionId)

    storeBoundedSuppression(
        antiLagState.SuppressedPackets,
        antiLagState.SuppressedPacketOrder,
        "SuppressedPacketHead",
        "SuppressedPacketTail",
        packetKey,
        expiresAt
    )

    if actionId ~= nil then
        storeBoundedSuppression(
            antiLagState.SuppressedActionIds,
            antiLagState.SuppressedActionOrder,
            "SuppressedActionHead",
            "SuppressedActionTail",
            tostring(actionId),
            expiresAt
        )
    end

    antiLagState.BlockedCalls = (antiLagState.BlockedCalls or 0) + 1
end

local function shouldBlockLagAbility(sourceCharacter, abilityModule, actionId)
    if sourceCharacter == LocalPlayer.Character
        or (not antiLagState.Enabled and not antiLagState.StrictEnabled) then
        return false
    end

    local now = os.clock()
    if antiLagState.StrictEnabled then
        antiLagState.BlockedCalls = (antiLagState.BlockedCalls or 0) + 1
        return true
    end

    local classification = classifyLagAbility(abilityModule)
    if not classification then
        return false
    end

    if classification == "AlwaysBlock" then
        antiLagState.BlockedCalls = (antiLagState.BlockedCalls or 0) + 1
        return true
    end

    local sourceState = sourceCharacter and antiLagState.Sources[sourceCharacter]
    if not sourceState then
        sourceState = {
            LastAccepted = 0,
            SeenIds = {},
            WindowStarted = now,
            WindowCount = 0,
            LastModule = nil,
            LastModuleTime = 0,
            RapidCount = 0,
            QuarantinedUntil = 0,
        }
        if sourceCharacter then
            antiLagState.Sources[sourceCharacter] = sourceState
        end
    end

    local actionKey = actionId ~= nil and tostring(actionId) or nil
    local duplicate = actionKey ~= nil and (sourceState.SeenIds[actionKey] or 0) > now
    local knownLagger = classification == "KnownLagger"

    if not sourceCharacter
        or duplicate
        or now < (sourceState.QuarantinedUntil or 0) then
        suppressLagPacket(sourceCharacter, actionId, now)
        return true
    end

    if knownLagger then
        if now - sourceState.LastAccepted < antiLagState.MinimumAbilityInterval then
            suppressLagPacket(sourceCharacter, actionId, now)
            return true
        end
    else
        if not Players:GetPlayerFromCharacter(sourceCharacter) then
            return false
        end

        if now - (sourceState.WindowStarted or 0) >= antiLagState.GenericWindowDuration then
            sourceState.WindowStarted = now
            sourceState.WindowCount = 0
        end
        sourceState.WindowCount = (sourceState.WindowCount or 0) + 1

        if sourceState.LastModule == abilityModule
            and now - (sourceState.LastModuleTime or 0) < antiLagState.GenericRapidInterval then
            sourceState.RapidCount = (sourceState.RapidCount or 0) + 1
        else
            sourceState.RapidCount = 1
        end
        sourceState.LastModule = abilityModule
        sourceState.LastModuleTime = now

        local exceededWindow = sourceState.WindowCount >= antiLagState.GenericWindowLimit
        local exceededRapid = sourceState.RapidCount >= antiLagState.GenericRapidLimit
        if exceededWindow or exceededRapid then
            sourceState.QuarantinedUntil = now + antiLagState.GenericQuarantineDuration
            suppressLagPacket(sourceCharacter, actionId, now)
            return true
        end
    end

    sourceState.LastAccepted = now
    if actionKey then
        sourceState.SeenIds[actionKey] = now + antiLagState.PacketLifetime
    end
    if now - (antiLagState.LastCleanup or 0) >= 5 then
        antiLagState.LastCleanup = now
        cleanAntiLagCache(now)
        for seenId, expiresAt in pairs(sourceState.SeenIds) do
            if expiresAt <= now then
                sourceState.SeenIds[seenId] = nil
            end
        end
    end
    return false
end

local function shouldBlockIndexedAction(abilityModule, actionId)
    if not antiLagState.Enabled and not antiLagState.StrictEnabled then
        return false
    end
    local classification = classifyLagAbility(abilityModule)
    if antiLagState.StrictEnabled and classification then
        return true
    end
    if classification == "AlwaysBlock" then
        return true
    end
    if not classification then
        return false
    end
    return (antiLagState.SuppressedActionIds[tostring(actionId)] or 0) > os.clock()
end

local function shouldBlockDash(sourceCharacter)
    if (not antiLagState.Enabled and not antiLagState.StrictEnabled)
        or not sourceCharacter
        or sourceCharacter == LocalPlayer.Character
        or not Players:GetPlayerFromCharacter(sourceCharacter) then
        return false
    end

    if antiLagState.StrictEnabled then
        return true
    end

    local now = os.clock()
    local lastDash = antiLagState.DashSources[sourceCharacter] or 0
    antiLagState.DashSources[sourceCharacter] = now
    return now - lastDash < antiLagState.MinimumDashInterval
end

local function shouldBlockReplication(sourceCharacter, replicatedCFrame)
    if (not antiLagState.Enabled and not antiLagState.StrictEnabled)
        or sourceCharacter == LocalPlayer.Character
        or not sourceCharacter
        or not Players:GetPlayerFromCharacter(sourceCharacter) then
        return false
    end

    if typeof(replicatedCFrame) ~= "CFrame" then
        return false
    end

    local position = replicatedCFrame.Position
    local limit = antiLagState.MaximumCoordinate
    return position.X ~= position.X
        or position.Y ~= position.Y
        or position.Z ~= position.Z
        or math.abs(position.X) > limit
        or math.abs(position.Y) > limit
        or math.abs(position.Z) > limit
end

local function destroySuppressedInstance(instance)
    if (not antiLagState.Enabled and not antiLagState.StrictEnabled)
        or not instance
        or not instance.Parent then
        return
    end

    if antiLagState.StrictEnabled then
        if #antiLagState.TransientFolders == 0 then
            refreshStrictFolders()
        end
        if isStrictTransientInstance(instance) then
            pcall(instance.Destroy, instance)
            return
        end
    end

    local owner = instance:GetAttribute("Owner")
    local actionId = instance:GetAttribute("ID")
    if owner == nil or actionId == nil then
        return
    end

    if (antiLagState.SuppressedPackets[antiLagPacketKey(owner, actionId)] or 0) > os.clock() then
        pcall(instance.Destroy, instance)
    end
end

antiLagState.ShouldBlockAbility = shouldBlockLagAbility
antiLagState.ShouldBlockAction = shouldBlockIndexedAction
antiLagState.ShouldBlockDash = shouldBlockDash
antiLagState.ShouldBlockReplication = shouldBlockReplication
antiLagState.DestroySuppressedInstance = destroySuppressedInstance
antiLagState.ShouldBlock = shouldBlockLagAbility
antiLagState.ShouldBlockIndexedAction = shouldBlockIndexedAction
antiLagState.DestroyInstance = destroySuppressedInstance

local function installAntiLagServer()
    local characters = ReplicatedStorage:FindFirstChild("Characters")
    if not characters then
        return false
    end

    antiLagState.CharactersFolder = characters
    refreshStrictFolders()
    local mob = characters:FindFirstChild("Mob")
    local abilities = mob and mob:FindFirstChild("Abilities")
    antiLagState.LagServerV2Module = abilities and abilities:FindFirstChild("4")

    for _, characterFolder in ipairs(characters:GetChildren()) do
        local wallCombo = characterFolder:FindFirstChild("WallCombo")
        if wallCombo and wallCombo:IsA("ModuleScript") then
            antiLagState.ProtectedModuleCache[wallCombo] = "KnownLagger"
        end
    end
    if antiLagState.LagServerV2Module then
        antiLagState.ProtectedModuleCache[antiLagState.LagServerV2Module] = "AlwaysBlock"
    end

    local combatScripts = LocalPlayer:WaitForChild("PlayerScripts"):FindFirstChild("Combat")
    if not combatScripts then
        return false
    end

    if not antiLagState.Installed and type(hookfunction) == "function" then
        local abilityScript = combatScripts:FindFirstChild("Ability")
        local ok, abilityRuntime = pcall(require, abilityScript)
        if ok and type(abilityRuntime) == "table" and type(abilityRuntime.Run) == "function" then
            local originalRun
            local protectedWrapper = function(sourceCharacter, abilityModule, actionId, ...)
                local blocker = antiLagState.ShouldBlockAbility
                if blocker and blocker(sourceCharacter, abilityModule, actionId) then
                    return nil
                end
                return originalRun(sourceCharacter, abilityModule, actionId, ...)
            end
            local wrapper = function(sourceCharacter, abilityModule, actionId, ...)
                return protectedWrapper(sourceCharacter, abilityModule, actionId, ...)
            end
            originalRun = hookfunction(abilityRuntime.Run, newcclosure and newcclosure(wrapper) or wrapper)
            antiLagState.OriginalRun = originalRun
            antiLagState.Installed = true
        end
    end

    local getEnvironment = getsenv or (debug and debug.getsafeenv)
    if not antiLagState.ActionHookInstalled and type(hookfunction) == "function" and getEnvironment then
        pcall(function()
            local environment = getEnvironment(combatScripts:WaitForChild("Action"))
            local target = environment and environment.addToIndex
            if type(target) ~= "function" then return end
            local original
            local protectedWrapper = function(index, abilityModule, abilityPath, actionNumber, actionId, ...)
                local blocker = antiLagState.ShouldBlockAction
                if blocker and blocker(abilityModule, actionId) then return nil end
                return original(index, abilityModule, abilityPath, actionNumber, actionId, ...)
            end
            local wrapper = function(index, abilityModule, abilityPath, actionNumber, actionId, ...)
                return protectedWrapper(index, abilityModule, abilityPath, actionNumber, actionId, ...)
            end
            original = hookfunction(target, newcclosure and newcclosure(wrapper) or wrapper)
            antiLagState.OriginalAddToIndex = original
            antiLagState.ActionHookInstalled = true
        end)
    end

    if not antiLagState.DashHookInstalled and type(hookfunction) == "function" and getEnvironment then
        pcall(function()
            local environment = getEnvironment(combatScripts:WaitForChild("Dash"))
            local target = environment and environment.runAnimation
            if type(target) ~= "function" then return end
            local original
            local protectedWrapper = function(sourceCharacter, ...)
                local blocker = antiLagState.ShouldBlockDash
                if blocker and blocker(sourceCharacter) then return nil end
                return original(sourceCharacter, ...)
            end
            local wrapper = function(sourceCharacter, ...)
                return protectedWrapper(sourceCharacter, ...)
            end
            original = hookfunction(target, newcclosure and newcclosure(wrapper) or wrapper)
            antiLagState.OriginalRunAnimation = original
            antiLagState.DashHookInstalled = true
        end)
    end

    if not antiLagState.ReplicationHookInstalled and type(hookfunction) == "function" and getEnvironment then
        pcall(function()
            local characterScripts = LocalPlayer.PlayerScripts:FindFirstChild("Character")
            local scriptInstance = characterScripts and characterScripts:FindFirstChild("FullCustomReplication")
            local environment = scriptInstance and getEnvironment(scriptInstance)
            local target = environment and environment.addToIndex
            if type(target) ~= "function" then return end
            local original
            local protectedWrapper = function(sourceCharacter, timestamp, replicatedCFrame, ...)
                local blocker = antiLagState.ShouldBlockReplication
                if blocker and blocker(sourceCharacter, replicatedCFrame) then return nil end
                return original(sourceCharacter, timestamp, replicatedCFrame, ...)
            end
            local wrapper = function(sourceCharacter, timestamp, replicatedCFrame, ...)
                return protectedWrapper(sourceCharacter, timestamp, replicatedCFrame, ...)
            end
            original = hookfunction(target, newcclosure and newcclosure(wrapper) or wrapper)
            antiLagState.OriginalReplicationAddToIndex = original
            antiLagState.ReplicationHookInstalled = true
        end)
    end

    antiLagState.HasPrimaryHook = antiLagState.Installed == true
    antiLagState.MobileFallback = not antiLagState.HasPrimaryHook

    return true
end

local function updateAntiLagDescendantConnection()
    local shouldConnect = antiLagState.Enabled or antiLagState.StrictEnabled
    if shouldConnect and not antiLagState.DescendantConnection then
        refreshStrictFolders()
        local connectionRoot = workspace:FindFirstChild("Misc") or workspace
        antiLagState.DescendantRoot = connectionRoot
        antiLagState.DescendantConnection = connectionRoot.DescendantAdded:Connect(function(instance)
            if antiLagState.StrictEnabled then
                if #antiLagState.TransientFolders == 0 then
                    refreshStrictFolders()
                end
                if isStrictTransientInstance(instance) then
                    pcall(instance.Destroy, instance)
                    return
                end
            end

            if shouldDestroyFallbackTransient(instance) then
                pcall(instance.Destroy, instance)
                antiLagState.FallbackBlocked = (antiLagState.FallbackBlocked or 0) + 1
                return
            end

            local shouldInspect = antiLagState.Enabled and instance:GetAttribute("ID") ~= nil
            if shouldInspect then
                task.defer(function()
                    local destroy = antiLagState.DestroySuppressedInstance
                    if destroy then destroy(instance) end
                end)
            end
        end)
    elseif not shouldConnect and antiLagState.DescendantConnection then
        antiLagState.DescendantConnection:Disconnect()
        antiLagState.DescendantConnection = nil
        antiLagState.DescendantRoot = nil
    end
end

local function clearAntiLagRuntimeState()
    table.clear(antiLagState.SuppressedPackets)
    table.clear(antiLagState.SuppressedActionIds)
    table.clear(antiLagState.SuppressedPacketOrder)
    table.clear(antiLagState.SuppressedActionOrder)
    antiLagState.SuppressedPacketHead = 1
    antiLagState.SuppressedPacketTail = 0
    antiLagState.SuppressedActionHead = 1
    antiLagState.SuppressedActionTail = 0
    antiLagState.Sources = setmetatable({}, {__mode = "k"})
    antiLagState.DashSources = setmetatable({}, {__mode = "k"})
    antiLagState.FallbackWindowStarted = 0
    antiLagState.FallbackWindowCount = 0
    antiLagState.FallbackQuarantinedUntil = 0
end

local function setAntiLagServerEnabled(enabled)
    antiLagState.Enabled = enabled == true
    if antiLagState.Enabled then
        task.spawn(function()
            pcall(installAntiLagServer)
            updateAntiLagDescendantConnection()
        end)
    else
        updateAntiLagDescendantConnection()
        if not antiLagState.StrictEnabled then
            clearAntiLagRuntimeState()
        end
    end
end

local function setAntiLagServerV2Enabled(enabled)
    antiLagState.StrictEnabled = enabled == true
    if antiLagState.StrictEnabled then
        task.spawn(function()
            pcall(installAntiLagServer)
            updateAntiLagDescendantConnection()
            clearStrictTransientFolders()
        end)
    else
        updateAntiLagDescendantConnection()
        if not antiLagState.Enabled then
            clearAntiLagRuntimeState()
        end
    end
end

antiLagState.SetEnabled = setAntiLagServerEnabled
antiLagState.SetStrictEnabled = setAntiLagServerV2Enabled

Library:OnUnload(function()
    antiLagState.Enabled = false
    antiLagState.StrictEnabled = false
    updateAntiLagDescendantConnection()
    clearAntiLagRuntimeState()
end)
end

Groups.RageAntiLag:AddToggle("AntiLagServerToggle", {
    Text = "Anti Lag Server",
    Default = false,
    Callback = function(Value)
        local environment = getgenv and getgenv() or _G
        local state = environment.__ServerLagGuardState
        if state and state.SetEnabled then
            state.SetEnabled(Value)
        end
    end,
})

Groups.RageAntiLag:AddToggle("AntiLagServerV2Toggle", {
    Text = "Anti Lag V2",
    Default = false,
    Callback = function(Value)
        local environment = getgenv and getgenv() or _G
        local state = environment.__ServerLagGuardState
        if state and state.SetStrictEnabled then
            state.SetStrictEnabled(Value)
        end
    end,
})


Groups.RageLagServer:AddToggle("ServerLagV3Toggle", {
    Text = "Server Lag V2",
    Default = false,
    Callback = function(Value)
        if Value then
            ServerLagV3Controller.Start()
        else
            ServerLagV3Controller.Stop()
        end
    end,
})

do
local FakeLagToggle
FakeLagToggle = Groups.RageFakeLag:AddToggle("FakeLagToggle", {
    Text = "Fake Lag",
    Default = false,
    Callback = function(value)
        if value then
            if not FakeLagController.Start() then
                task.defer(function()
                    if FakeLagToggle and FakeLagToggle.Value == true then
                        FakeLagToggle:SetValue(false)
                    end
                end)
            end
        else
            FakeLagController.Stop()
        end
    end,
})

Groups.RageFakeLag:AddSlider("FakeLagIntervalMs", {
    Text = "Fake Lag Interval",
    Default = 200,
    Min = 50,
    Max = 1000,
    Rounding = 0,
    Suffix = " ms",
    Callback = function(value)
        FakeLagController.SetInterval(value / 1000)
    end,
})

local ServerPositionGhostToggle
ServerPositionGhostToggle = Groups.RageFakeLag:AddToggle("ServerPositionGhostToggle", {
    Text = "Show Server Position",
    Default = false,
    Callback = function(value)
        if not FakeLagController.SetGhostEnabled(value) and value then
            task.defer(function()
                if ServerPositionGhostToggle
                    and ServerPositionGhostToggle.Value == true then
                    ServerPositionGhostToggle:SetValue(false)
                end
            end)
        end
    end,
})

end

Library:OnUnload(function()
    ServerLagV3Controller.Stop()
    FakeLagController.Stop()
    FakeLagController.DisableInvisible()
    FakeLagController.DestroyGhost()
end)


local WallComboConfig = {
    WallComboEnabled = false,
    WallComboMethod = "Method 1",
    WallComboModule1 = nil,
    coreModule = nil,
    renderConnectionName = "WallComboV2",
    WallComboActionIDCounter = 0,
    WallComboIgnoreFriends = false,
    WallComboDelay = 0.016,
    LastWallComboExecution = 0,
}

local function ensureWallComboModules()
    if not WallComboConfig.WallComboModule1 then
        local success, result = RunWithIdentity(8, function()
            return require(LocalPlayer.PlayerScripts.Combat.Melee)
        end)
        if success and type(result) == "table" and result.WallCombo then
            WallComboConfig.WallComboModule1 = result
        end
    end

    if not WallComboConfig.coreModule then
        local core = RemoteCache.Core
        if type(core) ~= "table" then
            local success, result = RunWithIdentity(8, function()
                return require(ReplicatedStorage.Core)
            end)
            if success and type(result) == "table" then
                core = result
                RemoteCache.Core = result
            end
        end
        WallComboConfig.coreModule = core
    end

    return WallComboConfig.WallComboModule1 ~= nil
        and WallComboConfig.coreModule ~= nil
end

do
    local runtime = {
        Enabled = false,
        Busy = false,
        NextReadyAt = 0,
        JobName = "WallComboUpdate",
        AbilityConnection = nil,
        ClearConnection = nil,
        CharacterConnection = nil,
    }

    local wallRaycastParams = RaycastParams.new()
    wallRaycastParams.FilterType = Enum.RaycastFilterType.Include
    wallRaycastParams.RespectCanCollide = true

    local function getWallComboCooldown()
        local settings = ReplicatedStorage:FindFirstChild("Settings")
        local cooldowns = settings and settings:FindFirstChild("Cooldowns")
        local wallCombo = cooldowns and cooldowns:FindFirstChild("WallCombo")
        local multiplier = wallCombo and tonumber(wallCombo.Value) or 100
        return 15 * (multiplier / 100)
    end

    local function setCooldown()
        runtime.NextReadyAt = os.clock() + getWallComboCooldown()
    end

    local function isLocalCharacterAvailable(character, humanoid, root)
        if not character or not humanoid or not root then return false end
        local health = humanoid:GetAttribute("Health") or humanoid.Health
        if health <= 0 or character:GetAttribute("Melee") ~= true then
            return false
        end

        return not (
            character:GetAttribute("Pending")
            or character:GetAttribute("Pushback")
            or character:GetAttribute("Knockback")
            or character:GetAttribute("Ragdoll")
            or character:GetAttribute("Grabbed")
            or character:GetAttribute("Stop")
            or character:GetAttribute("Invalidated")
            or character:GetAttribute("Stun")
            or character:GetAttribute("Stunned")
        )
    end

    local function hasWallAhead(root)
        local map = workspace:FindFirstChild("Map")
        if not map then return false end
        wallRaycastParams.FilterDescendantsInstances = { map }

        local result = workspace:Raycast(
            root.Position - Vector3.new(0, 1, 0),
            root.CFrame.LookVector * 15,
            wallRaycastParams
        )
        return result ~= nil
            and result.Instance ~= nil
            and result.Instance.Transparency ~= 1
    end

    local function attemptWallCombo()
        if not runtime.Enabled
            or runtime.Busy
            or WallComboConfig.WallComboEnabled
            or os.clock() < runtime.NextReadyAt then
            return
        end

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not isLocalCharacterAvailable(character, humanoid, root)
            or not hasWallAhead(root) then
            return
        end

        if not ensureWallComboModules() then return end

        runtime.Busy = true
        local success, activated = RunWithIdentity(
            5,
            WallComboConfig.WallComboModule1.WallCombo
        )
        runtime.Busy = false

        if success and activated == true then
            setCooldown()
        end
    end

    local function disconnectSignals()
        for _, connectionName in ipairs({
            "AbilityConnection",
            "ClearConnection",
            "CharacterConnection",
        }) do
            local connection = runtime[connectionName]
            if connection then
                connection:Disconnect()
                runtime[connectionName] = nil
            end
        end
    end

    local function connectSignals()
        disconnectSignals()

        local remoteLibrary = RemoteCache.RemoteLibrary
        if not remoteLibrary and RemoteCache.Core then
            local success, result = pcall(RemoteCache.Core.Library, "Remote")
            if success and type(result) == "table" then
                remoteLibrary = result
                RemoteCache.RemoteLibrary = result
            end
        end

        if remoteLibrary and type(remoteLibrary.Get) == "function" then
            local abilitySuccess, abilitySignal = pcall(remoteLibrary.Get, "Ability")
            if abilitySuccess and abilitySignal then
                runtime.AbilityConnection = abilitySignal:Connect(function(character, module)
                    if runtime.Enabled
                        and character == LocalPlayer.Character
                        and typeof(module) == "Instance"
                        and module.Name == "WallCombo" then
                        setCooldown()
                    end
                end)
            end

            local clearSuccess, clearSignal = pcall(remoteLibrary.Get, "ClearCooldowns")
            if clearSuccess and clearSignal then
                runtime.ClearConnection = clearSignal:Connect(function()
                    runtime.NextReadyAt = 0
                end)
            end
        end

        runtime.CharacterConnection = LocalPlayer.CharacterAdded:Connect(function()
            runtime.NextReadyAt = 0
            runtime.Busy = false
        end)
    end

    local function setEnabled(enabled)
        runtime.Enabled = enabled
        runtime.Busy = false

        if enabled then
            if not ensureWallComboModules() then
                runtime.Enabled = false
                Library:Notify("Auto Wall Combo unavailable: combat modules could not be loaded.", 3)
                return false
            end
            connectSignals()
            SharedRuntime:AddJob(runtime.JobName, "Heartbeat", 0.025, attemptWallCombo)
        else
            SharedRuntime:RemoveJob(runtime.JobName, "Heartbeat")
            disconnectSignals()
        end
        return true
    end

    local autoWallComboToggle
    autoWallComboToggle = Groups.LegitFinishers:AddToggle("AutoWallComboToggle", {
        Text = "Auto Wall Combo",
        Default = false,
        Callback = function(value)
            if not setEnabled(value) and autoWallComboToggle then
                task.defer(function()
                    if autoWallComboToggle.Value then
                        autoWallComboToggle:SetValue(false)
                    end
                end)
            end
        end,
    })

    autoWallComboToggle:AddKeyPicker("AutoWallComboKeybind", {
        Text = "Auto Wall Combo Keybind",
        NoUI = true,
        Mode = "Toggle",
        Default = "None",
        SyncToggleState = true,
    })

    Library:OnUnload(function()
        runtime.Enabled = false
        SharedRuntime:RemoveJob(runtime.JobName, "Heartbeat")
        disconnectSignals()
    end)
end

local function WC_GetCurrentCharacter()
    local success, result = pcall(function()
        return LocalPlayer.Data.Character.Value
    end)
    
    if success and result then
        return result
    end
    return "Unknown"
end

local function WC_HasWallCombo(characterName)
    local success, result = pcall(function()
        local charactersFolder = ReplicatedStorage:WaitForChild("Characters")
        if not charactersFolder:FindFirstChild(characterName) then
            return false
        end
        
        local characterFolder = charactersFolder[characterName]
        return characterFolder:FindFirstChild("WallCombo") ~= nil
    end)
    
    return success and result
end

local function WC_GenerateActionID()
    WallComboConfig.WallComboActionIDCounter = WallComboConfig.WallComboActionIDCounter + 1
    return WallComboConfig.WallComboActionIDCounter + math.random(1000, 5000)
end

local function WC_FindNearestPlayer()
    local localData = SharedRuntime:GetCharacterData(LocalPlayer)
    local humanoidRootPart = localData and localData.Root
    if not humanoidRootPart then return nil end
    
    local nearestPlayer = nil
    local shortestDistance = math.huge
    
    SharedRuntime:ForEachAliveTarget(function(player, _, distance)
        if distance < shortestDistance
            and not (WallComboConfig.WallComboIgnoreFriends
                and LocalPlayer:IsFriendsWith(player.UserId)) then
            shortestDistance = distance
            nearestPlayer = player
        end
    end, humanoidRootPart, 50)
    
    return nearestPlayer
end


local function WC_GetWallPosition()
    local character = LocalPlayer.Character
    if not character then return Vector3.new(0, 0, 0) end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return Vector3.new(0, 0, 0) end
    
    local lookVector = humanoidRootPart.CFrame.LookVector
    local wallPosition = humanoidRootPart.Position + (lookVector * 5)
    
    return wallPosition
end

local function WC_GetFromCFrame()
    local character = LocalPlayer.Character
    if not character then return CFrame.new() end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return CFrame.new() end
    
    return humanoidRootPart.CFrame
end

local function wallcomboMethod1()
    local currentCharacter = WC_GetCurrentCharacter()
    
    if not WC_HasWallCombo(currentCharacter) then
        return false
    end
    
    local targetPlayer = WC_FindNearestPlayer()
    if not targetPlayer or not targetPlayer.Character then
        return false
    end
    
    local localChar = LocalPlayer.Character
    if not localChar then return false end
    
    local success = pcall(function()
        local abilityObject = ReplicatedStorage:WaitForChild("Characters"):WaitForChild(currentCharacter):WaitForChild("WallCombo")
        local abilityRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Abilities"):WaitForChild("Ability")
        local combatRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Combat"):WaitForChild("Action")
        
        local actionId = WC_GenerateActionID()
        local serverTime = tick()
        local wallPosition = WC_GetWallPosition()
        local fromCFrame = WC_GetFromCFrame()

        local abilityArgs = {
            abilityObject,
            actionId,
            [4] = targetPlayer.Character,
            [5] = wallPosition
        }
        abilityRemote:FireServer(unpack(abilityArgs))

        local combatArgs1 = {
            abilityObject,
            "Characters:" .. currentCharacter .. ":WallCombo",
            1,
            actionId,
            {
                HitboxCFrames = {},
                BestHitCharacter = targetPlayer.Character,
                HitCharacters = {targetPlayer.Character},
                Ignore = {},
                DeathInfo = {},
                BlockedCharacters = {},
                HitInfo = {
                    IsFacing = true,
                    GetUp = true,
                    IsInFront = true,
                    Blocked = false
                },
                ServerTime = serverTime,
                Actions = {},
                FromCFrame = fromCFrame
            },
            "Action" .. math.random(1000, 9999),
            0
        }
        combatRemote:FireServer(unpack(combatArgs1))

        local combatArgs2 = {
            abilityObject,
            "Characters:" .. currentCharacter .. ":WallCombo",
            2,
            actionId,
            {
                HitboxCFrames = {CFrame.new(wallPosition)},
                BestHitCharacter = targetPlayer.Character,
                HitCharacters = {targetPlayer.Character},
                Ignore = {ActionNumber1 = {targetPlayer.Character}},
                DeathInfo = {},
                BlockedCharacters = {},
                HitInfo = {IsFacing = true, IsInFront = true, Blocked = false},
                ServerTime = serverTime,
                Actions = {ActionNumber1 = {}},
                FromCFrame = fromCFrame
            },
            "Action" .. math.random(1000, 9999)
        }
        combatRemote:FireServer(unpack(combatArgs2))

        local combatArgs3 = {
            abilityObject,
            "Characters:" .. currentCharacter .. ":WallCombo",
            3,
            actionId,
            {
                HitboxCFrames = {CFrame.new(wallPosition)},
                BestHitCharacter = targetPlayer.Character,
                HitCharacters = {targetPlayer.Character},
                Ignore = {ActionNumber1 = {targetPlayer.Character}},
                DeathInfo = {},
                BlockedCharacters = {},
                HitInfo = {IsFacing = true, IsInFront = true, Blocked = false},
                ServerTime = serverTime,
                Actions = {ActionNumber1 = {}},
                FromCFrame = fromCFrame
            },
            "Action" .. math.random(1000, 9999)
        }
        combatRemote:FireServer(unpack(combatArgs3))

        local combatArgs4 = {
            abilityObject,
            "Characters:" .. currentCharacter .. ":WallCombo",
            4,
            actionId,
            {
                HitboxCFrames = {CFrame.new(wallPosition), CFrame.new(wallPosition)},
                BestHitCharacter = targetPlayer.Character,
                HitCharacters = {targetPlayer.Character},
                Ignore = {},
                DeathInfo = {},
                BlockedCharacters = {},
                HitInfo = {IsFacing = true, IsInFront = true, Blocked = false},
                ServerTime = serverTime,
                Actions = {
                    ActionNumber1 = {
                        [targetPlayer.Name] = {
                            StartCFrameStr = tostring(CFrame.new(targetPlayer.Character.HumanoidRootPart.Position)),
                            ImpulseVelocity = Vector3.new(-67499, 150000, 307),
                            AbilityName = "WallCombo",
                            RotVelocityStr = "0.000000,0.000000,-0.000000",
                            VelocityStr = "0.000000,0.000000,0.000000",
                            Gravity = 200000,
                            RotImpulseVelocity = Vector3.new(8977, -5293, 6185),
                            Seed = math.random(100000000, 999999999),
                            LookVectorStr = tostring(fromCFrame.LookVector),
                            Duration = 2
                        }
                    }
                },
                FromCFrame = fromCFrame
            },
            "Action" .. math.random(1000, 9999),
            0.1
        }
        combatRemote:FireServer(unpack(combatArgs4))
    end)
    
    return success
end

local function wallcomboMethod2()
    if not WallComboConfig.coreModule then return end

    local character = LocalPlayer.Character
    if not character then return end

    local head = character:FindFirstChild("Head")
    if not head then return end

    local char = LocalPlayer.Data.Character
    local chars = ReplicatedStorage.Characters

    local res = WallComboConfig.coreModule.Get("Combat","Hit").Box(nil, character, {Size = Vector3.new(50,50,50)})
    if res then
        if WallComboConfig.WallComboIgnoreFriends then
            local targetPlayer = Players:GetPlayerFromCharacter(res)
            if targetPlayer and LocalPlayer:IsFriendsWith(targetPlayer.UserId) then
                return
            end
        end
        
        pcall(WallComboConfig.coreModule.Get("Combat","Ability").Activate,
            chars[char.Value].WallCombo,
            res,
            head.Position + Vector3.new(0,0,2.5)
        )
    end
end

local executeWallCombo = function()
    if not WallComboConfig.WallComboEnabled then return end

    local now = os.clock()
    if now - WallComboConfig.LastWallComboExecution < WallComboConfig.WallComboDelay then
        return
    end
    WallComboConfig.LastWallComboExecution = now

    RunWithIdentity(5, function()
        if WallComboConfig.WallComboMethod == "Method 1" then
            wallcomboMethod1()
        else
            wallcomboMethod2()
        end
    end)
end

local WallComboDropdown = Groups.RageWallCombo:AddDropdown("WallComboMethod", {
    Text = "WallCombo Method",
    Values = {"Method 1", "Method 2"},
    Multi = false,
    Default = 1,
})

WallComboDropdown:OnChanged(function(Value)
    WallComboConfig.WallComboMethod = Value
    
    if WallComboConfig.WallComboEnabled then
        if Value == "Method 1" then
            KillAuraConfig.KillAuraRangeEnabled = true
            startKillAuraRange()
        else
            KillAuraConfig.KillAuraRangeEnabled = false
            stopKillAuraRange()
        end
    end
end)

Groups.RageWallCombo:AddSlider("WallComboSpeed", {
    Text = "WallCombo Speed (ms)",
    Default = 16,
    Min = 1,
    Max = 1000,
    Rounding = 0,
    Suffix = " ms",
    Callback = function(Value)
        WallComboConfig.WallComboDelay = Value / 1000
    end,
})

local wallcomboTogg
wallcomboTogg = Groups.RageWallCombo:AddToggle("WallcomboToggle", {
    Text = "Spam WallCombo",
    Default = false,
    Callback = function(Value)
        if Value and not ensureWallComboModules() then
            WallComboConfig.WallComboEnabled = false
            Library:Notify("WallCombo unavailable: combat modules could not be loaded.", 3)
            task.defer(function()
                if wallcomboTogg and wallcomboTogg.Value == true then
                    wallcomboTogg:SetValue(false)
                end
            end)
            return
        end
        WallComboConfig.WallComboEnabled = Value

        if Value then
            WallComboConfig.LastWallComboExecution = 0
            if WallComboConfig.WallComboMethod == "Method 1" then
                KillAuraConfig.KillAuraRangeEnabled = true
                startKillAuraRange()
            end
            RunService:BindToRenderStep(WallComboConfig.renderConnectionName,Enum.RenderPriority.Input.Value,executeWallCombo)
        else
            KillAuraConfig.KillAuraRangeEnabled = false
            stopKillAuraRange()
            RunService:UnbindFromRenderStep(WallComboConfig.renderConnectionName)
        end
    end
})

wallcomboTogg:AddKeyPicker("Wallcombobind", {
    Text = "WallCombo Keybind",
    NoUI = true,
    Mode = "Toggle",
    Default = "None",
    SyncToggleState = true,
})

Groups.RageWallCombo:AddButton("Reset WallCombo Keybind", function()
    Options.Wallcombobind:SetValue({ "None", "Toggle", {} })
end)

Groups.RageWallCombo:AddToggle("WallComboIgnoreFriendsToggle", {
    Text = "Ignore Friends",
    Default = false,
    Callback = function(Value)
        WallComboConfig.WallComboIgnoreFriends = Value
    end
})



local AbilitySpamModule = {
    enabled = false,
    selectedAbility = "All",
    spamSpeed = 0.1,
    lastSpamTime = 0,
    loopConnection = nil,
    isTransformed = false,
}
local AbilityIgnoreFriends = false
local Core = RemoteCache.Core or require(ReplicatedStorage:WaitForChild("Core"))
RemoteCache.Core = RemoteCache.Core or Core

function AbilitySpamModule:InitTransformTracking()
    pcall(function()
        self.isTransformed = LocalPlayer.Info.Transform.Value or false
        
        LocalPlayer.Info.Transform:GetPropertyChangedSignal("Value"):Connect(function()
            self.isTransformed = LocalPlayer.Info.Transform.Value
        end)
    end)
end

function AbilitySpamModule:GetAbilityPath(characterName, abilityNumber)
    local folderName = self.isTransformed and "Ultimates" or "Abilities"
    return ReplicatedStorage:WaitForChild("Characters"):WaitForChild(characterName):WaitForChild(folderName):WaitForChild(tostring(abilityNumber))
end

function AbilitySpamModule:ReplaceAbilityString(str)
    if self.isTransformed then
        return string.gsub(str, "Abilities", "Ultimates")
    end
    return str
end

function AbilitySpamModule:GetCurrentCharacter()
    local success, result = pcall(function()
        return LocalPlayer.Data.Character.Value
    end)
    
    if success and result then
        return result
    end
    return "Unknown"
end

function AbilitySpamModule:HasAbilities(characterName, abilityNumber)
    local success, result = pcall(function()
        local charactersFolder = ReplicatedStorage:WaitForChild("Characters")
        
        if not charactersFolder:FindFirstChild(characterName) then
            return false
        end
        
        local characterFolder = charactersFolder[characterName]
        local folderName = self.isTransformed and "Ultimates" or "Abilities"
        local abilitiesFolder = characterFolder:FindFirstChild(folderName)
        
        if not abilitiesFolder then
            return false
        end
        
        if abilityNumber == "All" then
            return abilitiesFolder:FindFirstChild("1") and 
                   abilitiesFolder:FindFirstChild("2") and 
                   abilitiesFolder:FindFirstChild("3") and 
                   abilitiesFolder:FindFirstChild("4")
        else
            return abilitiesFolder:FindFirstChild(tostring(abilityNumber)) ~= nil
        end
    end)
    
    return success and result
end

function AbilitySpamModule:FindNearestTarget()
    local localData = SharedRuntime:GetCharacterData(LocalPlayer)
    local character = localData and localData.Character
    if not character then return nil end
    
    local humanoidRootPart = localData.Root
    if not humanoidRootPart then return nil end
    
    local nearestTarget = nil
    local shortestDistance = math.huge
    
    SharedRuntime:ForEachAliveTarget(function(player, targetData, distance)
        if distance < shortestDistance
            and not (AbilityIgnoreFriends and LocalPlayer:IsFriendsWith(player.UserId)) then
            shortestDistance = distance
            nearestTarget = {
                Player = player,
                Character = targetData.Character,
                HRP = targetData.Root
            }
        end
    end, humanoidRootPart)
    
    local charactersFolder = workspace:FindFirstChild("Characters")
    if charactersFolder then
        local npcsFolder = charactersFolder:FindFirstChild("NPCs")
        if npcsFolder then
            for _, npc in pairs(npcsFolder:GetChildren()) do
                if npc:IsA("Model") then
                    local npcRoot = npc:FindFirstChild("HumanoidRootPart")
                    local npcHumanoid = npc:FindFirstChild("Humanoid")
                    
                    if npcRoot and npcHumanoid then
                        local health = npcHumanoid:GetAttribute("Health") or npcHumanoid.Health
                        if health > 0 then
                            local distance = (humanoidRootPart.Position - npcRoot.Position).Magnitude
                            if distance < shortestDistance then
                                shortestDistance = distance
                                nearestTarget = {
                                    Player = nil,
                                    Character = npc,
                                    HRP = npcRoot
                                }
                            end
                        end
                    end
                end
            end
        end
    end
    
    return nearestTarget
end

function AbilitySpamModule:GetNearestCFrame()
    local target = self:FindNearestTarget()
    if target and target.HRP then
        return target.HRP.CFrame
    end
    return CFrame.new(0, 0, 0)
end

function AbilitySpamModule:UseAbility1()
    local currentCharacter = self:GetCurrentCharacter()
    if not self:HasAbilities(currentCharacter, 1) then return false end
    
    local target = self:FindNearestTarget()
    if not target then return false end

    local targetCharacter = target.Character
    local targetCFrame = target.HRP.CFrame
    local targetPlayer = target.Player
    
    local abilityPath = self:GetAbilityPath(currentCharacter, 1)
    local abilityString = self:ReplaceAbilityString(currentCharacter..":Abilities:1")
    
    pcall(function()
        ReplicatedStorage.Remotes.Abilities.Ability:FireServer(abilityPath, 9000000)
        
        ReplicatedStorage.Remotes.Combat.Action:FireServer(
            abilityPath,
            abilityString,
            1,
            9000000,
            {
                HitboxCFrames = {targetCFrame, targetCFrame},
                BestHitCharacter = targetCharacter,
                HitCharacters = {targetCharacter},
                Ignore = {},
                DeathInfo = {},
                BlockedCharacters = {},
                HitInfo = {IsFacing = false, IsInFront = true, GetUp = false},
                ServerTime = tick(),
                Actions = {},
                FromCFrame = targetCFrame
            },
            "Action181",
            0
        )
        
        local targetName = targetPlayer and targetPlayer.Name or targetCharacter.Name
        ReplicatedStorage.Remotes.Combat.Action:FireServer(
            abilityPath,
            abilityString,
            2,
            9000000,
            {
                HitboxCFrames = {targetCFrame},
                BestHitCharacter = targetCharacter,
                HitCharacters = {targetCharacter},
                Ignore = {},
                DeathInfo = {},
                BlockedCharacters = {},
                HitInfo = {IsFacing = true, GetUp = false, IsInFront = true, Blocked = false},
                ServerTime = tick(),
                Actions = {
                    ActionNumber1 = {
                        [targetName] = {
                            StartCFrameStr = tostring(targetCFrame),
                            ImpulseVelocity = Vector3.new(146848, 100000, -30590),
                            AbilityName = "1",
                            RotVelocityStr = "0,0,0",
                            VelocityStr = "0,0,0",
                            Duration = 2,
                            RotImpulseVelocity = Vector3.new(-1862, -1429, 1704),
                            Seed = math.random(1, 1000000),
                            LookVectorStr = "0.978985,0,-0.203931"
                        }
                    }
                },
                FromCFrame = targetCFrame
            },
            "Action185"
        )
    end)
    
    return true
end

function AbilitySpamModule:UseAbility2()
    local currentCharacter = self:GetCurrentCharacter()
    if not self:HasAbilities(currentCharacter, 2) then return false end
    
    local target = self:FindNearestTarget()
    if not target then return false end

    local targetCharacter = target.Character
    local targetCFrame = target.HRP.CFrame
    local targetPlayer = target.Player
    
    local abilityPath = self:GetAbilityPath(currentCharacter, 2)
    local abilityString = self:ReplaceAbilityString(currentCharacter..":Abilities:2")
    
    pcall(function()
        ReplicatedStorage.Remotes.Abilities.Ability:FireServer(abilityPath, 9000000)
        
        ReplicatedStorage.Remotes.Combat.Projectile:FireServer(
            abilityPath,
            abilityString,
            1,
            9000000,
            {
                FilterList = {},
                StartCFrame = targetCFrame,
                RunOnUpdate = function() end,
                ServerTime = tick(),
                RunBeforeActions = function() end
            }
        )
        
        ReplicatedStorage.Remotes.Character.DashAbility:FireServer(
            targetCFrame,
            abilityPath,
            9000000,
            1,
            Vector3.new(0.85, 0, -0.52)
        )
        
        local targetName = targetPlayer and targetPlayer.Name or targetCharacter.Name
        ReplicatedStorage.Remotes.Combat.Action:FireServer(
            abilityPath,
            abilityString,
            3,
            9000000,
            {
                HitboxCFrames = {targetCFrame},
                BestHitCharacter = targetCharacter,
                HitCharacters = {targetCharacter},
                Ignore = {},
                DeathInfo = {},
                RockCFrame = targetCFrame,
                ServerTime = tick(),
                HitInfo = {IsFacing = true, IsInFront = false, Blocked = false},
                BlockedCharacters = {},
                Actions = {
                    ActionNumber1 = {
                        [targetName] = {
                            StartCFrameStr = tostring(targetCFrame),
                            ImpulseVelocity = Vector3.new(0, 175000, 0),
                            AbilityName = "2",
                            RotVelocityStr = "0,0,0",
                            VelocityStr = "0,0,0",
                            Duration = 2,
                            RotImpulseVelocity = Vector3.new(9258, 8919, 6283),
                            Seed = math.random(1, 1000000),
                            LookVectorStr = "0.835728,0,-0.549143"
                        }
                    }
                },
                FromCFrame = targetCFrame
            },
            "Action246"
        )
    end)
    
    return true
end

function AbilitySpamModule:UseAbility3()
    local currentCharacter = self:GetCurrentCharacter()
    if not self:HasAbilities(currentCharacter, 3) then return false end
    
    local target = self:FindNearestTarget()
    if not target then return false end

    local targetCharacter = target.Character
    local targetCFrame = target.HRP.CFrame
    local targetPlayer = target.Player
    
    local abilityPath = self:GetAbilityPath(currentCharacter, 3)
    local abilityString = self:ReplaceAbilityString(currentCharacter..":Abilities:3")
    
    pcall(function()
        ReplicatedStorage.Remotes.Abilities.Ability:FireServer(abilityPath, 9000000)
        
        local targetName = targetPlayer and targetPlayer.Name or targetCharacter.Name
        ReplicatedStorage.Remotes.Combat.Action:FireServer(
            abilityPath,
            abilityString,
            1,
            9000000,
            {
                HitboxCFrames = {targetCFrame},
                BestHitCharacter = targetCharacter,
                HitCharacters = {targetCharacter},
                Ignore = {},
                DeathInfo = {},
                RockCFrame = targetCFrame,
                ServerTime = tick(),
                HitInfo = {IsFacing = false, IsInFront = true, GetUp = false},
                BlockedCharacters = {},
                Actions = {
                    ActionNumber1 = {
                        [targetName] = {
                            StartCFrameStr = tostring(targetCFrame),
                            ImpulseVelocity = Vector3.new(0, 100000, 0),
                            AbilityName = "3",
                            RotVelocityStr = "0,0,0",
                            VelocityStr = "0,0,0",
                            Duration = 1,
                            NoVFX = true,
                            RotImpulseVelocity = Vector3.new(-14724, 11564, -13069),
                            Seed = math.random(1, 1000000),
                            LookVectorStr = "2.228760,-0.009538,0.471676",
                            NoRagdollCancel = true
                        }
                    }
                },
                FromCFrame = targetCFrame
            },
            "Action282",
            0
        )
        
        for i = 2, 5 do
            ReplicatedStorage.Remotes.Combat.Action:FireServer(
                abilityPath,
                abilityString,
                i,
                9000000,
                {
                    HitboxCFrames = {targetCFrame, targetCFrame},
                    BestHitCharacter = targetCharacter,
                    HitCharacters = {targetCharacter},
                    Ignore = {},
                    DeathInfo = {},
                    BlockedCharacters = {},
                    HitInfo = {IsFacing = true, GetUp = true, IsInFront = true, Blocked = false},
                    ServerTime = tick(),
                    Actions = {},
                    FromCFrame = targetCFrame
                },
                "Action28"..tostring(i+1),
                0
            )
        end
    end)
    
    return true
end

function AbilitySpamModule:UseAbility4()
    local currentCharacter = self:GetCurrentCharacter()
    if not self:HasAbilities(currentCharacter, 4) then return false end
    
    local target = self:FindNearestTarget()
    if not target then return false end

    local targetCharacter = target.Character
    local targetCFrame = target.HRP.CFrame
    local targetPlayer = target.Player
    
    local abilityPath = self:GetAbilityPath(currentCharacter, 4)
    local abilityString = self:ReplaceAbilityString(currentCharacter..":Abilities:4")
    
    pcall(function()
        ReplicatedStorage.Remotes.Abilities.Ability:FireServer(abilityPath, 9000000)
        
        local actionNumbers = {377, 380, 383, 384, 385, 387, 389}
        local targetName = targetPlayer and targetPlayer.Name or targetCharacter.Name
        
        for i = 1, 7 do
            local args = {
                abilityPath,
                abilityString,
                i,
                9000000,
                {
                    HitboxCFrames = {targetCFrame, targetCFrame},
                    BestHitCharacter = targetCharacter,
                    HitCharacters = {targetCharacter},
                    Ignore = i > 2 and {ActionNumber1 = {targetCharacter}} or {},
                    DeathInfo = {},
                    BlockedCharacters = {},
                    HitInfo = {
                        IsFacing = i == 1 or i == 2 and false or true,
                        IsInFront = i <= 2 and true or false,
                        Blocked = i > 2 and false or nil
                    },
                    ServerTime = tick(),
                    Actions = i > 2 and {ActionNumber1 = {}} or {},
                    FromCFrame = targetCFrame
                },
                "Action"..tostring(actionNumbers[i])
            }
            
            if i == 2 then
                table.insert(args, 0.1)
            end
            
            if i == 7 then
                args[5].RockCFrame = targetCFrame
                args[5].Actions = {
                    ActionNumber1 = {
                        [targetName] = {
                            StartCFrameStr = tostring(targetCFrame),
                            ImpulseVelocity = Vector3.new(1901, -25000, 291),
                            AbilityName = "4",
                            RotVelocityStr = "0,0,0",
                            VelocityStr = "1.900635,0.010867,0.291061",
                            Duration = 2,
                            RotImpulseVelocity = Vector3.new(5868, -6649, -7414),
                            Seed = math.random(1, 1000000),
                            LookVectorStr = "0.988493,0,0.151268"
                        }
                    }
                }
            end
            
            ReplicatedStorage.Remotes.Combat.Action:FireServer(unpack(args))
        end
    end)
    
    return true
end

function AbilitySpamModule:UseAllAbilities()
    self:UseAbility1()
    task.wait(0.01)
    self:UseAbility2()
    task.wait(0.01)
    self:UseAbility3()
    task.wait(0.01)
    self:UseAbility4()
end

function AbilitySpamModule:Start()
    if self.loopConnection then return end
    
    self.enabled = true
    
    self.loopConnection = task.spawn(function()
        while self.enabled do
            local currentTime = tick()
            
            if currentTime - self.lastSpamTime >= self.spamSpeed then
                self.lastSpamTime = currentTime
                
                if self.selectedAbility == "All" then
                    self:UseAllAbilities()
                elseif self.selectedAbility == "1 Ability" then
                    self:UseAbility1()
                elseif self.selectedAbility == "2 Ability" then
                    self:UseAbility2()
                elseif self.selectedAbility == "3 Ability" then
                    self:UseAbility3()
                elseif self.selectedAbility == "4 Ability" then
                    self:UseAbility4()
                end
                
                task.wait(0.01)
                pcall(function()
                    local currentChar = self:GetCurrentCharacter()
                    ReplicatedStorage.Remotes.Abilities.AbilityCanceled:FireServer(
                        ReplicatedStorage.Characters:WaitForChild(currentChar):WaitForChild("WallCombo")
                    )
                end)
            end
            
            task.wait(0.01)
        end
    end)
end

function AbilitySpamModule:Stop()
    self.enabled = false
    if self.loopConnection then
        task.cancel(self.loopConnection)
        self.loopConnection = nil
    end
end

function AbilitySpamModule:SetAbility(ability)
    self.selectedAbility = ability
end

function AbilitySpamModule:SetSpeed(speed)
    self.spamSpeed = speed
end

AbilitySpamModule:InitTransformTracking()

local AbilityToggle = Groups.RageSpamAbility:AddToggle("SpamAbilityToggle", {
    Text = "Spam Ability",
    Default = false,
    Callback = function(Value)
        if Value then
            AbilitySpamModule:Start()
        else
            AbilitySpamModule:Stop()
        end
    end
})

AbilityToggle:AddKeyPicker("SpamAbilityBind", {
    Text = "Spam Ability Keybind",
    NoUI = true,
    Mode = "Toggle",
    Default = "None",
    SyncToggleState = true,
})

Groups.RageSpamAbility:AddButton("Reset Spam Ability Keybind", function()
    Options.SpamAbilityBind:SetValue({ "None", "Toggle", {} })
end)

local AbilityIgnoreFriendsToggle = Groups.RageSpamAbility:AddToggle("AbilityIgnoreFriendsToggle", {
    Text = "Ignore Friends",
    Default = false,
    Callback = function(Value)
        AbilityIgnoreFriends = Value
    end
})

local AbilityDropdown = Groups.RageSpamAbility:AddDropdown("AbilitySelection", {
    Text = "Select Ability",
    Values = {"All", "1 Ability", "2 Ability", "3 Ability", "4 Ability"},
    Multi = false,
    Default = 1,
})

AbilityDropdown:OnChanged(function(Value)
    AbilitySpamModule:SetAbility(Value)
end)


Groups.RageSpamAbility:AddSlider("AbilitySpamSpeed", {
    Text = "Spam Speed (ms)",
    Default = 100,
    Min = 1,
    Max = 1000,
    Rounding = 0,
    Suffix = " ms",
    Callback = function(Value)
        AbilitySpamModule:SetSpeed(Value / 1000)
    end,
})

-- ========== MOVEMENT TAB ==========
local RespawnRuntime = {
    FastRespawn = false,
    ReturnToDeathPosition = false,
    DeathHandled = false,
    SavedCFrame = nil,
    LastSafeCFrame = nil,
    RestoreGeneration = 0,
    CharacterConnections = {},
    CharacterAddedConnection = nil,
}

local function disconnectRespawnCharacter()
    for index = #RespawnRuntime.CharacterConnections, 1, -1 do
        local connection = RespawnRuntime.CharacterConnections[index]
        if connection and connection.Connected then
            connection:Disconnect()
        end
        RespawnRuntime.CharacterConnections[index] = nil
    end
end

local function isValidRespawnCFrame(value)
    if typeof(value) ~= "CFrame" then return false end
    local position = value.Position
    return position.X == position.X
        and position.Y == position.Y
        and position.Z == position.Z
        and math.abs(position.X) < 1000000
        and math.abs(position.Y) < 1000000
        and math.abs(position.Z) < 1000000
end

local function captureRespawnPosition(character, allowAirborne)
    if not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildWhichIsA("Humanoid")
    if not root or not isValidRespawnCFrame(root.CFrame) then
        return RespawnRuntime.LastSafeCFrame
    end

    local aboveVoid = root.Position.Y > workspace.FallenPartsDestroyHeight + 12
    local grounded = humanoid and humanoid.FloorMaterial ~= Enum.Material.Air
    if aboveVoid and (allowAirborne or grounded) then
        RespawnRuntime.LastSafeCFrame = root.CFrame
        return root.CFrame
    end
    return RespawnRuntime.LastSafeCFrame
end

local function requestCharacterRespawn(character)
    if character ~= LocalPlayer.Character then return end

    local replicated = false
    if typeof(replicatesignal) == "function" then
        local success, killSignal = pcall(function()
            return LocalPlayer.Kill
        end)
        if success and typeof(killSignal) == "RBXScriptSignal" then
            replicated = pcall(replicatesignal, killSignal)
        end
    end

    if not replicated then
        local humanoid = character:FindFirstChildWhichIsA("Humanoid")
        if humanoid then
            pcall(humanoid.ChangeState, humanoid, Enum.HumanoidStateType.Dead)
        else
            pcall(character.BreakJoints, character)
        end
    end
end

local function handleCharacterDeath(character)
    if RespawnRuntime.DeathHandled or character ~= LocalPlayer.Character then return end
    RespawnRuntime.DeathHandled = true

    if RespawnRuntime.ReturnToDeathPosition then
        RespawnRuntime.SavedCFrame = captureRespawnPosition(character, true)
    end
    if RespawnRuntime.FastRespawn then
        task.defer(requestCharacterRespawn, character)
    end
end

local function restoreDeathPosition(character)
    local savedCFrame = RespawnRuntime.SavedCFrame
    if not RespawnRuntime.ReturnToDeathPosition or not isValidRespawnCFrame(savedCFrame) then
        return
    end

    RespawnRuntime.RestoreGeneration = RespawnRuntime.RestoreGeneration + 1
    local generation = RespawnRuntime.RestoreGeneration
    task.spawn(function()
        local root = character:WaitForChild("HumanoidRootPart", 5)
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not root or not humanoid then return end

        for _, delayTime in ipairs({ 0, 0.08, 0.18 }) do
            if delayTime > 0 then task.wait(delayTime) end
            if generation ~= RespawnRuntime.RestoreGeneration
                or not RespawnRuntime.ReturnToDeathPosition
                or character ~= LocalPlayer.Character
                or humanoid.Health <= 0 then
                return
            end

            character:PivotTo(savedCFrame + Vector3.new(0, 2, 0))
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end

local function connectRespawnCharacter(character)
    disconnectRespawnCharacter()
    RespawnRuntime.DeathHandled = false
    RespawnRuntime.LastSafeCFrame = nil

    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return end

    local function checkDeath()
        local attributeHealth = humanoid:GetAttribute("Health")
        if humanoid.Health <= 0
            or (typeof(attributeHealth) == "number" and attributeHealth <= 0) then
            handleCharacterDeath(character)
        end
    end

    RespawnRuntime.CharacterConnections[#RespawnRuntime.CharacterConnections + 1] = humanoid.Died:Connect(function()
        handleCharacterDeath(character)
    end)
    RespawnRuntime.CharacterConnections[#RespawnRuntime.CharacterConnections + 1] = humanoid.HealthChanged:Connect(checkDeath)
    RespawnRuntime.CharacterConnections[#RespawnRuntime.CharacterConnections + 1] = humanoid:GetAttributeChangedSignal("Health"):Connect(checkDeath)

    local sampleAccumulator = 0
    RespawnRuntime.CharacterConnections[#RespawnRuntime.CharacterConnections + 1] = RunService.Heartbeat:Connect(function(deltaTime)
        if RespawnRuntime.FastRespawn then
            checkDeath()
        end
        if not RespawnRuntime.ReturnToDeathPosition then return end
        sampleAccumulator = sampleAccumulator + deltaTime
        if sampleAccumulator >= 0.1 then
            sampleAccumulator = 0
            captureRespawnPosition(character, false)
        end
    end)

    restoreDeathPosition(character)
end

local function resetCharacterForced()
    local character = LocalPlayer.Character
    if not character then return end
    if RespawnRuntime.ReturnToDeathPosition then
        RespawnRuntime.SavedCFrame = captureRespawnPosition(character, true)
    end
    requestCharacterRespawn(character)
end

if LocalPlayer.Character then
    task.spawn(connectRespawnCharacter, LocalPlayer.Character)
end
RespawnRuntime.CharacterAddedConnection = LocalPlayer.CharacterAdded:Connect(connectRespawnCharacter)

Groups.Movement:AddButton("Reset Character", function()
        resetCharacterForced()
    end)

Groups.Movement:AddSlider("Dashcooldown", {
    Text = "Dash cooldown",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Cooldowns:WaitForChild("Dash").Value = Value
    end,
})

Groups.Movement:AddSlider("DashSpeed", {
    Text = "Dash Speed",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Multipliers:WaitForChild("DashSpeed").Value = Value
    end,
})

Groups.Movement:AddSlider("JumpHeight", {
    Text = "Jump Height",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Multipliers:WaitForChild("JumpHeight").Value = Value
    end,
})

Groups.Movement:AddSlider("RunSpeed", {
    Text = "Run Speed",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Multipliers:WaitForChild("RunSpeed").Value = Value
    end,
})

Groups.Movement:AddSlider("WalkSpeed", {
    Text = "Walk Speed",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Multipliers:WaitForChild("WalkSpeed").Value = Value
    end,
})

Groups.Movement:AddSlider("RagdollPower", {
    Text = "Ragdoll Power",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Multipliers:WaitForChild("RagdollPower").Value = Value
    end,
})

Groups.Movement:AddSlider("MeleeSpeed", {
    Text = "Melee Speed",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Multipliers:WaitForChild("MeleeSpeed").Value = Value
    end,
})

Groups.Movement:AddSlider("Melee cooldown", {
    Text = "Melee cooldown",
    Default = 100,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        Folders.Cooldowns:WaitForChild("Melee").Value = Value
    end,
})

do

local tpwalkActive = false
local tpwalkSpeed = 0

local chr
local hum
local rootPart
local tpwalkConnection

local function onCharacter(character)
    chr = character
    hum = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
end

if LocalPlayer.Character then
    onCharacter(LocalPlayer.Character)
end

Library:GiveSignal(LocalPlayer.CharacterAdded:Connect(onCharacter))

local function setTPWalkEnabled(enabled)
    tpwalkActive = enabled
    if tpwalkConnection then
        tpwalkConnection:Disconnect()
        tpwalkConnection = nil
    end
    if enabled then
        tpwalkConnection = RunService.Heartbeat:Connect(function(delta)
            if tpwalkSpeed > 0 and chr and hum and hum.Parent then
            if hum.MoveDirection.Magnitude > 0 then
                chr:TranslateBy(hum.MoveDirection * tpwalkSpeed * delta)
            end
        end
        end)
    end
end

Groups.Movement:AddSlider("TPWalkSpeed", {
    Text = "TP Walk Speed",
    Default = 0,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        tpwalkSpeed = Value
    end,
})

local tpwalkToggle = Groups.Movement:AddToggle("TPWalkToggle", {
    Text = "TP Walk",
    Default = false,
    Callback = function(Value)
        setTPWalkEnabled(Value)
    end
})

tpwalkToggle:AddKeyPicker("TPWalkBind", {
    Text = "TP Walk Keybind",
    NoUI = true,
    Mode = "Toggle",
    Default = "None",
    SyncToggleState = true,
})

Groups.Movement:AddButton("Reset TP Walk Keybind", function()
    Options.TPWalkBind:SetValue({ "None", "Toggle", {} })
end)
end

-- ========== VISUAL TAB ==========
do
    local VisualState = {
        AmbientColor = Color3.fromRGB(132, 123, 32),
        OutdoorAmbientColor = Color3.fromRGB(80, 80, 80),
        AmbientEnabled = false,
        OutdoorAmbientEnabled = false,
        DefaultAmbient = Lighting.Ambient,
        DefaultOutdoorAmbient = Lighting.OutdoorAmbient,
        CharacterColor = Color3.fromRGB(255, 0, 0),
        MaterialColor = Color3.fromRGB(0, 125, 255),
        CharacterMaterial = "None",
        AuraType = "None",
        AuraColor = Color3.fromRGB(0, 125, 255),
        RainbowAura = false,
        TrailsEnabled = false,
        TrailColor = Color3.fromRGB(255, 50, 50),
        RainbowTrail = false,
        Connections = {},
        OriginalCharacterColors = {},
        ActiveAuras = {},
        OriginalAuraColors = {},
        TrailSegments = setmetatable({}, { __mode = "k" }),
        LastTrailPosition = nil,
    }

    local function trackVisualConnection(connection)
        VisualState.Connections[#VisualState.Connections + 1] = connection
        return connection
    end

    local function applyAmbient()
        Lighting.Ambient = VisualState.AmbientEnabled
            and VisualState.AmbientColor
            or VisualState.DefaultAmbient
        Lighting.OutdoorAmbient = VisualState.OutdoorAmbientEnabled
            and VisualState.OutdoorAmbientColor
            or VisualState.DefaultOutdoorAmbient
    end

    Groups.VisualEnvironment:AddLabel("Ambient Color"):AddColorPicker("VisualAmbientColor", {
        Default = VisualState.AmbientColor,
        Title = "Ambient Color",
        Callback = function(Value)
            VisualState.AmbientColor = Value
            applyAmbient()
        end,
    })

    Groups.VisualEnvironment:AddToggle("VisualAmbientToggle", {
        Text = "Ambient",
        Default = false,
        Callback = function(Value)
            VisualState.AmbientEnabled = Value
            applyAmbient()
        end,
    })

    Groups.VisualEnvironment:AddLabel("Outdoor Ambient Color"):AddColorPicker("VisualOutdoorAmbientColor", {
        Default = VisualState.OutdoorAmbientColor,
        Title = "Outdoor Ambient Color",
        Callback = function(Value)
            VisualState.OutdoorAmbientColor = Value
            applyAmbient()
        end,
    })

    Groups.VisualEnvironment:AddToggle("VisualOutdoorAmbientToggle", {
        Text = "Outdoor Ambient",
        Default = false,
        Callback = function(Value)
            VisualState.OutdoorAmbientEnabled = Value
            applyAmbient()
        end,
    })

    local colorPaths = {
        LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Combat"):WaitForChild("Transform"),
        LocalPlayer.PlayerScripts.Combat:WaitForChild("Dash"),
        ReplicatedStorage:WaitForChild("Characters"),
    }

    local function storeOriginalCharacterColors(container)
        if VisualState.OriginalCharacterColors[container] then return end
        local saved = {}
        VisualState.OriginalCharacterColors[container] = saved
        for _, object in ipairs(container:GetDescendants()) do
            if object:IsA("BasePart") or object:IsA("PointLight") then
                saved[object] = { Type = "Color", Color = object.Color }
            elseif object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam") then
                saved[object] = { Type = "Sequence", Color = object.Color }
            elseif object:IsA("Highlight") then
                saved[object] = {
                    Type = "Highlight",
                    FillColor = object.FillColor,
                    OutlineColor = object.OutlineColor,
                }
            end
        end
    end

    local function recolorCharacterContainer(container, color)
        for _, object in ipairs(container:GetDescendants()) do
            if object:IsA("BasePart") or object:IsA("PointLight") then
                object.Color = color
            elseif object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam") then
                object.Color = ColorSequence.new(color)
            elseif object:IsA("Highlight") then
                object.FillColor = color
                object.OutlineColor = color
            end
        end
    end

    local function restoreCharacterColors()
        for _, saved in pairs(VisualState.OriginalCharacterColors) do
            for object, colorData in pairs(saved) do
                if object.Parent then
                    if colorData.Type == "Highlight" then
                        object.FillColor = colorData.FillColor
                        object.OutlineColor = colorData.OutlineColor
                    else
                        object.Color = colorData.Color
                    end
                end
            end
        end
        table.clear(VisualState.OriginalCharacterColors)
    end

    local function applyCharacterColors()
        local data = LocalPlayer:FindFirstChild("Data")
        local characterValue = data and data:FindFirstChild("Character")
        local characterName = characterValue and characterValue.Value
        if not characterName then return end

        for _, path in ipairs(colorPaths) do
            local container = path:FindFirstChild(characterName)
            if container then
                storeOriginalCharacterColors(container)
                recolorCharacterContainer(container, VisualState.CharacterColor)
            end
        end
    end

    Groups.VisualCharacter:AddLabel("Character Color"):AddColorPicker("VisualCharacterColor", {
        Default = VisualState.CharacterColor,
        Title = "Character Color",
        Callback = function(Value)
            VisualState.CharacterColor = Value
        end,
    })
    Groups.VisualCharacter:AddButton("Apply Character Colors", applyCharacterColors)
    Groups.VisualCharacter:AddButton("Reset Character Colors", restoreCharacterColors)

    local MaterialData = {
        Clothing = {},
        AccessoryTextures = {},
        MeshTextures = {},
        HeadAccessories = {},
        BodyParts = {},
        Face = nil,
    }

    local function clearMaterialData()
        MaterialData.Clothing = {}
        MaterialData.AccessoryTextures = {}
        MaterialData.MeshTextures = {}
        MaterialData.HeadAccessories = {}
        MaterialData.BodyParts = {}
        MaterialData.Face = nil
    end

    local function isHeadAccessory(accessory)
        if not accessory:IsA("Accessory") then return false end
        local handle = accessory:FindFirstChild("Handle")
        local attachment = handle and handle:FindFirstChildWhichIsA("Attachment")
        if not attachment then return false end
        local name = attachment.Name:lower()
        return name:find("hair", 1, true) ~= nil or name:find("head", 1, true) ~= nil
    end

    local function applyMaterialEffect(character)
        if not character or VisualState.CharacterMaterial == "None" then return end
        local material = Enum.Material[VisualState.CharacterMaterial]
        if not material then return end

        for _, object in ipairs(character:GetChildren()) do
            if object:IsA("Shirt") or object:IsA("Pants") or object:IsA("ShirtGraphic") then
                if not MaterialData.Clothing[object] then
                    MaterialData.Clothing[object] = object:Clone()
                end
                object:Destroy()
            end
        end

        local head = character:FindFirstChild("Head")
        local face = head and head:FindFirstChild("face")
        if face and not MaterialData.Face then
            MaterialData.Face = face:Clone()
            face:Destroy()
        end

        for _, accessory in ipairs(character:GetChildren()) do
            if isHeadAccessory(accessory) then
                if not MaterialData.HeadAccessories[accessory] then
                    MaterialData.HeadAccessories[accessory] = accessory:Clone()
                end
                accessory:Destroy()
            end
        end

        for _, object in ipairs(character:GetDescendants()) do
            if object:IsA("BasePart") then
                if not MaterialData.BodyParts[object] then
                    MaterialData.BodyParts[object] = {
                        Material = object.Material,
                        Color = object.Color,
                    }
                end
                object.Material = material
                object.Color = VisualState.MaterialColor
            elseif object:IsA("Decal") or object:IsA("Texture") then
                if not MaterialData.AccessoryTextures[object] then
                    MaterialData.AccessoryTextures[object] = object.Texture
                end
                object.Texture = ""
            elseif object:IsA("SpecialMesh") then
                if not MaterialData.MeshTextures[object] then
                    MaterialData.MeshTextures[object] = object.TextureId
                end
                object.TextureId = ""
            end
        end
    end

    local function revertMaterialEffect(character)
        if not character then return end
        for _, clone in pairs(MaterialData.Clothing) do
            if clone and not character:FindFirstChild(clone.Name) then
                clone:Clone().Parent = character
            end
        end
        local head = character:FindFirstChild("Head")
        if MaterialData.Face and head and not head:FindFirstChild("face") then
            MaterialData.Face:Clone().Parent = head
        end
        for _, clone in pairs(MaterialData.HeadAccessories) do
            if clone and not character:FindFirstChild(clone.Name) then
                clone:Clone().Parent = character
            end
        end
        for object, texture in pairs(MaterialData.AccessoryTextures) do
            if object.Parent then object.Texture = texture end
        end
        for mesh, textureId in pairs(MaterialData.MeshTextures) do
            if mesh.Parent then mesh.TextureId = textureId end
        end
        for part, original in pairs(MaterialData.BodyParts) do
            if part.Parent then
                part.Material = original.Material
                part.Color = original.Color
            end
        end
        clearMaterialData()
    end

    local function reapplyMaterialEffect(character)
        if VisualState.CharacterMaterial == "None" then
            revertMaterialEffect(character)
        else
            applyMaterialEffect(character)
        end
    end

    Groups.VisualCharacter:AddLabel("Material Color"):AddColorPicker("VisualMaterialColor", {
        Default = VisualState.MaterialColor,
        Title = "Material Color",
        Callback = function(Value)
            VisualState.MaterialColor = Value
            if VisualState.CharacterMaterial ~= "None" then
                reapplyMaterialEffect(LocalPlayer.Character)
            end
        end,
    })
    Groups.VisualCharacter:AddDropdown("VisualCharacterMaterial", {
        Text = "Character Material",
        Values = { "None", "Neon", "ForceField", "Glass", "Metal", "Wood", "Concrete", "Marble" },
        Multi = false,
        Default = 1,
        Callback = function(Value)
            if VisualState.CharacterMaterial ~= "None" then
                revertMaterialEffect(LocalPlayer.Character)
            end
            VisualState.CharacterMaterial = Value
            reapplyMaterialEffect(LocalPlayer.Character)
        end,
    })

    local function processAuraObject(object, mode, color)
        local isSequence = object:IsA("ParticleEmitter") or object:IsA("Beam") or object:IsA("Trail")
        local isColor = object:IsA("PointLight") or object:IsA("SpotLight")
            or object:IsA("SurfaceLight") or object:IsA("BasePart")
        if mode == "save" then
            if isSequence or isColor then
                VisualState.OriginalAuraColors[object] = object.Color
            elseif object:IsA("Highlight") then
                VisualState.OriginalAuraColors[object] = {
                    FillColor = object.FillColor,
                    OutlineColor = object.OutlineColor,
                }
            end
        elseif mode == "apply" and color then
            if isSequence then
                object.Color = ColorSequence.new(color)
            elseif isColor then
                object.Color = color
            elseif object:IsA("Highlight") then
                object.FillColor = color
                object.OutlineColor = color
            end
        elseif mode == "reset" then
            local saved = VisualState.OriginalAuraColors[object]
            if saved then
                if object:IsA("Highlight") then
                    object.FillColor = saved.FillColor
                    object.OutlineColor = saved.OutlineColor
                else
                    object.Color = saved
                end
            end
        end

        for _, child in ipairs(object:GetChildren()) do
            processAuraObject(child, mode, color)
        end
    end

    local function clearAuras()
        for _, aura in ipairs(VisualState.ActiveAuras) do
            if aura.Parent then aura:Destroy() end
        end
        table.clear(VisualState.ActiveAuras)
        table.clear(VisualState.OriginalAuraColors)
    end

    local function recolorAuras(color)
        for _, aura in ipairs(VisualState.ActiveAuras) do
            if aura.Parent then processAuraObject(aura, "apply", color) end
        end
    end

    local function resetAuraColors()
        for _, aura in ipairs(VisualState.ActiveAuras) do
            if aura.Parent then processAuraObject(aura, "reset") end
        end
    end

    local function getAuraFolder(auraName)
        local combat = LocalPlayer.PlayerScripts:FindFirstChild("Combat")
        local transform = combat and combat:FindFirstChild("Transform")
        local characterFolder = transform and transform:FindFirstChild(auraName)
        return characterFolder and characterFolder:FindFirstChild("Insert")
    end

    local function applyAura(auraName)
        VisualState.AuraType = auraName
        clearAuras()
        if auraName == "None" then return end

        local folder = getAuraFolder(auraName)
        local character = LocalPlayer.Character
        if not folder or not character then return end
        for _, effectPart in ipairs(folder:GetChildren()) do
            local bodyPart = character:FindFirstChild(effectPart.Name)
            if bodyPart then
                for _, effect in ipairs(effectPart:GetChildren()) do
                    local success, clone = pcall(effect.Clone, effect)
                    if success and clone then
                        clone.Parent = bodyPart
                        VisualState.ActiveAuras[#VisualState.ActiveAuras + 1] = clone
                        processAuraObject(clone, "save")
                        if not VisualState.RainbowAura then
                            processAuraObject(clone, "apply", VisualState.AuraColor)
                        end
                    end
                end
            end
        end
    end

    local function stopRainbowAura()
        SharedRuntime:RemoveJob("VisualRainbowAura", "Render")
    end

    local function setRainbowAura(enabled)
        VisualState.RainbowAura = enabled
        stopRainbowAura()
        if enabled then
            SharedRuntime:AddJob("VisualRainbowAura", "Render", 1 / 30, function()
                local hue = (os.clock() * 0.2) % 1
                recolorAuras(Color3.fromHSV(hue, 1, 1))
            end)
        else
            recolorAuras(VisualState.AuraColor)
        end
    end

    Groups.VisualAura:AddDropdown("VisualAuraType", {
        Text = "Aura Type",
        Values = { "None", "Gon", "Mob", "Nanami", "Sukuna" },
        Multi = false,
        Default = 1,
        Callback = applyAura,
    })
    Groups.VisualAura:AddLabel("Aura Color"):AddColorPicker("VisualAuraColor", {
        Default = VisualState.AuraColor,
        Title = "Aura Color",
        Callback = function(Value)
            VisualState.AuraColor = Value
            if not VisualState.RainbowAura then recolorAuras(Value) end
        end,
    })
    Groups.VisualAura:AddToggle("VisualRainbowAura", {
        Text = "Rainbow Aura",
        Default = false,
        Callback = setRainbowAura,
    })
    Groups.VisualAura:AddButton("Reset Aura Colors", resetAuraColors)

    local function stopTrails()
        SharedRuntime:RemoveJob("VisualTrails", "Heartbeat")
        for segment in pairs(VisualState.TrailSegments) do
            if segment.Parent then segment:Destroy() end
        end
        VisualState.TrailSegments = setmetatable({}, { __mode = "k" })
        VisualState.LastTrailPosition = nil
    end

    local function createTrailSegment(startPosition, endPosition)
        local distance = (endPosition - startPosition).Magnitude
        if distance < 0.1 then return end

        local color = VisualState.RainbowTrail
            and Color3.fromHSV((os.clock() * 0.1) % 1, 1, 1)
            or VisualState.TrailColor
        local segment = Instance.new("Part")
        segment.Name = "MovementTrailSegment"
        segment.Size = Vector3.new(0.2, 0.2, distance)
        segment.CFrame = CFrame.lookAt(startPosition, endPosition) * CFrame.new(0, 0, -distance / 2)
        segment.Anchored = true
        segment.CanCollide = false
        segment.CanTouch = false
        segment.CanQuery = false
        segment.CastShadow = false
        segment.Color = color
        segment.Material = Enum.Material.Neon
        segment.Parent = workspace
        VisualState.TrailSegments[segment] = true
        Debris:AddItem(segment, 1.1)
        TweenService:Create(segment, TweenInfo.new(1), { Transparency = 1 }):Play()
    end

    local function startTrails()
        stopTrails()
        local data = SharedRuntime:GetCharacterData(LocalPlayer)
        local root = data and data.Root
        if not root then return end
        VisualState.LastTrailPosition = root.Position
        SharedRuntime:AddJob("VisualTrails", "Heartbeat", 1 / 30, function()
            if not VisualState.TrailsEnabled then
                stopTrails()
                return
            end
            local currentData = SharedRuntime:GetCharacterData(LocalPlayer)
            local currentRoot = currentData and currentData.Root
            if not currentRoot then return end
            local currentPosition = currentRoot.Position
            local lastPosition = VisualState.LastTrailPosition
            if lastPosition and (currentPosition - lastPosition).Magnitude > 0.1 then
                createTrailSegment(lastPosition, currentPosition)
                VisualState.LastTrailPosition = currentPosition
            end
        end)
    end

    Groups.VisualTrails:AddToggle("VisualTrailsToggle", {
        Text = "Enable Trails",
        Default = false,
        Callback = function(Value)
            VisualState.TrailsEnabled = Value
            if Value then startTrails() else stopTrails() end
        end,
    })
    Groups.VisualTrails:AddLabel("Trail Color"):AddColorPicker("VisualTrailColor", {
        Default = VisualState.TrailColor,
        Title = "Trail Color",
        Callback = function(Value)
            VisualState.TrailColor = Value
        end,
    })
    Groups.VisualTrails:AddToggle("VisualRainbowTrail", {
        Text = "Rainbow Trail",
        Default = false,
        Callback = function(Value)
            VisualState.RainbowTrail = Value
        end,
    })

    trackVisualConnection(LocalPlayer.CharacterAdded:Connect(function(character)
        clearMaterialData()
        clearAuras()
        task.wait(1)
        if VisualState.CharacterMaterial ~= "None" then
            applyMaterialEffect(character)
        end
        if VisualState.AuraType ~= "None" then
            applyAura(VisualState.AuraType)
        end
        if VisualState.TrailsEnabled then
            startTrails()
        end
    end))

    state.visualCleanup = function()
        VisualState.AmbientEnabled = false
        VisualState.OutdoorAmbientEnabled = false
        applyAmbient()
        restoreCharacterColors()
        revertMaterialEffect(LocalPlayer.Character)
        stopRainbowAura()
        clearAuras()
        VisualState.TrailsEnabled = false
        stopTrails()
        for _, connection in ipairs(VisualState.Connections) do
            pcall(connection.Disconnect, connection)
        end
        table.clear(VisualState.Connections)
    end
end

-- ========== FARM TAB ==========
do
    local selectedFarmPlayer = nil
    local farmLoopEnabled = false
    local autoFarmEnabled = false
    local autoFarmThread = nil
    local autoFarmTarget = nil
    local autoFarmOwnsKillAura = false
    local autoFarmReturnCFrame = nil
    local autoFarmSession = 0
    local autoFarmTargetIndex = 0
    local autoFarmPreviousAuraInterval = nil
    local autoFarmStabilizer = nil
    local autoFarmStabilizerAttachment = nil

    local function getPlayerList()
        local list = {}
        SharedRuntime:ForEachPlayer(function(player)
            list[#list + 1] = player.Name
        end, false)
        if #list == 0 then
            table.insert(list, "No players")
        end
        return list
    end

    local function setCameraToPlayer(player)
        local data = SharedRuntime:GetCharacterData(player)
        local humanoid = data and data.Humanoid
        if humanoid then
            workspace.CurrentCamera.CameraSubject = humanoid
        end
    end

    local function resetCamera()
        local data = SharedRuntime:GetCharacterData(LocalPlayer)
        local humanoid = data and data.Humanoid
        if humanoid then
            workspace.CurrentCamera.CameraSubject = humanoid
        end
    end

    local function teleportExact(player)
        local targetData = SharedRuntime:GetCharacterData(player)
        local localData = SharedRuntime:GetCharacterData(LocalPlayer)
        local targetHRP = targetData and targetData.Root
        local myHRP = localData and localData.Root
        if not targetHRP or not myHRP then return end

        myHRP.CFrame = targetHRP.CFrame
        myHRP.AssemblyLinearVelocity = Vector3.zero
        myHRP.AssemblyAngularVelocity = Vector3.zero
    end

    local function teleportBelow(player)
        local targetData = SharedRuntime:GetCharacterData(player)
        local localData = SharedRuntime:GetCharacterData(LocalPlayer)
        local targetHRP = targetData and targetData.Root
        local myHRP = localData and localData.Root
        if not targetHRP or not myHRP then return end

        myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, -10, 0)
        myHRP.AssemblyLinearVelocity = Vector3.zero
        myHRP.AssemblyAngularVelocity = Vector3.zero
    end

    local function getPlayerByName(name)
        return SharedRuntime:GetPlayerByName(name)
    end

    local function isPlayerAlive(player)
        local data = SharedRuntime:GetCharacterData(player)
        local hum = data and data.Humanoid
        if not hum then return false end
        local health = hum:GetAttribute("Health") or hum.Health
        return health > 0
    end

    local function isValidFarmTarget(player)
        if player == LocalPlayer or not isPlayerAlive(player) then return false end

        local localData = SharedRuntime:GetCharacterData(LocalPlayer)
        local targetData = SharedRuntime:GetCharacterData(player)
        local character = localData and localData.Character
        local targetCharacter = targetData and targetData.Character
        if not character or not targetCharacter or not targetData.Root then
            return false
        end

        local targetCutscene = targetCharacter:GetAttribute("Cutscene")
        local sameCutscene = targetCutscene == nil
            or targetCutscene == character:GetAttribute("Cutscene")
        local grabbedBy = targetCharacter:GetAttribute("Grabbed")
        local victimOf = targetCharacter:GetAttribute("Victim")

        if targetCharacter:GetAttribute("Ignore")
            or targetCharacter:GetAttribute("Invincible")
            or targetCharacter:GetAttribute("Grabbing")
            or not sameCutscene
            or (grabbedBy and grabbedBy ~= character.Name)
            or (victimOf and victimOf ~= character.Name) then
            return false
        end

        return not KillAuraConfig.IgnoreFriends or not isCachedFriend(player)
    end

    local function getNextFarmTarget()
        local playerList = SharedRuntime.PlayerOrder
        local playerCount = #playerList
        if playerCount == 0 then
            autoFarmTargetIndex = 0
            return nil
        end

        for offset = 1, playerCount do
            local index = ((autoFarmTargetIndex + offset - 1) % playerCount) + 1
            local player = playerList[index]
            if isValidFarmTarget(player) then
                autoFarmTargetIndex = index
                return player
            end
        end

        autoFarmTargetIndex = 0
        return nil
    end

    local function enableAutoFarmKillAura()
        if KillAuraConfig.KillAuraEnabled then return end
        autoFarmOwnsKillAura = true
        KillAuraToggle:SetValue(true)
    end

    local function disableAutoFarmKillAura()
        if autoFarmOwnsKillAura and KillAuraConfig.KillAuraEnabled then
            KillAuraToggle:SetValue(false)
        end
        autoFarmOwnsKillAura = false
    end

    local function removeAutoFarmStabilizer()
        if autoFarmStabilizer then
            autoFarmStabilizer:Destroy()
            autoFarmStabilizer = nil
        end
        if autoFarmStabilizerAttachment then
            autoFarmStabilizerAttachment:Destroy()
            autoFarmStabilizerAttachment = nil
        end
    end

    local function updateAutoFarmStabilizer()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root then
            removeAutoFarmStabilizer()
            return
        end

        if not autoFarmStabilizer or autoFarmStabilizer.Parent ~= root then
            removeAutoFarmStabilizer()

            local attachment = Instance.new("Attachment")
            attachment.Name = "FarmAnchorAttachment"
            attachment.Parent = root

            local stabilizer = Instance.new("VectorForce")
            stabilizer.Name = "FarmPositionStabilizer"
            stabilizer.Attachment0 = attachment
            stabilizer.RelativeTo = Enum.ActuatorRelativeTo.World
            stabilizer.ApplyAtCenterOfMass = true
            stabilizer.Parent = root

            autoFarmStabilizerAttachment = attachment
            autoFarmStabilizer = stabilizer
        end

        autoFarmStabilizer.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
    end

    local function saveAutoFarmPosition()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        autoFarmReturnCFrame = root and root.CFrame or nil
    end

    local function restoreAutoFarmPosition(returnCFrame, session)
        if not returnCFrame then return end

        task.spawn(function()
            for _ = 1, 40 do
                if autoFarmEnabled or autoFarmSession ~= session then return end

                local character = LocalPlayer.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if root and humanoid and humanoid.Health > 0 then
                    root.CFrame = returnCFrame
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    return
                end

                task.wait(0.05)
            end
        end)
    end


    local PlayerDropdown = Groups.FarmPlayerTeleport:AddDropdown("FarmPlayerDropdown", {
        Text = "Select Player",
        Values = getPlayerList(),
        Multi = false,
        Default = 1,
    })

    PlayerDropdown:OnChanged(function(Value)
        selectedFarmPlayer = getPlayerByName(Value)
    end)

    local initialList = getPlayerList()
    if initialList[1] ~= "No players" then
        selectedFarmPlayer = getPlayerByName(initialList[1])
    end

    Groups.FarmPlayerTeleport:AddButton("Refresh List", function()
            local newList = getPlayerList()
            PlayerDropdown:SetValues(newList)
            if selectedFarmPlayer and selectedFarmPlayer.Parent then
                PlayerDropdown:SetValue(selectedFarmPlayer.Name)
            else
                selectedFarmPlayer = getPlayerByName(newList[1])
            end
        end)

    Groups.FarmPlayerTeleport:AddButton("Teleport to Selected Player", function()
            if selectedFarmPlayer then
                teleportExact(selectedFarmPlayer)
            end
        end)

    local FarmLoopToggle = Groups.FarmPlayerTeleport:AddToggle("FarmLoopToggle", {
        Text = "Loop Teleport",
        Default = false,
        Callback = function(Value)
            farmLoopEnabled = Value
            if Value then
                SharedRuntime:AddJob("FarmLoopTeleport", "Heartbeat", 1 / 30, function()
                    if not farmLoopEnabled then return end
                    if selectedFarmPlayer and selectedFarmPlayer.Parent then
                        teleportExact(selectedFarmPlayer)
                    end
                end)
            else
                SharedRuntime:RemoveJob("FarmLoopTeleport", "Heartbeat")
            end
        end
    })


local AutoFarmToggle = Groups.FarmAutoFarm:AddToggle("AutoFarmToggle", {
    Text = "Auto Farm",
    Default = false,
    Callback = function(Value)
        autoFarmEnabled = Value
        if Value then
            if autoFarmThread then return end
            autoFarmSession = autoFarmSession + 1
            autoFarmTargetIndex = 0
            saveAutoFarmPosition()
            resetCamera()
            autoFarmPreviousAuraInterval = KillAuraConfig.KillAuraInterval
            KillAuraConfig.KillAuraInterval = 0.05
            enableAutoFarmKillAura()
            updateAutoFarmStabilizer()
            autoFarmThread = task.spawn(function()
                while autoFarmEnabled do
                    updateAutoFarmStabilizer()
                    if not KillAuraConfig.KillAuraEnabled then
                        enableAutoFarmKillAura()
                    end

                    autoFarmTarget = getNextFarmTarget()
                    if autoFarmTarget then
                        setCameraToPlayer(autoFarmTarget)
                        teleportBelow(autoFarmTarget)
                    end

                    task.wait(autoFarmTarget and 0.05 or 0.25)
                end
                autoFarmThread = nil
            end)
        else
            if autoFarmThread then
                task.cancel(autoFarmThread)
                autoFarmThread = nil
            end
            autoFarmTarget = nil
            autoFarmTargetIndex = 0
            removeAutoFarmStabilizer()
            resetCamera()
            disableAutoFarmKillAura()
            if autoFarmPreviousAuraInterval then
                KillAuraConfig.KillAuraInterval = autoFarmPreviousAuraInterval
                autoFarmPreviousAuraInterval = nil
            end
            autoFarmSession = autoFarmSession + 1
            local returnCFrame = autoFarmReturnCFrame
            autoFarmReturnCFrame = nil
            restoreAutoFarmPosition(returnCFrame, autoFarmSession)
        end
    end
})



local ServerHopConfig = {
    serverHopEnabled = false,
    serverHopDelay = 30,
    serverHopThread = nil

}

ServerHopConfig.historyPath = "CodeVedoxHUB/server_hop_history.json"
ServerHopConfig.visited = {}
pcall(function()
    if isfile(ServerHopConfig.historyPath) then
        local saved = game:GetService("HttpService"):JSONDecode(readfile(ServerHopConfig.historyPath))
        if type(saved) == "table" then ServerHopConfig.visited = saved end
    end
end)

ServerHopConfig.remember = function(code)
    local now = os.time()
    for key, timestamp in pairs(ServerHopConfig.visited) do
        if type(timestamp) ~= "number" or now - timestamp > 7200 then
            ServerHopConfig.visited[key] = nil
        end
    end
    ServerHopConfig.visited[code] = now
    pcall(function()
        if not isfolder("CodeVedoxHUB") then makefolder("CodeVedoxHUB") end
        writefile(ServerHopConfig.historyPath, game:GetService("HttpService"):JSONEncode(ServerHopConfig.visited))
    end)
end

ServerHopConfig.hop = function()
    if ServerHopConfig.busy then return end
    ServerHopConfig.busy = true
    local ok, err = pcall(function()
        local fetch = filtergc("function", { Name = "getServers", Constants = { "GetServers" } }, true)
        if type(fetch) ~= "function" then error("Native server browser is unavailable") end
        local context
        for _, value in pairs(debug.getupvalues(fetch)) do
            if type(value) == "table" and type(value.Library) == "function" then context = value; break end
        end
        if not context then error("Native server browser context is unavailable") end
        local remote = context.Library("Remote")
        fetch()
        task.wait(2)
        if not ServerHopConfig.serverHopEnabled then return end
        local gui = LocalPlayer.PlayerGui:FindFirstChild("Servers")
        local scale = gui and gui.Base.Servers.Clip.Scale.Bounds.Servers.Scroll.Scale
        if not scale then error("Native server list is unavailable") end
        local candidates, seen = {}, {}
        for _, row in ipairs(scale:GetChildren()) do
            if row.Name == "ServerTemplate" then
                local info = row:FindFirstChild("Info")
                local list = info and info:FindFirstChild("List")
                local codeLabel = list and list:FindFirstChild("3Label")
                local countLabel = list and list:FindFirstChild("1Label")
                local location = info and info:FindFirstChild("Location")
                local here = location and location:FindFirstChild("__Here")
                local code = codeLabel and codeLabel.Text
                local count, capacity
                if countLabel then count, capacity = countLabel.Text:match("^(%d+)/(%d+)$") end
                count, capacity = tonumber(count), tonumber(capacity)
                if code and code:match("^[A-Z][A-Z]%d%d%d%d$") then
                    if here and here.Visible then
                        ServerHopConfig.remember(code)
                    elseif not seen[code] and count and capacity and count >= 3 and count < capacity then
                        seen[code] = true
                        local visited = ServerHopConfig.visited[code]
                        if type(visited) ~= "number" or os.time() - visited > 7200 then
                            candidates[#candidates + 1] = { Code = code, Players = count }
                        end
                    end
                end
            end
        end
        table.sort(candidates, function(a, b) return a.Players > b.Players end)
        if #candidates == 0 then
            Library:Notify("No unvisited servers with 3+ players available. Retrying later.", 4)
            return
        end
        local target = candidates[math.random(1, math.min(5, #candidates))]
        ServerHopConfig.remember(target.Code)
        Library:Notify("Joining " .. target.Code .. " (" .. target.Players .. " players)", 3)
        remote.Send("JoinServer", target.Code)
    end)
    ServerHopConfig.busy = false
    if not ok then warn("[Server Hop] " .. tostring(err)) end
end

local ServerHopInput
local LockHop = false

ServerHopInput = Groups.FarmServerHop:AddInput("ServerHopDelay", {
    Text = "Server Hop Delay (seconds)",
    Default = "30",
    Numeric = true,
    Finished = false,
    Callback = function(Value)
        ServerHopConfig.serverHopDelay = tonumber(Value) or 30
    end
})

ServerHopInput:OnChanged(function()
    if LockHop then return end
    local v = tonumber(ServerHopInput.Value)
    if not v then return end
    if v < 1 then
        LockHop = true
        ServerHopInput:SetValue("1")
        ServerHopConfig.serverHopDelay = 1
        LockHop = false
    else
        ServerHopConfig.serverHopDelay = v
    end
end)

local ServerHopToggle = Groups.FarmServerHop:AddToggle("ServerHopToggle", {
    Text = "Server Hop",
    Tooltip = "Automatically hops to a new server every X seconds",
    Default = false,
    Callback = function(Value)
        ServerHopConfig.serverHopEnabled = Value
        if Value then
            ServerHopConfig.serverHopThread = task.spawn(function()
                while ServerHopConfig.serverHopEnabled do
                    task.wait(ServerHopConfig.serverHopDelay)
                    if not ServerHopConfig.serverHopEnabled then break end

                    ServerHopConfig.hop()
                end
            end)
        else
            if ServerHopConfig.serverHopThread then
                task.cancel(ServerHopConfig.serverHopThread)
                ServerHopConfig.serverHopThread = nil
            end
            ServerHopConfig.busy = false
        end
    end
})

    Players.PlayerAdded:Connect(function(player)
        task.wait(1)
        PlayerDropdown:SetValues(getPlayerList())
    end)

    Players.PlayerRemoving:Connect(function(player)
        if selectedFarmPlayer == player then
            selectedFarmPlayer = nil
        end
        PlayerDropdown:SetValues(getPlayerList())
    end)
end
 -- ========== COSMETICS TAB ==========
local COSMETICS = {
    Accessories = {"None", "Chunin Exam Vest", "Halo", "Frozen Gloves", "Devil's Eye", "Devil's Tail", "Devil's Wings", "Flower Wings", "Frozen Crown", "Frozen Tail", "Frozen Wings", "Garland Scarf", "Hades Helmet", "Holiday Scarf", "Krampus Hat", "Red Kagune", "Rudolph Antlers", "Snowflake Wings", "Sorting Hat", "VIP Crown"},
    
    Auras = {"None", "Butterflies", "Northern Lights", "Ki", "Blue Lightning", "Green Lightning", "Purple Lightning", "Yellow Lightning"},
    
    Capes = {"None", "Ice Lord", "Viking", "Christmas Lights", "Dracula", "Krampus", "Krampus Supreme", "Santa", "VIP", "Webbed"}
}

local SelectedAccessory = "None"
local SelectedAura = "None"
local SelectedCape = "None"

local function ApplyCosmetic(cosmeticType)
    local valueName = cosmeticType .. "Equipped"
    local selectedItem = nil
    
    if cosmeticType == "Accessories" then
        selectedItem = SelectedAccessory
    elseif cosmeticType == "Auras" then
        selectedItem = SelectedAura
    elseif cosmeticType == "Capes" then
        selectedItem = SelectedCape
    end
    
    if selectedItem == "None" then
        selectedItem = nil
    end
    
    local dataToSave = selectedItem and {selectedItem} or {}
    local jsonString = HttpService:JSONEncode(dataToSave)
    
    local dataFolder = LocalPlayer:WaitForChild("Data")
    local valueObject = dataFolder:FindFirstChild(valueName)
    
    if not valueObject then
        valueObject = Instance.new("StringValue")
        valueObject.Name = valueName
        valueObject.Parent = dataFolder
    end
    
    valueObject.Value = jsonString
    
end

local AccessoryDropdown = Groups.CosmeticsItems:AddDropdown("AccessoryDropdown", {
    Text = "Accessories",
    Values = COSMETICS.Accessories,
    Multi = false,
    Default = 1,
})

AccessoryDropdown:OnChanged(function(Value)
    SelectedAccessory = Value
end)

Groups.CosmeticsItems:AddButton("Apply Accessory", function()
        ApplyCosmetic("Accessories")
    end)

local AuraDropdown = Groups.CosmeticsItems:AddDropdown("AuraDropdown", {
    Text = "Auras",
    Values = COSMETICS.Auras,
    Multi = false,
    Default = 1,
})

AuraDropdown:OnChanged(function(Value)
    SelectedAura = Value
end)

Groups.CosmeticsItems:AddButton("Apply Aura", function()
        ApplyCosmetic("Auras")
    end)

local CapeDropdown = Groups.CosmeticsItems:AddDropdown("CapeDropdown", {
    Text = "Capes",
    Values = COSMETICS.Capes,
    Multi = false,
    Default = 1,
})

CapeDropdown:OnChanged(function(Value)
    SelectedCape = Value
end)

Groups.CosmeticsItems:AddButton("Apply Cape", function()
        ApplyCosmetic("Capes")
    end)
-- ========== MISC TAB ==========
local PotatoMode = {
    Enabled = false,
    Generation = 0,
    WorkspaceConnection = nil,
    LightingConnection = nil,
    Saved = setmetatable({}, { __mode = "k" }),
    TrackedEffects = setmetatable({}, { __mode = "k" }),
    QualityLevel = nil,
}

local function potatoSet(instance, property, value)
    local saved = PotatoMode.Saved[instance]
    if not saved then
        saved = {}
        PotatoMode.Saved[instance] = saved
    end
    if saved[property] == nil then
        local success, original = pcall(function() return instance[property] end)
        if not success then return end
        saved[property] = original
    end
    pcall(function() instance[property] = value end)
end

local function applyPotatoInstance(instance)
    if not PotatoMode.Enabled or not instance then return end

    if instance:IsA("ParticleEmitter") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Enabled", false)
        potatoSet(instance, "Rate", 0)
        potatoSet(instance, "Lifetime", NumberRange.new(0))
    elseif instance:IsA("Trail") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Enabled", false)
        potatoSet(instance, "Lifetime", 0)
    elseif instance:IsA("Beam") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Enabled", false)
        potatoSet(instance, "Segments", 1)
    elseif instance:IsA("Smoke")
        or instance:IsA("Fire")
        or instance:IsA("Sparkles") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Enabled", false)
    elseif instance:IsA("PointLight")
        or instance:IsA("SpotLight")
        or instance:IsA("SurfaceLight") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Enabled", false)
        potatoSet(instance, "Shadows", false)
    elseif instance:IsA("Sound") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Volume", 0)
        potatoSet(instance, "Playing", false)
    elseif instance:IsA("Explosion") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Visible", false)
        potatoSet(instance, "BlastPressure", 0)
        potatoSet(instance, "BlastRadius", 0)
    elseif instance:IsA("Highlight") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Enabled", false)
    elseif instance:IsA("PostEffect") then
        PotatoMode.TrackedEffects[instance] = true
        potatoSet(instance, "Enabled", false)
    elseif instance:IsA("Atmosphere") then
        potatoSet(instance, "Density", 0)
        potatoSet(instance, "Haze", 0)
        potatoSet(instance, "Glare", 0)
    elseif instance:IsA("Clouds") then
        potatoSet(instance, "Density", 0)
        potatoSet(instance, "Cover", 0)
    elseif instance:IsA("Decal") or instance:IsA("Texture") then
        potatoSet(instance, "Transparency", 1)
    elseif instance:IsA("SurfaceAppearance") then
        potatoSet(instance, "ColorMap", "")
        potatoSet(instance, "MetalnessMap", "")
        potatoSet(instance, "NormalMap", "")
        potatoSet(instance, "RoughnessMap", "")
    elseif instance:IsA("SpecialMesh") then
        potatoSet(instance, "TextureId", "")
    elseif instance:IsA("BasePart") then
        potatoSet(instance, "CastShadow", false)
        potatoSet(instance, "Material", Enum.Material.SmoothPlastic)
        potatoSet(instance, "Reflectance", 0)
        if instance:IsA("MeshPart") then
            potatoSet(instance, "RenderFidelity", Enum.RenderFidelity.Performance)
            potatoSet(instance, "TextureID", "")
        end
    end
end

local function restorePotatoMode()
    PotatoMode.Generation += 1
    if PotatoMode.WorkspaceConnection then
        PotatoMode.WorkspaceConnection:Disconnect()
        PotatoMode.WorkspaceConnection = nil
    end
    if PotatoMode.LightingConnection then
        PotatoMode.LightingConnection:Disconnect()
        PotatoMode.LightingConnection = nil
    end

    for instance, properties in pairs(PotatoMode.Saved) do
        if instance and instance.Parent then
            for property, original in pairs(properties) do
                pcall(function() instance[property] = original end)
            end
        end
    end
    PotatoMode.Saved = setmetatable({}, { __mode = "k" })
    PotatoMode.TrackedEffects = setmetatable({}, { __mode = "k" })

    if PotatoMode.QualityLevel ~= nil then
        pcall(function() settings().Rendering.QualityLevel = PotatoMode.QualityLevel end)
        PotatoMode.QualityLevel = nil
    end
end

local function setPotatoMode(enabled)
    if PotatoMode.Enabled == enabled then return end
    PotatoMode.Enabled = enabled
    PotatoMode.Generation += 1
    local generation = PotatoMode.Generation

    if not enabled then
        restorePotatoMode()
        return
    end

    pcall(function()
        PotatoMode.QualityLevel = settings().Rendering.QualityLevel
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
    potatoSet(Lighting, "GlobalShadows", false)
    potatoSet(Lighting, "EnvironmentDiffuseScale", 0)
    potatoSet(Lighting, "EnvironmentSpecularScale", 0)
    potatoSet(Lighting, "FogEnd", 1000000)
    potatoSet(Lighting, "ShadowSoftness", 0)

    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        potatoSet(terrain, "Decoration", false)
        potatoSet(terrain, "WaterWaveSize", 0)
        potatoSet(terrain, "WaterWaveSpeed", 0)
        potatoSet(terrain, "WaterReflectance", 0)
        potatoSet(terrain, "WaterTransparency", 1)
    end

    PotatoMode.WorkspaceConnection = workspace.DescendantAdded:Connect(applyPotatoInstance)
    PotatoMode.LightingConnection = Lighting.DescendantAdded:Connect(applyPotatoInstance)

    task.spawn(function()
        local descendants = workspace:GetDescendants()
        for index, instance in ipairs(descendants) do
            if not PotatoMode.Enabled or PotatoMode.Generation ~= generation then return end
            applyPotatoInstance(instance)
            if index % 150 == 0 then task.wait() end
        end
        for _, instance in ipairs(Lighting:GetDescendants()) do
            if not PotatoMode.Enabled or PotatoMode.Generation ~= generation then return end
            applyPotatoInstance(instance)
        end

        while PotatoMode.Enabled and PotatoMode.Generation == generation do
            for instance in pairs(PotatoMode.TrackedEffects) do
                if instance.Parent then
                    applyPotatoInstance(instance)
                else
                    PotatoMode.TrackedEffects[instance] = nil
                end
            end
            task.wait(1)
        end
    end)
end

local InfiniteYieldPotatoApplied = false
local InfiniteYieldPotatoConnection = nil

local function applyInfiniteYieldPotatoMode()
    if InfiniteYieldPotatoApplied then return end
    InfiniteYieldPotatoApplied = true

    local terrain = workspace:FindFirstChildWhichIsA("Terrain")
    if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.WaterTransparency = 1
    end

    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.FogStart = 9e9
    settings().Rendering.QualityLevel = 1

    task.spawn(function()
        for index, instance in pairs(game:GetDescendants()) do
            if instance:IsA("BasePart") then
                instance.CastShadow = false
                instance.Material = Enum.Material.Plastic
                instance.Reflectance = 0
                instance.BackSurface = Enum.SurfaceType.SmoothNoOutlines
                instance.BottomSurface = Enum.SurfaceType.SmoothNoOutlines
                instance.FrontSurface = Enum.SurfaceType.SmoothNoOutlines
                instance.LeftSurface = Enum.SurfaceType.SmoothNoOutlines
                instance.RightSurface = Enum.SurfaceType.SmoothNoOutlines
                instance.TopSurface = Enum.SurfaceType.SmoothNoOutlines
            elseif instance:IsA("Decal") then
                instance.Transparency = 1
                instance.Texture = ""
            elseif instance:IsA("ParticleEmitter") then
                instance.Lifetime = NumberRange.new(0)
            elseif instance:IsA("Trail") then
                instance.Lifetime = 0
            end

            if index % 150 == 0 then
                task.wait()
            end
        end

        for _, instance in pairs(Lighting:GetDescendants()) do
            if instance:IsA("PostEffect") then
                instance.Enabled = false
            end
        end
    end)

    InfiniteYieldPotatoConnection = workspace.DescendantAdded:Connect(function(child)
        task.spawn(function()
            RunService.Heartbeat:Wait()
            if not child.Parent then return end

            if child:IsA("ForceField")
                or child:IsA("Sparkles")
                or child:IsA("Smoke")
                or child:IsA("Fire")
                or child:IsA("Beam") then
                child:Destroy()
            elseif child:IsA("BasePart") then
                child.CastShadow = false
            end
        end)
    end)
end

Groups.MiscGeneral:AddButton("Potato Mode", applyInfiniteYieldPotatoMode)

local RespawnAtDeathToggle = Groups.MiscGeneral:AddToggle("RespawnAtDeathToggle", {
    Text = "Respawn at Death Position",
    Default = false,
    Callback = function(Value)
        RespawnRuntime.ReturnToDeathPosition = Value
        if Value then
            captureRespawnPosition(LocalPlayer.Character, false)
        else
            RespawnRuntime.SavedCFrame = nil
            RespawnRuntime.RestoreGeneration = RespawnRuntime.RestoreGeneration + 1
        end
    end
})

local AutoResetToggle = Groups.MiscGeneral:AddToggle("AutoResetToggle", {
    Text = "Fast Respawn",
    Default = false,
    Callback = function(Value)
        RespawnRuntime.FastRespawn = Value
        if Value then
            local character = LocalPlayer.Character
            local humanoid = character
                and character:FindFirstChildWhichIsA("Humanoid")
            local attributeHealth = humanoid and humanoid:GetAttribute("Health")
            if character and humanoid
                and (humanoid.Health <= 0
                    or (typeof(attributeHealth) == "number"
                        and attributeHealth <= 0)) then
                RespawnRuntime.DeathHandled = false
                task.defer(handleCharacterDeath, character)
            end
        end
    end
})

local InvisibilityToggle
InvisibilityToggle = Groups.MiscGeneral:AddToggle("InvisibilityToggle", {
    Text = "invisiblle",
    Default = false,
    Callback = function(value)
        if not FakeLagController.SetInvisibleEnabled(value) and value then
            task.defer(function()
                if InvisibilityToggle and InvisibilityToggle.Value == true then
                    InvisibilityToggle:SetValue(false)
                end
            end)
        end
    end,
})

do
    local reloadCharacterBusy = false
    local reloadToggleIds = {
        "FakeLagToggle",
        "ServerPositionGhostToggle",
        "InvisibilityToggle",
        "AutoBoneDashToggle",
        "AutoLoopDashToggle",
    }

    local function waitForCharacterValue(characterValue, expectedValue, timeout)
        local deadline = os.clock() + timeout
        repeat
            if characterValue.Value == expectedValue then
                return true
            end
            task.wait()
        until os.clock() >= deadline
        return characterValue.Value == expectedValue
    end

    local function restoreReloadToggles(savedStates)
        task.defer(function()
            task.wait(0.5)
            for toggleId, wasEnabled in pairs(savedStates) do
                if wasEnabled then
                    local toggle = Library.Toggles and Library.Toggles[toggleId]
                    if toggle and toggle.Value ~= true then
                        pcall(toggle.SetValue, toggle, true)
                    end
                end
            end
        end)
    end

    Groups.MiscGeneral:AddButton("Reload Character", function()
        if reloadCharacterBusy then
            Library:Notify("Character reload is already running.", 3)
            return
        end
        reloadCharacterBusy = true

        task.spawn(function()
            local savedStates = {}
            local originalCharacter
            local changeCharacterRemote
            local characterValueObject
            for _, toggleId in ipairs(reloadToggleIds) do
                local toggle = Library.Toggles and Library.Toggles[toggleId]
                local enabled = toggle and toggle.Value == true or false
                savedStates[toggleId] = enabled
                if enabled then
                    pcall(toggle.SetValue, toggle, false)
                end
            end

            local success, reason = pcall(function()
                local remotes = ReplicatedStorage:WaitForChild("Remotes", 8)
                local characterRemotes = remotes and remotes:WaitForChild("Character", 8)
                local changeCharacter = characterRemotes
                    and characterRemotes:WaitForChild("ChangeCharacter", 8)
                local data = LocalPlayer:WaitForChild("Data", 8)
                local characterValue = data and data:WaitForChild("Character", 8)
                if not changeCharacter or not characterValue then
                    error("required character objects are unavailable")
                end

                changeCharacterRemote = changeCharacter
                characterValueObject = characterValue
                originalCharacter = characterValue.Value
                local characters = ReplicatedStorage:FindFirstChild("Characters")
                local temporaryCharacter = originalCharacter == "Gon" and "Mob" or "Gon"
                if not characters or not characters:FindFirstChild(temporaryCharacter) then
                    temporaryCharacter = originalCharacter == "Mob" and "Gon" or "Mob"
                end
                if not characters or not characters:FindFirstChild(temporaryCharacter) then
                    error("temporary character is unavailable")
                end

                changeCharacter:FireServer(temporaryCharacter)
                if not waitForCharacterValue(characterValue, temporaryCharacter, 8) then
                    error("temporary character change timed out")
                end

                task.wait(0.5)
                changeCharacter:FireServer(originalCharacter)
                if not waitForCharacterValue(characterValue, originalCharacter, 8) then
                    error("original character restore timed out")
                end

                local character = LocalPlayer.Character
                if character then
                    character:WaitForChild("Humanoid", 8)
                    character:WaitForChild("HumanoidRootPart", 8)
                end
            end)

            if not success and changeCharacterRemote and characterValueObject
                and originalCharacter
                and characterValueObject.Value ~= originalCharacter then
                pcall(changeCharacterRemote.FireServer, changeCharacterRemote, originalCharacter)
                waitForCharacterValue(characterValueObject, originalCharacter, 5)
            end

            restoreReloadToggles(savedStates)
            reloadCharacterBusy = false
            if success then
                Library:Notify("Character reloaded successfully.", 3)
            else
                Library:Notify("Character reload failed: " .. tostring(reason), 5)
            end
        end)
    end)
end


do
    local runtime = {
        RagdollEnabled = false,
        EvasiveEnabled = false,
        RagdollModule = nil,
        Players = {},
        PlayerAddedConnection = nil,
        PlayerRemovingConnection = nil,
        Running = false,
        DashConnection = nil,
        LastDashConnectAttempt = 0,
        LastRagdollLoadAttempt = 0,
        RenderAccumulator = 0,
        RenderInterval = 1 / 20,
        EvasiveBaseCooldown = 25,
        RagdollOffset = Vector3.new(0, 3.5, 0),
        EvasiveOffset = Vector3.new(0, 5.25, 0),
    }

    local function disconnect(connection)
        if connection and connection.Connected then
            connection:Disconnect()
        end
    end

    local function removeDrawing(drawing)
        if drawing then
            drawing.Visible = false
            pcall(drawing.Remove, drawing)
        end
    end

    local function createText(size)
        local text = Drawing.new("Text")
        text.Center = true
        text.Size = size
        text.Font = 3
        text.Outline = true
        text.OutlineColor = Color3.new(0, 0, 0)
        text.Visible = false
        return text
    end

    local function getRagdollColor(progress)
        progress = math.clamp(progress, 0, 1)
        if progress > 0.5 then
            return Color3.fromRGB(255, 200, 0):Lerp(
                Color3.fromRGB(0, 255, 100),
                (progress - 0.5) * 2
            )
        end
        return Color3.fromRGB(255, 50, 50):Lerp(
            Color3.fromRGB(255, 200, 0),
            progress * 2
        )
    end

    function runtime:GetEvasiveDuration()
        local setting = Folders.Cooldowns:FindFirstChild("Evasive")
        local percentage = setting and tonumber(setting.Value) or 100
        return self.EvasiveBaseCooldown * math.max(percentage, 0) / 100
    end

    function runtime:LoadRagdollModule()
        if self.RagdollModule then
            return true
        end

        local now = os.clock()
        if now - self.LastRagdollLoadAttempt < 1 then
            return false
        end
        self.LastRagdollLoadAttempt = now

        local core = RemoteCache.Core
        if core and type(core.Get) == "function" then
            local success, module = pcall(core.Get, "Combat", "Ragdoll")
            if success and type(module) == "table"
                and type(module.StartClocks) == "table"
                and type(module.EndClocks) == "table" then
                self.RagdollModule = module
                return true
            end
        end

        local combat = LocalPlayer:FindFirstChild("PlayerScripts")
        combat = combat and combat:FindFirstChild("Combat")
        local moduleScript = combat and combat:FindFirstChild("Ragdoll")
        if not moduleScript then
            return false
        end

        local success, module = RunWithIdentity(5, require, moduleScript)
        if success and type(module) == "table"
            and type(module.StartClocks) == "table"
            and type(module.EndClocks) == "table" then
            self.RagdollModule = module
            return true
        end
        return false
    end

    function runtime:StartEvasiveCooldown(player)
        local data = self.Players[player]
        if not data then
            return
        end

        local now = os.clock()
        if now - data.LastEvasiveAt < 0.75 then
            return
        end

        data.LastEvasiveAt = now
        data.EvasiveEndsAt = now + self:GetEvasiveDuration()
    end

    function runtime:DisconnectCharacter(data)
        disconnect(data.RagdollConnection)
        disconnect(data.DashConnection)
        data.RagdollConnection = nil
        data.DashConnection = nil
        data.Character = nil
        data.WasRagdolled = false
        data.WasDashing = false
        data.RagdollGraceUntil = 0
    end

    function runtime:BindCharacter(player, character)
        local data = self.Players[player]
        if not data then
            return
        end

        self:DisconnectCharacter(data)
        data.Character = character
        if not self.EvasiveEnabled then
            return
        end

        data.WasRagdolled = character:GetAttribute("Ragdoll") ~= nil
        data.WasDashing = character:GetAttribute("Dash") ~= nil

        data.RagdollConnection = character:GetAttributeChangedSignal("Ragdoll"):Connect(function()
            local current = character:GetAttribute("Ragdoll") ~= nil
            if data.WasRagdolled and not current then
                data.RagdollGraceUntil = os.clock() + 0.4
            end
            data.WasRagdolled = current
        end)

        data.DashConnection = character:GetAttributeChangedSignal("Dash"):Connect(function()
            local current = character:GetAttribute("Dash") ~= nil
            if current and not data.WasDashing
                and (data.WasRagdolled or os.clock() <= data.RagdollGraceUntil) then
                self:StartEvasiveCooldown(player)
            end
            data.WasDashing = current
        end)
    end

    function runtime:EnsureCharacterMonitor(player, data)
        if not data.CharacterAddedConnection then
            data.CharacterAddedConnection = player.CharacterAdded:Connect(function(character)
                self:BindCharacter(player, character)
            end)
        end
        local character = player.Character
        if character and character ~= data.Character then
            self:BindCharacter(player, character)
        elseif not character and data.Character then
            self:DisconnectCharacter(data)
        end
    end

    function runtime:AddPlayer(player)
        if self.Players[player] or (player == LocalPlayer and not self.EvasiveEnabled) then
            return
        end

        local data = {
            Character = nil,
            CharacterAddedConnection = nil,
            RagdollConnection = nil,
            DashConnection = nil,
            RagdollText = nil,
            EvasiveText = nil,
            EvasiveEndsAt = 0,
            LastEvasiveAt = -math.huge,
            RagdollGraceUntil = 0,
            WasRagdolled = false,
            WasDashing = false,
        }
        self.Players[player] = data

        if self.RagdollEnabled and player ~= LocalPlayer then
            data.RagdollText = createText(15)
        end
        if self.EvasiveEnabled then
            data.EvasiveText = createText(15)
            self:EnsureCharacterMonitor(player, data)
        end
    end

    function runtime:RemovePlayer(player)
        local data = self.Players[player]
        if not data then
            return
        end

        self:DisconnectCharacter(data)
        disconnect(data.CharacterAddedConnection)
        removeDrawing(data.RagdollText)
        removeDrawing(data.EvasiveText)
        self.Players[player] = nil
    end

    function runtime:ConnectDashSignal()
        if self.DashConnection then
            return
        end

        local now = os.clock()
        if now - self.LastDashConnectAttempt < 1 then
            return
        end
        self.LastDashConnectAttempt = now

        local remoteLibrary = RemoteCache.RemoteLibrary
        if not remoteLibrary then
            local core = RemoteCache.Core
            if core then
                local success, result = pcall(core.Library, "Remote")
                if success and type(result) == "table" then
                    remoteLibrary = result
                    RemoteCache.RemoteLibrary = result
                end
            end
        end
        if not remoteLibrary or type(remoteLibrary.Get) ~= "function" then
            return
        end

        local success, signal = pcall(remoteLibrary.Get, "Dash")
        if not success or not signal then
            return
        end

        local connected, connection = pcall(function()
            return signal:Connect(function(character, _direction, _offset, isRagdollCancel)
                if not self.EvasiveEnabled or isRagdollCancel ~= true then
                    return
                end
                local player = typeof(character) == "Instance"
                    and Players:GetPlayerFromCharacter(character)
                if player then
                    self:StartEvasiveCooldown(player)
                end
            end)
        end)
        if connected then
            self.DashConnection = connection
        end
    end

    function runtime:UpdateRagdoll(data, character, root, camera, now)
        local text = data.RagdollText
        local module = self.RagdollModule
        if not text or not module then
            return
        end

        local startTime = module.StartClocks[character]
        local endTime = module.EndClocks[character]
        if type(startTime) ~= "number" or type(endTime) ~= "number" or endTime <= now then
            text.Visible = false
            return
        end

        local screenPosition, onScreen = camera:WorldToViewportPoint(root.Position + self.RagdollOffset)
        if not onScreen or screenPosition.Z <= 0 then
            text.Visible = false
            return
        end

        local remaining = endTime - now
        local duration = math.max(endTime - startTime, 0.001)
        text.Text = string.format("Ragdoll: %.1fs", remaining)
        text.Color = getRagdollColor(remaining / duration)
        text.Position = Vector2.new(screenPosition.X, screenPosition.Y)
        text.Visible = true
    end

    function runtime:UpdateEvasive(player, data, root, camera, now)
        local text = data.EvasiveText
        if not text then
            return
        end

        local remaining = math.max(data.EvasiveEndsAt - now, 0)
        if player == LocalPlayer then
            if remaining > 0 then
                text.Text = string.format("Evasive: %.1fs", remaining)
                text.Color = Color3.fromRGB(255, 100, 255)
            else
                text.Text = "Evasive: READY"
                text.Color = Color3.fromRGB(100, 200, 255)
            end
            text.Position = Vector2.new(camera.ViewportSize.X * 0.5, 70)
            text.Visible = true
            return
        end

        local screenPosition, onScreen = camera:WorldToViewportPoint(root.Position + self.EvasiveOffset)
        if not onScreen or screenPosition.Z <= 0 then
            text.Visible = false
            return
        end

        if remaining > 0 then
            text.Text = string.format("Evasive: %.1fs", remaining)
            text.Color = Color3.fromRGB(255, 100, 255)
        else
            text.Text = "Evasive: READY"
            text.Color = Color3.fromRGB(100, 200, 255)
        end
        text.Position = Vector2.new(screenPosition.X, screenPosition.Y)
        text.Visible = true
    end

    function runtime:Update(deltaTime)
        self.RenderAccumulator = self.RenderAccumulator + deltaTime
        if self.RenderAccumulator < self.RenderInterval then
            return
        end
        self.RenderAccumulator = 0

        if self.RagdollEnabled and not self.RagdollModule then
            self:LoadRagdollModule()
        end
        if self.EvasiveEnabled and not self.DashConnection then
            self:ConnectDashSignal()
        end

        local camera = workspace.CurrentCamera
        if not camera then
            return
        end

        local now = os.clock()
        for player, data in pairs(self.Players) do
            local characterData = SharedRuntime:GetCharacterData(player)
            local character = characterData and characterData.Character
            local root = characterData and characterData.Root
            if root then
                if self.RagdollEnabled then
                    self:UpdateRagdoll(data, character, root, camera, now)
                end
                if self.EvasiveEnabled then
                    self:UpdateEvasive(player, data, root, camera, now)
                end
            else
                if data.RagdollText then
                    data.RagdollText.Visible = false
                end
                if data.EvasiveText then
                    data.EvasiveText.Visible = false
                end
            end
        end
    end

    function runtime:Start()
        if self.Running then return end
        self.Running = true

        for _, player in ipairs(Players:GetPlayers()) do
            self:AddPlayer(player)
        end
        self.PlayerAddedConnection = Players.PlayerAdded:Connect(function(player)
            self:AddPlayer(player)
        end)
        self.PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
            self:RemovePlayer(player)
        end)
        SharedRuntime:AddJob("CombatStatusESP", "Render", self.RenderInterval, function(deltaTime)
            self:Update(deltaTime)
        end)
    end

    function runtime:Stop()
        disconnect(self.PlayerAddedConnection)
        disconnect(self.PlayerRemovingConnection)
        SharedRuntime:RemoveJob("CombatStatusESP", "Render")
        disconnect(self.DashConnection)
        self.PlayerAddedConnection = nil
        self.PlayerRemovingConnection = nil
        self.Running = false
        self.DashConnection = nil
        self.LastDashConnectAttempt = 0
        self.RenderAccumulator = 0

        local playersToRemove = {}
        for player in pairs(self.Players) do
            playersToRemove[#playersToRemove + 1] = player
        end
        for _, player in ipairs(playersToRemove) do
            self:RemovePlayer(player)
        end
    end

    function runtime:SetRagdollEnabled(enabled)
        self.RagdollEnabled = enabled
        if enabled then
            self:LoadRagdollModule()
            self:Start()
            for player, data in pairs(self.Players) do
                if player ~= LocalPlayer and not data.RagdollText then
                    data.RagdollText = createText(15)
                end
            end
        else
            for _, data in pairs(self.Players) do
                removeDrawing(data.RagdollText)
                data.RagdollText = nil
            end
            if not self.EvasiveEnabled then
                self:Stop()
            end
        end
    end

    function runtime:SetEvasiveEnabled(enabled)
        self.EvasiveEnabled = enabled
        if enabled then
            self:Start()
            self:AddPlayer(LocalPlayer)
            self:ConnectDashSignal()
            for player, data in pairs(self.Players) do
                if not data.EvasiveText then
                    data.EvasiveText = createText(15)
                end
                self:EnsureCharacterMonitor(player, data)
            end
        else
            disconnect(self.DashConnection)
            self.DashConnection = nil
            for _, data in pairs(self.Players) do
                self:DisconnectCharacter(data)
                disconnect(data.CharacterAddedConnection)
                data.CharacterAddedConnection = nil
                data.EvasiveEndsAt = 0
                removeDrawing(data.EvasiveText)
                data.EvasiveText = nil
            end
            if self.RagdollEnabled then
                self:RemovePlayer(LocalPlayer)
            end
            if not self.RagdollEnabled then
                self:Stop()
            end
        end
    end

    Groups.MiscESP:AddToggle("RagdollESPToggle", {
        Text = "Ragdoll Timer ESP",
        Default = false,
        Callback = function(value)
            runtime:SetRagdollEnabled(value)
        end,
    })

    Groups.MiscESP:AddToggle("EvasiveESPToggle", {
        Text = "Evasive Cooldown ESP",
        Default = false,
        Callback = function(value)
            runtime:SetEvasiveEnabled(value)
        end,
    })

    Library:OnUnload(function()
        runtime.RagdollEnabled = false
        runtime.EvasiveEnabled = false
        runtime:Stop()
    end)
end

local QueueRegistered = false
local AutoLoadFolder = "CodeVedoxHUB/Saves/Ultimate Battlegrounds1"
local AutoLoadStatePath = AutoLoadFolder .. "/auto_load_script.txt"

local function readAutoLoadState()
    local success, enabled = pcall(function()
        return isfile(AutoLoadStatePath)
            and string.lower((readfile(AutoLoadStatePath):match("^%s*(.-)%s*$") or "")) == "true"
    end)
    return success and enabled == true
end

local function saveAutoLoadState(enabled)
    pcall(function()
        if not isfolder("CodeVedoxHUB") then makefolder("CodeVedoxHUB") end
        if not isfolder("CodeVedoxHUB/Saves") then makefolder("CodeVedoxHUB/Saves") end
        if not isfolder(AutoLoadFolder) then makefolder(AutoLoadFolder) end
        writefile(AutoLoadStatePath, enabled and "true" or "false")
    end)
end

local function registerAutoLoadQueue()
    if QueueRegistered or type(queue_on_teleport) ~= "function" then return end
    queue_on_teleport([[
        local path = "CodeVedoxHUB/Saves/Ultimate Battlegrounds1/auto_load_script.txt"
        local enabled = false
        pcall(function()
            enabled = isfile(path)
                and string.lower((readfile(path):match("^%s*(.-)%s*$") or "")) == "true"
        end)
        if enabled then
            loadstring(game:HttpGet("https://raw.githubusercontent.com/vedantanthwal2-bot/CodeVedoxHUB/refs/heads/main/Ubg.lua"))()
        end
    ]])
    QueueRegistered = true
end

local AutoLoadEnabled = readAutoLoadState()

Groups.FarmAutoFarm:AddToggle("AutoLoadScript", {
    Text = "Auto Load Script",
    Default = AutoLoadEnabled,
    Callback = function(enabled)
        AutoLoadEnabled = enabled
        saveAutoLoadState(enabled)
        if enabled then registerAutoLoadQueue() end
    end
})

if AutoLoadEnabled then registerAutoLoadQueue() end


local MenuGroup = TabPages.Settings:AddGroupbox({
    Side = "Right",
    Name = "Menu",
    PopOut = false,
})
MenuGroup:AddToggle("KeybindMenuOpen", {
    Text = "Open Keybind Menu",
    Default = Library.KeybindFrame.Visible,
    Callback = function(value)
        Library.KeybindFrame.Visible = value
    end,
})
MenuGroup:AddToggle("ShowCustomCursor", {
    Text = "Custom Cursor",
    Default = Library.ShowCustomCursor,
    Callback = function(value)
        Library.ShowCustomCursor = value
    end,
})
MenuGroup:AddDropdown("LibraryDPIScale", {
    Text = "UI Scale",
    Values = {
        "20%", "25%", "30%", "35%", "40%", "45%",
        "50%", "55%", "60%", "65%", "70%", "75%",
        "80%", "85%", "90%", "95%", "100%",
    },
    Default = IsMobileDevice and 10 or 17,
    Multi = false,
    Callback = function(value)
        Library:SetDPIScale(tonumber(value:match("%d+")) or 100)
    end,
})
MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
    Default = "LeftAlt",
    NoUI = true,
    Text = "Menu keybind",
})
Library.ToggleKeybind = Options.MenuKeybind

MenuGroup:AddButton("Reset Menu Keybind", function()
    Options.MenuKeybind:SetValue({ "LeftAlt", "Toggle", {} })
end)

MenuGroup:AddButton("Unload", function()
    for _, toggle in pairs(Library.Toggles) do
        if toggle.Value then
            pcall(toggle.SetValue, toggle, false)
        end
    end
    Library:Unload()
end)

Library:OnUnload(function()
    KillAuraConfig.KillAuraEnabled = false
    stopKillAuraAttack()
    stopKillAuraRange()
    stopKillAuraRangeVisual()
    if state.visualCleanup then
        pcall(state.visualCleanup)
    end
    pcall(state.restore)
    RespawnRuntime.RestoreGeneration = RespawnRuntime.RestoreGeneration + 1
    disconnectRespawnCharacter()
    if RespawnRuntime.CharacterAddedConnection and RespawnRuntime.CharacterAddedConnection.Connected then
        RespawnRuntime.CharacterAddedConnection:Disconnect()
    end
    RespawnRuntime.CharacterAddedConnection = nil
    local controlGui = Library.ControlButtonGui
    if controlGui and controlGui.Parent then
        controlGui:Destroy()
    end
    Library.ControlButtonGui = nil
    local environment = getgenv and getgenv() or _G
    if environment._UBG == Library then
        environment._UBG = nil
    end
end)

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind", "AutoLoadScript" })
ThemeManager:SetFolder("CodeVedoxHUB/Ultimate Battlegrounds1")
SaveManager:SetFolder("CodeVedoxHUB/Saves/Ultimate Battlegrounds1")
ThemeManager:SetDefaultTheme("Material")
SaveManager:BuildConfigSection(TabPages.Settings)
ThemeManager:ApplyToTab(TabPages.Settings)
TabPages.Main:Show()
SaveManager:LoadAutoloadConfig()
if Library.Toggles.AutoLoadScript then
    Library.Toggles.AutoLoadScript:SetValue(readAutoLoadState())
end
if IsMobileDevice and Options.LibraryDPIScale then
    Options.LibraryDPIScale:SetValue("65%")
end

TabPages.Credits = Window:AddTab("Credits", "award")

local CreditsGroup = TabPages.Credits:AddGroupbox({
    Side = "Left",
    Name = "Credits & Important Notice",
    PopOut = false
})

CreditsGroup:AddLabel("Made by Vedant Anthwal")
CreditsGroup:AddLabel("YouTube: @CodeVedox_YT")
CreditsGroup:AddLabel("UI Library: Obsidian")

CreditsGroup:AddLabel([[
This script is developed by Vedant Anthwal,
who also has a YouTube channel named
@CodeVedox_YT.

Unauthorized reverse engineering or
reuploading without proper credit is not
permitted. Unauthorized copies may be reported.

© 2026 Vedant Anthwal. All rights reserved.
]])
