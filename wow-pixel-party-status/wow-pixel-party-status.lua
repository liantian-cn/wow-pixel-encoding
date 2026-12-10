local _, ns = ...
if WowPixelPartyStatusDB == nil then WowPixelPartyStatusDB = {} end
local config = WowPixelPartyStatusDB
local frame, settings, swatch = ns.CreatePixelFrame("小队状态板")
swatch:Hide()
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
label:SetText("射程技能 ID")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -23)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetText(config.spellID and tostring(config.spellID) or "")
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -46)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置")
local status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -76)
status:SetWidth(settings:GetWidth() - 8)
status:SetJustifyH("LEFT")
status:SetText(config.spellID and ("当前技能 ID：" .. config.spellID) or "尚未设置技能")
local function apply()
    local digits = input:GetText():match("^%s*(%d+)%s*$")
    local id = digits and tonumber(digits)
    if not id or id < 1 or id > 2147483647 then
        status:SetText("请输入有效技能 ID，设置未更改。")
        return
    end
    config.spellID = id
    status:SetText("当前技能 ID：" .. id)
    input:ClearFocus()
end
button:SetScript("OnClick", apply)
input:SetScript("OnEnterPressed", apply)
-- 按属性分组，每组依次输出 party1 至 party4。
local CELL = 4
local RANGE_UPDATE_INTERVAL = 0.1
local STATUS_UPDATE_INTERVAL = 2
local USE_PREDICTED_HEALTH = true
local UNITS = { "party1", "party2", "party3", "party4" }
local FIELDS = { "exists", "alive", "connected", "can_assist", "health_pct",
    "role", "class_id", "in_range", "damage_absorb_present", "heal_absorb_present" }
local canvas = CreateFrame("Frame", nil, frame)
canvas:SetPoint("TOPLEFT", frame, "TOPLEFT", 12 * 16 + 16, -6 * 16)
canvas:SetSize(#FIELDS * #UNITS * CELL, CELL)
local WHITE, BLACK = CreateColor(1, 1, 1, 1), CreateColor(0, 0, 0, 1)
local healthCurve = C_CurveUtil.CreateColorCurve()
healthCurve:SetType(Enum.LuaCurveType.Linear)
healthCurve:AddPoint(0, BLACK)
healthCurve:AddPoint(1, WHITE)
local slots = {}
for fieldIndex, field in ipairs(FIELDS) do
    for unitIndex, unit in ipairs(UNITS) do
        local backing = CreateFrame("Frame", nil, canvas)
        backing:SetPoint("TOPLEFT", canvas, "TOPLEFT", ((fieldIndex - 1) * #UNITS + unitIndex - 1) * CELL, 0)
        backing:SetSize(CELL, CELL)
        local texture = backing:CreateTexture(nil, "BACKGROUND")
        texture:SetAllPoints(backing)
        texture:SetColorTexture(0, 0, 0, 1)
        local slot = { unit = unit, field = field, texture = texture }
        if field == "damage_absorb_present" or field == "heal_absorb_present" then
            local bar = CreateFrame("StatusBar", nil, backing)
            bar:SetAllPoints(backing)
            bar:SetMinMaxValues(0, 1)
            bar:SetColorFill(1, 1, 1, 1)
            slot.bar = bar
        end
        slots[#slots + 1] = slot
    end
end
local function colorFromBoolean(value)
    if not issecretvalue(value) and value == nil then value = false end
    return C_CurveUtil.EvaluateColorFromBoolean(value, WHITE, BLACK)
end
local function colorFromCode(value)
    if issecretvalue(value) or value == nil then value = 0 end
    local gray = value / 255
    return CreateColor(gray, gray, gray, 1)
end
local function refresh(onlyField)
    for _, slot in ipairs(slots) do
        local unit, field = slot.unit, slot.field
        if not onlyField or field == onlyField then
            local color = BLACK
            if not UnitExists(unit) then
                if slot.bar then slot.bar:SetValue(0) end
            elseif field == "exists" then
                color = WHITE
            elseif field == "alive" then
                color = C_CurveUtil.EvaluateColorFromBoolean(UnitIsDeadOrGhost(unit), BLACK, WHITE)
            elseif field == "connected" then
                color = colorFromBoolean(UnitIsConnected(unit))
            elseif field == "can_assist" then
                color = colorFromBoolean(UnitCanAssist("player", unit))
            elseif field == "health_pct" then
                color = UnitHealthPercent(unit, USE_PREDICTED_HEALTH, healthCurve)
            elseif field == "in_range" then
                if config.spellID then
                    color = colorFromBoolean(C_Spell.IsSpellInRange(config.spellID, unit))
                end
            elseif field == "role" then
                local role = UnitGroupRolesAssigned(unit)
                local value = 5
                if not issecretvalue(role) then value = ({ TANK = 1, HEALER = 2, DAMAGER = 3 })[role] or 5 end
                color = colorFromCode(value)
            elseif field == "class_id" then
                local _, _, classID = UnitClass(unit)
                color = colorFromCode(classID)
            elseif field == "damage_absorb_present" then
                slot.bar:SetValue(UnitGetTotalAbsorbs(unit))
            elseif field == "heal_absorb_present" then
                slot.bar:SetValue(UnitGetTotalHealAbsorbs(unit))
            end
            slot.texture:SetColorTexture(color:GetRGBA())
        end
    end
end
local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "GROUP_JOINED", "GROUP_LEFT", "GROUP_FORMED",
    "PARTY_MEMBER_ENABLE", "PARTY_MEMBER_DISABLE", "UNIT_CONNECTION", "UNIT_FLAGS", "UNIT_TARGETABLE_CHANGED",
    "PLAYER_ROLES_ASSIGNED", "SPELLS_CHANGED", "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_HEAL_PREDICTION",
    "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_ABSORB_AMOUNT_CHANGED" }) do events:RegisterEvent(event) end
local pending = false
events:SetScript("OnEvent", function()
    if pending then return end
    pending = true
    C_Timer.After(0, function()
        pending = false
        refresh()
    end)
end)
local rangeElapsedTime, statusElapsedTime = 0, 0
events:SetScript("OnUpdate", function(_, delta)
    rangeElapsedTime, statusElapsedTime = rangeElapsedTime + delta, statusElapsedTime + delta
    if rangeElapsedTime >= RANGE_UPDATE_INTERVAL then
        rangeElapsedTime = rangeElapsedTime % RANGE_UPDATE_INTERVAL
        refresh("in_range")
    end
    if statusElapsedTime >= STATUS_UPDATE_INTERVAL then
        statusElapsedTime = statusElapsedTime % STATUS_UPDATE_INTERVAL
        refresh()
    end
end)
C_Timer.After(0, refresh)
