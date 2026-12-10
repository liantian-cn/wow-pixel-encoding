local _, ns = ...
local DB_KEY = "wow-pixel-spell-icon-db"
if WowPixelSpellIconDB == nil then WowPixelSpellIconDB = {} end
if WowPixelSpellIconDB[DB_KEY] == nil then WowPixelSpellIconDB[DB_KEY] = {} end
local config = WowPixelSpellIconDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame("技能图标显示")
local background = swatch:GetParent():CreateTexture(nil, "BACKGROUND")
background:SetPoint("TOPLEFT", swatch)
background:SetPoint("BOTTOMRIGHT", swatch)
background:SetColorTexture(0, 0, 0, 1)

local function refresh()
    swatch:Hide()
    if not config.spellID then return end
    local texture = C_Spell.GetSpellTexture(config.spellID)
    -- 静态技能的纹理可用普通条件判断。
    if texture and swatch:SetTexture(texture) then
        swatch:Show()
    end
end
local function requestSpellData()
    if config.spellID then C_Spell.RequestLoadSpellData(config.spellID) end
    refresh()
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
label:SetText("技能 ID")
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

local function applySettings()
    local digits = input:GetText():match("^%s*(%d+)%s*$")
    local id = digits and tonumber(digits)
    if not id or id < 1 or id > 2147483647 then
        status:SetText("请输入有效技能 ID，设置未更改。")
        return
    end
    config.spellID = id
    status:SetText("当前技能 ID：" .. id)
    requestSpellData()
    input:ClearFocus()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
frame:RegisterEvent("SPELL_DATA_LOAD_RESULT")
frame:SetScript("OnEvent", function(_, _, spellID, success)
    if success and spellID == config.spellID then
        C_Timer.After(0, refresh)
    end
end)
status:SetText(config.spellID and ("当前技能 ID：" .. config.spellID) or "尚未设置技能")
C_Timer.After(0, requestSpellData)
