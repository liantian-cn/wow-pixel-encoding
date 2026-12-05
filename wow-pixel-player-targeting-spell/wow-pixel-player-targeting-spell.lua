local _, ns = ...
if WowPixelPlayerTargetingSpellDB == nil then WowPixelPlayerTargetingSpellDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("技能目标选择状态")
SLASH_WOWPIXELPLAYERTARGETINGSPELL1 = "/wpplayertargetingspell"
SlashCmdList.WOWPIXELPLAYERTARGETINGSPELL = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local output = swatch
output:SetTexture("Interface\\Buttons\\WHITE8X8")
output:SetVertexColor(0, 0, 0, 1)
local random = math.random

local CreateFrame = CreateFrame
local After = C_Timer.After
local EvaluateColorFromBoolean = C_CurveUtil.EvaluateColorFromBoolean
local SpellIsTargeting = SpellIsTargeting

local eventFrame = frame

local function Update()
    if not output then return end
    local color = EvaluateColorFromBoolean(SpellIsTargeting(), WHITE, BLACK)
    output:SetVertexColor((color):GetRGBA())
end

local function Initialize()

    Update()
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("CURRENT_SPELL_CAST_CHANGED")

eventFrame:SetScript("OnEvent", function()
    After(0, Update)
end)

local elapsedTime = -random() * 0.1
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 0.1 then
        elapsedTime = elapsedTime % 0.1
        Update()
    end
end)
C_Timer.After(0, Initialize)
