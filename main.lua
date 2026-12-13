-- SilentHub - Universal & Utilities
-- Modular Entrypoint & GitHub/Local Loader

-- Stealth: Obfuscate the global variable name using hex
local SCRIPT_ID = "\x53\x79\x73\x5f" .. tostring(math.random(100000, 999999))

if getgenv()[SCRIPT_ID] then
    pcall(function() getgenv()[SCRIPT_ID](false) end)
    task.wait(0.25)
end

-- Replace with your raw GitHub base URL once pushed:
local REPO_BASE = "https://raw.githubusercontent.com/aydenmorro123/RobloxMainScript/main/"

local function LoadModule(relPath)
    local source
    if isfile and readfile and isfile(relPath) then
        source = readfile(relPath)
    else
        local url = REPO_BASE .. relPath:gsub(" ", "%%20")
        source = game:HttpGet(url)
    end
    local fn, err = loadstring(source, "@" .. relPath)
    if not fn then
        error("[" .. "\x53\x48\x75\x62" .. "] Failed to compile '" .. relPath .. "': " .. tostring(err))
    end
    return fn()
end

-- Services
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Shared Context
local Ctx = {
    Services = {
        UserInputService = UserInputService,
        RunService = RunService,
        Lighting = Lighting,
        MarketplaceService = MarketplaceService,
        VirtualInputManager = VirtualInputManager,
        TweenService = TweenService,
        GuiService = GuiService,
        CoreGui = CoreGui,
        Players = Players,
        Stats = Stats,
        LocalPlayer = LocalPlayer,
    },
    Settings = {
        UIScale = 1.0,
        ScaleString = "100%",

        UIBorderColor = Color3.fromRGB(48, 52, 68),
        UIBorderThickness = 2,
        UITitleColor = Color3.fromRGB(170, 0, 255),
        UITitlePos = "Left",

        ToggleUIKey = {Type = "Key", Code = Enum.KeyCode.Insert, Name = "Insert"},
        TerminateKey = {Type = "Key", Code = Enum.KeyCode.Home, Name = "Home"},

        AimAssist = false,
        AimSticky = false,
        AimVisibleCheck = false,
        AimStyle = "Mouse",
        AimPart = "Head",
        AimKey = {Type = "Key", Code = Enum.KeyCode.E, Name = "E"},

        TriggerEnabled = false,
        TriggerKey = {Type = "Key", Code = Enum.KeyCode.LeftAlt, Name = "Alt"},
        TriggerDelay = 0.1,

        AimSmoothingEnabled = false,
        AimSmoothingVal = 10,
        AimPredictionEnabled = false,
        AimPredictionVal = 1,

        AimFOV = false,
        AimFOVRadius = 100,
        AimFOVShape = "Circle",
        AimFOVColor = Color3.fromRGB(255, 255, 255),
        AimFOVTransparency = 1,
        AimFOVThickness = 1,
        AimFOVStyle = "Center",

        AimTargetLine = false,
        AimTargetLineColor = Color3.fromRGB(255, 0, 0),
        AimTargetLineWidth = 1,
        AimTargetLineOpacity = 1,

        VisualsEnabled = false,
        VisualsLimit = 1000,
        VisualsPreview = false,
        Box3DStyle = "AABB",

        TeamCheck = false,
        TargetNPCs = true,

        BoxEnabled = false,
        BoxFilled = false,
        BoxStyle = "2D",
        BoxColor = Color3.fromRGB(170, 0, 255),
        BoxFilledColor = Color3.fromRGB(0, 0, 0),
        BoxThickness = 1,
        BoxTransparency = 1,
        BoxFillTransparency = 5,

        NameEnabled = false,
        NameStyle = "Display",
        NamePos = "Top",
        NameFont = "UI",
        NameColor = Color3.fromRGB(255, 255, 255),
        NameTransparency = 1,

        HealthEnabled = false,
        HealthStyle = "Bar",
        HealthPos = "Left",
        HealthHigh = Color3.fromRGB(0, 255, 0),
        HealthLow = Color3.fromRGB(255, 0, 0),
        HealthSmoothing = true,

        DistEnabled = false,
        DistStyle = "Meters",
        DistPos = "Bottom",
        DistFont = "UI",
        DistColor = Color3.fromRGB(255, 255, 255),
        DistTransparency = 1,

        SkelEnabled = false,
        SkelColor = Color3.fromRGB(255, 255, 255),
        SkelTransparency = 1,
        SkelThickness = 1,

        TracerEnabled = false,
        TracerStart = "Bottom",
        TracerEnd = "Head",
        TracerColor = Color3.fromRGB(255, 255, 255),
        TracerTransparency = 1,
        TracerThickness = 1,

        HeadCircleEnabled = false,
        HeadCircleColor = Color3.fromRGB(255, 255, 255),
        HeadCircleSize = 5,
        HeadCircleThickness = 1,
        HeadCircleTransparency = 1,

        ChamsInnerEnabled = false,
        ChamsOuterEnabled = false,
        ChamsVisibleCheckFill = false,
        ChamsVisibleCheckOutline = false,
        ChamsFillColor = Color3.fromRGB(170, 0, 255),
        ChamsOutlineColor = Color3.fromRGB(0, 0, 0),
        ChamsFillTransparency = 5,
        ChamsOutlineTransparency = 5,

        RainbowEnabled = false,
        RainbowSelections = {},

        Watermark = true,
        WatermarkPos = "Top Right",
        ShowFPS = false,
        FPSPos = "Top Right",
        ShowPing = false,
        PingPos = "Top Right",
        ShowPlayerCount = false,
        PlayerCountPos = "Top Left",
        ShowGameName = false,
        GameNamePos = "Top Left",

        Fullbright = false,

        OverlayEnabled = false,
        OverlayColor = Color3.fromRGB(100, 100, 255),
        OverlayOpacity = 0,

        AmbienceChanger = false,
        AmbienceColor = Color3.fromRGB(100, 100, 100),

        SnowEnabled = false,

        FovChanger = false,
        FovValue = 90,

        SelectedConfig = "",
    },
    State = {
        Running = true,
        MenuVisible = true,
        TargetLock = nil,
        PotentialTarget = nil,
        StickyTarget = nil,
        LastTriggerTime = 0,
        OldAmbient = Lighting.Ambient,
        OldOutdoor = Lighting.OutdoorAmbient,
        DefaultFOV = Camera and Camera.FieldOfView or 70,
        RainbowHue = 0,
        FPSVal = 60,
        PreviewMode3D = false,
        GameNameStr = "Unknown Game",
        HUDAnims = {Watermark = 0, FPS = 0, Ping = 0, PlayerCount = 0, GameName = 0},
        ListeningForKey = false,
    },
    Connections = {},
}

task.spawn(function()
    pcall(function()
        local info = MarketplaceService:GetProductInfo(game.PlaceId)
        Ctx.State.GameNameStr = info.Name
    end)
end)

-- Load Configs module early so we can auto-load before UI is built
local Configs = LoadModule("Features/Misc/Configs.lua")(Ctx)

-- Load UI System
local Theme       = LoadModule("UI/Theme.lua")(Ctx)
local ColorPicker = LoadModule("UI/ColorPicker.lua")(Ctx, Theme)
local Components  = LoadModule("UI/Components.lua")(Ctx, Theme, ColorPicker)
local Window      = LoadModule("UI/Window.lua")(Ctx, Theme, ColorPicker, Components)

Window.Create()

-- Load Feature Modules
local Targeting       = LoadModule("Features/Combat/Targeting.lua")(Ctx)
local Aimbot          = LoadModule("Features/Combat/Aimbot.lua")(Ctx, Targeting)
local Triggerbot      = LoadModule("Features/Combat/Triggerbot.lua")(Ctx)
local FOVVisuals      = LoadModule("Features/Combat/FOVAndVisuals.lua")(Ctx)

local Chams           = LoadModule("Features/Visuals/Chams.lua")(Ctx, Targeting)
local ESP             = LoadModule("Features/Visuals/ESP.lua")(Ctx, Targeting, Chams)
local VisualsSettings = LoadModule("Features/VisualsCustomizations/VisualsSettings.lua")(Ctx)
local Preview         = LoadModule("Features/VisualsCustomizations/Preview.lua")(Ctx, Theme, Window, Targeting)

local World           = LoadModule("Features/Misc/World.lua")(Ctx)
local Snow            = LoadModule("Features/Misc/Snow.lua")(Ctx)
local HUD             = LoadModule("Features/Misc/HUD.lua")(Ctx)
local MenuSettings    = LoadModule("Features/UICustomizations/MenuSettings.lua")(Ctx, Window)

-- Build Tabs & Register Controls
local combatTab  = Window.AddTab("Combat")
local visualsTab = Window.AddTab("Visuals", {"Main", "Customization", "Colors"})
local miscTab    = Window.AddTab("Misc", {"Main", "UI", "HUD"})
local configsTab = Window.AddTab("Configs")

Aimbot.RegisterUI(combatTab, Components)
Triggerbot.RegisterUI(combatTab, Components)
FOVVisuals.RegisterUI(combatTab, Components)

ESP.RegisterUI(visualsTab, Components)
Chams.RegisterUI(visualsTab, Components)
VisualsSettings.RegisterUI(visualsTab, Components)

World.RegisterUI(miscTab, Components)
Snow.RegisterUI(miscTab, Components)
HUD.RegisterUI(miscTab, Components)
MenuSettings.RegisterUI(miscTab, Components)
Configs.RegisterUI(configsTab, Components, Window)

-- Stealth: Hide internals from the Garbage Collector (getgc) and string scans
local function ScrubGarbage()
    if not getgc then return end
    pcall(function()
        -- Obfuscate table structures in GC
        for _, v in pairs(getgc(true)) do
            if type(v) == "table" then
                if v.Settings == Ctx.Settings then
                    v.Settings = nil
                end
                if v.Ctx == Ctx then
                    v.Ctx = nil
                end
            end
        end

        -- Obfuscate functions in GC that contain our environment
        for _, f in pairs(getgc()) do
            if type(f) == "function" and islclosure(f) then
                local env = getfenv(f)
                if env and (env.Ctx == Ctx or env.Settings == Ctx.Settings) then
                    setfenv(f, {})
                end
            end
        end
    end)
end
ScrubGarbage()

-- Unload Handler
getgenv()[SCRIPT_ID] = function(isUpdate)
    Ctx.State.Running = false
    for _, conn in pairs(Ctx.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    Ctx.Connections = {}

    pcall(FOVVisuals.Cleanup)
    pcall(ESP.Cleanup)
    pcall(Chams.Cleanup)
    pcall(Preview.Cleanup)
    pcall(World.Cleanup)
    pcall(Snow.Cleanup)
    pcall(HUD.Cleanup)
    pcall(Window.Destroy)

    if not isUpdate then
        getgenv()[SCRIPT_ID] = nil
    end
end

-- Global Hotkeys
table.insert(Ctx.Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if Ctx.State.ListeningForKey then return end

    local termKey = Ctx.Settings.TerminateKey
    if termKey then
        local hit = false
        if termKey.Type == "Key" and input.KeyCode == termKey.Code then
            hit = true
        elseif termKey.Type == "Mouse" and input.UserInputType == termKey.Code then
            hit = true
        end
        if hit then
            if getgenv()[SCRIPT_ID] then
                getgenv()[SCRIPT_ID](false)
            end
            return
        end
    end

    local toggleKey = Ctx.Settings.ToggleUIKey
    if toggleKey then
        local hit = false
        if toggleKey.Type == "Key" and input.KeyCode == toggleKey.Code then
            hit = true
        elseif toggleKey.Type == "Mouse" and input.UserInputType == toggleKey.Code then
            hit = true
        end
        if hit then
            Window.SetVisible(not Ctx.State.MenuVisible)
        end
    end
end))

-- Stealth: Wrapped in newcclosure to prevent Anti-Cheat stack-tracing
local renderLoop = function(deltaTime)
    if not Ctx.State.Running then return end

    pcall(function()
        ESP.Update(deltaTime)
        HUD.Update(deltaTime)
        Snow.Update(deltaTime)
        Preview.Update()
        World.Update()
        Triggerbot.Update()
        Aimbot.Update()
        FOVVisuals.Update()
    end)
end

if newcclosure then
    renderLoop = newcclosure(renderLoop)
end

table.insert(Ctx.Connections, RunService.RenderStepped:Connect(renderLoop))