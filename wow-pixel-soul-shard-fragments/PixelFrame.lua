local addon, ns = ...
function ns.CreatePixelFrame(title)
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(320, 224); f:SetPoint("CENTER"); f:SetMovable(true); f:SetClampedToScreen(true)
    local bg = f:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(.09, .09, .09, 1)
    local h = CreateFrame("Frame", nil, f); h:SetSize(288, 32); h:SetPoint("TOPLEFT"); h:EnableMouse(true); h:RegisterForDrag("LeftButton")
    h:SetScript("OnDragStart", function() f:StartMoving() end); h:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    local hb = h:CreateTexture(nil, "BACKGROUND"); hb:SetAllPoints(); hb:SetColorTexture(.13, .21, .29, 1)
    for i, text in ipairs({title, "（" .. addon .. "）"}) do local l = h:CreateFontString(nil, "OVERLAY"); l:SetFont(STANDARD_TEXT_FONT, 16); l:SetPoint("CENTER", h, "TOP", 0, -(i - .5) * 16); l:SetText(text) end
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton"); close:SetPoint("TOPLEFT", h, "TOPRIGHT"); close:SetSize(32, 32)
    close:SetScript("OnClick", function() C_AddOns.DisableAddOn(addon, (UnitName("player"))); C_AddOns.SaveAddOns(); f:UnregisterAllEvents(); f:Hide() end)
    local settings = CreateFrame("Frame", nil, f); settings:SetPoint("TOPLEFT", h, "BOTTOMLEFT"); settings:SetSize(192, 192)
    local display = CreateFrame("Frame", nil, f); display:SetPoint("TOPLEFT", settings, "TOPRIGHT"); display:SetSize(128, 192)
    local db = display:CreateTexture(nil, "BACKGROUND"); db:SetAllPoints(); db:SetColorTexture(.15, .15, .15, 1)
    local output = display:CreateTexture(nil, "ARTWORK"); output:SetPoint("CENTER"); output:SetSize(64, 64)
    return f, settings, output, display
end
