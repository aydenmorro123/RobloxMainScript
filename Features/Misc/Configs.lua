-- Features/Misc/Configs.lua
-- Local config saving for every SilentHub setting with named JSON files

return function(Ctx)
    local HttpService = game:GetService("HttpService")
    local PREFIX = "SilentHub_Config_"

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

    function Configs.GetList()
        local list = {}
        if listfiles then
            local ok, files = pcall(listfiles, ".")
            if ok and files then
                for _, f in ipairs(files) do
                    local match = f:match("^" .. PREFIX .. "(.+)%.json$")
                    if match then
                        table.insert(list, match)
                    end
                end
            end
        end
        return list
    end

    function Configs.Save(name)
        if not writefile then return false, "writefile not available" end
        local data = {}
        for k, v in pairs(Ctx.Settings) do
            data[k] = Serialize(v)
        end
        local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
        if not ok or not json then return false, "encode failed" end
        
        local filename = PREFIX .. name .. ".json"
        local wOk, wErr = pcall(function() writefile(filename, json) end)
        if not wOk then return false, "write failed: " .. tostring(wErr) end
        return true
    end

    function Configs.Load(name)
        if not (isfile and readfile) then return false, "filesystem not available" end
        local filename = PREFIX .. name .. ".json"
        if not isfile(filename) then return false, "file not found" end
        
        local rOk, raw = pcall(readfile, filename)
        if not rOk or not raw then return false, "read failed" end
        
        local dOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if not dOk or not data then return false, "decode failed" end
        
        for k, v in pairs(data) do
            local dv = Deserialize(v)
            if dv ~= nil then
                Ctx.Settings[k] = dv
            end
        end
        return true
    end

    function Configs.Delete(name)
        if not (isfile and delfile) then return false, "filesystem not available" end
        local filename = PREFIX .. name .. ".json"
        if not isfile(filename) then return false, "file not found" end
        local ok, err = pcall(delfile, filename)
        return ok, err
    end

    function Configs.RegisterUI(tab, Components, Window)
        local saveSec = tab.AddSection(1, "Save Config")
        Components.AddLabel(saveSec, "Save your current settings.")
        local nameBox = Components.AddTextBox(saveSec, "Config Name", "", "e.g. GameName_Settings")

        Components.AddButton(saveSec, "Save Config", function()
            local name = nameBox.Text:gsub("%.json$", "")
            if name == "" then
                warn("[SilentHub] Please enter a config name.")
                return
            end
            local ok, err = Configs.Save(name)
            if ok then
                print("[SilentHub] Saved config: " .. name)
            else
                warn("[SilentHub] Save failed: " .. tostring(err))
            end
        end)

        local loadSec = tab.AddSection(2, "Load / Delete Config")
        Components.AddLabel(loadSec, "Select an existing config.")
        
        local dropdownWrapper
        local function RefreshList()
            if dropdownWrapper then
                dropdownWrapper.Wrapper:Destroy()
            end
            local list = Configs.GetList()
            if #list == 0 then
                list = {"(No Configs Found)"}
            end
            dropdownWrapper = Components.AddDropdown(loadSec, "Select Config", list, "SelectedConfig", false)
        end

        RefreshList()

        Components.AddButton(loadSec, "Load Selected", function()
            local sel = Ctx.Settings.SelectedConfig
            if not sel or sel == "(No Configs Found)" then return end
            local ok, err = Configs.Load(sel)
            if ok then
                print("[SilentHub] Loaded config: " .. sel)
                if Window and Window.ApplyAppearance then Window.ApplyAppearance() end
            else
                warn("[SilentHub] Load failed: " .. tostring(err))
            end
        end)

        Components.AddButton(loadSec, "Delete Selected", function()
            local sel = Ctx.Settings.SelectedConfig
            if not sel or sel == "(No Configs Found)" then return end
            local ok, err = Configs.Delete(sel)
            if ok then
                print("[SilentHub] Deleted config: " .. sel)
                Ctx.Settings.SelectedConfig = nil
                RefreshList()
            else
                warn("[SilentHub] Delete failed: " .. tostring(err))
            end
        end, "danger")
    end

    return Configs
end