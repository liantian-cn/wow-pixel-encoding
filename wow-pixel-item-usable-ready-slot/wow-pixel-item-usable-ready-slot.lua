local _, ns = ...
local UPDATE_INTERVAL = 1
if WowPixelItemUsableReadySlotDB == nil then WowPixelItemUsableReadySlotDB = {} end
local config = WowPixelItemUsableReadySlotDB
local frame, settings, swatch = ns.CreatePixelFrame("物品状态")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
if config.slot ~= 13 and config.slot ~= 14 then config.slot = 13 end

local function refresh()
    local itemID = GetInventoryItemID("player", config.slot)
    local color = BLACK
    if itemID then
        local _, duration, enabled = C_Item.GetItemCooldown(itemID)
        local usable, noMana = C_Item.IsUsableItem(itemID)
        local resourceColor = C_CurveUtil.EvaluateColorFromBoolean(noMana, BLACK, WHITE)
        local usableColor = C_CurveUtil.EvaluateColorFromBoolean(usable, resourceColor, BLACK)
        local cooldownColor = C_CurveUtil.EvaluateColorFromBoolean(duration == 0, usableColor, BLACK)
        color = C_CurveUtil.EvaluateColorFromBoolean(enabled, cooldownColor, BLACK)
    end
    swatch:SetVertexColor(color:GetRGBA())
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -8)
label:SetText("装备槽位（13 或 14）")
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 4, -30)
button:SetSize(140, 22)
local function refreshSlotLabel() button:SetText("当前槽位：" .. config.slot) end
button:SetScript("OnClick", function()
    config.slot = config.slot == 13 and 14 or 13
    refreshSlotLabel()
    refresh()
end)
refreshSlotLabel()

for _, event in ipairs({"PLAYER_ENTERING_WORLD", "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_COOLDOWN", "SPELL_UPDATE_COOLDOWN"}) do frame:RegisterEvent(event) end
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
