-- Features/Misc/Configs.lua
-- Local config saving for every SilentHub setting

return function(Ctx)
    local HttpService = game:GetService("HttpService")
    local CONFIG_FILE = "SilentHub_Config.json"

    local Configs = {}

    -- Serialize: converts Color3 / EnumItem / Vector2 / Vector3 / tables into JSON-safe structures
    local function Serialize(val)
        local t = typeof(val)
        if t == "Color3" then
            return {__type = "Color3", R = val.R, G = val.G, B = val.B}
        elseif t == "EnumItem" then
            local catName = tostring(val.EnumType):gsub("Enum%.", "")
            return {__type = "Enum", Category = catName, Name = val.Name}
        elseif t == "Vector2" then
            return {__type = "Vector2", X = val.X, Y = val.Y}
        elseif t == "Vector3" then
            return {__type = "Vector3", X = val.X, Y = val.Y, Z = val.Z}
        elseif t == "UDim2" then
            return {
                __type = "UDim2",
                XS = val.X.Scale, XO = val.X.Offset,
                YS = val.Y.Scale, YO = val.Y.Offset,
            }
        elseif t == "UDim" then
            return {__type = "UDim", S = val.Scale, O = val.Offset}
        elseif type(val) == "table" then
            local out = {}
            for k, v in pairs(val) do
                out[k] = Serialize(v)
            end
            return out
        end
        return val
    end

    -- Deserialize: reverses Serialize
    local function Deserialize(val)
        if type(val) == "table" then
            if val.__type == "Color3" then
                return Color3.new(val.R, val.G, val.B)
            elseif val.__type == "Enum" then
                local cat = Enum[val.Category]
                if cat then return cat[val.Name] end
                return nil
            elseif val.__type == "Vector2" then
                return Vector2.new(val.X, val.Y)
            elseif val.__type == "Vector3" then
                return Vector3.new(val.X, val.Y, val.Z)
            elseif val.__type == "UDim2" then
                return UDim2.new(val.XS, val.XO, val.YS, val.YO)
            elseif val.__type == "UDim" then
                return UDim.new(val.S, val.O)
            end
            local out = {}
            for k, v in pairs(val) do
                out[k] = Deserialize(v)
            end
            return out
        end
        return val
    end

    function Configs.Save()
        if not writefile then
            return false, "writefile not available"
        end
        local data = {}
        for k, v in pairs(Ctx.Settings) do
            data[k] = Serialize(v)
        end
        local ok, json = pcall(function()
            return HttpService:JSONEncode(data)
        end)
        if not ok or not json then
            return false, "encode failed: " .. tostring(json)
        end
        local wOk, wErr = pcall(function()
            writefile(CONFIG_FILE, json)
        end)
        if not wOk then
            return false, "write failed: " .. tostring(wErr)
        end
        return true
    end

    function Configs.Load()
        if not (isfile and readfile) then
            return false, "filesystem not available"
        end
        if not isfile(CONFIG_FILE) then
            return false, "no config file found"
        end
        local rOk, raw = pcall(readfile, CONFIG_FILE)
        if not rOk or not raw then
            return false, "read failed"
        end
        local dOk, data = pcall(function()
            return HttpService:JSONDecode(raw)
        end)
        if not dOk or not data then
            return false, "decode failed"
        end
        for k, v in pairs(data) do
            local dv = Deserialize(v)
            if dv ~= nil then
                Ctx.Settings[k] = dv
            end
        end
        return true
    end

    function Configs.Delete()
        if not (isfile and delfile) then
            return false, "filesystem not available"
        end
        if not isfile(CONFIG_FILE) then
            return false, "no config file found"
        end
        local ok, err = pcall(delfile, CONFIG_FILE)
        return ok, err
    end

    function Configs.Exists()
        if isfile then
            return isfile(CONFIG_FILE)
        end
        return false
    end

    function Configs.RegisterUI(tab, Components, Window)
        local cfgSec = tab.AddSection(1, "Configs", "Main")
        Components.AddLabel(cfgSec, "Save or load your full local configuration.")
        Components.AddLabel(cfgSec, "Everything is saved to SilentHub_Config.json.")

        Components.AddButton(cfgSec, "Save Config", function()
            local ok, err = Configs.Save()
            if ok then
                print("[SilentHub] Config saved to " .. CONFIG_FILE)
            else
                warn("[SilentHub] Save failed: " .. tostring(err))
            end
        end, "accent")

        Components.AddButton(cfgSec, "Load Config", function()
            local ok, err = Configs.Load()
            if ok then
                print("[SilentHub] Config loaded. Reload script to refresh UI widgets.")
                if Window and Window.ApplyAppearance then
                    Window.ApplyAppearance()
                end
            else
                warn("[SilentHub] Load failed: " .. tostring(err))
            end
        end, "accent")

        Components.AddButton(cfgSec, "Delete Config", function()
            local ok, err = Configs.Delete()
            if ok then
                print("[SilentHub] Config deleted")
            else
                warn("[SilentHub] Delete failed: " .. tostring(err))
            end
        end, "danger")

        local infoSec = tab.AddSection(2, "Info", "Main")
        Components.AddLabel(infoSec, "Auto-loads on next script start.")
        Components.AddLabel(infoSec, "Toggle widgets may need a menu reload.")
    end

    return Configs
end