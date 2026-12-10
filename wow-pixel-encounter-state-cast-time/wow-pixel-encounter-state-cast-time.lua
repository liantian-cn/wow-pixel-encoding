local TITLE = "首领普通施法时间"
local _, ns = ...
local UPDATE_INTERVAL = 0.1
local frame, _, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
swatch:ClearAllPoints()
swatch:SetPoint("CENTER", -16, 0)
swatch:SetSize(32, 64)
local secondBossSwatch = swatch:GetParent():CreateTexture(nil, "ARTWORK")
secondBossSwatch:SetPoint("LEFT", swatch, "RIGHT")
secondBossSwatch:SetSize(32, 64)
secondBossSwatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local bossSwatches = {swatch, secondBossSwatch}
local elapsedCurve = C_CurveUtil.CreateColorCurve()
elapsedCurve:SetType(Enum.LuaCurveType.Linear)
elapsedCurve:AddPoint(0, BLACK)
elapsedCurve:AddPoint(25.5, WHITE)
local function refresh()
    for bossIndex, bossSwatch in ipairs(bossSwatches) do
        local unit = "boss" .. bossIndex
        local color = BLACK
        if UnitExists(unit) then
            -- 第 11 个返回值 delayTime 用于识别普通施法。
            local delayTime = select(11, UnitCastingInfo(unit))
            if delayTime ~= nil then
                local duration = UnitCastingDuration(unit)
                if issecretvalue(duration) or duration ~= nil then
                    color = duration:EvaluateElapsedDuration(elapsedCurve)
                end
            end
        end
        bossSwatch:SetVertexColor(color:GetRGBA())
    end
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
