local _, ns = ...
local DB = WowPixelAuraStacksStatusbarTargetDB
if DB == nil then DB = { spellIDs = {}, maxApplications = 12 }; WowPixelAuraStacksStatusbarTargetDB = DB end
local frame, settings, swatch = ns.CreatePixelFrame("光环层数：目标减益")
swatch:SetColorTexture(0, 0, 0, 1)
local canvas = CreateFrame("Frame", nil, swatch:GetParent())
canvas:SetPoint("CENTER", swatch, "CENTER")
canvas:SetSize(128, 64)
canvas:SetClipsChildren(true)
local background = canvas:CreateTexture(nil, "BACKGROUND")
background:SetAllPoints()
background:SetColorTexture(0, 0, 0, 1)
local unit = "target"
local container
local auraSlot, applicationBar
local function filters()
    local ids = {}
    for _, id in ipairs(DB.spellIDs) do ids[id] = true end
    return { includeSpellIDs = ids }
end
local function label(y, text)
    local item = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    item:SetPoint("TOPLEFT", 4, y)
    item:SetWidth(settings:GetWidth() - 8)
    item:SetJustifyH("LEFT")
    item:SetText(text)
    return item
end
label(-4, "光环 ID（逗号分隔）")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -23)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetText(table.concat(DB.spellIDs, ","))
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
label(-47, "层数上限")
local maximum = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
maximum:SetPoint("TOPLEFT", 7, -64)
maximum:SetSize(settings:GetWidth() - 15, 18)
maximum:SetAutoFocus(false)
maximum:SetText(tostring(DB.maxApplications))
maximum:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
local hint = label(-110, "多个 ID 属于同一槽，不累加。")
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -82)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置整组")

local function refresh()
    if not container then return end
    container:SetShown(#DB.spellIDs > 0 and UnitExists(unit) and not UnitCanAssist("player", unit, true, true))
    container:UpdateAllAuras()
end
local function initialize()

    container = CreateFrame("AuraContainer", nil, canvas, "CustomAuraContainerTemplate")
    container:SetAllPoints(canvas)
    container:SetFrameLevel(canvas:GetFrameLevel() + 1)
    container:SetUnit(unit)
    container:AddAuraSlot("aura", "HARMFUL|PLAYER", {
        candidateFilters = filters(),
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
            slot:SetApplicationBar(bar, { maxApplications = DB.maxApplications })
        end,
    })
    refresh()
end
local function apply()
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
    local digits = maximum:GetText():match("^%s*(%d+)%s*$")
    local max = digits and tonumber(digits)
    if not max or max < 1 or max > 2147483647 then
        hint:SetText("上限无效，设置未更改。")
        return
    end
    DB.spellIDs = ids
    DB.maxApplications = max
    hint:SetText("多个 ID 属于同一槽，不累加。")
    input:ClearFocus()
    if container then
        container:SetAuraSlotCandidateFilters("aura", filters())
        if auraSlot and applicationBar then
            auraSlot:SetApplicationBar(applicationBar, { maxApplications = DB.maxApplications })
        end
        refresh()
    end
end
button:SetScript("OnClick", apply)
input:SetScript("OnEnterPressed", apply)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterUnitEvent("UNIT_FACTION", "player", unit)
frame:RegisterUnitEvent("UNIT_FLAGS", unit)
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, function()
    if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        C_AddOns.LoadAddOn("Blizzard_AuraContainer")
    end
    if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
        error("未能加载 Blizzard_AuraContainer，无法绑定光环层数")
    end
    initialize()
end)
