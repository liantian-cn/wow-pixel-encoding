local _, ns = ...
if WowPixelCastTargetDB == nil then WowPixelCastTargetDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("玩家施法目标短时记录")
SLASH_WOWPIXELCASTTARGET1 = "/wpcasttarget"
SlashCmdList.WOWPIXELCASTTARGET = function() frame:Show() end
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
label:SetWidth(settings:GetWidth() - 8)
label:SetJustifyH("LEFT")
label:SetText("记录玩家发送施法时的目标；每秒清零。")

local function clear()
    swatch:SetVertexColor(0, 0, 0, 1)
end
local function matches(unit, targetName)
    if not UnitExists(unit) then return false end
    local unitName = UnitName(unit)
    return not issecretvalue(unitName) and unitName ~= nil and unitName == targetName
end
local function setTarget(code)
    local value = code * 5 / 255
    swatch:SetVertexColor(value, value, value, 1)
end
local function setCastTarget(targetName)
    if issecretvalue(targetName) then return end
    if targetName == nil then clear(); return end
    if matches("player", targetName) then setTarget(1); return end
    for index = 1, 4 do
        if matches("party" .. index, targetName) then setTarget(index + 1); return end
    end
    for index = 1, 40 do
        if matches("raid" .. index, targetName) then setTarget(index + 5); return end
    end
    clear()
end
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
for _, event in ipairs({
    "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_SUCCEEDED",
}) do
    frame:RegisterUnitEvent(event, "player")
end
frame:SetScript("OnEvent", function(_, event, _, targetName)
    C_Timer.After(0, function()
        if event == "UNIT_SPELLCAST_SENT" then setCastTarget(targetName) else clear() end
    end)
end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime > 1 then
        elapsedTime = elapsedTime - 1
        clear()
    end
end)
