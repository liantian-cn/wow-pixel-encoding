local _, ns = ...
if WowPixelPlayerMovingDB == nil then WowPixelPlayerMovingDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("玩家移动状态")
SLASH_WOWPIXELPLAYERMOVING1 = "/wpplayermoving"
SlashCmdList.WOWPIXELPLAYERMOVING = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local output = swatch
output:SetTexture("Interface\\Buttons\\WHITE8X8")
output:SetVertexColor(0, 0, 0, 1)
local random = math.random

local CreateFrame = CreateFrame
local After = C_Timer.After
local EvaluateColorFromBoolean = C_CurveUtil.EvaluateColorFromBoolean
local IsPlayerMoving = IsPlayerMoving

local eventFrame = frame

local function Update()
    if not output then return end
    local color = EvaluateColorFromBoolean(IsPlayerMoving(), WHITE, BLACK)
    output:SetVertexColor((color):GetRGBA())
end

local function Initialize()

    Update()
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_STARTED_MOVING")
eventFrame:RegisterEvent("PLAYER_STOPPED_MOVING")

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
