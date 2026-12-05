local _, ns = ...
if WowPixelPlayerPetDB == nil then WowPixelPlayerPetDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("玩家宠物状态")
SLASH_WOWPIXELPLAYERPET1 = "/wpplayerpet"
SlashCmdList.WOWPIXELPLAYERPET = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local output = swatch
output:SetTexture("Interface\\Buttons\\WHITE8X8")
output:SetVertexColor(0, 0, 0, 1)
local CreateFrame = CreateFrame
local After = C_Timer.After
local UnitExists = UnitExists
local UnitIsDeadOrGhost = UnitIsDeadOrGhost

local UNIT_TOKEN = "pet"

local eventFrame = frame
local function update()
    if not output then return end
    output:SetVertexColor(C_CurveUtil.EvaluateColorFromBoolean(UnitExists(UNIT_TOKEN) and not UnitIsDeadOrGhost(UNIT_TOKEN), WHITE, BLACK):GetRGBA())
end
local function initialize()

    update()
end
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterUnitEvent("UNIT_PET", "player")
eventFrame:RegisterUnitEvent("UNIT_HEALTH", UNIT_TOKEN)
eventFrame:RegisterUnitEvent("UNIT_FLAGS", UNIT_TOKEN)
eventFrame:SetScript("OnEvent", function()
    After(0, function() update() end)
end)
C_Timer.After(0, initialize)
