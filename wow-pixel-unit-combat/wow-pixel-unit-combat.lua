local _, ns = ...
local UPDATE_INTERVAL = 1
WowPixelUnitCombatDB = WowPixelUnitCombatDB or { unit = "player" }
local config = WowPixelUnitCombatDB
local frame, settings, swatch = ns.CreatePixelFrame("单位战斗状态")
local combatTexture = swatch:CreateTexture(nil, "ARTWORK")
combatTexture:SetAllPoints(swatch)
combatTexture:SetTexture("Interface\\Buttons\\WHITE8X8")
combatTexture:SetVertexColor(0, 0, 0, 1)
local BLACK, WHITE = CreateColor(0, 0, 0, 1), CreateColor(1, 1, 1, 1)

local function refresh()
    if config.unit ~= "player" and not UnitExists(config.unit) then
        combatTexture:SetVertexColor(0, 0, 0, 1)
        return
    end
    local color = C_CurveUtil.EvaluateColorFromBoolean(UnitAffectingCombat(config.unit), WHITE, BLACK)
    combatTexture:SetVertexColor(color:GetRGBA())
end

local status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -8)
local function selectUnit(unit)
    config.unit = unit
    frame:UnregisterAllEvents()
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    if unit == "player" then
        frame:RegisterEvent("PLAYER_REGEN_DISABLED")
        frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
        frame:RegisterEvent(unit == "target" and "PLAYER_TARGET_CHANGED" or "PLAYER_FOCUS_CHANGED")
        frame:RegisterUnitEvent("UNIT_FLAGS", unit)
        frame:RegisterUnitEvent("UNIT_FACTION", unit)
        frame:RegisterUnitEvent("UNIT_HEALTH", unit)
    end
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
