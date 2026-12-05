local _, ns = ...
if WowPixelPlayerGroupDB == nil then WowPixelPlayerGroupDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("玩家队伍状态")
SLASH_WOWPIXELPLAYERGROUP1 = "/wpplayergroup"
SlashCmdList.WOWPIXELPLAYERGROUP = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local output = swatch
output:SetTexture("Interface\\Buttons\\WHITE8X8")
output:SetVertexColor(0, 0, 0, 1)
local random = math.random
local CreateFrame = CreateFrame
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid

local UPDATE_INTERVAL = 1
local UNIT_TOKEN = "player"

local eventFrame = frame

local function update()
    if not output then return end
    output:SetVertexColor(C_CurveUtil.EvaluateColorFromBoolean(IsInGroup() or IsInRaid(), WHITE, BLACK):GetRGBA())
end

local function initialize()

end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("GROUP_JOINED")
eventFrame:RegisterEvent("GROUP_LEFT")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
eventFrame:SetScript("OnEvent", function()
    After(0, function() update() end)
end)

local fastTimeElapsed = -random()
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    fastTimeElapsed = fastTimeElapsed + elapsed
    if fastTimeElapsed > UPDATE_INTERVAL then
        fastTimeElapsed = fastTimeElapsed - UPDATE_INTERVAL
        update()
    end
end)

C_Timer.After(0, initialize)
