local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelPlayerRoleDB == nil then WowPixelPlayerRoleDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家队伍职责")
SLASH_WOWPIXELPLAYERROLE1 = "/wpplayerrole"
SlashCmdList.WOWPIXELPLAYERROLE = function() frame:Show() end
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)

local UNIT_TOKEN = "player"
local ROLE_TANK = 85 / 255
local ROLE_HEALER = 170 / 255
local ROLE_DAMAGER = 1

local function refresh()
    local role = UnitGroupRolesAssigned(UNIT_TOKEN)
    local gray = 0
    if not issecretvalue(role) then
        if role == "TANK" then
            gray = ROLE_TANK
        elseif role == "HEALER" then
            gray = ROLE_HEALER
        elseif role == "DAMAGER" then
            gray = ROLE_DAMAGER
        end
    end
    swatch:SetVertexColor(gray, gray, gray, 1)
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_ROLES_ASSIGNED")
frame:RegisterEvent("ROLE_CHANGED_INFORM")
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
