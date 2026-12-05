local _, ns = ...
if WowPixelPlayerRoleDB == nil then WowPixelPlayerRoleDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("玩家队伍职责")
SLASH_WOWPIXELPLAYERROLE1 = "/wpplayerrole"
SlashCmdList.WOWPIXELPLAYERROLE = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local output = swatch
output:SetTexture("Interface\\Buttons\\WHITE8X8")
output:SetVertexColor(0, 0, 0, 1)
local random = math.random
local CreateFrame = CreateFrame
local UnitGroupRolesAssigned = UnitGroupRolesAssigned
local issecretvalue = issecretvalue

local UPDATE_INTERVAL = 1
local UNIT_TOKEN = "player"
local ROLE_TANK = 85 / 255
local ROLE_HEALER = 170 / 255
local ROLE_DAMAGER = 1

local eventFrame = frame

local function update()
    if not output then return end
    local role = UnitGroupRolesAssigned(UNIT_TOKEN)
    local value = 0
    if not issecretvalue(role) then
        if role == "TANK" then
            value = ROLE_TANK
        elseif role == "HEALER" then
            value = ROLE_HEALER
        elseif role == "DAMAGER" then
            value = ROLE_DAMAGER
        end
    end
    output:SetVertexColor(value, value, value, 1)
end

local function initialize()

end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_ROLES_ASSIGNED")
eventFrame:RegisterEvent("ROLE_CHANGED_INFORM")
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
