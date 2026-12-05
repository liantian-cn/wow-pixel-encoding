local _, ns = ...
WowPixelPartyAurasDispellableDB = WowPixelPartyAurasDispellableDB or {}
local frame, settings, swatch = ns.CreatePixelFrame("小队可驱散减益")
swatch:Hide()
local canvas = swatch:GetParent()
if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then C_AddOns.LoadAddOn("Blizzard_AuraContainer") end
local entries = {}
for group, kind in ipairs({ "Magic", "Disease", "Poison" }) do
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, -35 - (group - 1) * 40)
    label:SetText(kind .. "：party1–4")
    for index = 1, 4 do
        local unit = "party" .. index
        local background = canvas:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", 8 + (index - 1) * 26, -35 - (group - 1) * 40)
        background:SetSize(24, 24)
        background:SetColorTexture(0, 0, 0, 1)
        local container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
        container:SetAllPoints(background)
        local candidates = { includeDispelTypes = { [kind] = true } }
        container:SetUnit(unit)
        container:AddAuraSlot("aura", "HARMFUL|RAID_PLAYER_DISPELLABLE", {
            candidateFilters = candidates,
            initializeFrame = function(slot)
                slot:SetAllPoints(container)
                local texture = slot:CreateTexture(nil, "OVERLAY")
                texture:SetAllPoints(slot)
                texture:SetColorTexture(1, 1, 1, 1)
            end,
        })
        entries[#entries + 1] = { unit = unit, container = container, candidates = candidates }
    end
end
local function refresh()
    for _, entry in ipairs(entries) do
        if UnitExists(entry.unit) then
            entry.container:Show()
            entry.container:SetUnit(entry.unit)
            entry.container:SetAuraSlotCandidateFilters("aura", entry.candidates)
            entry.container:UpdateAllAuras()
        else
            entry.container:Hide()
        end
    end
end
local pending = false
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "GROUP_JOINED", "GROUP_LEFT", "GROUP_FORMED", "SPELLS_CHANGED" }) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function()
    if pending then return end
    pending = true
    C_Timer.After(0, function() pending = false; refresh() end)
end)
C_Timer.After(0, refresh)
