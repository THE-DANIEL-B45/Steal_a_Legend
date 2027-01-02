--!strict
-- Pedras do Ciclope: ficam na mão dele durante o arremesso (GuardianView), voam em arco até os círculos vermelhos no chão
-- e quebram. Os acertos são do servidor. Há um Ciclope só, então há um punhado de pedras por vez na mão.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage.Shared.Config
local GuardianConfig = require(Config.GuardianConfig)
local SoundConfig = require(Config.SoundConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.rocks
local ROCK = Color3.fromRGB(95, 70, 65)
local EMBER = Color3.fromRGB(255, 130, 45)
local DUST = Color3.fromRGB(150, 120, 105)
local SIZE = Vector3.new(config.width, config.height, config.width) * Vector3.new(0.85, 1, 0.85)
-- Na mão elas são menores, para as quatro caberem; crescem no começo do voo.
local HELD_SCALE = 0.48
local GROWN_AT = 0.45 -- parte do voo
-- Lugar de cada uma no punhado, em studs.
local PILE = {
	CFrame.new(1.7, 0, 0.9) * CFrame.Angles(0.4, 0.9, 0.2),
	CFrame.new(-1.7, 0.2, 0.9) * CFrame.Angles(1.3, 0.3, 0.8),
	CFrame.new(0, 0.1, -1.8) * CFrame.Angles(0.2, 2.1, 1.1),
	CFrame.new(0, -2.3, 0) * CFrame.Angles(0.9, 1.4, 0.5),
}
local POP_SECONDS = 0.12 -- do chão para a mão
local ARC_SHARE, MIN_ARC, MAX_ARC = 0.07, 4, 12 -- altura do arco, em parte da distância e em studs: baixo, para a pedra não sair da tela
local FAR_HAND = 24 -- altura de onde saem quando o corpo dele não está na tela
local SHARDS = 6
local SHARD_SECONDS = 0.7
local GRAVITY = 90
local rng = Random.new()

local FallingRocks = {}

type Shard = { part: Part, velocity: Vector3 }

local held: { Part }? -- o punhado, da hora em que sai do chão até o arremesso
local grabbed = false
local grabbedAt = 0

local function dust(position: Vector3, size: number, count: number)
	local part = EffectParts.new(DUST, Enum.Material.SmoothPlastic, Workspace)
	part.Name = "RockDust"
	part.Transparency = 1
	part.Size = Vector3.one * 0.1
	part.Position = position
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = ColorSequence.new(DUST)
	emitter.LightInfluence = 1
	emitter.Size = NumberSequence.new(size * 0.35, size)
	emitter.Transparency = NumberSequence.new(0.3, 1)
	emitter.Lifetime = NumberRange.new(0.4, 0.8)
	emitter.Speed = NumberRange.new(size, size * 2)
	emitter.Drag = 3
	emitter.SpreadAngle = Vector2.new(80, 80)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.Parent = part
	emitter:Emit(count)
	Debris:AddItem(part, 1)
end

local function newRock(parent: Instance): Part
	local rock = EffectParts.new(ROCK, Enum.Material.Slate, parent)
	rock.Name = "Rock"
	return rock
end

-- Rastro de brasas: mostra de onde a pedra veio. Fino e curto, porque passa bem na frente da câmera.
local function addTrail(rock: Part)
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.yAxis * 1.1, Vector3.yAxis * -1.1
	top.Parent, bottom.Parent = rock, rock
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Color = ColorSequence.new(EMBER, DUST)
	trail.LightEmission = 0.4
	trail.Transparency = NumberSequence.new(0.35, 1)
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Lifetime = 0.25
	trail.FaceCamera = true
	trail.Parent = rock
end

local function shatter(spot: Vector3, parent: Instance): { Shard }
	local shards: { Shard } = {}
	for index = 1, SHARDS do
		local angle = 2 * math.pi * index / SHARDS + rng:NextNumber(-0.4, 0.4)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local part = EffectParts.new(ROCK, Enum.Material.Slate, parent)
		part.Size = Vector3.one * config.width * rng:NextNumber(0.25, 0.4)
		part.CFrame = CFrame.new(spot + out * config.width / 4 + Vector3.yAxis * config.height / 4)
			* CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
		table.insert(shards, { part = part, velocity = out * rng:NextNumber(10, 20) + Vector3.yAxis * rng:NextNumber(10, 25) })
	end
	return shards
end

-- Solta o que estiver na mão: o arremesso foi interrompido, ou acabou.
function FallingRocks.drop()
	grabbed = false
	for _, rock in held or {} do
		rock:Destroy()
	end
	held = nil
end

-- Um arremesso começou: a partir daqui, `hold` põe as pedras na mão.
function FallingRocks.grab()
	FallingRocks.drop()
	grabbed = true
end

-- A cada quadro, da hora em que a mão toca o chão até as pedras voarem. `palm`: o meio do punhado.
function FallingRocks.hold(palm: CFrame)
	if not grabbed then
		return -- já voaram
	end
	local rocks = held
	if not rocks then
		rocks = {}
		for index = 1, config.count do
			rocks[index] = newRock(Workspace)
		end
		held = rocks
		grabbedAt = os.clock()
		dust(Vector3.new(palm.X, 1, palm.Z), 6, 14)
	end
	local size = HELD_SCALE * math.clamp((os.clock() - grabbedAt) / POP_SECONDS, 0.3, 1)
	for index, rock in rocks :: { Part } do
		rock.Size = SIZE * size
		rock.CFrame = palm * PILE[(index - 1) % #PILE + 1]
	end
end

-- De onde cada pedra sai: da mão ou, com o corpo fora da tela, de cima do ponto que o servidor move.
local function takeStarts(): { CFrame }
	local starts: { CFrame } = {}
	for index, rock in held or {} do
		starts[index] = rock.CFrame
	end
	FallingRocks.drop()
	if #starts == 0 then
		local folder = Workspace:FindFirstChild("Guardians")
		for _, guardian in if folder then folder:GetChildren() else {} do
			if guardian:GetAttribute("RegionId") == config.regionId then
				local at = (guardian :: Model):GetPivot().Position
				starts[1] = CFrame.new(at.X, FAR_HAND, at.Z)
			end
		end
	end
	return starts
end

function FallingRocks.show(landsAt: number, spots: { Vector3 })
	local starts = takeStarts()
	local folder = Instance.new("Folder")
	folder.Name = "FallingRocks"
	folder.Parent = Workspace

	local leftAt = Workspace:GetServerTimeNow()
	local seconds = math.max(landsAt - leftAt, 0.05)
	local flights = {}
	for index, spot in spots do
		local goal = spot + Vector3.yAxis * config.height / 2
		local from = starts[(index - 1) % math.max(#starts, 1) + 1] or CFrame.new(goal + Vector3.yAxis * FAR_HAND)
		local rock = newRock(folder)
		addTrail(rock)
		flights[index] = {
			rock = rock,
			mark = EffectParts.warning(spot, config.width, folder),
			from = from,
			goal = goal,
			arc = math.clamp((goal - from.Position).Magnitude * ARC_SHARE, MIN_ARC, MAX_ARC),
			spin = Vector3.new(rng:NextNumber(-7, -4), rng:NextNumber(-2, 2), 0),
		}
	end

	while true do
		local now = Workspace:GetServerTimeNow()
		if now >= landsAt then
			break
		end
		local along = math.clamp((now - leftAt) / seconds, 0, 1)
		local size = HELD_SCALE + (1 - HELD_SCALE) * math.min(along / GROWN_AT, 1)
		for _, flight in flights do
			local position = flight.from.Position:Lerp(flight.goal, along) + Vector3.yAxis * flight.arc * 4 * along * (1 - along)
			local turned = flight.spin * (now - leftAt)
			flight.rock.Size = SIZE * size
			flight.rock.CFrame = CFrame.new(position) * CFrame.Angles(turned.X, turned.Y, 0) * flight.from.Rotation
		end
		RunService.PreRender:Wait()
	end

	local shards: { Shard } = {}
	for index, flight in flights do
		flight.mark:Destroy()
		flight.rock:Destroy()
		table.move(shatter(spots[index], folder), 1, SHARDS, #shards + 1, shards)
		dust(spots[index] + Vector3.yAxis, config.width, 10)
	end
	if spots[1] then
		EffectParts.worldSound(spots[1], SoundConfig.world.rockLand)
	end
	local elapsed = 0
	while elapsed < SHARD_SECONDS do
		local dt = RunService.PreRender:Wait()
		elapsed += dt
		for _, shard in shards do
			shard.velocity -= Vector3.yAxis * GRAVITY * dt
			shard.part.CFrame += shard.velocity * dt
			shard.part.Transparency = elapsed / SHARD_SECONDS
		end
	end
	folder:Destroy()
end

return FallingRocks
