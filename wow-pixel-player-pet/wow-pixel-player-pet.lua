local _, ns = ...
if WowPixelPlayerPetDB == nil then WowPixelPlayerPetDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家宠物状态")
SLASH_WOWPIXELPLAYERPET1 = "/wpplayerpet"
SlashCmdList.WOWPIXELPLAYERPET = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)

local UNIT_TOKEN = "pet"

local function refresh()
    swatch:SetVertexColor(C_CurveUtil.C_CurveUtil.EvaluateColorFromBoolean(UnitExists(UNIT_TOKEN) and not UnitIsDeadOrGhost(UNIT_TOKEN), WHITE, BLACK):GetRGBA())
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_PET", "player")
frame:RegisterUnitEvent("UNIT_HEALTH", UNIT_TOKEN)
frame:RegisterUnitEvent("UNIT_FLAGS", UNIT_TOKEN)
frame:SetScript("OnEvent", function()
    C_Timer.After(0, refresh)
end)
C_Timer.After(0, refresh)
