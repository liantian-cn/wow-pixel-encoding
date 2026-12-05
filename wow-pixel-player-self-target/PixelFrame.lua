local addonName, ns = ...
local N = 16

local function background(frame, r, g, b)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(r, g, b, 1)
end

function ns.CreatePixelFrame(title)
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetSize(20 * N, 14 * N)
    frame:SetPoint("CENTER")
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    background(frame, 0.09, 0.09, 0.09)

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT")
    header:SetSize(18 * N, 2 * N)
    background(header, 0.13, 0.21, 0.29)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() frame:StartMoving() end)
    header:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:ClearAllPoints()
    close:SetPoint("TOPLEFT", header, "TOPRIGHT")
    close:SetSize(2 * N, 2 * N)
    close:SetScript("OnClick", function()
        C_AddOns.DisableAddOn(addonName, (UnitName("player")))
        C_AddOns.SaveAddOns()
        frame:UnregisterAllEvents()
        frame:Hide()
    end)

    -- 各占一行，避免长插件名挤占主标题。
    for index, text in ipairs({ title, "（" .. addonName .. "）" }) do
        local label = header:CreateFontString(nil, "OVERLAY")
        label:SetFont(STANDARD_TEXT_FONT, N)
        label:SetPoint("CENTER", header, "TOP", 0, -(index - 0.5) * N)
        label:SetText(text)
    end

    local settings = CreateFrame("Frame", nil, frame)
    settings:SetPoint("TOPLEFT", header, "BOTTOMLEFT")
    settings:SetSize(12 * N, 12 * N)

    local display = CreateFrame("Frame", nil, frame)
    display:SetPoint("TOPLEFT", settings, "TOPRIGHT")
    display:SetSize(8 * N, 12 * N)
    background(display, 0.15, 0.15, 0.15)

    local swatch = display:CreateTexture(nil, "ARTWORK")
    swatch:SetPoint("CENTER")
    swatch:SetSize(4 * N, 4 * N)
    return frame, settings, swatch
end

SetCVar("tooltipShowAuraSpellIDs", 1)               -- 显示光环ID
SetCVar("secretChallengeModeRestrictionsForced", 1) -- 写入挑战模式 Secret 限制强制开关
SetCVar("secretCombatRestrictionsForced", 1)        -- 写入战斗 Secret 限制强制开关
SetCVar("secretEncounterRestrictionsForced", 1)     -- 写入首领战 Secret 限制强制开关
SetCVar("secretMapRestrictionsForced", 1)           -- 写入地图 Secret 限制强制开关
SetCVar("secretPvPMatchRestrictionsForced", 1)      -- 写入 PvP 比赛 Secret 限制强制开关
SetCVar("secretAuraDataRestrictionsForced", 1)      -- 写入光环数据 Secret 限制强制开关
