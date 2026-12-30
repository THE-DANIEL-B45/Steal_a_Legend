--!strict
-- Cópia local de um ovo que se quebra de verdade: a casca vira placas soltas, cada uma com os enfeites e as
-- rachaduras que estavam nela. O ovo do servidor já sumiu quando a animação começa.
-- Medidas de um pedaço: a partir do pé do ovo, já no tamanho dele. Só visual.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggLookConfig = require(Shared:WaitForChild("Config"):WaitForChild("EggLookConfig"))
local EggOpenConfig = require(Shared.Config:WaitForChild("EggOpenConfig"))
local EggShape = require(Shared:WaitForChild("Eggs"):WaitForChild("EggShape"))
local SceneryConfig = require(Shared.Config:WaitForChild("SceneryConfig"))
local buildEgg = require(Shared.Eggs:WaitForChild("buildEgg"))

local COLUMNS = { 6, 8, 8, 6 } -- placas em cada fileira; uma fileira cobre duas camadas da casca
local THICKNESS = 0.3
local TAG = "Egg" -- client/World/EggAuras

type Piece = { part: BasePart, offset: CFrame }
type Flight = { at: CFrame, velocity: Vector3, turn: Vector3, age: number, gravity: number, seconds: number }
export type Chunk = {
	home: CFrame, -- lugar na casca, com -Z para fora
	pose: CFrame, -- lugar agora, enquanto não voa
	row: number, -- 1 = embaixo; a tampa é #COLUMNS + 1
	degrees: number,
	panels: { Piece },
	extras: { Piece }, -- enfeites e rachaduras
	flight: Flight?,
	gone: boolean,
}
export type Crack = { { part: BasePart, owner: Chunk, offset: CFrame, shown: boolean } }
export type Data = {
	model: Model,
	scale: number,
	height: number,
	getRest: () -> CFrame?, -- o slot muda de lugar quando o templo cresce
	rest: CFrame,
	body: CFrame, -- o ovo inteiro em relação ao slot
	swell: number, -- 1 = normal; maior afasta as placas do centro
	chunks: { Chunk },
	whole: { Piece }, -- a casca lisa e as faixas, até `split`
	riders: { Piece }, -- a peça principal e os efeitos do modificador
	core: Part?,
	coreSize: number,
	destroyed: boolean,
}

local EggCopy = {}
EggCopy.__index = EggCopy

local random = Random.new()

local function scaled(cframe: CFrame, scale: number): CFrame
	return cframe.Rotation + cframe.Position * scale
end

local function newPart(size: Vector3, color: Color3, parent: Instance?): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Size = size
	part.Color = color
	part.Parent = parent
	return part
end

local function nearest(chunks: { Chunk }, position: Vector3): Chunk
	local best, distance = chunks[1], math.huge
	for _, chunk in chunks do
		local away = (chunk.home.Position - position).Magnitude
		if away < distance then
			best, distance = chunk, away
		end
	end
	return best
end

function EggCopy.new(regionId: number, rarity: string, modifier: string, getRest: () -> CFrame?)
	local rest = getRest() or CFrame.identity
	local model, pieces = buildEgg(regionId, rarity, modifier)
	local scale = EggLookConfig.looks[rarity].heldSize * SceneryConfig.slotScale -- o do slot (TempleService)
	model:ScaleTo(scale)
	local self = {
		model = model,
		scale = scale,
		height = EggShape.height * scale,
		getRest = getRest,
		rest = rest,
		body = CFrame.identity,
		swell = 1,
		chunks = {},
		whole = {},
		riders = {},
		core = nil,
		coreSize = 1,
		destroyed = false,
	} :: Data

	-- As placas, ainda fora do mundo: por fora, têm o tamanho e as cores da casca.
	local function addChunk(row: number, degrees: number, home: CFrame, blocks: { { size: Vector3, at: CFrame, color: Color3 } })
		local chunk: Chunk = {
			home = scaled(home, scale),
			pose = scaled(home, scale),
			row = row,
			degrees = degrees,
			panels = {},
			extras = {},
			flight = nil,
			gone = false,
		}
		for _, block in blocks do
			local part = newPart(block.size * scale, block.color, nil)
			table.insert(chunk.panels, { part = part, offset = scaled(home:ToObjectSpace(block.at), scale) })
		end
		table.insert(self.chunks, chunk)
	end
	local function colorOf(layer: number): Color3
		return pieces[(layer - 1) * 3 + 1].part.Color
	end
	for row, count in COLUMNS do
		for column = 1, count do
			local degrees = (column - 1 + row % 2 * 0.5) * 360 / count
			local turn = CFrame.Angles(0, math.rad(degrees), 0)
			local blocks = {}
			local middle = 0
			for layer = row * 2 - 1, row * 2 do
				local radius = EggShape.widths[layer] * 0.52
				middle += radius / 2
				table.insert(blocks, {
					size = Vector3.new(2 * radius * math.tan(math.pi / count) * 1.02, EggShape.layer, THICKNESS),
					at = turn * CFrame.new(0, (layer - 0.5) * EggShape.layer, THICKNESS / 2 - radius),
					color = colorOf(layer),
				})
			end
			addChunk(row, degrees, turn * CFrame.new(0, (row * 2 - 1) * EggShape.layer, THICKNESS / 2 - middle), blocks)
		end
	end
	local top = #EggShape.widths
	local lid = CFrame.new(0, EggShape.height - EggShape.layer * 0.4, 0)
	addChunk(#COLUMNS + 1, 0, lid, {
		{ size = Vector3.new(EggShape.widths[top] * 0.6, EggShape.layer * 0.8, EggShape.widths[top] * 0.6), at = lid, color = colorOf(top) },
	})

	-- Cada enfeite fica na placa mais próxima. O que atravessa o ovo (as faixas) some junto com a casca lisa.
	local ofBody: { [Instance]: boolean } = {}
	for index, piece in pieces do
		local part = piece.part
		ofBody[part] = true
		local offset = part.CFrame
		local across = Vector2.new(offset.X, offset.Z).Magnitude < 0.35 * scale and math.max(part.Size.X, part.Size.Z) > 0.8 * scale
		if index <= EggShape.shellPieces or (across and offset.Y < self.height * 0.95) then
			table.insert(self.whole, { part = part, offset = offset })
		else
			local chunk = nearest(self.chunks, offset.Position)
			table.insert(chunk.extras, { part = part, offset = chunk.home:ToObjectSpace(offset) })
		end
	end
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and not ofBody[part] then
			table.insert(self.riders, { part = part, offset = part.CFrame })
		end
	end
	local copy = setmetatable(self, EggCopy)
	EggCopy.draw(copy, 0)
	model.Parent = Workspace:WaitForChild("TempleItems") -- lá, ModifierCycle também muda as cores dele
	return copy
end

-- Para que lado da casca a câmera olha, em graus de EggShape.on.
function EggCopy.getFace(self: Data): number
	local eye = (self.rest * self.body):PointToObjectSpace((Workspace.CurrentCamera :: Camera).CFrame.Position)
	return math.deg(math.atan2(-eye.X, -eye.Z))
end

function EggCopy.getCenter(self: Data): Vector3
	return (self.rest * self.body * CFrame.new(0, self.height / 2, 0)).Position
end

-- Um traço quebrado de `from` até `to` (X = graus, Y = altura de 0 a 1). Nada aparece até `grow`.
function EggCopy.addCrack(self: Data, from: Vector2, to: Vector2, steps: number, jitter: number, color: Color3, glow: boolean): Crack
	local crack: Crack = {}
	local width = EggOpenConfig.crackWidth
	local last: CFrame?
	for step = 0, steps do
		local progress = step / steps
		local spot = from:Lerp(to, progress)
		local side = if step % 2 == 0 then 1 else -1
		local sway = if step == 0 or step == steps then 0 else jitter * random:NextNumber(0.5, 1) * side
		local tall = math.abs(to.Y - from.Y) * 200 > math.abs(to.X - from.X) -- o desvio é de lado nas que sobem
		local degrees = spot.X + (if tall then sway else 0)
		local y = math.clamp(spot.Y + (if tall then 0 else sway / 130), 0.03, 0.97)
		local point = EggShape.on(y * EggShape.height, degrees, 0.07)
		if last then
			local start, finish = last.Position * self.scale, point.Position * self.scale
			local at = CFrame.lookAt((start + finish) / 2, finish, -point.LookVector)
			local size = Vector3.new(width * (1.25 - 0.7 * progress), 0.12, (finish - start).Magnitude + width * 0.6)
			local part = newPart(size, color, nil)
			if glow then
				part.Material = Enum.Material.Neon
			end
			local owner = nearest(self.chunks, at.Position)
			table.insert(crack, { part = part, owner = owner, offset = owner.home:ToObjectSpace(at), shown = false })
		end
		last = point
	end
	return crack
end

function EggCopy.grow(self: Data, crack: Crack, progress: number)
	for index, piece in crack do
		if not piece.shown and (index - 0.5) / #crack <= progress and not piece.owner.gone then
			piece.shown = true
			piece.part.Parent = self.model
			table.insert(piece.owner.extras, { part = piece.part, offset = piece.offset })
		end
	end
end

-- Troca a casca lisa pelas placas, com uma luz no meio.
function EggCopy.split(self: Data, core: Color3, glow: boolean)
	if self.core then
		return
	end
	for _, piece in self.whole do
		piece.part:Destroy()
	end
	table.clear(self.whole)
	for _, chunk in self.chunks do
		for _, piece in chunk.panels do
			piece.part.Parent = self.model
		end
	end
	local ball = newPart(Vector3.one, core, self.model)
	ball.Name = "Core"
	ball.Shape = Enum.PartType.Ball
	if glow then
		ball.Material = Enum.Material.Neon
	end
	self.core = ball
end

function EggCopy.setExtrasVisible(chunk: Chunk, visible: boolean)
	for _, list in { chunk.panels, chunk.extras } do
		for _, piece in list do
			piece.part.LocalTransparencyModifier = if visible then 0 else 1
		end
	end
end

-- Solta o pedaço: daqui em diante ele só cai.
function EggCopy.release(self: Data, chunk: Chunk, velocity: Vector3, seconds: number?, gravity: number?)
	if chunk.flight or chunk.gone then
		return
	end
	local turn = random:NextUnitVector() * EggOpenConfig.spin * random:NextNumber(0.5, 1.2)
	chunk.flight = {
		at = self.rest * self.body * chunk.pose,
		velocity = velocity,
		turn = turn,
		age = 0,
		gravity = gravity or EggOpenConfig.gravity,
		seconds = (seconds or EggOpenConfig.shardSeconds) * random:NextNumber(0.85, 1.1),
	}
end

-- Para fora, no mundo, a partir do centro do ovo.
function EggCopy.outward(self: Data, chunk: Chunk): Vector3
	local away = (self.rest * self.body):VectorToWorldSpace((chunk.home.Position - Vector3.yAxis * self.height / 2))
	return if away.Magnitude > 0.01 then away.Unit else Vector3.yAxis
end

-- Tudo o que ainda está inteiro voa: `side` e `up` em studs por segundo.
function EggCopy.burst(self: Data, side: number, up: number, seconds: number?, gravity: number?)
	for _, chunk in self.chunks do
		local out = EggCopy.outward(self, chunk)
		local flat = out * Vector3.new(1, 0.35, 1)
		EggCopy.release(
			self,
			chunk,
			flat * side * random:NextNumber(0.6, 1.15) + Vector3.yAxis * up * random:NextNumber(0.5, 1.1),
			seconds,
			gravity
		)
	end
	EggCopy.clearCenter(self)
end

-- Some com a aura e os efeitos do modificador.
function EggCopy.dropAura(self: Data)
	CollectionService:RemoveTag(self.model, TAG)
	for _, piece in self.riders do
		piece.part:Destroy()
	end
	table.clear(self.riders)
	local outline = self.model:FindFirstChildOfClass("Highlight")
	if outline then
		outline:Destroy()
	end
end

-- Some também com a luz do meio.
function EggCopy.clearCenter(self: Data)
	EggCopy.dropAura(self)
	if self.core then
		self.core.Parent = nil
	end
end

local function removeChunk(chunk: Chunk)
	chunk.gone = true
	for _, list in { chunk.panels, chunk.extras } do
		for _, piece in list do
			piece.part:Destroy()
		end
	end
end

local function fly(chunk: Chunk, flight: Flight, floor: number, dt: number): CFrame
	flight.age += dt
	flight.velocity -= Vector3.yAxis * flight.gravity * dt
	local at = flight.at.Position + flight.velocity * dt
	if at.Y < floor and flight.velocity.Y < 0 then
		at = Vector3.new(at.X, floor, at.Z)
		flight.velocity *= Vector3.new(0.6, -EggOpenConfig.bounce, 0.6)
		flight.turn *= 0.5
	end
	local turn = flight.turn * dt
	flight.at = CFrame.Angles(turn.X, turn.Y, turn.Z) * flight.at.Rotation + at
	local fade = (flight.age / flight.seconds - 1) / EggOpenConfig.shardFade + 1
	if fade > 0 then
		for _, list in { chunk.panels, chunk.extras } do
			for _, piece in list do
				piece.part.LocalTransparencyModifier = math.min(fade, 1)
			end
		end
	end
	return flight.at
end

-- Põe tudo no lugar. false quando não sobrou nenhum pedaço.
function EggCopy.draw(self: Data, dt: number): boolean
	if self.destroyed then
		return false
	end
	self.rest = self.getRest() or self.rest
	local base = self.rest * self.body
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	for _, list in { self.whole, self.riders } do
		for _, piece in list do
			table.insert(parts, piece.part)
			table.insert(frames, base * piece.offset)
		end
	end
	local alive = false
	local middle = Vector3.yAxis * self.height / 2
	for _, chunk in self.chunks do
		if chunk.gone then
			continue
		end
		local at: CFrame
		local flight = chunk.flight
		if flight then
			if flight.age >= flight.seconds then
				removeChunk(chunk)
				continue
			end
			at = fly(chunk, flight, self.rest.Y + 0.12, dt)
		else
			local pose = chunk.pose
			at = base * (pose.Rotation + middle + (pose.Position - middle) * self.swell)
		end
		alive = true
		for _, list in { chunk.panels, chunk.extras } do
			for _, piece in list do
				if piece.part.Parent then
					table.insert(parts, piece.part)
					table.insert(frames, at * piece.offset)
				end
			end
		end
	end
	local core = self.core
	if core and core.Parent then
		core.Size = Vector3.one * math.max(self.height * 0.56 * self.coreSize, 0.05)
		table.insert(parts, core)
		table.insert(frames, base * CFrame.new(middle))
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	return alive
end

function EggCopy.destroy(self: Data)
	if self.destroyed then
		return
	end
	self.destroyed = true
	for _, chunk in self.chunks do
		removeChunk(chunk) -- as placas podem estar fora do mundo
	end
	self.model:Destroy()
end

return EggCopy
