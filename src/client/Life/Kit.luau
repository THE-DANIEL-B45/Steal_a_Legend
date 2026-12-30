--!strict
-- Ferramentas para encher um lugar de vida: enfeites parados, bichos com juntas, luzes e partículas.
-- Só visual e só no cliente: nada colide, nada atrapalha cliques nem a câmera.
--
-- A frente de todo desenho é Z negativo. Posições: `kit:at(x, y, z)` parte do começo do lugar; numa região,
-- z vai de 0 (entrada) a -144 (fundo) e x, de -84 a 84. Os enfeites que se repetem vão até -90 (`stretches`).
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local CliffConfig = require(Config:WaitForChild("CliffConfig"))
local LifeConfig = require(Config:WaitForChild("LifeConfig"))
local Stretches = require(ReplicatedStorage.Shared:WaitForChild("Stretches"))
local WorldConfig = require(Config:WaitForChild("WorldConfig"))

local HIDDEN = CFrame.new(0, -500, 0)
local ARENA_Z = 500

export type Shape = "Block" | "Wedge" | "Corner" | "Ball" | "Cylinder" -- o cilindro tem o eixo em X
export type Extra = {
	shape: Shape?,
	turn: Vector3?, -- graus
	neon: boolean?,
	alpha: number?, -- transparência
	joint: string?, -- a peça gira com esta junta
	shadow: boolean?,
}
export type Piece = { size: Vector3, at: CFrame, color: Color3, extra: Extra }
export type Joint = { pivot: Vector3, parent: string? }
export type Design = { pieces: { Piece }, joints: { [string]: Joint }? }
export type Context = {
	time: number,
	night: number, -- de 0 (dia) a 1 (noite)
	player: Vector3, -- posição do jogador
	eye: Vector3,
}
export type Step = (dt: number, context: Context) -> ()
export type Rig = {
	cframe: CFrame, -- onde está agora
	pose: (cframe: CFrame, joints: { [string]: CFrame }?) -> (),
	hide: () -> (),
	parts: { BasePart },
}
type Mover = { rig: Rig?, step: Step, far: boolean, waited: number, off: boolean }
type Emitter = { emitter: ParticleEmitter, when: string?, rate: number }
-- Um bicho, ou um grupo que só funciona junto. `rank`: aparece quando a parte dos bichos pedida passa disto.
type Animal = { rank: number, rigs: { Rig }, movers: { Mover }, sleepers: { () -> () }, on: boolean }
type Herd = { rigs: { Rig }, movers: { Mover }, sleepers: { () -> () } }
type Lamp = { light: PointLight, brightness: number, night: boolean }
type Glow = { parts: { BasePart }, day: Color3, night: Color3 }
type Column = { inverse: CFrame, width: number, depth: number, top: number }

local Kit = {}
Kit.__index = Kit
Kit.half = WorldConfig.corridorWidth / 2 -- do meio do corredor à parede
Kit.length = WorldConfig.regionLength
Kit.plazaHalf = WorldConfig.plazaWidth / 2 -- do meio da praça às paredes dos lados
Kit.plazaDepth = WorldConfig.plazaDepth

local columns: { Column }?
local movedParts: { BasePart } = {}
local movedFrames: { CFrame } = {}
local sliceStart = 0
local GOLDEN = 0.618034 -- espalha os `rank` por igual: em qualquer nível sobram bichos de todas as espécies
local quality = { animals = 1, particles = 1, details = true } -- client/World/Quality
local slowest = 0 -- intervalo mínimo entre as poses, quando o aparelho está lento

type Fields = {
	name: string,
	origin: CFrame,
	random: Random, -- sorteios do lugar: iguais em todos os clientes
	folder: Folder,
	detail: Folder,
	nearZ: number, -- a parte do mapa que o lugar ocupa
	farZ: number,
	always: boolean,
	movers: { Mover },
	emitters: { Emitter },
	lamps: { Lamp },
	glows: { Glow },
	sleepers: { () -> () },
	animalList: { Animal },
	herd: Herd?, -- o que está sendo montado agora por `animals`
	active: boolean,
	detailed: boolean,
	wasNight: boolean?,
	partCount: number,
}
export type Kit = typeof(setmetatable({} :: Fields, Kit))

-- `origin`: começo do lugar. `always` é para o céu: nunca desliga.
function Kit.new(name: string, parent: Instance, origin: CFrame, nearZ: number, farZ: number, always: boolean): Kit
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	local detail = Instance.new("Folder")
	detail.Name = "Detail"
	detail.Parent = folder
	local seed = 0
	for index = 1, #name do
		seed = seed * 31 + string.byte(name, index)
	end
	return setmetatable({
		name = name,
		origin = origin,
		random = Random.new(seed % 1_000_000),
		folder = folder,
		detail = detail,
		nearZ = nearZ,
		farZ = farZ,
		always = always,
		movers = {},
		emitters = {},
		lamps = {},
		glows = {},
		sleepers = {},
		animalList = {},
		active = true,
		detailed = true,
		partCount = 0,
	} :: Fields, Kit)
end

-- Chama `build` para cada trecho da região (shared/Stretches), com o config só dos enfeites dele e um kit em que z
-- começa no trecho. Tudo o que é montado nele fica neste kit.
function Kit.stretches(self: Kit, config: any, build: (kit: Kit, config: any, stretch: number) -> ())
	for stretch = 1, Stretches.count do
		local part = setmetatable({
			origin = self.origin * CFrame.new(0, 0, Stretches.getShift(stretch)),
		}, { __index = self, __newindex = self })
		build(part :: any, Stretches.pick(config, stretch), stretch)
	end
end

-- Uma peça: tamanho, centro, cor e o resto. Com `scale` em build e rig, tudo cresce junto.
function Kit.piece(sx: number, sy: number, sz: number, x: number, y: number, z: number, color: Color3, extra: Extra?): Piece
	local options: Extra = extra or {}
	local turn = options.turn or Vector3.zero
	return {
		size = Vector3.new(sx, sy, sz),
		at = CFrame.new(x, y, z) * CFrame.Angles(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z)),
		color = color,
		extra = options,
	}
end

-- A montagem é dividida entre os quadros.
local function breathe()
	if os.clock() - sliceStart > LifeConfig.buildSeconds then
		task.wait()
		sliceStart = os.clock()
	end
end

local function createPart(piece: Piece, scale: number, parent: Instance): BasePart
	local extra = piece.extra
	local part: BasePart
	if extra.shape == "Wedge" then
		part = Instance.new("WedgePart")
	elseif extra.shape == "Corner" then
		part = Instance.new("CornerWedgePart")
	else
		local block = Instance.new("Part")
		block.Shape = if extra.shape == "Ball"
			then Enum.PartType.Ball
			elseif extra.shape == "Cylinder" then Enum.PartType.Cylinder
			else Enum.PartType.Block
		part = block
	end
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Size = piece.size * scale
	part.Color = piece.color
	part.Material = if extra.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Transparency = extra.alpha or 0
	local size = part.Size
	part.CastShadow = if extra.shadow ~= nil
		then extra.shadow
		else not extra.neon and math.max(size.X, size.Y, size.Z) > LifeConfig.shadowSize
	part.Parent = parent
	return part
end

local function scaled(at: CFrame, scale: number): CFrame
	return at.Rotation + at.Position * scale
end

-- Ponto do lugar, virado para a entrada quando `turn` (graus) é 180 e para o fundo quando é 0.
function Kit.at(self: Kit, x: number, y: number, z: number, turn: number?): CFrame
	return self.origin * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn or 0), 0)
end

-- Número sorteado entre os dois.
function Kit.between(self: Kit, low: number, high: number): number
	return self.random:NextNumber(low, high)
end

function Kit.pick<T>(self: Kit, list: { T }): T
	return list[self.random:NextInteger(1, #list)]
end

-- Alturas dos degraus, como World/Cliffs as escreve.
function Kit.readTops(text: string): { Column }
	local list: { Column } = {}
	for _, item in HttpService:JSONDecode(text) :: { { number } } do
		table.insert(list, {
			inverse = (CFrame.new(item[1], 0, item[2]) * CFrame.Angles(0, item[3], 0)):Inverse(),
			width = item[4],
			depth = item[5],
			top = item[6],
		})
	end
	columns = list
	return list
end

local function loadColumns(): { Column }
	return columns or Kit.readTops((ReplicatedStorage:WaitForChild("CliffTops") :: StringValue).Value)
end

-- Altura do chão ou do degrau do penhasco no ponto (x, z) do lugar.
function Kit.ground(self: Kit, x: number, z: number): number
	local position = (self.origin * CFrame.new(x, 0, z)).Position
	local flat = Vector3.new(position.X, 0, position.Z)
	local top = 0
	for _, column in loadColumns() do
		if column.top > top then
			local spot = column.inverse * flat
			if math.abs(spot.X) <= column.width / 2 and math.abs(spot.Z) <= column.depth / 2 then
				top = column.top
			end
		end
	end
	return top
end

-- Em cima do degrau (1 a 3) da parede de uma região. `side`: -1 esquerda, 1 direita. Virado para o corredor.
-- `inset` é a distância da beira do degrau; o fundo útil é de uns 6, 7 e 11 studs.
-- `width`: usa o ponto mais baixo desta largura, para um enfeite grande não ficar com uma ponta no ar.
function Kit.ledge(self: Kit, side: number, tier: number, z: number, inset: number?, width: number?): CFrame
	local x = side * (WorldConfig.corridorWidth / 2 + CliffConfig.tiers[tier].setback + (inset or 3.5))
	local y = self:ground(x, z)
	if width then
		y = math.min(y, self:ground(x, z - width / 2), self:ground(x, z + width / 2))
	end
	return self:at(x, y, z, side * 90)
end

-- Monta um enfeite parado. `detail`: enfeite pequeno, que some de longe.
function Kit.build(self: Kit, pieces: { Piece }, cframe: CFrame, scale: number?, detail: boolean?): { BasePart }
	breathe()
	local size = scale or 1
	local parts = {}
	for _, piece in pieces do
		local part = createPart(piece, size, if detail then self.detail else self.folder)
		part.CFrame = cframe * scaled(piece.at, size)
		table.insert(parts, part)
	end
	self.partCount += #parts
	return parts
end

-- Monta algo que se mexe. Cada peça segue a sua junta; as juntas giram em volta do `pivot` e podem ter `parent`.
function Kit.rig(self: Kit, design: Design, scale: number?): Rig
	breathe()
	local size = scale or 1
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	local names: { string } = {}
	for index, piece in design.pieces do
		parts[index] = createPart(piece, size, self.folder)
		parts[index].CFrame = HIDDEN
		offsets[index] = scaled(piece.at, size)
		names[index] = piece.extra.joint or ""
	end
	self.partCount += #parts
	local joints: { [string]: Joint } = design.joints or {}
	local rig: Rig
	local function put(root: CFrame, turns: { [string]: CFrame })
		local bases: { [string]: CFrame } = { [""] = root }
		local function base(name: string): CFrame
			local known = bases[name]
			if known then
				return known
			end
			local joint = joints[name]
			assert(joint, `[Life] junta sem definição: {name}`)
			local result = base(joint.parent or "")
			local turn = turns[name]
			if turn then
				local pivot = joint.pivot * size
				result = result * CFrame.new(pivot) * turn * CFrame.new(-pivot)
			end
			bases[name] = result
			return result
		end
		for index, part in parts do
			-- Antes das listas: um erro aqui deixaria as duas com tamanhos diferentes e pararia o cenário inteiro.
			local frame = base(names[index]) * offsets[index]
			table.insert(movedParts, part)
			table.insert(movedFrames, frame)
		end
	end
	local none = {}
	rig = {
		cframe = HIDDEN,
		parts = parts,
		pose = function(cframe: CFrame, turns: { [string]: CFrame }?)
			rig.cframe = cframe
			put(cframe, turns or none)
		end,
		hide = function()
			if rig.cframe ~= HIDDEN then
				rig.cframe = HIDDEN
				put(HIDDEN, none)
			end
		end,
	}
	if self.herd then
		table.insert(self.herd.rigs, rig)
	end
	return rig
end

-- Chama `step` enquanto o lugar está ativo: todo quadro perto da câmera, menos vezes longe (pela posição de `rig`).
-- `far`: sempre todo quadro.
function Kit.move(self: Kit, rig: Rig?, step: Step, far: boolean?)
	local mover: Mover = { rig = rig, step = step, far = far == true, waited = 0, off = false }
	table.insert(self.movers, mover)
	if self.herd then
		table.insert(self.herd.movers, mover)
	end
end

-- Chama `callback` quando o jogador se afasta e o lugar para.
function Kit.onSleep(self: Kit, callback: () -> ())
	table.insert(self.sleepers, callback)
	if self.herd then
		table.insert(self.herd.sleepers, callback)
	end
end

local function showAnimal(self: Kit, animal: Animal)
	local on = animal.rank < quality.animals
	if on == animal.on then
		return
	end
	animal.on = on
	for _, mover in animal.movers do
		mover.off = not on
	end
	if not on then
		for _, callback in animal.sleepers do
			callback()
		end
	end
	-- Fora do mapa, não pesa nada.
	for _, rig in animal.rigs do
		for _, part in rig.parts do
			part.Parent = if on then self.folder else nil
		end
	end
end

-- Chama `add(self, ...)`, que monta bichos, e devolve o que ela devolver. Todo bicho do cenário passa por aqui, porque os
-- níveis de qualidade mais baixos mostram só uma parte deles. Quando cada um tem o seu movimento, some um por um;
-- senão, o grupo inteiro.
function Kit.animals(self: Kit, add: (...any) -> ...any, ...: any): ...any
	local herd: Herd = { rigs = {}, movers = {}, sleepers = {} }
	self.herd = herd
	local results = table.pack(add(self, ...))
	self.herd = nil
	local owned: { [Rig]: { Mover } } = {}
	local shared: { Mover } = {} -- o que comanda o grupo
	for _, rig in herd.rigs do
		owned[rig] = {}
	end
	for _, mover in herd.movers do
		table.insert(if mover.rig and owned[mover.rig] then owned[mover.rig] else shared, mover)
	end
	local alone = #herd.sleepers == 0
	for _, movers in owned do
		alone = alone and #movers > 0
	end
	local function insert(rank: number, rigs: { Rig }, movers: { Mover }, sleepers: { () -> () })
		local animal = { rank = rank, rigs = rigs, movers = movers, sleepers = sleepers, on = true }
		table.insert(self.animalList, animal)
		showAnimal(self, animal)
	end
	local function nextRank(): number
		return (#self.animalList + 1) * GOLDEN % 1
	end
	if alone then
		for _, rig in herd.rigs do
			insert(nextRank(), { rig }, owned[rig], {})
		end
		if #shared > 0 then
			insert(0, {}, shared, {})
		end
	else
		insert(nextRank(), herd.rigs, herd.movers, herd.sleepers)
	end
	return table.unpack(results, 1, results.n)
end

local function anchor(self: Kit, cframe: CFrame, size: Vector3): BasePart
	local part = createPart(Kit.piece(1, 1, 1, 0, 0, 0, Color3.new(), { alpha = 1, shadow = false }), 1, self.folder)
	part.Size = size
	part.CFrame = cframe
	return part
end

-- Partículas saindo da caixa `size`. `when`: "night", "day" ou nil, sempre.
-- Sem Rate em `properties`, ela só solta partículas quando alguém chama Emit.
function Kit.emitter(self: Kit, cframe: CFrame, size: Vector3, properties: { [string]: any }, when: ("night" | "day")?): ParticleEmitter
	local emitter: any = Instance.new("ParticleEmitter")
	emitter.Rate = 0
	for name, value in properties do
		emitter[name] = value
	end
	emitter.Parent = anchor(self, cframe, size)
	local rate = emitter.Rate
	emitter.Rate = rate * quality.particles
	table.insert(self.emitters, { emitter = emitter, when = when, rate = rate })
	return emitter
end

-- Luz sem sombra. `night`: fraca de dia e forte à noite.
function Kit.light(self: Kit, cframe: CFrame, color: Color3, range: number, brightness: number, night: boolean?): PointLight
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Shadows = false
	light.Parent = anchor(self, cframe, Vector3.one * 0.2)
	table.insert(self.lamps, { light = light, brightness = brightness, night = night == true })
	return light
end

-- Peças neon que mudam de cor quando anoitece, como o vidro de um poste.
function Kit.nightGlow(self: Kit, parts: { BasePart }, day: Color3, night: Color3)
	table.insert(self.glows, { parts = parts, day = day, night = night })
end

local function setActive(self: Kit, active: boolean, night: boolean)
	if self.active and not active then
		for _, callback in self.sleepers do
			callback()
		end
	end
	self.active = active
	self.wasNight = night
	for _, item in self.emitters do
		item.emitter.Enabled = active and (item.when == nil or (item.when == "night") == night)
	end
	for _, lamp in self.lamps do
		lamp.light.Enabled = active
	end
	for _, glow in self.glows do
		for _, part in glow.parts do
			part.Color = if night then glow.night else glow.day
		end
	end
end

-- Partes de 0 a 1; vale para o que já está montado depois de `refresh`.
function Kit.setQuality(animals: number, particles: number, details: boolean)
	quality.animals, quality.particles, quality.details = animals, particles, details
end

function Kit.refresh(self: Kit)
	for _, animal in self.animalList do
		showAnimal(self, animal)
	end
	for _, item in self.emitters do
		if item.rate > 0 then -- os outros soltam partículas só quando alguém manda
			item.emitter.Rate = item.rate * quality.particles
		end
	end
end

-- 0 = movimento completo.
function Kit.setSlowest(seconds: number)
	slowest = seconds
end

local function getRate(distance: number): number
	for _, rate in LifeConfig.rates do
		if distance < rate.distance then
			return rate.seconds
		end
	end
	return LifeConfig.rates[#LifeConfig.rates].seconds
end

-- `Kit.flush` move de verdade o que os passos pediram.
function Kit.update(self: Kit, dt: number, context: Context, look: Vector3)
	local z = context.eye.Z
	-- Na arena do chefe, bem atrás da zona segura, nem o céu aparece.
	local away = if self.always and z < ARENA_Z then 0 else math.max(z - self.nearZ, self.farZ - z, 0)
	local detailed = quality.details and away < LifeConfig.detailDistance
	if detailed ~= self.detailed then
		self.detailed = detailed
		self.detail.Parent = if detailed then self.folder else nil
	end
	local active, night = away < LifeConfig.activeDistance, context.night > 0.5
	if active ~= self.active or night ~= self.wasNight then
		setActive(self, active, night)
	end
	if not active then
		return
	end
	for _, lamp in self.lamps do
		if lamp.night then
			lamp.light.Brightness = lamp.brightness * (0.2 + 0.8 * context.night)
		end
	end
	for _, mover in self.movers do
		if mover.off then
			continue
		end
		mover.waited += dt
		local rig = mover.rig
		if rig and not mover.far and rig.cframe ~= HIDDEN then
			local offset = rig.cframe.Position - context.eye
			local distance = offset.Magnitude
			local rate = if distance > 30 and offset:Dot(look) < 0
				then LifeConfig.behindSeconds
				else math.max(getRate(distance), slowest)
			if mover.waited < rate then
				continue
			end
		end
		local waited = mover.waited
		mover.waited = 0
		mover.step(waited, context)
	end
end

function Kit.flush()
	if #movedParts > 0 then
		Workspace:BulkMoveTo(movedParts, movedFrames, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(movedParts)
		table.clear(movedFrames)
	end
end

return Kit
