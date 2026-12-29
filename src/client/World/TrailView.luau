--!strict
-- Desenha o rastro de cada jogador (atributo `Trail`, de TrailService) com o que TrailConfig diz. Só visual.
-- Uma bola de luz no corpo, a cauda que sai dela e as partículas do tema.
-- Parado, ou longe da câmera, o rastro apaga.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local TrailConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TrailConfig"))

local UPDATE_SECONDS = 0.08
local ROOT_HEIGHT = 2 -- do HumanoidRootPart padrão: avatares maiores têm o rastro maior
local BODY_OFFSET = -0.5 -- do meio do tronco até o meio do corpo
local BALL_SIZE = 5.8 -- cobre o corpo inteiro: a cauda sai de dentro dela, sem emenda, em qualquer skin
local BALL_BEHIND = -1.6 -- a bola fica atrás do corpo para quem olha, de qualquer lado
local TAIL_WIDTH = 3.4
local PUFF_RATE = 24 -- bolas soltas que formam a cauda, por segundo
local COLOR_KEYS = 6
local WHITE = Color3.new(1, 1, 1)
-- Folhas de um desenho só, do próprio Roblox.
local PLAIN = {
	poeira = "rbxasset://textures/particles/smoke_main.dds",
	brilho = "rbxasset://textures/particles/sparkles_main.dds",
}

type View = {
	id: string,
	root: BasePart,
	objects: { Instance },
	colored: { any }, -- mudam de cor com `cycles`
	enabled: { any },
	rates: { [ParticleEmitter]: number },
	config: TrailConfig.Trail,
}

local TrailView = {}

local views: { [Player]: View } = {}
local byId: { [string]: TrailConfig.Trail } = {}
for _, trail in TrailConfig.trails do
	byId[trail.id] = trail
end

local function toSequence(colors: { Color3 }): ColorSequence
	local keys = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

local function cycleColors(colors: { Color3 }, shift: number): ColorSequence
	local keys = {}
	for index = 0, COLOR_KEYS do
		local place = (index / COLOR_KEYS - shift) % 1 * #colors
		local first = math.floor(place)
		local color = colors[first % #colors + 1]:Lerp(colors[(first + 1) % #colors + 1], place - first)
		table.insert(keys, ColorSequenceKeypoint.new(index / COLOR_KEYS, color))
	end
	return ColorSequence.new(keys)
end

local function remove(owner: Player)
	local view = views[owner]
	if view then
		views[owner] = nil
		for _, object in view.objects do
			object:Destroy()
		end
	end
end

local function create(root: BasePart, config: TrailConfig.Trail): View
	local scale = root.Size.Y / ROOT_HEIGHT
	local view: View = { id = config.id, root = root, objects = {}, colored = {}, enabled = {}, rates = {}, config = config }
	local colors = toSequence(config.colors)

	local function addPoint(height: number): Attachment
		local point = Instance.new("Attachment")
		point.Name = "TrailPoint"
		point.Position = Vector3.new(0, (BODY_OFFSET + height) * scale, 0)
		point.Parent = root
		table.insert(view.objects, point)
		return point
	end
	local function addEmitter(texture: string, parent: Instance, rate: number): ParticleEmitter
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "TrailParticles"
		emitter.Texture = texture
		emitter.Rate = rate
		emitter.LightInfluence = 0
		emitter.Enabled = false
		emitter.Parent = parent
		table.insert(view.objects, emitter)
		table.insert(view.enabled, emitter)
		return emitter
	end

	local center = addPoint(0)
	-- A bola grudada no corpo.
	local ball = addEmitter(TrailConfig.ball, center, 14)
	ball.LockedToPart = true
	ball.Speed = NumberRange.new(0)
	ball.Lifetime = NumberRange.new(0.4)
	ball.ZOffset = BALL_BEHIND
	ball.Color = ColorSequence.new(config.colors[1])
	ball.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, BALL_SIZE * scale * 0.85),
		NumberSequenceKeypoint.new(0.5, BALL_SIZE * scale),
		NumberSequenceKeypoint.new(1, BALL_SIZE * scale * 0.85),
	})
	ball.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	ball.LightEmission = 0.3
	-- As bolas que ela solta: a cauda redonda, que afina.
	local puffs = addEmitter(TrailConfig.ball, center, PUFF_RATE)
	puffs.Speed = NumberRange.new(0)
	puffs.Lifetime = NumberRange.new(config.seconds)
	puffs.ZOffset = BALL_BEHIND
	puffs.Color = colors
	puffs.Size = NumberSequence.new(BALL_SIZE * scale * 0.85, 0.4)
	puffs.Transparency = NumberSequence.new(0.55, 1)
	puffs.LightEmission = 0.2
	view.rates[puffs] = PUFF_RATE
	-- A faixa une as bolas de quem corre muito. Sai do meio do corpo e vira sempre para a câmera.
	local ribbon = Instance.new("Trail")
	ribbon.Attachment0, ribbon.Attachment1 = addPoint(TAIL_WIDTH / 2), addPoint(-TAIL_WIDTH / 2)
	ribbon.FaceCamera = true
	ribbon.Color = colors
	ribbon.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), -- dentro do corpo, para não pintar as pernas: ali já há a bola
		NumberSequenceKeypoint.new(0.12, 1),
		NumberSequenceKeypoint.new(0.25, 0.4),
		NumberSequenceKeypoint.new(0.6, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	ribbon.WidthScale = NumberSequence.new(1, 0.1)
	ribbon.Lifetime = config.seconds
	ribbon.MinLength = 0.1
	ribbon.LightEmission = 0.15
	ribbon.LightInfluence = 0
	ribbon.Enabled = false
	ribbon.Parent = root
	table.insert(view.objects, ribbon)
	table.insert(view.enabled, ribbon)
	table.insert(view.colored, ribbon)
	table.insert(view.colored, puffs)

	for _, particles in config.particles do
		local plain = (PLAIN :: any)[particles.sheet]
		-- Direto no corpo, e não em um ponto: saem de todo o volume dele.
		local emitter = addEmitter(plain or TrailConfig.sheets[particles.sheet], root, particles.rate)
		view.rates[emitter] = particles.rate
		if plain then
			emitter.ZOffset = BALL_BEHIND -- não cobre o corpo
		else
			emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2
			emitter.FlipbookMode = Enum.ParticleFlipbookMode.Loop
			emitter.FlipbookFramerate = NumberRange.new(particles.fps or 0)
			emitter.FlipbookStartRandom = true
			emitter.FlipbookBlendFrames = false
		end
		emitter.Color = if particles.colors then toSequence(particles.colors) else ColorSequence.new(WHITE)
		emitter.Lifetime = NumberRange.new(particles.seconds * 0.7, particles.seconds)
		emitter.Speed = NumberRange.new(particles.spread * 0.3, particles.spread)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Acceleration = Vector3.new(0, particles.rise, 0)
		local spin = particles.spin
		emitter.Rotation = if spin then NumberRange.new(0, 360) else NumberRange.new(-14, 14)
		emitter.RotSpeed = if spin then NumberRange.new(-spin, spin) else NumberRange.new(0)
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, particles.size * scale * 0.4, particles.size * 0.1),
			NumberSequenceKeypoint.new(0.15, particles.size * scale, particles.size * 0.25),
			NumberSequenceKeypoint.new(0.7, particles.size * scale * 0.85, particles.size * 0.2),
			NumberSequenceKeypoint.new(1, 0),
		})
		emitter.Transparency = if plain then NumberSequence.new(0, 1) else NumberSequence.new(0)
	end
	return view
end

local function update()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local now = os.clock()
	for _, owner in Players:GetPlayers() do
		local id = owner:GetAttribute("Trail")
		local config = if type(id) == "string" then byId[id] else nil
		local character = owner.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not config or not root or not root:IsA("BasePart") then
			remove(owner)
			continue
		end
		local view = views[owner]
		if not view or view.id ~= config.id or view.root ~= root then
			remove(owner)
			view = create(root, config)
			views[owner] = view
		end
		local near = (camera.CFrame.Position - root.Position).Magnitude < TrailConfig.maxDistance
		local velocity = root.AssemblyLinearVelocity
		local running = near and not root.Anchored and velocity.Magnitude > TrailConfig.minSpeed
		for _, object in view.enabled do
			object.Enabled = running
		end
		if not running then
			continue
		end
		local rush = math.clamp(velocity.Magnitude / TrailConfig.fullSpeed, 1, TrailConfig.maxRate)
		for emitter, rate in view.rates do
			emitter.Rate = rate * rush
		end
		if config.cycles then
			local shifted = cycleColors(config.colors, now / TrailConfig.cycleSeconds)
			for _, object in view.colored do
				object.Color = shifted
			end
		end
	end
end

function TrailView.start()
	local since = 0
	RunService.Heartbeat:Connect(function(delta)
		since += delta
		if since >= UPDATE_SECONDS then
			since = 0
			update()
		end
	end)
	Players.PlayerRemoving:Connect(remove)
end

return TrailView
