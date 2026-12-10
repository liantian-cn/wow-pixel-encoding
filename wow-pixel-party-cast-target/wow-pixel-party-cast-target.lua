local _, ns = ...
local UPDATE_INTERVAL = 0.05
if WowPixelPartyCastTargetDB == nil then WowPixelPartyCastTargetDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("小队施法目标")
swatch:Hide()
-- 分别编码读条状态、剩余时间、技能类别和目标。
local CELL_SIZE = 4
local CAST_STATE_CELL = 1
local REMAINING_TIME_CELL = 2
local SPELL_KIND_CELL = 3
local TARGET_CELL = 4
local CELL_COUNT = 4
local canvas = CreateFrame("Frame", nil, frame)
canvas:SetPoint("TOPLEFT", frame, "TOPLEFT", 12 * 16 + 16, -6 * 16)
canvas:SetSize(CELL_COUNT * CELL_SIZE, CELL_SIZE)
local WHITE = CreateColor(1, 1, 1, 1)
local function createCell(index)
    local texture = canvas:CreateTexture(nil, "ARTWORK")
    texture:SetPoint("TOPLEFT", canvas, "TOPLEFT", (index - 1) * CELL_SIZE, 0)
    texture:SetSize(CELL_SIZE, CELL_SIZE)
    texture:SetColorTexture(0, 0, 0, 1)
    return {
        setCell = function(_, color) texture:SetColorTexture(color:GetRGBA()) end,
        setCellRGBA = function(_, r, g, b) texture:SetColorTexture(r, g, b, 1) end,
    }
end
local remainingCurve = C_CurveUtil.CreateColorCurve()
remainingCurve:SetType(Enum.LuaCurveType.Linear)
for _, point in ipairs({ {0,255}, {10,155}, {30,115}, {120,25}, {245,0} }) do
    local gray = point[2] / 255
    remainingCurve:AddPoint(point[1], CreateColor(gray, gray, gray, 1))
end
local cells = {}
local pendingByGUID = {}
local activeGUID, activeTargetCode, activeSpellKindCode = nil, 0, 0
local units = { "player", "party1", "party2", "party3", "party4" }
local events = CreateFrame("Frame")

local function getSpellKindCode(spellID)
    if issecretvalue(spellID) or spellID == nil then return 0 end
    if spellID == 82326 then return 1 end
    if spellID == 19750 then return 2 end
    return 3
end

local function findTargetCode(targetName)
    if issecretvalue(targetName) or targetName == nil or targetName == "" then return 0 end
    local found = 0
    for index, unit in ipairs(units) do
        if UnitExists(unit) then
            local name, realm = UnitFullName(unit)
            if not issecretvalue(name) and not issecretvalue(realm) and name then
                local fullName = realm and realm ~= "" and (name .. "-" .. realm) or name
                -- 同名匹配到多个单位时输出未知目标。
                if targetName == name or targetName == fullName then
                    if found ~= 0 then return 0 end
                    found = index
                end
            end
        end
    end
    return found
end

local function writeGrayCode(cell, value)
    local gray = value / 255
    cell:setCellRGBA(gray, gray, gray)
end

local function refresh()
    if not cells[CAST_STATE_CELL] then return end
    local _, _, _, _, _, _, _, _, spellID, _, delayTime = UnitCastingInfo("player")
    local isEmpowered = select(9, UnitChannelInfo("player"))
    local state, remaining = 0, WHITE
    if delayTime ~= nil then
        state = 1
        local duration = UnitCastingDuration("player")
        if issecretvalue(duration) or duration ~= nil then
            remaining = duration:EvaluateRemainingDuration(remainingCurve)
        end
        if activeSpellKindCode == 0 then activeSpellKindCode = getSpellKindCode(spellID) end
    elseif isEmpowered ~= nil then
        state = 2
        activeGUID, activeTargetCode, activeSpellKindCode = nil, 0, 0
    else
        activeGUID, activeTargetCode, activeSpellKindCode = nil, 0, 0
    end
    writeGrayCode(cells[CAST_STATE_CELL], state)
    cells[REMAINING_TIME_CELL]:setCell(remaining)
    writeGrayCode(cells[SPELL_KIND_CELL], activeSpellKindCode)
    writeGrayCode(cells[TARGET_CELL], activeTargetCode)
end

local rosterEvents = {
    PLAYER_ENTERING_WORLD = true, GROUP_ROSTER_UPDATE = true,
    GROUP_JOINED = true, GROUP_LEFT = true, GROUP_FORMED = true,
}
for event in pairs(rosterEvents) do events:RegisterEvent(event) end
for _, event in ipairs({
    "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP",
    "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP",
}) do events:RegisterUnitEvent(event, "player") end

events:SetScript("OnEvent", function(_, event, _, arg1, arg2, arg3)
    if rosterEvents[event] then
        pendingByGUID = {}
        activeGUID, activeTargetCode, activeSpellKindCode = nil, 0, 0
    elseif event == "UNIT_SPELLCAST_SENT" then
        local targetName, castGUID, spellID = arg1, arg2, arg3
        if not issecretvalue(castGUID) and castGUID then
            -- 发送时记录目标，开始读条时按同一施法 GUID 取出。
            pendingByGUID[castGUID] = { target = findTargetCode(targetName), kind = getSpellKindCode(spellID) }
        end
    elseif event == "UNIT_SPELLCAST_START" then
        local castGUID, spellID = arg1, arg2
        activeGUID, activeTargetCode, activeSpellKindCode = nil, 0, getSpellKindCode(spellID)
        if not issecretvalue(castGUID) and castGUID then
            local request = pendingByGUID[castGUID]
            activeGUID = castGUID
            if request then activeTargetCode = request.target end
            pendingByGUID[castGUID] = nil
        end
    elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_SUCCEEDED"
        or event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_FAILED_QUIET"
        or event == "UNIT_SPELLCAST_INTERRUPTED" then
        local castGUID = arg1
        if not issecretvalue(castGUID) and castGUID then
            pendingByGUID[castGUID] = nil
            if castGUID == activeGUID then activeGUID, activeTargetCode, activeSpellKindCode = nil, 0, 0 end
        end
    end
    C_Timer.After(0, refresh)
end)
local elapsedTime = 0
events:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
local function initializeCells()
    for cellIndex = 1, CELL_COUNT do
        cells[cellIndex] = createCell(cellIndex)
    end
    refresh()
end
C_Timer.After(0, initializeCells)
