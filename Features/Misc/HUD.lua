-- Features/Misc/HUD.lua
-- Corner pill HUD (Watermark, FPS, Ping, Player Count, Game Name)

return function(Ctx, Window)
    local Players = Ctx.Services.Players
    local Stats = Ctx.Services.Stats
    local Settings = Ctx.Settings
    local State = Ctx.State

    local HUD = {
        Corners = {},
    }

    local function Lerp(a, b, t)
        return a + (b - a) * t
    end

    local function GetTextWidth(text, size)
        return #text * (size * 0.5)
    end

    function HUD.RegisterUI(tab, Components)
        local posOpts = {"Top Left", "Top Right", "Bottom Left", "Bottom Right"}

        local hudMain = tab.AddSection(1, "HUD Elements", "HUD")
        Components.AddToggle(hudMain, "Watermark", "Watermark")
        Components.AddDropdown(hudMain, "WM Position", posOpts, "WatermarkPos", false)
        Components.AddToggle(hudMain, "FPS Counter", "ShowFPS")
        Components.AddDropdown(hudMain, "FPS Position", posOpts, "FPSPos", false)
        Components.AddToggle(hudMain, "Ping Counter", "ShowPing")
        Components.AddDropdown(hudMain, "Ping Position", posOpts, "PingPos", false)

        local hudExtras = tab.AddSection(2, "HUD Extras", "HUD")
        Components.AddToggle(hudExtras, "Player Count", "ShowPlayerCount")
        Components.AddDropdown(hudExtras, "Players Position", posOpts, "PlayerCountPos", false)
        Components.AddToggle(hudExtras, "Game Name", "ShowGameName")
        Components.AddDropdown(hudExtras, "Game Position", posOpts, "GameNamePos", false)

        local keySec = tab.AddSection(2, "Menu Keybinds", "HUD")
        Components.AddKeybind(keySec, "Toggle UI", "ToggleUIKey", function()
            if Window and Window.UpdateKeybindHint then
                Window.UpdateKeybindHint()
            end
        end)
        Components.AddKeybind(keySec, "Terminate", "TerminateKey", function()
            if Window and Window.UpdateKeybindHint then
                Window.UpdateKeybindHint()
            end
        end)
    end

    function HUD.Update(deltaTime)
        local cam = workspace.CurrentCamera
        if not cam then return end
        local screen = cam.ViewportSize

        if deltaTime > 0 then
            local fps = 1 / deltaTime
            State.FPSVal = State.FPSVal + (fps - State.FPSVal) * 0.1
        end

        local function UpdateAlpha(key, enabled)
            local target = enabled and 1 or 0
            State.HUDAnims[key] = Lerp(State.HUDAnims[key], target, deltaTime * 8)
        end

        UpdateAlpha("Watermark", Settings.Watermark)
        UpdateAlpha("FPS", Settings.ShowFPS)
        UpdateAlpha("Ping", Settings.ShowPing)
        UpdateAlpha("PlayerCount", Settings.ShowPlayerCount)
        UpdateAlpha("GameName", Settings.ShowGameName)

        local corners = {
            ["Top Left"] = {},
            ["Top Right"] = {},
            ["Bottom Left"] = {},
            ["Bottom Right"] = {},
        }

        if State.HUDAnims.Watermark > 0.01 then
            table.insert(corners[Settings.WatermarkPos], {Txt = "SilentHub", A = State.HUDAnims.Watermark, Sort = 1})
        end
        if State.HUDAnims.FPS > 0.01 then
            table.insert(corners[Settings.FPSPos], {Txt = math.floor(State.FPSVal) .. " FPS", A = State.HUDAnims.FPS, Sort = 3})
        end
        if State.HUDAnims.Ping > 0.01 then
            local p = 0
            pcall(function()
                p = math.floor(tonumber(Stats.Network.ServerStatsItem["Data Ping"]:GetValueString():match("%d+")) or 0)
            end)
            table.insert(corners[Settings.PingPos], {Txt = p .. " ms", A = State.HUDAnims.Ping, Sort = 2})
        end
        if State.HUDAnims.PlayerCount > 0.01 then
            table.insert(corners[Settings.PlayerCountPos], {Txt = #Players:GetPlayers() .. " Players", A = State.HUDAnims.PlayerCount, Sort = 4})
        end
        if State.HUDAnims.GameName > 0.01 then
            table.insert(corners[Settings.GameNamePos], {Txt = State.GameNameStr, A = State.HUDAnims.GameName, Sort = 5})
        end

        for cName, items in pairs(corners) do
            if not HUD.Corners[cName] then
                local bg = Drawing.new("Square")
                bg.Filled = true
                bg.Color = Color3.fromRGB(20, 22, 28)
                HUD.Corners[cName] = {Bg = bg, Texts = {}}
            end
            local cornerObj = HUD.Corners[cName]

            if #items > 0 then
                table.sort(items, function(a, b) return a.Sort < b.Sort end)
                local isRight = string.find(cName, "Right") ~= nil
                local isTop = string.find(cName, "Top") ~= nil
                local yPos = isTop and 20 or (screen.Y - 50)
                local xStart = isRight and (screen.X - 20) or 20

                local totalWidth = 0
                local widths = {}
                for _, item in ipairs(items) do
                    local w = GetTextWidth(item.Txt, 16) + 10
                    table.insert(widths, w)
                    totalWidth = totalWidth + w
                end

                local maxAlpha = 0
                for _, item in pairs(items) do
                    maxAlpha = math.max(maxAlpha, item.A)
                end

                if maxAlpha > 0.05 then
                    local pillX = isRight and (xStart - totalWidth - 5) or xStart
                    local pillY = yPos

                    cornerObj.Bg.Visible = true
                    cornerObj.Bg.Transparency = maxAlpha * 0.85
                    cornerObj.Bg.Position = Vector2.new(pillX, pillY)
                    cornerObj.Bg.Size = Vector2.new(totalWidth, 24)

                    local curX = pillX
                    for i, item in ipairs(items) do
                        if not cornerObj.Texts[i] then
                            local t = Drawing.new("Text")
                            t.Size = 16
                            t.Color = Color3.new(1, 1, 1)
                            t.Font = 2
                            t.Outline = true
                            cornerObj.Texts[i] = t
                        end
                        local txt = cornerObj.Texts[i]
                        txt.Visible = true
                        txt.Text = item.Txt
                        txt.Transparency = item.A
                        txt.Position = Vector2.new(curX + 5, pillY + 4)
                        curX = curX + widths[i]
                    end
                    for i = #items + 1, #cornerObj.Texts do
                        cornerObj.Texts[i].Visible = false
                    end
                else
                    cornerObj.Bg.Visible = false
                    for _, t in pairs(cornerObj.Texts) do t.Visible = false end
                end
            else
                cornerObj.Bg.Visible = false
                for _, t in pairs(cornerObj.Texts) do t.Visible = false end
            end
        end
    end

    function HUD.Cleanup()
        for _, c in pairs(HUD.Corners) do
            if c.Bg then pcall(function() c.Bg:Remove() end) end
            for _, t in pairs(c.Texts) do pcall(function() t:Remove() end) end
        end
        HUD.Corners = {}
    end

    return HUD
end
