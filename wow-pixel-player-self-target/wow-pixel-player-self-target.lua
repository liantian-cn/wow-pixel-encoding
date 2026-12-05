local _, ns = ...
if WowPixelPlayerSelfTargetDB == nil then WowPixelPlayerSelfTargetDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("玩家选中自己")
SLASH_WOWPIXELPLAYERSELFTARGET1 = "/wpplayerselftarget"
SlashCmdList.WOWPIXELPLAYERSELFTARGET = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local output = swatch
output:SetTexture("Interface\\Buttons\\WHITE8X8")
output:SetVertexColor(0, 0, 0, 1)
local random = math.random

local CreateFrame = CreateFrame
local After = C_Timer.After
local EvaluateColorFromBoolean = C_CurveUtil.EvaluateColorFromBoolean
local UnitIsUnit = UnitIsUnit

local eventFrame = frame

local function Update()
    if not output then return end
    local color = EvaluateColorFromBoolean(UnitIsUnit("player", "target"), WHITE, BLACK)
    output:SetVertexColor((color):GetRGBA())
end

local function Initialize()

    Update()
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")

eventFrame:SetScript("OnEvent", function()
    After(0, Update)
end)

local elapsedTime = -random()
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 1 then
        elapsedTime = elapsedTime % 1
        Update()
    end
end)
C_Timer.After(0, Initialize)
