-- Features/Misc/Snow.lua
-- Parallax snowfall Drawing effect

return function(Ctx)
    local Settings = Ctx.Settings

    local Snow = {
        Flakes = {},
    }

    function Snow.RegisterUI(tab, Components)
        -- Adds Snow toggle into the Ambience section or its own toggle if called independently
        local snowSec = tab.AddSection(1, "Weather", "Main")
        Components.AddToggle(snowSec, "Snow", "SnowEnabled")
    end

    function Snow.Update(deltaTime)
        local cam = workspace.CurrentCamera
        if not cam then return end

        if Settings.SnowEnabled then
            local screen = cam.ViewportSize
            if #Snow.Flakes < 200 then
                local s = Drawing.new("Circle")
                s.Filled = true
                s.Color = Color3.new(1, 1, 1)
                local depth = math.random() * 0.8 + 0.2
                s.Radius = math.floor(depth * 3) + 1
                s.Transparency = depth * 0.8
                s.Position = Vector2.new(math.random(0, screen.X), math.random(-screen.Y, -10))

                table.insert(Snow.Flakes, {
                    Obj = s,
                    Speed = 20 + (depth * 50),
                    Depth = depth,
                    X = s.Position.X,
                    Y = s.Position.Y,
                    SwayOffset = math.random(0, 100),
                })
            end

            for _, flake in pairs(Snow.Flakes) do
                flake.Obj.Visible = true
                flake.Y = flake.Y + (flake.Speed * deltaTime)
                flake.X = flake.X + (math.sin(tick() + flake.SwayOffset) * flake.Depth * 0.5)
                flake.Obj.Position = Vector2.new(flake.X, flake.Y)
                if flake.Y > screen.Y then
                    flake.Y = -10
                    flake.X = math.random(0, screen.X)
                end
            end
        else
            if #Snow.Flakes > 0 then
                for _, flake in pairs(Snow.Flakes) do
                    pcall(function() flake.Obj:Remove() end)
                end
                Snow.Flakes = {}
            end
        end
    end

    function Snow.Cleanup()
        for _, flake in pairs(Snow.Flakes) do
            pcall(function() flake.Obj:Remove() end)
        end
        Snow.Flakes = {}
    end

    return Snow
end
