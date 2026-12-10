local _, ns = ...
WowPixelRunesDB = WowPixelRunesDB or {}
local frame, _, swatch = ns.CreatePixelFrame("可用符文数量")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local RUNE_COUNT = 6
local colorsByCount = {}
for count = 0, RUNE_COUNT do
    local gray = count / 255
    colorsByCount[count] = CreateColor(gray, gray, gray, 1)
end
local function refresh()
    local readyCount = 0
    for index = 1, RUNE_COUNT do
        local _, _, runeReady = GetRuneCooldown(index)
        if runeReady then
            readyCount = readyCount + 1
        end
    end
    swatch:SetVertexColor(colorsByCount[readyCount]:GetRGBA())
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("RUNE_POWER_UPDATE")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
SLASH_WOWPIXELRUNES1 = "/wprunes"
SlashCmdList.WOWPIXELRUNES = function() frame:Show() end
C_Timer.After(0, refresh)
