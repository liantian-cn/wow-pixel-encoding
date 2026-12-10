local _, ns = ...
local UPDATE_INTERVAL = 0.1
local DB_KEY = "wow-pixel-spell-recharge-time-db"
if WowPixelSpellRechargeTimeDB == nil then WowPixelSpellRechargeTimeDB = {} end
if WowPixelSpellRechargeTimeDB[DB_KEY] == nil then WowPixelSpellRechargeTimeDB[DB_KEY] = { spellIDs = {} } end
local config = WowPixelSpellRechargeTimeDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame("技能充能恢复时间")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local BLACK = CreateColor(0, 0, 0, 1)
local remainingCurve = C_CurveUtil.CreateColorCurve()
remainingCurve:SetType(Enum.LuaCurveType.Linear)
for _, point in ipairs({{0, 255}, {10, 155}, {30, 115}, {120, 25}, {245, 0}}) do
    local gray = point[2] / 255
    remainingCurve:AddPoint(point[1], CreateColor(gray, gray, gray, 1))
end

local status
local selectedSpellID
local function selectSpell()
    selectedSpellID = nil
    for _, id in ipairs(config.spellIDs) do
        if C_SpellBook.IsSpellInSpellBook(id) or C_SpellBook.IsSpellKnown(id) then
            selectedSpellID = id
            break
        end
    end
    status:SetText(selectedSpellID and ("当前技能 ID：" .. selectedSpellID) or
        (#config.spellIDs > 0 and "未学会列表中的技能" or "尚未设置技能"))
end
local function refresh()
    local color = BLACK
    if selectedSpellID then
        local duration = C_Spell.GetSpellChargeDuration(selectedSpellID)
        -- 原生持续时间对象直接计算恢复剩余时间对应的颜色。
        if issecretvalue(duration) or duration ~= nil then
            color = duration:EvaluateRemainingDuration(remainingCurve)
        end
    end
    swatch:SetVertexColor(color:GetRGBA())
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
label:SetText("候选技能 ID（逗号分隔）")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -23)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetText(table.concat(config.spellIDs, ","))
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -46)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置")
status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -76)
status:SetWidth(settings:GetWidth() - 8)
status:SetJustifyH("LEFT")

local function applySettings()
    local ids = {}
    for item in input:GetText():gsub("，", ","):gmatch("[^,]+") do
        local digits = item:match("^%s*(%d+)%s*$")
        local id = digits and tonumber(digits)
        if id and id >= 1 and id <= 2147483647 then ids[#ids + 1] = id end
    end
    if #ids == 0 then
        status:SetText("没有有效技能 ID，设置未更改。")
        return
    end
    config.spellIDs = ids
    selectSpell()
    refresh()
    input:ClearFocus()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "SPELLS_CHANGED", "SPELL_UPDATE_CHARGES"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event)
    C_Timer.After(0, function()
        if event == "PLAYER_ENTERING_WORLD" or event == "SPELLS_CHANGED" then selectSpell() end
        refresh()
    end)
end)
local elapsedTime = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
C_Timer.After(0, function()
    selectSpell()
    refresh()
end)
