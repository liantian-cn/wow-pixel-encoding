local _, ns = ...
if WowPixelUnitEnemyDB == nil then WowPixelUnitEnemyDB = {} end
local config = WowPixelUnitEnemyDB
if config.unit == nil then config.unit = "target" end
local frame, settings, swatch = ns.CreatePixelFrame("单位是否敌对")
SLASH_WOWPIXELUNITENEMY1 = "/wpuitenemy"
SlashCmdList.WOWPIXELUNITENEMY = function() frame:Show() end
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local BLACK, WHITE = CreateColor(0, 0, 0, 1), CreateColor(1, 1, 1, 1)
local function refresh()
    local isEnemy = false
    if UnitExists(config.unit) then
        isEnemy = UnitIsEnemy("player", config.unit)
    end
    local color = C_CurveUtil.EvaluateColorFromBoolean(isEnemy, WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -25)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("切换目标／焦点")

local function selectUnit()
    label:SetText(config.unit == "target" and "当前：目标" or "当前：焦点")
    frame:UnregisterEvent("PLAYER_TARGET_CHANGED")
    frame:UnregisterEvent("PLAYER_FOCUS_CHANGED")
    frame:RegisterEvent(config.unit == "target" and "PLAYER_TARGET_CHANGED" or "PLAYER_FOCUS_CHANGED")
    frame:UnregisterEvent("UNIT_FACTION")
    frame:UnregisterEvent("UNIT_FLAGS")
    frame:RegisterUnitEvent("UNIT_FACTION", config.unit, "player")
    frame:RegisterUnitEvent("UNIT_FLAGS", config.unit, "player")
    refresh()
end
button:SetScript("OnClick", function()
    config.unit = config.unit == "target" and "focus" or "target"
    selectUnit()
end)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
selectUnit()
C_Timer.After(0, refresh)
