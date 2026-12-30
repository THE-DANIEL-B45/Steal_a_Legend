-- Prévia de um lugar de client/Life no modo de edição, sem abrir o jogo. Cole no Studio (barra de comando ou
-- execute_luau em Edit) e troque PLACE. Nada disto é salvo; PLACE = "Limpar" apaga todas as prévias.
-- O relevo não é idêntico ao do jogo, porque o sorteio começa em cada prévia; as alturas se ajustam sozinhas.
local PLACE = "Forge" -- nome do módulo em client/Life/Places, "Limpar" ou "Mapa" (praça e templos, para Safe e Heavens)
local SECONDS = 8 -- quanto tempo de movimento simular antes de parar
local NIGHT = 0 -- 1 = noite (só o que o lugar muda; a luz do Studio não muda)

local RS = game:GetService("ReplicatedStorage")
local World = game:GetService("ServerScriptService").Server.World
local ClientLife = game:GetService("StarterPlayer").StarterPlayerScripts.Client.Life

if PLACE == "Limpar" then
	for _, item in workspace:GetChildren() do
		if item.Name:match("^Previa_") then
			item:Destroy()
		end
	end
	for _, item in RS:GetChildren() do
		if item.Name == "CliffTops" or item.Name == "SceneryModels" then
			item:Destroy() -- o jogo cria os dele em cada partida
		end
	end
	return "limpo"
end

if PLACE == "Mapa" then
	if workspace:FindFirstChild("Previa_Mapa") then
		return "já existe"
	end
	-- O Studio guarda em cache os módulos já carregados: as cópias leem uma Shared nova.
	local fresh = Instance.new("Folder")
	fresh.Name = "Previa"
	fresh.Archivable = false
	fresh.Parent = RS
	RS.Shared:Clone().Parent = fresh
	local copy = World:Clone()
	for _, container in { copy, fresh } do
		for _, item in container:GetDescendants() do
			if item:IsA("ModuleScript") then
				item.Source = item.Source:gsub("ReplicatedStorage%.Shared", "ReplicatedStorage.Previa.Shared")
			end
		end
	end
	require(copy.WorldService).init()
	fresh:Destroy()
	local map = workspace.Map
	map.Name = "Previa_Mapa"
	map.Archivable = false
	RS.CliffTops.Archivable = false
	for _, item in map:GetChildren() do
		if item.Name:match("^Region") or item.Name == "CliffEnd" then
			item:Destroy()
		end
	end
	return #map:GetDescendants()
end

local old = workspace:FindFirstChild("Previa_" .. PLACE)
if old then
	old:Destroy()
end
local root = Instance.new("Folder")
root.Name = "Previa_" .. PLACE
root.Archivable = false
root.Parent = workspace

local WorldConfig = require(RS.Shared.Config.WorldConfig:Clone())
local WIDTH, LENGTH = WorldConfig.corridorWidth, WorldConfig.regionLength
local Stretches = require(RS.Shared.Stretches)
local config = require(RS.Shared.Config.Places[PLACE]:Clone())
local life = ClientLife:Clone()
local Kit = require(life.Kit)
local origin, nearZ, farZ, always = require(life.Life).getPlace(PLACE)

local function box(name, size, position, color)
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.Size, part.Position, part.Color = name, true, size, position, color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = root
	return part
end

local theme = config.cliff
if theme and nearZ <= 0 then
	local folder = Instance.new("Folder")
	folder.Name = "World"
	World.Cliffs:Clone().Parent = folder
	World.Flora:Clone().Parent = folder
	local Cliffs = require(folder.Cliffs)
	box("Floor", Vector3.new(WIDTH, 2, LENGTH), Vector3.new(0, -1, nearZ - LENGTH / 2), theme.floor)
	local clear = {}
	for _, spot in theme.clear or {} do
		for stretch = 1, Stretches.count do
			if Stretches.has(stretch, theme.seam, spot.z) then
				local z = nearZ + spot.z + Stretches.getShift(stretch)
				table.insert(clear, { position = Vector3.new(spot.x, 0, z), radius = spot.radius, ledges = true })
			end
		end
	end
	for _, side in { -1, 1 } do
		local foot = Vector3.new(side * WIDTH / 2, 0, nearZ - LENGTH / 2)
		Cliffs.build(root, "Cliff", CFrame.lookAt(foot, foot - Vector3.xAxis * side), LENGTH, theme, clear)
	end
	Kit.readTops(Cliffs.encodeTops())
	-- Bonecos: guardião, ovos e um jogador, só para conferir o espaço.
	local region = -nearZ / LENGTH + 1
	local guardian = CFrame.new(WorldConfig.guardianSideOffset * (if region % 2 == 1 then -1 else 1), 0, nearZ - WorldConfig.guardianOffsetInRegion)
	box("Guardian", Vector3.new(20, 30, 16), guardian.Position + Vector3.yAxis * 15, Color3.fromRGB(150, 150, 150)).Transparency = 0.5
	for index = 0, 5 do
		local spot = guardian * CFrame.Angles(0, math.rad((index / 5 - 0.5) * WorldConfig.eggArcDegrees - math.sign(guardian.X) * WorldConfig.guardianTurnDegrees), 0) * CFrame.new(0, 0, WorldConfig.eggRadius)
		box("Nest", Vector3.new(5, 0.2, 5), spot.Position + Vector3.yAxis * 0.1, Color3.fromRGB(110, 80, 50))
		box("Egg", Vector3.new(3, 4, 3), spot.Position + Vector3.yAxis * 2, Color3.fromRGB(240, 240, 240)).Transparency = 0.5
	end
	box("Player", Vector3.new(4, 5, 1), Vector3.new(0, 2.5, nearZ - 20), Color3.fromRGB(60, 120, 255))
end

local startedAt = os.clock()
local kit = Kit.new(PLACE, root, origin, nearZ, farZ, always)
require(life.Places[PLACE]).build(kit, config)
local builtIn = os.clock() - startedAt
local moving = 0
for _, part in kit.folder:GetChildren() do
	moving += if part:IsA("BasePart") and part.Position.Y < -400 then 1 else 0
end

local middle = Vector3.new(0, 5, (nearZ + farZ) / 2)
local spent, steps = 0, SECONDS * 30
for step = 1, steps do
	local before = os.clock()
	kit:update(1 / 30, { time = 1000 + step / 30, night = NIGHT, player = middle, eye = middle }, -Vector3.zAxis)
	Kit.flush()
	spent += os.clock() - before
	if step % 60 == 0 then
		task.wait()
	end
end
local lights, emitters = 0, 0
for _, item in root:GetDescendants() do
	lights += if item:IsA("PointLight") then 1 else 0
	emitters += if item:IsA("ParticleEmitter") then 1 else 0
end
return {
	blocos = kit.partCount,
	parados = kit.partCount - moving,
	moveis = moving,
	luzes = lights,
	emissores = emitters,
	bichosEMovimentos = #kit.movers,
	segundosMontando = builtIn,
	milissegundosPorQuadro = if steps > 0 then spent / steps * 1000 else 0,
}
