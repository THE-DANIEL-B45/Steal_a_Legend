--!strict
-- Jogo de ritmo da esteira: enquanto o jogador corre, os tênis caem e ele aperta na hora certa.
-- No modo automático nada cai, e o ganho é fixo. Um botão troca de modo e outro tira o jogador da esteira.
-- Esta tela julga o toque; o servidor guarda a barra de perfeição e confere o ritmo (SpeedService).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local RhythmConfig = require(Shared.Config:WaitForChild("RhythmConfig"))
local RhythmMath = require(Shared:WaitForChild("RhythmMath"))

local TreadmillRun = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("TreadmillRun"))
local GameSounds = require(script.Parent:WaitForChild("GameSounds"))
local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local RhythmView = require(script.Parent:WaitForChild("RhythmView"))

local HINTS = {
	[Enum.PreferredInput.KeyboardAndMouse] = "Press SPACE on the beat! Walk to leave",
	[Enum.PreferredInput.Gamepad] = "Press A on the beat! Walk to leave",
	[Enum.PreferredInput.Touch] = "Tap the screen on the beat! Walk to leave",
}
-- No automático, o pulo não é um toque: ele sai da esteira.
local AUTO_HINTS = {
	[Enum.PreferredInput.KeyboardAndMouse] = "Walk or press SPACE to leave",
	[Enum.PreferredInput.Gamepad] = "Walk or press A to leave",
	[Enum.PreferredInput.Touch] = "Walk or jump to leave",
}
local KEYS = {
	[Enum.KeyCode.F] = true,
	[Enum.KeyCode.ButtonX] = true,
}
-- Cada acerto toca a nota seguinte de uma melodia, em uma escala que não desafina.
local SCALE = { 1, 1.122, 1.26, 1.498, 1.682, 2 }
local MELODY = { 1, 3, 4, 5, 4, 3, 5, 6, 1, 3, 4, 6, 5, 4, 3, 2 }

type Note = { hitAt: number, fall: number, beaten: boolean, view: RhythmView.Note }

local Rhythm = {}

local playing = false
local auto = false -- vale até o jogador trocar de modo ou sair do jogo
local shown: RhythmView.Mode = "hidden"
local notes: { Note } = {} -- a primeira é a próxima a chegar
local lastHitAt = 0 -- a hora certa da última nota criada
local halfBeatAt: number? = nil
local meter = 0
local pending = 0 -- toques que o servidor ainda não respondeu
local reportedAt = 0
local combo = 0
local hits = 0 -- nesta corrida
local misses = 0 -- seguidos, sem apertar nada
local errors = 0 -- seguidos, apertando ou não
local bestLevel = 0

local function report(hit: RhythmMath.Hit)
	meter = RhythmMath.apply(meter, hit)
	reportedAt = os.clock()
	pending += 1
	task.spawn(function()
		local ok, result = pcall(function(): any
			return Remotes.func("HitBeat"):InvokeServer(hit)
		end)
		pending -= 1
		-- Vale a barra do servidor.
		if ok and pending == 0 and type(result) == "table" and type(result.meter) == "number" then
			meter = result.meter
		end
	end)
end

local function refreshHint()
	if auto then
		RhythmView.setHint(AUTO_HINTS[UserInputService.PreferredInput] or "Walk to leave")
		return
	end
	RhythmView.setHint(if hits < 6 then HINTS[UserInputService.PreferredInput] or "" else "Walk to leave")
end

-- Volume do som de cada erro seguido: depois destes, silêncio até o próximo acerto.
local MISS_VOLUMES = { 1, 0.5 }

local function miss(note: Note, text: string)
	table.remove(notes, table.find(notes, note))
	combo = 0
	errors += 1
	if misses >= RhythmConfig.quietMisses then
		RhythmView.clearCombo()
		RhythmView.suggestAuto(true) -- quem só quer treinar parado
	else
		RhythmView.miss(text)
		local volume = MISS_VOLUMES[errors]
		if volume then
			GameSounds.play("beatMiss", 0, volume)
		end
	end
	if meter > 0 then
		report("miss")
	end
	RhythmView.removeNote(note.view)
end

local function press()
	local note = notes[1]
	misses = 0
	RhythmView.suggestAuto(false)
	if not note then
		return
	end
	local offset = os.clock() - note.hitAt
	local hit = RhythmMath.judge(offset)
	if not hit then
		if offset < 0 and -offset <= RhythmConfig.earlySeconds then
			miss(note, "EARLY!")
		end
		return
	end
	table.remove(notes, 1)
	combo += 1
	errors = 0
	hits += 1
	report(hit)
	RhythmView.hit(note.view, hit == "perfect", combo)
	local tone = SCALE[MELODY[(combo - 1) % #MELODY + 1]]
	GameSounds.play("beatHit", tone - 1, if hit == "perfect" then 1 else 0.6)
	refreshHint()
end

local function setPlaying(value: boolean)
	playing = value
	for _, note in notes do
		RhythmView.removeNote(note.view)
	end
	table.clear(notes)
	halfBeatAt = nil
	combo, misses, errors = 0, 0, 0
	TreadmillRun.setOnJump(if value then press else nil)
	if value then
		lastHitAt = os.clock() + 0.3
		reportedAt = os.clock()
	end
end

local function toggleAuto()
	auto = not auto
	meter, hits, bestLevel = 0, 0, 0
	task.spawn(pcall, function()
		Remotes.func("SetTreadmillAuto"):InvokeServer(auto)
	end)
end

local function addNotes(now: number)
	local fall = RhythmMath.fallSeconds(meter)
	local hitAt = lastHitAt + RhythmMath.interval(meter)
	local first = lastHitAt - now < 0.4 and #notes == 0
	if first then
		hitAt = math.max(hitAt, now + fall) -- a primeira cai desde o alto
	end
	-- Sem o `first`, o arredondamento de (now + fall) - now pode passar de `fall` em todos os quadros, conforme
	-- o tempo em que o aparelho está ligado, e nenhum tênis cai.
	if first or hitAt - now <= fall then
		lastHitAt = hitAt
		table.insert(notes, { hitAt = hitAt, fall = fall, beaten = false, view = RhythmView.newNote() })
	end
end

local function moveNotes(now: number)
	for _, note in table.clone(notes) do
		RhythmView.moveNote(note.view, 1 - (note.hitAt - now) / note.fall)
		if now >= note.hitAt and not note.beaten then
			-- O bumbo marca o tempo, com um passo do corredor entre dois deles.
			note.beaten = true
			halfBeatAt = now + RhythmMath.interval(meter) / 2
			GameSounds.play("beat", 0, if misses >= RhythmConfig.quietMisses then 0.3 else 1)
		end
		if now > note.hitAt + RhythmConfig.goodSeconds then
			misses += 1
			miss(note, if misses > 1 then "OOPS!" else "LATE!")
		end
	end
	if halfBeatAt and now >= halfBeatAt then
		halfBeatAt = nil
		GameSounds.play("step", 0.5)
	end
end

local function update(deltaTime: number)
	local running = TreadmillRun.isRunning()
	if not running and (meter > 0 or hits > 0) then
		meter, hits, bestLevel = 0, 0, 0
	end
	-- Com uma janela ou uma cena aberta, a barra de itens some, e o jogo de ritmo espera junto.
	local visible = running and Hotbar.isVisible()
	local wanted = visible and not auto
	if wanted ~= playing then
		setPlaying(wanted)
	end
	local mode: RhythmView.Mode = if not visible then "hidden" elseif auto then "auto" else "game"
	if mode ~= shown then
		shown = mode
		RhythmView.setMode(mode)
		refreshHint()
	end
	local now = os.clock()
	if now - reportedAt > RhythmConfig.silenceSeconds then
		meter = math.max(0, meter - RhythmConfig.drainPerSecond * deltaTime) -- como no servidor
	end
	local level = RhythmMath.level(meter)
	TreadmillRun.setPace(1 + level * 0.14)
	if not playing then
		return
	end
	addNotes(now)
	moveNotes(now)
	RhythmView.setMeter(meter, level, deltaTime)
	if level > bestLevel then
		RhythmView.levelUp(level)
		GameSounds.play(if level == #RhythmConfig.levels then "rhythmDivine" else "rhythmLevel", (level - 1) / 4)
	end
	-- Depois de cair dois níveis, subir de novo volta a ser festejado.
	bestLevel = math.clamp(bestLevel, level, level + 1)
end

-- O jogador está no jogo de ritmo? O clique dele é um toque, não um golpe de bastão.
function Rhythm.isPlaying(): boolean
	return playing
end

function Rhythm.start()
	RhythmView.start(toggleAuto, TreadmillRun.leave)
	RunService.RenderStepped:Connect(update)
	-- O pulo (espaço, A ou o botão do celular) chega por TreadmillRun.
	UserInputService.InputBegan:Connect(function(input, processed)
		local kind = input.UserInputType
		if
			playing
			and not processed
			and (KEYS[input.KeyCode] or kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch)
		then
			press()
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refreshHint)
end

return Rhythm
