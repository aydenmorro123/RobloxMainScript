-- Features/Combat/FOVAndVisuals.lua
-- Drawing-based FOV shapes (Circle, Square, Triangle, Heart) and Target Lock Line

return function(Ctx)
    local UserInputService = Ctx.Services.UserInputService
    local Settings = Ctx.Settings
    local State = Ctx.State

    local FOVVisuals = {
        Shapes = {
            Circle = Drawing.new("Circle"),
            Square = Drawing.new("Square"),
            Triangle = Drawing.new("Triangle"),
            HeartLines = {},
        },
        LTPLine = Drawing.new("Line"),
    }

    FOVVisuals.Shapes.Circle.NumSides = 60
    FOVVisuals.Shapes.Circle.Filled = false
    FOVVisuals.Shapes.Circle.Visible = false

    FOVVisuals.Shapes.Square.Filled = false
    FOVVisuals.Shapes.Square.Visible = false

    FOVVisuals.Shapes.Triangle.Filled = false
    FOVVisuals.Shapes.Triangle.Visible = false

    FOVVisuals.LTPLine.Visible = false

    function FOVVisuals.RegisterUI(tab, Components)
        local fovSec = tab.AddSection(2, "FOV Settings")
        Components.AddToggle(fovSec, "Draw FOV", "AimFOV")
        Components.AddDropdown(fovSec, "FOV Shape", {"Circle", "Square", "Triangle", "Heart"}, "AimFOVShape", false)
        Components.AddDropdown(fovSec, "FOV Style", {"Center", "Mouse"}, "AimFOVStyle", false)
        Components.AddSlider(fovSec, "FOV Radius", 0.001, 800, "AimFOVRadius", false)
        Components.AddSlider(fovSec, "FOV Thickness", 0.001, 10, "AimFOVThickness", true)
        Components.AddSlider(fovSec, "FOV Opacity", 0.001, 10, "AimFOVTransparency", true)
        Components.AddColorPicker(fovSec, "FOV Color", "AimFOVColor")

        local lineSec = tab.AddSection(2, "Target Visuals")
        Components.AddToggle(lineSec, "Target Line", "AimTargetLine")
        Components.AddColorPicker(lineSec, "Line Color", "AimTargetLineColor")
        Components.AddSlider(lineSec, "Line Width", 0.001, 5, "AimTargetLineWidth", true)
        Components.AddSlider(lineSec, "Line Opacity", 0.001, 10, "AimTargetLineOpacity", true)
    end

    function FOVVisuals.Update()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local screen = cam.ViewportSize

        for _, s in pairs(FOVVisuals.Shapes) do
            if type(s) == "table" then
                for _, l in pairs(s) do l.Visible = false end
            elseif s then
                s.Visible = false
            end
        end

        if Settings.AimFOV then
            local center = (Settings.AimFOVStyle == "Mouse") and UserInputService:GetMouseLocation() or (screen / 2)
            local rad = Settings.AimFOVRadius
            local col = Settings.AimFOVColor
            local transp = 1 - (Settings.AimFOVTransparency / 10)
            local thick = Settings.AimFOVThickness

            if Settings.AimFOVShape == "Circle" then
                local s = FOVVisuals.Shapes.Circle
                s.Visible = true
                s.Position = center
                s.Radius = rad
                s.Color = col
                s.Transparency = transp
                s.Thickness = thick
            elseif Settings.AimFOVShape == "Square" then
                local s = FOVVisuals.Shapes.Square
                s.Visible = true
                s.Color = col
                s.Transparency = transp
                s.Thickness = thick
                s.Size = Vector2.new(rad * 2, rad * 2)
                s.Position = center - Vector2.new(rad, rad)
            elseif Settings.AimFOVShape == "Triangle" then
                local s = FOVVisuals.Shapes.Triangle
                s.Visible = true
                s.Color = col
                s.Transparency = transp
                s.Thickness = thick
                s.PointA = center - Vector2.new(0, rad)
                s.PointB = center + Vector2.new(rad * 0.866, rad * 0.5)
                s.PointC = center + Vector2.new(-rad * 0.866, rad * 0.5)
            elseif Settings.AimFOVShape == "Heart" then
                local numPoints = 40
                local points = {}
                for i = 0, numPoints do
                    local t = (i / numPoints) * (math.pi * 2)
                    local x = 16 * math.sin(t) ^ 3
                    local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
                    local scale = rad / 16
                    table.insert(points, center + Vector2.new(x * scale, -y * scale))
                end

                for i = 1, #points - 1 do
                    local l = FOVVisuals.Shapes.HeartLines[i]
                    if not l then
                        l = Drawing.new("Line")
                        FOVVisuals.Shapes.HeartLines[i] = l
                    end
                    l.Visible = true
                    l.Color = col
                    l.Thickness = thick
                    l.Transparency = transp
                    l.From = points[i]
                    l.To = points[i + 1]
                end
                local last = FOVVisuals.Shapes.HeartLines[#points]
                if not last then
                    last = Drawing.new("Line")
                    FOVVisuals.Shapes.HeartLines[#points] = last
                end
                last.Visible = true
                last.Color = col
                last.Thickness = thick
                last.Transparency = transp
                last.From = points[#points]
                last.To = points[1]
                for i = #points + 1, #FOVVisuals.Shapes.HeartLines do
                    FOVVisuals.Shapes.HeartLines[i].Visible = false
                end
            end
        end

        -- Target Lock Line
        local activeTarget = State.PotentialTarget
        if Settings.AimAssist and Settings.AimSticky then
            if State.TargetLock then
                activeTarget = State.TargetLock
            elseif State.StickyTarget then
                activeTarget = State.StickyTarget
            end
        end

        FOVVisuals.LTPLine.Visible = false
        if Settings.AimTargetLine and activeTarget and activeTarget.Parent then
            local targetPos = activeTarget.Position
            if Settings.AimPredictionEnabled then
                local vel = activeTarget.Velocity or Vector3.new(0, 0, 0)
                local root = activeTarget.Parent:FindFirstChild("HumanoidRootPart")
                if root then vel = root.Velocity end
                local pVal = (tonumber(Settings.AimPredictionVal) or 1) / 10
                targetPos = targetPos + (vel * pVal)
            end

            local vec, onScreen = cam:WorldToViewportPoint(targetPos)
            if onScreen then
                local origin = (Settings.AimFOVStyle == "Mouse") and UserInputService:GetMouseLocation() or (screen / 2)
                FOVVisuals.LTPLine.Visible = true
                FOVVisuals.LTPLine.From = origin
                FOVVisuals.LTPLine.To = Vector2.new(vec.X, vec.Y)
                FOVVisuals.LTPLine.Color = Settings.AimTargetLineColor
                FOVVisuals.LTPLine.Thickness = Settings.AimTargetLineWidth
                FOVVisuals.LTPLine.Transparency = 1 - (Settings.AimTargetLineOpacity / 10)
            end
        end
    end

    function FOVVisuals.Cleanup()
        pcall(function() FOVVisuals.Shapes.Circle:Remove() end)
        pcall(function() FOVVisuals.Shapes.Square:Remove() end)
        pcall(function() FOVVisuals.Shapes.Triangle:Remove() end)
        for _, l in pairs(FOVVisuals.Shapes.HeartLines) do
            pcall(function() l:Remove() end)
        end
        pcall(function() FOVVisuals.LTPLine:Remove() end)
    end

    return FOVVisuals
end
