local _, ns = ...
local UPDATE_INTERVAL = 0.1
local TITLE = "技能冷却显示"
local DB_KEY = "wow-pixel-spell-cooldown-db"
-- TOC 先加载角色存档；仅在首次使用时创建默认设置。
if WowPixelSpellCooldownDB == nil then WowPixelSpellCooldownDB = {} end
if WowPixelSpellCooldownDB[DB_KEY] == nil then
    WowPixelSpellCooldownDB[DB_KEY] = { spellIDs = {}, ignoreGCD = true }
end
local config = WowPixelSpellCooldownDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")

-- 直接让持续时间对象计算颜色，不在 Lua 中比较剩余秒数。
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
        if C_SpellBook.IsSpellInSpellBook(id) then
            selectedSpellID = id
            break
        end
    end
    if selectedSpellID then
        status:SetText("当前：" .. (C_Spell.GetSpellName(selectedSpellID) or "名称暂不可用"))
    elseif #config.spellIDs > 0 then
        status:SetText("未学会列表中的技能")
    else
        status:SetText("尚未设置技能")
    end
end

local function refresh()
    if selectedSpellID then
        local duration = C_Spell.GetSpellCooldownDuration(selectedSpellID, config.ignoreGCD)
        if duration then
            swatch:SetVertexColor(duration:EvaluateRemainingDuration(remainingCurve):GetRGBA())
            return
        end
    end
    swatch:SetVertexColor(0, 0, 0, 1)
end

local function caption(y, text)
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, y)
    label:SetWidth(settings:GetWidth() - 8)
    label:SetJustifyH("LEFT")
    label:SetText(text)
    return label
end

caption(-4, "候选技能 ID（逗号分隔）")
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
local ignore = CreateFrame("CheckButton", nil, settings, "UICheckButtonTemplate")
ignore:SetPoint("TOPLEFT", 2, -69)
ignore:SetSize(24, 24)
ignore:SetChecked(config.ignoreGCD)
local ignoreLabel = ignore:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
ignoreLabel:SetPoint("LEFT", ignore, "RIGHT", 1, 0)
ignoreLabel:SetText("忽略公共冷却（GCD）")
status = caption(-98, "")
local hint = caption(-147, "按顺序选择首个已学会技能。")
local function applySettings()
    local ids = {}
    local text = input:GetText():gsub("，", ",")
    for item in text:gmatch("[^,]+") do
        local digits = item:match("^%s*(%d+)%s*$")
        local id = digits and tonumber(digits)
        if id and id >= 1 and id <= 2147483647 then
            ids[#ids + 1] = id
        end
    end
    if #ids == 0 then
        hint:SetText("没有有效技能 ID，设置未更改。")
        return
    end
    config.spellIDs = ids
    hint:SetText("按顺序选择首个已学会技能。")
    selectSpell()
    refresh()
    input:ClearFocus()
end

button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
ignore:SetScript("OnClick", function(self)
    config.ignoreGCD = self:GetChecked() == true
    refresh()
end)

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
frame:SetScript("OnEvent", function(_, event)
    if event ~= "SPELL_UPDATE_COOLDOWN" then selectSpell() end
    refresh()
end)
-- 即使没有冷却事件，剩余时间也会变化。
local elapsedTime = 0
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
selectSpell()
refresh()
