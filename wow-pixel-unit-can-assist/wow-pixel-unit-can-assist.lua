local _, ns = ...
WowPixelUnitCanAssistDB = WowPixelUnitCanAssistDB or { unit = "target" }
local config = WowPixelUnitCanAssistDB
local frame, settings, output = ns.CreatePixelFrame("单位是否可协助")
local black = CreateColor(0, 0, 0, 1)
local white = CreateColor(1, 1, 1, 1)
local status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -8)

local function refresh()
    local stateColor = C_CurveUtil.EvaluateColorFromBoolean(UnitCanAssist("player", config.unit), white, black)
    local color = C_CurveUtil.EvaluateColorFromBoolean(UnitExists(config.unit), stateColor, black)
    output:SetVertexColor(color:GetRGBA())
end

local function selectUnit(unit)
    config.unit = unit
    status:SetText("当前单位：" .. unit)
    frame:UnregisterAllEvents()
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    if unit == "target" then frame:RegisterEvent("PLAYER_TARGET_CHANGED") end
    if unit == "focus" then frame:RegisterEvent("PLAYER_FOCUS_CHANGED") end
    for _, event in ipairs({ "UNIT_FLAGS", "UNIT_FACTION", "UNIT_HEALTH" }) do
        frame:RegisterUnitEvent(event, unit)
    end
    refresh()
end

for index, item in ipairs({ { "目标", "target" }, { "焦点", "focus" } }) do
    local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    button:SetPoint("TOPLEFT", 4, -22 - (index - 1) * 26)
    button:SetSize(180, 22)
    button:SetText(item[1])
    button:SetScript("OnClick", function() selectUnit(item[2]) end)
end
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 1 then
        elapsedTime = elapsedTime % 1
        refresh()
    end
end)
selectUnit(config.unit)
