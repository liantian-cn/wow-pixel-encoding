local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelItemCooldownDB == nil then WowPixelItemCooldownDB = {} end
local config = WowPixelItemCooldownDB
local frame, settings, swatch = ns.CreatePixelFrame("物品状态")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)

local function refresh()
    local itemID = config.itemID
    local color = BLACK
    if itemID then
        local inventoryCount = C_Item.GetItemCount(itemID, false, false, false, false)
        local cooldownStart, cooldownDuration, cooldownEnabled = C_Item.GetItemCooldown(itemID)
        local cooldownReady = cooldownDuration == 0 or cooldownStart + cooldownDuration <= GetTime()
        local cooldownColor = C_CurveUtil.EvaluateColorFromBoolean(cooldownReady, WHITE, BLACK)
        local enabledColor = C_CurveUtil.EvaluateColorFromBoolean(cooldownEnabled, cooldownColor, BLACK)
        color = C_CurveUtil.EvaluateColorFromBoolean(inventoryCount > 0, enabledColor, BLACK)
    end
    swatch:SetVertexColor(color:GetRGBA())
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -8)
label:SetText("单个物品 ID（留空清除）")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -28)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetText(config.itemID and tostring(config.itemID) or "")
local status = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
status:SetPoint("TOPLEFT", 4, -80)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 4, -52)
button:SetSize(140, 20)
button:SetText("设置")
local function applySettings()
    local text = input:GetText():match("^%s*(.-)%s*$")
    if text == "" then
        config.itemID = nil
    else
        local digits = text:match("^%d+$")
        local id = digits and tonumber(digits)
        if not id or id < 1 or id > 2147483647 then
            status:SetText("请输入有效的单个 ID")
            return
        end
        config.itemID = id
    end
    status:SetText(config.itemID and "已设置" or "尚未设置")
    input:ClearFocus()
    refresh()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

refresh = function()
    local itemID = config.itemID
    local color = BLACK
    if itemID then
        local count = C_Item.GetItemCount(itemID, false, false, false, false)
        local start, duration, enabled = C_Item.GetItemCooldown(itemID)
        local cooldownReady = duration == 0 or start + duration <= GetTime()
        local cooldownColor = C_CurveUtil.EvaluateColorFromBoolean(cooldownReady, WHITE, BLACK)
        local enabledColor = C_CurveUtil.EvaluateColorFromBoolean(enabled, cooldownColor, BLACK)
        color = C_CurveUtil.EvaluateColorFromBoolean(count > 0, enabledColor, BLACK)
    end
    swatch:SetVertexColor(color:GetRGBA())
end
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "BAG_UPDATE", "BAG_UPDATE_COOLDOWN", "SPELL_UPDATE_COOLDOWN"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
C_Timer.After(0, refresh)
