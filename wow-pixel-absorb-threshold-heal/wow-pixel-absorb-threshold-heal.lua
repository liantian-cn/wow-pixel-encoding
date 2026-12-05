local _, ns = ...
WowPixelAbsorbThresholdHealDB = WowPixelAbsorbThresholdHealDB or { threshold = 250000 }
local config = WowPixelAbsorbThresholdHealDB
local frame, settings, canvas = ns.CreatePixelFrame("玩家治疗吸收阈值")
local bar = CreateFrame("StatusBar", nil, canvas)
bar:SetAllPoints(canvas)
bar:SetColorFill(1, 1, 1, 1)
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -8)
label:SetText("阈值（非负整数）")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 8, -28)
input:SetSize(175, 20)
input:SetAutoFocus(false)
input:SetText(tostring(config.threshold))
local status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -80)
local function refresh()
    bar:SetMinMaxValues(config.threshold, config.threshold + 1)
    bar:SetValue(UnitGetTotalHealAbsorbs("player"))
end
local function apply()
    local text = input:GetText()
    local value = text:match("^%s*(%d+)%s*$")
    value = value and tonumber(value)
    if not value or value > 2147483646 then
        status:SetText("请输入 0 至 2147483646 的整数")
        return
    end
    config.threshold = value
    input:SetText(tostring(value))
    input:ClearFocus()
    status:SetText("已设置")
    refresh()
end
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 4, -52)
button:SetSize(180, 22)
button:SetText("设置")
button:SetScript("OnClick", apply)
input:SetScript("OnEnterPressed", apply)
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_HEAL_ABSORB_AMOUNT_CHANGED", "player")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, refresh)
