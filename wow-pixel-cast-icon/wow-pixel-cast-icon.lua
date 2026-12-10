local _, ns = ...
local UPDATE_INTERVAL = 0.1
if WowPixelCastIconDB == nil then WowPixelCastIconDB = {} end
local config = WowPixelCastIconDB
if config.unit == nil then config.unit = "player" end
local frame, settings, swatch = ns.CreatePixelFrame("施法图标")
SLASH_WOWPIXELCASTICON1 = "/wpcasticon"
SlashCmdList.WOWPIXELCASTICON = function() frame:Show() end
local background = swatch:GetParent():CreateTexture(nil, "BACKGROUND")
background:SetPoint("TOPLEFT", swatch)
background:SetPoint("BOTTOMRIGHT", swatch)
background:SetColorTexture(0, 0, 0, 1)
swatch:Hide()
local events = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP",
    "UNIT_SPELLCAST_EMPOWER_UPDATE", "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
}
local UNIT_LABELS = { player = "玩家", target = "目标", focus = "焦点" }
local NEXT_UNIT = { player = "target", target = "focus", focus = "player" }
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -25)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("切换玩家／目标／焦点")

local function refresh()
    if not UnitExists(config.unit) then
        swatch:Hide()
        return
    end
    local _, _, texture, _, _, _, _, _, _, _, delayTime = UnitCastingInfo(config.unit)
    -- delayTime 和 empowered 用于判定空闲，纹理可能为秘密值。
    if delayTime == nil then
        local _, _, channelTexture, _, _, _, _, _, empowered = UnitChannelInfo(config.unit)
        if empowered == nil then
            swatch:Hide()
            return
        end
        texture = channelTexture
    end
    swatch:SetTexture(texture)
    swatch:Show()
end

local function selectUnit()
    label:SetText("当前：" .. UNIT_LABELS[config.unit])
    frame:UnregisterEvent("PLAYER_TARGET_CHANGED")
    frame:UnregisterEvent("PLAYER_FOCUS_CHANGED")
    if config.unit == "target" then frame:RegisterEvent("PLAYER_TARGET_CHANGED") end
    if config.unit == "focus" then frame:RegisterEvent("PLAYER_FOCUS_CHANGED") end
    for _, event in ipairs(events) do frame:RegisterUnitEvent(event, config.unit) end
    refresh()
end
button:SetScript("OnClick", function()
    config.unit = NEXT_UNIT[config.unit]
    selectUnit()
end)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random() * UPDATE_INTERVAL
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
selectUnit()
C_Timer.After(0, refresh)
