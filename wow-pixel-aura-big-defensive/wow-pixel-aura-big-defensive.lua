local _, ns = ...
if WowPixelAuraBigDefensiveDB == nil then WowPixelAuraBigDefensiveDB = {} end
local frame, _, swatch = ns.CreatePixelFrame("玩家大型防御增益")
swatch:SetColorTexture(0, 0, 0, 1)
local canvas = swatch:GetParent()
local container
local UNIT_TOKEN = "player"
local function refresh()
    if not container then return end
    container:UpdateAllAuras()
end

local function initializeAuraSlot()
    container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
    container:SetAllPoints(swatch)
    container:SetFrameLevel(canvas:GetFrameLevel() + 1)
    container:SetUnit(UNIT_TOKEN)
    -- 大型防御增益由原生容器筛选并按其排序规则选择。
    container:AddAuraSlot("aura", "HELPFUL|BIG_DEFENSIVE", {
        sortMethod = AuraContainerSortMethod.BigDefensive,
        sortDirection = AuraContainerSortDirection.Normal,
        initializeFrame = function(slot)
            slot:SetAllPoints(container)
            slot:SetFrameLevel(container:GetFrameLevel() + 1)
            slot.ActiveOverlay = slot:CreateTexture(nil, "OVERLAY")
            slot.ActiveOverlay:SetAllPoints(slot)
            slot.ActiveOverlay:SetTexture("Interface\\Buttons\\WHITE8X8")
            slot.ActiveOverlay:SetVertexColor(1, 1, 1, 1)
        end,
    })
    refresh()
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, initializeAuraSlot)
