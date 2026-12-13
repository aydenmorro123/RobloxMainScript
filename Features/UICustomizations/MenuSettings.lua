-- Features/UICustomizations/MenuSettings.lua
-- Menu scale, border thickness/color, and title bar customizations

return function(Ctx, Window)
    local MenuSettings = {}

    function MenuSettings.RegisterUI(tab, Components)
        local scaleOpts = {}
        for i = 150, 45, -5 do
            table.insert(scaleOpts, i .. "%")
        end

        local scaleSec = tab.AddSection(1, "Menu Settings", "UI")
        Components.AddDropdown(scaleSec, "Menu Scale", scaleOpts, "ScaleString", false, function()
            Window.ApplyAppearance()
        end)

        local appearSec = tab.AddSection(1, "Appearance", "UI")
        Components.AddSlider(appearSec, "Border Thickness", 0, 10, "UIBorderThickness", false, function()
            Window.ApplyAppearance()
        end)
        Components.AddColorPicker(appearSec, "Border Color", "UIBorderColor", function()
            Window.ApplyAppearance()
        end)

        local titleSec = tab.AddSection(2, "Title Bar", "UI")
        Components.AddColorPicker(titleSec, "Title Color", "UITitleColor", function()
            Window.ApplyAppearance()
        end)
        Components.AddDropdown(titleSec, "Title Align", {"Left", "Center", "Right"}, "UITitlePos", false, function()
            Window.ApplyAppearance()
        end)
    end

    return MenuSettings
end
