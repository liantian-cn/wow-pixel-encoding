local _, ns = ...
WowPixelPrimaryPowerDB = WowPixelPrimaryPowerDB or {}
local frame, _, swatch = ns.CreatePixelFrame("当前主要资源比例")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local powerCurve = C_CurveUtil.CreateColorCurve()
powerCurve:SetType(Enum.LuaCurveType.Linear)
powerCurve:AddPoint(0, CreateColor(0, 0, 0, 1))
powerCurve:AddPoint(1, CreateColor(1, 1, 1, 1))
local function refresh()
    local powerType = UnitPowerType("player")
    local color = UnitPowerPercent("player", powerType, false, powerCurve)
    swatch:SetVertexColor(color:GetRGBA())
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
frame:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
SLASH_WOWPIXELPRIMARYPOWER1 = "/wpprimarypower"
SlashCmdList.WOWPIXELPRIMARYPOWER = function() frame:Show() end
C_Timer.After(0, refresh)
