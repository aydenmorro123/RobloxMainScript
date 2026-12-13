-- UI/ColorPicker.lua
-- Modern floating HSV + Quick-Palette Color Picker modal

return function(Ctx, Theme)
    local UserInputService = Ctx.Services.UserInputService
    local C = Theme.Colors

    local Picker = {
        ActiveCallback = nil,
        ActiveSetting = nil,
        Hue = 0,
        Sat = 1,
        Val = 1,
        IsOpen = false,
    }

    function Picker.Init(screenGui)
        local modal = Theme.Create("Frame", {
            Name = "ColorPickerModal",
            Size = UDim2.new(0, 250, 0, 310),
            Position = UDim2.new(0, 740, 0, 140),
            BackgroundColor3 = C.Sidebar,
            Visible = false,
            ZIndex = 50,
        }, screenGui)
        Theme.Corner(modal, 10)
        local modalStroke = Theme.Stroke(modal, C.Border, 1.5, 0)

        -- Header
        local header = Theme.Create("Frame", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = C.Header,
            BorderSizePixel = 0,
            ZIndex = 51,
        }, modal)
        Theme.Corner(header, 10)
        Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 10),
            Position = UDim2.new(0, 0, 1, -10),
            BackgroundColor3 = C.Header,
            BorderSizePixel = 0,
            ZIndex = 51,
        }, header)

        local titleLbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = "Color Picker",
            Font = Theme.Fonts.Semi,
            TextSize = 13,
            TextColor3 = C.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 52,
        }, header)

        local closeBtn = Theme.Create("TextButton", {
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(1, -29, 0.5, -12),
            BackgroundColor3 = C.ControlBg,
            Text = "×",
            Font = Theme.Fonts.Bold,
            TextSize = 16,
            TextColor3 = C.TextSecondary,
            AutoButtonColor = false,
            ZIndex = 52,
        }, header)
        Theme.Corner(closeBtn, 6)

        Theme.MakeDraggable(header, modal)

        -- SV Canvas (White -> Hue horizontally, Transparent -> Black vertically)
        local svBox = Theme.Create("Frame", {
            Name = "SVBox",
            Size = UDim2.new(1, -24, 0, 130),
            Position = UDim2.new(0, 12, 0, 44),
            BackgroundColor3 = Color3.fromHSV(0, 1, 1),
            ClipsDescendants = true,
            ZIndex = 51,
        }, modal)
        Theme.Corner(svBox, 6)
        Theme.Stroke(svBox, C.Border, 1, 0.3)

        local whiteOverlay = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 52,
        }, svBox)
        Theme.Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, whiteOverlay)

        local blackOverlay = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            ZIndex = 53,
        }, svBox)
        Theme.Create("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
        }, blackOverlay)

        local svCursor = Theme.Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            ZIndex = 55,
        }, svBox)
        Theme.Corner(svCursor, 6)
        Theme.Stroke(svCursor, Color3.new(1, 1, 1), 2, 0)

        -- Hue Bar
        local hueBar = Theme.Create("Frame", {
            Name = "HueBar",
            Size = UDim2.new(1, -24, 0, 14),
            Position = UDim2.new(0, 12, 0, 184),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 51,
        }, modal)
        Theme.Corner(hueBar, 7)
        Theme.Stroke(hueBar, C.Border, 1, 0.3)
        Theme.Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
            }),
        }, hueBar)

        local hueCursor = Theme.Create("Frame", {
            Size = UDim2.new(0, 8, 1, 4),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 54,
        }, hueBar)
        Theme.Corner(hueCursor, 3)
        Theme.Stroke(hueCursor, Color3.new(0, 0, 0), 1, 0.2)

        -- Preview + RGB/Hex Row
        local infoRow = Theme.Create("Frame", {
            Size = UDim2.new(1, -24, 0, 26),
            Position = UDim2.new(0, 12, 0, 208),
            BackgroundTransparency = 1,
            ZIndex = 51,
        }, modal)

        local previewSwatch = Theme.Create("Frame", {
            Size = UDim2.new(0, 26, 0, 26),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 52,
        }, infoRow)
        Theme.Corner(previewSwatch, 6)
        Theme.Stroke(previewSwatch, C.Border, 1, 0)

        local rgbLabel = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -36, 1, 0),
            Position = UDim2.new(0, 36, 0, 0),
            BackgroundColor3 = C.ControlBg,
            Text = "255, 255, 255  #FFFFFF",
            Font = Theme.Fonts.Mono,
            TextSize = 11,
            TextColor3 = C.TextPrimary,
            ZIndex = 52,
        }, infoRow)
        Theme.Corner(rgbLabel, 6)

        -- Quick Swatches
        local swatchGrid = Theme.Create("Frame", {
            Size = UDim2.new(1, -24, 0, 56),
            Position = UDim2.new(0, 12, 0, 244),
            BackgroundTransparency = 1,
            ZIndex = 51,
        }, modal)
        Theme.Create("UIGridLayout", {
            CellSize = UDim2.new(0, 22, 0, 22),
            CellPadding = UDim2.new(0, 6, 0, 6),
        }, swatchGrid)

        local presets = {
            Color3.fromRGB(255, 255, 255),
            Color3.fromRGB(180, 185, 200),
            Color3.fromRGB(30, 32, 40),
            Color3.fromRGB(0, 0, 0),
            Color3.fromRGB(255, 65, 85),
            Color3.fromRGB(255, 145, 50),
            Color3.fromRGB(255, 220, 60),
            Color3.fromRGB(68, 214, 128),
            Color3.fromRGB(45, 200, 240),
            Color3.fromRGB(80, 130, 255),
            Color3.fromRGB(170, 0, 255),
            Color3.fromRGB(255, 70, 180),
            Color3.fromRGB(200, 0, 100),
            Color3.fromRGB(120, 255, 190),
            Color3.fromRGB(255, 180, 200),
            Color3.fromRGB(100, 100, 255),
        }

        local function ApplyColor(pushSetting)
            local col = Color3.fromHSV(Picker.Hue, Picker.Sat, Picker.Val)
            svBox.BackgroundColor3 = Color3.fromHSV(Picker.Hue, 1, 1)
            svCursor.Position = UDim2.new(Picker.Sat, 0, 1 - Picker.Val, 0)
            hueCursor.Position = UDim2.new(Picker.Hue, 0, 0.5, 0)
            previewSwatch.BackgroundColor3 = col
            modalStroke.Color = Ctx.Settings.UIBorderColor or C.Border

            local r = math.floor(col.R * 255 + 0.5)
            local g = math.floor(col.G * 255 + 0.5)
            local b = math.floor(col.B * 255 + 0.5)
            rgbLabel.Text = string.format("%d, %d, %d  #%02X%02X%02X", r, g, b, r, g, b)

            if pushSetting and Picker.ActiveSetting then
                Ctx.Settings[Picker.ActiveSetting] = col
                if Picker.ActiveCallback then
                    Picker.ActiveCallback(col)
                end
            end
        end

        for _, pCol in ipairs(presets) do
            local btn = Theme.Create("TextButton", {
                Text = "",
                BackgroundColor3 = pCol,
                AutoButtonColor = false,
                ZIndex = 52,
            }, swatchGrid)
            Theme.Corner(btn, 5)
            Theme.Stroke(btn, C.Border, 1, 0.35)
            btn.MouseButton1Click:Connect(function()
                local h, s, v = pCol:ToHSV()
                Picker.Hue, Picker.Sat, Picker.Val = h, s, v
                ApplyColor(true)
            end)
        end

        -- Dragging SV & Hue
        local draggingSV = false
        local draggingHue = false

        local function UpdateSV(inputPos)
            local relX = math.clamp((inputPos.X - svBox.AbsolutePosition.X) / math.max(1, svBox.AbsoluteSize.X), 0, 1)
            local relY = math.clamp((inputPos.Y - svBox.AbsolutePosition.Y) / math.max(1, svBox.AbsoluteSize.Y), 0, 1)
            Picker.Sat = relX
            Picker.Val = 1 - relY
            ApplyColor(true)
        end

        local function UpdateHue(inputPos)
            local relX = math.clamp((inputPos.X - hueBar.AbsolutePosition.X) / math.max(1, hueBar.AbsoluteSize.X), 0, 1)
            Picker.Hue = relX
            ApplyColor(true)
        end

        svBox.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                draggingSV = true
                UpdateSV(input.Position)
            end
        end)

        hueBar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                draggingHue = true
                UpdateHue(input.Position)
            end
        end)

        table.insert(Ctx.Connections, UserInputService.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                if draggingSV then
                    UpdateSV(input.Position)
                elseif draggingHue then
                    UpdateHue(input.Position)
                end
            end
        end))

        table.insert(Ctx.Connections, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                draggingSV = false
                draggingHue = false
            end
        end))

        closeBtn.MouseButton1Click:Connect(function()
            Picker.Close()
        end)

        function Picker.Open(title, settingName, anchorGui, onChange)
            if Picker.IsOpen and Picker.ActiveSetting == settingName then
                Picker.Close()
                return
            end
            Picker.ActiveSetting = settingName
            Picker.ActiveCallback = onChange
            titleLbl.Text = title or "Color Picker"

            local col = Ctx.Settings[settingName] or Color3.new(1, 1, 1)
            local h, s, v = col:ToHSV()
            Picker.Hue, Picker.Sat, Picker.Val = h, s, v
            ApplyColor(false)

            if anchorGui then
                local absPos = anchorGui.AbsolutePosition
                local absSize = anchorGui.AbsoluteSize
                local screen = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local targetX = math.min(absPos.X + absSize.X + 12, screen.X - 260)
                local targetY = math.clamp(absPos.Y - 40, 20, screen.Y - 320)
                modal.Position = UDim2.new(0, targetX, 0, targetY)
            end

            modal.Visible = true
            Picker.IsOpen = true
        end

        function Picker.Close()
            modal.Visible = false
            Picker.IsOpen = false
            Picker.ActiveSetting = nil
            Picker.ActiveCallback = nil
        end

        Picker.Frame = modal
    end

    return Picker
end
