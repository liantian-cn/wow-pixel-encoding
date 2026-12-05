local _, ns = ...
if WowPixelAssistedCombatIconDB == nil then WowPixelAssistedCombatIconDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("辅助战斗推荐图标")
SLASH_WOWPIXELASSISTEDCOMBATICON1 = "/wpassistedcombaticon"
SlashCmdList.WOWPIXELASSISTEDCOMBATICON = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local icon = swatch
icon:Hide()
local random = math.random

local CreateFrame = CreateFrame
local After = C_Timer.After
local GetNextCastSpell = C_AssistedCombat.GetNextCastSpell
local GetSpellTexture = C_Spell.GetSpellTexture

local eventFrame = frame

local function Refresh()

    local spellID = GetNextCastSpell(false)
    if spellID == nil then icon:Hide(); return end

    icon:SetTexture(GetSpellTexture(spellID))
    icon:Show()

end

local function Initialize()

    Refresh()
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("SPELLS_CHANGED")
eventFrame:SetScript("OnEvent", function(_, event)
    After(0, function()
        Refresh()
    end)
end)
local elapsedTime = -random() * 0.1
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 0.1 then
        elapsedTime = elapsedTime % 0.1
        Refresh()
    end
end)
C_Timer.After(0, Initialize)
