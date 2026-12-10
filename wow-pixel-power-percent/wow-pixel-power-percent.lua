local _, ns = ...
WowPixelPowerPercentDB = WowPixelPowerPercentDB or {}
local config = WowPixelPowerPercentDB
local POWER_CHOICES = {
    {"法力", "Mana"}, {"怒气", "Rage"}, {"集中值", "Focus"}, {"能量", "Energy"},
    {"符文能量", "RunicPower"}, {"星界能量", "LunarPower"}, {"漩涡值", "Maelstrom"},
    {"狂乱值", "Insanity"}, {"怒火", "Fury"}, {"苦痛", "Pain"},
}
if config.power == nil then config.power = "Mana" end
local frame, settings, swatch = ns.CreatePixelFrame("固定资源比例")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")

local powerCurve = C_CurveUtil.CreateColorCurve()
powerCurve:SetType(Enum.LuaCurveType.Linear)
powerCurve:AddPoint(0, CreateColor(0, 0, 0, 1))
powerCurve:AddPoint(1, CreateColor(1, 1, 1, 1))
local function refresh()
    local color = UnitPowerPercent("player", Enum.PowerType[config.power], false, powerCurve)
    swatch:SetVertexColor(color:GetRGBA())
end
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -25)
button:SetSize(186, 20)
button:SetText("切换资源类型")

local function refreshPowerLabel()
    for _, choice in ipairs(POWER_CHOICES) do
        if choice[2] == config.power then
            label:SetText("当前：" .. choice[1])
            break
        end
    end
end
button:SetScript("OnClick", function()
    for i, choice in ipairs(POWER_CHOICES) do
        if choice[2] == config.power then
            config.power = POWER_CHOICES[i % #POWER_CHOICES + 1][2]
            break
        end
    end
    refreshPowerLabel()
    refresh()
end)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
frame:RegisterUnitEvent("UNIT_MAXPOWER", "player")
frame:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
SLASH_WOWPIXELPOWERPERCENT1 = "/wppowerpercent"
SlashCmdList.WOWPIXELPOWERPERCENT = function() frame:Show() end
refreshPowerLabel()
C_Timer.After(0, refresh)
