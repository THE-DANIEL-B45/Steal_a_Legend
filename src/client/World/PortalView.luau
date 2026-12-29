--!strict
-- Desenha os portais da Esfinge: molduras de pedra egípcia em blocos, com um sol alado em cima e um redemoinho de
-- cubos dentro, azul ou vermelho. Sobem do chão e descem ao fechar. O servidor decide por onde o jogador passou.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.portals
local rgb = Color3.fromRGB
local STONES = { rgb(226, 188, 112), rgb(208, 166, 90), rgb(238, 204, 136) }
local DARK_STONE, GOLD = rgb(150, 108, 58), rgb(255, 196, 40)
-- Do fundo do redemoinho ao clarão.
local SAFE = { rgb(12, 34, 130), rgb(20, 84, 230), rgb(40, 150, 255), rgb(150, 225, 255) }
local WRONG = { rgb(84, 4, 22), rgb(170, 14, 32), rgb(240, 44, 44), rgb(255, 150, 90) }
local WING = { rgb(40, 190, 200), GOLD, rgb(215, 60, 50) }
local PILLAR = 1
local BLOCKS = 5 -- por coluna
local COLUMNS, ROWS = 5, 7 -- cubos do redemoinho
local CUBES = 7 -- soltos, em volta de cada portal
local MOVE_SECONDS = 0.35 -- para subir e para descer
local SWIRL_STEP = 0.09 -- segundos entre dois quadros do redemoinho
local DEPTH = config.height + 5

type Piece = { part: BasePart, home: CFrame }
type Cell = { part: BasePart, phase: number, palette: { Color3 } }
type Cube = { part: BasePart, spot: Vector3, phase: number, side: number, speed: number }

local PortalView = {}

local function build(folder: Instance, spot: Vector3, palette: { Color3 }, pieces: { Piece }, cells: { Cell }, cubes: { Cube })
	local function add(x: number, y: number, z: number, size: Vector3, color: Color3, neon: boolean?): Part
		local part = EffectParts.new(color, if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, folder)
		part.Size = size
		part.CastShadow = not neon
		table.insert(pieces, { part = part, home = CFrame.new(spot + Vector3.new(x, y, z)) })
		return part
	end
	local half = (config.width - PILLAR) / 2
	local step = config.height / BLOCKS
	for _, side in { -1, 1 } do
		-- Pé em degrau, blocos de tons e tamanhos alternados e uma faixa com a cor do portal.
		add(side * half, 0.45, 0, Vector3.new(PILLAR + 0.7, 0.9, 2.6), DARK_STONE)
		for block = 1, BLOCKS do
			local wide = if block % 2 == 0 then 0.24 else 0
			local size = Vector3.new(PILLAR + wide, step, 1.6 + wide)
			add(side * half, (block - 0.5) * step, 0, size, STONES[(block + (if side > 0 then 1 else 0)) % #STONES + 1])
		end
		add(side * half, step * 2, 0, Vector3.new(PILLAR + 0.4, 0.35, 2), GOLD)
		add(side * half, step * 4, 0, Vector3.new(PILLAR + 0.4, 0.35, 2), GOLD)
		add(side * half, step * 3, 0, Vector3.new(0.5, 1.1, 2.1), palette[3], true)
	end
	-- Travessa em degraus
	local top = config.height
	add(0, top + 0.45, 0, Vector3.new(config.width + 0.9, 0.9, 2), STONES[1])
	add(0, top + 1.05, 0, Vector3.new(config.width + 1.4, 0.3, 2.4), GOLD)
	add(0, top + 1.5, 0, Vector3.new(config.width - 1, 0.6, 1.8), STONES[2])
	-- Sol alado: o disco tem a cor do portal.
	local sun = top + 3
	add(0, sun, 0, Vector3.new(1.5, 2.3, 0.9), GOLD)
	add(0, sun, 0, Vector3.new(2.3, 1.5, 0.9), GOLD)
	add(0, sun, 0, Vector3.new(1.3, 1.3, 1.3), palette[3], true)
	for _, side in { -1, 1 } do
		for feather = 1, 3 do
			local length = 3.6 - feather * 0.8
			add(side * (1.1 + length / 2), sun + 0.55 - (feather - 1) * 0.5, 0, Vector3.new(length, 0.5, 0.6), WING[feather])
		end
		add(side * 3.75, sun + 0.95, 0, Vector3.new(0.6, 0.9, 0.6), WING[1])
	end
	-- Luz da cor do portal no chão, dos dois lados
	add(0, 0.12, 0, Vector3.new(config.width - 2 * PILLAR, 0.1, 5), palette[2], true).Transparency = 0.45

	local cellWidth = (config.width - 2 * PILLAR) / COLUMNS
	local cellHeight = config.height / ROWS
	for column = 1, COLUMNS do
		for row = 1, ROWS do
			local x, y = column - (COLUMNS + 1) / 2, row - (ROWS + 1) / 2
			local away = math.max(math.abs(x) * ROWS / COLUMNS, math.abs(y))
			local part = add(x * cellWidth, (row - 0.5) * cellHeight, 0, Vector3.new(cellWidth, cellHeight, 0.25 + away * 0.16), palette[2], true)
			part.Transparency = 0.2
			-- Uma espiral: a volta em torno do meio mais a distância até ele.
			table.insert(cells, { part = part, phase = away * 0.9 + math.atan2(y, x) / (2 * math.pi) * #palette, palette = palette })
		end
	end
	for index = 1, CUBES do
		local part = EffectParts.new(palette[2 + index % 3], Enum.Material.Neon, folder)
		part.CastShadow = false
		part.Size = Vector3.one * (0.3 + index % 3 * 0.16)
		table.insert(cubes, {
			part = part,
			spot = spot,
			phase = index / CUBES,
			side = if index % 2 == 0 then 1 else -1,
			speed = 0.3 + index % 4 * 0.07,
		})
	end
end

function PortalView.show(targetId: number, closesAt: number, spots: { Vector3 }, safeIndex: number)
	local folder = EffectParts.chaseFolder("Portals", targetId)
	local pieces: { Piece }, cells: { Cell }, cubes: { Cube } = {}, {}, {}
	for index, spot in spots do
		build(folder, spot, if index == safeIndex then SAFE else WRONG, pieces, cells, cubes)
	end
	local parts: { BasePart } = {}
	for _, piece in pieces do
		table.insert(parts, piece.part)
	end
	local cubeParts: { BasePart } = {}
	for _, cube in cubes do
		table.insert(cubeParts, cube.part)
	end

	local opensAt = Workspace:GetServerTimeNow()
	local standing, swirledAt = false, 0
	while folder.Parent and Workspace:GetServerTimeNow() < closesAt do
		local now = Workspace:GetServerTimeNow()
		local shown = math.clamp(math.min(now - opensAt, closesAt - now) / MOVE_SECONDS, 0, 1)
		if shown < 1 or not standing then
			local drop = Vector3.yAxis * DEPTH * (1 - shown) ^ 2
			local poses = table.create(#pieces)
			for index, piece in pieces do
				poses[index] = piece.home - drop
			end
			Workspace:BulkMoveTo(parts, poses, Enum.BulkMoveMode.FireCFrameChanged)
			standing = shown >= 1
		end
		if now - swirledAt >= SWIRL_STEP then
			swirledAt = now
			for _, cell in cells do
				cell.part.Color = cell.palette[math.floor(cell.phase - now * 3.2) % #cell.palette + 1]
			end
		end
		-- Os cubos sobem pela frente e por trás, girando.
		local cubePoses = table.create(#cubes)
		for index, cube in cubes do
			local rise = (cube.phase + now * cube.speed) % 1
			local x = math.sin((cube.phase + now * 0.12) * 2 * math.pi) * config.width * 0.42
			local y = rise * (config.height + 1) - DEPTH * (1 - shown)
			cubePoses[index] = CFrame.new(cube.spot + Vector3.new(x, y, cube.side * (1.6 + math.sin(rise * math.pi) * 0.8)))
				* CFrame.Angles(now * 2 + index, now * 1.4, 0)
		end
		Workspace:BulkMoveTo(cubeParts, cubePoses, Enum.BulkMoveMode.FireCFrameChanged)
		RunService.PreRender:Wait()
	end
	folder:Destroy()
end

return PortalView
