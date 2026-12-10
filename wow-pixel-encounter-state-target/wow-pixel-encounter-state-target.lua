local TITLE = "目标是否为首领"
local _, ns = ...
local UPDATE_INTERVAL = 0.1
local frame, _, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
local function refresh()
    local isBossTarget = UnitIsUnit("target", "boss1")
    local color = C_CurveUtil.EvaluateColorFromBoolean(isBossTarget, WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end
for _, event in ipairs({"ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_ENTERING_WORLD", "INSTANCE_ENCOUNTER_ENGAGE_UNIT"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", refresh)
local elapsedTime = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
refresh()
