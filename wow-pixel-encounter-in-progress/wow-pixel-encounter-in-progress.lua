local TITLE = "遭遇战状态"
local _, ns = ...
local UPDATE_INTERVAL = 1
local frame, _, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
local function refresh()
    local inProgress = C_InstanceEncounter.IsEncounterInProgress()
    local color = C_CurveUtil.EvaluateColorFromBoolean(inProgress, WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("ENCOUNTER_STATE_CHANGED")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
refresh()
