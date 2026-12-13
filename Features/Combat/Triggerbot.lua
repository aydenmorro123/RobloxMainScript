-- Features/Combat/Triggerbot.lua
-- Automatic triggerbot with keybind, delay, and team check

return function(Ctx)
    local UserInputService = Ctx.Services.UserInputService
    local Players = Ctx.Services.Players
    local LocalPlayer = Ctx.Services.LocalPlayer
    local VirtualInputManager = Ctx.Services.VirtualInputManager
    local Settings = Ctx.Settings
    local State = Ctx.State

    local Triggerbot = {}

    function Triggerbot.RegisterUI(tab, Components)
        local trigSec = tab.AddSection(1, "Triggerbot")
        Components.AddToggle(trigSec, "Trigger Enabled", "TriggerEnabled")
        Components.AddKeybind(trigSec, "Trigger Key", "TriggerKey")
        Components.AddSlider(trigSec, "Delay (s)", 0, 1, "TriggerDelay", true)
    end

    function Triggerbot.Update()
        if not Settings.TriggerEnabled then return end

        local isHeld = false
        if Settings.TriggerKey.Type == "Key" then
            if UserInputService:IsKeyDown(Settings.TriggerKey.Code) then isHeld = true end
        elseif Settings.TriggerKey.Type == "Mouse" then
            if UserInputService:IsMouseButtonPressed(Settings.TriggerKey.Code) then isHeld = true end
        end

        if not isHeld then return end

        local mouse = LocalPlayer:GetMouse()
        local target = mouse.Target
        if not target then return end

        local character = target:FindFirstAncestorOfClass("Model")
        if not character then return end

        local hum = character:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then return end

        local plr = Players:GetPlayerFromCharacter(character)
        if Settings.TeamCheck and plr and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
            return
        end

        if tick() - State.LastTriggerTime >= Settings.TriggerDelay then
            -- Stealth: Prefer native mouse clicks over VirtualInputManager (VIM is heavily monitored)
            if mouse1click then
                pcall(function() mouse1click() end)
            else
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end
            State.LastTriggerTime = tick()
        end
    end

    return Triggerbot
end