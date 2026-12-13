-- Features/Visuals/Chams.lua
-- Highlight and XRay (BoxHandleAdornment) Chams with visible check

return function(Ctx, Targeting)
    local Settings = Ctx.Settings
    local CoreGui = Ctx.Services.CoreGui

    local Chams = {
        Cache = {},
        Folder = nil,
    }

    -- Stealth: Create a hidden folder in Camera (or gethui) to hold highlights
    -- Parenting Highlights to the character is easily detected by anti-cheats.
    local function GetHiddenFolder()
        if Chams.Folder and Chams.Folder.Parent then return Chams.Folder end
        local cam = workspace.CurrentCamera
        if not cam then return nil end
        
        local folder = Instance.new("Folder")
        folder.Name = "RbxNode_" .. tostring(math.random(100000, 999999))
        if gethui then
            pcall(function() folder.Parent = gethui() end)
        end
        if not folder.Parent then
            folder.Parent = cam
        end
        Chams.Folder = folder
        return folder
    end

    function Chams.Clear(instance)
        if not instance or not Chams.Cache[instance] then return end
        local entry = Chams.Cache[instance]
        if entry.Highlight then
            pcall(function() entry.Highlight:Destroy() end)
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

        local checkPart = head or char:FindFirstChild("Torso") or hrp
        local isPartVisible = Targeting.IsVisible(checkPart)

        local fillTransp = 1 - (Settings.ChamsFillTransparency / 10)
        local outlineTransp = 1 - (Settings.ChamsOutlineTransparency / 10)

        if not Settings.ChamsInnerEnabled then fillTransp = 1 end
        if not Settings.ChamsOuterEnabled then outlineTransp = 1 end

        if Settings.ChamsVisibleCheckFill and not isPartVisible then fillTransp = 1 end
        if Settings.ChamsVisibleCheckOutline and not isPartVisible then outlineTransp = 1 end

        if not Chams.Cache[instance] or not Chams.Cache[instance].Highlight then
            Chams.Clear(instance)
            local folder = GetHiddenFolder()
            if not folder then return end
            
            local hl = Instance.new("Highlight")
            hl.Name = "Sys_" .. tostring(math.random(1000, 9999))
            hl.Parent = folder
            hl.Adornee = char
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            Chams.Cache[instance] = {Highlight = hl}
        end
        local hl = Chams.Cache[instance].Highlight
        hl.FillColor = Settings.ChamsFillColor
        hl.FillTransparency = fillTransp
        hl.OutlineColor = Settings.ChamsOutlineColor
        hl.OutlineTransparency = outlineTransp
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
        if Chams.Folder then
            pcall(function() Chams.Folder:Destroy() end)
            Chams.Folder = nil
        end
    end

    return Chams
end