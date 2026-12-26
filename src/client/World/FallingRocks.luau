--!strict
-- Desenha as pedras do Ciclope: círculo vermelho no chão, queda e quebra. Os acertos são do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)

local config = GuardianConfig.rocks
local RED = Color3.fromRGB(255, 50, 40)
local ROCK = Color3.fromRGB(95, 70, 65)
local FALL_HEIGHT = 70
local SHARDS = 6
local SHARD_SECONDS = 0.7
local GRAVITY = 90
local rng = Random.new()

local FallingRocks = {}

local function newPart(color: Color3, material: Enum.Material, parent: Instance): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Color = color
	part.Material = material
	part.Parent = parent
	return part
end

type Shard = { part: Part, velocity: Vector3 }

local function shatter(spot: Vector3, parent: Instance): { Shard }
	local shards: { Shard } = {}
	for index = 1, SHARDS do
		local angle = 2 * math.pi * index / SHARDS + rng:NextNumber(-0.4, 0.4)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local part = newPart(ROCK, Enum.Material.Slate, parent)
		part.Size = Vector3.one * config.width * rng:NextNumber(0.25, 0.4)
		part.CFrame = CFrame.new(spot + out * config.width / 4 + Vector3.yAxis * config.height / 4)
			* CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
		table.insert(shards, { part = part, velocity = out * rng:NextNumber(10, 20) + Vector3.yAxis * rng:NextNumber(10, 25) })
	end
	return shards
end

function FallingRocks.show(landsAt: number, spots: { Vector3 })
	local folder = Instance.new("Folder")
	folder.Name = "FallingRocks"
	folder.Parent = Workspace

	local marks: { Part }, rocks: { Part } = {}, {}
	for index, spot in spots do
		local mark = newPart(RED, Enum.Material.Neon, folder)
		mark.Shape = Enum.PartType.Cylinder
		mark.Transparency = 0.4
		mark.CastShadow = false
		mark.Size = Vector3.new(0.2, config.width, config.width)
		mark.CFrame = CFrame.new(spot + Vector3.yAxis * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
		marks[index] = mark
		local rock = newPart(ROCK, Enum.Material.Slate, folder)
		rock.Size = Vector3.new(config.width, config.height, config.width) * Vector3.new(0.85, 1, 0.85)
		rocks[index] = rock
	end

	while Workspace:GetServerTimeNow() < landsAt do
		local progress = math.clamp(1 - (landsAt - Workspace:GetServerTimeNow()) / config.warningSeconds, 0, 1)
		local height = config.height / 2 + FALL_HEIGHT * (1 - progress ^ 2)
		for index, rock in rocks do
			rock.CFrame = CFrame.new(spots[index] + Vector3.yAxis * height) * CFrame.Angles(0, index, 0)
		end
		RunService.PreRender:Wait()
	end

	local shards: { Shard } = {}
	for index, spot in spots do
		marks[index]:Destroy()
		rocks[index]:Destroy()
		table.move(shatter(spot, folder), 1, SHARDS, #shards + 1, shards)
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
