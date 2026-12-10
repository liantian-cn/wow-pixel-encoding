local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelPlayerEmpoweringDB == nil then WowPixelPlayerEmpoweringDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家蓄力施法")
SLASH_WOWPIXELPLAYEREMPOWERING1 = "/wpplayerempowering"
SlashCmdList.WOWPIXELPLAYEREMPOWERING = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)


local function refresh()
    -- 第 9 个引导返回值表示是否为蓄力施法。
    local _, _, _, _, _, _, _, _, empowered = UnitChannelInfo("player")

    if empowered == nil then empowered = false end
    local color = C_CurveUtil.EvaluateColorFromBoolean(empowered, WHITE, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_FAILED", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_FAILED_QUIET", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_DELAYED", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_UPDATE", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_EMPOWER_START", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_EMPOWER_STOP", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_EMPOWER_UPDATE", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTIBLE", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_NOT_INTERRUPTIBLE", "player")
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
