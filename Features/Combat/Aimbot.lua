-- Features/Combat/Aimbot.lua
-- Aim Assist with Sticky Aim, Visible Check, Smoothing, Prediction, and Mouse/Camera styles

return function(Ctx, Targeting)
    local UserInputService = Ctx.Services.UserInputService
    local Settings = Ctx.Settings
    local State = Ctx.State

    local Aimbot = {}

    function Aimbot.RegisterUI(tab, Components)
        local mainSec = tab.AddSection(1, "Aimbot Main")
        Components.AddToggle(mainSec, "Enable Aim Assist", "AimAssist")
        Components.AddToggle(mainSec, "Sticky Aim", "AimSticky")
        Components.AddToggle(mainSec, "Visible Check", "AimVisibleCheck")
        Components.AddDropdown(mainSec, "Aim Style", {"Mouse", "Camera", "Silent"}, "AimStyle", false)
        Components.AddKeybind(mainSec, "Aim Key", "AimKey")
        Components.AddDropdown(mainSec, "Aim Part", {"Head", "Torso", "HumanoidRootPart"}, "AimPart", false)

        local smoothSec = tab.AddSection(1, "Smooth & Predict")
        Components.AddToggle(smoothSec, "Enable Smoothing", "AimSmoothingEnabled")
        Components.AddSlider(smoothSec, "Smoothness", 1, 20, "AimSmoothingVal", false)
        Components.AddToggle(smoothSec, "Enable Prediction", "AimPredictionEnabled")
        Components.AddSlider(smoothSec, "Pred Amount", 0, 10, "AimPredictionVal", true)
    end

    function Aimbot.Update()
        local cam = workspace.CurrentCamera
        if not cam then return end

        State.PotentialTarget = Targeting.GetClosestPlayerToCrosshair()

        if not Settings.AimAssist then
            State.TargetLock = nil
            State.StickyTarget = nil
            return
        end

        local isAiming = false
        if Settings.AimKey.Type == "Key" then
            if UserInputService:IsKeyDown(Settings.AimKey.Code) then isAiming = true end
        elseif Settings.AimKey.Type == "Mouse" then
            if UserInputService:IsMouseButtonPressed(Settings.AimKey.Code) then isAiming = true end
        end

        if not isAiming then
            State.TargetLock = nil
            State.StickyTarget = nil
            return
        end

        if Settings.AimSticky then
            if not State.StickyTarget then
                State.StickyTarget = State.PotentialTarget
            end
            if State.StickyTarget and State.StickyTarget.Parent then
                local hum = State.StickyTarget.Parent:FindFirstChild("Humanoid")
                if not hum or hum.Health <= 0 then
                    State.StickyTarget = nil
                end
            else
                State.StickyTarget = nil
            end
            State.TargetLock = State.StickyTarget
        else
            State.TargetLock = State.PotentialTarget
        end

        if State.TargetLock and State.TargetLock.Parent then
            local hum = State.TargetLock.Parent:FindFirstChild("Humanoid")
            local shouldAim = true

            if not hum or hum.Health <= 0 then
                shouldAim = false
            end
            if Settings.AimVisibleCheck and not Targeting.IsVisible(State.TargetLock) then
                shouldAim = false
            end

            local vec, onScreen = cam:WorldToViewportPoint(State.TargetLock.Position)
            if not Settings.AimSticky and Settings.AimFOV then
                local mouse = UserInputService:GetMouseLocation()
                local distFromCrosshair = (Vector2.new(vec.X, vec.Y) - mouse).Magnitude
                if distFromCrosshair > Settings.AimFOVRadius then
                    shouldAim = false
                end
            end

            if shouldAim and onScreen then
                local target3D = State.TargetLock.Position
                if Settings.AimPredictionEnabled then
                    local vel = State.TargetLock.Velocity or Vector3.new(0, 0, 0)
                    local root = State.TargetLock.Parent:FindFirstChild("HumanoidRootPart")
                    if root then vel = root.Velocity end
                    local pVal = (tonumber(Settings.AimPredictionVal) or 1) / 10
                    target3D = target3D + (vel * pVal)
                end

                local predVec, predOnScreen = cam:WorldToViewportPoint(target3D)
                if predOnScreen then
                    local mouse = UserInputService:GetMouseLocation()
                    local dest = Vector2.new(predVec.X, predVec.Y)
                    local distVector = dest - mouse
                    local smooth = Settings.AimSmoothingEnabled and Settings.AimSmoothingVal or 1
                    if smooth < 1 then smooth = 1 end

                    -- Stealth: Add slight jitter to prevent anti-cheat behavioral detection
                    local jitterX = (math.random(-10, 10) / 100)
                    local jitterY = (math.random(-10, 10) / 100)

                    if Settings.AimStyle == "Mouse" and mousemoverel then
                        local moveX = (distVector.X / smooth) + jitterX
                        local moveY = (distVector.Y / smooth) + jitterY
                        mousemoverel(moveX, moveY)
                    elseif Settings.AimStyle == "Camera" then
                        local curCFrame = cam.CFrame
                        local targetCFrame = CFrame.new(curCFrame.Position, target3D)
                        
                        -- Add jitter to camera target
                        targetCFrame = targetCFrame * CFrame.Angles(math.rad(jitterY), math.rad(jitterX), 0)
                        cam.CFrame = curCFrame:Lerp(targetCFrame, 1 / smooth)
                    end
                end
            end
        else
            if not Settings.AimSticky then
                State.TargetLock = nil
            end
        end
    end

    return Aimbot
end