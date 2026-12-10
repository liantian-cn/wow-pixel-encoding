local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelPlayerSelfTargetDB == nil then WowPixelPlayerSelfTargetDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家选中自己")
SLASH_WOWPIXELPLAYERSELFTARGET1 = "/wpplayerselftarget"
SlashCmdList.WOWPIXELPLAYERSELFTARGET = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)


local function refresh()
    local isSelfTarget = UnitIsUnit("player", "target")
    local color = C_CurveUtil.EvaluateColorFromBoolean(isSelfTarget, WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")

frame:SetScript("OnEvent", function()
    C_Timer.After(0, refresh)
end)

local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
C_Timer.After(0, refresh)
