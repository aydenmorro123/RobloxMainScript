-- Features/Visuals/Chams.lua
-- Highlight and XRay (BoxHandleAdornment) Chams with visible check

return function(Ctx, Targeting)
    local Settings = Ctx.Settings
    local CoreGui = Ctx.Services.CoreGui

    local Chams = {
        Cache = {},
    }

    function Chams.Clear(instance)
        if not instance or not Chams.Cache[instance] then return end
        local entry = Chams.Cache[instance]
        if entry.Highlight then
            pcall(function() entry.Highlight:Destroy() end)
        end
        if entry.Parts then
            for _, p in pairs(entry.Parts) do
                pcall(function() p:Destroy() end)
            end
        end
        Chams.Cache[instance] = nil
    end

    function Chams.ClearAll()
        for inst, _ in pairs(Chams.Cache) do
            Chams.Clear(inst)
        end
        Chams.Cache = {}
    end

    function Chams.UpdateTarget(instance, char, head, hrp)
        if not (Settings.ChamsInnerEnabled or Settings.ChamsOuterEnabled) then
            Chams.Clear(instance)
            return
        end

        local method = Settings.ChamsMethod
        local checkPart = head or char:FindFirstChild("Torso") or hrp
        local isPartVisible = Targeting.IsVisible(checkPart)

        local fillTransp = 1 - (Settings.ChamsFillTransparency / 10)
        local outlineTransp = 1 - (Settings.ChamsOutlineTransparency / 10)

        if not Settings.ChamsInnerEnabled then fillTransp = 1 end
        if not Settings.ChamsOuterEnabled then outlineTransp = 1 end

        if Settings.ChamsVisibleCheckFill and not isPartVisible then fillTransp = 1 end
        if Settings.ChamsVisibleCheckOutline and not isPartVisible then outlineTransp = 1 end

        if method == "Highlight" then
            if not Chams.Cache[instance] or not Chams.Cache[instance].Highlight then
                Chams.Clear(instance)
                local hl = Instance.new("Highlight")
                hl.Parent = char
                hl.Adornee = char
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                Chams.Cache[instance] = {Highlight = hl}
            end
            local hl = Chams.Cache[instance].Highlight
            hl.FillColor = Settings.ChamsFillColor
            hl.FillTransparency = fillTransp
            hl.OutlineColor = Settings.ChamsOutlineColor
            hl.OutlineTransparency = outlineTransp
        elseif method == "XRay" then
            if not Chams.Cache[instance] or not Chams.Cache[instance].Parts then
                Chams.Clear(instance)
                Chams.Cache[instance] = {Parts = {}}
            end
            for _, part in pairs(char:GetChildren()) do
                if part:IsA("BasePart") then
                    if not Chams.Cache[instance].Parts[part] then
                        local b = Instance.new("BoxHandleAdornment")
                        b.Parent = CoreGui
                        b.Adornee = part
                        b.AlwaysOnTop = true
                        b.ZIndex = 0
                        b.Size = part.Size
                        Chams.Cache[instance].Parts[part] = b
                    end
                    local b = Chams.Cache[instance].Parts[part]
                    b.Color3 = part.Color
                    b.Transparency = 0.5
                    if b.Size ~= part.Size then b.Size = part.Size end
                end
            end
        end
    end

    function Chams.RegisterUI(tab, Components)
        local chamsSec = tab.AddSection(2, "Chams", "Main")
        Components.AddToggle(chamsSec, "Enable Outer Chams", "ChamsOuterEnabled")
        Components.AddToggle(chamsSec, "Enable Inner Chams", "ChamsInnerEnabled")
        Components.AddToggle(chamsSec, "Vis Check Fill", "ChamsVisibleCheckFill")
        Components.AddToggle(chamsSec, "Vis Check Out", "ChamsVisibleCheckOutline")
    end

    function Chams.Cleanup()
        Chams.ClearAll()
    end

    return Chams
end
