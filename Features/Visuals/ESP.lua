-- Features/Visuals/ESP.lua
-- Drawing-based 2D/Corner/3D Box, Name, Health, Distance, Skeleton, Tracer, and Head Circle ESP

return function(Ctx, Targeting, Chams)
    local UserInputService = Ctx.Services.UserInputService
    local Settings = Ctx.Settings
    local State = Ctx.State

    local ESP = {
        Cache = {},
        BoundsCache = {},
    }

    local function GetFontID(name)
        if name == "UI" then return 0
        elseif name == "System" then return 1
        elseif name == "Plex" then return 2
        elseif name == "Monospace" then return 3
        end
        return 0
    end

    local function NewLine(color)
        local l = Drawing.new("Line")
        l.Visible = false
        l.Color = color or Color3.new(1, 1, 1)
        l.Thickness = 1
        l.Transparency = 1
        return l
    end

    local function CreateESPObj()
        return {
            BoxLines = {},
            BoxFill = Drawing.new("Square"),
            HealthText = Drawing.new("Text"),
            HealthBarOutline = Drawing.new("Square"),
            HealthBarBg = Drawing.new("Square"),
            HealthBarFill = Drawing.new("Square"),
            DistText = Drawing.new("Text"),
            NameText = Drawing.new("Text"),
            SkelLines = {},
            TracerLine = Drawing.new("Line"),
            HeadCircle = Drawing.new("Circle"),
            SmoothHealth = 100,
        }
    end

    local function HideESPObj(esp)
        for _, l in pairs(esp.BoxLines) do l.Visible = false end
        for _, l in pairs(esp.SkelLines) do l.Visible = false end
        esp.TracerLine.Visible = false
        esp.HeadCircle.Visible = false
        esp.BoxFill.Visible = false
        esp.HealthText.Visible = false
        esp.HealthBarOutline.Visible = false
        esp.HealthBarBg.Visible = false
        esp.HealthBarFill.Visible = false
        esp.DistText.Visible = false
        esp.NameText.Visible = false
    end

    local function DestroyESPObj(esp)
        for _, l in pairs(esp.BoxLines) do pcall(function() l:Remove() end) end
        for _, l in pairs(esp.SkelLines) do pcall(function() l:Remove() end) end
        pcall(function() esp.TracerLine:Remove() end)
        pcall(function() esp.HeadCircle:Remove() end)
        pcall(function() esp.BoxFill:Remove() end)
        pcall(function() esp.HealthText:Remove() end)
        pcall(function() esp.HealthBarOutline:Remove() end)
        pcall(function() esp.HealthBarBg:Remove() end)
        pcall(function() esp.HealthBarFill:Remove() end)
        pcall(function() esp.DistText:Remove() end)
        pcall(function() esp.NameText:Remove() end)
    end

    local function GetBoxCorners(cf, size)
        local corners = {}
        for x = -1, 1, 2 do
            for y = -1, 1, 2 do
                for z = -1, 1, 2 do
                    table.insert(corners, (cf * CFrame.new(size.X / 2 * x, size.Y / 2 * y, size.Z / 2 * z)).Position)
                end
            end
        end
        return corners
    end

    function ESP.RegisterUI(tab, Components)
        local globalSec = tab.AddSection(1, "Global & Preview", "Main")
        Components.AddToggle(globalSec, "Enable Visuals", "VisualsEnabled")
        Components.AddDropdown(globalSec, "3D Style", {"AABB", "Mesh", "Skeleton"}, "Box3DStyle", false)
        Components.AddToggle(globalSec, "Visuals Preview", "VisualsPreview")
        Components.AddToggle(globalSec, "Team Check", "TeamCheck")
        Components.AddToggle(globalSec, "Include NPCs", "TargetNPCs")

        local elemSec = tab.AddSection(1, "Elements", "Main")
        Components.AddToggle(elemSec, "Box", "BoxEnabled")
        Components.AddToggle(elemSec, "Filled Box", "BoxFilled")
        Components.AddToggle(elemSec, "Names", "NameEnabled")
        Components.AddToggle(elemSec, "Health", "HealthEnabled")
        Components.AddToggle(elemSec, "Distance", "DistEnabled")
        Components.AddToggle(elemSec, "Skeleton", "SkelEnabled")
        Components.AddToggle(elemSec, "Tracers", "TracerEnabled")
        Components.AddToggle(elemSec, "Head Circle", "HeadCircleEnabled")
    end

    function ESP.Update(deltaTime)
        local cam = workspace.CurrentCamera
        if not cam then return end

        State.RainbowHue = State.RainbowHue + (deltaTime * 0.5)
        if State.RainbowHue > 1 then State.RainbowHue = 0 end
        local rainbowColor = Color3.fromHSV(State.RainbowHue, 1, 1)

        local function GetColor(settingName, rainbowKey)
            if Settings.RainbowEnabled and table.find(Settings.RainbowSelections, rainbowKey) then
                return rainbowColor
            end
            return Settings[settingName]
        end

        for inst, esp in pairs(ESP.Cache) do
            if not inst or not inst.Parent then
                Chams.Clear(inst)
                DestroyESPObj(esp)
                ESP.Cache[inst] = nil
                ESP.BoundsCache[inst] = nil
            end
        end

        if not Settings.VisualsEnabled then
            for inst, esp in pairs(ESP.Cache) do
                HideESPObj(esp)
                Chams.Clear(inst)
            end
            return
        end

        local targets = Targeting.GetTargets()

        for _, entry in pairs(targets) do
            local instance = entry.Instance
            local char = entry.Root

            if not ESP.Cache[instance] then
                ESP.Cache[instance] = CreateESPObj()
                ESP.BoundsCache[instance] = nil
            end
            local esp = ESP.Cache[instance]

            local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
            local hum = char:FindFirstChild("Humanoid")
            local head = char:FindFirstChild("Head")

            local visible = false

            if char and hrp and hum and hum.Health > 0 then
                local dist = (cam.CFrame.Position - hrp.Position).Magnitude
                if dist <= Settings.VisualsLimit then
                    
                    -- Dynamic 3D Bounds Caching
                    local cframe, size
                    if Settings.Box3DStyle == "AABB" then
                        cframe, size = char:GetBoundingBox()
                    else
                        if not ESP.BoundsCache[instance] then
                            local min = Vector3.new(math.huge, math.huge, math.huge)
                            local max = Vector3.new(-math.huge, -math.huge, -math.huge)
                            local skeletonParts = {
                                ["Head"] = true, ["UpperTorso"] = true, ["LowerTorso"] = true,
                                ["LeftUpperArm"] = true, ["LeftLowerArm"] = true, ["LeftHand"] = true,
                                ["RightUpperArm"] = true, ["RightLowerArm"] = true, ["RightHand"] = true,
                                ["LeftUpperLeg"] = true, ["LeftLowerLeg"] = true, ["LeftFoot"] = true,
                                ["RightUpperLeg"] = true, ["RightLowerLeg"] = true, ["RightFoot"] = true,
                                ["Torso"] = true, ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true
                            }
                            for _, part in ipairs(char:GetDescendants()) do
                                if part:IsA("BasePart") then
                                    local include = true
                                    if Settings.Box3DStyle == "Skeleton" then
                                        include = skeletonParts[part.Name] == true
                                    end
                                    if include then
                                        local cf = part.CFrame
                                        local sz = part.Size
                                        for x = -1, 1, 2 do
                                            for y = -1, 1, 2 do
                                                for z = -1, 1, 2 do
                                                    local worldPos = (cf * CFrame.new(sz.X/2*x, sz.Y/2*y, sz.Z/2*z)).Position
                                                    min = Vector3.new(math.min(min.X, worldPos.X), math.min(min.Y, worldPos.Y), math.min(min.Z, worldPos.Z))
                                                    max = Vector3.new(math.max(max.X, worldPos.X), math.max(max.Y, worldPos.Y), math.max(max.Z, worldPos.Z))
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                            if min.X == math.huge then
                                -- Fallback if no parts found
                                local pos = char:GetPivot().Position
                                min = pos - Vector3.new(2, 3, 2)
                                max = pos + Vector3.new(2, 3, 2)
                            else
                                -- Add +2 on every side as requested
                                min = min - Vector3.new(2, 2, 2)
                                max = max + Vector3.new(2, 2, 2)
                            end
                            local center = (min + max) / 2
                            local sz = max - min
                            ESP.BoundsCache[instance] = {cf = CFrame.new(center), size = sz}
                        end
                        cframe = ESP.BoundsCache[instance].cf
                        size = ESP.BoundsCache[instance].size
                    end

                    local topPos = cframe.Position + Vector3.new(0, size.Y / 2, 0)
                    local botPos = cframe.Position - Vector3.new(0, size.Y / 2, 0)
                    local top, tVis = cam:WorldToViewportPoint(topPos)
                    local bot, bVis = cam:WorldToViewportPoint(botPos)

                    if tVis and bVis then
                        visible = true
                        local height = math.abs(top.Y - bot.Y)
                        local width = height * 0.6
                        local boxSize = Vector2.new(width, height)
                        local center = cam:WorldToViewportPoint(cframe.Position)
                        local boxPos = Vector2.new(center.X - width / 2, center.Y - height / 2)

                        -- Filled Box
                        esp.BoxFill.Visible = false
                        if Settings.BoxFilled then
                            esp.BoxFill.Visible = true
                            esp.BoxFill.Size = boxSize
                            esp.BoxFill.Position = boxPos
                            esp.BoxFill.Color = GetColor("BoxFilledColor", "Filled Box")
                            esp.BoxFill.Transparency = 1 - (Settings.BoxFillTransparency / 10)
                            esp.BoxFill.Filled = true
                        end

                        -- Box Outline
                        if Settings.BoxEnabled then
                            local col = GetColor("BoxColor", "Box")
                            local transp = 1 - (Settings.BoxTransparency / 10)

                            if Settings.BoxStyle == "2D" then
                                local pts = {
                                    {boxPos, boxPos + Vector2.new(boxSize.X, 0)},
                                    {boxPos + Vector2.new(boxSize.X, 0), boxPos + boxSize},
                                    {boxPos + boxSize, boxPos + Vector2.new(0, boxSize.Y)},
                                    {boxPos + Vector2.new(0, boxSize.Y), boxPos},
                                }
                                for i, pair in ipairs(pts) do
                                    local l = esp.BoxLines[i] or NewLine(col)
                                    esp.BoxLines[i] = l
                                    l.From = pair[1]; l.To = pair[2]
                                    l.Visible = true; l.Color = col
                                    l.Thickness = Settings.BoxThickness; l.Transparency = transp
                                end
                                for i = 5, #esp.BoxLines do esp.BoxLines[i].Visible = false end
                            elseif Settings.BoxStyle == "2D Corner" then
                                local len = boxSize.X / 3
                                local lines = {
                                    {boxPos, boxPos + Vector2.new(len, 0)},
                                    {boxPos, boxPos + Vector2.new(0, len)},
                                    {boxPos + Vector2.new(boxSize.X, 0), boxPos + Vector2.new(boxSize.X - len, 0)},
                                    {boxPos + Vector2.new(boxSize.X, 0), boxPos + Vector2.new(boxSize.X, len)},
                                    {boxPos + Vector2.new(0, boxSize.Y), boxPos + Vector2.new(len, boxSize.Y)},
                                    {boxPos + Vector2.new(0, boxSize.Y), boxPos + Vector2.new(0, boxSize.Y - len)},
                                    {boxPos + boxSize, boxPos + boxSize - Vector2.new(len, 0)},
                                    {boxPos + boxSize, boxPos + boxSize - Vector2.new(0, len)},
                                }
                                for i, pts in ipairs(lines) do
                                    local l = esp.BoxLines[i] or NewLine(col)
                                    esp.BoxLines[i] = l
                                    l.From = pts[1]; l.To = pts[2]
                                    l.Visible = true; l.Color = col
                                    l.Thickness = Settings.BoxThickness; l.Transparency = transp
                                end
                                for i = #lines + 1, #esp.BoxLines do esp.BoxLines[i].Visible = false end
                            else
                                local corners = GetBoxCorners(cframe, size)
                                local sc = {}
                                for _, c in pairs(corners) do
                                    local s, v = cam:WorldToViewportPoint(c)
                                    if v then table.insert(sc, Vector2.new(s.X, s.Y)) end
                                end
                                if #sc == 8 then
                                    local conn = {{1,2},{2,4},{4,3},{3,1},{5,6},{6,8},{8,7},{7,5},{1,5},{2,6},{3,7},{4,8}}
                                    for i, cIdx in ipairs(conn) do
                                        local l = esp.BoxLines[i] or NewLine(col)
                                        esp.BoxLines[i] = l
                                        l.From = sc[cIdx[1]]; l.To = sc[cIdx[2]]
                                        l.Visible = true; l.Color = col
                                        l.Thickness = Settings.BoxThickness; l.Transparency = transp
                                    end
                                else
                                    for _, l in pairs(esp.BoxLines) do l.Visible = false end
                                end
                            end
                        else
                            for _, l in pairs(esp.BoxLines) do l.Visible = false end
                        end

                        -- Tracer
                        if Settings.TracerEnabled then
                            local tPart = char:FindFirstChild(Settings.TracerEnd) or hrp
                            local tVec, tOn = cam:WorldToViewportPoint(tPart.Position)
                            if tOn then
                                local startPos
                                if Settings.TracerStart == "Center" then
                                    startPos = cam.ViewportSize / 2
                                elseif Settings.TracerStart == "Mouse" then
                                    startPos = UserInputService:GetMouseLocation()
                                elseif Settings.TracerStart == "Top" then
                                    startPos = Vector2.new(cam.ViewportSize.X / 2, 0)
                                else
                                    startPos = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
                                end

                                esp.TracerLine.Visible = true
                                esp.TracerLine.Color = GetColor("TracerColor", "Tracers")
                                esp.TracerLine.Thickness = Settings.TracerThickness
                                esp.TracerLine.From = startPos
                                esp.TracerLine.To = Vector2.new(tVec.X, tVec.Y)
                                esp.TracerLine.Transparency = 1 - (Settings.TracerTransparency / 10)
                            else
                                esp.TracerLine.Visible = false
                            end
                        else
                            esp.TracerLine.Visible = false
                        end

                        -- Head Circle
                        if Settings.HeadCircleEnabled and head then
                            local hVec, hOn = cam:WorldToViewportPoint(head.Position)
                            if hOn then
                                esp.HeadCircle.Visible = true
                                esp.HeadCircle.Color = GetColor("HeadCircleColor", "Head Circle")
                                esp.HeadCircle.Transparency = 1 - (Settings.HeadCircleTransparency / 10)
                                esp.HeadCircle.Thickness = Settings.HeadCircleThickness
                                esp.HeadCircle.Radius = (Settings.HeadCircleSize * 100) / dist
                                esp.HeadCircle.Position = Vector2.new(hVec.X, hVec.Y)
                            else
                                esp.HeadCircle.Visible = false
                            end
                        else
                            esp.HeadCircle.Visible = false
                        end

                        -- Health
                        if Settings.HealthEnabled then
                            local hp, maxHp = Targeting.GetHealth(char)
                            if Settings.HealthSmoothing then
                                esp.SmoothHealth = esp.SmoothHealth + (hp - esp.SmoothHealth) * 8 * deltaTime
                            else
                                esp.SmoothHealth = hp
                            end

                            local hPercent = math.clamp(esp.SmoothHealth / maxHp, 0, 1)
                            local col = Settings.HealthLow:Lerp(Settings.HealthHigh, hPercent)

                            if Settings.HealthStyle == "Bar" then
                                esp.HealthText.Visible = false
                                local bw = 3
                                local bh = boxSize.Y * hPercent
                                local pos = Settings.HealthPos
                                if pos == "Top" or pos == "Bottom" then pos = "Left" end
                                local xOff = (pos == "Right") and (boxSize.X + 2) or (-2 - bw)

                                esp.HealthBarBg.Visible = true
                                esp.HealthBarBg.Size = Vector2.new(bw, boxSize.Y)
                                esp.HealthBarBg.Position = boxPos + Vector2.new(xOff, 0)
                                esp.HealthBarBg.Color = Color3.fromRGB(40, 40, 40)
                                esp.HealthBarBg.Filled = true

                                esp.HealthBarOutline.Visible = true
                                esp.HealthBarOutline.Size = Vector2.new(bw + 2, boxSize.Y + 2)
                                esp.HealthBarOutline.Position = boxPos + Vector2.new(xOff - 1, -1)
                                esp.HealthBarOutline.Color = Color3.new(0, 0, 0)
                                esp.HealthBarOutline.Filled = false

                                esp.HealthBarFill.Visible = true
                                esp.HealthBarFill.Size = Vector2.new(bw, bh)
                                esp.HealthBarFill.Position = boxPos + Vector2.new(xOff, boxSize.Y - bh)
                                esp.HealthBarFill.Color = col
                                esp.HealthBarFill.Filled = true
                            else
                                esp.HealthBarOutline.Visible = false
                                esp.HealthBarFill.Visible = false
                                esp.HealthBarBg.Visible = false
                                esp.HealthText.Visible = true
                                esp.HealthText.Text = (Settings.HealthStyle == "Percent") and (math.floor(hPercent * 100) .. "%") or tostring(math.floor(esp.SmoothHealth))
                                esp.HealthText.Color = col
                                esp.HealthText.Center = true
                                local txtPos = boxPos
                                if Settings.HealthPos == "Top" then
                                    txtPos = boxPos + Vector2.new(boxSize.X / 2, -18)
                                elseif Settings.HealthPos == "Bottom" then
                                    txtPos = boxPos + Vector2.new(boxSize.X / 2, boxSize.Y + 2)
                                elseif Settings.HealthPos == "Left" then
                                    txtPos = boxPos + Vector2.new(-20, boxSize.Y / 2 - 7)
                                else
                                    txtPos = boxPos + Vector2.new(boxSize.X + 20, boxSize.Y / 2 - 7)
                                end
                                esp.HealthText.Position = txtPos
                            end
                        else
                            esp.HealthText.Visible = false
                            esp.HealthBarOutline.Visible = false
                            esp.HealthBarFill.Visible = false
                            esp.HealthBarBg.Visible = false
                        end

                        -- Name & Distance
                        local function DrawTextESP(obj, enabled, text, colorSetting, transpSetting, fontSetting, posSetting, rainbowKey)
                            if enabled then
                                local col = GetColor(colorSetting, rainbowKey)
                                local transp = 1 - (Settings[transpSetting] / 10)
                                obj.Visible = true
                                obj.Text = text
                                obj.Color = col
                                obj.Transparency = transp
                                obj.Font = GetFontID(Settings[fontSetting])
                                obj.Center = true
                                local yOff = 0
                                if Settings[posSetting] == "Top" then
                                    yOff = -18
                                    if Settings.NameEnabled and Settings.NamePos == "Top" and obj ~= esp.NameText then
                                        yOff = yOff - 14
                                    end
                                else
                                    yOff = boxSize.Y + 4
                                    if Settings.NameEnabled and Settings.NamePos == "Bottom" and obj ~= esp.NameText then
                                        yOff = yOff + 14
                                    end
                                end
                                obj.Position = boxPos + Vector2.new(boxSize.X / 2, yOff)
                            else
                                obj.Visible = false
                            end
                        end

                        local nameStr = (Settings.NameStyle == "Display") and entry.Name or entry.RealName
                        DrawTextESP(esp.NameText, Settings.NameEnabled, nameStr, "NameColor", "NameTransparency", "NameFont", "NamePos", "Names")

                        local distTxt
                        if Settings.DistStyle == "Meters" then
                            distTxt = math.floor(dist / 3.57) .. "m"
                        elseif Settings.DistStyle == "Feet" then
                            distTxt = math.floor(dist * 3.281) .. "ft"
                        else
                            distTxt = math.floor(dist) .. "st"
                        end
                        DrawTextESP(esp.DistText, Settings.DistEnabled, distTxt, "DistColor", "DistTransparency", "DistFont", "DistPos", "Distance")

                        -- Skeleton
                        if Settings.SkelEnabled then
                            local col = GetColor("SkelColor", "Skeleton")
                            local transp = 1 - (Settings.SkelTransparency / 10)

                            local function Line(p1, p2, idx)
                                local l = esp.SkelLines[idx] or NewLine(col)
                                esp.SkelLines[idx] = l
                                local vp1, o1 = cam:WorldToViewportPoint(p1)
                                local vp2, o2 = cam:WorldToViewportPoint(p2)
                                if o1 and o2 then
                                    l.Visible = true
                                    l.From = Vector2.new(vp1.X, vp1.Y)
                                    l.To = Vector2.new(vp2.X, vp2.Y)
                                    l.Color = col
                                    l.Thickness = Settings.SkelThickness
                                    l.Transparency = transp
                                    return true
                                else
                                    l.Visible = false
                                    return false
                                end
                            end

                            if hum.RigType == Enum.HumanoidRigType.R15 then
                                local links = {
                                    {"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
                                    {"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"},
                                    {"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"},
                                    {"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"},
                                    {"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"},
                                }
                                for i, lnk in ipairs(links) do
                                    local a, b = char:FindFirstChild(lnk[1]), char:FindFirstChild(lnk[2])
                                    if a and b then Line(a.Position, b.Position, i) end
                                end
                            else
                                local t = char:FindFirstChild("Torso")
                                local h = char:FindFirstChild("Head")
                                if t and h then
                                    local c = t.CFrame
                                    local s = t.Size
                                    local neck = h.Position - Vector3.new(0, h.Size.Y / 4, 0)
                                    local torsoTop = c.Position + Vector3.new(0, s.Y / 2, 0)
                                    local torsoBot = c.Position - Vector3.new(0, s.Y / 2, 0)
                                    local lShldr = (c * CFrame.new(-s.X / 2 - 0.5, s.Y / 2 - 0.25, 0)).Position
                                    local rShldr = (c * CFrame.new(s.X / 2 + 0.5, s.Y / 2 - 0.25, 0)).Position
                                    local lHip = (c * CFrame.new(-0.5, -s.Y / 2, 0)).Position
                                    local rHip = (c * CFrame.new(0.5, -s.Y / 2, 0)).Position

                                    local idx = 1
                                    Line(neck, torsoTop, idx); idx = idx + 1
                                    Line(torsoTop, torsoBot, idx); idx = idx + 1
                                    Line(torsoTop, lShldr, idx); idx = idx + 1
                                    Line(torsoTop, rShldr, idx); idx = idx + 1

                                    local la = char:FindFirstChild("Left Arm")
                                    if la then
                                        Line(lShldr, (la.CFrame * CFrame.new(0, -1, 0)).Position, idx); idx = idx + 1
                                    end
                                    local ra = char:FindFirstChild("Right Arm")
                                    if ra then
                                        Line(rShldr, (ra.CFrame * CFrame.new(0, -1, 0)).Position, idx); idx = idx + 1
                                    end

                                    Line(torsoBot, lHip, idx); idx = idx + 1
                                    Line(torsoBot, rHip, idx); idx = idx + 1

                                    local ll = char:FindFirstChild("Left Leg")
                                    if ll then
                                        Line(lHip, (ll.CFrame * CFrame.new(0, -1, 0)).Position, idx); idx = idx + 1
                                    end
                                    local rl = char:FindFirstChild("Right Leg")
                                    if rl then
                                        Line(rHip, (rl.CFrame * CFrame.new(0, -1, 0)).Position, idx); idx = idx + 1
                                    end
                                end
                            end
                        else
                            for _, l in pairs(esp.SkelLines) do l.Visible = false end
                        end

                        Chams.UpdateTarget(instance, char, head, hrp)
                    else
                        visible = false
                    end
                else
                    visible = false
                end
            else
                visible = false
            end

            if not visible then
                HideESPObj(esp)
                Chams.Clear(instance)
            end
        end
    end

    function ESP.Cleanup()
        for inst, esp in pairs(ESP.Cache) do
            DestroyESPObj(esp)
            Chams.Clear(inst)
        end
        ESP.Cache = {}
        ESP.BoundsCache = {}
    end

    return ESP
end