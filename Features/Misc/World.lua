-- Features/Misc/World.lua
-- Fullbright, Screen Overlay, Ambience Changer, and Camera FOV Changer

return function(Ctx)
    local Lighting = Ctx.Services.Lighting
    local Settings = Ctx.Settings
    local State = Ctx.State

    local World = {
        Overlay = Drawing.new("Square"),
    }

    World.Overlay.Filled = true
    World.Overlay.Visible = false
    World.Overlay.Position = Vector2.new(0, 0)
    World.Overlay.ZIndex = 0

    function World.RegisterUI(tab, Components)
        local worldSec = tab.AddSection(1, "World & Overlay", "Main")
        Components.AddToggle(worldSec, "Fullbright", "Fullbright")
        Components.AddToggle(worldSec, "Screen Overlay", "OverlayEnabled")
        Components.AddColorPicker(worldSec, "Overlay Color", "OverlayColor")
        Components.AddSlider(worldSec, "Overlay Opacity", 0.001, 5, "OverlayOpacity", true)

        local ambSec = tab.AddSection(1, "Ambience", "Main")
        Components.AddToggle(ambSec, "Ambience Changer", "AmbienceChanger")
        Components.AddColorPicker(ambSec, "Ambience Color", "AmbienceColor")

        local camSec = tab.AddSection(2, "Camera", "Main")
        Components.AddToggle(camSec, "FOV Changer", "FovChanger", function(enabled)
            if enabled and workspace.CurrentCamera then
                State.DefaultFOV = workspace.CurrentCamera.FieldOfView
            end
        end)
        Components.AddSlider(camSec, "Field of View", 30, 120, "FovValue", false)

        local credSec = tab.AddSection(2, "Credits", "Main")
        Components.AddLabel(credSec, "Script by SilentHub")
    end

    function World.Update()
        local cam = workspace.CurrentCamera
        if cam then
            if Settings.FovChanger then
                cam.FieldOfView = math.clamp(Settings.FovValue, 1, 120)
            else
                cam.FieldOfView = State.DefaultFOV
            end

            World.Overlay.Visible = Settings.OverlayEnabled
            World.Overlay.Size = cam.ViewportSize
            if Settings.OverlayEnabled then
                World.Overlay.Color = Settings.OverlayColor
                World.Overlay.Transparency = Settings.OverlayOpacity / 5
            end
        end

        if Settings.Fullbright then
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        elseif Settings.AmbienceChanger then
            Lighting.Ambient = Settings.AmbienceColor
            Lighting.OutdoorAmbient = Settings.AmbienceColor
        else
            Lighting.Ambient = State.OldAmbient
            Lighting.OutdoorAmbient = State.OldOutdoor
        end
    end

    function World.Cleanup()
        Lighting.Ambient = State.OldAmbient
        Lighting.OutdoorAmbient = State.OldOutdoor
        if workspace.CurrentCamera then
            workspace.CurrentCamera.FieldOfView = State.DefaultFOV
        end
        pcall(function() World.Overlay:Remove() end)
    end

    return World
end
