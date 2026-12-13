-- Features/VisualsCustomizations/VisualsSettings.lua
-- Registers Visuals Customization and Colors sub-tab UI controls

return function(Ctx)
    local VisualsSettings = {}

    function VisualsSettings.RegisterUI(tab, Components)
        -- Customization Sub-Tab
        local boxSec = tab.AddSection(1, "Box Customization", "Customization")
        Components.AddSlider(boxSec, "Visuals Limit", 0, 2500, "VisualsLimit", false)
        Components.AddDropdown(boxSec, "Box Style", {"2D", "2D Corner", "3D"}, "BoxStyle", false)
        Components.AddSlider(boxSec, "Box Thickness", 0.001, 5, "BoxThickness", true)
        Components.AddSlider(boxSec, "Line Opacity", 0.001, 10, "BoxTransparency", true)
        Components.AddSlider(boxSec, "Fill Opacity", 0.001, 10, "BoxFillTransparency", true)

        local txtSec = tab.AddSection(1, "Text Settings", "Customization")
        Components.AddDropdown(txtSec, "Name Style", {"Display", "User"}, "NameStyle", false)
        Components.AddDropdown(txtSec, "Name Font", {"UI", "System", "Plex", "Monospace"}, "NameFont", false)
        Components.AddDropdown(txtSec, "Name Pos", {"Top", "Bottom"}, "NamePos", false)
        Components.AddSlider(txtSec, "Name Opacity", 0.001, 10, "NameTransparency", true)
        Components.AddDropdown(txtSec, "Dist Unit", {"Meters", "Feet", "Studs"}, "DistStyle", false)
        Components.AddDropdown(txtSec, "Dist Font", {"UI", "System", "Plex", "Monospace"}, "DistFont", false)
        Components.AddDropdown(txtSec, "Dist Pos", {"Top", "Bottom"}, "DistPos", false)
        Components.AddSlider(txtSec, "Dist Opacity", 0.001, 10, "DistTransparency", true)

        local hpSkelSec = tab.AddSection(2, "Health & Skeleton", "Customization")
        Components.AddDropdown(hpSkelSec, "Health Style", {"Bar", "Percent", "Number"}, "HealthStyle", false)
        Components.AddDropdown(hpSkelSec, "Health Pos", {"Left", "Right", "Top", "Bottom"}, "HealthPos", false)
        Components.AddToggle(hpSkelSec, "Bar Smoothing", "HealthSmoothing")
        Components.AddSlider(hpSkelSec, "Skel Thick", 0.001, 5, "SkelThickness", true)
        Components.AddSlider(hpSkelSec, "Skel Opacity", 0.001, 10, "SkelTransparency", true)

        local miscSec = tab.AddSection(2, "Misc Visuals", "Customization")
        Components.AddSlider(miscSec, "Circle Size", 0.001, 20, "HeadCircleSize", true)
        Components.AddSlider(miscSec, "Circle Opacity", 0.001, 10, "HeadCircleTransparency", true)
        Components.AddSlider(miscSec, "Tracer Opacity", 0.001, 10, "TracerTransparency", true)
        Components.AddDropdown(miscSec, "Tracer Origin", {"Bottom", "Center", "Top", "Mouse"}, "TracerStart", false)
        Components.AddDropdown(miscSec, "Chams Method", {"Highlight", "XRay"}, "ChamsMethod", false)
        Components.AddSlider(miscSec, "Inner Opacity", 0.001, 10, "ChamsFillTransparency", true)
        Components.AddSlider(miscSec, "Outer Opacity", 0.001, 10, "ChamsOutlineTransparency", true)

        -- Colors Sub-Tab
        local rainbowSec = tab.AddSection(1, "Rainbow", "Colors")
        Components.AddToggle(rainbowSec, "Rainbow Enabled", "RainbowEnabled")
        Components.AddDropdown(rainbowSec, "Rainbow Elements", {"Box", "Filled Box", "Names", "Distance", "Skeleton", "Tracers", "Head Circle"}, "RainbowSelections", true)

        local elemColSec = tab.AddSection(1, "Element Colors", "Colors")
        Components.AddColorPicker(elemColSec, "Box Lines", "BoxColor")
        Components.AddColorPicker(elemColSec, "Box Fill", "BoxFilledColor")
        Components.AddColorPicker(elemColSec, "Names", "NameColor")
        Components.AddColorPicker(elemColSec, "Distance", "DistColor")
        Components.AddColorPicker(elemColSec, "Skeleton", "SkelColor")
        Components.AddColorPicker(elemColSec, "Tracers", "TracerColor")
        Components.AddColorPicker(elemColSec, "Head Circle", "HeadCircleColor")

        local hpColSec = tab.AddSection(2, "Health Colors", "Colors")
        Components.AddColorPicker(hpColSec, "High HP", "HealthHigh")
        Components.AddColorPicker(hpColSec, "Low HP", "HealthLow")

        local chamsColSec = tab.AddSection(2, "Chams Colors", "Colors")
        Components.AddColorPicker(chamsColSec, "Inner / Fill", "ChamsFillColor")
        Components.AddColorPicker(chamsColSec, "Outer / Line", "ChamsOutlineColor")
    end

    return VisualsSettings
end
