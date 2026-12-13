-- UI/Theme.lua
-- Modern dark theme palette & ScreenGui / Tween helpers for SilentHub

return function(Ctx)
    local TweenService = Ctx.Services.TweenService
    local CoreGui = Ctx.Services.CoreGui

    local Theme = {
        Colors = {
            Background      = Color3.fromRGB(16, 17, 22),
            Sidebar         = Color3.fromRGB(20, 22, 28),
            Header          = Color3.fromRGB(22, 24, 31),
            Card            = Color3.fromRGB(25, 27, 35),
            CardHeader      = Color3.fromRGB(30, 33, 43),
            ControlBg       = Color3.fromRGB(34, 37, 48),
            ControlHover    = Color3.fromRGB(44, 48, 62),
            Border          = Color3.fromRGB(48, 52, 68),
            Accent          = Color3.fromRGB(170, 0, 255),
            AccentSoft      = Color3.fromRGB(130, 40, 210),
            ToggleOff       = Color3.fromRGB(52, 56, 72),
            ToggleKnob      = Color3.fromRGB(245, 246, 250),
            TextPrimary     = Color3.fromRGB(240, 242, 248),
            TextSecondary   = Color3.fromRGB(155, 160, 178),
            TextMuted       = Color3.fromRGB(105, 110, 128),
            Success         = Color3.fromRGB(68, 214, 128),
            Danger          = Color3.fromRGB(235, 87, 87),
        },
        Fonts = {
            Bold    = Enum.Font.GothamBold,
            Semi    = Enum.Font.GothamSemibold,
            Medium  = Enum.Font.GothamMedium,
            Regular = Enum.Font.Gotham,
            Mono    = Enum.Font.RobotoMono,
        },
        TweenFast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        TweenMed  = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    }

    function Theme.RandomString(len)
        len = len or 8
        local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        local res = ""
        for i = 1, len do
            local idx = math.random(1, #chars)
            res = res .. chars:sub(idx, idx)
        end
        return res
    end

    function Theme.GetGuiParent()
        if gethui then
            local ok, res = pcall(gethui)
            if ok and res then return res end
        end
        if syn and syn.protect_gui then
            return CoreGui
        end
        return CoreGui
    end

    function Theme.ProtectGui(gui)
        if syn and syn.protect_gui then
            pcall(syn.protect_gui, gui)
        elseif fluxus and fluxus.protect_gui then
            pcall(fluxus.protect_gui, gui)
        end
    end

    function Theme.Create(className, props, parent)
        local inst = Instance.new(className)
        if props then
            for k, v in pairs(props) do
                inst[k] = v
            end
        end
        if parent then
            inst.Parent = parent
        end
        return inst
    end

    function Theme.Tween(inst, info, props)
        if not inst or not inst.Parent then return nil end
        local tw = TweenService:Create(inst, info or Theme.TweenFast, props)
        tw:Play()
        return tw
    end

    function Theme.Corner(inst, radius)
        return nil
    end

    function Theme.Stroke(inst, color, thickness, transparency)
        return Theme.Create("UIStroke", {
            Color = color or Theme.Colors.Border,
            Thickness = thickness or 1,
            Transparency = transparency or 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, inst)
    end

    function Theme.Padding(inst, top, right, bottom, left)
        return Theme.Create("UIPadding", {
            PaddingTop = UDim.new(0, top or 0),
            PaddingRight = UDim.new(0, right or top or 0),
            PaddingBottom = UDim.new(0, bottom or top or 0),
            PaddingLeft = UDim.new(0, left or right or top or 0),
        }, inst)
    end

    function Theme.MakeDraggable(handle, target)
        local UserInputService = Ctx.Services.UserInputService
        local dragging = false
        local dragStart, startPos

        table.insert(Ctx.Connections, handle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = input.Position
                startPos = target.Position
            end
        end))

        table.insert(Ctx.Connections, UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = input.Position - dragStart
                target.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end))

        table.insert(Ctx.Connections, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end))
    end

    return Theme
end