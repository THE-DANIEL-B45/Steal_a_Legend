--!strict
-- Arena quadrada do chefe, em blocos, longe do mapa. Existe o tempo todo; a Medusa só na luta.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local BossConfig = require(ReplicatedStorage.Shared.Config.BossConfig)

-- Z positivo: conta como zona segura, então a noite e o bastão não valem aqui.
local CENTER = Vector3.new(0, 0, 1000)
local WALL_HEIGHT = 30
local WALL_THICKNESS = 4

export type Arena = {
	model: Model,
	center: Vector3, -- no chão
	spawns: { CFrame }, -- 2 em cada borda, de frente para o centro
	hitboxes: Folder, -- corpo da Medusa: para os tiros e bloqueia a passagem
}

local function block(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

local Arena = {}

function Arena.create(): Arena
	local model = Instance.new("Model")
	model.Name = "BossArena"
	-- Todos já têm a arena carregada quando são teleportados.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local half = BossConfig.arenaHalf
	local stone, wall = Color3.fromRGB(150, 145, 160), Color3.fromRGB(80, 70, 100)
	block(model, "Floor", Vector3.new(half * 2, 4, half * 2), CENTER - Vector3.yAxis * 2, stone)

	local spawns: { CFrame } = {}
	for side = 0, 3 do
		local rotation = CFrame.new(CENTER) * CFrame.Angles(0, side * math.pi / 2, 0)
		local wallPart = block(
			model,
			"Wall",
			Vector3.new(half * 2 + WALL_THICKNESS * 2, WALL_HEIGHT, WALL_THICKNESS),
			Vector3.zero,
			wall
		)
		wallPart.CFrame = rotation * CFrame.new(0, WALL_HEIGHT / 2, half + WALL_THICKNESS / 2)
		for _, offset in { -BossConfig.spawnSideOffset, BossConfig.spawnSideOffset } do
			local position = (rotation * CFrame.new(offset, 0, half - BossConfig.spawnInset)).Position
			local pad = block(model, "Spawn", Vector3.new(8, 0.2, 8), position, Color3.fromRGB(90, 150, 220))
			pad.CanCollide = false
			-- Uma borda de cada vez, para os primeiros inscritos ficarem espalhados.
			local index = side + 1 + (if offset > 0 then 4 else 0)
			spawns[index] = CFrame.lookAt(position, CENTER)
		end
	end

	local hitboxes = Instance.new("Folder")
	hitboxes.Name = "Hitboxes"
	hitboxes.Parent = model
	model.Parent = Workspace
	return { model = model, center = CENTER, spawns = spawns, hitboxes = hitboxes }
end

local function hitbox(arena: Arena, size: Vector3, y: number)
	local part = block(arena.hitboxes, "Body", size, arena.center + Vector3.yAxis * y, Color3.new())
	part.Transparency = 1
	return part
end

-- Coloca a Medusa no centro.
function Arena.showBoss(arena: Arena, boss: Model)
	boss.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	boss:PivotTo(CFrame.new(arena.center))
	boss.Parent = arena.model
	local diameter, height = BossConfig.bossRadius * 2, BossConfig.bossHeight
	local coil = hitbox(arena, Vector3.new(height * 0.36, diameter, diameter), height * 0.18)
	coil.Shape = Enum.PartType.Cylinder
	coil.CFrame *= CFrame.Angles(0, 0, math.pi / 2) -- o cilindro do Roblox é deitado
	hitbox(arena, Vector3.new(20, height * 0.64, 14), height * 0.68)
end

function Arena.hideBoss(arena: Arena)
	arena.hitboxes:ClearAllChildren()
	local boss = arena.model:FindFirstChild("Boss")
	if boss then
		boss:Destroy()
	end
end

return Arena
