local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelPlayerVehicleDB == nil then WowPixelPlayerVehicleDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家坐骑或载具状态")
SLASH_WOWPIXELPLAYERVEHICLE1 = "/wpplayervehicle"
SlashCmdList.WOWPIXELPLAYERVEHICLE = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)


local function refresh()
    local mountedColor = C_CurveUtil.EvaluateColorFromBoolean(IsMounted(), WHITE, BLACK)
    local color = C_CurveUtil.EvaluateColorFromBoolean(UnitInVehicle("player"), WHITE, mountedColor)
    swatch:SetVertexColor(color:GetRGBA())
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED")
frame:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player")
frame:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player")
frame:SetScript("OnEvent", function()
    C_Timer.After(0, refresh)
end)

local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
C_Timer.After(0, refresh)
