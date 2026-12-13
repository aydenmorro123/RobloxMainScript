-- Features/Combat/Targeting.lua
-- Shared target discovery, health, visibility raycast, and crosshair proximity helpers

return function(Ctx)
    local Players = Ctx.Services.Players
    local LocalPlayer = Ctx.Services.LocalPlayer
    local UserInputService = Ctx.Services.UserInputService
    local Settings = Ctx.Settings

    local Targeting = {}

    function Targeting.GetHealth(model)
        if not model then return 0, 100 end
        local hum = model:FindFirstChild("Humanoid")
        if not hum then return 0, 100 end
        local hp = math.max(0, hum.Health)
        local max = math.max(1, hum.MaxHealth)
        return hp, max
    end

    function Targeting.IsVisible(part, ignoreList)
        if not part then return false end
        local cam = workspace.CurrentCamera
        if not cam then return false end
        local origin = cam.CFrame.Position
        local direction = part.Position - origin
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = ignoreList or {LocalPlayer.Character, cam}
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.IgnoreWater = true
        local result = workspace:Raycast(origin, direction, params)
        if result then
            return result.Instance:IsDescendantOf(part.Parent)
        end
        return true
    end

    function Targeting.GetTargets()
        local targets = {}
        local function CheckTeam(plr)
            if not Settings.TeamCheck then return true end
            if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then return false end
            return true
        end

        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and CheckTeam(plr) then
                table.insert(targets, {
                    Root = plr.Character,
                    Type = "Player",
                    Name = plr.DisplayName,
                    RealName = plr.Name,
                    Instance = plr.Character,
                })
            end
        end

        if Settings.TargetNPCs then
            for _, folder in pairs(workspace:GetChildren()) do
                if folder.Name == "Hostile" or folder.Name == "Civilian" then
                    if folder:IsA("Model") and folder:FindFirstChild("Humanoid") then
                        table.insert(targets, {
                            Root = folder,
                            Type = "NPC",
                            Name = folder.Name,
                            RealName = folder.Name,
                            Instance = folder,
                        })
                    else
                        for _, npc in pairs(folder:GetChildren()) do
                            if npc:IsA("Model") and npc:FindFirstChild("Humanoid") then
                                table.insert(targets, {
                                    Root = npc,
                                    Type = "NPC",
                                    Name = folder.Name,
                                    RealName = npc.Name,
                                    Instance = npc,
                                })
                            end
                        end
                    end
                end
            end
        end

        return targets
    end

    function Targeting.GetClosestPlayerToCrosshair()
        local cam = workspace.CurrentCamera
        if not cam then return nil end

        local bestPlr = nil
        local bestDist = Settings.AimFOVRadius
        local mouse = UserInputService:GetMouseLocation()
        local origin = (Settings.AimFOVStyle == "Mouse") and mouse or (cam.ViewportSize / 2)
        local targets = Targeting.GetTargets()

        for _, entry in pairs(targets) do
            if entry.Type == "Player" or (entry.Type == "NPC" and Settings.TargetNPCs) then
                local char = entry.Root
                local part = char:FindFirstChild(Settings.AimPart)
                local hum = char:FindFirstChild("Humanoid")
                if part and hum and hum.Health > 0 then
                    local canLock = true
                    if Settings.AimVisibleCheck and not Targeting.IsVisible(part) then
                        canLock = false
                    end
                    if canLock then
                        local vec, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local dist = (Vector2.new(vec.X, vec.Y) - origin).Magnitude
                            if dist < bestDist then
                                bestPlr = part
                                bestDist = dist
                            end
                        end
                    end
                end
            end
        end

        return bestPlr
    end

    return Targeting
end
