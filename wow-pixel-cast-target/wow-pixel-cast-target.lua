local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelCastTargetDB == nil then WowPixelCastTargetDB = {} end
local PARTY_LIMIT = 4
local RAID_LIMIT = 40
local RAID_CODE_OFFSET = 5
local GRAYSCALE_STEP = 5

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
local function matchesTargetName(unit, targetName)
    if not UnitExists(unit) then return false end
    local unitName = UnitName(unit)
    return not issecretvalue(unitName) and unitName ~= nil and unitName == targetName
end
local function writeTargetCode(code)
    local gray = code * GRAYSCALE_STEP / 255
    swatch:SetVertexColor(gray, gray, gray, 1)
end
local function recordTargetByName(targetName)
    -- 秘密目标名无法比较，保留上次输出直到清零。
    if issecretvalue(targetName) then return end
    if targetName == nil then
        clear()
        return
    end
    if matchesTargetName("player", targetName) then
        writeTargetCode(1)
        return
    end
    for index = 1, PARTY_LIMIT do
        if matchesTargetName("party" .. index, targetName) then
            writeTargetCode(index + 1)
            return
        end
    end
    for index = 1, RAID_LIMIT do
        if matchesTargetName("raid" .. index, targetName) then
            writeTargetCode(index + RAID_CODE_OFFSET)
            return
        end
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
        if event == "UNIT_SPELLCAST_SENT" then
            recordTargetByName(targetName)
        else
            clear()
        end
    end)
end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime > UPDATE_INTERVAL then
        elapsedTime = elapsedTime - UPDATE_INTERVAL
        clear()
    end
end)
