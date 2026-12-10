local _, ns = ...
local UPDATE_INTERVAL = 0.1
local DB_KEY = "wow-pixel-spell-range-db"
if WowPixelSpellRangeDB == nil then WowPixelSpellRangeDB = {} end
if WowPixelSpellRangeDB[DB_KEY] == nil then WowPixelSpellRangeDB[DB_KEY] = {} end
local config = WowPixelSpellRangeDB[DB_KEY]
local frame, settings, swatch = ns.CreatePixelFrame("技能射程显示")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local BLACK, WHITE = CreateColor(0, 0, 0, 1), CreateColor(1, 1, 1, 1)

local function refresh()
    if not config.spellID then
        swatch:SetVertexColor(0, 0, 0, 1)
        return
    end
    local inRange = C_Spell.IsSpellInRange(config.spellID, "target")
    -- 仅将非秘密的空值转换为假，秘密布尔直接交给颜色接口。
    if not issecretvalue(inRange) and inRange == nil then inRange = false end
    local rangeColor = C_CurveUtil.EvaluateColorFromBoolean(inRange, WHITE, BLACK)
    local color = C_CurveUtil.EvaluateColorFromBoolean(UnitExists("target"), rangeColor, BLACK)
    swatch:SetVertexColor(color:GetRGBA())
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
label:SetText("技能 ID（目标 target）")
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
    refresh()
    input:ClearFocus()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "SPELLS_CHANGED"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random() * UPDATE_INTERVAL
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
status:SetText(config.spellID and ("当前技能 ID：" .. config.spellID) or "尚未设置技能")
C_Timer.After(0, refresh)
