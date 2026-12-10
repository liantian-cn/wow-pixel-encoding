local _, ns = ...
local UPDATE_INTERVAL = 0.1
if WowPixelCastInterruptibleDB == nil then WowPixelCastInterruptibleDB = {} end
local config = WowPixelCastInterruptibleDB
if config.unit == nil then config.unit = "target" end
local frame, settings, swatch = ns.CreatePixelFrame("施法可打断状态")
SLASH_WOWPIXELCASTINTERRUPTIBLE1 = "/wpcastinterruptible"
SlashCmdList.WOWPIXELCASTINTERRUPTIBLE = function() frame:Show() end
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
local BLACK, WHITE = CreateColor(0, 0, 0, 1), CreateColor(1, 1, 1, 1)
local events = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP",
    "UNIT_SPELLCAST_EMPOWER_UPDATE", "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
}
local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -25)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("切换目标／焦点")

local function refresh()
    local notInterruptible = true
    if UnitExists(config.unit) then
        local _, _, _, _, _, _, _, castNotInterruptible, _, _, delayTime = UnitCastingInfo(config.unit)
        -- delayTime 和 empowered 用于判断是否存在施法或引导。
        if delayTime ~= nil then
            notInterruptible = castNotInterruptible
        else
            local _, _, _, _, _, _, channelNotInterruptible, _, empowered = UnitChannelInfo(config.unit)
            if empowered ~= nil then
                notInterruptible = channelNotInterruptible
            end
        end
    end
    -- 只为普通 nil 补黑色，秘密布尔直接交给颜色 API。
    if not issecretvalue(notInterruptible) and notInterruptible == nil then notInterruptible = true end
    local color = C_CurveUtil.EvaluateColorFromBoolean(notInterruptible, BLACK, WHITE)
    swatch:SetVertexColor(color:GetRGBA())
end

local function selectUnit()
    label:SetText(config.unit == "target" and "当前：目标" or "当前：焦点")
    frame:UnregisterEvent("PLAYER_TARGET_CHANGED")
    frame:UnregisterEvent("PLAYER_FOCUS_CHANGED")
    frame:RegisterEvent(config.unit == "target" and "PLAYER_TARGET_CHANGED" or "PLAYER_FOCUS_CHANGED")
    for _, event in ipairs(events) do frame:RegisterUnitEvent(event, config.unit) end
    refresh()
end
button:SetScript("OnClick", function()
    config.unit = config.unit == "target" and "focus" or "target"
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
