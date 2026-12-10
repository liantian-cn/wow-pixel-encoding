local _, ns = ...
local UPDATE_INTERVAL = 1
WowPixelUnitAliveDB = WowPixelUnitAliveDB or { unit = "player" }
local config = WowPixelUnitAliveDB
local frame, settings, swatch = ns.CreatePixelFrame("单位是否存活")
local lifeTexture = swatch:CreateTexture(nil, "ARTWORK")
lifeTexture:SetAllPoints(swatch)
lifeTexture:SetTexture("Interface\\Buttons\\WHITE8X8")
lifeTexture:SetVertexColor(0, 0, 0, 1)
local BLACK, WHITE = CreateColor(0, 0, 0, 1), CreateColor(1, 1, 1, 1)

local function refresh()
    local color = C_CurveUtil.EvaluateColorFromBoolean(UnitIsDeadOrGhost(config.unit), BLACK, WHITE)
    -- 目标与焦点不存在时覆盖为黑色。
    if config.unit ~= "player" then
        color = C_CurveUtil.EvaluateColorFromBoolean(UnitExists(config.unit), color, BLACK)
    end
    lifeTexture:SetVertexColor(color:GetRGBA())
end

local status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -8)
local function selectUnit(unit)
    config.unit = unit
    frame:UnregisterAllEvents()
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    if unit == "player" then
        frame:RegisterEvent("PLAYER_DEAD")
        frame:RegisterEvent("PLAYER_ALIVE")
        frame:RegisterEvent("PLAYER_UNGHOST")
    else
        frame:RegisterEvent(unit == "target" and "PLAYER_TARGET_CHANGED" or "PLAYER_FOCUS_CHANGED")
        frame:RegisterUnitEvent("UNIT_FACTION", unit)
    end
    frame:RegisterUnitEvent("UNIT_FLAGS", unit)
    frame:RegisterUnitEvent("UNIT_HEALTH", unit)
    status:SetText("当前单位：" .. unit)
    refresh()
end

for index, unit in ipairs({ "player", "target", "focus" }) do
    local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    button:SetPoint("TOPLEFT", 4, -12 - index * 28)
    button:SetSize(180, 22)
    button:SetText(unit)
    button:SetScript("OnClick", function() selectUnit(unit) end)
end
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
selectUnit(config.unit)
C_Timer.After(0, refresh)
