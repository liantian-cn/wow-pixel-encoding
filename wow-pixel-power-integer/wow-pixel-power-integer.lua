local _, ns = ...
WowPixelPowerIntegerDB = WowPixelPowerIntegerDB or {}
local config = WowPixelPowerIntegerDB
local POWER_CHOICES = {
    {"连击点", "ComboPoints"}, {"神圣能量", "HolyPower"}, {"真气", "Chi"},
    {"精华", "Essence"}, {"奥术充能", "ArcaneCharges"}, {"灵魂碎片", "SoulShards"},
}
if config.power == nil then config.power = "ComboPoints" end
local frame, settings, swatch = ns.CreatePixelFrame("整数资源")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -25)
button:SetSize(186, 20)
button:SetText("切换资源类型")
local function refresh()
    local power = UnitPower("player", Enum.PowerType[config.power], false)
    if issecretvalue(power) then error("整数资源不能为秘密值") end
    if type(power) ~= "number" or power < 0 or power > 255 or power % 1 ~= 0 then
        error("整数资源必须为 0..255 整数")
    end
    local gray = power / 255
    swatch:SetVertexColor(gray, gray, gray, 1)
end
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
SLASH_WOWPIXELPOWERINTEGER1 = "/wppowerinteger"
SlashCmdList.WOWPIXELPOWERINTEGER = function() frame:Show() end
refreshPowerLabel()
C_Timer.After(0, refresh)
