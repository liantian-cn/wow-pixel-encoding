local _, ns = ...
local UPDATE_INTERVAL = 1
local HOLY_ARMAMENTS_SPELL_ID = 375576
local HOLY_BULWARK_SPELL_ID = 432459
local SACRED_WEAPON_SPELL_ID = 432472
local UNKNOWN_CODE = 0
local HOLY_BULWARK_CODE = 1
local SACRED_WEAPON_CODE = 2
local PROTECTION_SPEC_INDEX = 2

WowPixelSpecProtectionHolyArmamentsDB = WowPixelSpecProtectionHolyArmamentsDB or {}
local frame, _, swatch = ns.CreatePixelFrame("防护圣骑圣佑军械")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local function refresh()
    local stateCode = UNKNOWN_CODE
    local _, classToken = UnitClass("player")
    if classToken == "PALADIN" and GetSpecialization() == PROTECTION_SPEC_INDEX then
        local overrideSpellID = C_Spell.GetOverrideSpell(HOLY_ARMAMENTS_SPELL_ID)
        -- 秘密替换 ID 无法比较，保留本次的未知编码。
        if not issecretvalue(overrideSpellID) then
            if overrideSpellID == HOLY_BULWARK_SPELL_ID then
                stateCode = HOLY_BULWARK_CODE
            elseif overrideSpellID == SACRED_WEAPON_SPELL_ID then
                stateCode = SACRED_WEAPON_CODE
            end
        end
    end
    local gray = stateCode / 255
    swatch:SetVertexColor(gray, gray, gray, 1)
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
frame:RegisterEvent("SPELL_UPDATE_ICON")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
SLASH_WOWPIXELSPECPROTECTIONHOLYARMAMENTS1 = "/wpholyarmaments"
SlashCmdList.WOWPIXELSPECPROTECTIONHOLYARMAMENTS = function() frame:Show() end
C_Timer.After(0, refresh)
