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
                Name = Theme.RandomString(12),
                ResetOnSpawn = false,
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                IgnoreGuiInset = true,
            }, Theme.GetGuiParent())
            Theme.ProtectGui(gui)

            local container = Theme.Create("Frame", {
                Size = UDim2.new(0, 270, 0, 390),
                BackgroundColor3 = C.Sidebar,
                BorderSizePixel = 0,
                ZIndex = 1,
            }, gui)
            Theme.Stroke(container, C.Border, 1, 0.25)

            Theme.Create("TextLabel", {
                Size = UDim2.new(1, -20, 0, 30),
                Position = UDim2.new(0, 12, 0, 4),
                BackgroundTransparency = 1,
                Text = "PREVIEW",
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

        -- Center on the right of the main UI (vertically even)
        local targetY = winPos.Y + (winSize.Y - 390) / 2
        Preview.Container.Position = UDim2.new(0, winPos.X + winSize.X + 14, 0, targetY)

        if not Preview.Model or not Preview.Model.Parent then
            if LocalPlayer.Character then
                LocalPlayer.Character.Archivable = true
                local clone = LocalPlayer.Character:Clone()
                clone.Name = Theme.RandomString(8)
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

        local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
        if not hrp then return end

        -- Camera positioning (slight angle)
        local camPos = hrp.Position + Vector3.new(0, 0, -6)
        local camCF = CFrame.new(camPos, hrp.Position)
        Preview.Cam.CFrame = camCF * CFrame.Angles(0, math.rad(15), 0)

        -- Draw ESP in 2D using ViewportFrame coordinates
        local vpPos = Preview.Frame.AbsolutePosition
        
        local cframe, size = char:GetBoundingBox()
        local topPos = cframe.Position + Vector3.new(0, size.Y / 2, 0)
        local botPos = cframe.Position - Vector3.new(0, size.Y / 2, 0)
        local top, tVis = Preview.Cam:WorldToViewportPoint(topPos)
        local bot, bVis = Preview.Cam:WorldToViewportPoint(botPos)

        if tVis and bVis then
            local height = math.abs(top.Y - bot.Y)
            local width = height * 0.6
            local boxSize = Vector2.new(width, height)
            local center = Preview.Cam:WorldToViewportPoint(cframe.Position)
            local boxPos = vpPos + Vector2.new(center.X - width / 2, center.Y - height / 2)

            -- Filled Box
            if Settings.BoxFilled then
                if not Preview.BoxFill then
                    Preview.BoxFill = Drawing.new("Square")
                    Preview.BoxFill.Filled = true
                end
                Preview.BoxFill.Visible = true
                Preview.BoxFill.Size = boxSize
                Preview.BoxFill.Position = boxPos
                Preview.BoxFill.Color = Settings.BoxFilledColor
                Preview.BoxFill.Transparency = 1 - (Settings.BoxFillTransparency / 10)
            end

            -- Box Outline
            if Settings.BoxEnabled then
                local col = Settings.BoxColor
                local transp = 1 - (Settings.BoxTransparency / 10)
                if not Preview.BoxLines[1] then
                    for i=1, 4 do Preview.BoxLines[i] = NewLine(col) end
                end
                local pts = {
                    {boxPos, boxPos + Vector2.new(boxSize.X, 0)},
                    {boxPos + Vector2.new(boxSize.X, 0), boxPos + boxSize},
                    {boxPos + boxSize, boxPos + Vector2.new(0, boxSize.Y)},
                    {boxPos + Vector2.new(0, boxSize.Y), boxPos},
                }
                for i, pair in ipairs(pts) do
                    local l = Preview.BoxLines[i]
                    l.From = pair[1]
                    l.To = pair[2]
                    l.Visible = true
                    l.Color = col
                    l.Thickness = Settings.BoxThickness
                    l.Transparency = transp
                end
            end

            -- Health Bar
            if Settings.HealthEnabled and Settings.HealthStyle == "Bar" then
                local bw = 3
                local bh = boxSize.Y -- Assume full health for preview
                local pos = Settings.HealthPos
                if pos == "Top" or pos == "Bottom" then pos = "Left" end
                local xOff = (pos == "Right") and (boxSize.X + 2) or (-2 - bw)

                if not Preview.HealthBarBg then
                    Preview.HealthBarBg = Drawing.new("Square")
                    Preview.HealthBarOutline = Drawing.new("Square")
                    Preview.HealthBarFill = Drawing.new("Square")
                end

                Preview.HealthBarBg.Visible = true
                Preview.HealthBarBg.Size = Vector2.new(bw, boxSize.Y)
                Preview.HealthBarBg.Position = boxPos + Vector2.new(xOff, 0)
                Preview.HealthBarBg.Color = Color3.fromRGB(40, 40, 40)
                Preview.HealthBarBg.Filled = true

                Preview.HealthBarOutline.Visible = true
                Preview.HealthBarOutline.Size = Vector2.new(bw + 2, boxSize.Y + 2)
                Preview.HealthBarOutline.Position = boxPos + Vector2.new(xOff - 1, -1)
                Preview.HealthBarOutline.Color = Color3.new(0, 0, 0)
                Preview.HealthBarOutline.Filled = false

                Preview.HealthBarFill.Visible = true
                Preview.HealthBarFill.Size = Vector2.new(bw, bh)
                Preview.HealthBarFill.Position = boxPos + Vector2.new(xOff, boxSize.Y - bh)
                Preview.HealthBarFill.Color = Settings.HealthHigh
                Preview.HealthBarFill.Filled = true
            end

            -- Name & Distance
            local function DrawTextESP(objName, enabled, text, colorSetting, transpSetting, fontSetting, posSetting)
                if enabled then
                    if not Preview[objName] then
                        Preview[objName] = Drawing.new("Text")
                    end
                    local obj = Preview[objName]
                    obj.Visible = true
                    obj.Text = text
                    obj.Color = Settings[colorSetting]
                    obj.Transparency = 1 - (Settings[transpSetting] / 10)
                    obj.Font = GetFontID(Settings[fontSetting])
                    obj.Center = true
                    local yOff = 0
                    if Settings[posSetting] == "Top" then
                        yOff = -18
                        if Settings.NameEnabled and Settings.NamePos == "Top" and objName ~= "NameText" then
                            yOff = yOff - 14
                        end
                    else
                        yOff = boxSize.Y + 4
                        if Settings.NameEnabled and Settings.NamePos == "Bottom" and objName ~= "NameText" then
                            yOff = yOff + 14
                        end
                    end
                    obj.Position = boxPos + Vector2.new(boxSize.X / 2, yOff)
                end
            end

            DrawTextESP("NameText", Settings.NameEnabled, "Preview", "NameColor", "NameTransparency", "NameFont", "NamePos")
            DrawTextESP("DistText", Settings.DistEnabled, "10m", "DistColor", "DistTransparency", "DistFont", "DistPos")
        end
    end

    function Preview.Cleanup()
        DestroyGui()
        for _, l in pairs(Preview.BoxLines) do pcall(function() l:Remove() end) end
        for _, l in pairs(Preview.SkelLines) do pcall(function() l:Remove() end) end
        if Preview.BoxFill then pcall(function() Preview.BoxFill:Remove() end) end
        if Preview.HeadCircle then pcall(function() Preview.HeadCircle:Remove() end) end
        if Preview.HealthBarOutline then pcall(function() Preview.HealthBarOutline:Remove() end) end
        if Preview.HealthBarBg then pcall(function() Preview.HealthBarBg:Remove() end) end
        if Preview.HealthBarFill then pcall(function() Preview.HealthBarFill:Remove() end) end
        if Preview.HealthText then pcall(function() Preview.HealthText:Remove() end) end
        if Preview.NameText then pcall(function() Preview.NameText:Remove() end) end
        if Preview.DistText then pcall(function() Preview.DistText:Remove() end) end
    end

    return Preview
end