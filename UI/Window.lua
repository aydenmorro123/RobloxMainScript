-- UI/Window.lua
-- Main SilentHub Window with sidebar navigation, sub-tabs, 2-column scrolling pages, and UIScale

return function(Ctx, Theme, ColorPicker, Components)
    local C = Theme.Colors
    local Window = {
        Tabs = {},
        ActiveTab = nil,
        ScreenGui = nil,
        MainFrame = nil,
        MainStroke = nil,
        UIScale = nil,
        TitleLabel = nil,
    }

    function Window.Create()
        local sg = Theme.Create("ScreenGui", {
            Name = "SilentHub_UI",
            ResetOnSpawn = false,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            IgnoreGuiInset = true,
        }, Theme.GetGuiParent())
        Window.ScreenGui = sg

        ColorPicker.Init(sg)

        local main = Theme.Create("Frame", {
            Name = "MainWindow",
            Size = UDim2.new(0, 720, 0, 520),
            Position = UDim2.new(0.5, -360, 0.5, -260),
            BackgroundColor3 = C.Background,
            BorderSizePixel = 0,
            ClipsDescendants = false,
            ZIndex = 1,
        }, sg)
        Theme.Corner(main, 12)
        Window.MainFrame = main
        Window.MainStroke = Theme.Stroke(main, Ctx.Settings.UIBorderColor or C.Border, Ctx.Settings.UIBorderThickness or 2, 0)
        Window.UIScale = Theme.Create("UIScale", {Scale = Ctx.Settings.UIScale or 1}, main)

        -- Clip container inside main so rounded corners clip children cleanly
        local clip = Theme.Create("Frame", {
            Name = "ClipContainer",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 2,
        }, main)
        Theme.Corner(clip, 12)

        -- Left Sidebar
        local sidebar = Theme.Create("Frame", {
            Name = "Sidebar",
            Size = UDim2.new(0, 165, 1, 0),
            BackgroundColor3 = C.Sidebar,
            BorderSizePixel = 0,
            ZIndex = 3,
        }, clip)

        Theme.Create("Frame", {
            Name = "SidebarDivider",
            Size = UDim2.new(0, 1, 1, 0),
            Position = UDim2.new(1, -1, 0, 0),
            BackgroundColor3 = C.Border,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, sidebar)

        -- Brand block
        local brandBox = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 64),
            BackgroundTransparency = 1,
            ZIndex = 4,
        }, sidebar)

        Theme.Create("TextLabel", {
            Size = UDim2.new(1, -24, 0, 24),
            Position = UDim2.new(0, 14, 0, 14),
            BackgroundTransparency = 1,
            Text = "SILENTHUB",
            Font = Theme.Fonts.Bold,
            TextSize = 16,
            TextColor3 = C.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
        }, brandBox)

        local subBadge = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -24, 0, 16),
            Position = UDim2.new(0, 14, 0, 38),
            BackgroundTransparency = 1,
            Text = "Universal & Utilities",
            Font = Theme.Fonts.Medium,
            TextSize = 11,
            TextColor3 = C.Accent,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
        }, brandBox)

        local tabList = Theme.Create("Frame", {
            Name = "TabList",
            Size = UDim2.new(1, -16, 1, -118),
            Position = UDim2.new(0, 8, 0, 70),
            BackgroundTransparency = 1,
            ZIndex = 4,
        }, sidebar)
        Theme.Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
        }, tabList)
        Window.TabList = tabList

        -- Footer hint
        Theme.Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 34),
            Position = UDim2.new(0, 8, 1, -40),
            BackgroundColor3 = C.Card,
            Text = "[INS] Hide  •  [HOME] Unload",
            Font = Theme.Fonts.Mono,
            TextSize = 10,
            TextColor3 = C.TextMuted,
            ZIndex = 4,
        }, sidebar)

        -- Right Main Area
        local rightArea = Theme.Create("Frame", {
            Name = "RightArea",
            Size = UDim2.new(1, -165, 1, 0),
            Position = UDim2.new(0, 165, 0, 0),
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, clip)

        -- Top Header Bar (Draggable)
        local header = Theme.Create("Frame", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, 44),
            BackgroundColor3 = C.Header,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, rightArea)

        Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, 1, -1),
            BackgroundColor3 = C.Border,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, header)

        local titleLbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -56, 1, 0),
            Position = UDim2.new(0, 16, 0, 0),
            BackgroundTransparency = 1,
            Text = "SilentHub",
            Font = Theme.Fonts.Bold,
            TextSize = 15,
            TextColor3 = Ctx.Settings.UITitleColor or C.Accent,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
        }, header)
        Window.TitleLabel = titleLbl

        local hideBtn = Theme.Create("TextButton", {
            Size = UDim2.new(0, 26, 0, 26),
            Position = UDim2.new(1, -36, 0.5, -13),
            BackgroundColor3 = C.ControlBg,
            Text = "—",
            Font = Theme.Fonts.Bold,
            TextSize = 13,
            TextColor3 = C.TextSecondary,
            AutoButtonColor = false,
            ZIndex = 5,
        }, header)
        Theme.Corner(hideBtn, 6)
        hideBtn.MouseButton1Click:Connect(function()
            Window.SetVisible(false)
        end)

        Theme.MakeDraggable(header, main)
        Theme.MakeDraggable(brandBox, main)

        -- Content Host
        local contentHost = Theme.Create("Frame", {
            Name = "ContentHost",
            Size = UDim2.new(1, 0, 1, -44),
            Position = UDim2.new(0, 0, 0, 44),
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, rightArea)
        Window.ContentHost = contentHost

        Window.ApplyAppearance()
        return Window
    end

    function Window.ApplyAppearance()
        local S = Ctx.Settings
        if Window.UIScale then
            local scaleStr = tostring(S.ScaleString or "100%"):gsub("%%", "")
            S.UIScale = (tonumber(scaleStr) or 100) / 100
            Window.UIScale.Scale = S.UIScale
        end
        if Window.MainStroke then
            Window.MainStroke.Color = S.UIBorderColor or C.Border
            Window.MainStroke.Thickness = S.UIBorderThickness or 2
        end
        if Window.TitleLabel then
            Window.TitleLabel.TextColor3 = S.UITitleColor or C.Accent
            if S.UITitlePos == "Center" then
                Window.TitleLabel.TextXAlignment = Enum.TextXAlignment.Center
            elseif S.UITitlePos == "Right" then
                Window.TitleLabel.TextXAlignment = Enum.TextXAlignment.Right
            else
                Window.TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
            end
        end
    end

    function Window.SetVisible(visible)
        Ctx.State.MenuVisible = visible
        if Window.MainFrame then
            Window.MainFrame.Visible = visible
        end
        if not visible then
            ColorPicker.Close()
        end
    end

    function Window.GetBounds()
        if not Window.MainFrame then
            return Vector2.new(100, 100), Vector2.new(720, 520), false
        end
        return Window.MainFrame.AbsolutePosition, Window.MainFrame.AbsoluteSize, Window.MainFrame.Visible
    end

    local function CreateTwoColumnPage(parent)
        local scroller = Theme.Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = C.Border,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 3,
        }, parent)
        Theme.Padding(scroller, 12, 14, 14, 14)

        local cols = Theme.Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, scroller)

        local leftCol = Theme.Create("Frame", {
            Name = "LeftColumn",
            Size = UDim2.new(0.5, -6, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, cols)
        Theme.Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
        }, leftCol)

        local rightCol = Theme.Create("Frame", {
            Name = "RightColumn",
            Size = UDim2.new(0.5, -6, 0, 0),
            Position = UDim2.new(0.5, 6, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, cols)
        Theme.Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
        }, rightCol)

        return {Scroller = scroller, Left = leftCol, Right = rightCol}
    end

    function Window.AddTab(name, subTabNames)
        local idx = #Window.Tabs + 1
        local btn = Theme.Create("TextButton", {
            Name = "Tab_" .. name,
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = C.Sidebar,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = idx,
            ZIndex = 5,
        }, Window.TabList)
        Theme.Corner(btn, 8)

        local indicator = Theme.Create("Frame", {
            Size = UDim2.new(0, 3, 0, 18),
            Position = UDim2.new(0, 4, 0.5, -9),
            BackgroundColor3 = C.Accent,
            Visible = false,
            ZIndex = 6,
        }, btn)
        Theme.Corner(indicator, 2)

        local lbl = Theme.Create("TextLabel", {
            Size = UDim2.new(1, -20, 1, 0),
            Position = UDim2.new(0, 16, 0, 0),
            BackgroundTransparency = 1,
            Text = name,
            Font = Theme.Fonts.Semi,
            TextSize = 13,
            TextColor3 = C.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6,
        }, btn)

        local tabPage = Theme.Create("Frame", {
            Name = "TabPage_" .. name,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 3,
        }, Window.ContentHost)

        local tabObj = {
            Name = name,
            Button = btn,
            Indicator = indicator,
            Label = lbl,
            Container = tabPage,
            SubTabs = {},
            Pages = {},
            ActiveSubTab = nil,
        }

        if subTabNames and #subTabNames > 0 then
            local subBar = Theme.Create("Frame", {
                Name = "SubTabBar",
                Size = UDim2.new(1, -28, 0, 32),
                Position = UDim2.new(0, 14, 0, 10),
                BackgroundColor3 = C.Card,
                ZIndex = 4,
            }, tabPage)
            Theme.Corner(subBar, 8)
            Theme.Stroke(subBar, C.Border, 1, 0.3)
            Theme.Padding(subBar, 4, 4, 4, 4)
            Theme.Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
            }, subBar)

            local pagesArea = Theme.Create("Frame", {
                Size = UDim2.new(1, 0, 1, -46),
                Position = UDim2.new(0, 0, 0, 46),
                BackgroundTransparency = 1,
                ZIndex = 3,
            }, tabPage)

            local function SelectSubTab(subName)
                tabObj.ActiveSubTab = subName
                for sName, sData in pairs(tabObj.SubTabs) do
                    local active = (sName == subName)
                    sData.Page.Scroller.Visible = active
                    Theme.Tween(sData.Btn, Theme.TweenFast, {
                        BackgroundColor3 = active and C.AccentSoft or C.Card,
                        TextColor3 = active and C.TextPrimary or C.TextSecondary,
                    })
                end
            end

            for sIdx, sName in ipairs(subTabNames) do
                local sBtn = Theme.Create("TextButton", {
                    Size = UDim2.new(1 / #subTabNames, -3, 1, 0),
                    BackgroundColor3 = C.Card,
                    Text = sName,
                    Font = Theme.Fonts.Semi,
                    TextSize = 12,
                    TextColor3 = C.TextSecondary,
                    AutoButtonColor = false,
                    LayoutOrder = sIdx,
                    ZIndex = 5,
                }, subBar)
                Theme.Corner(sBtn, 6)

                local page = CreateTwoColumnPage(pagesArea)
                tabObj.SubTabs[sName] = {Btn = sBtn, Page = page}
                tabObj.Pages[sName] = page

                sBtn.MouseButton1Click:Connect(function()
                    SelectSubTab(sName)
                end)
            end

            SelectSubTab(subTabNames[1])
        else
            local page = CreateTwoColumnPage(tabPage)
            page.Scroller.Visible = true
            tabObj.Pages.Main = page
        end

        function tabObj.GetPage(subName)
            return tabObj.Pages[subName or "Main"]
        end

        function tabObj.AddSection(column, title, subName)
            local page = tabObj.GetPage(subName)
            local col = (column == 2) and page.Right or page.Left
            return Components.AddSection(col, title)
        end

        local function SelectTab()
            Window.ActiveTab = tabObj
            for _, t in ipairs(Window.Tabs) do
                local active = (t == tabObj)
                t.Container.Visible = active
                t.Indicator.Visible = active
                Theme.Tween(t.Button, Theme.TweenFast, {
                    BackgroundColor3 = active and C.Card or C.Sidebar,
                })
                Theme.Tween(t.Label, Theme.TweenFast, {
                    TextColor3 = active and C.TextPrimary or C.TextSecondary,
                })
            end
        end

        btn.MouseButton1Click:Connect(SelectTab)
        table.insert(Window.Tabs, tabObj)
        if #Window.Tabs == 1 then
            SelectTab()
        end

        return tabObj
    end

    function Window.Destroy()
        if Window.ScreenGui then
            Window.ScreenGui:Destroy()
            Window.ScreenGui = nil
        end
    end

    return Window
end
