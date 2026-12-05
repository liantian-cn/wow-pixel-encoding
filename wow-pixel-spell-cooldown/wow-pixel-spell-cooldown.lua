local _, ns = ...
local N = 16
local TITLE = "技能冷却显示"
local _, settings, swatch = ns.CreatePixelFrame(N, TITLE)
swatch:SetColorTexture(0.5, 0.5, 0.5, 1)

local function caption(y, text)
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, y)
    label:SetWidth(settings:GetWidth() - 8)
    label:SetJustifyH("LEFT")
    label:SetText(text)
    return label
end

caption(-2, "技能 ID")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -16)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetMaxLetters(10)
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -36)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置")
local status = caption(-59, "输入技能 ID。\n灰块仅为示例。")
local selectedID

local function apply()
    local digits = input:GetText():match("^0*(%d+)$")
    local id = digits and tonumber(digits)
    if not id or id < 1 then
        status:SetText("请输入正整数。")
        return
    end
    selectedID = id
    status:SetText("已设置 ID：\n" .. selectedID)
    input:ClearFocus()
end

button:SetScript("OnClick", apply)
input:SetScript("OnEnterPressed", apply)
