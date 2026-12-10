local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelUnitExistsDB == nil then WowPixelUnitExistsDB = {} end
local config = WowPixelUnitExistsDB
if config.unit == nil then config.unit = "target" end
local frame, settings, swatch = ns.CreatePixelFrame("单位是否存在")
SLASH_WOWPIXELUNITEXISTS1 = "/wpuitexists"
SlashCmdList.WOWPIXELUNITEXISTS = function() frame:Show() end
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local BLACK, WHITE = CreateColor(0, 0, 0, 1), CreateColor(1, 1, 1, 1)
local function refresh()
    local unitExists = UnitExists(config.unit)
    local color = C_CurveUtil.EvaluateColorFromBoolean(unitExists, WHITE, BLACK)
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
    for _, event in ipairs({ "UNIT_FLAGS", "UNIT_FACTION", "UNIT_HEALTH" }) do
        frame:UnregisterEvent(event)
        frame:RegisterUnitEvent(event, config.unit)
    end
    refresh()
end
button:SetScript("OnClick", function()
    config.unit = config.unit == "target" and "focus" or "target"
    selectUnit()
end)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
selectUnit()
C_Timer.After(0, refresh)
