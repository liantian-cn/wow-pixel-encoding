local _, ns = ...
local UPDATE_INTERVAL = 0.1
if WowPixelAssistedCombatIconDB == nil then WowPixelAssistedCombatIconDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("辅助战斗推荐图标")
SLASH_WOWPIXELASSISTEDCOMBATICON1 = "/wpassistedcombaticon"
SlashCmdList.WOWPIXELASSISTEDCOMBATICON = function() frame:Show() end
swatch:Hide()


local function refresh()
    local spellID = C_AssistedCombat.GetNextCastSpell(false)
    if spellID == nil then
        swatch:Hide()
        return
    end

    swatch:SetTexture(C_Spell.GetSpellTexture(spellID))
    swatch:Show()
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:SetScript("OnEvent", function()
    C_Timer.After(0, refresh)
end)
local elapsedTime = -math.random() * UPDATE_INTERVAL
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
C_Timer.After(0, refresh)
