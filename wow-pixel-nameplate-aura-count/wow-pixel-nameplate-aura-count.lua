local _, ns = ...
local UPDATE_INTERVAL = 1
WowPixelNameplateAuraCountDB = WowPixelNameplateAuraCountDB or {}
local config = WowPixelNameplateAuraCountDB
local frame, settings, swatch = ns.CreatePixelFrame("射程内减益敌人数")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")

local function validateAuraID(id)
    if id and C_Secrets.GetSpellAuraSecrecy(id) ~= Enum.SecrecyLevel.NeverSecret then
        error("光环 ID 必须为 NeverSecret，配置值=" .. id)
    end
end
local NAMEPLATE_LIMIT = 40

local function refresh()
    local count = 0
    if config.spellID and config.auraID and C_Spell.DoesSpellExist(config.spellID) then
        for nameplateIndex = 1, NAMEPLATE_LIMIT do
            local unit = "nameplate" .. nameplateIndex
            if UnitExists(unit) and UnitCanAttack("player", unit) and not UnitIsDeadOrGhost(unit)
                and (not config.combatOnly or UnitAffectingCombat(unit)) then
                local inRange = C_Spell.IsSpellInRange(config.spellID, unit)
                if not issecretvalue(inRange) and inRange == true then
                    -- 配置已限制为 NeverSecret，仍只在确认结果可读后检查减益标志。
                    local aura = C_UnitAuras.GetUnitAuraBySpellID(unit, config.auraID)
                    if not issecretvalue(aura) and aura ~= nil then
                        local harmful = aura.isHarmful
                        if not issecretvalue(harmful) and harmful == true then
                            count = count + 1
                        end
                    end
                end
            end
        end
    end
    local gray = count / NAMEPLATE_LIMIT
    swatch:SetVertexColor(gray, gray, gray, 1)
end

local inputs = {}
for index, item in ipairs({ { "射程技能 ID", "spellID" }, { "减益光环 ID（NeverSecret）", "auraID" } }) do
    local label = settings:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", 4, -4 - (index - 1) * 42)
    label:SetText(item[1])
    local input = CreateFrame("EditBox", nil, settings, "InputBoxTemplate")
    input:SetPoint("TOPLEFT", 7, -23 - (index - 1) * 42)
    input:SetSize(settings:GetWidth() - 15, 18)
    input:SetAutoFocus(false)
    input:SetText(config[item[2]] and tostring(config[item[2]]) or "")
    input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    inputs[index] = input
end
local button = CreateFrame("Button", nil, settings, "UIPanelButtonTemplate")
button:SetPoint("TOPLEFT", 3, -88)
button:SetSize(settings:GetWidth() - 6, 20)
button:SetText("设置（留空清除）")
local check = CreateFrame("CheckButton", nil, settings, "UICheckButtonTemplate")
check:SetPoint("TOPLEFT", 4, -114)
check:SetChecked(config.combatOnly == true)
local checkLabel = check:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
checkLabel:SetPoint("LEFT", check, "RIGHT")
checkLabel:SetText("仅战斗中的敌人")
validateAuraID(config.auraID)

local function applySettings()
    local ids = {}
    for index, input in ipairs(inputs) do
        local text = input:GetText():match("^%s*(.-)%s*$")
        local id = text:match("^%d+$") and tonumber(text)
        if text ~= "" and (not id or id < 1 or id > 2147483647) then error("请输入有效 ID") end
        ids[index] = id
    end
    validateAuraID(ids[2])
    config.spellID, config.auraID = ids[1], ids[2]
    for _, input in ipairs(inputs) do input:ClearFocus() end
    refresh()
end
button:SetScript("OnClick", applySettings)
for _, input in ipairs(inputs) do input:SetScript("OnEnterPressed", applySettings) end
check:SetScript("OnClick", function(self)
    config.combatOnly = self:GetChecked() == true
    refresh()
end)
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "UNIT_AURA" }) do frame:RegisterEvent(event) end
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
