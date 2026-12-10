local _, ns = ...
local UPDATE_INTERVAL = 0.1
if WowPixelCastProgressDB == nil then WowPixelCastProgressDB = {} end
local config = WowPixelCastProgressDB
if config.unit == nil then config.unit = "player" end
local frame, settings, swatch = ns.CreatePixelFrame("施法与引导进度")
local eventFrame = CreateFrame("Frame")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
SLASH_WOWPIXELCASTPROGRESS1 = "/wowpixelcastprogress"
SlashCmdList.WOWPIXELCASTPROGRESS = function()
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end

local BLACK = CreateColor(0, 0, 0, 1)
local elapsedCurve = C_CurveUtil.CreateColorCurve()
elapsedCurve:SetType(Enum.LuaCurveType.Linear)
elapsedCurve:AddPoint(0, BLACK)
elapsedCurve:AddPoint(1, CreateColor(1, 1, 1, 1))

local function refresh()
    local color = BLACK
    if UnitExists(config.unit) then
        local duration
        -- delayTime 和 isEmpowered 可用于判断施法或引导是否存在。
        if select(11, UnitCastingInfo(config.unit)) ~= nil then
            duration = UnitCastingDuration(config.unit)
        elseif select(9, UnitChannelInfo(config.unit)) ~= nil then
            duration = UnitChannelDuration(config.unit)
        end
        -- 施法与引导都编码已经过比例。对象可能为秘密值，先于 nil 比较判断。
        if issecretvalue(duration) or duration ~= nil then
            color = duration:EvaluateElapsedPercent(elapsedCurve)
        end
    end
    swatch:SetVertexColor(color:GetRGBA())
end

local events = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED",
    "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_EMPOWER_START", "UNIT_SPELLCAST_EMPOWER_STOP",
    "UNIT_SPELLCAST_EMPOWER_UPDATE", "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE",
}
local function selectUnit(unit)
    config.unit = unit
    for _, event in ipairs(events) do
        eventFrame:UnregisterEvent(event)
        eventFrame:RegisterUnitEvent(event, unit)
    end
    refresh()
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -8)
label:SetText("监视单位")
local buttons = {}
for index, option in ipairs({{"player", "玩家"}, {"target", "目标"}, {"focus", "焦点"}}) do
    local button = CreateFrame("CheckButton", nil, settings, "UIRadioButtonTemplate")
    button:SetPoint("TOPLEFT", 4, -20 - (index - 1) * 28)
    button:SetSize(24, 24)
    local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("LEFT", button, "RIGHT", 2, 0)
    text:SetText(option[2])
    buttons[index] = button
    button:SetScript("OnClick", function()
        selectUnit(option[1])
        for i, item in ipairs(buttons) do item:SetChecked(i == index) end
    end)
    button:SetChecked(config.unit == option[1])
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
eventFrame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random() * UPDATE_INTERVAL
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
selectUnit(config.unit)
C_Timer.After(0, refresh)
