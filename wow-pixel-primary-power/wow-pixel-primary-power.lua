local _, ns = ...
WowPixelPrimaryPowerDB = WowPixelPrimaryPowerDB or {}
local frame, _, output = ns.CreatePixelFrame("当前主要资源比例")
output:SetTexture("Interface\\Buttons\\WHITE8X8")
local curve = C_CurveUtil.CreateColorCurve()
curve:SetType(Enum.LuaCurveType.Linear)
curve:AddPoint(0, CreateColor(0, 0, 0, 1))
curve:AddPoint(1, CreateColor(1, 1, 1, 1))
local function update()
    local color = UnitPowerPercent("player", UnitPowerType("player"), false, curve)
    output:SetVertexColor(color:GetRGBA())
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
frame:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
frame:SetScript("OnEvent", function() C_Timer.After(0, update) end)
SLASH_WOWPIXELPRIMARYPOWER1 = "/wpprimarypower"
SlashCmdList.WOWPIXELPRIMARYPOWER = function() frame:Show() end
C_Timer.After(0, update)
