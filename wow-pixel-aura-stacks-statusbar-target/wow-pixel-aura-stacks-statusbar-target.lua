local _, ns = ...
local config = WowPixelAuraStacksStatusbarTargetDB
if config == nil then
    config = { spellIDs = {}, maxApplications = 12 }
    WowPixelAuraStacksStatusbarTargetDB = config
end
local frame, settings, swatch = ns.CreatePixelFrame("光环层数：目标减益")
swatch:SetColorTexture(0, 0, 0, 1)
local canvas = CreateFrame("Frame", nil, swatch:GetParent())
canvas:SetPoint("CENTER", swatch, "CENTER")
canvas:SetSize(128, 64)
canvas:SetClipsChildren(true)
local background = canvas:CreateTexture(nil, "BACKGROUND")
background:SetAllPoints()
background:SetColorTexture(0, 0, 0, 1)
local UNIT_TOKEN = "target"
local container
local auraSlot, applicationBar
-- 整组 ID 由原生容器的单个槽匹配，层数来自匹配到的光环。
local function buildCandidateFilters()
    local ids = {}
    for _, id in ipairs(config.spellIDs) do ids[id] = true end
    return { includeSpellIDs = ids }
end
local function caption(y, text)
    local item = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    item:SetPoint("TOPLEFT", 4, y)
    item:SetWidth(settings:GetWidth() - 8)
    item:SetJustifyH("LEFT")
    item:SetText(text)
    return item
end
caption(-4, "光环 ID（逗号分隔）")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -23)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetText(table.concat(config.spellIDs, ","))
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
caption(-47, "层数上限")
local maxApplicationsInput = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
maxApplicationsInput:SetPoint("TOPLEFT", 7, -64)
maxApplicationsInput:SetSize(settings:GetWidth() - 15, 18)
maxApplicationsInput:SetAutoFocus(false)
maxApplicationsInput:SetText(tostring(config.maxApplications))
maxApplicationsInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
local hint = caption(-110, "多个 ID 属于同一槽，不累加。")
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -82)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置整组")

local function refresh()
    if not container then return end
    container:SetShown(#config.spellIDs > 0 and UnitExists(UNIT_TOKEN) and not UnitCanAssist("player", UNIT_TOKEN, true, true))
    container:UpdateAllAuras()
end
local function initializeAuraSlot()
    container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
    container:SetAllPoints(canvas)
    container:SetFrameLevel(canvas:GetFrameLevel() + 1)
    container:SetUnit(UNIT_TOKEN)
    container:AddAuraSlot("aura", "HARMFUL|PLAYER", {
        candidateFilters = buildCandidateFilters(),
        initializeFrame = function(slot)
            slot:SetAllPoints(container)
            slot:SetFrameLevel(container:GetFrameLevel() + 1)
            local bar = CreateFrame("StatusBar", nil, slot)
            auraSlot, applicationBar = slot, bar
            bar:SetAllPoints(slot)
            bar:SetFrameLevel(slot:GetFrameLevel() + 1)
            bar:SetOrientation("HORIZONTAL")
            bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
            bar:SetStatusBarColor(1, 1, 1, 1)
            slot:SetApplicationBar(bar, { maxApplications = config.maxApplications })
        end,
    })
    refresh()
end
local function applySettings()
    local ids = {}
    local text = input:GetText():gsub("，", ",")
    if text:match("%S") then
        for item in (text .. ","):gmatch("(.-),") do
            local digits = item:match("^%s*(%d+)%s*$")
            local id = digits and tonumber(digits)
            if not id or id < 1 or id > 2147483647 then
                hint:SetText("ID 无效，设置未更改。")
                return
            end
            ids[#ids + 1] = id
        end
    end
    local digits = maxApplicationsInput:GetText():match("^%s*(%d+)%s*$")
    local maxApplications = digits and tonumber(digits)
    if not maxApplications or maxApplications < 1 or maxApplications > 2147483647 then
        hint:SetText("上限无效，设置未更改。")
        return
    end
    config.spellIDs = ids
    config.maxApplications = maxApplications
    hint:SetText("多个 ID 属于同一槽，不累加。")
    input:ClearFocus()
    if container then
        container:SetAuraSlotCandidateFilters("aura", buildCandidateFilters())
        -- 槽位已创建时，将保存的新层数上限重新绑定到进度条。
        if auraSlot and applicationBar then
            auraSlot:SetApplicationBar(applicationBar, { maxApplications = config.maxApplications })
        end
        refresh()
    end
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterUnitEvent("UNIT_FACTION", "player", UNIT_TOKEN)
frame:RegisterUnitEvent("UNIT_FLAGS", UNIT_TOKEN)
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, function()
    if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        C_AddOns.LoadAddOn("Blizzard_AuraContainer")
    end
    if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        error("未能加载 Blizzard_AuraContainer，无法绑定光环层数")
    end
    initializeAuraSlot()
end)
