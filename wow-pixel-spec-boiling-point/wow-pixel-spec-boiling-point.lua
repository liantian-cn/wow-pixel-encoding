local _, ns = ...
local UPDATE_INTERVAL = 0.1
WowPixelSpecBoilingPointDB = WowPixelSpecBoilingPointDB or {}
local frame, _, swatch = ns.CreatePixelFrame("沸点事件倒计时")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local SPELL_ID = 1265982
local COUNTDOWN_SECONDS = 3
local GRAYSCALE_STEPS_PER_SECOND = 10
local deadline, elapsedTime = 0, 0
local function refresh()
    local remaining = math.max(0, math.min(COUNTDOWN_SECONDS, deadline - GetTime()))
    local brightness = math.ceil(remaining * GRAYSCALE_STEPS_PER_SECOND) / 255
    swatch:SetVertexColor(brightness, brightness, brightness, 1)
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
frame:SetScript("OnEvent", function(_, event, spellID)
    if event == "PLAYER_ENTERING_WORLD" then
        deadline = 0
    else
        if issecretvalue(spellID) or spellID ~= SPELL_ID then return end
        -- 匹配的冷却事件重启本地倒计时。
        deadline = GetTime() + COUNTDOWN_SECONDS
    end
    elapsedTime = 0
    refresh()
end)
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
SLASH_WOWPIXELSPECBOILINGPOINT1 = "/wpboilingpoint"
SlashCmdList.WOWPIXELSPECBOILINGPOINT = function() frame:Show() end
refresh()
