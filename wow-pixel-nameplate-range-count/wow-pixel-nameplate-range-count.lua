local _, ns = ...
local UPDATE_INTERVAL = 1
WowPixelNameplateRangeCountDB = WowPixelNameplateRangeCountDB or {}
local config = WowPixelNameplateRangeCountDB
local frame, settings, swatch = ns.CreatePixelFrame("射程内敌人数量")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")

local NAMEPLATE_LIMIT = 40

local function refresh()
    local count = 0
    if config.spellID and C_Spell.DoesSpellExist(config.spellID) then
        for nameplateIndex = 1, NAMEPLATE_LIMIT do
            local unit = "nameplate" .. nameplateIndex
            if UnitExists(unit) and UnitCanAttack("player", unit) and not UnitIsDeadOrGhost(unit)
                and (not config.combatOnly or UnitAffectingCombat(unit)) then
                local inRange = C_Spell.IsSpellInRange(config.spellID, unit)
                -- 只计入可确认在射程内的单位。
                if not issecretvalue(inRange) and inRange == true then
                    count = count + 1
                end
            end
        end
    end
    local gray = count / NAMEPLATE_LIMIT
    swatch:SetVertexColor(gray, gray, gray, 1)
end

local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
label:SetPoint("TOPLEFT", 4, -4)
label:SetText("射程技能 ID")
local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
input:SetPoint("TOPLEFT", 7, -23)
input:SetSize(settings:GetWidth() - 15, 18)
input:SetAutoFocus(false)
input:SetText(config.spellID and tostring(config.spellID) or "")
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -46)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置（留空清除）")
local check = CreateFrame("CheckButton", nil, settings, "UICheckButtonTemplate")
check:SetPoint("TOPLEFT", 4, -74)
check:SetChecked(config.combatOnly == true)
local checkLabel = check:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
checkLabel:SetPoint("LEFT", check, "RIGHT")
checkLabel:SetText("仅战斗中的敌人")

local function applySettings()
    local text = input:GetText():match("^%s*(.-)%s*$")
    local id = text:match("^%d+$") and tonumber(text)
    if text ~= "" and (not id or id < 1 or id > 2147483647) then error("请输入有效技能 ID") end
    config.spellID = id
    input:ClearFocus()
    refresh()
end
button:SetScript("OnClick", applySettings)
input:SetScript("OnEnterPressed", applySettings)
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
check:SetScript("OnClick", function(self)
    config.combatOnly = self:GetChecked() == true
    refresh()
end)
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function() C_Timer.After(0, refresh) end)
local elapsedTime = -math.random()
frame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime > UPDATE_INTERVAL then
        elapsedTime = elapsedTime - UPDATE_INTERVAL
        refresh()
    end
end)
refresh()
