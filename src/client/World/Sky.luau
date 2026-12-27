--!strict
-- Luz do dia, da noite e do Eclipse. Cada cliente calcula a sua pelo horário que o servidor avisa.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local EventConfig = require(ReplicatedStorage.Shared.Config.EventConfig)
local Formulas = require(ReplicatedStorage.Shared.Formulas)

type Light = {
	Brightness: number,
	Ambient: Color3,
	OutdoorAmbient: Color3,
	ExposureCompensation: number,
}

local NIGHT_CLOCK = 24
local NIGHT: Light = {
	Brightness = 0.5,
	Ambient = Color3.fromRGB(28, 32, 62),
	OutdoorAmbient = Color3.fromRGB(28, 32, 62),
	ExposureCompensation = -0.3,
}

local ECLIPSE: Light = {
	Brightness = 0.4,
	Ambient = Color3.fromRGB(34, 62, 150),
	OutdoorAmbient = Color3.fromRGB(34, 62, 150),
	ExposureCompensation = 0,
}

local Sky = {}

local dayClock = 0
local day: Light
local isNight = false
local changesAt: number?
local eclipse: { startsAt: number, endsAt: number }?
local shown = ""

local function mix(from: Light, to: Light, amount: number): Light
	return {
		Brightness = from.Brightness + (to.Brightness - from.Brightness) * amount,
		Ambient = from.Ambient:Lerp(to.Ambient, amount),
		OutdoorAmbient = from.OutdoorAmbient:Lerp(to.OutdoorAmbient, amount),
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
	Lighting.ExposureCompensation = light.ExposureCompensation
end

function Sky.start()
	dayClock = Lighting.ClockTime
	day = {
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		ExposureCompensation = Lighting.ExposureCompensation,
	}
	RunService.Heartbeat:Connect(function()
		if changesAt then
			local now = Workspace:GetServerTimeNow()
			local darkness, dawning = Formulas.nightDarkness(isNight, changesAt - now)
			local covered = if eclipse
				then math.clamp(math.min(now - eclipse.startsAt, eclipse.endsAt - now) / EventConfig.eclipse.fadeSeconds, 0, 1)
				else 0
			local description = `{darkness}|{covered}`
			if description ~= shown then
				shown = description
				draw(darkness, dawning, covered)
			end
		end
	end)
end

function Sky.setNight(night: boolean, at: number)
	isNight, changesAt = night, at
end

-- nil = sem eclipse.
function Sky.setEclipse(startsAt: number?, endsAt: number?)
	eclipse = if startsAt and endsAt then { startsAt = startsAt, endsAt = endsAt } else nil
end

return Sky
