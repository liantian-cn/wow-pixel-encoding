local addonName, ns = ...

local function background(frame, r, g, b)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(r, g, b, 1)
end

function ns.CreatePixelFrame(n, title)
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetSize(20 * n, 14 * n)
    frame:SetPoint("CENTER")
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    background(frame, 0.09, 0.09, 0.09)

    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT")
    header:SetSize(20 * n, 2 * n)
    background(header, 0.13, 0.21, 0.29)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() frame:StartMoving() end)
    header:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

    -- 各占一行，避免长插件名挤占主标题。
    for index, text in ipairs({title, "（" .. addonName .. "）"}) do
        local label = header:CreateFontString(nil, "OVERLAY")
        label:SetFont(STANDARD_TEXT_FONT, n)
        label:SetPoint("CENTER", header, "TOP", 0, -(index - 0.5) * n)
        label:SetText(text)
    end

    local settings = CreateFrame("Frame", nil, frame)
    settings:SetPoint("TOPLEFT", header, "BOTTOMLEFT")
    settings:SetSize(12 * n, 12 * n)

    local display = CreateFrame("Frame", nil, frame)
    display:SetPoint("TOPLEFT", settings, "TOPRIGHT")
    display:SetSize(8 * n, 12 * n)
    background(display, 0.15, 0.15, 0.15)

    local swatch = display:CreateTexture(nil, "ARTWORK")
    swatch:SetPoint("CENTER")
    swatch:SetSize(8 * n, 8 * n)
    return frame, settings, swatch
end
