local _, ns = ...
WowPixelPowerIntegerDB = WowPixelPowerIntegerDB or {}
local config = WowPixelPowerIntegerDB
local choices = {
    {"连击点", "ComboPoints"}, {"神圣能量", "HolyPower"}, {"真气", "Chi"},
    {"精华", "Essence"}, {"奥术充能", "ArcaneCharges"}, {"灵魂碎片", "SoulShards"},
}
if config.power == nil then config.power = "ComboPoints" end
local frame, settings, output = ns.CreatePixelFrame("整数资源")
output:SetTexture("Interface\\Buttons\\WHITE8X8")
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -25)
button:SetSize(186, 20)
button:SetText("切换资源类型")
local function update()
    local power = UnitPower("player", Enum.PowerType[config.power], false)
    if issecretvalue(power) then error("整数资源不能为秘密值") end
    if type(power) ~= "number" or power < 0 or power > 255 or power % 1 ~= 0 then
        error("整数资源必须为 0..255 整数")
    end
    local mean = power / 255
    output:SetVertexColor(mean, mean, mean, 1)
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
SLASH_WOWPIXELPOWERINTEGER1 = "/wppowerinteger"
SlashCmdList.WOWPIXELPOWERINTEGER = function() frame:Show() end
select()
C_Timer.After(0, update)
