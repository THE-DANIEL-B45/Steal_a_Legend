--!strict
-- Abertura da Fúria dos Deuses (EventScene): o céu se rasga sobre o corredor, muito maior que na cena de entrada e sem
-- nada dentro. Zeus rosna, só a mão dele aparece e lança raios; o último derruba o paredão.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local EventSceneConfig = require(Config:WaitForChild("EventSceneConfig"))
local SoundConfig = require(Config:WaitForChild("SoundConfig"))

local UI = script.Parent.Parent:WaitForChild("UI")
local Ambience = require(script.Parent:WaitForChild("Ambience"))
local Cinema = require(script.Parent:WaitForChild("Cinema"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local EntranceRift = require(script.Parent:WaitForChild("EntranceRift"))
local GameSounds = require(UI:WaitForChild("GameSounds"))
local Sky = require(script.Parent:WaitForChild("Sky"))
local SoundMixer = require(UI:WaitForChild("SoundMixer"))
local ZeusHand = require(script.Parent:WaitForChild("ZeusHand"))

local CONFIG = EventSceneConfig.fury
local HAND = CONFIG.hand
local NEON = Enum.Material.Neon
local STEPS = 9 -- trechos de um raio
local WALL = Vector3.new(0, 16, -2)

local FuryScene = {}

local random = Random.new()

local function addSegment(from: Vector3, to: Vector3, width: number, parent: Instance)
	local part = EffectParts.new(CONFIG.boltCore, NEON, parent)
	part.CastShadow = false
	part.Size = Vector3.new(width, width, (to - from).Magnitude + width * 0.5)
	part.CFrame = CFrame.lookAt((from + to) / 2, to)
	local start, finish = Instance.new("Attachment"), Instance.new("Attachment")
	start.Position, finish.Position = Vector3.zAxis * part.Size.Z / 2, -Vector3.zAxis * part.Size.Z / 2
	start.Parent, finish.Parent = part, part
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = start, finish
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Width0, beam.Width1 = math.min(width * 4, 10), math.min(width * 4, 10)
	beam.Color = ColorSequence.new(CONFIG.boltGlow)
	beam.LightEmission, beam.LightInfluence = 1, 0
	beam.Transparency = NumberSequence.new(0.5)
	beam.Parent = part
end

-- Leve de propósito: vários caem ao mesmo tempo, também no celular.
local function strike(from: Vector3, to: Vector3, width: number, parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "EventBolt"
	folder.Parent = parent
	local sway = (to - from).Magnitude * 0.05
	local last = from
	for index = 1, STEPS do
		local point = from:Lerp(to, index / STEPS)
		if index < STEPS then
			point += Vector3.new(random:NextNumber(-sway, sway), random:NextNumber(-sway, sway) * 0.4, random:NextNumber(-sway, sway))
		end
		addSegment(last, point, width * (1.1 - 0.4 * index / STEPS), folder)
		if index == 3 or index == 6 then
			local side = Vector3.new(random:NextNumber(-1, 1), -0.8, 0) * sway * 2.4
			addSegment(point, point + side, width * 0.45, folder)
			addSegment(point + side, point + side * 1.7 - Vector3.yAxis * sway, width * 0.3, folder)
		end
		last = point
	end
	Debris:AddItem(folder, CONFIG.boltSeconds)
end

local function groundPoint(): Vector3
	return Vector3.new(random:NextNumber(-1, 1) * CONFIG.halfWidth, 0, -random:NextNumber(CONFIG.depths[1], CONFIG.depths[2]))
end

function FuryScene.create(folder: Instance): Cinema.Act
	local eye = EventSceneConfig.eye
	local rift = EntranceRift.create(CONFIG.rift.center, eye, folder, CONFIG.rift)
	local hand = ZeusHand.create(rift.frame, folder, HAND.scale)
	local bolt = ZeusHand.createBolt(folder)
	local away = CFrame.new(0, -500, 0)
	bolt.set(away, 1)
	local cue = Cinema.newCues()
	local toWall = CFrame.new(eye) * CFrame.Angles(math.rad(CONFIG.wallPitch), 0, 0)
	local toSky = CFrame.new(eye) * CFrame.Angles(math.rad(CONFIG.skyPitch), 0, 0)
	local music = Instance.new("Sound")
	music.Name = "EventHarp"
	music.SoundId = SoundConfig.entranceMusic.id
	music.SoundGroup = SoundMixer.groups.music
	music.Volume = SoundConfig.entranceMusic.volume
	music.Parent = SoundService
	folder.Destroying:Once(function()
		music:Destroy()
	end)
	Ambience.setQuiet(true) -- a harpa fica sozinha

	local shake = 0
	local lastNow = 0
	local nextStrike = CONFIG.opens[2]
	local released = CFrame.identity -- de onde saiu o último raio
	local targets: { Vector3 } = {}
	for index in CONFIG.throws do
		table.insert(targets, if index == #CONFIG.throws then WALL else groundPoint())
	end

	local function looseStrike()
		local from = rift.frame * Vector3.new(random:NextNumber(-0.36, 0.36) * CONFIG.rift.width, random:NextNumber(-30, 10), -4)
		strike(from, groundPoint(), CONFIG.boltWidth * random:NextNumber(0.6, 1), folder)
		GameSounds.play("eventBolt", random:NextNumber(), random:NextNumber(0.5, 1))
	end

	local function setHand(now: number)
		local throws = CONFIG.throws
		if now < CONFIG.reaches[1] then
			return
		end
		if now < CONFIG.reaches[2] then
			local held = hand.set(HAND.hidden, HAND.raise, Cinema.progress(now, CONFIG.reaches), Vector3.zero, 1)
			bolt.set(held, HAND.scale * math.max(Cinema.progress(now, { CONFIG.reaches[1] + 0.4, CONFIG.reaches[2] }), 0.02))
			return
		end
		for index, at in throws do
			if now < at then
				-- Ergue o braço de novo, espera tremendo de raiva e lança.
				local before = throws[index - 1]
				if now >= at - CONFIG.throwSeconds then
					local thrown = ((now - at) / CONFIG.throwSeconds + 1) ^ 2
					released = hand.set(HAND.raise, HAND.throw, thrown, Vector3.zero, 1 - math.clamp(thrown * 3 - 2, 0, 1))
				elseif before and now < before + CONFIG.flightSeconds then
					hand.set(HAND.throw, HAND.throw, 0, Vector3.zero, 0)
					return -- o raio ainda está no ar
				else
					local rise = if before
						then Cinema.progress(now, { before + CONFIG.flightSeconds, before + CONFIG.flightSeconds + CONFIG.raiseSeconds })
						else 1
					local tremble = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), 0) * 0.9 * rise
					released = hand.set(HAND.throw, HAND.raise, rise, tremble, rise)
					bolt.set(released, HAND.scale * math.max(rise, 0.02))
					return
				end
				bolt.set(released, HAND.scale)
				return
			end
		end
		hand.set(HAND.throw, HAND.throw, 0, Vector3.zero, 0)
	end

	-- Os raios lançados voam da mão até o alvo e explodem em uma rajada.
	local function flyBolts(now: number)
		for index, at in CONFIG.throws do
			local flown = (now - at) / CONFIG.flightSeconds
			if flown < 0 then
				continue
			end
			cue(now, at, `throw{index}`, function()
				GameSounds.play("entranceThrow")
			end)
			if flown < 1 then
				local target = targets[index]
				local fall = (target - released.Position).Unit
				local upright = CFrame.fromMatrix(Vector3.zero, fall:Cross(Vector3.zAxis).Unit, -fall)
				bolt.set(
					released.Rotation:Lerp(upright, math.min(flown * 3, 1)) + released.Position:Lerp(target, flown),
					HAND.scale * (1 - flown * 0.5)
				)
			end
			cue(now, at + CONFIG.flightSeconds, `land{index}`, function()
				bolt.set(away, 1)
				shake = 0.9
				GameSounds.play("entranceStrike")
				strike(released.Position, targets[index], CONFIG.boltWidth * 1.8, folder)
				EffectParts.burst(targets[index] + Vector3.yAxis * 4, CONFIG.boltGlow, 40, 46)
				for _ = 1, CONFIG.volley do
					task.delay(random:NextNumber(0.02, 0.4), function()
						if folder.Parent then
							looseStrike()
						end
					end)
				end
			end)
		end
	end

	return {
		endColor = Color3.fromRGB(225, 238, 255),
		update = function(now, length)
			shake = math.max(shake - (now - lastNow) * math.max(shake, 0.25) * 1.6, 0)
			lastNow = now
			Sky.setScene(EventSceneConfig.lights.fury, math.clamp(now / CONFIG.darkSeconds, 0, 1))
			cue(now, 0, "rumble", function()
				GameSounds.play("entranceRumble")
			end)
			cue(now, CONFIG.cracks[1], "crack", function()
				GameSounds.play("entranceCrack")
			end)
			cue(now, CONFIG.opens[1], "open", function()
				GameSounds.play("entranceOpen")
				music:Play()
				music.TimePosition = SoundConfig.entranceMusic.from or 0
				rift.shatter()
				shake = 0.6
			end)
			if now < CONFIG.opens[1] then
				if now >= CONFIG.cracks[1] then
					rift.set(Cinema.progress(now, CONFIG.cracks), 0.03)
				end
			else
				cue(now, CONFIG.opens[2], "opened", function()
					rift.set(1, 1)
				end)
				if now < CONFIG.opens[2] then
					rift.set(1, 0.03 + 0.97 * Cinema.progress(now, CONFIG.opens))
				end
			end
			cue(now, CONFIG.anger, "anger", function()
				TweenService:Create(music, TweenInfo.new(0.4), { Volume = 0 }):Play()
				GameSounds.play("entranceAnger")
				Ambience.setEvent("fury")
				Ambience.setQuiet(false)
				shake = 0.7
			end)
			if now >= nextStrike and now < length then
				local every = if now >= CONFIG.anger then CONFIG.angryEvery else CONFIG.calmEvery
				nextStrike = now + every * random:NextNumber(0.6, 1.4)
				looseStrike()
			end
			setHand(now)
			flyBolts(now)

			local up = Cinema.progress(now, CONFIG.looksUp)
			local closer = Cinema.progress(now, { CONFIG.opens[2], CONFIG.throws[#CONFIG.throws] - 0.4 })
			local back = Cinema.progress(now, { length - 0.25, length + 0.2 }) -- mostra o paredão caindo
			local view = toWall:Lerp(toSky, up * (1 - back))
			local fieldOfView = CONFIG.fieldOfView + (CONFIG.closeFieldOfView - CONFIG.fieldOfView) * closer * (1 - back)
			return view, fieldOfView, shake
		end,
	}
end

return FuryScene
