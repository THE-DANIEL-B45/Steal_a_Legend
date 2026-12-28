--!strict
-- O rasgo no céu da cena de entrada (Entrance). Funciona como uma janela para o paraíso (EntranceParadise), que fica atrás
-- dele: o céu do fundo é recortado, a cada quadro, na forma que o rasgo tem visto da câmera, e só aparece o que cabe nela.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EntranceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EntranceConfig"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local EntranceParadise = require(script.Parent:WaitForChild("EntranceParadise"))

local NEON = Enum.Material.Neon
local HIDDEN = CFrame.new(0, -500, 0)

export type Triangle = { first: WedgePart, second: WedgePart }
export type Rift = {
	frame: CFrame,
	set: (length: number, height: number) -> (), -- de 0 a 1: quanto a rachadura correu e quanto ela abriu
	look: (eye: Vector3) -> (), -- a câmera mudou de lugar
	storm: (amount: number) -> (), -- de 0 a 1: a nuvem de onde sai o braço de Zeus; vale no próximo `look`
	shatter: () -> (), -- solta os pedaços de céu
}

local EntranceRift = {}

local random = Random.new()

function EntranceRift.newTriangle(color: Color3, parent: Instance): Triangle
	local function wedge(): WedgePart
		local part = Instance.new("WedgePart")
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
		part.CastShadow = false
		part.Color = color
		part.Material = NEON
		part.CFrame = HIDDEN
		part.Parent = parent
		return part
	end
	return { first = wedge(), second = wedge() }
end

-- Dois calços formam qualquer triângulo.
function EntranceRift.setTriangle(triangle: Triangle, a: Vector3, b: Vector3, c: Vector3, thickness: number)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Cross(ac).Magnitude < 0.05 then
		if triangle.first.CFrame ~= HIDDEN then
			triangle.first.CFrame, triangle.second.CFrame = HIDDEN, HIDDEN
		end
		return
	end
	-- `a` fica no canto oposto ao maior lado.
	local abLength, acLength, bcLength = ab.Magnitude, ac.Magnitude, bc.Magnitude
	if abLength > acLength and abLength > bcLength then
		a, c = c, a
	elseif acLength > bcLength then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	triangle.first.Size = Vector3.new(thickness, height, math.abs(ab:Dot(back)))
	triangle.first.CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
	triangle.second.Size = Vector3.new(thickness, height, math.abs(ac:Dot(back)))
	triangle.second.CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
end

-- `eye`: de onde a câmera olha. `look`: outro rasgo no formato de EntranceConfig.rift; com `empty`, sem o paraíso dentro,
-- e `scale` engrossa a borda, as rachaduras e os pedaços.
function EntranceRift.create(center: Vector3, eye: Vector3, parent: Instance, look: any?): Rift
	local CONFIG: any = look or EntranceConfig.rift
	local scale: number = CONFIG.scale or 1
	local frame = CFrame.lookAlong(center, center - eye)
	local folder = Instance.new("Folder")
	folder.Name = "EntranceRift"

	-- Borda recortada: bicos para dentro e para fora, que se fecham nas pontas.
	local columns = CONFIG.columns
	local xs: { number }, tops: { number }, bottoms: { number } = {}, {}, {}
	for index = 0, columns do
		local along = index / columns
		local open = math.sin(along * math.pi) ^ 0.65 * CONFIG.height / 2
		local spike = if index % 2 == 0 then 1.08 else 0.82
		table.insert(xs, (along - 0.5) * CONFIG.width + (if index % columns == 0 then 0 else random:NextNumber(-1.6, 1.6) * scale))
		table.insert(tops, open * spike * random:NextNumber(0.92, 1.08))
		table.insert(bottoms, -open * (1.9 - spike) * random:NextNumber(0.92, 1.08))
	end
	local length, height = 0, 0
	local function edge(index: number, level: number): Vector3 -- nos eixos do rasgo
		-- `level`: 0 embaixo, 1 em cima. Mesmo quase fechada, a rachadura é torta.
		local x = xs[index] * length
		local crooked = (if index % 2 == 0 then 2.2 else -2.2) * scale * (1 - height) * (if index == 1 or index > columns then 0 else 1)
		local y = if level == 0 then bottoms[index] else tops[index]
		return Vector3.new(x, y * height + crooked + x * CONFIG.slope, 0)
	end
	-- De onde até onde o rasgo está aberto em `x`.
	local function range(x: number): (number, number)
		local along = (x / math.max(length, 0.01) / CONFIG.width + 0.5) * columns
		if along <= 0 or along >= columns then
			return 0, 0
		end
		local index = math.floor(along) + 1
		local part = along - index + 1
		local lift = x * CONFIG.slope
		return (bottoms[index] + (bottoms[index + 1] - bottoms[index]) * part) * height + lift,
			(tops[index] + (tops[index + 1] - tops[index]) * part) * height + lift
	end

	local bands = #CONFIG.sky
	local sky: { { Triangle } } = {}
	for _ = 1, columns do
		local triangles = {}
		for band = 1, bands do
			table.insert(triangles, EntranceRift.newTriangle(CONFIG.sky[band], folder))
			table.insert(triangles, EntranceRift.newTriangle(CONFIG.sky[band], folder))
		end
		table.insert(sky, triangles)
	end

	-- Linha de luz entre dois pontos, com um halo.
	local function newLine(): Part
		local part = EffectParts.new(CONFIG.rim, NEON, folder)
		part.CastShadow = false
		part.CFrame = HIDDEN
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Name, b.Name = "A", "B"
		a.Parent, b.Parent = part, part
		for index, spread in { 4, 8 } do
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = a, b
			beam.FaceCamera = true
			beam.Color = ColorSequence.new(CONFIG.glow)
			beam.LightEmission, beam.LightInfluence = 0.6, 0
			beam.Segments = 1
			beam.Width0, beam.Width1 = math.min(spread * scale, 10), math.min(spread * scale, 10)
			beam.Transparency = NumberSequence.new(0.45 + index * 0.17)
			beam.Parent = part
		end
		return part
	end
	local function setLine(part: Part, from: Vector3, to: Vector3, width: number)
		local size = (to - from).Magnitude
		if size < 0.05 then
			part.CFrame = HIDDEN
			return
		end
		part.Size = Vector3.new(width, width, size + width * 0.5)
		part.CFrame = CFrame.lookAt((from + to) / 2, to);
		(part :: any).A.Position = Vector3.zAxis * size / 2;
		(part :: any).B.Position = -Vector3.zAxis * size / 2
	end
	local rim: { Part } = {}
	for _ = 1, columns * 2 do
		table.insert(rim, newLine())
	end

	-- Rachaduras finas que saem dos bicos.
	local cracks: { { column: number, level: number, offsets: { Vector3 }, lines: { Part } } } = {}
	for index = 1, CONFIG.cracks do
		local level = index % 2
		local column = math.clamp(math.round(index / (CONFIG.cracks + 1) * columns) + 1, 2, columns)
		local direction = Vector3.new(xs[column] / CONFIG.width * 1.6 + random:NextNumber(-0.5, 0.5), if level == 1 then 1 else -1, 0).Unit
		local offsets, lines = { Vector3.zero }, {}
		for step = 1, 4 do
			local side = Vector3.new(-direction.Y, direction.X, 0) * random:NextNumber(-3, 3) * scale
			table.insert(offsets, direction * step * scale * random:NextNumber(3.4, 5.4) + side)
			local line = EffectParts.new(CONFIG.rim, NEON, folder)
			line.CastShadow = false
			line.CFrame = HIDDEN
			table.insert(lines, line)
		end
		table.insert(cracks, { column = column, level = level, offsets = offsets, lines = lines })
	end

	local scenery = if CONFIG.empty then {} else EntranceParadise.build(frame, folder)
	local eyeSpot = frame:PointToObjectSpace(eye)
	local storm = 0

	-- Quanto sobra em volta de um ponto até a borda do rasgo, vista da câmera e medida à distância dele.
	local function room(x: number, y: number, z: number): number
		local closer = eyeSpot.Z / (eyeSpot.Z - z)
		local bottom, top = range(eyeSpot.X + (x - eyeSpot.X) * closer)
		local seen = eyeSpot.Y + (y - eyeSpot.Y) * closer
		return math.min(top - seen, seen - bottom) / closer
	end
	local function drawInside()
		if eyeSpot.Z < 5 then
			return -- a câmera passou para o lado de lá
		end
		-- O céu do fundo, faixa por faixa.
		local farther = (eyeSpot.Z + CONFIG.depth) / eyeSpot.Z
		local function far(index: number, level: number): Vector3
			return eyeSpot + (edge(index, level) - eyeSpot) * farther
		end
		for column, triangles in sky do
			local lowA, highA = far(column, 0), far(column, 1)
			local lowB, highB = far(column + 1, 0), far(column + 1, 1)
			for band = 1, bands do
				local from, to = CONFIG.skyLevels[band - 1] or -math.huge, CONFIG.skyLevels[band] or math.huge
				local function at(low: Vector3, high: Vector3, y: number): Vector3
					return frame * Vector3.new(low.X, math.clamp(y, low.Y, math.max(high.Y, low.Y)), low.Z)
				end
				local a, b = at(lowA, highA, from), at(lowB, highB, from)
				local c, d = at(lowA, highA, to), at(lowB, highB, to)
				EntranceRift.setTriangle(triangles[band * 2 - 1], a, b, c, 0.3)
				EntranceRift.setTriangle(triangles[band * 2], b, d, c, 0.3)
			end
		end
		for _, item in scenery do
			local spot, half = item.spot, item.half
			local shown: number
			if item.size then
				local grown = item.size * (if item.storm then storm else 1)
				shown = math.min(grown, (room(spot.X, spot.Y, spot.Z) + 1) * 1.7)
				shown = if height > 0.1 and shown > 0.3 then shown else 0
			else
				shown = if height > 0.1
						and room(spot.X - half.X, spot.Y - half.Y, spot.Z) > 0
						and room(spot.X - half.X, spot.Y + half.Y, spot.Z) > 0
						and room(spot.X + half.X, spot.Y - half.Y, spot.Z) > 0
						and room(spot.X + half.X, spot.Y + half.Y, spot.Z) > 0
					then 1
					else 0
			end
			if item.shown and (shown > 0) == (item.shown > 0) and math.abs(shown - item.shown) < 0.15 then
				continue
			end
			item.shown = shown
			item.part.Transparency = if shown > 0 then 0 else 1
			if item.size and shown > 0 then
				item.part.Size = Vector3.one * shown
			end
		end
	end

	local function set(newLength: number, newHeight: number)
		length, height = newLength, newHeight
		for column = 1, columns do
			setLine(rim[column], frame * edge(column, 1), frame * edge(column + 1, 1), 0.7 * scale)
			setLine(rim[columns + column], frame * edge(column, 0), frame * edge(column + 1, 0), 0.7 * scale)
		end
		local grown = math.clamp(length * 1.3 - 0.3, 0, 1)
		for _, crack in cracks do
			local origin = frame * edge(crack.column, crack.level)
			for step, line in crack.lines do
				local from = origin + frame:VectorToWorldSpace(crack.offsets[step] * grown)
				local to = origin + frame:VectorToWorldSpace(crack.offsets[step + 1] * grown)
				local width = (0.5 - step * 0.09) * scale
				line.Size = Vector3.new(width, width, (to - from).Magnitude + 0.1)
				line.CFrame = if grown > 0 then CFrame.lookAt((from + to) / 2, to + Vector3.yAxis * 0.001) else HIDDEN
			end
		end
		drawInside()
	end
	set(0, 0)
	folder.Parent = parent

	local function shatter()
		local shards: { { part: WedgePart, position: Vector3, speed: Vector3, turn: Vector3 } } = {}
		for index = 1, CONFIG.shards do
			local part = Instance.new("WedgePart")
			part.Anchored = true
			part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
			part.CastShadow = false
			part.Material = NEON
			part.Color = if index % 4 == 0 then CONFIG.glow else CONFIG.sky[random:NextInteger(2, bands)]
			part.Size = Vector3.new(0.3, random:NextNumber(1.5, 5), random:NextNumber(1.5, 4)) * scale
			part.Parent = folder
			local x = random:NextNumber(-0.42, 0.42) * CONFIG.width
			table.insert(shards, {
				part = part,
				position = Vector3.new(x, x * CONFIG.slope + random:NextNumber(-3, 3), 1),
				speed = Vector3.new(x * 0.3, random:NextNumber(-10, 22), random:NextNumber(12, 34)) * scale,
				turn = Vector3.new(random:NextNumber(-5, 5), random:NextNumber(-5, 5), random:NextNumber(-5, 5)),
			})
		end
		local elapsed = 0
		local connection: RBXScriptConnection
		connection = RunService.RenderStepped:Connect(function(deltaTime)
			elapsed += deltaTime
			if elapsed > 2 or not folder.Parent then
				connection:Disconnect()
				for _, shard in shards do
					shard.part:Destroy()
				end
				return
			end
			for _, shard in shards do
				shard.speed -= Vector3.yAxis * 26 * scale * deltaTime
				shard.position += shard.speed * deltaTime
				local turn = shard.turn * elapsed
				shard.part.CFrame = frame * CFrame.new(shard.position) * CFrame.Angles(turn.X, turn.Y, turn.Z)
				shard.part.Transparency = math.clamp(elapsed / 2, 0, 1) ^ 2
			end
		end)
	end

	return {
		frame = frame,
		set = set,
		look = function(newEye)
			eyeSpot = frame:PointToObjectSpace(newEye)
			drawInside()
		end,
		storm = function(amount)
			storm = amount
		end,
		shatter = shatter,
	}
end

return EntranceRift
