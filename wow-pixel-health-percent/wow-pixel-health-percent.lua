local _, ns = ...
WowPixelHealthPercentDB = WowPixelHealthPercentDB or { unit = "player" }
local config = WowPixelHealthPercentDB
local frame, settings, output = ns.CreatePixelFrame("预测生命比例")
local black = CreateColor(0, 0, 0, 1)
local curve = C_CurveUtil.CreateColorCurve()
curve:SetType(Enum.LuaCurveType.Linear)
curve:AddPoint(0, black)
curve:AddPoint(1, CreateColor(1, 1, 1, 1))
local status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -8)
local function refresh()
    local color = black
    if UnitExists(config.unit) then
        color = UnitHealthPercent(config.unit, true, curve)
    end
    output:SetVertexColor(color:GetRGBA())
end
local function selectUnit(unit)
    config.unit = unit
    status:SetText("当前单位：" .. unit)
    frame:UnregisterAllEvents()
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    if unit == "target" then frame:RegisterEvent("PLAYER_TARGET_CHANGED") end
    if unit == "focus" then frame:RegisterEvent("PLAYER_FOCUS_CHANGED") end
    for _, event in ipairs({ "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_HEAL_PREDICTION",
        "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_ABSORB_AMOUNT_CHANGED" }) do
        frame:RegisterUnitEvent(event, unit)
    end
    refresh()
end
for index, item in ipairs({ { "玩家", "player" }, { "目标", "target" }, { "焦点", "focus" } }) do
    local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    button:SetPoint("TOPLEFT", 4, -22 - (index - 1) * 26)
    button:SetSize(180, 22)
    button:SetText(item[1])
    button:SetScript("OnClick", function() selectUnit(item[2]) end)
end
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
selectUnit(config.unit)
