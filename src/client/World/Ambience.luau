--!strict
-- Música e sons de fundo do lugar onde o jogador está (SoundConfig.places). Só ele ouve.
-- A perseguição tem música própria (GuardianSounds): a do lugar para e depois continua de onde estava.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Formulas = require(Shared:WaitForChild("Formulas"))
local SoundConfig = require(Shared:WaitForChild("Config"):WaitForChild("SoundConfig"))
local Types = require(Shared:WaitForChild("Types"))

local SoundMixer = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("SoundMixer"))

local SETTINGS = SoundConfig.ambience

type Track = { sound: Sound, volume: number, from: number, playing: boolean, started: boolean, fade: Tween? }

local Ambience = {}

local random = Random.new()
local music: { [string]: Track } = {}
local background: { [string]: Track } = {}
local current = "safe"
local chased = false
local fighting = false
local quiet = false
local looseAt = 0

local function newTrack(name: string, config: SoundConfig.Track, group: SoundGroup): Track
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = config.id
	sound.SoundGroup = group
	sound.PlaybackSpeed = config.speed or 1
	sound.Looped = true
	sound.Volume = 0
	sound.Parent = SoundService
	return { sound = sound, volume = config.volume, from = config.from or 0, playing = false, started = false }
end

local function setPlaying(track: Track, playing: boolean)
	if track.playing == playing then
		return
	end
	track.playing = playing
	if track.fade then
		track.fade:Cancel()
	end
	local sound = track.sound
	if playing and not track.started then
		track.started = true
		sound:Play()
		sound.TimePosition = track.from
	elseif playing and not sound.IsPlaying then
		sound:Resume()
	end
	local fade = TweenService:Create(
		sound,
		TweenInfo.new(SETTINGS.fadeSeconds, Enum.EasingStyle.Linear),
		{ Volume = if playing then track.volume else 0 }
	)
	track.fade = fade
	fade.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed and not track.playing then
			sound:Pause()
		end
	end)
	fade:Play()
end

local function waitForLoose()
	looseAt = os.clock() + random:NextNumber(SETTINGS.looseSeconds[1], SETTINGS.looseSeconds[2])
end

local function refresh()
	local place = if quiet then "" elseif fighting then "boss" else current
	for name, track in music do
		setPlaying(track, name == place and not (chased and not fighting))
	end
	for name, track in background do
		setPlaying(track, name == place)
	end
end

local function placeAt(depth: number): string?
	if depth < 0 then
		return "safe"
	end
	local regionId = Formulas.regionAt(depth)
	return if regionId then tostring(regionId) else nil
end

local function updatePlace()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local depth = -root.Position.Z
	local place = placeAt(depth)
	-- Na divisa, espera o jogador entrar de verdade.
	if
		place
		and place ~= current
		and placeAt(depth - SETTINGS.margin) == place
		and placeAt(depth + SETTINGS.margin) == place
	then
		current = place
		waitForLoose()
		refresh()
	end
end

local function playLoose(notes: { SoundConfig.Note })
	local note = notes[random:NextInteger(1, #notes)]
	local sound = Instance.new("Sound")
	sound.Name = "AmbienceLoose"
	sound.SoundId = note.id
	sound.SoundGroup = SoundMixer.groups.ambience
	sound.Volume = note.volume
	sound.PlaybackSpeed = (note.speed or 1) * random:NextNumber(0.94, 1.06)
	sound.Parent = SoundService
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	sound.TimePosition = note.skip or 0
end

function Ambience.tick()
	updatePlace()
	local place = SoundConfig.places[current]
	if not quiet and not fighting and place and place.loose and os.clock() >= looseAt then
		waitForLoose()
		playLoose(place.loose)
	end
end

-- nil quando nenhum guardião está atrás deste jogador.
function Ambience.setChase(regionId: number?)
	chased = regionId ~= nil
	refresh()
end

-- A cena de entrada (Entrance) tem a própria música.
function Ambience.setQuiet(value: boolean)
	quiet = value
	refresh()
end

function Ambience.setFight(fight: Types.BossFight?)
	local now = fight ~= nil
	if now ~= fighting then
		fighting = now
		refresh()
	end
end

function Ambience.start()
	for name, place in SoundConfig.places do
		if place.music then
			music[name] = newTrack(`Music_{name}`, place.music, SoundMixer.groups.music)
		end
		if place.background then
			background[name] = newTrack(`Background_{name}`, place.background, SoundMixer.groups.ambience)
		end
	end
	waitForLoose()
	refresh()
end

return Ambience
