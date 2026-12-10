local _, ns = ...
local UPDATE_INTERVAL = 1
local TITLE = "技能充能单格"
local DB_KEY = "wow-pixel-spell-charges-single-cell-db"
if WowPixelSpellChargesSingleCellDB == nil then WowPixelSpellChargesSingleCellDB = {} end
if WowPixelSpellChargesSingleCellDB[DB_KEY] == nil then WowPixelSpellChargesSingleCellDB[DB_KEY] = { spellIDs = {}, knownSpellIDs = {} } end
local config = WowPixelSpellChargesSingleCellDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
local status
local selectedSpellID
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
    selectedSpellID = nil
    for _, candidateSpellID in ipairs(config.spellIDs) do
        local known = C_SpellBook.IsSpellInSpellBook(candidateSpellID) or C_SpellBook.IsSpellKnown(candidateSpellID)
        local proxySpellID = config.knownSpellIDs[candidateSpellID]
        if not known and proxySpellID then
            known = C_SpellBook.IsSpellInSpellBook(proxySpellID) or C_SpellBook.IsSpellKnown(proxySpellID)
        end
        if known then
            -- 代理只用于确认候选已知，读取充能仍用候选 ID。
            selectedSpellID = candidateSpellID
            break
        end
    end
    if selectedSpellID then
        status:SetText("当前：" .. (C_Spell.GetSpellName(selectedSpellID) or "名称暂不可用"))
    elseif #config.spellIDs > 0 then
        status:SetText("未找到已知候选")
    else
        status:SetText("尚未设置技能")
    end
end
local function refresh()
    if selectedSpellID == nil then
        text:SetText("|cFF000000█|r")
        return
    end
    local info = C_Spell.GetSpellCharges(selectedSpellID)
    if info == nil then
        text:SetText("|cFF000000█|r")
        return
    end
    local currentCharges = info.currentCharges
    if not issecretvalue(currentCharges) and currentCharges == nil then currentCharges = 0 end
    text:SetText(string.format("|cFF%02X%02X%02X%s|r", currentCharges, currentCharges, currentCharges, CHARACTER))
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
caption(-46, "已知性代理（读取ID:代理ID，逗号分隔）")
local proxy = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
proxy:SetPoint("TOPLEFT", 7, -65)
proxy:SetSize(settings:GetWidth() - 15, 18)
proxy:SetAutoFocus(false)
local pairsText = {}
for id, knownID in pairs(config.knownSpellIDs) do pairsText[#pairsText + 1] = id .. ":" .. knownID end
proxy:SetText(table.concat(pairsText, ","))
proxy:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -90)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置")
status = caption(-116, "")
local hint = caption(-150, "按顺序选择首个已知候选。")

local function applySettings()
    local ids = {}
    local raw = input:GetText():gsub("，", ",")
    for item in raw:gmatch("[^,]+") do
        local digits = item:match("^%s*(%d+)%s*$")
        local id = digits and tonumber(digits)
        if id and id >= 1 and id <= 2147483647 then ids[#ids + 1] = id end
    end
    if #ids == 0 then
        hint:SetText("没有有效技能 ID，设置未更改。")
        return
    end
    local knownIDs = {}
    local proxyText = proxy:GetText():gsub("，", ",")
    for item in proxyText:gmatch("[^,]+") do
        local readSpellID, proxySpellID = item:match("^%s*(%d+)%s*:%s*(%d+)%s*$")
        readSpellID, proxySpellID = tonumber(readSpellID), tonumber(proxySpellID)
        if not readSpellID or not proxySpellID or readSpellID < 1 or proxySpellID < 1
            or readSpellID > 2147483647 or proxySpellID > 2147483647 then
            hint:SetText("代理格式应为读取ID:代理ID。")
            return
        end
        knownIDs[readSpellID] = proxySpellID
    end
    config.knownSpellIDs = knownIDs
    proxy:ClearFocus()
    config.spellIDs = ids
    hint:SetText("按顺序选择首个已知候选。")
    selectSpell()
    refresh()
    input:ClearFocus()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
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
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
C_Timer.After(0, function()
    selectSpell()
    refresh()
end)
