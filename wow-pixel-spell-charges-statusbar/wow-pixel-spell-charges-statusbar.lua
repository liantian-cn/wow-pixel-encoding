local _, ns = ...
local UPDATE_INTERVAL = 1
local TITLE = "技能充能条"
local DB_KEY = "wow-pixel-spell-charges-statusbar-db"
if WowPixelSpellChargesStatusbarDB == nil then WowPixelSpellChargesStatusbarDB = {} end
if WowPixelSpellChargesStatusbarDB[DB_KEY] == nil then WowPixelSpellChargesStatusbarDB[DB_KEY] = { spellIDs = {}, maxCharges = 2 } end
local config = WowPixelSpellChargesStatusbarDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame(TITLE)
local status
local selectedSpellID
swatch:SetColorTexture(0, 0, 0, 1)
local bar = CreateFrame("StatusBar", nil, swatch:GetParent())
bar:SetAllPoints(swatch)
bar:SetFrameLevel(swatch:GetParent():GetFrameLevel() + 1)
bar:SetOrientation("HORIZONTAL")
bar:SetColorFill(1, 1, 1, 1)
bar:SetMinMaxValues(0, config.maxCharges)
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
        status:SetText("未找到已知候选")
    else
        status:SetText("尚未设置技能")
    end
end
local function refresh()
    if selectedSpellID then
        local info = C_Spell.GetSpellCharges(selectedSpellID)
        if info then
            -- 当前充能直接交给进度条，量程由配置的上限决定。
            bar:SetValue(info.currentCharges)
            return
        end
    end
    bar:SetValue(0)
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
caption(-46, "已知充能上限")
local maxChargesInput = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
maxChargesInput:SetPoint("TOPLEFT", 7, -65)
maxChargesInput:SetSize(settings:GetWidth() - 15, 18)
maxChargesInput:SetAutoFocus(false)
maxChargesInput:SetText(tostring(config.maxCharges))
maxChargesInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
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
    local digits = maxChargesInput:GetText():match("^%s*(%d+)%s*$")
    local maxCharges = digits and tonumber(digits)
    if not maxCharges or maxCharges < 1 or maxCharges > 2147483647 then
        hint:SetText("请输入有效的正整数上限。")
        return
    end
    config.maxCharges = maxCharges
    bar:SetMinMaxValues(0, maxCharges)
    maxChargesInput:ClearFocus()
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
