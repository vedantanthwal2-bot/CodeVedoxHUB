local ENV = getgenv and getgenv() or _G
local cosmeticResume = rawget(ENV, "_RIVALS_COSMETIC_RESUME")
if type(cosmeticResume) == "table" and type(cosmeticResume.Stop) == "function" then
    pcall(cosmeticResume.Stop, cosmeticResume)
end
local STATE_KEY = "_RIVALS"

local previous = rawget(ENV, STATE_KEY)
local previousCosmetics
if type(previous) == "table" and type(previous.CosmeticUnlock) == "table" then
    local cosmetics = previous.CosmeticUnlock
    previousCosmetics = { Enabled = cosmetics.Installed, Equipped = {}, Emotes = {} }
    for weapon, slots in pairs(cosmetics.Equipped or {}) do
        previousCosmetics.Equipped[weapon] = {}
        for kind, cosmetic in pairs(slots) do
            if type(cosmetic) == "table" then
                previousCosmetics.Equipped[weapon][kind] = { Name = cosmetic.Name, Seed = cosmetic.Seed,
                    Inverted = cosmetic.Inverted, OnlyUseFavorites = cosmetic.OnlyUseFavorites }
            end
        end
    end
    for slot, cosmetic in pairs(cosmetics.EquippedEmotes or {}) do
        previousCosmetics.Emotes[tostring(slot)] = type(cosmetic) == "table" and cosmetic.Name or cosmetic
    end
end
if type(previous) == "table" then
    previous.Unloaded = true
    if type(previous.Unload) == "function" then
        pcall(previous.Unload)
    end
end

local State = {
    Unloaded = false,
    Cleaned = false,
    Connections = {},
    Drawings = {},
    ESP = {},
    Throwables = {},
    Dummies = {},
    SilentAim = {
        TargetPart = nil,
        TargetModel = nil,
        TargetPlayer = nil,
        NextTargetUpdate = 0,
        ActiveItem = nil,
        OriginalTracerRaw = nil,
        InstalledTracer = nil,
        GunModule = nil,
        OriginalStartShooting = nil,
        InstalledStartShooting = nil,
    },
    Ragebot = {
        NextShot = 0, NextReferences = 0, LastError = nil, Shots = 0,
        UseItem = nil, StartAction = nil,
    },
    GunMods = {
        ActiveItem = nil,
        Signature = nil,
        OriginalInfo = nil,
        OriginalRecoilRaw = nil,
        InstalledRecoil = nil,
    },
    MeleeMod = {
        ActiveItem = nil,
        OriginalInfo = nil,
    },
    CameraShake = {
        Captured = false,
        OriginalEnabled = nil,
    },
    CameraFOV = {
        Captured = false,
        Controller = nil,
        OriginalBaseFOV = nil,
    },
    ThirdPerson = {
        Captured = false,
        Controller = nil,
        OriginalOverride = nil,
        OriginalPOVState = nil,
        OriginalSpringTarget = nil,
    },
    Movement = {
        Controller = nil,
        OriginalGetWalkSpeed = nil,
        InstalledGetWalkSpeed = nil,
        OriginalJump = nil,
        InstalledJump = nil,
        OriginalSlide = nil,
        InstalledSlide = nil,
        FlyVelocity = nil,
        FlyGyro = nil,
        FlyCharacter = nil,
        FlyHumanoid = nil,
        FlyOriginalPlatformStand = nil,
        FlyControlModule = nil,
    },
    CosmeticUnlock = {
        Library = nil,
        PlayerDataController = nil,
        Originals = {},
        Installed = false,
        Equipped = {},
        EquippedEmotes = {},
        EquipCosmeticRemote = nil,
        EquipEmoteRemote = nil,
        OriginalGet = nil,
        InstalledGet = nil,
        OriginalGetWeaponData = nil,
        InstalledGetWeaponData = nil,
        OriginalNamecall = nil,
        InstalledNamecall = nil,
        ClientItemModule = nil,
        OriginalCreateViewModel = nil,
        InstalledCreateViewModel = nil,
        ClientViewModelModule = nil,
        OriginalClientViewModelNew = nil,
        InstalledClientViewModelNew = nil,
        BuildingWeapon = nil,
        ViewModelRefreshToken = 0,
        LastViewModelRefreshError = nil,
    },
    FlashObjects = setmetatable({}, { __mode = "k" }),
    SmokeObjects = setmetatable({}, { __mode = "k" }),
    SmokeModels = setmetatable({}, { __mode = "k" }),
    NextEquipmentUpdate = 0,
    NextESPUpdate = 0,
    NextAntiSmokeUpdate = 0,
    NextGunHookCheck = 0,
    NextSilentItemUpdate = 0,
    GameReferencesReady = false,
    ThrowableAssetsReady = false,
    InitialLoadingFinished = false,
    AimWasEnabled = false,
    PlayerESPWasEnabled = false,
    ThrowableESPWasEnabled = false,
    MobileToggleButton = nil,
    MobileToggleGui = nil,
}
ENV[STATE_KEY] = State
ENV.RivalsScriptLoaded = true

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local cloneRef = cloneref or function(value)
    return value
end

local Players = cloneRef(game:GetService("Players"))
local Workspace = cloneRef(game:GetService("Workspace"))
local RunService = cloneRef(game:GetService("RunService"))
local UserInputService = cloneRef(game:GetService("UserInputService"))
local TweenService = cloneRef(game:GetService("TweenService"))
local Lighting = cloneRef(game:GetService("Lighting"))
local ReplicatedStorage = cloneRef(game:GetService("ReplicatedStorage"))
local ReplicatedFirst = cloneRef(game:GetService("ReplicatedFirst"))
local LocalPlayer = Players.LocalPlayer

while not LocalPlayer do
    RunService.Heartbeat:Wait()
    LocalPlayer = Players.LocalPlayer
end

local CosmeticHttp = game:GetService("HttpService")
local CosmeticProfilePath = "Rivals_" .. tostring(LocalPlayer.UserId) .. ".json"
local CosmeticProfile = previousCosmetics or { Enabled = false, Equipped = {}, Emotes = {} }
if not previousCosmetics and type(readfile) == "function" and type(isfile) == "function" then
    local ok, saved = pcall(function()
        return isfile(CosmeticProfilePath) and CosmeticHttp:JSONDecode(readfile(CosmeticProfilePath))
    end)
    if ok and type(saved) == "table" and saved.UserId == LocalPlayer.UserId then CosmeticProfile = saved end
end
State.CosmeticUnlock.ProfileLoaded = false
local function saveCosmeticProfile()
    local cosmetics = State.CosmeticUnlock
    if State.Unloaded then return end
    local saved = { Version = 1, UserId = LocalPlayer.UserId, UniverseId = game.GameId, Enabled = cosmetics.Installed,
        Equipped = {}, Emotes = {} }
    for weapon, slots in pairs(cosmetics.Equipped) do
        saved.Equipped[weapon] = {}
        for kind, cosmetic in pairs(slots) do
            if type(cosmetic) == "table" and type(cosmetic.Name) == "string" then
                saved.Equipped[weapon][kind] = { Name = cosmetic.Name, Seed = cosmetic.Seed,
                    Inverted = cosmetic.Inverted, OnlyUseFavorites = cosmetic.OnlyUseFavorites }
            end
        end
    end
    for slot, cosmetic in pairs(cosmetics.EquippedEmotes) do
        saved.Emotes[tostring(slot)] = type(cosmetic) == "table" and cosmetic.Name or cosmetic
    end
    CosmeticProfile = saved
    if type(writefile) == "function" then
        local ok, err = pcall(function() writefile(CosmeticProfilePath, CosmeticHttp:JSONEncode(saved)) end)
        cosmetics.LastSaveError = not ok and tostring(err) or nil
    end
end

do
    local playerGui = LocalPlayer:WaitForChild("PlayerGui", 30)
    local startedAt = os.clock()
    local timeout = 90

    while not State.Unloaded and os.clock() - startedAt < timeout do
        local root = ReplicatedFirst:FindFirstChild("Root")
        local loadingModule = root and root:FindFirstChild("LoadingScreen")
        local templateScreen = loadingModule and loadingModule:FindFirstChild("LoadingScreen")
        local activeScreen = playerGui and playerGui:FindFirstChild("LoadingScreen")

        if not templateScreen and not activeScreen then
            if root or os.clock() - startedAt >= 2 then
                break
            end
        end

        RunService.Heartbeat:Wait()
    end

    State.InitialLoadingFinished = not State.Unloaded
end

if State.Unloaded then
    if ENV[STATE_KEY] == State then
        ENV[STATE_KEY] = nil
        ENV.RivalsScriptLoaded = false
    end
    return
end

local function track(connection)
    State.Connections[#State.Connections + 1] = connection
    return connection
end

local function draw(kind)
    local object = Drawing.new(kind)
    State.Drawings[object] = true
    return object
end

local function removeDrawing(object)
    State.Drawings[object] = nil
    pcall(function()
        object:Remove()
    end)
end

local function safeRequire(moduleScript)
    if not moduleScript or not moduleScript:IsA("ModuleScript") then
        return nil
    end
    for attempt = 1, 3 do
        local ok, result = pcall(require, moduleScript)
        if ok then
            return result
        end
        if attempt < 3 then
            task.wait(attempt * 0.1)
        end
    end
    return nil
end

local function fetch(url)
    local lastError
    for attempt = 1, 3 do
        local ok, result = pcall(function()
            local source = game:HttpGet(url)
            local chunk, compileError = loadstring(source)
            assert(chunk, compileError)
            return chunk()
        end)
        if ok then
            return result
        end
        lastError = result
        if attempt < 3 then
            task.wait(attempt * 0.5)
        end
    end
    if ENV[STATE_KEY] == State then
        ENV[STATE_KEY] = nil
        ENV.RivalsScriptLoaded = false
    end
    error("Falha ao carregar a interface: " .. tostring(lastError), 0)
end

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = fetch(repo .. "Library.lua")
local ThemeManager = fetch(repo .. "addons/ThemeManager.lua")
local SaveManager = fetch(repo .. "addons/SaveManager.lua")
local Options = Library.Options
local Toggles = Library.Toggles
local IsMobileDevice = Library.IsMobile == true

local Window = Library:CreateWindow({
    Title = "Rivals",
    Footer = "By @CodeVedox_YT | Vedant Anthwal",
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


local StarterGui = game:GetService("StarterGui")

local bindable = Instance.new("BindableFunction")

bindable.OnInvoke = function(button)
    if button == "Copy link" then
        if setclipboard then
            setclipboard("https://discord.gg/y5WPD94ZRB")
        end
    end
end

StarterGui:SetCore("SendNotification", {
    Title = "Join our Discord",
    Text = "Join our Discord for more updates.",
    Duration = 10,

    Button1 = "Copy link",
    Button2 = "Close",

    Callback = bindable
})

local playerGui = cloneRef(LocalPlayer:WaitForChild("PlayerGui"))
local previousControlGui = playerGui:FindFirstChild("ControlButtonGUI")
if previousControlGui then
    previousControlGui:Destroy()
end

local controlGui = Instance.new("ScreenGui")
controlGui.Name = "ControlButtonGUI"
controlGui.ResetOnSpawn = false
controlGui.DisplayOrder = 999999999
controlGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
controlGui.Parent = playerGui

local controlButton = Instance.new("ImageButton")
controlButton.Name = "ControlButton"
controlButton.Size = UDim2.fromOffset(55, 55)
controlButton.Position = UDim2.new(0.10, -70, 0.22, -25)
controlButton.Image = "rbxassetid://127010512322594"
controlButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
controlButton.AutoButtonColor = false
controlButton.Active = true
controlButton.Parent = controlGui

local controlCorner = Instance.new("UICorner")
controlCorner.CornerRadius = UDim.new(1, 0)
controlCorner.Parent = controlButton

local controlStroke = Instance.new("UIStroke")
controlStroke.Thickness = 2
controlStroke.Color = Color3.fromRGB(70, 70, 70)
controlStroke.Parent = controlButton

local dragging = false
local dragged = false
local dragInput
local dragStart
local startPosition

local function tweenControlButton(properties, duration)
    if controlButton.Parent then
        TweenService:Create(
            controlButton,
            TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            properties
        ):Play()
    end
end

track(controlButton.InputBegan:Connect(function(input)
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then
        return
    end

    dragging = true
    dragged = false
    dragInput = input
    dragStart = input.Position
    startPosition = controlButton.Position
    tweenControlButton({ Size = UDim2.fromOffset(48, 48) }, 0.1)
end))

track(UserInputService.InputChanged:Connect(function(input)
    if not dragging then
        return
    end

    local isMouseDrag = dragInput
        and dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouchDrag = dragInput
        and dragInput.UserInputType == Enum.UserInputType.Touch
        and input == dragInput
    if not isMouseDrag and not isTouchDrag then
        return
    end

    local delta = input.Position - dragStart
    dragged = dragged or delta.Magnitude > 8
    controlButton.Position = UDim2.new(
        startPosition.X.Scale,
        startPosition.X.Offset + delta.X,
        startPosition.Y.Scale,
        startPosition.Y.Offset + delta.Y
    )
end))

track(UserInputService.InputEnded:Connect(function(input)
    if not dragging or not dragInput then
        return
    end

    local finishedMouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1
    local finishedTouch = dragInput.UserInputType == Enum.UserInputType.Touch and input == dragInput
    if not finishedMouse and not finishedTouch then
        return
    end

    dragging = false
    dragInput = nil
    tweenControlButton({ Size = UDim2.fromOffset(55, 55) }, 0.1)
    if not dragged and not State.Unloaded and not Library.Unloaded then
        Library:Toggle()
    end
end))

track(controlButton.MouseEnter:Connect(function()
    tweenControlButton({ BackgroundColor3 = Color3.fromRGB(45, 45, 45) }, 0.15)
end))

track(controlButton.MouseLeave:Connect(function()
    tweenControlButton({ BackgroundColor3 = Color3.fromRGB(35, 35, 35) }, 0.15)
end))

State.MobileToggleButton = controlButton
State.MobileToggleGui = controlGui

local Tabs = {
    Combat = Window:AddTab("Combat", "swords"),
    Visuals = Window:AddTab("Visuals", "eye"),
    Misc = Window:AddTab("Misc", "list"),
    Settings = Window:AddTab("Settings", "settings"),
}

local AimBox = Tabs.Combat:AddLeftGroupbox("Aim")
AimBox:AddToggle("Wallbang", { Text = "Silent Aim", Default = false })
AimBox:AddToggle("CameraAimbot", { Text = "Aimbot", Default = false })
    :AddKeyPicker("CameraAimbotKeybind", {
        Default = "",
        SyncToggleState = true,
        Mode = "Toggle",
        Text = "Aimbot",
    })
AimBox:AddToggle("Ragebot", { Text = "Ragebot", Default = false })
AimBox:AddSlider("CameraAimbotSmoothness", {
    Text = "Camera Smoothness",
    Default = 6,
    Min = 1,
    Max = 20,
    Rounding = 1,
})
AimBox:AddToggle("Wallcheck", { Text = "Wall Check", Default = true })
AimBox:AddToggle("TeamCheck", { Text = "Team Check", Default = true })
AimBox:AddToggle("FOV_Show", { Text = "Show FOV", Default = false })
AimBox:AddDropdown("AimPart", {
    Values = { "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso", "Random" },
    Default = 1,
    Text = "Hitbox Part",
})
AimBox:AddSlider("HitChance", {
    Text = "Hit Chance",
    Default = 100,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Suffix = "%",
})
AimBox:AddSlider("FOV_Radius", {
    Text = "FOV Radius",
    Default = 150,
    Min = 10,
    Max = 500,
    Rounding = 0,
})
AimBox:AddLabel("FOV Color"):AddColorPicker("FOV_Color", {
    Default = Color3.fromRGB(0, 255, 200),
    Title = "FOV Color",
})

local PlayerESPBox = Tabs.Visuals:AddLeftGroupbox("Player ESP")
PlayerESPBox:AddToggle("ESP_Enabled", { Text = "Enable Player ESP", Default = false })
PlayerESPBox:AddToggle("ESP_IgnoreTeam", { Text = "Ignore Team", Default = false })
PlayerESPBox:AddToggle("ESP_Boxes", { Text = "Box", Default = true })
PlayerESPBox:AddDropdown("ESP_BoxType", {
    Text = "Box Type",
    Values = { "2D", "Corner", "3D" },
    Default = 1,
})
PlayerESPBox:AddToggle("ESP_Names", { Text = "Name", Default = true })
PlayerESPBox:AddToggle("ESP_Weapons", { Text = "Weapon", Default = false })
PlayerESPBox:AddToggle("ESP_Distance", { Text = "Distance", Default = true })
PlayerESPBox:AddToggle("ESP_Health", { Text = "Health", Default = true })
PlayerESPBox:AddDropdown("ESP_HealthType", {
    Text = "Health Type",
    Values = { "Bar", "Text", "Bar + Text" },
    Default = 1,
})
PlayerESPBox:AddToggle("ESP_Highlight", { Text = "Highlight", Default = false })
PlayerESPBox:AddToggle("ESP_Skeleton", { Text = "Skeleton", Default = false })
PlayerESPBox:AddToggle("ESP_Tracers", { Text = "Tracer", Default = false })
PlayerESPBox:AddSlider("ESP_MaxDistance", {
    Text = "ESP Distance",
    Default = 1500,
    Min = 50,
    Max = 5000,
    Rounding = 0,
    Suffix = " studs",
})
PlayerESPBox:AddSlider("ESP_TextSize", {
    Text = "Text Size",
    Default = 13,
    Min = 10,
    Max = 24,
    Rounding = 0,
})
PlayerESPBox:AddSlider("ESP_UpdateRate", {
    Text = "Update Rate",
    Default = 20,
    Min = 10,
    Max = 60,
    Rounding = 0,
    Suffix = " Hz",
})
local ESPColorsBox = Tabs.Visuals:AddRightGroupbox("ESP Colors")
ESPColorsBox:AddLabel("Visible Color"):AddColorPicker("ESP_VisibleColor", {
    Default = Color3.fromRGB(0, 255, 80),
    Title = "Visible Color",
})
ESPColorsBox:AddLabel("Hidden Color"):AddColorPicker("ESP_HiddenColor", {
    Default = Color3.fromRGB(255, 50, 50),
    Title = "Hidden Color",
})

local ThrowableESPBox = Tabs.Visuals:AddRightGroupbox("Throwable ESP")
ThrowableESPBox:AddToggle("ESP_Throwables", { Text = "Enable Throwable ESP", Default = false })
ThrowableESPBox:AddToggle("ESP_ThrowableDistance", { Text = "Show Distance", Default = true })
ThrowableESPBox:AddLabel("Throwable Color"):AddColorPicker("ESP_ThrowableColor", {
    Default = Color3.fromRGB(255, 210, 50),
    Title = "Throwable Color",
})

local MiscBox = Tabs.Misc:AddLeftGroupbox("Other settings")
MiscBox:AddToggle("AntiFlash", { Text = "Anti Flashbang", Default = false })
MiscBox:AddToggle("AntiSmoke", { Text = "Anti Smoke", Default = false })
MiscBox:AddToggle("RemoveCameraShake", { Text = "Remove Camera Shake", Default = false })

local MovementBox = Tabs.Misc:AddLeftGroupbox("Movement")
MovementBox:AddToggle("MovementSpeed", { Text = "Speed", Default = false })
MovementBox:AddSlider("MovementSpeedValue", {
    Text = "Speed Value",
    Default = 24,
    Min = 16,
    Max = 50,
    Rounding = 0,
})
MovementBox:AddToggle("MovementJump", { Text = "Jump Power", Default = false })
MovementBox:AddSlider("MovementJumpValue", {
    Text = "Jump Power Value",
    Default = 35,
    Min = 20,
    Max = 80,
    Rounding = 0,
})

local FlyBox = Tabs.Misc:AddLeftGroupbox("Fly")
FlyBox:AddToggle("MovementFly", { Text = "Fly", Default = false })
FlyBox:AddSlider("MovementFlySpeed", {
    Text = "Fly Speed",
    Default = 1,
    Min = 0.1,
    Max = 5,
    Rounding = 1,
    Suffix = "x",
})

local ThirdPersonBox = Tabs.Misc:AddRightGroupbox("Camera")
ThirdPersonBox:AddToggle("ThirdPerson", { Text = "Third Person", Default = false })
ThirdPersonBox:AddSlider("ThirdPersonDistance", {
    Text = "Camera Distance",
    Default = 8,
    Min = 3,
    Max = 20,
    Rounding = 1,
    Suffix = " studs",
})
ThirdPersonBox:AddToggle("CustomCameraFOV", { Text = "Custom Camera FOV", Default = false })
ThirdPersonBox:AddSlider("CustomCameraFOVValue", {
    Text = "Camera FOV",
    Default = 80,
    Min = 60,
    Max = 120,
    Rounding = 0,
    Suffix = "°",
})

local SlideBox = Tabs.Misc:AddRightGroupbox("Slide")
SlideBox:AddToggle("MovementSlide", { Text = "Slide Speed", Default = false })
SlideBox:AddSlider("MovementSlideMultiplier", {
    Text = "Slide Multiplier",
    Default = 2,
    Min = 1,
    Max = 5,
    Rounding = 1,
    Suffix = "x",
})
SlideBox:AddToggle("MovementSlideDuration", { Text = "Slide Duration", Default = false })
SlideBox:AddSlider("MovementSlideDurationValue", {
    Text = "Duration",
    Default = 2,
    Min = 1,
    Max = 5,
    Rounding = 1,
    Suffix = "s",
})
SlideBox:AddToggle("MovementDirectionalSlide", {
    Text = "Directional Slide",
    Default = false,
})

local CosmeticsBox = Tabs.Misc:AddRightGroupbox("Unlock all")
CosmeticsBox:AddToggle("UnlockCosmeticsLocal", {
    Text = "Unlock all",
    Default = CosmeticProfile.Enabled == true,
})

local GunModsBox = Tabs.Combat:AddRightGroupbox("Gun Mods")
GunModsBox:AddToggle("GunMod_NoSpread", { Text = "No Spread", Default = false })
GunModsBox:AddToggle("GunMod_NoRecoil", { Text = "No Recoil", Default = false })
GunModsBox:AddToggle("GunMod_RapidFire", { Text = "Rapid Fire", Default = false })
GunModsBox:AddToggle("MeleeMod_Fast", { Text = "Fast Melee", Default = false })

local MenuBox = Tabs.Settings:AddGroupbox({
    Side = "Right",
    Name = "Menu",
    PopOut = false,
})
MenuBox:AddToggle("KeybindMenuOpen", {
    Default = Library.KeybindFrame.Visible,
    Text = "Open Keybind Menu",
    Callback = function(value)
        Library.KeybindFrame.Visible = value
    end,
})
MenuBox:AddToggle("ShowCustomCursor", {
    Text = "Custom Cursor",
    Default = Library.ShowCustomCursor,
    Callback = function(value)
        Library.ShowCustomCursor = value
    end,
})
MenuBox:AddDropdown("LibraryDPIScale", {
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
MenuBox:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
    Default = "LeftAlt",
    NoUI = true,
    Text = "Menu keybind",
})
Library.ToggleKeybind = Options.MenuKeybind
MenuBox:AddButton("Reset Menu Keybind", function()
    Options.MenuKeybind:SetValue({ "LeftAlt", "Toggle", {} })
end)

local function toggleValue(name, fallback)
    local toggle = Toggles[name]
    if toggle == nil or toggle.Value == nil then
        return fallback
    end
    return toggle.Value
end

local function optionValue(name, fallback)
    local option = Options[name]
    if option == nil or option.Value == nil then
        return fallback
    end
    return option.Value
end

local function camera()
    return Workspace.CurrentCamera
end

local function aimCenter(currentCamera)
    currentCamera = currentCamera or camera()
    if not currentCamera then
        return Vector2.zero, Vector2.zero
    end
    local viewportPoint = currentCamera.ViewportSize * 0.5
    return viewportPoint, viewportPoint
end

local TARGET_UPDATE_INTERVAL = 1 / 30
local CFRAME_X_KEY = utf8.char(0)
local CFRAME_Y_KEY = utf8.char(1)
local CFRAME_Z_KEY = utf8.char(2)
local CFRAME_RX_KEY = utf8.char(3)
local CFRAME_RY_KEY = utf8.char(4)
local CFRAME_RZ_KEY = utf8.char(5)
local CAMERA_AIM_KEY = utf8.char(1)
local CAMERA_HIT_KEY = utf8.char(2)
local CAMERA_OFFSET_KEY = utf8.char(3)

local function decodeCameraCFrame(value)
    if typeof(value) == "CFrame" then
        return value
    end
    if type(value) ~= "table" then
        return nil
    end

    local x = rawget(value, CFRAME_X_KEY)
    local y = rawget(value, CFRAME_Y_KEY)
    local z = rawget(value, CFRAME_Z_KEY)
    local rx = rawget(value, CFRAME_RX_KEY)
    local ry = rawget(value, CFRAME_RY_KEY)
    local rz = rawget(value, CFRAME_RZ_KEY)
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number"
        or type(rx) ~= "number" or type(ry) ~= "number" or type(rz) ~= "number" then
        return nil
    end
    return CFrame.new(x, y, z) * CFrame.fromOrientation(rx, ry, rz)
end

local function encodeCameraCFrame(value)
    local rx, ry, rz = value:ToOrientation()
    return {
        [CFRAME_X_KEY] = value.X,
        [CFRAME_Y_KEY] = value.Y,
        [CFRAME_Z_KEY] = value.Z,
        [CFRAME_RX_KEY] = rx,
        [CFRAME_RY_KEY] = ry,
        [CFRAME_RZ_KEY] = rz,
    }
end

local spectateController
local cameraController
local mechanicsController
local fighterController
local gunModule

local COSMETIC_OWNERSHIP_METHODS = {
    "OwnsCosmetic",
    "OwnsCosmeticForWeapon",
    "OwnsCosmeticUniversally",
    "OwnsCosmeticNormally",
    "OwnsCosmeticForSomething",
}

local function refreshCosmeticInterfaces()
    local controller = State.CosmeticUnlock.PlayerDataController
    local currentData = type(controller) == "table" and controller.CurrentData
    if type(currentData) == "table" and type(currentData.Replicate) == "function" then
        pcall(currentData.Replicate, currentData, "CosmeticInventory")
        pcall(currentData.Replicate, currentData, "WeaponInventory")
        pcall(currentData.Replicate, currentData, "EquippedEmotes")
    end
end

local function shallowCopy(source)
    local copy = {}
    if type(source) == "table" then
        for key, value in pairs(source) do
            copy[key] = value
        end
    end
    return copy
end

local function makeLocalCosmetic(cosmeticName, cosmeticType, options)
    local cosmeticLibrary = State.CosmeticUnlock.Library
    local base = type(cosmeticLibrary) == "table"
        and type(cosmeticLibrary.Cosmetics) == "table"
        and cosmeticLibrary.Cosmetics[cosmeticName]
    if type(base) ~= "table" then
        return nil
    end

    local cosmetic = shallowCopy(base)
    cosmetic.Name = cosmeticName
    cosmetic.Type = cosmetic.Type or cosmeticType
    cosmetic.Seed = cosmetic.Seed or math.random(1, 1000000)
    if type(options) == "table" then
        if type(options.Seed) == "number" then cosmetic.Seed = options.Seed end
        if options.IsInverted ~= nil then
            cosmetic.Inverted = options.IsInverted
        end
        if options.OnlyUseFavorites ~= nil then
            cosmetic.OnlyUseFavorites = options.OnlyUseFavorites
        end
    end
    return cosmetic
end

local MATCH_COSMETIC_OPTIONS = {
    Skin = "MatchSkin",
    Wrap = "MatchWrap",
    Charm = "MatchCharm",
}

local function getOriginalWeaponData(weaponName)
    local cosmeticState = State.CosmeticUnlock
    local controller = cosmeticState.PlayerDataController
    local getter = cosmeticState.OriginalGetWeaponData
    if type(controller) == "table" and type(getter) == "function"
        and type(weaponName) == "string" then
        local ok, weaponData = pcall(getter, controller, weaponName)
        if ok and type(weaponData) == "table" then
            return weaponData
        end
    end
    return nil
end

local function updateMatchCosmeticDropdowns(equippedItem, force)
    local cosmeticState = State.CosmeticUnlock
    local weaponName = type(equippedItem) == "table" and equippedItem.Name or nil
    if not force and cosmeticState.CosmeticDropdownWeapon == weaponName then
        return
    end

    cosmeticState.CosmeticDropdownWeapon = weaponName
    cosmeticState.CosmeticDropdownUpdating = true

    local enabled = cosmeticState.Installed and type(weaponName) == "string"
    local library = cosmeticState.Library
    local cosmetics = type(library) == "table" and library.Cosmetics
    local equipped = enabled and cosmeticState.Equipped[weaponName]

    for cosmeticType, optionName in pairs(MATCH_COSMETIC_OPTIONS) do
        local dropdown = Options[optionName]
        if dropdown then
            dropdown:SetDisabled(not enabled)

            local cosmeticNames = {}
            if enabled and type(cosmetics) == "table" then
                for cosmeticName, cosmetic in pairs(cosmetics) do
                    if type(cosmetic) == "table"
                        and cosmetic.Type == cosmeticType
                        and (cosmeticType ~= "Skin" or cosmetic.ItemName == weaponName) then
                        cosmeticNames[#cosmeticNames + 1] = cosmeticName
                    end
                end
                table.sort(cosmeticNames)
            end

            local values = {}
            if enabled then
                values[1] = "Default"
                for index, cosmeticName in ipairs(cosmeticNames) do
                    values[index + 1] = cosmeticName
                end
            end

            dropdown:SetValues(values)
            local selected = type(equipped) == "table" and equipped[cosmeticType]
            dropdown:SetValue(type(selected) == "table" and selected.Name or (enabled and "Default" or nil))
        end
    end

    cosmeticState.CosmeticDropdownUpdating = false
end

local applyLocalCosmeticToViewModelData

local function refreshEquippedCosmeticViewModel(item)
    local cosmeticState = State.CosmeticUnlock
    if type(item) ~= "table" or not item.IsEquipped
        or type(cosmeticState.ClientViewModelModule) ~= "table"
        or type(cosmeticState.ClientViewModelModule.new) ~= "function" then
        return
    end

    cosmeticState.ViewModelRefreshToken = cosmeticState.ViewModelRefreshToken + 1
    local refreshToken = cosmeticState.ViewModelRefreshToken
    task.defer(function()
        if State.Unloaded or not cosmeticState.Installed
            or refreshToken ~= cosmeticState.ViewModelRefreshToken
            or not item.IsEquipped then
            return
        end

        local previousViewModel = item.ViewModel
        local previousSerial = type(previousViewModel) == "table" and previousViewModel._serial
        if type(previousSerial) ~= "table" then
            return
        end

        local serial = shallowCopy(previousSerial)
        local dataKey = "Data"
        if type(item.ToEnum) == "function" then
            local keyOk, resolvedDataKey = pcall(item.ToEnum, item, "Data")
            if rawget(previousSerial, "Data") == nil and keyOk and resolvedDataKey ~= nil then
                dataKey = resolvedDataKey
            end
            if type(previousSerial[dataKey]) == "table" then
                serial[dataKey] = shallowCopy(previousSerial[dataKey])
            end
        elseif type(previousSerial.Data) == "table" then
            serial.Data = shallowCopy(previousSerial.Data)
        end

        pcall(applyLocalCosmeticToViewModelData, item, serial)

        local constructor = cosmeticState.OriginalClientViewModelNew
            or cosmeticState.ClientViewModelModule.new

        local safeEnvStates = {}
        if type(debug) == "table" and type(debug.getsafeenv) == "function"
            and type(debug.setsafeenv) == "function" then
            for _, target in ipairs({
                constructor,
                cosmeticState.ClientViewModelModule._Init,
                cosmeticState.ClientViewModelModule._Setup,
            }) do
                if type(target) == "function" then
                    local stateOk, originalState = pcall(debug.getsafeenv, target)
                    if stateOk then
                        safeEnvStates[#safeEnvStates + 1] = {
                            Function = target,
                            State = originalState,
                        }
                        pcall(debug.setsafeenv, target, false)
                    end
                end
            end
        end

        local ok, createdViewModel = pcall(
            constructor,
            serial,
            item
        )
        for index = #safeEnvStates, 1, -1 do
            local entry = safeEnvStates[index]
            pcall(debug.setsafeenv, entry.Function, entry.State)
        end
        if not ok or type(createdViewModel) ~= "table" then
            cosmeticState.LastViewModelRefreshError = tostring(
                not ok and createdViewModel or "viewmodel was not created"
            )
            return
        end
        cosmeticState.LastViewModelRefreshError = nil

        local currentViewModel = createdViewModel
        item.ViewModel = currentViewModel
        cosmeticState.AppliedItem = item
        cosmeticState.AppliedViewModel = currentViewModel

        if currentViewModel ~= previousViewModel and type(previousViewModel.Destroy) == "function" then
            pcall(previousViewModel.Destroy, previousViewModel)
        end

        local viewModelEquipped = false
        if type(currentViewModel.IsEquipped) == "function" then
            local stateOk, stateValue = pcall(currentViewModel.IsEquipped, currentViewModel)
            viewModelEquipped = stateOk and stateValue == true
        end
        if item.IsEquipped and not viewModelEquipped and type(currentViewModel.Equip) == "function" then
            pcall(currentViewModel.Equip, currentViewModel)
        end
    end)
end

local function equipMatchCosmetic(cosmeticType, cosmeticName)
    local cosmeticState = State.CosmeticUnlock
    if cosmeticState.CosmeticDropdownUpdating
        or not cosmeticState.Installed
        or MATCH_COSMETIC_OPTIONS[cosmeticType] == nil
        or type(cosmeticName) ~= "string" then
        return
    end

    local fighter = type(spectateController) == "table" and spectateController.CurrentSubject
    local item = type(fighter) == "table" and fighter.EquippedItem
    local weaponName = type(item) == "table" and item.Name
    if cosmeticName == "Default" and type(weaponName) == "string" then
        local equipped = cosmeticState.Equipped[weaponName]
        if type(equipped) == "table" then
            equipped[cosmeticType] = nil
            if next(equipped) == nil then
                cosmeticState.Equipped[weaponName] = nil
            end
        end
        refreshCosmeticInterfaces()
        refreshEquippedCosmeticViewModel(item)
        return
    end

    local cosmetic = type(weaponName) == "string"
        and makeLocalCosmetic(cosmeticName, cosmeticType)
        or nil
    if not cosmetic
        or cosmetic.Type ~= cosmeticType
        or (cosmeticType == "Skin" and cosmetic.ItemName ~= weaponName) then
        return
    end

    local equipped = cosmeticState.Equipped[weaponName]
    if type(equipped) ~= "table" then
        equipped = {}
        cosmeticState.Equipped[weaponName] = equipped
    end
    equipped[cosmeticType] = cosmetic
    refreshCosmeticInterfaces()
    refreshEquippedCosmeticViewModel(item)
end

applyLocalCosmeticToViewModelData = function(clientItem, viewModelData)
    local cosmeticState = State.CosmeticUnlock
    if not cosmeticState.Installed or type(clientItem) ~= "table" or type(viewModelData) ~= "table" then
        return
    end

    local fighter = clientItem.ClientFighter
    if type(fighter) ~= "table" or not fighter.IsLocalPlayer then
        return
    end

    local weaponName = cosmeticState.BuildingWeapon or clientItem.Name
    local equipped = cosmeticState.Equipped[weaponName]
    equipped = type(equipped) == "table" and equipped or {}
    local originalWeaponData = getOriginalWeaponData(weaponName) or {}

    local data = viewModelData.Data
    if type(clientItem.ToEnum) == "function" then
        local ok, dataKey = pcall(clientItem.ToEnum, clientItem, "Data")
        if ok and dataKey ~= nil then
            if type(rawget(viewModelData, "Data")) == "table" then dataKey = "Data" end
            data = viewModelData[dataKey]
            if type(data) ~= "table" then
                data = {}
                viewModelData[dataKey] = data
            end

            for _, cosmeticType in ipairs({ "Skin", "Wrap", "Charm" }) do
                local cosmetic = equipped[cosmeticType] or originalWeaponData[cosmeticType]
                local keyOk, cosmeticKey = pcall(clientItem.ToEnum, clientItem, cosmeticType)
                if keyOk and cosmeticKey ~= nil then
                    data[cosmeticKey] = cosmetic
                end
            end
            local skin = equipped.Skin or originalWeaponData.Skin
            local keyOk, nameKey = pcall(clientItem.ToEnum, clientItem, "Name")
            if keyOk and nameKey ~= nil then
                data[nameKey] = type(skin) == "table" and skin.Name or weaponName
            end
            return
        end
    end

    if type(data) ~= "table" then
        data = {}
        viewModelData.Data = data
    end
    for _, cosmeticType in ipairs({ "Skin", "Wrap", "Charm" }) do
        data[cosmeticType] = equipped[cosmeticType] or originalWeaponData[cosmeticType]
    end
    local skin = equipped.Skin or originalWeaponData.Skin
    data.Name = type(skin) == "table" and skin.Name or weaponName
end

local function installLocalCosmeticEquipment()
    local cosmeticState = State.CosmeticUnlock
    local controller = cosmeticState.PlayerDataController
    if type(controller) ~= "table" then
        return
    end

    if not cosmeticState.InstalledGet and type(controller.Get) == "function" then
        local originalGet = controller.Get
        local installedGet = function(self, key, ...)
            local value = originalGet(self, key, ...)
            if cosmeticState.Installed and key == "EquippedEmotes" then
                local merged = shallowCopy(value)
                for slot, emote in pairs(cosmeticState.EquippedEmotes) do
                    merged[slot] = emote
                end
                return merged
            end
            return value
        end
        cosmeticState.OriginalGet = originalGet
        cosmeticState.InstalledGet = installedGet
        controller.Get = installedGet
    end

    if not cosmeticState.InstalledGetWeaponData and type(controller.GetWeaponData) == "function" then
        local originalGetWeaponData = controller.GetWeaponData
        local installedGetWeaponData = function(self, weaponName, ...)
            local weaponData, index = originalGetWeaponData(self, weaponName, ...)
            if not cosmeticState.Installed or type(weaponData) ~= "table" then
                return weaponData, index
            end

            local merged = shallowCopy(weaponData)
            local equipped = cosmeticState.Equipped[weaponName]
            if type(equipped) == "table" then
                for cosmeticType, cosmetic in pairs(equipped) do
                    merged[cosmeticType] = cosmetic
                end
            end
            return merged, index
        end
        cosmeticState.OriginalGetWeaponData = originalGetWeaponData
        cosmeticState.InstalledGetWeaponData = installedGetWeaponData
        controller.GetWeaponData = installedGetWeaponData
    end

    local clientItemModule = cosmeticState.ClientItemModule
    if not cosmeticState.InstalledCreateViewModel and type(clientItemModule) == "table"
        and type(clientItemModule._CreateViewModel) == "function" then
        local originalCreateViewModel = clientItemModule._CreateViewModel
        local installedCreateViewModel = function(clientItem, viewModelData, ...)
            cosmeticState.BuildingWeapon = type(clientItem) == "table" and clientItem.Name or nil
            pcall(applyLocalCosmeticToViewModelData, clientItem, viewModelData)
            local results = table.pack(originalCreateViewModel(clientItem, viewModelData, ...))
            cosmeticState.BuildingWeapon = nil
            return unpack(results, 1, results.n)
        end
        cosmeticState.OriginalCreateViewModel = originalCreateViewModel
        cosmeticState.InstalledCreateViewModel = installedCreateViewModel
        clientItemModule._CreateViewModel = installedCreateViewModel
    end

    local clientViewModelModule = cosmeticState.ClientViewModelModule
    if not cosmeticState.InstalledClientViewModelNew and type(clientViewModelModule) == "table"
        and type(clientViewModelModule.new) == "function" then
        local originalNew = clientViewModelModule.new
        local installedNew = function(viewModelData, clientItem, ...)
            pcall(applyLocalCosmeticToViewModelData, clientItem, viewModelData)
            return originalNew(viewModelData, clientItem, ...)
        end
        cosmeticState.OriginalClientViewModelNew = originalNew
        cosmeticState.InstalledClientViewModelNew = installedNew
        clientViewModelModule.new = installedNew
    end

    if not cosmeticState.InstalledNamecall and type(hookmetamethod) == "function"
        and type(getnamecallmethod) == "function" then
        local originalNamecall
        local installedNamecall = function(self, ...)
            if cosmeticState.Installed and getnamecallmethod() == "FireServer" then
                local arguments = { ... }
                if self == cosmeticState.EquipCosmeticRemote then
                    local weaponName = arguments[1]
                    local cosmeticType = arguments[2]
                    local cosmeticName = arguments[3]
                    local options = arguments[4]
                    if type(weaponName) == "string" and type(cosmeticType) == "string" then
                        local equipped = cosmeticState.Equipped[weaponName]
                        if type(equipped) ~= "table" then
                            equipped = {}
                            cosmeticState.Equipped[weaponName] = equipped
                        end

                        if cosmeticName == nil or cosmeticName == "" or cosmeticName == "NONE_COSMETIC" then
                            equipped[cosmeticType] = nil
                        else
                            equipped[cosmeticType] = makeLocalCosmetic(cosmeticName, cosmeticType, options)
                        end
                        if next(equipped) == nil then
                            cosmeticState.Equipped[weaponName] = nil
                        end
                        task.defer(refreshCosmeticInterfaces)
                        task.defer(saveCosmeticProfile)
                        return
                    end
                elseif self == cosmeticState.EquipEmoteRemote then
                    local slot = arguments[1]
                    local emoteName = arguments[2]
                    if slot ~= nil then
                        cosmeticState.EquippedEmotes[slot] = emoteName
                            and makeLocalCosmetic(emoteName, "Emote")
                            or nil
                        task.defer(refreshCosmeticInterfaces)
                        task.defer(saveCosmeticProfile)
                        return
                    end
                end
            end
            return originalNamecall(self, ...)
        end
        if type(newcclosure) == "function" then
            installedNamecall = newcclosure(installedNamecall)
        end
        local ok, hookedOriginal = pcall(hookmetamethod, game, "__namecall", installedNamecall)
        if ok and type(hookedOriginal) == "function" then
            originalNamecall = hookedOriginal
            cosmeticState.OriginalNamecall = hookedOriginal
            cosmeticState.InstalledNamecall = installedNamecall
        end
    end
end

local function restoreLocalCosmeticEquipment()
    local cosmeticState = State.CosmeticUnlock
    local controller = cosmeticState.PlayerDataController

    if type(controller) == "table" and controller.Get == cosmeticState.InstalledGet then
        controller.Get = cosmeticState.OriginalGet
    end
    if type(controller) == "table"
        and controller.GetWeaponData == cosmeticState.InstalledGetWeaponData then
        controller.GetWeaponData = cosmeticState.OriginalGetWeaponData
    end
    if type(cosmeticState.ClientItemModule) == "table"
        and cosmeticState.ClientItemModule._CreateViewModel == cosmeticState.InstalledCreateViewModel then
        cosmeticState.ClientItemModule._CreateViewModel = cosmeticState.OriginalCreateViewModel
    end
    if type(cosmeticState.ClientViewModelModule) == "table"
        and cosmeticState.ClientViewModelModule.new == cosmeticState.InstalledClientViewModelNew then
        cosmeticState.ClientViewModelModule.new = cosmeticState.OriginalClientViewModelNew
    end
    if cosmeticState.InstalledNamecall and type(hookmetamethod) == "function"
        and type(cosmeticState.OriginalNamecall) == "function" then
        pcall(hookmetamethod, game, "__namecall", cosmeticState.OriginalNamecall)
    end

    cosmeticState.OriginalGet = nil
    cosmeticState.InstalledGet = nil
    cosmeticState.OriginalGetWeaponData = nil
    cosmeticState.InstalledGetWeaponData = nil
    cosmeticState.OriginalNamecall = nil
    cosmeticState.InstalledNamecall = nil
    cosmeticState.OriginalCreateViewModel = nil
    cosmeticState.InstalledCreateViewModel = nil
    cosmeticState.OriginalClientViewModelNew = nil
    cosmeticState.InstalledClientViewModelNew = nil
    cosmeticState.BuildingWeapon = nil
end

local function setCosmeticsUnlocked(enabled)
    local cosmeticState = State.CosmeticUnlock
    local cosmeticLibrary = cosmeticState.Library
    if type(cosmeticLibrary) ~= "table" then
        return
    end

    if not cosmeticState.ProfileLoaded then
        cosmeticState.ProfileLoaded = true
        for weapon, slots in pairs(CosmeticProfile.Equipped or {}) do
            if type(weapon) == "string" and type(slots) == "table" then
                local restored = {}
                for kind, entry in pairs(slots) do
                    if (kind == "Skin" or kind == "Wrap" or kind == "Charm") and type(entry) == "table" then
                        local cosmetic = makeLocalCosmetic(entry.Name, kind, entry)
                        if cosmetic and (kind ~= "Skin" or cosmetic.ItemName == weapon) then restored[kind] = cosmetic end
                    end
                end
                if next(restored) then cosmeticState.Equipped[weapon] = restored end
            end
        end
        for slot, name in pairs(CosmeticProfile.Emotes or {}) do
            if type(name) == "string" then
                cosmeticState.EquippedEmotes[tonumber(slot) or slot] = makeLocalCosmetic(name, "Emote")
            end
        end
    end

    if enabled and not cosmeticState.Installed then
        for _, methodName in ipairs(COSMETIC_OWNERSHIP_METHODS) do
            local original = rawget(cosmeticLibrary, methodName)
            if type(original) == "function" then
                cosmeticState.Originals[methodName] = original
                cosmeticLibrary[methodName] = function(self, inventory, cosmeticName, ...)
                    if type(self) == "table"
                        and type(self.Cosmetics) == "table"
                        and self.Cosmetics[cosmeticName] ~= nil then
                        return true
                    end
                    return original(self, inventory, cosmeticName, ...)
                end
            end
        end
        cosmeticState.Installed = true
        installLocalCosmeticEquipment()
    elseif not enabled and cosmeticState.Installed then
        cosmeticState.Installed = false
        restoreLocalCosmeticEquipment()
        for methodName, original in pairs(cosmeticState.Originals) do
            cosmeticLibrary[methodName] = original
        end
        table.clear(cosmeticState.Originals)
        table.clear(cosmeticState.Equipped)
        table.clear(cosmeticState.EquippedEmotes)
    end

    refreshCosmeticInterfaces()
    saveCosmeticProfile()
end

local function getLocalFighter()
    local subject = type(spectateController) == "table" and spectateController.CurrentSubject
    if type(subject) == "table" and type(subject.Input) == "function" then
        return subject
    end
    return nil
end

local function restoreThirdPerson()
    local thirdPerson = State.ThirdPerson
    if not thirdPerson.Captured then
        return
    end

    local controller = thirdPerson.Controller
    if type(controller) == "table" then
        local cameraState = rawget(controller, "CameraState")
        local povSpring = rawget(controller, "_pov_spring")

        if type(controller.SetThirdPersonOverride) == "function" then
            pcall(controller.SetThirdPersonOverride, controller, thirdPerson.OriginalOverride)
        else
            controller._third_person_override = thirdPerson.OriginalOverride
        end

        if type(cameraState) == "table" and type(cameraState._SetPOVState) == "function" then
            pcall(cameraState._SetPOVState, cameraState, thirdPerson.OriginalPOVState)
        end
        if type(povSpring) == "table" and thirdPerson.OriginalSpringTarget ~= nil then
            povSpring.Target = thirdPerson.OriginalSpringTarget
        end
    end

    thirdPerson.Captured = false
    thirdPerson.Controller = nil
    thirdPerson.OriginalOverride = nil
    thirdPerson.OriginalPOVState = nil
    thirdPerson.OriginalSpringTarget = nil
end

local function updateThirdPerson(enabled)
    if enabled == nil then
        enabled = toggleValue("ThirdPerson", false)
    end
    if State.Unloaded or not enabled then
        restoreThirdPerson()
        return
    end

    local controller = cameraController
    local cameraState = type(controller) == "table" and rawget(controller, "CameraState")
    local states = type(cameraState) == "table" and cameraState.States
    local povSpring = type(controller) == "table" and rawget(controller, "_pov_spring")
    if type(controller) ~= "table" or type(cameraState) ~= "table"
        or type(states) ~= "table" or states.ThirdPerson == nil then
        return
    end

    local thirdPerson = State.ThirdPerson
    if thirdPerson.Captured and thirdPerson.Controller ~= controller then
        restoreThirdPerson()
    end

    if not thirdPerson.Captured then
        thirdPerson.Controller = controller
        thirdPerson.OriginalOverride = rawget(controller, "_third_person_override")
        thirdPerson.OriginalPOVState = rawget(cameraState, "_pov_state")
        thirdPerson.OriginalSpringTarget = type(povSpring) == "table" and povSpring.Target or nil
        thirdPerson.Captured = true
    end

    local distance = optionValue("ThirdPersonDistance", 8)
    if rawget(controller, "_third_person_override") ~= true then
        if type(controller.SetThirdPersonOverride) == "function" then
            pcall(controller.SetThirdPersonOverride, controller, true)
        else
            controller._third_person_override = true
        end
    end
    if rawget(cameraState, "_pov_state") ~= states.ThirdPerson
        and type(cameraState._SetPOVState) == "function" then
        pcall(cameraState._SetPOVState, cameraState, states.ThirdPerson)
    end
    if type(povSpring) == "table" then
        local target = Vector3.new(3, 1.5, distance)
        if povSpring.Target ~= target then
            povSpring.Target = target
        end
    end
end

local function refreshMovementSpeed()
    local controller = mechanicsController
    if type(controller) ~= "table" or type(controller._UpdateWalkSpeed) ~= "function" then
        return
    end

    pcall(controller._UpdateWalkSpeed, controller)
end

local function restoreMovementHooks()
    local movement = State.Movement
    local controller = movement.Controller

    if type(controller) == "table" then
        if controller._GetWalkSpeed == movement.InstalledGetWalkSpeed
            and type(movement.OriginalGetWalkSpeed) == "function" then
            controller._GetWalkSpeed = movement.OriginalGetWalkSpeed
        end

        if controller.Jump == movement.InstalledJump
            and type(movement.OriginalJump) == "function" then
            controller.Jump = movement.OriginalJump
        end

        if controller.Slide == movement.InstalledSlide
            and type(movement.OriginalSlide) == "function" then
            controller.Slide = movement.OriginalSlide
        end
    end

    movement.Controller = nil
    movement.OriginalGetWalkSpeed = nil
    movement.InstalledGetWalkSpeed = nil
    movement.OriginalJump = nil
    movement.InstalledJump = nil
    movement.OriginalSlide = nil
    movement.InstalledSlide = nil

    if type(controller) == "table" and type(controller._UpdateWalkSpeed) == "function" then
        pcall(controller._UpdateWalkSpeed, controller)
    end
end

local function installMovementHooks(controller)
    if type(controller) ~= "table" then
        return
    end

    local movement = State.Movement
    if movement.Controller == controller
        and controller._GetWalkSpeed == movement.InstalledGetWalkSpeed
        and controller.Jump == movement.InstalledJump
        and controller.Slide == movement.InstalledSlide then
        return
    end

    restoreMovementHooks()

    local originalGetWalkSpeed = controller._GetWalkSpeed
    local originalJump = controller.Jump
    local originalSlide = controller.Slide
    if type(originalGetWalkSpeed) ~= "function"
        or type(originalJump) ~= "function"
        or type(originalSlide) ~= "function" then
        return
    end

    local installedGetWalkSpeed
    installedGetWalkSpeed = function(self, forSliding, ...)
        local speed = originalGetWalkSpeed(self, forSliding, ...)

        if speed > 0 and toggleValue("MovementSpeed", false) then
            speed = optionValue("MovementSpeedValue", 24)
        end

        if forSliding and toggleValue("MovementSlide", false) then
            speed = speed * optionValue("MovementSlideMultiplier", 2)
        end

        return speed
    end

    local installedJump
    installedJump = function(self, jumpPower, multiplier, force, ...)
        local customJumpEnabled = toggleValue("MovementJump", false)
        local customJumpPower = optionValue("MovementJumpValue", 35)
        if customJumpEnabled then
            jumpPower = customJumpPower
        end

        local result = originalJump(self, jumpPower, multiplier, force, ...)

        if customJumpEnabled then
            local fighter = self.LocalFighter
            local entity = type(fighter) == "table" and fighter.Entity
            local rootPart = type(entity) == "table" and entity.RootPart
            local finalJumpPower = customJumpPower * (tonumber(multiplier) or 1)

            task.defer(function()
                if State.Unloaded or not toggleValue("MovementJump", false)
                    or not rootPart or not rootPart.Parent then
                    return
                end

                local velocity = rootPart.AssemblyLinearVelocity
                rootPart.AssemblyLinearVelocity = Vector3.new(
                    velocity.X,
                    math.max(velocity.Y, finalJumpPower),
                    velocity.Z
                )
            end)
        end

        return result
    end

    local installedSlide
    installedSlide = function(self, ...)
        if not toggleValue("MovementSlideDuration", false) then
            return originalSlide(self, ...)
        end

        local requestedDuration = math.clamp(
            optionValue("MovementSlideDurationValue", 2),
            1,
            5
        )
        local startedAt = tick()
        local firstSegment = true

        while not State.Unloaded and toggleValue("MovementSlideDuration", false) do
            local elapsed = tick() - startedAt
            local remaining = requestedDuration - elapsed
            if remaining <= 0 then
                break
            end

            if not firstSegment then
                self._sliding_cooldown = 0
            end
            firstSegment = false

            local segmentStartedAt = tick()
            if remaining < 0.98 then
                task.delay(remaining, function()
                    if not State.Unloaded and self.IsSliding
                        and tick() - startedAt >= requestedDuration - 0.05 then
                        self:StopSliding()
                    end
                end)
            end

            originalSlide(self, ...)

            if tick() - segmentStartedAt < math.min(remaining, 0.65) then
                break
            end

            if not self:IsAlive() or tick() - startedAt >= requestedDuration then
                break
            end
        end
    end

    movement.Controller = controller
    movement.OriginalGetWalkSpeed = originalGetWalkSpeed
    movement.InstalledGetWalkSpeed = installedGetWalkSpeed
    movement.OriginalJump = originalJump
    movement.InstalledJump = installedJump
    movement.OriginalSlide = originalSlide
    movement.InstalledSlide = installedSlide

    controller._GetWalkSpeed = installedGetWalkSpeed
    controller.Jump = installedJump
    controller.Slide = installedSlide
    refreshMovementSpeed()
end

local function updateDirectionalSlide(enabled)
    if enabled == nil then
        enabled = toggleValue("MovementDirectionalSlide", false)
    end
    local controller = mechanicsController
    if State.Unloaded or not enabled
        or type(controller) ~= "table" or not controller.IsSliding then
        return
    end

    local fighter = controller.LocalFighter
    local entity = type(fighter) == "table" and fighter.Entity
    local rootPart = type(entity) == "table" and entity.RootPart
    local slideVelocity = controller._sliding_velocity
    if not rootPart or not rootPart.Parent or not slideVelocity or not slideVelocity.Parent
        or type(fighter.GetMoveVector) ~= "function" then
        return
    end

    local ok, moveVector = pcall(
        fighter.GetMoveVector,
        fighter,
        true,
        true,
        rootPart.CFrame.LookVector
    )
    if not ok or typeof(moveVector) ~= "Vector3" then
        return
    end

    local flatDirection = Vector3.new(moveVector.X, 0, moveVector.Z)
    if flatDirection.Magnitude <= 0.01 then
        return
    end

    local currentVelocity = slideVelocity.Velocity
    local horizontalVelocity = Vector3.new(currentVelocity.X, 0, currentVelocity.Z)
    local speed = horizontalVelocity.Magnitude
    if speed <= 0.01 then
        speed = controller:_GetWalkSpeed(true)
    end

    local direction = flatDirection.Unit
    slideVelocity.Velocity = direction * speed + Vector3.new(0, currentVelocity.Y, 0)
    rootPart.CFrame = CFrame.lookAt(
        rootPart.Position,
        rootPart.Position + direction
    )
end

local function stopFly()
    local movement = State.Movement
    local bodyVelocity = movement.FlyVelocity
    local bodyGyro = movement.FlyGyro
    local humanoid = movement.FlyHumanoid
    local originalPlatformStand = movement.FlyOriginalPlatformStand

    movement.FlyVelocity = nil
    movement.FlyGyro = nil
    movement.FlyCharacter = nil
    movement.FlyHumanoid = nil
    movement.FlyOriginalPlatformStand = nil

    if bodyVelocity then
        pcall(bodyVelocity.Destroy, bodyVelocity)
    end
    if bodyGyro then
        pcall(bodyGyro.Destroy, bodyGyro)
    end

    if humanoid and humanoid.Parent then
        pcall(function()
            humanoid.PlatformStand = originalPlatformStand == true
        end)
    end
end

local function updateFly(enabled)
    if enabled == nil then
        enabled = toggleValue("MovementFly", false)
    end
    if State.Unloaded or not enabled then
        if State.Movement.FlyVelocity or State.Movement.FlyCharacter then
            stopFly()
        end
        return
    end

    local controller = mechanicsController
    local fighter = type(controller) == "table" and controller.LocalFighter
    local entity = type(fighter) == "table" and fighter.Entity
    local character = LocalPlayer.Character
    local humanoid = type(entity) == "table" and entity.Humanoid
        or character and character:FindFirstChildOfClass("Humanoid")
    local rootPart = type(entity) == "table" and entity.RootPart
        or character and character:FindFirstChild("HumanoidRootPart")

    if not character or not humanoid or humanoid.Health <= 0
        or not rootPart or not rootPart.Parent then
        stopFly()
        return
    end

    local movement = State.Movement
    local bodyVelocity = movement.FlyVelocity
    local bodyGyro = movement.FlyGyro
    if movement.FlyCharacter ~= character
        or not bodyVelocity or bodyVelocity.Parent ~= rootPart
        or not bodyGyro or bodyGyro.Parent ~= rootPart then
        stopFly()

        if type(controller) == "table" and controller.IsSliding
            and type(controller.StopSliding) == "function" then
            pcall(controller.StopSliding, controller)
        end
        if type(entity) == "table" and type(entity.AirborneCancel) == "function" then
            pcall(entity.AirborneCancel, entity)
        end

        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Name = "RivalsFlyVelocity"
        bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bodyVelocity.Velocity = Vector3.zero
        bodyVelocity.Parent = rootPart

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.Name = "RivalsFlyGyro"
        bodyGyro.P = 9e4
        bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bodyGyro.CFrame = rootPart.CFrame
        bodyGyro.Parent = rootPart

        movement.FlyVelocity = bodyVelocity
        movement.FlyGyro = bodyGyro
        movement.FlyCharacter = character
        movement.FlyHumanoid = humanoid
        movement.FlyOriginalPlatformStand = humanoid.PlatformStand

        if not movement.FlyControlModule then
            local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
            local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
            movement.FlyControlModule = safeRequire(
                playerModule and playerModule:FindFirstChild("ControlModule")
            )
        end
    end

    humanoid.PlatformStand = true

    local camera = Workspace.CurrentCamera
    if not camera then
        bodyVelocity.Velocity = Vector3.zero
        return
    end

    bodyGyro.CFrame = camera.CFrame

    local speed = optionValue("MovementFlySpeed", 1) * 50
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local velocity = Vector3.zero

    if isMobile then
        local controlModule = movement.FlyControlModule
        local direction = Vector3.zero
        if type(controlModule) == "table" and type(controlModule.GetMoveVector) == "function" then
            local ok, result = pcall(controlModule.GetMoveVector, controlModule)
            if ok and typeof(result) == "Vector3" then
                direction = result
            end
        else
            direction = humanoid.MoveDirection
        end

        velocity = camera.CFrame.RightVector * direction.X * speed
            - camera.CFrame.LookVector * direction.Z * speed
    elseif not UserInputService:GetFocusedTextBox() then
        local forward = (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
            - (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
        local right = (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0)
            - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
        local vertical = (UserInputService:IsKeyDown(Enum.KeyCode.E) and 2 or 0)
            - (UserInputService:IsKeyDown(Enum.KeyCode.Q) and 2 or 0)

        if forward ~= 0 or right ~= 0 or vertical ~= 0 then
            velocity = (
                camera.CFrame.LookVector * forward
                + ((camera.CFrame * CFrame.new(
                    right,
                    (forward + vertical) * 0.2,
                    0
                )).Position - camera.CFrame.Position)
            ) * speed
        end
    end

    bodyVelocity.Velocity = velocity
end

local function installGameReferences()
    local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
    if State.Unloaded or not scripts then
        return false
    end
    local controllers = scripts:FindFirstChild("Controllers")
    local playerModules = scripts:FindFirstChild("Modules")
    if not controllers or not playerModules then
        return false
    end

    local resolved = safeRequire(controllers:FindFirstChild("SpectateController"))
    if type(resolved) == "table" then spectateController = resolved end
    resolved = safeRequire(controllers:FindFirstChild("CameraController"))
    if type(resolved) == "table" then cameraController = resolved end
    resolved = safeRequire(controllers:FindFirstChild("MechanicsController"))
    if type(resolved) == "table" then mechanicsController = resolved end
    resolved = safeRequire(controllers:FindFirstChild("FighterController"))
    if type(resolved) == "table" then fighterController = resolved end
    if type(mechanicsController) == "table" then
        installMovementHooks(mechanicsController)
    end

    local itemTypes = playerModules and playerModules:FindFirstChild("ItemTypes")
    resolved = safeRequire(itemTypes and itemTypes:FindFirstChild("Gun"))
    if type(resolved) == "table" then gunModule = resolved end

    local replicatedClasses = playerModules and playerModules:FindFirstChild("ClientReplicatedClasses")
    local clientFighterFolder = replicatedClasses and replicatedClasses:FindFirstChild("ClientFighter")
    local clientItemScript = clientFighterFolder and clientFighterFolder:FindFirstChild("ClientItem")
    resolved = safeRequire(clientItemScript)
    if type(resolved) == "table" then State.CosmeticUnlock.ClientItemModule = resolved end
    resolved = safeRequire(clientItemScript and clientItemScript:FindFirstChild("ClientViewModel"))
    if type(resolved) == "table" then State.CosmeticUnlock.ClientViewModelModule = resolved end

    local modules = ReplicatedStorage:FindFirstChild("Modules")
    resolved = safeRequire(modules and modules:FindFirstChild("CosmeticLibrary"))
    if type(resolved) == "table" then State.CosmeticUnlock.Library = resolved end
    resolved = safeRequire(controllers and controllers:FindFirstChild("PlayerDataController"))
    if type(resolved) == "table" then State.CosmeticUnlock.PlayerDataController = resolved end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local dataRemotes = remotes and remotes:FindFirstChild("Data")
    State.CosmeticUnlock.EquipCosmeticRemote = State.CosmeticUnlock.EquipCosmeticRemote
        or (dataRemotes and dataRemotes:FindFirstChild("EquipCosmetic"))
    State.CosmeticUnlock.EquipEmoteRemote = State.CosmeticUnlock.EquipEmoteRemote
        or (dataRemotes and dataRemotes:FindFirstChild("EquipEmote"))
    setCosmeticsUnlocked(toggleValue("UnlockCosmeticsLocal", false))

    local coreReady = type(spectateController) == "table"
        and type(cameraController) == "table"
        and type(mechanicsController) == "table"
        and type(fighterController) == "table"
        and type(gunModule) == "table"
    local cosmeticsReady = type(State.CosmeticUnlock.Library) == "table"
        and type(State.CosmeticUnlock.PlayerDataController) == "table"
        and type(State.CosmeticUnlock.ClientItemModule) == "table"
        and type(State.CosmeticUnlock.ClientViewModelModule) == "table"
        and State.CosmeticUnlock.EquipCosmeticRemote ~= nil
        and State.CosmeticUnlock.EquipEmoteRemote ~= nil
    State.GameReferencesReady = coreReady and cosmeticsReady
    return State.GameReferencesReady
end
task.spawn(function()
    local retryDelay = 0.15
    while not State.Unloaded and not State.GameReferencesReady do
        local ok, ready = pcall(installGameReferences)
        if ok and ready then
            break
        end
        task.wait(retryDelay)
        retryDelay = math.min(retryDelay * 1.5, 2)
    end
end)

local function setCameraShakeRemoved(enabled)
    if type(cameraController) ~= "table" then
        return
    end

    local cameraShake = State.CameraShake
    if enabled then
        if not cameraShake.Captured then
            cameraShake.Captured = true
            cameraShake.OriginalEnabled = rawget(cameraController, "_shake_enabled")
        end
        cameraController._shake_enabled = false
        cameraController.ShakeCFrame = CFrame.identity
    elseif cameraShake.Captured then
        cameraController._shake_enabled = cameraShake.OriginalEnabled
        cameraController.ShakeCFrame = CFrame.identity
        cameraShake.Captured = false
        cameraShake.OriginalEnabled = nil
    end
end

local function restoreCameraFOV()
    local fovState = State.CameraFOV
    if not fovState.Captured then
        return
    end

    local controller = fovState.Controller
    if type(controller) == "table" and type(fovState.OriginalBaseFOV) == "number" then
        controller._base_fov = fovState.OriginalBaseFOV
        local spring = rawget(controller, "_fov_gameplay_spring")
        if type(spring) == "table" then
            spring.Target = fovState.OriginalBaseFOV
        end
    end

    fovState.Captured = false
    fovState.Controller = nil
    fovState.OriginalBaseFOV = nil
end

local function updateCameraFOV(enabled)
    if enabled == nil then
        enabled = toggleValue("CustomCameraFOV", false)
    end
    if State.Unloaded or not enabled then
        restoreCameraFOV()
        return
    end

    local controller = cameraController
    if type(controller) ~= "table" then
        return
    end

    local fovState = State.CameraFOV
    if fovState.Captured and fovState.Controller ~= controller then
        restoreCameraFOV()
    end
    if not fovState.Captured then
        fovState.Captured = true
        fovState.Controller = controller
        fovState.OriginalBaseFOV = rawget(controller, "_base_fov") or 80
    end

    local value = optionValue("CustomCameraFOVValue", 80)
    if rawget(controller, "_base_fov") ~= value then
        controller._base_fov = value
    end
end

local function isSameTeam(player)
    if not player or player == LocalPlayer then
        return player == LocalPlayer
    end

    local myTeamId = LocalPlayer:GetAttribute("TeamID")
    local theirTeamId = player:GetAttribute("TeamID")
    if myTeamId ~= nil and theirTeamId ~= nil then
        return myTeamId == theirTeamId
    end
    return LocalPlayer.Team ~= nil and player.Team ~= nil and LocalPlayer.Team == player.Team
end

local function passesTeamCheck(player)
    if not player or player == LocalPlayer then
        return false
    end

    if not toggleValue("TeamCheck", true) then
        return true
    end

    return not isSameTeam(player)
end

local function isSilentTargetPlayer(player)
    if not passesTeamCheck(player) then
        return false
    end

    local myEnvironmentId = LocalPlayer:GetAttribute("EnvironmentID")
    local theirEnvironmentId = player:GetAttribute("EnvironmentID")
    return myEnvironmentId == nil or theirEnvironmentId == nil or theirEnvironmentId == myEnvironmentId
end

local function isESPTargetPlayer(player)
    if not player or player == LocalPlayer then
        return false
    end
    return not toggleValue("ESP_IgnoreTeam", false) or not isSameTeam(player)
end

local function registerDummy(instance)
    local model = instance:IsA("Model") and instance or instance:FindFirstAncestorOfClass("Model")
    if model and model:FindFirstChildOfClass("Humanoid") then
        State.Dummies[model] = true
    end
end

local function indexDummyFolder(folder)
    table.clear(State.Dummies)
    registerDummy(folder)
    for _, instance in ipairs(folder:GetDescendants()) do
        registerDummy(instance)
    end
    track(folder.DescendantAdded:Connect(registerDummy))
    track(folder.DescendantRemoving:Connect(function(instance)
        local model = instance:IsA("Model") and instance or instance:FindFirstAncestorOfClass("Model")
        if model and (instance:IsA("Humanoid") or instance == model) then
            State.Dummies[model] = nil
        end
    end))
end

local shootingRangeFolder = Workspace:FindFirstChild("ShootingRangeEntities")
if shootingRangeFolder then
    indexDummyFolder(shootingRangeFolder)
end
track(Workspace.ChildAdded:Connect(function(child)
    if child.Name == "ShootingRangeEntities" then
        shootingRangeFolder = child
        indexDummyFolder(child)
    end
end))

local aimPartNames = {
    Head = { "HitboxHead", "PhysicalHitboxHead", "HitboxHeadSmall", "Head", "HumanoidRootPart" },
    UpperTorso = { "HitboxBody", "HitboxBodySmall", "UpperTorso", "HumanoidRootPart" },
    HumanoidRootPart = { "HitboxBody", "HumanoidRootPart", "UpperTorso" },
    LowerTorso = { "HitboxBody", "HitboxBodySmall", "LowerTorso", "HumanoidRootPart" },
}
local randomAimParts = { "Head", "UpperTorso", "HumanoidRootPart", "LowerTorso" }

local function resolveAimPartByName(character, aimPart)
    local names = character and aimPartNames[aimPart]
    if not names then
        return nil
    end
    for _, name in ipairs(names) do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            return part
        end
    end
    return nil
end

local function resolveAimPart(character)
    local selected = optionValue("AimPart", "Head")
    if selected == "Random" then
        selected = "HumanoidRootPart"
    end
    return resolveAimPartByName(character, selected)
end

local function resolveShotTarget()
    local silent = State.SilentAim
    if optionValue("AimPart", "Head") ~= "Random" then
        return silent.TargetPart
    end

    local first = math.random(1, #randomAimParts)
    for offset = 0, #randomAimParts - 1 do
        local index = (first + offset - 1) % #randomAimParts + 1
        local part = resolveAimPartByName(silent.TargetModel, randomAimParts[index])
        if part then
            return part
        end
    end
    return silent.TargetPart
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true
local raycastIgnore = table.create(2)

local function canSee(currentCamera, targetPart, targetModel)
    raycastIgnore[1] = LocalPlayer.Character
    raycastIgnore[2] = currentCamera
    raycastParams.FilterDescendantsInstances = raycastIgnore
    local origin = currentCamera.CFrame.Position
    local result = Workspace:Raycast(origin, targetPart.Position - origin, raycastParams)
    return result == nil or result.Instance == targetPart or result.Instance:IsDescendantOf(targetModel)
end

local function scoreTarget(currentCamera, center, radiusSquared, character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return nil
    end

    local part = resolveAimPart(character)
    if not part then
        return nil
    end

    local point, onScreen = currentCamera:WorldToViewportPoint(part.Position)
    if not onScreen or point.Z <= 0 then
        return nil
    end

    local offsetX = point.X - center.X
    local offsetY = point.Y - center.Y
    local distanceSquared = offsetX * offsetX + offsetY * offsetY
    if distanceSquared > radiusSquared then
        return nil
    end
    if toggleValue("Wallcheck", true) and not canSee(currentCamera, part, character) then
        return nil
    end
    return part, distanceSquared
end

local function clearSilentTarget()
    local silent = State.SilentAim
    silent.TargetPart = nil
    silent.TargetModel = nil
    silent.TargetPlayer = nil
end

local function rageDeflecting(player)
    if not player then return false end
    local controller = fighterController
    if type(controller) ~= "table" or type(controller.GetFighter) ~= "function" then return false end
    local ok, fighter = pcall(controller.GetFighter, controller, player)
    local item = ok and type(fighter) == "table" and fighter.EquippedItem
    if type(item) ~= "table" then return false end
    local view = item.ViewModel
    local name = item.Name or (view and view.Name)
    return name == "Katana" and type(item._attack_cooldown) == "number"
        and item._attack_cooldown > tick()
end

local function refreshRageTarget(currentCamera)
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local selectedPart, selectedModel, selectedPlayer
    local best = 500
    if not root then clearSilentTarget(); return end
    local function consider(model, player)
        if not model or model == character or not model:IsDescendantOf(Workspace) then return end
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local head = model:FindFirstChild("Head")
        local targetRoot = model:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or not head or not head:IsA("BasePart")
            or not targetRoot or not targetRoot:IsA("BasePart") then return end
        local distance = (root.Position - targetRoot.Position).Magnitude
        if distance < best then
            best, selectedPart, selectedModel, selectedPlayer = distance, head, model, player
        end
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if isSilentTargetPlayer(player) then consider(player.Character, player) end
    end
    for dummy in pairs(State.Dummies) do
        if dummy.Parent then consider(dummy, nil) else State.Dummies[dummy] = nil end
    end
    local silent = State.SilentAim
    silent.TargetPart, silent.TargetModel, silent.TargetPlayer = selectedPart, selectedModel, selectedPlayer
end

local function refreshSilentTarget(currentCamera, center)
    if not currentCamera then
        clearSilentTarget()
        return
    end

    if toggleValue("Ragebot", false) then
        refreshRageTarget(currentCamera)
        return
    end
    local silent = State.SilentAim
    local radius = optionValue("FOV_Radius", 150)
    local bestDistanceSquared = radius * radius
    local currentModel = silent.TargetModel
    local currentPlayer = silent.TargetPlayer
    local currentEligible = (
        currentPlayer ~= nil
        and isSilentTargetPlayer(currentPlayer)
        and currentPlayer.Character == currentModel
    ) or (
        currentPlayer == nil
        and currentModel ~= nil
        and State.Dummies[currentModel] == true
    )

    if currentEligible and currentModel.Parent then
        local part = scoreTarget(currentCamera, center, bestDistanceSquared, currentModel)
        if part then
            silent.TargetPart = part
            return
        end
    end

    clearSilentTarget()

    for _, player in ipairs(Players:GetPlayers()) do
        if isSilentTargetPlayer(player) then
            local part, distanceSquared = scoreTarget(
                currentCamera,
                center,
                bestDistanceSquared,
                player.Character
            )
            if part then
                bestDistanceSquared = distanceSquared
                silent.TargetPart = part
                silent.TargetModel = player.Character
                silent.TargetPlayer = player
            end
        end
    end

    for dummy in pairs(State.Dummies) do
        if dummy.Parent then
            local part, distanceSquared = scoreTarget(currentCamera, center, bestDistanceSquared, dummy)
            if part then
                bestDistanceSquared = distanceSquared
                silent.TargetPart = part
                silent.TargetModel = dummy
                silent.TargetPlayer = nil
            end
        else
            State.Dummies[dummy] = nil
        end
    end
end

local function targetIsValid()
    local silent = State.SilentAim
    local part = silent.TargetPart
    local model = silent.TargetModel
    if typeof(part) ~= "Instance" or not part:IsA("BasePart") or not part.Parent
        or typeof(model) ~= "Instance" or not part:IsDescendantOf(model) then
        return false
    end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return false
    end
    return silent.TargetPlayer == nil or isSilentTargetPlayer(silent.TargetPlayer)
end

local function redirectCameraData(cameraData)
    if not targetIsValid() then
        return nil
    end
    if not toggleValue("Ragebot", false) and math.random(1, 100) > optionValue("HitChance", 100) then
        return nil
    end

    local target = resolveShotTarget()
    if not target then
        return nil
    end
    local aimData = cameraData[CAMERA_AIM_KEY]
    local offsetData = cameraData[CAMERA_OFFSET_KEY]
    local aimCFrame = decodeCameraCFrame(aimData)
    if not aimCFrame then
        return nil
    end

    local origin = (toggleValue("Wallbang", false) or toggleValue("Ragebot", false))
        and (target.Position - Vector3.new(0, 2, 0))
        or aimCFrame.Position
    local redirectedAim = CFrame.lookAt(origin, target.Position)
    cameraData[CAMERA_AIM_KEY] = type(aimData) == "table"
        and encodeCameraCFrame(redirectedAim)
        or redirectedAim
    cameraData[CAMERA_HIT_KEY] = target
    cameraData[CAMERA_OFFSET_KEY] = type(offsetData) == "table"
        and encodeCameraCFrame(CFrame.identity)
        or CFrame.identity
    return target
end

local function isCameraData(value)
    return type(value) == "table"
        and rawget(value, CFRAME_X_KEY) ~= nil
        and rawget(value, CAMERA_AIM_KEY) ~= nil
end

local function redirectLocalTracerData(tracerData, target)
    if typeof(target) ~= "Instance" or not target:IsA("BasePart")
        or not target.Parent or type(tracerData) ~= "table" then
        return
    end

    local raycastResults = tracerData.RaycastResults
    if type(raycastResults) ~= "table" then
        return
    end

    for _, result in pairs(raycastResults) do
        if type(result) == "table" and typeof(result.Position) == "Vector3" then
            result.Position = target.Position
            result.Instance = target
        end
    end
end

local function restoreSilentItem()
    local silent = State.SilentAim
    local item = silent.ActiveItem
    if type(item) == "table" and rawget(item, "_Tracers") == silent.InstalledTracer then
        item._Tracers = silent.OriginalTracerRaw
    end
    silent.ActiveItem = nil
    silent.OriginalTracerRaw = nil
    silent.InstalledTracer = nil
end

local function restoreGunStartShooting()
    local silent = State.SilentAim
    local module = silent.GunModule
    if type(module) == "table"
        and rawget(module, "StartShooting") == silent.InstalledStartShooting then
        module.StartShooting = silent.OriginalStartShooting
    end
    silent.GunModule = nil
    silent.OriginalStartShooting = nil
    silent.InstalledStartShooting = nil
end

local function packResults(...)
    return { n = select("#", ...), ... }
end

local function installGunStartShooting()
    local silent = State.SilentAim
    if type(gunModule) ~= "table" or type(gunModule.StartShooting) ~= "function" then
        return false
    end
    if silent.GunModule == gunModule
        and rawget(gunModule, "StartShooting") == silent.InstalledStartShooting then
        return true
    end

    restoreGunStartShooting()
    local original = gunModule.StartShooting
    local function startShooting(item, ...)
        local results = packResults(original(item, ...))
        local redirectEnabled = not State.Unloaded
            and (toggleValue("Wallbang", false) or toggleValue("Ragebot", false))
        local cameraData = results[3]

        if redirectEnabled and type(item) == "table"
            and type(item.ClientFighter) == "table"
            and item.ClientFighter.IsLocalPlayer
            and isCameraData(cameraData) then
            pcall(redirectCameraData, cameraData)
        end

        return unpack(results, 1, results.n)
    end

    silent.GunModule = gunModule
    silent.OriginalStartShooting = original
    silent.InstalledStartShooting = startShooting
    gunModule.StartShooting = startShooting
    return true
end

local function bindSilentItem(item)
    local silent = State.SilentAim
    if type(item) == "table" and silent.ActiveItem == item
        and (silent.InstalledTracer == nil or rawget(item, "_Tracers") == silent.InstalledTracer) then
        return
    end

    restoreSilentItem()
    if type(item) ~= "table" or type(item.Info) ~= "table" or item.Info.MaxAmmo == nil then
        return
    end

    local originalTracerRaw = rawget(item, "_Tracers")
    local resolvedTracer = item._Tracers

    local tracerCallback
    if type(resolvedTracer) == "function" then
        tracerCallback = function(self, tracerData, ...)
            if not State.Unloaded and (toggleValue("Wallbang", false) or toggleValue("Ragebot", false)) then
                local target = targetIsValid() and resolveShotTarget() or nil
                pcall(redirectLocalTracerData, tracerData, target)
            end
            return resolvedTracer(self, tracerData, ...)
        end
    end

    silent.ActiveItem = item
    silent.NextTargetUpdate = 0
    silent.OriginalTracerRaw = originalTracerRaw
    silent.InstalledTracer = tracerCallback
    if tracerCallback then
        item._Tracers = tracerCallback
    end

end

local GUN_INFO_FIELDS = {
    "ShootSpread",
    "QuickShotSpread",
    "ShootSpreadPerVelocityUnit",
    "ShootSpreadPerVelocityLimit",
    "ShootCooldown",
    "BurstCooldown",
    "QuickShotCooldown",
}

local function restoreGunMods()
    local gunMods = State.GunMods
    local item = gunMods.ActiveItem
    if type(item) ~= "table" then
        return
    end
    local info = type(item) == "table" and item.Info

    if type(info) == "table" and type(gunMods.OriginalInfo) == "table" then
        for field, value in pairs(gunMods.OriginalInfo) do
            info[field] = value
        end
    end

    if type(item) == "table" and rawget(item, "_Recoil") == gunMods.InstalledRecoil then
        item._Recoil = gunMods.OriginalRecoilRaw
    end

    gunMods.ActiveItem = nil
    gunMods.Signature = nil
    gunMods.OriginalInfo = nil
    gunMods.OriginalRecoilRaw = nil
    gunMods.InstalledRecoil = nil
end

local function updateGunMods(item)
    local noSpread = toggleValue("GunMod_NoSpread", false)
    local noRecoil = toggleValue("GunMod_NoRecoil", false)
    local rapidFire = toggleValue("GunMod_RapidFire", false)
    local signature = (noSpread and 1 or 0) + (noRecoil and 2 or 0) + (rapidFire and 4 or 0)

    if not noSpread and not noRecoil and not rapidFire then
        restoreGunMods()
        return
    end
    if type(item) ~= "table" or type(item.Info) ~= "table" or item.Info.MaxAmmo == nil then
        restoreGunMods()
        return
    end

    local gunMods = State.GunMods
    if gunMods.ActiveItem == item and gunMods.Signature == signature then
        return
    end

    restoreGunMods()

    local info = item.Info
    local originalInfo = {}
    for _, field in ipairs(GUN_INFO_FIELDS) do
        if type(info[field]) == "number" then
            originalInfo[field] = info[field]
        end
    end

    gunMods.ActiveItem = item
    gunMods.Signature = signature
    gunMods.OriginalInfo = originalInfo
    gunMods.OriginalRecoilRaw = rawget(item, "_Recoil")

    if noSpread then
        for _, field in ipairs({
            "ShootSpread",
            "QuickShotSpread",
            "ShootSpreadPerVelocityUnit",
            "ShootSpreadPerVelocityLimit",
        }) do
            if originalInfo[field] ~= nil then
                info[field] = 0
            end
        end
    end

    if rapidFire then
        for _, field in ipairs({ "ShootCooldown", "BurstCooldown", "QuickShotCooldown" }) do
            local original = originalInfo[field]
            if original ~= nil then
                info[field] = original > 0 and math.max(original / 3, 0.01) or 0
            end
        end
    end

    if noRecoil and type(item._Recoil) == "function" then
        local recoilOverride = function()
        end
        gunMods.InstalledRecoil = recoilOverride
        item._Recoil = recoilOverride
    end
end

local function restoreMeleeMod()
    local meleeMod = State.MeleeMod
    local item = meleeMod.ActiveItem
    if type(item) ~= "table" then
        return
    end

    local info = item.Info
    if type(info) == "table" and type(meleeMod.OriginalInfo) == "table" then
        for field, value in pairs(meleeMod.OriginalInfo) do
            info[field] = value
        end
    end

    meleeMod.ActiveItem = nil
    meleeMod.OriginalInfo = nil
end

local function updateMeleeMod(item)
    if not toggleValue("MeleeMod_Fast", false) then
        restoreMeleeMod()
        return
    end
    if type(item) ~= "table" or type(item.Info) ~= "table"
        or type(item.Info.AttackCooldown) ~= "number" then
        restoreMeleeMod()
        return
    end

    local meleeMod = State.MeleeMod
    if meleeMod.ActiveItem == item then
        return
    end

    restoreMeleeMod()

    local info = item.Info
    local originalInfo = {
        AttackCooldown = info.AttackCooldown,
    }
    if type(info.BurstCooldown) == "number" then
        originalInfo.BurstCooldown = info.BurstCooldown
    end

    meleeMod.ActiveItem = item
    meleeMod.OriginalInfo = originalInfo
    info.AttackCooldown = math.max(originalInfo.AttackCooldown / 3, 0.01)
    if originalInfo.BurstCooldown ~= nil then
        info.BurstCooldown = originalInfo.BurstCooldown > 0
            and math.max(originalInfo.BurstCooldown / 3, 0.01)
            or 0
    end
end

local function updateCameraAimbot(currentCamera, deltaTime)
    if not toggleValue("CameraAimbot", false) or not currentCamera or not targetIsValid() then
        return
    end

    local controller = cameraController
    if type(controller) ~= "table" or type(controller.MimicRotation) ~= "function" then
        return
    end

    local targetPart = State.SilentAim.TargetPart
    local cameraPosition = currentCamera.CFrame.Position
    local direction = targetPart.Position - cameraPosition
    if direction.Magnitude <= 0.001 then
        return
    end

    local targetRotation = CFrame.lookAt(cameraPosition, targetPart.Position).Rotation
    local smoothness = math.max(optionValue("CameraAimbotSmoothness", 6), 1)
    local alpha = smoothness <= 1
        and 1
        or 1 - math.exp(-30 * math.clamp(deltaTime or 0, 0, 0.1) / smoothness)
    local smoothedRotation = currentCamera.CFrame.Rotation:Lerp(targetRotation, alpha)
    pcall(controller.MimicRotation, controller, smoothedRotation)
end

local fovCircle = draw("Circle")
fovCircle.Thickness = 1.5
fovCircle.NumSides = 64
fovCircle.Filled = false
fovCircle.Transparency = 0.8
fovCircle.Visible = false

track(RunService.RenderStepped:Connect(function(deltaTime)
    if State.Unloaded then
        return
    end

    local showFOV = toggleValue("FOV_Show", false)
    local aimRedirectEnabled = toggleValue("Wallbang", false) or toggleValue("Ragebot", false)
    local cameraAimbotEnabled = toggleValue("CameraAimbot", false)
    if not aimRedirectEnabled and not cameraAimbotEnabled then
        if State.AimWasEnabled then
            clearSilentTarget()
            restoreSilentItem()
            restoreGunStartShooting()
            State.AimWasEnabled = false
        end
        if not showFOV then
            fovCircle.Visible = false
            return
        end
    end

    local currentCamera = camera()
    local center, drawingPoint = aimCenter(currentCamera)
    if showFOV then
        fovCircle.Position = drawingPoint
        fovCircle.Radius = optionValue("FOV_Radius", 150)
        fovCircle.Color = optionValue("FOV_Color", Color3.fromRGB(0, 255, 200))
    end
    fovCircle.Visible = showFOV

    if not aimRedirectEnabled and not cameraAimbotEnabled then
        return
    end
    State.AimWasEnabled = true

    local now = os.clock()
    if aimRedirectEnabled then
        if now >= State.NextGunHookCheck then
            State.NextGunHookCheck = now + 1
            installGunStartShooting()
        end
        if now >= State.NextSilentItemUpdate then
            State.NextSilentItemUpdate = now + 0.1
            local fighter = getLocalFighter()
            bindSilentItem(type(fighter) == "table" and fighter.EquippedItem or nil)
        end
    else
        if State.SilentAim.ActiveItem or State.SilentAim.GunModule then
            restoreSilentItem()
            restoreGunStartShooting()
        end
    end

    if now >= State.SilentAim.NextTargetUpdate then
        State.SilentAim.NextTargetUpdate = now + TARGET_UPDATE_INTERVAL
        refreshSilentTarget(currentCamera, center)
    end
    if cameraAimbotEnabled then
        updateCameraAimbot(currentCamera, deltaTime)
    end
end))

local RAGE_RESTORE_STEP = "__RIVALS_RAGE_RESTORE"
local function restoreRagePosition()
    local rage = State.Ragebot
    RunService:UnbindFromRenderStep(RAGE_RESTORE_STEP)
    local saved = rage.Restore
    rage.Restore = nil
    if saved and saved.Root.Parent then
        saved.Root.CFrame = saved.CFrame
        saved.Root.Velocity = saved.Velocity
        saved.Root.RotVelocity = saved.RotVelocity
    end
end

local function updateRagebot(now)
    local rage = State.Ragebot
    if not toggleValue("Ragebot", false) or State.Unloaded then
        restoreRagePosition()
        rage.NextShot = 0
        return
    end
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then restoreRagePosition(); return end
    restoreRagePosition()
    refreshRageTarget(camera())
    local silent = State.SilentAim
    local targetRoot = silent.TargetModel and silent.TargetModel:FindFirstChild("HumanoidRootPart")
    local targetHead = silent.TargetPart
    if not targetRoot or not targetHead then return end
    local knife = false
    local viewModels = Workspace:FindFirstChild("ViewModels")
    if silent.TargetPlayer and viewModels then
        for _, model in ipairs(viewModels:GetChildren()) do
            if model:IsA("Model") and string.find(model.Name, silent.TargetPlayer.Name, 1, true)
                and string.find(model.Name, "Knife", 1, true) then knife = true; break end
        end
    end
    local offset = knife and CFrame.new(0, 6, 0) or CFrame.new(0, 1, 2)
    local position = (targetRoot.CFrame * offset).Position
    local aim = CFrame.lookAt(position, targetHead.Position)
    rage.Restore = {Root=root, CFrame=root.CFrame, Velocity=root.Velocity, RotVelocity=root.RotVelocity}
    root.CFrame = aim
    RunService:BindToRenderStep(RAGE_RESTORE_STEP, 101, restoreRagePosition)

    if now < rage.NextShot or rageDeflecting(silent.TargetPlayer) then return end
    local fighter = getLocalFighter()
    if type(fighter) ~= "table" or fighter.IsLocalPlayer ~= true then return end
    local item = fighter.EquippedItem
    if type(item) ~= "table" or type(item.Get) ~= "function" then return end
    if not rage.UseItem or rage.StartAction == nil then
        if now < rage.NextReferences then return end
        rage.NextReferences = now + 2
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local replication = remotes and remotes:FindFirstChild("Replication")
        local remoteFighter = replication and replication:FindFirstChild("Fighter")
        local remote = remoteFighter and remoteFighter:FindFirstChild("UseItem")
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local enumLibrary = safeRequire(modules and modules:FindFirstChild("EnumLibrary"))
        if remote and remote:IsA("RemoteEvent") and type(enumLibrary) == "table"
            and type(enumLibrary.ToEnum) == "function" then
            rage.UseItem = remote
            rage.StartAction = enumLibrary:ToEnum("StartShooting")
        end
    end
    if not rage.UseItem or rage.StartAction == nil then return end
    local objectID = item:Get("ObjectID")
    if objectID == nil then return end
    rage.NextShot = now + 0.0005
    local aimedPosition = targetHead.Position + Vector3.new(
        (math.random() - 0.5) * 0.1,
        (math.random() - 0.5) * 0.1,
        (math.random() - 0.5) * 0.1)
    local headOffset = targetHead.CFrame:ToObjectSpace(CFrame.new(aimedPosition))
    local shot = {
        [CFRAME_X_KEY] = encodeCameraCFrame(aim),
        [CAMERA_AIM_KEY] = encodeCameraCFrame(targetHead.CFrame),
        [CAMERA_HIT_KEY] = targetHead,
        [CAMERA_OFFSET_KEY] = encodeCameraCFrame(headOffset),
    }
    local ok, err = pcall(rage.UseItem.FireServer, rage.UseItem, objectID, rage.StartAction,
        {[CAMERA_AIM_KEY] = shot}, nil)
    rage.LastError = not ok and tostring(err) or nil
    if ok then rage.Shots += 1 end
end

track(RunService.Heartbeat:Connect(function()
    if State.Unloaded then
        return
    end

    local now = os.clock()
    local rageOK, rageError = pcall(updateRagebot, now)
    if not rageOK then
        State.Ragebot.LastError = tostring(rageError)
        State.Ragebot.NextShot = now + 0.5
    end
    if now < State.NextEquipmentUpdate then
        return
    end
    State.NextEquipmentUpdate = now + 0.1

    local fighter = getLocalFighter()
    local equippedItem = type(fighter) == "table" and fighter.EquippedItem or nil
    updateGunMods(equippedItem)
    updateMeleeMod(equippedItem)
    local cosmetics = State.CosmeticUnlock
    if cosmetics.Installed and type(equippedItem) == "table" and equippedItem.IsEquipped
        and type(equippedItem.ViewModel) == "table" and cosmetics.Equipped[equippedItem.Name]
        and (cosmetics.AppliedItem ~= equippedItem or cosmetics.AppliedViewModel ~= equippedItem.ViewModel)
        and now >= (cosmetics.NextMatchRefresh or 0) then
        cosmetics.NextMatchRefresh = now + 1
        refreshEquippedCosmeticViewModel(equippedItem)
    end
    if toggleValue("RemoveCameraShake", false) then
        setCameraShakeRemoved(true)
    end
end))

local BOX_CORNERS = {
    Vector3.new(-1, -1, -1), Vector3.new(1, -1, -1),
    Vector3.new(1, 1, -1), Vector3.new(-1, 1, -1),
    Vector3.new(-1, -1, 1), Vector3.new(1, -1, 1),
    Vector3.new(1, 1, 1), Vector3.new(-1, 1, 1),
}
local BOX_EDGES = {
    { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
    { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
    { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}
local SKELETON_EDGES = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" }, { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" }, { "LowerTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local BODY_PART_NAMES = {
    "Head", "UpperTorso", "LowerTorso",
    "LeftUpperArm", "LeftLowerArm", "LeftHand",
    "RightUpperArm", "RightLowerArm", "RightHand",
    "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
    "RightUpperLeg", "RightLowerLeg", "RightFoot",
}

local function newLine(thickness, transparency)
    local line = draw("Line")
    line.Thickness = thickness or 1.5
    line.Transparency = transparency or 0.9
    line.Visible = false
    return line
end

local function newText(size, centered)
    local label = draw("Text")
    label.Size = size or 13
    label.Center = centered ~= false
    label.Outline = true
    label.Visible = false
    return label
end

local function setDrawingVisible(objects, visible)
    if not objects then
        return
    end
    for _, object in ipairs(objects) do
        object.Visible = visible
    end
end

local function ensureLines(entry, key, count, thickness)
    local lines = entry[key]
    if lines then
        return lines
    end
    lines = table.create(count)
    entry[key] = lines
    for index = 1, count do
        local line = newLine(thickness, 0.9)
        lines[index] = line
        entry.Drawings[#entry.Drawings + 1] = line
    end
    return lines
end

local function getEquippedWeaponName(player)
    local controller = fighterController
    if type(controller) ~= "table" or type(controller.GetFighter) ~= "function" then
        return nil
    end

    local ok, fighter = pcall(controller.GetFighter, controller, player)
    local item = ok and type(fighter) == "table" and fighter.EquippedItem or nil
    local name = type(item) == "table" and item.Name or nil
    return type(name) == "string" and name ~= "" and name or nil
end

local function createESP(player)
    if player == LocalPlayer or State.ESP[player] then
        return
    end

    local box = draw("Square")
    box.Filled = false
    box.Thickness = 1.5
    box.Transparency = 0.9
    box.Visible = false

    local tracer = newLine(1.5, 0.8)
    local name = newText(14, true)
    local weapon = newText(13, true)
    local distance = newText(13, true)
    local healthBack = newLine(4, 0.85)
    local healthBar = newLine(2, 1)
    local healthText = newText(12, false)
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP"
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Enabled = false
    highlight.Parent = Workspace

    State.ESP[player] = {
        Box = box,
        Tracer = tracer,
        Name = name,
        Weapon = weapon,
        Distance = distance,
        HealthBack = healthBack,
        HealthBar = healthBar,
        HealthText = healthText,
        Highlight = highlight,
        Character = nil,
        Humanoid = nil,
        Root = nil,
        BodyParts = {},
        BodyPartMap = {},
        NextBodyCacheCheck = 0,
        IsVisible = false,
        NextVisibilityCheck = 0,
        NextWeaponCheck = 0,
        WeaponName = nil,
        Drawings = { box, tracer, name, weapon, distance, healthBack, healthBar, healthText },
    }
end

local function hideESPDrawings(entry)
    for _, object in ipairs(entry.Drawings) do
        object.Visible = false
    end
end

local function hideESP(entry)
    hideESPDrawings(entry)
    entry.Highlight.Enabled = false
    entry.Highlight.Adornee = nil
end

local function removeESP(player)
    local entry = State.ESP[player]
    if not entry then
        return
    end
    for _, object in ipairs(entry.Drawings) do
        removeDrawing(object)
    end
    pcall(entry.Highlight.Destroy, entry.Highlight)
    State.ESP[player] = nil
end

local function updateCharacterCache(entry, character, force)
    if not force and entry.Character == character then
        return
    end
    entry.Character = character
    entry.Humanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
    entry.Root = character and character:FindFirstChild("HumanoidRootPart") or nil
    table.clear(entry.BodyParts)
    table.clear(entry.BodyPartMap)
    if not character then
        return
    end
    for _, name in ipairs(BODY_PART_NAMES) do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            entry.BodyParts[#entry.BodyParts + 1] = part
            entry.BodyPartMap[name] = part
        end
    end
end

local function getRootDistance(myRoot, targetRoot)
    if not myRoot or not targetRoot then
        return math.huge
    end

    local myPosition = myRoot.Position
    local targetPosition = targetRoot.Position
    if typeof(myPosition) ~= "Vector3" or typeof(targetPosition) ~= "Vector3" then
        return math.huge
    end

    return (myPosition - targetPosition).Magnitude
end

local function getCharacterBounds(bodyParts, root)
    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    local count = 0

    for _, part in ipairs(bodyParts) do
        if part.Parent then
            local localPosition = root.CFrame:PointToObjectSpace(part.Position)
            local halfSize = part.Size * 0.5
            minX = math.min(minX, localPosition.X - halfSize.X)
            minY = math.min(minY, localPosition.Y - halfSize.Y)
            minZ = math.min(minZ, localPosition.Z - halfSize.Z)
            maxX = math.max(maxX, localPosition.X + halfSize.X)
            maxY = math.max(maxY, localPosition.Y + halfSize.Y)
            maxZ = math.max(maxZ, localPosition.Z + halfSize.Z)
            count = count + 1
        end
    end

    if count == 0 then
        return root.CFrame, Vector3.new(4, 6, 2.5)
    end

    local center = Vector3.new(
        (minX + maxX) * 0.5,
        (minY + maxY) * 0.5,
        (minZ + maxZ) * 0.5
    )
    local size = Vector3.new(
        math.max(maxX - minX, 1),
        math.max(maxY - minY, 1),
        math.max(maxZ - minZ, 1)
    )
    return root.CFrame * CFrame.new(center), size
end

local function projectCharacterBox(currentCamera, bodyParts, root)
    local boxCFrame, size = getCharacterBounds(bodyParts, root)
    local halfSize = size * 0.5
    local points = table.create(8)
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge

    for index, sign in ipairs(BOX_CORNERS) do
        local world = boxCFrame:PointToWorldSpace(Vector3.new(
            halfSize.X * sign.X,
            halfSize.Y * sign.Y,
            halfSize.Z * sign.Z
        ))
        local projected = currentCamera:WorldToViewportPoint(world)
        if projected.Z <= 0 then
            return nil
        end
        local point = Vector2.new(projected.X, projected.Y)
        points[index] = point
        minX = math.min(minX, point.X)
        minY = math.min(minY, point.Y)
        maxX = math.max(maxX, point.X)
        maxY = math.max(maxY, point.Y)
    end

    local viewport = currentCamera.ViewportSize
    if maxX < 0 or maxY < 0 or minX > viewport.X or minY > viewport.Y then
        return nil
    end
    return points, minX, minY, maxX, maxY
end

local function renderCornerBox(entry, minX, minY, maxX, maxY, color)
    local lines = ensureLines(entry, "Corners", 8, 1.5)
    local length = math.max(4, math.min(maxX - minX, maxY - minY) * 0.24)
    local segments = {
        { minX, minY, minX + length, minY }, { minX, minY, minX, minY + length },
        { maxX, minY, maxX - length, minY }, { maxX, minY, maxX, minY + length },
        { minX, maxY, minX + length, maxY }, { minX, maxY, minX, maxY - length },
        { maxX, maxY, maxX - length, maxY }, { maxX, maxY, maxX, maxY - length },
    }
    for index, segment in ipairs(segments) do
        local line = lines[index]
        line.From = Vector2.new(segment[1], segment[2])
        line.To = Vector2.new(segment[3], segment[4])
        line.Color = color
        line.Visible = true
    end
end

local function render3DBox(entry, points, color)
    local lines = ensureLines(entry, "Box3D", #BOX_EDGES, 1.5)
    for index, edge in ipairs(BOX_EDGES) do
        local line = lines[index]
        line.From = points[edge[1]]
        line.To = points[edge[2]]
        line.Color = color
        line.Visible = true
    end
end

local function renderSkeleton(entry, currentCamera, bodyPartMap, color)
    local lines = ensureLines(entry, "Skeleton", #SKELETON_EDGES, 1.5)
    for index, edge in ipairs(SKELETON_EDGES) do
        local first = bodyPartMap[edge[1]]
        local second = bodyPartMap[edge[2]]
        local line = lines[index]
        if first and second and first:IsA("BasePart") and second:IsA("BasePart") then
            local a = currentCamera:WorldToViewportPoint(first.Position)
            local b = currentCamera:WorldToViewportPoint(second.Position)
            if a.Z > 0 and b.Z > 0 then
                line.From = Vector2.new(a.X, a.Y)
                line.To = Vector2.new(b.X, b.Y)
                line.Color = color
                line.Visible = true
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end
track(Players.PlayerAdded:Connect(createESP))
track(Players.PlayerRemoving:Connect(removeESP))

local throwableAssetNames = {}
local staticThrowableModels = setmetatable({}, { __mode = "k" })

local function removeThrowableESP(model)
    local entry = State.Throwables[model]
    if not entry then
        return
    end
    for _, object in ipairs(entry.Drawings) do
        removeDrawing(object)
    end
    State.Throwables[model] = nil
end

local function isWorldThrowable(model)
    if staticThrowableModels[model] or not model:IsDescendantOf(Workspace) then
        return false
    end

    local currentCamera = camera()
    if currentCamera and model:IsDescendantOf(currentCamera) then
        return false
    end

    local lobby = Workspace:FindFirstChild("Lobby")
    if lobby and model:IsDescendantOf(lobby) then
        return false
    end

    local ancestor = model.Parent
    while ancestor and ancestor ~= Workspace do
        if string.find(string.lower(ancestor.Name), "viewmodel", 1, true) then
            return false
        end
        if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then
            return false
        end
        ancestor = ancestor.Parent
    end
    return true
end

local function createThrowableESP(model)
    if State.Unloaded or State.Throwables[model] or not model:IsA("Model")
        or not throwableAssetNames[model.Name] or not isWorldThrowable(model) then
        return
    end
    local marker = draw("Square")
    marker.Filled = false
    marker.Thickness = 1.5
    marker.Transparency = 0.95
    marker.Visible = false
    local label = newText(13, true)
    State.Throwables[model] = {
        Marker = marker,
        Label = label,
        Drawings = { marker, label },
    }
end


local function indexThrowableAssets()
    local folder
    local retryDelay = 0.15
    while not State.Unloaded and not folder do
        local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
        local assets = playerScripts and playerScripts:FindFirstChild("Assets")
        folder = assets and assets:FindFirstChild("Throwables")
        if not folder then
            task.wait(retryDelay)
            retryDelay = math.min(retryDelay * 1.5, 2)
        end
    end
    if State.Unloaded or not folder then
        return
    end
    for _, asset in ipairs(folder:GetChildren()) do
        throwableAssetNames[asset.Name] = true
    end
    track(folder.ChildAdded:Connect(function(asset)
        throwableAssetNames[asset.Name] = true
    end))
    for _, child in ipairs(Workspace:GetDescendants()) do
        if child:IsA("Model") and throwableAssetNames[child.Name] then
            staticThrowableModels[child] = true
            removeThrowableESP(child)
        end
    end
    State.ThrowableAssetsReady = true
end

track(Workspace.DescendantAdded:Connect(createThrowableESP))
track(Workspace.DescendantRemoving:Connect(removeThrowableESP))
task.spawn(indexThrowableAssets)

track(RunService.RenderStepped:Connect(function()
    local playerESPEnabled = not State.Unloaded and toggleValue("ESP_Enabled", false)
    local throwableESPEnabled = not State.Unloaded and toggleValue("ESP_Throwables", false)
    local playerESPWasEnabled = State.PlayerESPWasEnabled
    local throwableESPWasEnabled = State.ThrowableESPWasEnabled
    if not playerESPEnabled and not throwableESPEnabled then
        if playerESPWasEnabled then
            for _, entry in pairs(State.ESP) do
                hideESP(entry)
            end
            State.PlayerESPWasEnabled = false
        end
        if throwableESPWasEnabled then
            for _, entry in pairs(State.Throwables) do
                setDrawingVisible(entry.Drawings, false)
            end
            State.ThrowableESPWasEnabled = false
        end
        return
    end

    local currentCamera = camera()
    if not currentCamera then
        return
    end

    local now = os.clock()
    if now < State.NextESPUpdate then
        return
    end
    local updateRate = math.clamp(optionValue("ESP_UpdateRate", 20), 10, 60)
    State.NextESPUpdate = now + 1 / updateRate

    local visibleColor = optionValue("ESP_VisibleColor", Color3.fromRGB(0, 255, 80))
    local hiddenColor = optionValue("ESP_HiddenColor", Color3.fromRGB(255, 50, 50))
    local throwableColor = optionValue("ESP_ThrowableColor", Color3.fromRGB(255, 210, 50))
    local maxDistance = optionValue("ESP_MaxDistance", 1500)
    local textSize = optionValue("ESP_TextSize", 13)
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    local boxesEnabled = toggleValue("ESP_Boxes", true)
    local boxType = optionValue("ESP_BoxType", "2D")
    local namesEnabled = toggleValue("ESP_Names", true)
    local weaponsEnabled = toggleValue("ESP_Weapons", false)
    local distancesEnabled = toggleValue("ESP_Distance", true)
    local healthEnabled = toggleValue("ESP_Health", true)
    local healthType = optionValue("ESP_HealthType", "Bar")
    local highlightsEnabled = toggleValue("ESP_Highlight", false)
    local skeletonsEnabled = toggleValue("ESP_Skeleton", false)
    local tracersEnabled = toggleValue("ESP_Tracers", false)
    local screenDrawingsEnabled = boxesEnabled or namesEnabled or weaponsEnabled
        or distancesEnabled or healthEnabled or skeletonsEnabled or tracersEnabled

    if playerESPEnabled then
    for player, entry in pairs(State.ESP) do
        local character = player.Character
        if entry.Character ~= character then
            updateCharacterCache(entry, character)
            entry.NextBodyCacheCheck = now + 1
        elseif character and #entry.BodyParts < 6 and now >= entry.NextBodyCacheCheck then
            updateCharacterCache(entry, character, true)
            entry.NextBodyCacheCheck = now + 1
        end
        local humanoid = entry.Humanoid
        local root = entry.Root
        local distance = getRootDistance(myRoot, root)
        if not isESPTargetPlayer(player) or not humanoid
            or humanoid.Health <= 0 or not root or distance > maxDistance then
            hideESP(entry)
        else
            if now >= entry.NextVisibilityCheck then
                entry.NextVisibilityCheck = now + 0.1
                entry.IsVisible = canSee(currentCamera, root, character)
            end
            if weaponsEnabled and now >= entry.NextWeaponCheck then
                entry.NextWeaponCheck = now + 0.2
                entry.WeaponName = getEquippedWeaponName(player)
            end
            local playerColor = entry.IsVisible and visibleColor or hiddenColor

            entry.Highlight.Adornee = character
            entry.Highlight.FillColor = playerColor
            entry.Highlight.OutlineColor = playerColor
            entry.Highlight.Enabled = highlightsEnabled

            local rootPoint, rootOnScreen = currentCamera:WorldToViewportPoint(root.Position)
            local points, minX, minY, maxX, maxY
            if screenDrawingsEnabled and rootOnScreen and rootPoint.Z > 0 then
                points, minX, minY, maxX, maxY = projectCharacterBox(currentCamera, entry.BodyParts, root)
            end
            if points then
                if not boxesEnabled or boxType ~= "2D" then
                    entry.Box.Visible = false
                end
                if entry.Corners and (not boxesEnabled or boxType ~= "Corner") then
                    setDrawingVisible(entry.Corners, false)
                end
                if entry.Box3D and (not boxesEnabled or boxType ~= "3D") then
                    setDrawingVisible(entry.Box3D, false)
                end
                if entry.Skeleton and not skeletonsEnabled then
                    setDrawingVisible(entry.Skeleton, false)
                end

                if boxesEnabled then
                    if boxType == "3D" then
                        render3DBox(entry, points, playerColor)
                    elseif boxType == "Corner" then
                        renderCornerBox(entry, minX, minY, maxX, maxY, playerColor)
                    else
                        entry.Box.Position = Vector2.new(minX, minY)
                        entry.Box.Size = Vector2.new(maxX - minX, maxY - minY)
                        entry.Box.Color = playerColor
                        entry.Box.Visible = true
                    end
                end

                if skeletonsEnabled then
                    renderSkeleton(entry, currentCamera, entry.BodyPartMap, playerColor)
                end

                entry.Tracer.From = Vector2.new(currentCamera.ViewportSize.X * 0.5, currentCamera.ViewportSize.Y)
                entry.Tracer.To = Vector2.new((minX + maxX) * 0.5, maxY)
                entry.Tracer.Color = playerColor
                entry.Tracer.Visible = tracersEnabled

                entry.Name.Position = Vector2.new((minX + maxX) * 0.5, minY - 17)
                entry.Name.Text = player.DisplayName
                entry.Name.Size = textSize
                entry.Name.Color = playerColor
                entry.Name.Visible = namesEnabled

                entry.Distance.Position = Vector2.new((minX + maxX) * 0.5, maxY + 2)
                entry.Distance.Text = string.format("%d studs", math.floor(distance + 0.5))
                entry.Distance.Size = textSize
                entry.Distance.Color = playerColor
                entry.Distance.Visible = distancesEnabled

                entry.Weapon.Position = Vector2.new(
                    (minX + maxX) * 0.5,
                    maxY + 2 + (distancesEnabled and textSize + 2 or 0)
                )
                entry.Weapon.Text = entry.WeaponName or ""
                entry.Weapon.Size = textSize
                entry.Weapon.Color = playerColor
                entry.Weapon.Visible = weaponsEnabled and entry.WeaponName ~= nil

                local healthRatio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                local healthColor = Color3.fromRGB(255 * (1 - healthRatio), 255 * healthRatio, 0)
                local showBar = healthEnabled and (healthType == "Bar" or healthType == "Bar + Text")
                local showText = healthEnabled and (healthType == "Text" or healthType == "Bar + Text")
                entry.HealthBack.From = Vector2.new(minX - 5, maxY)
                entry.HealthBack.To = Vector2.new(minX - 5, minY)
                entry.HealthBack.Color = Color3.fromRGB(15, 15, 15)
                entry.HealthBack.Visible = showBar
                entry.HealthBar.From = Vector2.new(minX - 5, maxY)
                entry.HealthBar.To = Vector2.new(minX - 5, maxY - (maxY - minY) * healthRatio)
                entry.HealthBar.Color = healthColor
                entry.HealthBar.Visible = showBar
                entry.HealthText.Position = Vector2.new(maxX + 4, minY)
                entry.HealthText.Text = string.format("%d HP", math.ceil(humanoid.Health))
                entry.HealthText.Size = textSize
                entry.HealthText.Color = healthColor
                entry.HealthText.Visible = showText
            else
                hideESPDrawings(entry)
            end
        end
    end
    elseif playerESPWasEnabled then
        for _, entry in pairs(State.ESP) do
            hideESP(entry)
        end
    end

    if throwableESPEnabled then
    for model, entry in pairs(State.Throwables) do
        local valid = isWorldThrowable(model)
        local position
        if valid then
            local ok, pivot = pcall(model.GetPivot, model)
            position = ok and pivot.Position or nil
        end
        local distance = myRoot and position and (myRoot.Position - position).Magnitude or math.huge
        if not valid or not position or distance > maxDistance then
            entry.Marker.Visible = false
            entry.Label.Visible = false
        else

            local projected, onScreen = currentCamera:WorldToViewportPoint(position)
            if onScreen and projected.Z > 0 then
                local point = Vector2.new(projected.X, projected.Y)
                entry.Marker.Position = point - Vector2.new(7, 7)
                entry.Marker.Size = Vector2.new(14, 14)
                entry.Marker.Color = throwableColor
                entry.Marker.Visible = true
                entry.Label.Position = point + Vector2.new(0, 9)
                entry.Label.Text = toggleValue("ESP_ThrowableDistance", true)
                    and string.format("%s [%d studs]", model.Name, math.floor(distance + 0.5))
                    or model.Name
                entry.Label.Size = textSize
                entry.Label.Color = throwableColor
                entry.Label.Visible = true
            else
                entry.Marker.Visible = false
                entry.Label.Visible = false
            end
        end
    end
    elseif throwableESPWasEnabled then
        for _, entry in pairs(State.Throwables) do
            setDrawingVisible(entry.Drawings, false)
        end
    end

    State.PlayerESPWasEnabled = playerESPEnabled and true or false
    State.ThrowableESPWasEnabled = throwableESPEnabled and true or false
end))

local flashModule
local originalAttemptToFlash

local function setFlashProperties(object, properties)
    local saved = State.FlashObjects[object]
    if not saved then
        saved = {}
        State.FlashObjects[object] = saved
    end

    for property, value in pairs(properties) do
        if saved[property] == nil then
            local ok, original = pcall(function()
                return object[property]
            end)
            if ok then
                saved[property] = original
            end
        end
        pcall(function()
            object[property] = value
        end)
    end
end

local function isFlashOverlayPart(object)
    return object:IsA("BasePart")
        and object.Parent == Workspace
        and object.Name == "Part"
        and object.Anchored
        and not object.CanCollide
        and not object.CanTouch
        and not object.CanQuery
        and object.Material == Enum.Material.Neon
        and object.Size == Vector3.new(10, 10, 0)
end

local function neutralizeFlashPrimitive(object, belongsToEffect)
    if object:IsA("ScreenGui") and object.Name == "FlashbangGui" then
        setFlashProperties(object, { Enabled = false })
    elseif object:IsA("ColorCorrectionEffect") and object.Name == "Flashbang" then
        setFlashProperties(object, { Enabled = false, Brightness = 0 })
    elseif isFlashOverlayPart(object) then
        setFlashProperties(object, { Transparency = 1, LocalTransparencyModifier = 1 })
    elseif belongsToEffect then
        if object:IsA("Light") then
            setFlashProperties(object, { Enabled = false, Brightness = 0 })
        elseif object:IsA("ParticleEmitter") then
            setFlashProperties(object, { Enabled = false, Rate = 0 })
            pcall(object.Clear, object)
        elseif object:IsA("BasePart") then
            setFlashProperties(object, {
                Transparency = 1,
                LocalTransparencyModifier = 1,
                CastShadow = false,
            })
        end
    end
end

local function neutralizeFlashObject(object)
    local effectRoot
    if object.Name == "FlashbangEffect" then
        effectRoot = object
    else
        effectRoot = object:FindFirstAncestor("FlashbangEffect")
    end

    neutralizeFlashPrimitive(object, effectRoot ~= nil)
    if effectRoot == object then
        for _, descendant in ipairs(effectRoot:GetDescendants()) do
            neutralizeFlashPrimitive(descendant, true)
        end
    end
end

local function restoreFlashObjects()
    for object, properties in pairs(State.FlashObjects) do
        for property, value in pairs(properties) do
            pcall(function()
                object[property] = value
            end)
        end
        State.FlashObjects[object] = nil
    end
end

local function setAntiFlash(enabled)
    local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
    local modules = scripts and scripts:FindFirstChild("Modules")
    local replicatedClasses = modules and modules:FindFirstChild("ClientReplicatedClasses")
    local clientFighter = replicatedClasses and replicatedClasses:FindFirstChild("ClientFighter")
    local fighterInterface = clientFighter and clientFighter:FindFirstChild("FighterInterface")
    local flashedScript = fighterInterface and fighterInterface:FindFirstChild("Flashed")
    flashModule = flashModule or safeRequire(flashedScript)

    if type(flashModule) == "table" and type(flashModule.AttemptToFlash) == "function"
        and not originalAttemptToFlash then
        originalAttemptToFlash = flashModule.AttemptToFlash
    end
    if type(flashModule) == "table" and originalAttemptToFlash then
        if enabled then
            flashModule.AttemptToFlash = function()
                return false
            end
        else
            flashModule.AttemptToFlash = originalAttemptToFlash
        end
    end

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if enabled then
        if playerGui then
            for _, child in ipairs(playerGui:GetChildren()) do
                if child.Name == "FlashbangGui" then
                    neutralizeFlashObject(child)
                end
            end
        end
        for _, child in ipairs(Lighting:GetChildren()) do
            if child.Name == "Flashbang" then
                neutralizeFlashObject(child)
            end
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child.Name == "FlashbangEffect" or isFlashOverlayPart(child) then
                neutralizeFlashObject(child)
            end
        end
    else
        restoreFlashObjects()
    end
end

local smokeCloudController

local function setSmokeProperties(object, properties)
    if typeof(object) ~= "Instance" then
        return
    end

    local saved = State.SmokeObjects[object]
    if not saved then
        saved = {}
        State.SmokeObjects[object] = saved
    end

    for property, value in pairs(properties) do
        if saved[property] == nil then
            local ok, original = pcall(function()
                return object[property]
            end)
            if ok then
                saved[property] = original
            end
        end
        pcall(function()
            object[property] = value
        end)
    end
end

local function neutralizeSmokePrimitive(object)
    if object:IsA("BasePart") then
        setSmokeProperties(object, {
            Transparency = 1,
            LocalTransparencyModifier = 1,
            CastShadow = false,
        })
    elseif object:IsA("Decal") or object:IsA("Texture") then
        setSmokeProperties(object, { Transparency = 1 })
    elseif object:IsA("ParticleEmitter") then
        setSmokeProperties(object, { Enabled = false, Rate = 0 })
        pcall(object.Clear, object)
    elseif object:IsA("Smoke") or object:IsA("Beam") or object:IsA("Trail") then
        setSmokeProperties(object, { Enabled = false })
    elseif object:IsA("Light") then
        setSmokeProperties(object, { Enabled = false, Brightness = 0 })
    end
end

local function getSmokeModelPrimitives(model)
    local cached = State.SmokeModels[model]
    if cached then
        return cached
    end

    cached = {}
    if typeof(model) == "Instance" then
        neutralizeSmokePrimitive(model)
        for _, descendant in ipairs(model:GetDescendants()) do
            if descendant:IsA("BasePart")
                or descendant:IsA("Decal")
                or descendant:IsA("Texture")
                or descendant:IsA("ParticleEmitter")
                or descendant:IsA("Smoke")
                or descendant:IsA("Beam")
                or descendant:IsA("Trail")
                or descendant:IsA("Light") then
                cached[#cached + 1] = descendant
            end
        end
    end
    State.SmokeModels[model] = cached
    return cached
end

local function getSmokeCloudController()
    if type(smokeCloudController) == "table" and type(smokeCloudController._smoke_clouds) == "table" then
        return smokeCloudController
    end

    local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
    local modules = scripts and scripts:FindFirstChild("Modules")
    local components = modules and modules:FindFirstChild("GameComponents")
    smokeCloudController = safeRequire(components and components:FindFirstChild("SmokeClouds"))
    return smokeCloudController
end

local function enforceAntiSmoke()
    local fighter = getLocalFighter()
    local interface = type(fighter) == "table" and fighter.FighterInterface
    local screen = type(interface) == "table" and interface.SmokeScreen

    if type(screen) == "table" then
        setSmokeProperties(screen._smoke_cloud_cover, {
            Transparency = 1,
            LocalTransparencyModifier = 1,
            CastShadow = false,
        })
        setSmokeProperties(screen._smoke_cloud_dof, {
            Enabled = false,
            FarIntensity = 0,
            NearIntensity = 0,
        })
        setSmokeProperties(screen._smoke_cloud_cc, {
            Enabled = false,
            Brightness = 0,
            Contrast = 0,
            Saturation = 0,
            TintColor = Color3.new(1, 1, 1),
        })
    end

    local controller = getSmokeCloudController()
    local clouds = type(controller) == "table" and controller._smoke_clouds
    if type(clouds) == "table" then
        for _, cloud in pairs(clouds) do
            local model = type(cloud) == "table" and cloud.Model
            if typeof(model) == "Instance" and model.Parent then
                for _, primitive in ipairs(getSmokeModelPrimitives(model)) do
                    if primitive.Parent then
                        neutralizeSmokePrimitive(primitive)
                    end
                end
            end
        end
    end
end

local function restoreSmokeObjects()
    for object, properties in pairs(State.SmokeObjects) do
        for property, value in pairs(properties) do
            pcall(function()
                object[property] = value
            end)
        end
        State.SmokeObjects[object] = nil
    end
    table.clear(State.SmokeModels)
end

local function setAntiSmoke(enabled)
    if enabled then
        enforceAntiSmoke()
    else
        restoreSmokeObjects()
    end
end

track(Workspace.DescendantAdded:Connect(function(object)
    if toggleValue("AntiFlash", false) then
        neutralizeFlashObject(object)
    end
end))

track(Lighting.ChildAdded:Connect(function(child)
    if toggleValue("AntiFlash", false) then
        neutralizeFlashObject(child)
    end
end))

local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
track(PlayerGui.ChildAdded:Connect(function(child)
    if toggleValue("AntiFlash", false) then
        neutralizeFlashObject(child)
    end
end))

Toggles.AntiFlash:OnChanged(function()
    setAntiFlash(toggleValue("AntiFlash", false))
end)
Toggles.AntiSmoke:OnChanged(function()
    setAntiSmoke(toggleValue("AntiSmoke", false))
end)
Toggles.RemoveCameraShake:OnChanged(function()
    setCameraShakeRemoved(toggleValue("RemoveCameraShake", false))
end)
Toggles.ThirdPerson:OnChanged(updateThirdPerson)
Options.ThirdPersonDistance:OnChanged(updateThirdPerson)
Toggles.CustomCameraFOV:OnChanged(updateCameraFOV)
Options.CustomCameraFOVValue:OnChanged(updateCameraFOV)
Toggles.MovementSpeed:OnChanged(refreshMovementSpeed)
Options.MovementSpeedValue:OnChanged(refreshMovementSpeed)
Toggles.UnlockCosmeticsLocal:OnChanged(function()
    setCosmeticsUnlocked(toggleValue("UnlockCosmeticsLocal", false))
end)

track(RunService.RenderStepped:Connect(function()
    if State.Unloaded then
        return
    end

    local thirdPersonEnabled = toggleValue("ThirdPerson", false)
    local customFOVEnabled = toggleValue("CustomCameraFOV", false)
    local flyEnabled = toggleValue("MovementFly", false)
    local directionalSlideEnabled = toggleValue("MovementDirectionalSlide", false)
    local antiSmokeEnabled = toggleValue("AntiSmoke", false)

    if thirdPersonEnabled or State.ThirdPerson.Captured then
        updateThirdPerson(thirdPersonEnabled)
    end
    if customFOVEnabled or State.CameraFOV.Captured then
        updateCameraFOV(customFOVEnabled)
    end
    if flyEnabled or State.Movement.FlyVelocity or State.Movement.FlyCharacter then
        updateFly(flyEnabled)
    end
    if directionalSlideEnabled then
        updateDirectionalSlide(true)
    end

    local now = antiSmokeEnabled and os.clock()
    if antiSmokeEnabled and now >= State.NextAntiSmokeUpdate then
        State.NextAntiSmokeUpdate = now + 0.2
        enforceAntiSmoke()
    end
end))

local function cleanup()
    if State.Cleaned then
        return
    end
    State.Cleaned = true
    State.Unloaded = true
    ENV.RivalsScriptLoaded = false

    for _, connection in ipairs(State.Connections) do
        if connection and connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(State.Connections)

    if State.MobileToggleButton then
        pcall(State.MobileToggleButton.Destroy, State.MobileToggleButton)
        State.MobileToggleButton = nil
    end
    if State.MobileToggleGui then
        pcall(State.MobileToggleGui.Destroy, State.MobileToggleGui)
        State.MobileToggleGui = nil
    end

    restoreRagePosition()
    State.Ragebot.NextShot = math.huge
    State.Ragebot.UseItem = nil
    State.Ragebot.StartAction = nil
    restoreSilentItem()
    restoreGunStartShooting()
    clearSilentTarget()
    restoreGunMods()
    restoreMeleeMod()
    stopFly()
    restoreThirdPerson()
    restoreCameraFOV()
    restoreMovementHooks()
    setCameraShakeRemoved(false)
    setCosmeticsUnlocked(false)
    setAntiFlash(false)
    setAntiSmoke(false)

    for _, entry in pairs(State.ESP) do
        if entry.Highlight then
            pcall(entry.Highlight.Destroy, entry.Highlight)
        end
    end

    for object in pairs(State.Drawings) do
        pcall(function()
            object:Remove()
        end)
    end
    table.clear(State.Drawings)
    table.clear(State.ESP)
    table.clear(State.Throwables)

    if ENV[STATE_KEY] == State then
        ENV[STATE_KEY] = nil
    end
end

State.Unload = function()
    cleanup()
    if Library and not Library.Unloaded then
        pcall(Library.Unload, Library)
    end
end

MenuBox:AddButton("Unload", State.Unload)
Library:OnUnload(cleanup)

ThemeManager:SetLibrary(Library)
do
    local materialTheme = table.clone(ThemeManager.BuiltInThemes.Material[2])
    materialTheme.FontFace = Enum.Font.Fantasy
    ThemeManager:SetDefaultTheme(materialTheme)
end
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("Eltonshub")
SaveManager:SetFolder("Eltonshub/Rivals")
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)
SaveManager:LoadAutoloadConfig()
TabPages.Credits = Window:AddTab("Credits", "award")

local CreditsGroup = TabPages.Credits:AddGroupbox({
    Side = "Left",
    Name = "Credits & Important Notice",
    PopOut = false
})

CreditsGroup:AddLabel([[
Made by: Vedant Anthwal

YouTube: @CodeVedox_YT

Hub Name: CodeVedoxHub

UI Library: Obsidian

Unauthorized reverse engineering or
reuploading without proper credit is not
permitted. Unauthorized copies may be reported.

© 2026 Vedant Anthwal. All rights reserved.
]], true)
