local _, ns = ...
if WowPixelPlayerVehicleDB == nil then WowPixelPlayerVehicleDB = {} end
local frame, settings, swatch = ns.CreatePixelFrame("玩家坐骑或载具状态")
SLASH_WOWPIXELPLAYERVEHICLE1 = "/wpplayervehicle"
SlashCmdList.WOWPIXELPLAYERVEHICLE = function() frame:Show() end
local BLACK = CreateColor(0, 0, 0, 1)
local WHITE = CreateColor(1, 1, 1, 1)
local output = swatch
output:SetTexture("Interface\\Buttons\\WHITE8X8")
output:SetVertexColor(0, 0, 0, 1)
local random = math.random

local CreateFrame = CreateFrame
local After = C_Timer.After
local EvaluateColorFromBoolean = C_CurveUtil.EvaluateColorFromBoolean
local UnitInVehicle = UnitInVehicle
local IsMounted = IsMounted

local eventFrame = frame

local function Update()
    if not output then return end
    local mountedColor = EvaluateColorFromBoolean(IsMounted(), WHITE, BLACK)
    local color = EvaluateColorFromBoolean(UnitInVehicle("player"), WHITE, mountedColor)
    output:SetVertexColor((color):GetRGBA())
end

local function Initialize()

    Update()
end

eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED")
eventFrame:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player")
eventFrame:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player")
eventFrame:SetScript("OnEvent", function()
    After(0, Update)
end)

local elapsedTime = -random()
eventFrame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 1 then
        elapsedTime = elapsedTime % 1
        Update()
    end
end)
C_Timer.After(0, Initialize)
