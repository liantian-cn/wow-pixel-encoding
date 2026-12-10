local _, ns = ...
if WowPixelAuraDispellablePlayerDB == nil then WowPixelAuraDispellablePlayerDB = {} end
local config = WowPixelAuraDispellablePlayerDB
local frame, settings, swatch = ns.CreatePixelFrame("玩家可驱散减益")
swatch:SetColorTexture(0, 0, 0, 1)
local canvas = swatch:GetParent()
local container
local UNIT_TOKEN = "player"
if config.dispelTypes == nil then config.dispelTypes = { Magic = true } end
local dispelTypes = config.dispelTypes
local DISPEL_TYPES = { "Magic", "Poison", "Disease", "Curse", "Stealth", "Special", "Enrage" }

local function refresh()
    if not container then return end
    container:UpdateAllAuras()
end

local function initializeAuraSlot()
    container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
    container:SetAllPoints(swatch)
    container:SetFrameLevel(canvas:GetFrameLevel() + 1)
    container:SetUnit(UNIT_TOKEN)
    container:AddAuraSlot("aura", "HARMFUL|RAID_PLAYER_DISPELLABLE", {
        candidateFilters = { includeDispelTypes = dispelTypes },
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

for index, kind in ipairs(DISPEL_TYPES) do
    local check = CreateFrame("CheckButton", nil, settings, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", 2, -2 - (index - 1) * 26)
    check:SetSize(24, 24)
    check:SetChecked(dispelTypes[kind] == true)
    local label = check:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("LEFT", check, "RIGHT", 1, 0)
    label:SetText(kind)
    check:SetScript("OnClick", function(self)
        dispelTypes[kind] = self:GetChecked() == true
        if container then
            container:SetAuraSlotCandidateFilters("aura", { includeDispelTypes = dispelTypes })
            container:UpdateAllAuras()
        end
    end)
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, initializeAuraSlot)
