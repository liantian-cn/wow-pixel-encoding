local _, ns = ...
WowPixelPartyAurasDispellableDB = WowPixelPartyAurasDispellableDB or {}
local frame, settings, swatch = ns.CreatePixelFrame("小队可驱散减益")
swatch:Hide()
local canvas = swatch:GetParent()
if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then C_AddOns.LoadAddOn("Blizzard_AuraContainer") end
local slots = {}
local DISPEL_TYPES = { "Magic", "Disease", "Poison" }
local PARTY_SLOT_COUNT = 4
-- 每种驱散类型一组，每组依次绑定四个队员。
for groupIndex, dispelType in ipairs(DISPEL_TYPES) do
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, -35 - (groupIndex - 1) * 40)
    label:SetText(dispelType .. "：party1–4")
    for unitIndex = 1, PARTY_SLOT_COUNT do
        local unit = "party" .. unitIndex
        local background = canvas:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", 8 + (unitIndex - 1) * 26, -35 - (groupIndex - 1) * 40)
        background:SetSize(24, 24)
        background:SetColorTexture(0, 0, 0, 1)
        local container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
        container:SetAllPoints(background)
        local candidateFilters = { includeDispelTypes = { [dispelType] = true } }
        container:SetUnit(unit)
        container:AddAuraSlot("aura", "HARMFUL|RAID_PLAYER_DISPELLABLE", {
            candidateFilters = candidateFilters,
            initializeFrame = function(slot)
                slot:SetAllPoints(container)
                local texture = slot:CreateTexture(nil, "OVERLAY")
                texture:SetAllPoints(slot)
                texture:SetColorTexture(1, 1, 1, 1)
            end,
        })
        slots[#slots + 1] = { unit = unit, container = container, candidateFilters = candidateFilters }
    end
end
local function refresh()
    for _, slot in ipairs(slots) do
        if UnitExists(slot.unit) then
            slot.container:Show()
            slot.container:SetUnit(slot.unit)
            slot.container:SetAuraSlotCandidateFilters("aura", slot.candidateFilters)
            slot.container:UpdateAllAuras()
        else
            slot.container:Hide()
        end
    end
end
local refreshPending = false
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "GROUP_JOINED", "GROUP_LEFT", "GROUP_FORMED", "SPELLS_CHANGED" }) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function()
    if refreshPending then return end
    refreshPending = true
    C_Timer.After(0, function()
        refreshPending = false
        refresh()
    end)
end)
C_Timer.After(0, refresh)
