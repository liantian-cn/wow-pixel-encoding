local TITLE = "遭遇战状态"
local _, ns = ...
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
local function refresh()
    swatch:SetVertexColor(C_CurveUtil.EvaluateColorFromBoolean(C_InstanceEncounter.IsEncounterInProgress(), WHITE, BLACK):GetRGBA())
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("ENCOUNTER_STATE_CHANGED")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsed = -math.random()
frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed >= 1 then elapsed = elapsed % 1; refresh() end
end)
refresh()