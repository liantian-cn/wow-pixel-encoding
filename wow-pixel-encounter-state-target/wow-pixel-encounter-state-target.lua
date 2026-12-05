local TITLE = "目标是否为首领"
local _, ns = ...
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
local function refresh()
    swatch:SetVertexColor(C_CurveUtil.EvaluateColorFromBoolean(UnitIsUnit("target", "boss1"), WHITE, BLACK):GetRGBA())
end
for _, event in ipairs({"ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_ENTERING_WORLD", "INSTANCE_ENCOUNTER_ENGAGE_UNIT"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", refresh)
local elapsed = 0
frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed >= 0.1 then elapsed = elapsed % 0.1; refresh() end
end)
refresh()