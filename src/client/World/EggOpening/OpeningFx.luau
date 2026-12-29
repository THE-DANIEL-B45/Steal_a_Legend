--!strict
-- Efeitos do ovo rachando: faíscas, anéis, feixes, raios, clarão e tremor. Cada um dura um tempo e some sozinho.
-- Feixes (Beam) no lugar de peças, porque são leves no celular.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

local TEXTURES = {
	sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds",
}
local QUARTER_CURVE = 0.5523 -- quatro curvas com esta tensão formam um círculo
local WHITE = Color3.new(1, 1, 1)

export type Sparks = {
	texture: "sparkle" | "smoke" | "fire",
	colors: { Color3 },
	size: number,
	speed: { number }, -- mínima e máxima
	seconds: number,
	spread: number?, -- graus em volta de cima; nil = para todos os lados
	gravity: number?,
	drag: number?,
	clear: number?, -- transparência no meio da vida
	rate: number?, -- para as que saem sem parar
}
type Running = { age: number, seconds: number, draw: (progress: number, dt: number) -> (), finish: () -> () }
type Data = {
	folder: Folder,
	stage: Part, -- segura os feixes; fica parada na origem
	running: { Running },
	gui: ScreenGui?,
	shaking: { left: number, seconds: number, amount: number },
}

local OpeningFx = {}
OpeningFx.__index = OpeningFx

local random = Random.new()

local function toSequence(colors: { Color3 }): ColorSequence
	return if #colors == 1 then ColorSequence.new(colors[1]) else ColorSequence.new(colors[1], colors[#colors])
end

local function newStage(name: string, parent: Instance): Part
	local part = EffectParts.new(WHITE, Enum.Material.SmoothPlastic, parent)
	part.Name = name
	part.Transparency = 1
	part.CastShadow = false
	part.Size = Vector3.one * 0.2
	return part
end

function OpeningFx.new()
	local folder = Instance.new("Folder")
	folder.Name = "EggOpening"
	local stage = newStage("Stage", folder)
	stage.CFrame = CFrame.identity
	folder.Parent = Workspace
	return setmetatable({
		folder = folder,
		stage = stage,
		running = {},
		gui = nil,
		shaking = { left = 0, seconds = 1, amount = 0 },
	} :: Data, OpeningFx)
end

-- Chama `draw` a cada quadro, com o progresso de 0 a 1, e `finish` no fim. Não segura quem chamou.
function OpeningFx.over(self: Data, seconds: number, draw: (progress: number, dt: number) -> (), finish: (() -> ())?)
	table.insert(self.running, { age = 0, seconds = seconds, draw = draw, finish = finish or function() end })
end

local function newEmitter(sparks: Sparks): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	local soft = sparks.texture ~= "sparkle"
	local clear = sparks.clear or 0
	emitter.Texture = TEXTURES[sparks.texture]
	emitter.Color = toSequence(sparks.colors)
	emitter.LightEmission = if sparks.texture == "smoke" then 0.3 else 0.9
	emitter.LightInfluence = 0
	emitter.Lifetime = NumberRange.new(sparks.seconds * 0.6, sparks.seconds)
	emitter.Speed = NumberRange.new(sparks.speed[1], sparks.speed[2])
	emitter.Drag = sparks.drag or 2
	emitter.Acceleration = Vector3.yAxis * -(sparks.gravity or 0)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.SpreadAngle = Vector2.one * (sparks.spread or 180)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-120, 120)
	emitter.Size = if soft
		then NumberSequence.new(sparks.size * 0.5, sparks.size * 1.4)
		else NumberSequence.new(sparks.size, 0)
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, clear),
		NumberSequenceKeypoint.new(0.6, clear),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Enabled = false
	return emitter
end

-- Uma explosão de `count` partículas.
function OpeningFx.sparks(self: Data, position: Vector3, count: number, sparks: Sparks)
	local part = newStage("Sparks", self.folder)
	part.Position = position
	local emitter = newEmitter(sparks)
	emitter.Parent = part
	emitter:Emit(count)
	OpeningFx.over(self, sparks.seconds, function() end, function()
		part:Destroy()
	end)
end

-- Uma fonte que solta partículas por `seconds`, no lugar que `follow` disser. `size`: da região de onde saem.
function OpeningFx.stream(self: Data, seconds: number, size: Vector3, sparks: Sparks, follow: () -> Vector3)
	local part = newStage("Stream", self.folder)
	part.Size = size
	part.Position = follow()
	local emitter = newEmitter(sparks)
	emitter.Rate = sparks.rate or 20
	emitter.Enabled = true
	emitter.Parent = part
	local total = seconds + sparks.seconds
	OpeningFx.over(self, total, function(progress)
		emitter.Enabled = progress * total < seconds
		part.Position = follow()
	end, function()
		part:Destroy()
	end)
end

function OpeningFx.point(self: Data, cframe: CFrame?): Attachment
	local point = Instance.new("Attachment")
	point.CFrame = cframe or CFrame.identity
	point.Parent = self.stage
	return point
end

function OpeningFx.beam(from: Attachment, to: Attachment, colors: { Color3 }, startWidth: number, endWidth: number): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = from, to
	beam.Color = toSequence(colors)
	beam.Width0, beam.Width1 = startWidth, endWidth
	beam.FaceCamera = true
	beam.LightEmission = 0.8
	beam.LightInfluence = 0
	beam.Brightness = 1.5
	beam.Segments = 1
	beam.Transparency = NumberSequence.new(0)
	beam.Parent = from
	return beam
end

-- Círculo de quatro feixes. `set(cframe, radius, width, transparency)` muda o anel; o Y do cframe é o eixo dele.
function OpeningFx.circle(self: Data, colors: { Color3 }): ((CFrame, number, number, number) -> (), () -> ())
	local points: { Attachment } = {}
	for index = 1, 4 do
		points[index] = OpeningFx.point(self)
	end
	local beams: { Beam } = {}
	for index, point in points do
		local beam = OpeningFx.beam(point, points[index % 4 + 1], colors, 0, 0)
		beam.Segments = 12
		beams[index] = beam
	end
	return function(cframe, radius, width, transparency)
		for index, point in points do
			point.CFrame = cframe * CFrame.Angles(0, index * math.pi / 2, 0) * CFrame.new(0, 0, radius)
			local beam = beams[index]
			beam.CurveSize0, beam.CurveSize1 = radius * QUARTER_CURVE, radius * QUARTER_CURVE
			beam.Width0, beam.Width1 = width, width
			beam.Transparency = NumberSequence.new(transparency)
		end
	end, function()
		for _, point in points do
			point:Destroy()
		end
	end
end

-- Onda: um anel que cresce de `from` até `to` studs de raio e some.
function OpeningFx.wave(self: Data, cframe: CFrame, colors: { Color3 }, from: number, to: number, width: number, seconds: number)
	local set, remove = OpeningFx.circle(self, colors)
	set(cframe, from, width, 0)
	OpeningFx.over(self, seconds, function(progress)
		local eased = 1 - (1 - progress) ^ 3
		set(cframe, from + (to - from) * eased, width * (1 - progress * 0.7), progress ^ 2)
	end, remove)
end

-- Raio em zigue-zague, que se redesenha enquanto dura.
function OpeningFx.bolt(self: Data, from: () -> Vector3, to: () -> Vector3, colors: { Color3 }, width: number, seconds: number, sway: number)
	local count = 6
	local points: { Attachment } = {}
	local beams: { Beam } = {}
	for index = 1, count do
		points[index] = OpeningFx.point(self)
		if index > 1 then
			table.insert(beams, OpeningFx.beam(points[index - 1], points[index], colors, width, width))
		end
	end
	local redrawAt = -1
	OpeningFx.over(self, seconds, function(progress)
		if progress - redrawAt > 0.05 / seconds or redrawAt < 0 then
			redrawAt = progress
			local start, finish = from(), to()
			for index, point in points do
				local along = (index - 1) / (count - 1)
				local loose = if index == 1 or index == count then 0 else sway
				point.Position = start:Lerp(finish, along) + random:NextUnitVector() * loose * random:NextNumber(0.4, 1)
			end
		end
		for _, beam in beams do
			beam.Transparency = NumberSequence.new(progress ^ 3)
		end
	end, function()
		for _, point in points do
			point:Destroy()
		end
	end)
end

-- Coluna de luz: abre depressa, fica e afina até sumir.
function OpeningFx.column(self: Data, foot: Vector3, height: number, width: number, colors: { Color3 }, seconds: number)
	local bottom = OpeningFx.point(self, CFrame.new(foot))
	local top = OpeningFx.point(self, CFrame.new(foot + Vector3.yAxis * height))
	local outer = OpeningFx.beam(bottom, top, { colors[#colors] }, 0, 0)
	local inner = OpeningFx.beam(bottom, top, { colors[1] }, 0, 0)
	inner.ZOffset = 0.2
	OpeningFx.over(self, seconds, function(progress)
		local open = math.min(progress / 0.12, 1) * (1 - math.max(progress - 0.35, 0) / 0.65) ^ 1.5
		outer.Width0, outer.Width1 = width * open, width * open
		inner.Width0, inner.Width1 = width * open * 0.45, width * open * 0.45
		outer.Transparency = NumberSequence.new(0.25, 1)
		inner.Transparency = NumberSequence.new(0, 1)
	end, function()
		bottom:Destroy()
		top:Destroy()
	end)
end

-- Clarão na tela inteira. Um só por ovo, para não incomodar quem é sensível a luz piscando.
function OpeningFx.flash(self: Data, color: Color3, strength: number, seconds: number)
	if strength <= 0 then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "EggFlash"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1 - strength
	frame.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	self.gui = gui
	OpeningFx.over(self, seconds, function(progress)
		frame.BackgroundTransparency = 1 - strength * (1 - progress) ^ 2
	end, function()
		gui:Destroy()
		self.gui = nil
	end)
end

local function setCameraOffset(offset: Vector3)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.CameraOffset = offset
	end
end

-- Tremor que vai parando. Um mais forte toma o lugar do que estiver acontecendo.
function OpeningFx.shake(self: Data, amount: number, seconds: number)
	local shaking = self.shaking
	if amount > shaking.amount * shaking.left / shaking.seconds then
		shaking.left, shaking.seconds, shaking.amount = seconds, seconds, amount
	end
end

-- Avança tudo. false quando não sobra nenhum efeito.
function OpeningFx.step(self: Data, dt: number): boolean
	local shaking = self.shaking
	if shaking.left > 0 then
		shaking.left = math.max(shaking.left - dt, 0)
		setCameraOffset(random:NextUnitVector() * shaking.amount * (shaking.left / shaking.seconds) ^ 2)
	end
	-- De trás para a frente: os que acabam saem da lista.
	for index = #self.running, 1, -1 do
		local effect = self.running[index]
		effect.age += dt
		local progress = math.min(effect.age / effect.seconds, 1)
		effect.draw(progress, dt)
		if progress >= 1 then
			table.remove(self.running, index)
			effect.finish()
		end
	end
	return #self.running > 0 or shaking.left > 0
end

function OpeningFx.destroy(self: Data)
	table.clear(self.running)
	if self.shaking.left > 0 then
		self.shaking.left = 0
		setCameraOffset(Vector3.zero)
	end
	if self.gui then
		self.gui:Destroy()
		self.gui = nil
	end
	self.folder:Destroy()
end

return OpeningFx
