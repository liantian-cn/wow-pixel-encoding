local _, ns = ...
WowPixelNameplateRangeCountDB = WowPixelNameplateRangeCountDB or {}
local config = WowPixelNameplateRangeCountDB
local frame, settings, swatch = ns.CreatePixelFrame("射程内敌人数量")
swatch:SetTexture("Interface\\Buttons\\WHITE8X8")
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
local function update()
    local count = 0
    if config.spellID and C_Spell.DoesSpellExist(config.spellID) then
        for index = 1, 40 do
            local unit = "nameplate" .. index
            if UnitExists(unit) and UnitCanAttack("player", unit) and not UnitIsDeadOrGhost(unit)
                and (not config.combatOnly or UnitAffectingCombat(unit)) then
                local inRange = C_Spell.IsSpellInRange(config.spellID, unit)
                if not issecretvalue(inRange) and inRange == true then count = count + 1 end
            end
        end
    end
    local value = count / 40
    swatch:SetVertexColor(value, value, value, 1)
end
local function apply()
    local text = input:GetText():match("^%s*(.-)%s*$")
    local id = text:match("^%d+$") and tonumber(text)
    if text ~= "" and (not id or id < 1 or id > 2147483647) then error("请输入有效技能 ID") end
    config.spellID = id
    input:ClearFocus()
    update()
end
button:SetScript("OnClick", apply)
input:SetScript("OnEnterPressed", apply)
input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
check:SetScript("OnClick", function(self) config.combatOnly = self:GetChecked() == true; update() end)
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED" }) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function() C_Timer.After(0, update) end)
local elapsed = -math.random()
frame:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed > 1 then elapsed = elapsed - 1; update() end
end)
update()
