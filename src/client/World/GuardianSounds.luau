--!strict
-- Sons de cada guardião: dormindo, despertando, correndo e golpeando, que todos por perto ouvem,
-- e a música da perseguição, só para quem é perseguido. O servidor guarda o que ele faz nos
-- atributos Mood e AttackedAt do modelo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SoundConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SoundConfig"))

local SoundMixer = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("SoundMixer"))

local HEARING = SoundConfig.guardianHearing
local MUSIC = SoundConfig.guardianMusic
local FULL_VOLUME_DISTANCE = 20 -- studs

local GuardianSounds = {}

local songs: { [number]: Sound } = {}
local stoppedAt: { [number]: number } = {} -- os.clock()
local fades: { [number]: Tween } = {}
local chasedBy: number?

local function playNote(guardian: Model, note: SoundConfig.Note, hearing: number)
	local part = guardian:FindFirstChildWhichIsA("BasePart", true)
	local camera = Workspace.CurrentCamera
	if not part or not camera or (camera.CFrame.Position - part.Position).Magnitude > hearing then
		return
	end
	local sound = Instance.new("Sound")
	sound.Name = "GuardianSound"
	sound.SoundId = note.id
	sound.SoundGroup = SoundMixer.groups.effects
	sound.Volume = note.volume
	sound.PlaybackSpeed = note.speed or 1
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = FULL_VOLUME_DISTANCE
	sound.RollOffMaxDistance = hearing
	sound.Parent = part
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	sound.TimePosition = note.skip or 0
	if note.seconds then
		task.delay(note.seconds, sound.Destroy, sound)
	end
end

local function playAll(guardian: Model, notes: { SoundConfig.Note }?, hearing: number)
	for _, note in notes or {} do
		if note.delay then
			task.delay(note.delay, playNote, guardian, note, hearing)
		else
			playNote(guardian, note, hearing)
		end
	end
end

local function watch(guardian: Model, config: SoundConfig.Guardian)
	local changes = 0
	local previous = guardian:GetAttribute("Mood")
	-- Repete até o guardião mudar de estado.
	local function repeatWhile(repeated: SoundConfig.Repeated?, hearing: number)
		if repeated then
			local mine = changes
			task.spawn(function()
				while mine == changes and guardian.Parent do
					playAll(guardian, repeated.notes, hearing)
					task.wait(repeated.everySeconds)
				end
			end)
		end
	end
	local function update()
		changes += 1
		local mood = guardian:GetAttribute("Mood")
		if mood == "asleep" then
			repeatWhile(config.asleep, HEARING.asleep)
		else
			for _, sound in guardian:GetDescendants() do
				if previous == "asleep" and sound.Name == "GuardianSound" then
					sound:Destroy() -- o ronco
				end
			end
			if previous == "asleep" then
				playAll(guardian, config.wake, HEARING.awake)
			end
			if mood == "chasing" then
				repeatWhile(config.run, HEARING.awake)
			end
		end
		previous = mood
	end
	guardian:GetAttributeChangedSignal("Mood"):Connect(update)
	guardian:GetAttributeChangedSignal("AttackedAt"):Connect(function()
		playAll(guardian, config.attack, HEARING.awake)
	end)
	guardian:GetAttributeChangedSignal("ThrewAt"):Connect(function()
		playAll(guardian, config.throw, HEARING.awake)
	end)
	update()
end

local function fade(regionId: number, volume: number, seconds: number): Tween
	if fades[regionId] then
		fades[regionId]:Cancel()
	end
	local tween = TweenService:Create(songs[regionId], TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Volume = volume })
	fades[regionId] = tween
	tween:Play()
	return tween
end

-- `regionId`: a região do guardião atrás deste jogador; nil quando nenhum está.
function GuardianSounds.setChase(regionId: number?)
	if regionId == chasedBy then
		return
	end
	local old = chasedBy
	chasedBy = regionId
	if old and songs[old] then
		stoppedAt[old] = os.clock()
		fade(old, 0, MUSIC.fadeOutSeconds).Completed:Once(function(state)
			if state == Enum.PlaybackState.Completed then
				songs[old]:Pause()
			end
		end)
	end
	local music = if regionId and SoundConfig.guardians[regionId] then SoundConfig.guardians[regionId].music else nil
	if regionId and music then
		local song = songs[regionId]
		if stoppedAt[regionId] and os.clock() - stoppedAt[regionId] <= MUSIC.resumeSeconds then
			if not song.IsPlaying then
				song:Resume()
			end
		else
			song.Volume = 0
			song:Play()
			song.TimePosition = music.from
		end
		fade(regionId, music.volume, MUSIC.fadeInSeconds)
	end
end

function GuardianSounds.start()
	for regionId, config in SoundConfig.guardians do
		if config.music then
			local song = Instance.new("Sound")
			song.Name = `ChaseMusic{regionId}`
			song.SoundId = config.music.id
			song.SoundGroup = SoundMixer.groups.music
			song.Looped = true
			song.Volume = 0
			song.Parent = SoundService
			songs[regionId] = song
		end
	end
	task.spawn(function()
		local folder = Workspace:WaitForChild("Guardians")
		local function add(guardian: Instance)
			local config = SoundConfig.guardians[guardian:GetAttribute("RegionId") :: number]
			if config then
				watch(guardian :: Model, config)
			end
		end
		folder.ChildAdded:Connect(add)
		for _, guardian in folder:GetChildren() do
			add(guardian)
		end
	end)
end

return GuardianSounds
