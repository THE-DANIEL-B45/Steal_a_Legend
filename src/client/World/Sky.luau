--!strict
-- Luz do dia e da noite. Cada cliente calcula a sua pelo horário que o servidor avisa.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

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

local Sky = {}

local dayClock = 0
local day: Light
local isNight = false
local changesAt: number?
local shown = -1

local function draw(darkness: number, dawning: boolean)
	-- Anoitece até a meia-noite e amanhece seguindo em frente, sem o sol voltar.
	Lighting.ClockTime = if dawning
		then (NIGHT_CLOCK + dayClock * (1 - darkness)) % 24
		else dayClock + (NIGHT_CLOCK - dayClock) * darkness
	Lighting.Brightness = day.Brightness + (NIGHT.Brightness - day.Brightness) * darkness
	Lighting.Ambient = day.Ambient:Lerp(NIGHT.Ambient, darkness)
	Lighting.OutdoorAmbient = day.OutdoorAmbient:Lerp(NIGHT.OutdoorAmbient, darkness)
	Lighting.ExposureCompensation = day.ExposureCompensation
		+ (NIGHT.ExposureCompensation - day.ExposureCompensation) * darkness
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
			local darkness, dawning = Formulas.nightDarkness(isNight, changesAt - Workspace:GetServerTimeNow())
			if darkness ~= shown then
				shown = darkness
				draw(darkness, dawning)
			end
		end
	end)
end

function Sky.setNight(night: boolean, at: number)
	isNight, changesAt = night, at
end

return Sky
