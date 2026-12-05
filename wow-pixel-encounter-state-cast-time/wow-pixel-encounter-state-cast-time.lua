local TITLE = "首领普通施法时间"
local _, ns = ...
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
swatch:ClearAllPoints()
swatch:SetPoint("CENTER", -16, 0)
swatch:SetSize(32, 64)
local second = swatch:GetParent():CreateTexture(nil, "ARTWORK")
second:SetPoint("LEFT", swatch, "RIGHT")
second:SetSize(32, 64)
second:SetTexture("Interface\\Buttons\\WHITE8X8")
local cells = {swatch, second}
local curve = C_CurveUtil.CreateColorCurve()
curve:SetType(Enum.LuaCurveType.Linear)
curve:AddPoint(0, BLACK)
curve:AddPoint(25.5, WHITE)
local function refresh()
    for index = 1, 2 do
        local unit = "boss" .. index
        local color = BLACK
        if UnitExists(unit) then
            local delay = select(11, UnitCastingInfo(unit))
            if delay ~= nil then
                local duration = UnitCastingDuration(unit)
                if issecretvalue(duration) or duration ~= nil then
                    color = duration:EvaluateElapsedDuration(curve)
                end
            end
        end
        cells[index]:SetVertexColor(color:GetRGBA())
    end
end
for _, event in ipairs({"ENCOUNTER_START", "ENCOUNTER_END", "PLAYER_ENTERING_WORLD", "INSTANCE_ENCOUNTER_ENGAGE_UNIT"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", refresh)
local elapsed = 0
frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed >= 0.1 then elapsed = elapsed % 0.1; refresh() end
end)
refresh()