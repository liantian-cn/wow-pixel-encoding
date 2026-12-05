local _, ns = ...
WowPixelPartyAurasHelpfulDB = WowPixelPartyAurasHelpfulDB or {}
local config = WowPixelPartyAurasHelpfulDB
config.groups = config.groups or { {}, {} }
local frame, settings, swatch = ns.CreatePixelFrame("小队增益")
swatch:Hide()
local canvas = swatch:GetParent()
local entries = {}
if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then C_AddOns.LoadAddOn("Blizzard_AuraContainer") end
local function refresh()
    for _, entry in ipairs(entries) do
        if UnitExists(entry.unit) and UnitCanAssist("player", entry.unit) and next(config.groups[entry.group]) then
            entry.container:Show()
            entry.container:SetUnit(entry.unit)
            entry.container:SetAuraSlotCandidateFilters("aura", { includeSpellIDs = config.groups[entry.group] })
            entry.container:UpdateAllAuras()
        else
            entry.container:Hide()
        end
    end
end
for group = 1, 2 do
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, -4 - (group - 1) * 72)
    label:SetText("增益组 " .. group .. " ID（逗号分隔）")
    local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
    input:SetPoint("TOPLEFT", 7, -23 - (group - 1) * 72)
    input:SetSize(settings:GetWidth() - 15, 18)
    input:SetAutoFocus(false)
    local ids = {}
    for id in pairs(config.groups[group]) do ids[#ids + 1] = tostring(id) end
    table.sort(ids)
    input:SetText(table.concat(ids, ","))
    local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
    button:SetPoint("TOPLEFT", 3, -46 - (group - 1) * 72)
    button:SetSize(settings:GetWidth() - 6, 20)
    button:SetText("设置")
    local function apply()
        local text = input:GetText()
        if text:find("[^%d,%s]") then return end
        local parsed = {}
        for digits in text:gmatch("%d+") do
            local id = tonumber(digits)
            if id < 1 or id > 2147483647 then return end
            parsed[id] = true
        end
        config.groups[group] = parsed
        refresh()
        input:ClearFocus()
    end
    button:SetScript("OnClick", apply)
    input:SetScript("OnEnterPressed", apply)
    input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    for index = 1, 4 do
        local unit = "party" .. index
        local background = canvas:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", 8 + (index - 1) * 26, -35 - (group - 1) * 40)
        background:SetSize(24, 24)
        background:SetColorTexture(0, 0, 0, 1)
        local container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
        container:SetAllPoints(background)
        container:SetUnit(unit)
        container:AddAuraSlot("aura", "HELPFUL", {
            candidateFilters = { includeSpellIDs = config.groups[group] },
            initializeFrame = function(slot)
                slot:SetAllPoints(container)
                local texture = slot:CreateTexture(nil, "OVERLAY")
                texture:SetAllPoints(slot)
                texture:SetColorTexture(1, 1, 1, 1)
            end,
        })
        entries[#entries + 1] = { unit = unit, group = group, container = container }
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
