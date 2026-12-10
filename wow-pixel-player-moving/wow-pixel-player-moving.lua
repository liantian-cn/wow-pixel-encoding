local _, ns = ...
local UPDATE_INTERVAL = 0.1
if WowPixelPlayerMovingDB == nil then WowPixelPlayerMovingDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家移动状态")
SLASH_WOWPIXELPLAYERMOVING1 = "/wpplayermoving"
SlashCmdList.WOWPIXELPLAYERMOVING = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)

local function refresh()
    local color = C_CurveUtil.EvaluateColorFromBoolean(IsPlayerMoving(), WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_STARTED_MOVING")
frame:RegisterEvent("PLAYER_STOPPED_MOVING")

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
