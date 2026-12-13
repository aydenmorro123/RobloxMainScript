-- UI/Components.lua
-- Reusable modern UI controls for SilentHub

return function(Ctx, Theme, ColorPicker)
    local UserInputService = Ctx.Services.UserInputService
    local C = Theme.Colors
    local Components = {}

    function Components.AddSection(parent, title)
        local card = Theme.Create("Frame", {
            Name = "Section_" .. title,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = C.Card,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, parent)
        Theme.Stroke(card, C.Border, 1, 0.25)

        local header = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = C.CardHeader,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, card)
        Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 8),
            Position = UDim2.new(0, 0, 1, -8),
            BackgroundColor3 = C.CardHeader,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, header)

        local accentDot = Theme.Create("Frame", {
            Size = UDim2.new(0, 3, 0, 14),
            Position = UDim2.new(0, 10, 0.5, -7),
            BackgroundColor3 = C.Accent,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, header)

        Theme.Create("TextLabel", {
            Size = UDim2.new(1, -24, 1, 0),
            Position = UDim2.new(0, 20, 0, 0),
            BackgroundTransparency = 1,
            Text = string.upper(title),
            Font = Theme.Fonts.Bold,
            TextSize = 11,
            TextColor3 = C.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, header)

        local body = Theme.Create("Frame", {
            Name = "Body",
            Size = UDim2.new(1, 0, 0, 0),
            Position = UDim2.new(0, 0, 0, 30),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 5,
        }, card)
        Theme.Padding(body, 8, 10, 10, 10)
        Theme.Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
        }, body)

        return body
    end

    function Components.AddLabel(section, text)
        local lbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = text,
            Font = Theme.Fonts.Regular,
            TextSize = 12,
            TextColor3 = C.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, section)
        return lbl
    end

    function Components.AddToggle(section, text, settingName, callback)
        local row = Theme.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6,
        }, section)

        local lbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -48, 1, 0),
            BackgroundTransparency = 1,
            Text = text,
            Font = Theme.Fonts.Medium,
            TextSize = 13,
            TextColor3 = C.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)

        local track = Theme.Create("Frame", {
            Size = UDim2.new(0, 38, 0, 20),
            Position = UDim2.new(1, -38, 0.5, -10),
            BackgroundColor3 = C.ToggleOff,
            ZIndex = 6,
        }, row)

        local knob = Theme.Create("Frame", {
            Size = UDim2.new(0, 14, 0, 14),
            Position = UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = C.ToggleKnob,
            ZIndex = 7,
        }, track)

        local function Refresh(instant)
            local on = Ctx.Settings[settingName] == true
            local targetColor = on and C.Accent or C.ToggleOff
            local targetPos = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
            if instant then
                track.BackgroundColor3 = targetColor
                knob.Position = targetPos
                lbl.TextColor3 = on and C.TextPrimary or C.TextSecondary
            else
                Theme.Tween(track, Theme.TweenFast, {BackgroundColor3 = targetColor})
                Theme.Tween(knob, Theme.TweenFast, {Position = targetPos})
                Theme.Tween(lbl, Theme.TweenFast, {TextColor3 = on and C.TextPrimary or C.TextSecondary})
            end
        end

        Refresh(true)

        row.MouseButton1Click:Connect(function()
            Ctx.Settings[settingName] = not Ctx.Settings[settingName]
            Refresh(false)
            if callback then
                callback(Ctx.Settings[settingName])
            end
        end)

        row.MouseEnter:Connect(function()
            if not Ctx.Settings[settingName] then
                Theme.Tween(lbl, Theme.TweenFast, {TextColor3 = C.TextPrimary})
            end
        end)
        row.MouseLeave:Connect(function()
            if not Ctx.Settings[settingName] then
                Theme.Tween(lbl, Theme.TweenFast, {TextColor3 = C.TextSecondary})
            end
        end)

        return {Row = row, Refresh = Refresh}
    end

    function Components.AddSlider(section, text, min, max, settingName, isFloat, callback)
        local safeMin = (isFloat and min == 0) and 0.001 or min

        local container = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundTransparency = 1,
            ZIndex = 6,
        }, section)

        local lbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -60, 0, 18),
            BackgroundTransparency = 1,
            Text = text,
            Font = Theme.Fonts.Medium,
            TextSize = 13,
            TextColor3 = C.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, container)

        local valLbl = Theme.Create("TextLabel", {
            Size = UDim2.new(0, 56, 0, 18),
            Position = UDim2.new(1, -56, 0, 0),
            BackgroundColor3 = C.ControlBg,
            Text = tostring(Ctx.Settings[settingName]),
            Font = Theme.Fonts.Mono,
            TextSize = 11,
            TextColor3 = C.TextSecondary,
            ZIndex = 6,
        }, container)

        local trackHitbox = Theme.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 16),
            Position = UDim2.new(0, 0, 0, 22),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 7,
        }, container)

        local track = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 6),
            Position = UDim2.new(0, 0, 0.5, -3),
            BackgroundColor3 = C.ControlBg,
            ZIndex = 6,
        }, trackHitbox)

        local fill = Theme.Create("Frame", {
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = C.Accent,
            ZIndex = 7,
        }, track)

        local knob = Theme.Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = C.ToggleKnob,
            ZIndex = 8,
        }, track)
        Theme.Stroke(knob, C.Accent, 1.5, 0)

        local function RenderValue(val)
            local pct = math.clamp((val - safeMin) / math.max(0.0001, (max - safeMin)), 0, 1)
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, 0, 0.5, 0)
            valLbl.Text = tostring(val)
        end

        RenderValue(Ctx.Settings[settingName] or safeMin)

        local dragging = false
        local function UpdateFromX(mouseX)
            local absX = track.AbsolutePosition.X
            local absW = math.max(1, track.AbsoluteSize.X)
            local pct = math.clamp((mouseX - absX) / absW, 0, 1)
            local raw = safeMin + (max - safeMin) * pct
            local val
            if isFloat then
                val = math.floor(raw * 1000 + 0.5) / 1000
            else
                val = math.floor(raw + 0.5)
            end
            Ctx.Settings[settingName] = val
            RenderValue(val)
            if callback then
                callback(val)
            end
        end

        trackHitbox.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                UpdateFromX(input.Position.X)
            end
        end)

        table.insert(Ctx.Connections, UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                UpdateFromX(input.Position.X)
            end
        end))

        table.insert(Ctx.Connections, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end))

        return {Container = container, RenderValue = RenderValue}
    end

    function Components.AddDropdown(section, text, options, settingName, isMulti, callback)
        local wrapper = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 6,
        }, section)
        Theme.Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
        }, wrapper)

        local lbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = text,
            Font = Theme.Fonts.Medium,
            TextSize = 12,
            TextColor3 = C.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 6,
        }, wrapper)

        local headerBtn = Theme.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = C.ControlBg,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = 2,
            ZIndex = 6,
        }, wrapper)
        Theme.Stroke(headerBtn, C.Border, 1, 0.35)

        local valLbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -28, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            Font = Theme.Fonts.Medium,
            TextSize = 12,
            TextColor3 = C.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        }, headerBtn)

        local arrowLbl = Theme.Create("TextLabel", {
            Size = UDim2.new(0, 20, 1, 0),
            Position = UDim2.new(1, -24, 0, 0),
            BackgroundTransparency = 1,
            Text = "▾",
            Font = Theme.Fonts.Bold,
            TextSize = 12,
            TextColor3 = C.TextSecondary,
            ZIndex = 7,
        }, headerBtn)

        local listFrame = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = C.Sidebar,
            Visible = false,
            LayoutOrder = 3,
            ZIndex = 8,
        }, wrapper)
        Theme.Stroke(listFrame, C.Border, 1, 0.25)
        Theme.Padding(listFrame, 4, 4, 4, 4)
        Theme.Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
        }, listFrame)

        local optionBtns = {}

        local function UpdateDisplay()
            if isMulti then
                local selected = Ctx.Settings[settingName] or {}
                if #selected == 0 then
                    valLbl.Text = "None"
                elseif #selected <= 2 then
                    valLbl.Text = table.concat(selected, ", ")
                else
                    valLbl.Text = string.format("%d selected", #selected)
                end
                for _, entry in ipairs(optionBtns) do
                    local active = table.find(selected, entry.Value) ~= nil
                    entry.Btn.BackgroundColor3 = active and C.AccentSoft or C.ControlBg
                    entry.Btn.TextColor3 = active and C.TextPrimary or C.TextSecondary
                end
            else
                local cur = tostring(Ctx.Settings[settingName])
                valLbl.Text = cur
                for _, entry in ipairs(optionBtns) do
                    local active = (entry.Value == Ctx.Settings[settingName])
                    entry.Btn.BackgroundColor3 = active and C.AccentSoft or C.ControlBg
                    entry.Btn.TextColor3 = active and C.TextPrimary or C.TextSecondary
                end
            end
        end

        for i, opt in ipairs(options) do
            local optBtn = Theme.Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = C.ControlBg,
                Text = "  " .. tostring(opt),
                Font = Theme.Fonts.Regular,
                TextSize = 12,
                TextColor3 = C.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false,
                LayoutOrder = i,
                ZIndex = 9,
            }, listFrame)

            table.insert(optionBtns, {Btn = optBtn, Value = opt})

            optBtn.MouseButton1Click:Connect(function()
                if isMulti then
                    local t = Ctx.Settings[settingName]
                    local idx = table.find(t, opt)
                    if idx then
                        table.remove(t, idx)
                    else
                        table.insert(t, opt)
                    end
                    UpdateDisplay()
                    if callback then callback(t) end
                else
                    Ctx.Settings[settingName] = opt
                    UpdateDisplay()
                    listFrame.Visible = false
                    arrowLbl.Text = "▾"
                    if callback then callback(opt) end
                end
            end)
        end

        UpdateDisplay()

        headerBtn.MouseButton1Click:Connect(function()
            local open = not listFrame.Visible
            listFrame.Visible = open
            arrowLbl.Text = open and "▴" or "▾"
        end)

        headerBtn.MouseEnter:Connect(function()
            Theme.Tween(headerBtn, Theme.TweenFast, {BackgroundColor3 = C.ControlHover})
        end)
        headerBtn.MouseLeave:Connect(function()
            Theme.Tween(headerBtn, Theme.TweenFast, {BackgroundColor3 = C.ControlBg})
        end)

        return {Wrapper = wrapper, UpdateDisplay = UpdateDisplay}
    end

    function Components.AddTextBox(section, text, defaultValue, placeholder, callback)
        local container = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundTransparency = 1,
            ZIndex = 6,
        }, section)

        local lbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = text,
            Font = Theme.Fonts.Medium,
            TextSize = 12,
            TextColor3 = C.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, container)

        local box = Theme.Create("TextBox", {
            Size = UDim2.new(1, 0, 0, 24),
            Position = UDim2.new(0, 0, 0, 18),
            BackgroundColor3 = C.ControlBg,
            Text = defaultValue or "",
            PlaceholderText = placeholder or "",
            Font = Theme.Fonts.Regular,
            TextSize = 12,
            TextColor3 = C.TextPrimary,
            PlaceholderColor3 = C.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ZIndex = 6,
        }, container)

        box.FocusLost:Connect(function(enterPressed)
            if callback then callback(box.Text, enterPressed) end
        end)

        return box
    end

    function Components.AddKeybind(section, text, settingName, callback)
        local row = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            ZIndex = 6,
        }, section)

        Theme.Create("TextLabel", {
            Size = UDim2.new(1, -80, 1, 0),
            BackgroundTransparency = 1,
            Text = text,
            Font = Theme.Fonts.Medium,
            TextSize = 13,
            TextColor3 = C.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)

        local currentName = (Ctx.Settings[settingName] and Ctx.Settings[settingName].Name) or "?"

        local pill = Theme.Create("TextButton", {
            Size = UDim2.new(0, 72, 0, 22),
            Position = UDim2.new(1, -72, 0.5, -11),
            BackgroundColor3 = C.ControlBg,
            Text = "[" .. currentName .. "]",
            Font = Theme.Fonts.Mono,
            TextSize = 11,
            TextColor3 = C.Accent,
            AutoButtonColor = false,
            ZIndex = 6,
        }, row)
        Theme.Stroke(pill, C.Border, 1, 0.3)

        local listening = false
        local blacklist = {
            Enum.KeyCode.Unknown, Enum.KeyCode.W, Enum.KeyCode.A,
            Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Space
        }

        pill.MouseButton1Click:Connect(function()
            listening = true
            Ctx.State.ListeningForKey = true
            pill.Text = "..."
            pill.TextColor3 = C.TextPrimary
        end)

        table.insert(Ctx.Connections, UserInputService.InputBegan:Connect(function(input)
            if not listening then return end
            if input.UserInputType == Enum.UserInputType.Keyboard and not table.find(blacklist, input.KeyCode) then
                Ctx.Settings[settingName] = {Type = "Key", Code = input.KeyCode, Name = input.KeyCode.Name}
            elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                Ctx.Settings[settingName] = {Type = "Mouse", Code = Enum.UserInputType.MouseButton2, Name = "RMB"}
            elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                Ctx.Settings[settingName] = {Type = "Mouse", Code = Enum.UserInputType.MouseButton3, Name = "MMB"}
            elseif input.UserInputType == Enum.UserInputType.MouseButton4 then
                Ctx.Settings[settingName] = {Type = "Mouse", Code = Enum.UserInputType.MouseButton4, Name = "M4"}
            elseif input.UserInputType == Enum.UserInputType.MouseButton5 then
                Ctx.Settings[settingName] = {Type = "Mouse", Code = Enum.UserInputType.MouseButton5, Name = "M5"}
            else
                return
            end
            listening = false
            Ctx.State.ListeningForKey = false
            pill.Text = "[" .. Ctx.Settings[settingName].Name .. "]"
            pill.TextColor3 = C.Accent
            if callback then callback(Ctx.Settings[settingName]) end
        end))

        return {Row = row, Pill = pill}
    end

    function Components.AddColorPicker(section, text, settingName, callback)
        local row = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            ZIndex = 6,
        }, section)

        Theme.Create("TextLabel", {
            Size = UDim2.new(1, -46, 1, 0),
            BackgroundTransparency = 1,
            Text = text,
            Font = Theme.Fonts.Medium,
            TextSize = 13,
            TextColor3 = C.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, row)

        local swatch = Theme.Create("TextButton", {
            Size = UDim2.new(0, 36, 0, 20),
            Position = UDim2.new(1, -36, 0.5, -10),
            BackgroundColor3 = Ctx.Settings[settingName] or Color3.new(1, 1, 1),
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6,
        }, row)
        Theme.Stroke(swatch, C.Border, 1, 0.2)

        swatch.MouseButton1Click:Connect(function()
            ColorPicker.Open(text, settingName, swatch, function(newCol)
                swatch.BackgroundColor3 = newCol
                if callback then callback(newCol) end
            end)
        end)

        return {Row = row, Swatch = swatch}
    end

    function Components.AddButton(section, text, callback, style)
        local bg
        if style == "danger" then
            bg = C.Danger
        else
            bg = C.Accent
        end

        local btn = Theme.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = bg,
            Text = text,
            Font = Theme.Fonts.Semi,
            TextSize = 12,
            TextColor3 = C.TextPrimary,
            AutoButtonColor = false,
            ZIndex = 6,
        }, section)

        btn.MouseButton1Click:Connect(function()
            if callback then
                local ok, err = pcall(callback)
                if not ok then
                    warn("[SilentHub] Button error: " .. tostring(err))
                end
            end
        end)

        btn.MouseEnter:Connect(function()
            Theme.Tween(btn, Theme.TweenFast, {
                BackgroundColor3 = bg:Lerp(Color3.new(0, 0, 0), 0.18)
            })
        end)
        btn.MouseLeave:Connect(function()
            Theme.Tween(btn, Theme.TweenFast, {BackgroundColor3 = bg})
        end)

        return btn
    end

    return Components
end