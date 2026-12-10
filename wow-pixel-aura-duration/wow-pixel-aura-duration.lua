local _, ns = ...
local UNIT_TOKEN = "player"
local DISPLAY_WIDTH, DISPLAY_HEIGHT = 64, 64
if WowPixelAuraDurationDB == nil then WowPixelAuraDurationDB = { auraIDs = {} } end
local config = WowPixelAuraDurationDB
local frame, settings, swatch = ns.CreatePixelFrame("玩家光环剩余时间")
swatch:SetColorTexture(0, 0, 0, 1)

local remainingCurve = C_CurveUtil.CreateColorCurve()
remainingCurve:SetType(Enum.LuaCurveType.Linear)
for _, point in ipairs({ {0, 0}, {15, 150}, {30, 180}, {60, 210}, {240, 255} }) do
    local gray = point[2] / 255
    remainingCurve:AddPoint(point[1], CreateColor(gray, gray, gray, 1))
end

local container
local function buildCandidateFilters()
    local includeSpellIDs = {}
    for _, id in ipairs(config.auraIDs) do includeSpellIDs[id] = true end
    return { includeSpellIDs = includeSpellIDs }
end

local function refresh()
    if not container then return end
    container:UpdateAllAuras()
end

local function initializeAuraSlot()
    container = CreateFrame("AuraContainer", nil, frame, "CustomAuraContainerTemplate")
    container:SetAllPoints(swatch)
    container:SetFrameLevel(frame:GetFrameLevel() + 2)
    container:SetUnit(UNIT_TOKEN)
    container:AddAuraSlot("aura", "HELPFUL|PLAYER", {
        candidateFilters = buildCandidateFilters(),
        initializeFrame = function(auraFrame)
            auraFrame:SetSize(DISPLAY_WIDTH, DISPLAY_HEIGHT)
            auraFrame:SetPoint("TOPLEFT", container, "TOPLEFT")
            auraFrame:SetFrameLevel(container:GetFrameLevel() + 1)
            auraFrame:SetClipsChildren(true)
            local background = auraFrame:CreateTexture(nil, "BACKGROUND")
            background:SetAllPoints(auraFrame)
            background:SetTexture("Interface\\Buttons\\WHITE8X8")
            background:SetVertexColor(1, 1, 1, 1)
            local text = auraFrame:CreateFontString(nil, "ARTWORK")
            local fontPath = GameFontNormal:GetFont()
            text:SetFont(fontPath, DISPLAY_HEIGHT * 3, "")
            text:SetPoint("CENTER", auraFrame, "CENTER", 0, 0)
            text:SetJustifyH("CENTER")
            text:SetJustifyV("MIDDLE")
            text:SetShadowOffset(0, 0)
            text:SetShadowColor(0, 0, 0, 0)
            text:SetTextColor(1, 1, 1, 1)
            -- 字形保持固定，由原生绑定按剩余时间更新颜色。
            local binding = C_DurationUtil.CreateDurationTextBinding()
            binding:SetZeroDurationText("")
            binding:SetExpiredText("█")
            auraFrame:SetDurationText(text, {
                binding = binding,
                textFormat = { formatString = "█", components = {} },
                textColor = { curve = remainingCurve, property = Enum.DurationTextBindingProperty.RemainingDuration },
            })
        end,
    })
    refresh()
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
label:SetWidth(settings:GetWidth() - 8)
label:SetJustifyH("LEFT")
label:SetText("光环 ID（逗号分隔）")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -23)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetText(table.concat(config.auraIDs, ","))
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -46)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置")
local hint = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
hint:SetPoint("TOPLEFT", 4, -75)
hint:SetWidth(settings:GetWidth() - 8)
hint:SetJustifyH("LEFT")
hint:SetText("多个 ID 匹配首个光环。")

local function applySettings()
    local ids = {}
    local text = input:GetText():gsub("，", ",")
    if text:match("^%s*$") then
        config.auraIDs = ids
    else
        for item in (text .. ","):gmatch("(.-),") do
            local digits = item:match("^%s*(%d+)%s*$")
            local id = digits and tonumber(digits)
            if not id or id < 1 or id > 2147483647 then
                hint:SetText("ID 无效，设置未更改。")
                return
            end
            ids[#ids + 1] = id
        end
        config.auraIDs = ids
    end
    hint:SetText("多个 ID 匹配首个光环。")
    if container then container:SetAuraSlotCandidateFilters("aura", buildCandidateFilters()) end
    refresh()
    input:ClearFocus()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, initializeAuraSlot)
