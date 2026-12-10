local _, ns = ...
local TITLE = "技能已知"
local DB_KEY = "wow-pixel-spell-known-db"
-- 候选技能按角色保存，首次使用时为空。
if WowPixelSpellKnownDB == nil then WowPixelSpellKnownDB = {} end
if WowPixelSpellKnownDB[DB_KEY] == nil then
    WowPixelSpellKnownDB[DB_KEY] = { spellIDs = {} }
end
local config = WowPixelSpellKnownDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)

local status

local function refresh()
    for _, candidateSpellID in ipairs(config.spellIDs) do
        if C_SpellBook.IsSpellKnown(candidateSpellID) or C_SpellBook.IsSpellInSpellBook(candidateSpellID) then
            status:SetText("至少一个候选技能已知")
            swatch:SetVertexColor(C_CurveUtil.EvaluateColorFromBoolean(true, WHITE, BLACK):GetRGBA())
            return
        end
    end
    status:SetText(#config.spellIDs == 0 and "尚未设置技能" or "候选技能均未知")
    swatch:SetVertexColor(C_CurveUtil.EvaluateColorFromBoolean(false, WHITE, BLACK):GetRGBA())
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
status = caption(-76, "")
local hint = caption(-147, "输入候选技能 ID。")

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
    hint:SetText("设置已保存。")
    refresh()
    input:ClearFocus()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, function() C_Timer.After(0, refresh) end)
