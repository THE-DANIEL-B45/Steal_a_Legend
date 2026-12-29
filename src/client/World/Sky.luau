--!strict
-- Luz do dia, da noite, da Fúria e do Eclipse. Cada cliente calcula a sua pelo horário que o servidor avisa.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local EventConfig = require(ReplicatedStorage.Shared.Config.EventConfig)
local LightingConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("LightingConfig"))
local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Types = require(ReplicatedStorage.Shared.Types)

export type Light = {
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

local Sky = {}

local dayClock = LightingConfig.clockTime
local day: Light = LightingConfig.day
local isNight = false
local changesAt: number?
local fighting = false
local event: { light: Light, startsAt: number, endsAt: number }? -- Fúria ou Eclipse: de noite até acabar
local daylight = 0
local shown = ""
local scene: Light? -- cena de abertura de um evento
local sceneAmount = 0
local showsBodies = true -- o sol e a lua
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

local function draw(darkness: number, dawning: boolean, eventAmount: number)
	-- Anoitece até a meia-noite e amanhece seguindo em frente, sem o sol voltar.
	local clock = if dawning
		then (NIGHT_CLOCK + dayClock * (1 - darkness)) % 24
		else dayClock + (NIGHT_CLOCK - dayClock) * darkness
	local amount = math.max(eventAmount, sceneAmount)
	-- Nos eventos e nas cenas de abertura deles, o céu vai para a meia-noite mais próxima.
	local midnight = if clock < NIGHT_CLOCK / 2 then 0 else NIGHT_CLOCK
	Lighting.ClockTime = (clock + (midnight - clock) * amount) % 24
	local light = mix(day, NIGHT, darkness)
	local other = scene or (event and event.light)
	if other then
		light = mix(light, other, amount)
	end
	Lighting.Brightness = light.Brightness
	Lighting.Ambient = light.Ambient
	Lighting.OutdoorAmbient = light.OutdoorAmbient
	Lighting.ColorShift_Top = light.ColorShift_Top
	Lighting.ExposureCompensation = light.ExposureCompensation
	-- No escuro, o contraste apagaria o que ainda se vê.
	correction.Contrast = LightingConfig.colorCorrection.Contrast * (1 - math.max(darkness, amount))
end

local function showBodies(value: boolean)
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky and showsBodies ~= value then
		showsBodies = value
		sky.CelestialBodiesShown = value
	end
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
			local eventAmount = if event
				then math.clamp(math.min(now - event.startsAt, event.endsAt - now) / EventConfig.fadeSeconds, 0, 1)
				else 0
			if fighting then
				darkness, dawning, eventAmount = 0, false, 0 -- na arena é sempre dia
			end
			darkness *= 1 - daylight
			eventAmount *= 1 - daylight
			local description = `{darkness}|{eventAmount}|{sceneAmount}`
			if description ~= shown then
				shown = description
				draw(darkness, dawning, eventAmount)
				showBodies(eventAmount == 0 and sceneAmount == 0)
			end
		end
	end)
end

-- Nível de qualidade: sombras, e o brilho do Neon com os raios de sol.
function Sky.setQuality(shadows: boolean, glow: boolean)
	Lighting.GlobalShadows = shadows
	for _, className in { "BloomEffect", "SunRaysEffect" } do
		local effect: any = Lighting:FindFirstChildOfClass(className)
		if effect then
			effect.Enabled = glow
		end
	end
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

-- Cena de abertura de um evento (EventScene): leva a luz do mapa a `light`, com o céu da meia-noite e sem sol nem lua.
function Sky.setScene(light: Light?, amount: number)
	scene, sceneAmount = light, if light then amount else 0
end

-- A luz da Fúria ou do Eclipse, do começo ao fim do evento. nil = nenhum.
function Sky.setEvent(light: Light?, startsAt: number?, endsAt: number?)
	event = if light and startsAt and endsAt then { light = light, startsAt = startsAt, endsAt = endsAt } else nil
end

return Sky
