
--==================================================
-- AREA TELEPORTER
-- Creator: Vedant Anthwal
-- YouTube: @CodeVedox_YT
-- UI Library: WindUI
--==================================================

-- SERVICES
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

--==================================================
-- LOAD WINDUI
--==================================================

local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
))()

local Window = WindUI:CreateWindow({
    Title = "CodeVedoxHUB",
    Icon = "map",
    Author = "Wings For Brainrots",
    Folder = "WingsForBrainRots",
    Theme = "Dark"
})

--==================================================
-- COORDINATES
--==================================================

local Home = Vector3.new(28.794, 3.115, 38.234)

local Areas = {
    God = Vector3.new(19.145, 6.019, 9967.058),
    Cosmic = Vector3.new(52.541, 1.230, 6164.703),
    Celestial = Vector3.new(17.183, 1.213, 4082.303),
    Secret = Vector3.new(69.404, 9.588, 2549.329),
    Mythical = Vector3.new(66.128, 10.847, 1817.837),
    Legendary = Vector3.new(85.385, 1.086, 1254.770),
    Epic = Vector3.new(60.009, 1.097, 833.724),
    Rare = Vector3.new(53.273, 1.058, 511.921),
    Uncommon = Vector3.new(46.192, 4.160, 297.776),
    Common = Vector3.new(35.446, 3.660, 121.075)
}

local SelectedArea = "God"

--==================================================
-- SETTINGS
--==================================================

local Settings = {
    GodMode = false,
    SlowFall = false,
    SlowFallSpeed = 5,
    InfiniteJump = false,
    GUITheme = WindUI:GetCurrentTheme()
}

local ActivityLog = {}

--==================================================
-- HELPERS
--==================================================

local function Log(message)
    local timestamp = os.date("%H:%M:%S")

    table.insert(
        ActivityLog,
        "[" .. timestamp .. "] " .. message
    )

    print("[Area Teleporter] " .. message)
end

local function Notify(title, content)
    WindUI:Notify({
        Title = title,
        Content = content,
        Icon = "info",
        Duration = 3
    })
end

local function GetCharacter()
    return Player.Character
end

local function GetRoot()
    local Character = GetCharacter()
    return Character and Character:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid()
    local Character = GetCharacter()
    return Character and Character:FindFirstChildOfClass("Humanoid")
end

--==================================================
-- TELEPORT FUNCTION
--==================================================

local function TeleportTo(position)
    local Root = GetRoot()

    if not Root then
        Log("Character not found")
        return
    end

    Root.CFrame = CFrame.new(position)
    Root.AssemblyLinearVelocity = Vector3.zero
    Root.AssemblyAngularVelocity = Vector3.zero

    Log("Teleported to " .. tostring(position))
end

--==================================================
-- TELEPORT TAB
--==================================================

local TeleportTab = Window:Tab({
    Title = "Teleport",
    Icon = "map-pin"
})

local AreaNames = {
    "God",
    "Cosmic",
    "Celestial",
    "Secret",
    "Mythical",
    "Legendary",
    "Epic",
    "Rare",
    "Uncommon",
    "Common"
}

TeleportTab:Dropdown({
    Title = "Select Area",
    Values = AreaNames,
    Value = "God",

    Callback = function(Value)
        SelectedArea = Value
        Log("Selected area: " .. Value)
    end
})

TeleportTab:Button({
    Title = "Teleport Selected Area",
    Icon = "navigation",

    Callback = function()
        local Position = Areas[SelectedArea]

        if Position then
            TeleportTo(Position)
        end
    end
})

TeleportTab:Button({
    Title = "Teleport Home",
    Icon = "house",

    Callback = function()
        TeleportTo(Home)
    end
})

--==================================================
-- PLAYER TAB
--==================================================

local PlayerTab = Window:Tab({
    Title = "Player",
    Icon = "user"
})

-- GOD MODE: TELEPORT CORRECTION

local GodConnection

local function SetGodMode(enabled)
    Settings.GodMode = enabled

    if GodConnection then
        GodConnection:Disconnect()
        GodConnection = nil
    end

    if enabled then
        GodConnection = RunService.Heartbeat:Connect(function()
            local Root = GetRoot()

            if Root and Root.Position.Y < (Home.Y - 5) then
                local CurrentPosition = Root.Position

                Root.CFrame = CFrame.new(
                    CurrentPosition.X,
                    Home.Y + 4.93,
                    CurrentPosition.Z
                )

                Root.AssemblyLinearVelocity = Vector3.zero
                Root.AssemblyAngularVelocity = Vector3.zero
            end
        end)

        Log("God Mode enabled")
    else
        Log("God Mode disabled")
    end
end

PlayerTab:Toggle({
    Title = "God Mode (Teleport Correction)",
    Value = false,
    Callback = SetGodMode
})

--==================================================
-- SLOW FALL
--==================================================

local SlowFallConnection

local function SetSlowFall(enabled)
    Settings.SlowFall = enabled

    if SlowFallConnection then
        SlowFallConnection:Disconnect()
        SlowFallConnection = nil
    end

    if enabled then
        SlowFallConnection = RunService.Heartbeat:Connect(function()
            local Root = GetRoot()
            local Humanoid = GetHumanoid()

            if Root and Humanoid
                and Humanoid:GetState() == Enum.HumanoidStateType.Freefall then

                local Velocity = Root.AssemblyLinearVelocity

                if Velocity.Y < -Settings.SlowFallSpeed then
                    Root.AssemblyLinearVelocity = Vector3.new(
                        Velocity.X,
                        -Settings.SlowFallSpeed,
                        Velocity.Z
                    )
                end
            end
        end)

        Log("Slow Fall enabled")
    else
        Log("Slow Fall disabled")
    end
end

PlayerTab:Toggle({
    Title = "Slow Fall",
    Value = false,
    Callback = SetSlowFall
})

PlayerTab:Slider({
    Title = "Slow Fall Speed",

    Value = {
        Min = 1,
        Max = 20,
        Default = 5
    },

    Callback = function(Value)
        Settings.SlowFallSpeed = Value
        Log("Slow Fall speed: " .. tostring(Value))
    end
})

--==================================================
-- INFINITE JUMP
--==================================================

local JumpConnection

local function SetInfiniteJump(enabled)
    Settings.InfiniteJump = enabled

    if JumpConnection then
        JumpConnection:Disconnect()
        JumpConnection = nil
    end

    if enabled then
        JumpConnection = UserInputService.JumpRequest:Connect(function()
            local Humanoid = GetHumanoid()

            if Humanoid then
                Humanoid:ChangeState(
                    Enum.HumanoidStateType.Jumping
                )
            end
        end)

        Log("Infinite Jump enabled")
    else
        Log("Infinite Jump disabled")
    end
end

PlayerTab:Toggle({
    Title = "Infinite Jump",
    Value = false,
    Callback = SetInfiniteJump
})

--==================================================
-- SETTINGS TAB
--==================================================

local SettingsTab = Window:Tab({
    Title = "Settings",
    Icon = "settings"
})

-- REAL WINDUI THEME SWITCHER

local ThemeNames = {}

for ThemeName in pairs(WindUI:GetThemes()) do
    table.insert(ThemeNames, ThemeName)
end

table.sort(ThemeNames)

local ThemeDropdown = SettingsTab:Dropdown({
    Title = "Apply GUI Theme",
    Values = ThemeNames,
    Value = WindUI:GetCurrentTheme(),

    Callback = function(Value)
        local Success, Result = pcall(function()
            return WindUI:SetTheme(Value)
        end)

        if Success and Result then
            Settings.GUITheme = Value

            Log("Applied GUI theme: " .. Value)

            WindUI:Notify({
                Title = "Theme Applied",
                Content = "Current theme: " .. Value,
                Icon = "palette",
                Duration = 3
            })
        else
            Notify("Theme Error", "Could not apply theme: " .. Value)
            Log("Theme application failed: " .. Value)
        end
    end
})

-- SAVE SESSION SETTINGS

SettingsTab:Button({
    Title = "Save Settings",
    Icon = "save",

    Callback = function()
        Settings.GUITheme = WindUI:GetCurrentTheme()

        Log("Settings saved for this session")
        Notify("Settings", "Session settings saved")
    end
})

-- LOAD SESSION SETTINGS

SettingsTab:Button({
    Title = "Load Settings",
    Icon = "folder-open",

    Callback = function()
        SetGodMode(Settings.GodMode)
        SetSlowFall(Settings.SlowFall)
        SetInfiniteJump(Settings.InfiniteJump)

        WindUI:SetTheme(Settings.GUITheme)

        Log("Session settings loaded")
        Notify("Settings", "Settings loaded")
    end
})

-- RESET SETTINGS

SettingsTab:Button({
    Title = "Reset Settings",
    Icon = "rotate-ccw",

    Callback = function()
        SetGodMode(false)
        SetSlowFall(false)
        SetInfiniteJump(false)

        Settings.SlowFallSpeed = 5
        Settings.GUITheme = "Dark"

        WindUI:SetTheme("Dark")

        Log("Settings reset")
        Notify("Settings", "Settings reset to defaults")
    end
})

-- RELOAD NOTICE

SettingsTab:Button({
    Title = "Reload GUI",
    Icon = "refresh-cw",

    Callback = function()
        Notify(
            "Reload GUI",
            "Close the current GUI and run the script again."
        )

        Log("GUI reload requested")
    end
})

--==================================================
-- ACTIVITY LOG TAB
--==================================================

local LogTab = Window:Tab({
    Title = "Activity Log",
    Icon = "clipboard-list"
})

LogTab:Button({
    Title = "Print Activity Log",
    Icon = "scroll",

    Callback = function()
        print("======= ACTIVITY LOG =======")

        for _, Entry in ipairs(ActivityLog) do
            print(Entry)
        end

        print("======= END LOG =======")
    end
})

LogTab:Button({
    Title = "Clear Activity Log",
    Icon = "trash",

    Callback = function()
        table.clear(ActivityLog)
        Log("Activity log cleared")
    end
})

--==================================================
-- CREDITS TAB
--==================================================

local CreditTab = Window:Tab({
    Title = "Credits",
    Icon = "award"
})


CreditTab:Paragraph({
    Title = "Credits & Important Notice",
    Desc = [[
Made by Vedant Anthwal
YouTube: @CodeVedox_YT

UI Library: WindUI

This script is developed by Vedant Anthwal, who also has a YouTube channel named @CodeVedox_YT.

Unauthorized reverse engineering or reuploading without proper credit is not permitted. Unauthorized copies may be reported.

© 2026 Vedant Anthwal. All rights reserved.
]]
})


--==================================================
-- CHARACTER RESPAWN
--==================================================

Player.CharacterAdded:Connect(function()
    task.wait(1)

    if Settings.GodMode then
        Log("Character respawned")
    end
end)

--==================================================
-- START
--==================================================

Window:SelectTab(1)

Log("Area Teleporter loaded successfully")
Log("Creator: Vedant Anthwal")
Log("YouTube: @CodeVedox_YT")
