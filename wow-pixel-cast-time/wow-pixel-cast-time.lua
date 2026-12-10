local _, ns = ...
local UPDATE_INTERVAL = 0.1
if WowPixelCastTimeDB == nil then WowPixelCastTimeDB = {} end
local config = WowPixelCastTimeDB
if config.unit == nil then config.unit = "player" end
if config.mode == nil then config.mode = "remaining" end
local frame, settings, swatch = ns.CreatePixelFrame("施法与引导时间")
local eventFrame = CreateFrame("Frame")
SLASH_WOWPIXELCASTTIME1 = "/wowpixelcasttime"
SlashCmdList.WOWPIXELCASTTIME = function()
    if frame:IsShown() then frame:Hide() else frame:Show() end
end

local BLACK = CreateColor(0, 0, 0, 1)
local timeCurve = C_CurveUtil.CreateColorCurve()
timeCurve:SetType(Enum.LuaCurveType.Linear)
timeCurve:AddPoint(0, BLACK)
timeCurve:AddPoint(25.5, CreateColor(1, 1, 1, 1))

local function refresh()
    local color = BLACK
    if UnitExists(config.unit) then
        local duration
        -- delayTime 和 isEmpowered 分别标识施法和引导是否存在。
        if select(11, UnitCastingInfo(config.unit)) ~= nil then
            duration = UnitCastingDuration(config.unit)
        elseif select(9, UnitChannelInfo(config.unit)) ~= nil then
            duration = UnitChannelDuration(config.unit)
        end
        -- 持续时间对象可能为秘密值，直接使用其曲线求值接口。
        if issecretvalue(duration) or duration ~= nil then
            if config.mode == "elapsed" then
                color = duration:EvaluateElapsedDuration(timeCurve)
            else
                color = duration:EvaluateRemainingDuration(timeCurve)
            end
        end
    end
    swatch:SetColorTexture(color:GetRGBA())
end

local events = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
    "UNIT_SPELLCAST_CHANNEL_UPDATE",
}
local function selectUnit(unit)
    config.unit = unit
    for _, event in ipairs(events) do
        eventFrame:UnregisterEvent(event)
        eventFrame:RegisterUnitEvent(event, unit)
    end
    refresh()
end

local function caption(y, text)
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, y)
    label:SetText(text)
end
caption(-4, "监视单位")
local units = {}
for index, option in ipairs({{"player", "玩家"}, {"target", "目标"}, {"focus", "焦点"}, {"boss1", "首领 1"}}) do
    local button = CreateFrame("CheckButton", nil, settings, "UIRadioButtonTemplate")
    button:SetPoint("TOPLEFT", 4, -17 - (index - 1) * 23)
    button:SetSize(22, 22)
    local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("LEFT", button, "RIGHT", 2, 0)
    text:SetText(option[2])
    units[index] = button
    button:SetScript("OnClick", function()
        selectUnit(option[1])
        for i, item in ipairs(units) do item:SetChecked(i == index) end
    end)
    button:SetChecked(config.unit == option[1])
end
caption(-115, "时间模式")
local modes = {}
for index, option in ipairs({{"remaining", "剩余"}, {"elapsed", "已过"}}) do
    local button = CreateFrame("CheckButton", nil, settings, "UIRadioButtonTemplate")
    button:SetPoint("TOPLEFT", 4 + (index - 1) * 80, -129)
    button:SetSize(22, 22)
    local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("LEFT", button, "RIGHT", 2, 0)
    text:SetText(option[2])
    modes[index] = button
    button:SetScript("OnClick", function()
        config.mode = option[1]
        for i, item in ipairs(modes) do item:SetChecked(i == index) end
        refresh()
    end)
    button:SetChecked(config.mode == option[1])
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = 0
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= UPDATE_INTERVAL then
        elapsedTime = elapsedTime % UPDATE_INTERVAL
        refresh()
    end
end)
selectUnit(config.unit)
C_Timer.After(0, refresh)
