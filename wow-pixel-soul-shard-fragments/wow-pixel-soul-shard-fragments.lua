local _, ns = ...
WowPixelSoulShardFragmentsDB = WowPixelSoulShardFragmentsDB or {}
local frame, _, swatch, display = ns.CreatePixelFrame("灵魂碎片片段")
swatch:Hide()
local background = display:CreateTexture(nil, "BACKGROUND", nil, 1)
background:SetSize(100, 16)
background:SetPoint("CENTER")
background:SetColorTexture(0, 0, 0, 1)
local bar = CreateFrame("StatusBar", nil, display)
bar:SetSize(100, 16)
bar:SetPoint("CENTER")
bar:SetOrientation("HORIZONTAL")
bar:SetColorFill(1, 1, 1, 1)
bar:SetMinMaxValues(0, 50)
local function update()
    -- 原始片段可能为秘密值，直接交给状态条。
    bar:SetValue(UnitPower("player", Enum.PowerType.SoulShards, true))
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
frame:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
frame:RegisterUnitEvent("UNIT_MAXPOWER", "player")
frame:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
frame:SetScript("OnEvent", function() C_Timer.After(0, update) end)
SLASH_WOWPIXELSOULSHARDFRAGMENTS1 = "/wpsoulshardfragments"
SlashCmdList.WOWPIXELSOULSHARDFRAGMENTS = function() frame:Show() end
C_Timer.After(0, update)
