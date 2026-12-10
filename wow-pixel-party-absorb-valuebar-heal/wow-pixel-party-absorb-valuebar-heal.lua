local _, ns = ...
local UPDATE_INTERVAL = 2
WowPixelPartyAbsorbValuebarHealDB = WowPixelPartyAbsorbValuebarHealDB or { player = false }
local config = WowPixelPartyAbsorbValuebarHealDB
local frame, settings, swatch = ns.CreatePixelFrame("治疗吸收比例")
local CELL, CONTENT_CELLS = 4, 5
local canvas = CreateFrame("Frame", nil, swatch)
canvas:SetPoint("CENTER")
local entries = {}
for index = 1, 4 do
    local backing = CreateFrame("Frame", nil, canvas)
    backing:SetPoint("TOPLEFT", canvas, "TOPLEFT", (index - 1) * (CONTENT_CELLS + 1) * CELL, 0)
    backing:SetSize((CONTENT_CELLS + 1) * CELL, CELL)
    local separator = backing:CreateTexture(nil, "BACKGROUND")
    separator:SetAllPoints(backing)
    separator:SetColorTexture(1, 0, 0, 1)
    local content = CreateFrame("Frame", nil, backing)
    content:SetPoint("TOPLEFT", backing, "TOPLEFT", CELL / 2, 0)
    content:SetSize(CONTENT_CELLS * CELL, CELL)
    local black = content:CreateTexture(nil, "BACKGROUND")
    black:SetAllPoints(content)
    black:SetColorTexture(0, 0, 0, 1)
    local bar = CreateFrame("StatusBar", nil, content)
    bar:SetAllPoints(content)
    bar:SetColorFill(1, 1, 1, 1)
    entries[index] = { backing = backing, bar = bar, calculator = CreateUnitHealPredictionCalculator() }
end
local function refresh()
    for index, entry in ipairs(entries) do
        local unit = config.player and "player" or "party" .. index
        if not config.player or index == 1 then
            if not UnitExists(unit) then
                entry.bar:SetMinMaxValues(0, 1)
                entry.bar:SetValue(0)
            else
                UnitGetDetailedHealPrediction(unit, nil, entry.calculator)
                local amount = entry.calculator:GetHealAbsorbs()
                entry.bar:SetMinMaxValues(0, entry.calculator:GetMaximumHealth())
                entry.bar:SetValue(amount)
            end
        end
    end
end
local check = CreateFrame("CheckButton", nil, settings, "UICheckButtonTemplate")
check:SetPoint("TOPLEFT", 4, -8)
check:SetSize(24, 24)
local label = check:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("LEFT", check, "RIGHT", 2, 0)
label:SetText("仅显示玩家")
local function updateLayout()
    check:SetChecked(config.player)
    canvas:SetSize((config.player and 1 or 4) * (CONTENT_CELLS + 1) * CELL, CELL)
    for index, entry in ipairs(entries) do
        entry.backing:SetShown(not config.player or index == 1)
    end
    refresh()
end
check:SetScript("OnClick", function(self)
    config.player = self:GetChecked() == true
    updateLayout()
end)
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "GROUP_JOINED", "GROUP_LEFT", "GROUP_FORMED",
    "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_HEAL_PREDICTION", "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_ABSORB_AMOUNT_CHANGED" }) do
    frame:RegisterEvent(event)
end
local refreshPending = false
frame:SetScript("OnEvent", function()
    if refreshPending then return end
    refreshPending = true
    C_Timer.After(0, function()
        refreshPending = false
        refresh()
    end)
end)
local elapsedTime = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
updateLayout()
C_Timer.After(0, refresh)
