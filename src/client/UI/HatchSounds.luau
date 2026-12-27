--!strict
-- Sons da revelação da criatura (HatchShowConfig.sounds). Só quem chocou ouve.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local HatchShowConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("HatchShowConfig"))

type Voices = { sounds: { Sound }, next: number, playedAt: number }

local HatchSounds = {}

local voices: { [string]: Voices } = {}

-- `progress`, de 0 a 1, leva o tom de `speed` até `endSpeed`. Chamadas antes de `interval` são ignoradas.
function HatchSounds.play(name: string, progress: number?, volume: number?)
	local config = HatchShowConfig.sounds[name]
	local voice = voices[name]
	if not voice or os.clock() - voice.playedAt < config.interval then
		return
	end
	voice.playedAt = os.clock()
	local sound = voice.sounds[voice.next]
	voice.next = voice.next % #voice.sounds + 1
	sound.Volume = config.volume * (volume or 1)
	sound.PlaybackSpeed = config.speed + (config.endSpeed - config.speed) * (progress or 0)
	sound:Play()
	sound.TimePosition = config.skip
end

function HatchSounds.stop()
	for _, voice in voices do
		for _, sound in voice.sounds do
			sound:Stop()
		end
	end
end

function HatchSounds.start()
	local all: { Instance } = {}
	for name, config in HatchShowConfig.sounds do
		local sounds: { Sound } = {}
		-- Os que se repetem depressa têm cópias, para um toque não cortar o anterior.
		for _ = 1, if config.interval > 0 then 4 else 1 do
			local sound = Instance.new("Sound")
			sound.Name = `Hatch_{name}`
			sound.SoundId = config.id
			sound.Parent = SoundService
			table.insert(sounds, sound)
			table.insert(all, sound)
		end
		voices[name] = { sounds = sounds, next = 1, playedAt = 0 }
	end
	-- Baixa antes do primeiro ovo.
	task.spawn(function()
		ContentProvider:PreloadAsync(all)
	end)
end

return HatchSounds
