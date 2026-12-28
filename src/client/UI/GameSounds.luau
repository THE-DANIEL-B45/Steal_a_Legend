--!strict
-- Sons que só o jogador local ouve (SoundConfig.sounds). Os do mundo tocam com EffectParts.sound.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SoundConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SoundConfig"))

local SoundMixer = require(script.Parent:WaitForChild("SoundMixer"))

local TOUCH_CONTROLS = "TouchGui" -- o botão de pular do Roblox não faz som
local HATCH = "hatch"

type Voices = { sounds: { Sound }, next: number, playedAt: number }

local GameSounds = {}

local voices: { [string]: Voices } = {}

local function playNow(name: string, speed: number, volume: number)
	local config = SoundConfig.sounds[name]
	local voice = voices[name]
	if not voice or os.clock() - voice.playedAt < (config.interval or 0) then
		return
	end
	voice.playedAt = os.clock()
	local sound = voice.sounds[voice.next]
	voice.next = voice.next % #voice.sounds + 1
	sound.Volume = config.volume * volume
	sound.PlaybackSpeed = speed
	sound:Play()
	sound.TimePosition = config.skip or 0
	for _, layer in config.also or {} do
		task.delay(layer.delay, playNow, layer.sound, layer.speed or SoundConfig.sounds[layer.sound].speed or 1, volume)
	end
end

-- `progress`, de 0 a 1, leva o tom de `speed` até `endSpeed`. `volume` multiplica o da configuração.
function GameSounds.play(name: string, progress: number?, volume: number?)
	local config = SoundConfig.sounds[name]
	local speed = config.speed or 1
	playNow(name, speed + ((config.endSpeed or speed) - speed) * (progress or 0), volume or 1)
end

-- A revelação foi interrompida.
function GameSounds.stopHatch()
	for name, voice in voices do
		if string.sub(name, 1, #HATCH) == HATCH then
			for _, sound in voice.sounds do
				sound:Stop()
			end
		end
	end
end

-- Todo botão da interface, inclusive os criados depois.
local function watchButton(object: Instance)
	if object:IsA("GuiButton") and not object:FindFirstAncestor(TOUCH_CONTROLS) then
		object.Activated:Connect(function()
			GameSounds.play("button")
		end)
	end
end

function GameSounds.start()
	local all: { Instance } = {}
	for name, config in SoundConfig.sounds do
		local sounds: { Sound } = {}
		-- Cópias, para um toque não cortar o anterior.
		for _ = 1, config.voices or 1 do
			local sound = Instance.new("Sound")
			sound.Name = `Game_{name}`
			sound.SoundId = config.id
			sound.SoundGroup = SoundMixer.groups.effects
			sound.Parent = SoundService
			table.insert(sounds, sound)
			table.insert(all, sound)
		end
		voices[name] = { sounds = sounds, next = 1, playedAt = 0 }
	end
	task.spawn(function()
		ContentProvider:PreloadAsync(all)
	end)

	local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui.DescendantAdded:Connect(watchButton)
	for _, object in gui:GetDescendants() do
		watchButton(object)
	end
end

return GameSounds
