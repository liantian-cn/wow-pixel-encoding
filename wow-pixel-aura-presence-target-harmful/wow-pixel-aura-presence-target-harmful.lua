local _, ns = ...
local UNIT_TOKEN = "target"
local DISPLAY_WIDTH, DISPLAY_HEIGHT = 64, 64
if WowPixelAuraPresenceTargetHarmfulDB == nil then WowPixelAuraPresenceTargetHarmfulDB = { auraIDs = {} } end
local config = WowPixelAuraPresenceTargetHarmfulDB
local frame, settings, swatch = ns.CreatePixelFrame("目标自身减益是否存在")
swatch:SetColorTexture(0, 0, 0, 1)

local container
local function buildCandidateFilters()
    local includeSpellIDs = {}
    for _, id in ipairs(config.auraIDs) do includeSpellIDs[id] = true end
    return { includeSpellIDs = includeSpellIDs }
end

local function refresh()
    if not container then return end
    container:SetShown(UnitExists(UNIT_TOKEN) and not UnitCanAssist("player", UNIT_TOKEN, true, true))
    container:UpdateAllAuras()
end

local function initializeAuraSlot()
    container = CreateFrame("AuraContainer", nil, frame, "CustomAuraContainerTemplate")
    container:SetAllPoints(swatch)
    container:SetFrameLevel(frame:GetFrameLevel() + 2)
    container:SetUnit(UNIT_TOKEN)
    -- 原生槽位用同一组候选匹配光环，命中时显示白色覆盖层。
    container:AddAuraSlot("aura", "HARMFUL|PLAYER", {
        candidateFilters = buildCandidateFilters(),
        initializeFrame = function(auraFrame)
            auraFrame:SetSize(DISPLAY_WIDTH, DISPLAY_HEIGHT)
            auraFrame:SetPoint("TOPLEFT", container, "TOPLEFT")
            auraFrame:SetFrameLevel(container:GetFrameLevel() + 1)
            local overlay = auraFrame:CreateTexture(nil, "OVERLAY")
            overlay:SetAllPoints(auraFrame)
            overlay:SetTexture("Interface\\Buttons\\WHITE8X8")
            overlay:SetVertexColor(1, 1, 1, 1)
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
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterUnitEvent("UNIT_FACTION", "player", UNIT_TOKEN)
eventFrame:RegisterUnitEvent("UNIT_FLAGS", UNIT_TOKEN)
eventFrame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
C_Timer.After(0, initializeAuraSlot)
