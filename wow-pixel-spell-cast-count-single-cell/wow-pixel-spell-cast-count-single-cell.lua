local _, ns = ...
local TITLE = "技能可施法次数单格"
local DB_KEY = "wow-pixel-spell-cast-count-single-cell-db"
if WowPixelSpellCastCountSingleCellDB == nil then WowPixelSpellCastCountSingleCellDB = {} end
if WowPixelSpellCastCountSingleCellDB[DB_KEY] == nil then WowPixelSpellCastCountSingleCellDB[DB_KEY] = { spellIDs = {} } end
local config = WowPixelSpellCastCountSingleCellDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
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
button:SetPoint("TOPLEFT", 3, -90)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置")
local status = caption(-116, "")
local hint = caption(-150, "按顺序选择首个已知候选。")
local selectedID
swatch:SetColorTexture(0, 0, 0, 1)
local canvas = CreateFrame("Frame", nil, swatch:GetParent())
canvas:SetAllPoints(swatch)
canvas:SetClipsChildren(true)
local text = canvas:CreateFontString(nil, "ARTWORK", "GameFontNormal")
text:SetPoint("CENTER", canvas, "CENTER")
text:SetJustifyH("CENTER")
text:SetJustifyV("MIDDLE")
text:SetFontHeight(88)
text:SetTextColor(1, 1, 1, 1)
text:SetShadowOffset(0, 0)
text:SetFixedColor(false)
local CHARACTER = "█"
local function selectSpell()
    selectedID = nil
    for _, id in ipairs(config.spellIDs) do
        if C_SpellBook.IsSpellInSpellBook(id) then selectedID = id; break end
    end
    if selectedID then
        status:SetText("当前：" .. (C_Spell.GetSpellName(selectedID) or "名称暂不可用"))
    elseif #config.spellIDs > 0 then
        status:SetText("未找到已知候选")
    else
        status:SetText("尚未设置技能")
    end
end
local function refresh()
    if selectedID == nil then text:SetText("|cFF000000█|r"); return end
    local value = C_Spell.GetSpellCastCount(selectedID)

    if not issecretvalue(value) and value == nil then value = 0 end
    text:SetText(string.format("|cFF%02X%02X%02X%s|r", value, value, value, CHARACTER))
end
local function apply()
    local ids = {}
    local raw = input:GetText():gsub("，", ",")
    for item in raw:gmatch("[^,]+") do
        local digits = item:match("^%s*(%d+)%s*$")
        local id = digits and tonumber(digits)
        if id and id >= 1 and id <= 2147483647 then ids[#ids + 1] = id end
    end
    if #ids == 0 then hint:SetText("没有有效技能 ID，设置未更改。"); return end
    config.spellIDs = ids
    hint:SetText("按顺序选择首个已知候选。")
    selectSpell()
    refresh()
    input:ClearFocus()
end
button:SetScript("OnClick", apply)
input:SetScript("OnEnterPressed", apply)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("SPELL_UPDATE_CHARGES")
frame:RegisterEvent("SPELL_UPDATE_USES")
frame:SetScript("OnEvent", function(_, event)
    C_Timer.After(0, function()
        if event == "PLAYER_ENTERING_WORLD" or event == "SPELLS_CHANGED" then selectSpell() end
        refresh()
    end)
end)
-- 事件负责及时刷新，同时保留一秒兜底。
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 1 then elapsedTime = elapsedTime % 1; refresh() end
end)
C_Timer.After(0, function() selectSpell(); refresh() end)
