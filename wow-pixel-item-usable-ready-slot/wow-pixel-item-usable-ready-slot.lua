local _, ns = ...
if WowPixelItemUsableReadySlotDB == nil then WowPixelItemUsableReadySlotDB = {} end
local config = WowPixelItemUsableReadySlotDB
local frame, settings, swatch = ns.CreatePixelFrame("物品状态")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
swatch:SetVertexColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local BLACK = CreateColor(0, 0, 0, 1)
local evaluate = C_CurveUtil.EvaluateColorFromBoolean
local refresh
if config.slot ~= 13 and config.slot ~= 14 then config.slot = 13 end
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -8)
label:SetText("装备槽位（13 或 14）")
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 4, -30)
button:SetSize(140, 22)
local function showSlot() button:SetText("当前槽位：" .. config.slot) end
button:SetScript("OnClick", function()
    config.slot = config.slot == 13 and 14 or 13
    showSlot()
    refresh()
end)
showSlot()

refresh = function()
    local itemID = GetInventoryItemID("player", config.slot)
    local color = BLACK
    if itemID then
        local _, duration, enabled = C_Item.GetItemCooldown(itemID)
        local usable, noMana = C_Item.IsUsableItem(itemID)
        local resourceColor = evaluate(noMana, BLACK, WHITE)
        local usableColor = evaluate(usable, resourceColor, BLACK)
        local cooldownColor = evaluate(duration == 0, usableColor, BLACK)
        color = evaluate(enabled, cooldownColor, BLACK)
    end
    swatch:SetVertexColor(color:GetRGBA())
end
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_COOLDOWN", "SPELL_UPDATE_COOLDOWN"}) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsed = -math.random()
frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed >= 1 then elapsed = elapsed % 1; refresh() end
end)
C_Timer.After(0, refresh)