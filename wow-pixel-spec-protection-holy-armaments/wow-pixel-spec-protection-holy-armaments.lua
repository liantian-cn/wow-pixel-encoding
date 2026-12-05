local _, ns = ...
WowPixelSpecProtectionHolyArmamentsDB = WowPixelSpecProtectionHolyArmamentsDB or {}
local frame, _, output = ns.CreatePixelFrame("防护圣骑圣佑军械")
output:SetTexture("Interface\\Buttons\\WHITE8X8")
local function refresh()
    local state = 0
    local _, class = UnitClass("player")
    if class == "PALADIN" and GetSpecialization() == 2 then
        local spellID = C_Spell.GetOverrideSpell(375576)
        if not issecretvalue(spellID) then
            if spellID == 432459 then state = 1
            elseif spellID == 432472 then state = 2 end
        end
    end
    local value = state / 255
    output:SetVertexColor(value, value, value, 1)
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
frame:RegisterEvent("SPELL_UPDATE_ICON")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 1 then
        elapsedTime = elapsedTime % 1
        refresh()
    end
end)
SLASH_WOWPIXELSPECPROTECTIONHOLYARMAMENTS1 = "/wpholyarmaments"
SlashCmdList.WOWPIXELSPECPROTECTIONHOLYARMAMENTS = function() frame:Show() end
C_Timer.After(0, refresh)
