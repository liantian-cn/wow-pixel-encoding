local _, ns = ...
WowPixelSpecBoilingPointDB = WowPixelSpecBoilingPointDB or {}
local frame, _, output = ns.CreatePixelFrame("沸点事件倒计时")
output:SetTexture("Interface\\Buttons\\WHITE8X8")
local SPELL_ID, DURATION = 1265982, 3
local deadline, elapsedTime = 0, 0
local function refresh()
    local remaining = math.max(0, math.min(DURATION, deadline - GetTime()))
    local brightness = math.ceil(remaining * 10) / 255
    output:SetVertexColor(brightness, brightness, brightness, 1)
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
frame:SetScript("OnEvent", function(_, event, spellID)
    if event == "PLAYER_ENTERING_WORLD" then
        deadline = 0
    else
        if issecretvalue(spellID) or spellID ~= SPELL_ID then return end
        deadline = GetTime() + DURATION
    end
    elapsedTime = 0
    refresh()
end)
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 0.1 then
        elapsedTime = elapsedTime % 0.1
        refresh()
    end
end)
SLASH_WOWPIXELSPECBOILINGPOINT1 = "/wpboilingpoint"
SlashCmdList.WOWPIXELSPECBOILINGPOINT = function() frame:Show() end
refresh()
