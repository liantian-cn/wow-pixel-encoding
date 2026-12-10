local _, ns = ...
local UPDATE_INTERVAL = 0.1
if WowPixelPlayerTargetingSpellDB == nil then WowPixelPlayerTargetingSpellDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("技能目标选择状态")
SLASH_WOWPIXELPLAYERTARGETINGSPELL1 = "/wpplayertargetingspell"
SlashCmdList.WOWPIXELPLAYERTARGETINGSPELL = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)

local function refresh()
    local color = C_CurveUtil.EvaluateColorFromBoolean(SpellIsTargeting(), WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("CURRENT_SPELL_CAST_CHANGED")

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
