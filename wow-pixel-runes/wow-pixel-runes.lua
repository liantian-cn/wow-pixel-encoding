local _, ns = ...
WowPixelRunesDB = WowPixelRunesDB or {}
local frame, _, output = ns.CreatePixelFrame("可用符文数量")
output:SetTexture("Interface\\Buttons\\WHITE8X8")
local colors = {}
for count = 0, 6 do
    local value = count / 255
    colors[count] = CreateColor(value, value, value, 1)
end
local function update()
    local ready = 0
    for index = 1, 6 do
        local _, _, runeReady = GetRuneCooldown(index)
        if runeReady then ready = ready + 1 end
    end
    output:SetVertexColor(colors[ready]:GetRGBA())
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("RUNE_POWER_UPDATE")
frame:SetScript("OnEvent", function() C_Timer.After(0, update) end)
SLASH_WOWPIXELRUNES1 = "/wprunes"
SlashCmdList.WOWPIXELRUNES = function() frame:Show() end
C_Timer.After(0, update)
