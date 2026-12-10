local _, ns = ...
WowPixelPartyAurasHelpfulDB = WowPixelPartyAurasHelpfulDB or {}
local config = WowPixelPartyAurasHelpfulDB
config.groups = config.groups or { {}, {} }
local frame, settings, swatch = ns.CreatePixelFrame("小队增益")
swatch:Hide()
local canvas = swatch:GetParent()
local slots = {}
local GROUP_COUNT = 2
local PARTY_SLOT_COUNT = 4
if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then C_AddOns.LoadAddOn("Blizzard_AuraContainer") end
local function refresh()
    for _, slot in ipairs(slots) do
        if UnitExists(slot.unit) and UnitCanAssist("player", slot.unit) and next(config.groups[slot.groupIndex]) then
            slot.container:Show()
            slot.container:SetUnit(slot.unit)
            slot.container:SetAuraSlotCandidateFilters("aura", { includeSpellIDs = config.groups[slot.groupIndex] })
            slot.container:UpdateAllAuras()
        else
            slot.container:Hide()
        end
    end
end
-- 每组候选 ID 对应四个队员槽。
for groupIndex = 1, GROUP_COUNT do
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, -4 - (groupIndex - 1) * 72)
    label:SetText("增益组 " .. groupIndex .. " ID（逗号分隔）")
    local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
    input:SetPoint("TOPLEFT", 7, -23 - (groupIndex - 1) * 72)
    input:SetSize(settings:GetWidth() - 15, 18)
    input:SetAutoFocus(false)
    local ids = {}
    for id in pairs(config.groups[groupIndex]) do ids[#ids + 1] = tostring(id) end
    table.sort(ids)
    input:SetText(table.concat(ids, ","))
    local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    button:SetPoint("TOPLEFT", 3, -46 - (groupIndex - 1) * 72)
    button:SetSize(settings:GetWidth() - 6, 20)
    button:SetText("设置")
    local function applyGroupSettings()
        local text = input:GetText()
        if text:find("[^%d,%s]") then return end
        local parsed = {}
        for digits in text:gmatch("%d+") do
            local id = tonumber(digits)
            if id < 1 or id > 2147483647 then return end
            parsed[id] = true
        end
        config.groups[groupIndex] = parsed
        refresh()
        input:ClearFocus()
    end
    button:SetScript("OnClick", applyGroupSettings)
    input:SetScript("OnEnterPressed", applyGroupSettings)
    input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    for unitIndex = 1, PARTY_SLOT_COUNT do
        local unit = "party" .. unitIndex
        local background = canvas:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", 8 + (unitIndex - 1) * 26, -35 - (groupIndex - 1) * 40)
        background:SetSize(24, 24)
        background:SetColorTexture(0, 0, 0, 1)
        local container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
        container:SetAllPoints(background)
        container:SetUnit(unit)
        container:AddAuraSlot("aura", "HELPFUL", {
            candidateFilters = { includeSpellIDs = config.groups[groupIndex] },
            initializeFrame = function(slot)
                slot:SetAllPoints(container)
                local texture = slot:CreateTexture(nil, "OVERLAY")
                texture:SetAllPoints(slot)
                texture:SetColorTexture(1, 1, 1, 1)
            end,
        })
        slots[#slots + 1] = { unit = unit, groupIndex = groupIndex, container = container }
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
