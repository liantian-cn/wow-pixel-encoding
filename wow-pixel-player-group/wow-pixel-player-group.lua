local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelPlayerGroupDB == nil then WowPixelPlayerGroupDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家队伍状态")
SLASH_WOWPIXELPLAYERGROUP1 = "/wpplayergroup"
SlashCmdList.WOWPIXELPLAYERGROUP = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)


local function refresh()
    local inGroup = IsInGroup() or IsInRaid()
    local color = C_CurveUtil.EvaluateColorFromBoolean(inGroup, WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("GROUP_JOINED")
frame:RegisterEvent("GROUP_LEFT")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:SetScript("OnEvent", function()
    C_Timer.After(0, refresh)
end)

local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime > UPDATE_INTERVAL then
        elapsedTime = elapsedTime - UPDATE_INTERVAL
        refresh()
    end
end)
