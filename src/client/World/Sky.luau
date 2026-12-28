--!strict
-- Luz do dia, da noite e do Eclipse. Cada cliente calcula a sua pelo horário que o servidor avisa.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local EventConfig = require(ReplicatedStorage.Shared.Config.EventConfig)
local LightingConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("LightingConfig"))
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Types = require(ReplicatedStorage.Shared.Types)

type Light = {
	Brightness: number,
	Ambient: Color3,
	OutdoorAmbient: Color3,
	ColorShift_Top: Color3,
	ExposureCompensation: number,
}

local NIGHT_CLOCK = 24
local NIGHT: Light = {
	Brightness = 0.6,
	Ambient = Color3.fromRGB(48, 56, 108),
	OutdoorAmbient = Color3.fromRGB(48, 56, 108),
	ColorShift_Top = Color3.new(),
	ExposureCompensation = 0,
}

local ECLIPSE: Light = {
	Brightness = 0.4,
	-- Claro de perto: quem esconde o resto é a neblina.
	Ambient = Color3.fromRGB(105, 120, 165),
	OutdoorAmbient = Color3.fromRGB(105, 120, 165),
	ColorShift_Top = Color3.new(),
	ExposureCompensation = 0.3,
}
local FOG_COLOR = Color3.fromRGB(3, 4, 10)
local CLEAR_DISTANCE = 600 -- da neblina, no começo e no fim do Eclipse

local Sky = {}

local dayClock = LightingConfig.clockTime
local day: Light = LightingConfig.day
local isNight = false
local changesAt: number?
local fighting = false
local eclipse: { startsAt: number, endsAt: number }?
local daylight = 0
local shown = ""
local blind = false
local atmosphere: Atmosphere?
local stars = 0
local correction: ColorCorrectionEffect

local function mix(from: Light, to: Light, amount: number): Light
	return {
		Brightness = from.Brightness + (to.Brightness - from.Brightness) * amount,
		Ambient = from.Ambient:Lerp(to.Ambient, amount),
		OutdoorAmbient = from.OutdoorAmbient:Lerp(to.OutdoorAmbient, amount),
		ColorShift_Top = from.ColorShift_Top:Lerp(to.ColorShift_Top, amount),
		ExposureCompensation = from.ExposureCompensation
			+ (to.ExposureCompensation - from.ExposureCompensation) * amount,
	}
end

local function draw(darkness: number, dawning: boolean, covered: number)
	-- Anoitece até a meia-noite e amanhece seguindo em frente, sem o sol voltar.
	local clock = if dawning
		then (NIGHT_CLOCK + dayClock * (1 - darkness)) % 24
		else dayClock + (NIGHT_CLOCK - dayClock) * darkness
	-- No Eclipse, o céu vai para a meia-noite mais próxima.
	local midnight = if clock < NIGHT_CLOCK / 2 then 0 else NIGHT_CLOCK
	Lighting.ClockTime = (clock + (midnight - clock) * covered) % 24
	local light = mix(mix(day, NIGHT, darkness), ECLIPSE, covered)
	Lighting.Brightness = light.Brightness
	Lighting.Ambient = light.Ambient
	Lighting.OutdoorAmbient = light.OutdoorAmbient
	Lighting.ColorShift_Top = light.ColorShift_Top
	Lighting.ExposureCompensation = light.ExposureCompensation
	-- No escuro, o contraste apagaria o que ainda se vê.
	correction.Contrast = LightingConfig.colorCorrection.Contrast * (1 - math.max(darkness, covered))
end

-- Com uma Atmosphere, o Roblox ignora a neblina comum: ela sai durante o Eclipse.
local function setBlind(value: boolean)
	if blind == value then
		return
	end
	blind = value
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		stars = if value then sky.StarCount else stars
		sky.StarCount = if value then 0 else stars
		sky.CelestialBodiesShown = not value
	end
	if value then
		atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
		Lighting.FogColor = FOG_COLOR
	else
		Lighting.FogStart = 0
		Lighting.FogEnd = 100000
	end
	if atmosphere then
		atmosphere.Parent = if value then nil else Lighting
	end
end

-- A neblina conta da câmera: afastar o zoom não pode esconder o próprio personagem nem mostrar mais longe.
local function drawFog(covered: number)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local toCharacter = if root and root:IsA("BasePart")
		then (root.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude
		else 0
	local vision = EventConfig.eclipse.vision
	Lighting.FogStart = toCharacter
	Lighting.FogEnd = toCharacter + vision * (CLEAR_DISTANCE / vision) ^ (1 - covered)
end

-- Ajusta o efeito que o lugar já tem, ou cria um.
local function setEffect(className: string, properties: { [string]: any }): any
	local effect: any = Lighting:FindFirstChildOfClass(className) or Instance.new(className)
	for name, value in properties do
		effect[name] = value
	end
	effect.Parent = Lighting
	return effect
end

function Sky.start()
	Lighting.GeographicLatitude = LightingConfig.geographicLatitude
	setEffect("Atmosphere", LightingConfig.atmosphere)
	setEffect("BloomEffect", LightingConfig.bloom)
	setEffect("SunRaysEffect", LightingConfig.sunRays)
	correction = setEffect("ColorCorrectionEffect", LightingConfig.colorCorrection)
	draw(0, false, 0)
	RunService.PreRender:Connect(function()
		if changesAt then
			local now = Workspace:GetServerTimeNow()
			local darkness, dawning = Formulas.nightDarkness(isNight, changesAt - now)
			local covered = if eclipse
				then math.clamp(math.min(now - eclipse.startsAt, eclipse.endsAt - now) / EventConfig.eclipse.fadeSeconds, 0, 1)
				else 0
			if fighting then
				darkness, dawning, covered = 0, false, 0 -- na arena é sempre dia
			end
			darkness *= 1 - daylight
			covered *= 1 - daylight
			local description = `{darkness}|{covered}`
			if description ~= shown then
				shown = description
				draw(darkness, dawning, covered)
			end
			setBlind(covered > 0)
			if blind then
				drawFog(covered)
			end
		end
	end)
end

function Sky.setNight(night: boolean, at: number)
	isNight, changesAt = night, at
end

-- Na luta com o chefe, inclusive assistindo. nil = fora dela.
function Sky.setFight(fight: Types.BossFight?)
	fighting = fight ~= nil
end

-- De 0 a 1: na cena de entrada (Entrance) é dia, mesmo à noite ou no Eclipse.
function Sky.setDaylight(amount: number)
	daylight = amount
end

-- nil = sem eclipse.
function Sky.setEclipse(startsAt: number?, endsAt: number?)
	eclipse = if startsAt and endsAt then { startsAt = startsAt, endsAt = endsAt } else nil
end

return Sky
