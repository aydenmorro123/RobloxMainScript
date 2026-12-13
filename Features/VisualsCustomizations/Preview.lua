-- Features/VisualsCustomizations/Preview.lua
-- Live 2D/3D ViewportFrame ESP Preview docked next to the main menu window

return function(Ctx, Theme, Window, Targeting)
    local LocalPlayer = Ctx.Services.LocalPlayer
    local GuiService = Ctx.Services.GuiService
    local Settings = Ctx.Settings
    local State = Ctx.State
    local C = Theme.Colors

    local Preview = {
        Gui = nil,
        Container = nil,
        Frame = nil,
        Model = nil,
        Cam = nil,
        ToggleBtn = nil,
        BoxLines = {},
        BoxFill = nil,
        HeadCircle = nil,
        SkelLines = {},
        HealthBarOutline = nil,
        HealthBarBg = nil,
        HealthBarFill = nil,
        HealthText = nil,
        NameText = nil,
        DistText = nil,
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

    local function HideDrawings()
        for _, l in pairs(Preview.BoxLines) do l.Visible = false end
        for _, l in pairs(Preview.SkelLines) do l.Visible = false end
        if Preview.BoxFill then Preview.BoxFill.Visible = false end
        if Preview.HeadCircle then Preview.HeadCircle.Visible = false end
        if Preview.HealthBarOutline then Preview.HealthBarOutline.Visible = false end
        if Preview.HealthBarBg then Preview.HealthBarBg.Visible = false end
        if Preview.HealthBarFill then Preview.HealthBarFill.Visible = false end
        if Preview.HealthText then Preview.HealthText.Visible = false end
        if Preview.NameText then Preview.NameText.Visible = false end
        if Preview.DistText then Preview.DistText.Visible = false end
    end

    local function DestroyGui()
        if Preview.Gui then
            Preview.Gui:Destroy()
            Preview.Gui = nil
            Preview.Container = nil
            Preview.Frame = nil
            Preview.Model = nil
            Preview.Cam = nil
            Preview.ToggleBtn = nil
        end
    end

    function Preview.Update()
        HideDrawings()

        local winPos, winSize, winVisible = Window.GetBounds()
        if not (Settings.VisualsPreview and Settings.VisualsEnabled and State.MenuVisible and winVisible) then
            DestroyGui()
            return
        end

        if not Preview.Gui then
            local gui = Theme.Create("ScreenGui", {
                Name = "SilentHub_Preview",
                ResetOnSpawn = false,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                IgnoreGuiInset = true,
            }, Theme.GetGuiParent())

            local container = Theme.Create("Frame", {
                Size = UDim2.new(0, 270, 0, 390),
                BackgroundColor3 = C.Sidebar,
                BorderSizePixel = 0,
                ZIndex = 1,
            }, gui)
            Theme.Corner(container, 12)
            Theme.Stroke(container, Settings.UIBorderColor or C.Border, Settings.UIBorderThickness or 2, 0)

            Theme.Create("TextLabel", {
                Size = UDim2.new(1, -20, 0, 30),
                Position = UDim2.new(0, 12, 0, 4),
                BackgroundTransparency = 1,
                Text = "ESP PREVIEW",
                Font = Theme.Fonts.Bold,
                TextSize = 11,
                TextColor3 = C.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 2,
            }, container)

            local toggleBtn = Theme.Create("TextButton", {
                Size = UDim2.new(0, 68, 0, 22),
                Position = UDim2.new(1, -78, 0, 8),
                BackgroundColor3 = C.ControlBg,
                Text = State.PreviewMode3D and "3D View" or "2D View",
                Font = Theme.Fonts.Semi,
                TextSize = 11,
                TextColor3 = C.Accent,
                AutoButtonColor = false,
                ZIndex = 3,
            }, container)
            Theme.Corner(toggleBtn, 6)
            Theme.Stroke(toggleBtn, C.Border, 1, 0.3)

            toggleBtn.MouseButton1Click:Connect(function()
                State.PreviewMode3D = not State.PreviewMode3D
                toggleBtn.Text = State.PreviewMode3D and "3D View" or "2D View"
            end)

            local frame = Theme.Create("ViewportFrame", {
                Size = UDim2.new(1, -16, 1, -46),
                Position = UDim2.new(0, 8, 0, 38),
                BackgroundColor3 = C.Background,
                BorderSizePixel = 0,
                ZIndex = 2,
            }, container)
            Theme.Corner(frame, 8)

            local cam = Instance.new("Camera")
            cam.Parent = frame
            cam.FieldOfView = 50
            frame.CurrentCamera = cam

            Preview.Gui = gui
            Preview.Container = container
            Preview.Frame = frame
            Preview.Cam = cam
            Preview.ToggleBtn = toggleBtn
        end

        Preview.Container.Position = UDim2.new(0, winPos.X + winSize.X + 14, 0, winPos.Y)

        if not Preview.Model or not Preview.Model.Parent then
            if LocalPlayer.Character then
                LocalPlayer.Character.Archivable = true
                local clone = LocalPlayer.Character:Clone()
                clone.Name = "PreviewChar"
                for _, v in pairs(clone:GetDescendants()) do
                    if v:IsA("Script") or v:IsA("LocalScript") or v:IsA("Sound") or v:IsA("Animate") then
                        v:Destroy()
                    elseif v:IsA("BasePart") then
                        v.Anchored = true
                        v.CanCollide = false
                        v.Material = Enum.Material.SmoothPlastic
                    end
                end
                clone.Parent = Preview.Frame
                Preview.Model = clone
            end
        end

        local char = Preview.Model
        if not char then return end

        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
        if not root then return end

        local realChar = LocalPlayer.Character
        local realRoot = realChar and (realChar:FindFirstChild("HumanoidRootPart") or realChar:FindFirstChild("Torso"))

        if Settings.VisualsLivePreview and realChar and realRoot then
            for _, part in pairs(realChar:GetChildren()) do
                if part:IsA("BasePart") and char:FindFirstChild(part.Name) then
                    local relCF = realRoot.CFrame:Inverse() * part.CFrame
                    char[part.Name].CFrame = CFrame.new(0, 0, 0) * relCF
                end
            end
        else
            char:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(180), 0))
        end

        if State.PreviewMode3D then
            local rot = tick() * 0.5
            local radius = 14
            Preview.Cam.CFrame = CFrame.new(Vector3.new(math.sin(rot) * radius, 2, math.cos(rot) * radius), Vector3.new(0, 0, 0))
        else
            Preview.Cam.CFrame = CFrame.new(Vector3.new(0, 1, 14), Vector3.new(0, 0, 0))
        end

        local function ToScreen(pos3D)
            local vPos = Preview.Cam:WorldToViewportPoint(pos3D)
            local vSize = Preview.Cam.ViewportSize
            local fSize = Preview.Frame.AbsoluteSize
            local scaledX = (vPos.X / vSize.X) * fSize.X
            local scaledY = (vPos.Y / vSize.Y) * fSize.Y
            local guiInset = GuiService:GetGuiInset()
            return Preview.Frame.AbsolutePosition + Vector2.new(scaledX, scaledY) + guiInset, true
        end

        local cframe, size = char:GetBoundingBox()
        local top, tVis = ToScreen(cframe.Position + Vector3.new(0, size.Y / 2, 0))
        local bot, bVis = ToScreen(cframe.Position - Vector3.new(0, size.Y / 2, 0))

        if not (tVis and bVis) then return end

        local height = math.abs(top.Y - bot.Y) + 4
        local width = (height * 0.6) + 4
        local boxSize = Vector2.new(width, height)
        local center = ToScreen(cframe.Position)
        local boxPos = Vector2.new(center.X - width / 2, center.Y - height / 2)

        local col = Settings.BoxColor
        local transp = 1 - (Settings.BoxTransparency / 10)

        if Settings.BoxFilled then
            if not Preview.BoxFill then Preview.BoxFill = Drawing.new("Square") end
            local bf = Preview.BoxFill
            bf.Visible = true
            bf.Size = boxSize
            bf.Position = boxPos
            bf.Color = Settings.BoxFilledColor
            bf.Transparency = 1 - (Settings.BoxFillTransparency / 10)
            bf.Filled = true
            bf.ZIndex = 299
        end

        if Settings.BoxEnabled then
            if Settings.BoxStyle == "2D" then
                local pts = {
                    {boxPos, boxPos + Vector2.new(boxSize.X, 0)},
                    {boxPos + Vector2.new(boxSize.X, 0), boxPos + boxSize},
                    {boxPos + boxSize, boxPos + Vector2.new(0, boxSize.Y)},
                    {boxPos + Vector2.new(0, boxSize.Y), boxPos},
                }
                for i, pair in ipairs(pts) do
                    local l = Preview.BoxLines[i] or NewLine(col)
                    Preview.BoxLines[i] = l
                    l.From = pair[1]; l.To = pair[2]
                    l.Visible = true; l.Color = col; l.Thickness = Settings.BoxThickness
                    l.Transparency = transp; l.ZIndex = 300
                end
                for i = 5, #Preview.BoxLines do Preview.BoxLines[i].Visible = false end
            elseif Settings.BoxStyle == "2D Corner" then
                local len = boxSize.X / 3
                local lines = {
                    {boxPos, boxPos + Vector2.new(len, 0)}, {boxPos, boxPos + Vector2.new(0, len)},
                    {boxPos + Vector2.new(boxSize.X, 0), boxPos + Vector2.new(boxSize.X - len, 0)}, {boxPos + Vector2.new(boxSize.X, 0), boxPos + Vector2.new(boxSize.X, len)},
                    {boxPos + Vector2.new(0, boxSize.Y), boxPos + Vector2.new(len, boxSize.Y)}, {boxPos + Vector2.new(0, boxSize.Y), boxPos + Vector2.new(0, boxSize.Y - len)},
                    {boxPos + boxSize, boxPos + boxSize - Vector2.new(len, 0)}, {boxPos + boxSize, boxPos + boxSize - Vector2.new(0, len)},
                }
                for i, pts in ipairs(lines) do
                    local l = Preview.BoxLines[i] or NewLine(col)
                    Preview.BoxLines[i] = l
                    l.From = pts[1]; l.To = pts[2]
                    l.Visible = true; l.Color = col; l.Thickness = Settings.BoxThickness
                    l.Transparency = transp; l.ZIndex = 300
                end
                for i = #lines + 1, #Preview.BoxLines do Preview.BoxLines[i].Visible = false end
            else
                local corners = GetBoxCorners(cframe, size)
                local sc = {}
                for _, c in pairs(corners) do
                    local s, v = ToScreen(c)
                    if v then table.insert(sc, s) end
                end
                if #sc == 8 then
                    local conn = {{1,2},{2,4},{4,3},{3,1},{5,6},{6,8},{8,7},{7,5},{1,5},{2,6},{3,7},{4,8}}
                    for i, cIdx in ipairs(conn) do
                        local l = Preview.BoxLines[i] or NewLine(col)
                        Preview.BoxLines[i] = l
                        l.From = sc[cIdx[1]]; l.To = sc[cIdx[2]]
                        l.Visible = true; l.Color = col; l.Thickness = Settings.BoxThickness
                        l.Transparency = transp; l.ZIndex = 300
                    end
                    for i = 13, #Preview.BoxLines do Preview.BoxLines[i].Visible = false end
                end
            end
        end

        if Settings.HealthEnabled then
            if not Preview.HealthBarOutline then
                Preview.HealthBarOutline = Drawing.new("Square"); Preview.HealthBarOutline.Filled = false; Preview.HealthBarOutline.ZIndex = 301; Preview.HealthBarOutline.Color = Color3.new(0, 0, 0)
                Preview.HealthBarBg = Drawing.new("Square"); Preview.HealthBarBg.Filled = true; Preview.HealthBarBg.ZIndex = 300; Preview.HealthBarBg.Color = Color3.fromRGB(40, 40, 40)
                Preview.HealthBarFill = Drawing.new("Square"); Preview.HealthBarFill.Filled = true; Preview.HealthBarFill.ZIndex = 302
                Preview.HealthText = Drawing.new("Text"); Preview.HealthText.Center = true; Preview.HealthText.ZIndex = 303
            end
            local hp, maxHp = Targeting.GetHealth(char)
            local hPercent = math.clamp(hp / maxHp, 0, 1)
            local hCol = Settings.HealthLow:Lerp(Settings.HealthHigh, hPercent)

            if Settings.HealthStyle == "Bar" then
                Preview.HealthText.Visible = false
                local bw = 3
                local bh = boxSize.Y * hPercent
                local pos = Settings.HealthPos
                if pos == "Top" or pos == "Bottom" then pos = "Left" end
                local xOff = (pos == "Right") and (boxSize.X + 2) or (-2 - bw)

                Preview.HealthBarBg.Visible = true; Preview.HealthBarBg.Size = Vector2.new(bw, boxSize.Y); Preview.HealthBarBg.Position = boxPos + Vector2.new(xOff, 0)
                Preview.HealthBarOutline.Visible = true; Preview.HealthBarOutline.Size = Vector2.new(bw + 2, boxSize.Y + 2); Preview.HealthBarOutline.Position = boxPos + Vector2.new(xOff - 1, -1)
                Preview.HealthBarFill.Visible = true; Preview.HealthBarFill.Size = Vector2.new(bw, bh); Preview.HealthBarFill.Position = boxPos + Vector2.new(xOff, boxSize.Y - bh); Preview.HealthBarFill.Color = hCol
            else
                Preview.HealthBarBg.Visible = false; Preview.HealthBarOutline.Visible = false; Preview.HealthBarFill.Visible = false
                Preview.HealthText.Visible = true
                Preview.HealthText.Text = (Settings.HealthStyle == "Percent") and (math.floor(hPercent * 100) .. "%") or tostring(math.floor(hp))
                Preview.HealthText.Color = hCol; Preview.HealthText.Font = 0; Preview.HealthText.Size = 14
                local txtPos = boxPos
                if Settings.HealthPos == "Top" then txtPos = boxPos + Vector2.new(boxSize.X / 2, -18)
                elseif Settings.HealthPos == "Bottom" then txtPos = boxPos + Vector2.new(boxSize.X / 2, boxSize.Y + 2)
                elseif Settings.HealthPos == "Left" then txtPos = boxPos + Vector2.new(-20, boxSize.Y / 2 - 7)
                else txtPos = boxPos + Vector2.new(boxSize.X + 20, boxSize.Y / 2 - 7) end
                Preview.HealthText.Position = txtPos
            end
        end

        local function DrawPrevText(obj, settingName, text, textCol, posSetting, isName)
            if Settings[settingName] then
                if not obj then
                    obj = Drawing.new("Text"); obj.Center = true; obj.ZIndex = 303
                    if isName then Preview.NameText = obj else Preview.DistText = obj end
                end
                obj.Visible = true; obj.Text = text; obj.Color = textCol; obj.Size = 14
                obj.Font = GetFontID(isName and Settings.NameFont or Settings.DistFont)
                obj.Transparency = isName and (1 - (Settings.NameTransparency / 10)) or (1 - (Settings.DistTransparency / 10))
                local yOff = 0
                if Settings[posSetting] == "Top" then
                    yOff = -18
                    if Settings.NameEnabled and Settings.NamePos == "Top" and not isName then yOff = yOff - 14 end
                else
                    yOff = boxSize.Y + 4
                    if Settings.NameEnabled and Settings.NamePos == "Bottom" and not isName then yOff = yOff + 14 end
                end
                obj.Position = boxPos + Vector2.new(boxSize.X / 2, yOff)
            elseif obj then
                obj.Visible = false
            end
        end

        local nStr = (Settings.NameStyle == "Display") and LocalPlayer.DisplayName or LocalPlayer.Name
        DrawPrevText(Preview.NameText, "NameEnabled", nStr, Settings.NameColor, "NamePos", true)
        DrawPrevText(Preview.DistText, "DistEnabled", "14m", Settings.DistColor, "DistPos", false)

        if Settings.SkelEnabled then
            local function PLine(p1, p2, idx)
                local l = Preview.SkelLines[idx] or NewLine(Settings.SkelColor)
                local vp1, o1 = ToScreen(p1)
                local vp2, o2 = ToScreen(p2)
                if o1 and o2 then
                    l.Visible = true; l.From = vp1; l.To = vp2
                    l.Color = Settings.SkelColor; l.Thickness = Settings.SkelThickness
                    l.Transparency = 1 - (Settings.SkelTransparency / 10); l.ZIndex = 300
                    Preview.SkelLines[idx] = l
                    return idx + 1
                end
                return idx
            end

            local idx = 1
            if char:FindFirstChild("UpperTorso") then
                local links = {
                    {"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
                    {"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"},
                    {"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"},
                    {"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"},
                    {"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"},
                }
                for _, lnk in ipairs(links) do
                    local a, b = char:FindFirstChild(lnk[1]), char:FindFirstChild(lnk[2])
                    if a and b then idx = PLine(a.Position, b.Position, idx) end
                end
            else
                local t = char:FindFirstChild("Torso")
                local h = char:FindFirstChild("Head")
                if t and h then
                    local c = t.CFrame; local s = t.Size
                    local neck = h.Position - Vector3.new(0, h.Size.Y / 4, 0)
                    local torsoTop = c.Position + Vector3.new(0, s.Y / 2, 0)
                    local torsoBot = c.Position - Vector3.new(0, s.Y / 2, 0)
                    local lShldr = (c * CFrame.new(-s.X / 2 - 0.5, s.Y / 2 - 0.25, 0)).Position
                    local rShldr = (c * CFrame.new(s.X / 2 + 0.5, s.Y / 2 - 0.25, 0)).Position
                    local lHip = (c * CFrame.new(-0.5, -s.Y / 2, 0)).Position
                    local rHip = (c * CFrame.new(0.5, -s.Y / 2, 0)).Position
                    idx = PLine(neck, torsoTop, idx)
                    idx = PLine(torsoTop, torsoBot, idx)
                    idx = PLine(torsoTop, lShldr, idx)
                    idx = PLine(torsoTop, rShldr, idx)
                    if char:FindFirstChild("Left Arm") then idx = PLine(lShldr, (char["Left Arm"].CFrame * CFrame.new(0, -1, 0)).Position, idx) end
                    if char:FindFirstChild("Right Arm") then idx = PLine(rShldr, (char["Right Arm"].CFrame * CFrame.new(0, -1, 0)).Position, idx) end
                    idx = PLine(torsoBot, lHip, idx)
                    idx = PLine(torsoBot, rHip, idx)
                    if char:FindFirstChild("Left Leg") then idx = PLine(lHip, (char["Left Leg"].CFrame * CFrame.new(0, -1, 0)).Position, idx) end
                    if char:FindFirstChild("Right Leg") then idx = PLine(rHip, (char["Right Leg"].CFrame * CFrame.new(0, -1, 0)).Position, idx) end
                end
            end
            for i = idx, #Preview.SkelLines do Preview.SkelLines[i].Visible = false end
        end

        if Settings.HeadCircleEnabled and char:FindFirstChild("Head") then
            local hPos, hOn = ToScreen(char.Head.Position)
            if hOn then
                if not Preview.HeadCircle then Preview.HeadCircle = Drawing.new("Circle") end
                local hc = Preview.HeadCircle
                hc.Visible = true
                hc.Color = Settings.HeadCircleColor
                hc.Position = hPos
                hc.Radius = (Settings.HeadCircleSize * 5) * 0.5
                hc.Thickness = Settings.HeadCircleThickness
                hc.Transparency = 1 - (Settings.HeadCircleTransparency / 10)
                hc.ZIndex = 300
            end
        end
    end

    function Preview.Cleanup()
        for _, l in pairs(Preview.BoxLines) do pcall(function() l:Remove() end) end
        for _, l in pairs(Preview.SkelLines) do pcall(function() l:Remove() end) end
        pcall(function() if Preview.BoxFill then Preview.BoxFill:Remove() end end)
        pcall(function() if Preview.HeadCircle then Preview.HeadCircle:Remove() end end)
        pcall(function() if Preview.HealthBarOutline then Preview.HealthBarOutline:Remove() end end)
        pcall(function() if Preview.HealthBarBg then Preview.HealthBarBg:Remove() end end)
        pcall(function() if Preview.HealthBarFill then Preview.HealthBarFill:Remove() end end)
        pcall(function() if Preview.HealthText then Preview.HealthText:Remove() end end)
        pcall(function() if Preview.NameText then Preview.NameText:Remove() end end)
        pcall(function() if Preview.DistText then Preview.DistText:Remove() end end)
        DestroyGui()
    end

    return Preview
end
