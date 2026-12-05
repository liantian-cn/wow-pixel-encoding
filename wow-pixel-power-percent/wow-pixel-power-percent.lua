local _, ns = ...
WowPixelPowerPercentDB = WowPixelPowerPercentDB or {}
local config = WowPixelPowerPercentDB
local choices = {
    {"法力", "Mana"}, {"怒气", "Rage"}, {"集中值", "Focus"}, {"能量", "Energy"},
    {"符文能量", "RunicPower"}, {"星界能量", "LunarPower"}, {"漩涡值", "Maelstrom"},
    {"狂乱值", "Insanity"}, {"怒火", "Fury"}, {"苦痛", "Pain"},
}
if config.power == nil then config.power = "Mana" end
local frame, settings, output = ns.CreatePixelFrame("固定资源比例")
output:SetTexture("Interface\\Buttons\\WHITE8X8")
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -25)
button:SetSize(186, 20)
button:SetText("切换资源类型")
local curve = C_CurveUtil.CreateColorCurve()
curve:SetType(Enum.LuaCurveType.Linear)
curve:AddPoint(0, CreateColor(0, 0, 0, 1))
curve:AddPoint(1, CreateColor(1, 1, 1, 1))
local function update()
    local color = UnitPowerPercent("player", Enum.PowerType[config.power], false, curve)
    output:SetVertexColor(color:GetRGBA())
end
local function select()
    for _, choice in ipairs(choices) do
        if choice[2] == config.power then label:SetText("当前：" .. choice[1]); break end
    end
end
button:SetScript("OnClick", function()
    for i, choice in ipairs(choices) do
        if choice[2] == config.power then config.power = choices[i % #choices + 1][2]; break end
    end
    select()
    update()
end)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
frame:RegisterUnitEvent("UNIT_MAXPOWER", "player")
frame:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
frame:SetScript("OnEvent", function() C_Timer.After(0, update) end)
SLASH_WOWPIXELPOWERPERCENT1 = "/wppowerpercent"
SlashCmdList.WOWPIXELPOWERPERCENT = function() frame:Show() end
select()
C_Timer.After(0, update)
