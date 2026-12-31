--!strict
-- Desenha os caixotes: a queda, a aura, as rachaduras que crescem com o dano, os pedaços que caem e a
-- quebra no fim. O servidor só guarda uma peça invisível com a vida que resta em HealthLeft.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CrateConfig = require(Shared:WaitForChild("Config"):WaitForChild("CrateConfig"))
local Format = require(Shared:WaitForChild("Format"))
local SoundConfig = require(Shared.Config:WaitForChild("SoundConfig"))
local TextStyle = require(Shared:WaitForChild("TextStyle"))

local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))
local CrateBuilder = require(script.Parent:WaitForChild("CrateBuilder"))
local CrateLooks = require(script.Parent:WaitForChild("CrateLooks"))
local CrateSign = require(script.Parent:WaitForChild("CrateSign"))
local DamagePop = require(script.Parent:WaitForChild("DamagePop"))

-- Distâncias em studs. [TESTAR]
local SHOWN_DISTANCE = 260 -- mais longe, o caixote sai do mundo, para não pesar no celular
local BAR_DISTANCE = 80
local SHAKE_SECONDS = 0.35
local HIT_SHAKE, LAND_SHAKE = 1, 1.6
local LIGHT = 1
local CHIPS = 4 -- lascas a cada golpe
local MAX_DEBRIS = 110 -- pedaços na quebra; o resto some direto
local MAX_DEBRIS_SIZE = 2 -- os maiores encolhem, para não tapar a tela
local DEBRIS_SECONDS = { 1.1, 1.9 }
local GRAVITY = 70

type Piece = CrateBuilder.Piece
type View = {
	look: CrateLooks.Look,
	size: number,
	base: CFrame,
	center: Vector3,
	folder: Folder,
	shown: boolean,
	builder: CrateLooks.Builder,
	landsAt: number,
	landed: boolean,
	damage: number, -- 0 a 1
	shake: number,
	shaken: boolean, -- as peças presas ainda não voltaram ao lugar
	bar: Frame,
	label: TextLabel,
	light: PointLight,
	motes: ParticleEmitter,
}
type Debris = {
	part: BasePart,
	velocity: Vector3,
	turn: Vector3,
	size: Vector3,
	ground: number,
	age: number,
	seconds: number,
}

local CrateView = {}

local views: { [Model]: View } = {}
local debris: { Debris } = {}
local random = Random.new()
local viewsFolder: Folder

local function throw(part: BasePart, from: Vector3, ground: number, force: number)
	local away = (part.Position - from) * Vector3.new(1, 0, 1)
	local direction = if away.Magnitude > 0.1 then away.Unit else random:NextUnitVector() * Vector3.new(1, 0, 1)
	part.CastShadow = false
	part.Size = part.Size:Min(Vector3.one * MAX_DEBRIS_SIZE)
	table.insert(debris, {
		part = part,
		velocity = direction * random:NextNumber(7, 15) * force + Vector3.yAxis * random:NextNumber(12, 24) * force,
		turn = random:NextUnitVector() * random:NextNumber(3, 10),
		size = part.Size,
		ground = ground,
		age = 0,
		seconds = random:NextNumber(DEBRIS_SECONDS[1], DEBRIS_SECONDS[2]),
	})
end

-- Voam, quicam uma vez ou outra, e encolhem até sumir.
local function moveDebris(dt: number)
	for index = #debris, 1, -1 do
		local piece = debris[index]
		piece.age += dt
		local progress = piece.age / piece.seconds
		if progress >= 1 then
			piece.part:Destroy()
			debris[index] = debris[#debris]
			debris[#debris] = nil
			continue
		end
		piece.velocity -= Vector3.yAxis * GRAVITY * dt
		local position = piece.part.Position + piece.velocity * dt
		if position.Y < piece.ground + 0.2 and piece.velocity.Y < 0 then
			position = Vector3.new(position.X, piece.ground + 0.2, position.Z)
			piece.velocity *= Vector3.new(0.5, -0.35, 0.5)
			piece.turn *= 0.5
		end
		local spin = piece.turn * dt
		piece.part.CFrame = CFrame.new(position) * CFrame.Angles(spin.X, spin.Y, spin.Z) * piece.part.CFrame.Rotation
		if progress > 0.65 then
			piece.part.Size = piece.size * math.max(1 - (progress - 0.65) / 0.35, 0.02)
		end
	end
end

local function dropPiece(view: View, piece: Piece, force: number?)
	for _, crack in piece.cracks or {} do
		crack.part:Destroy()
	end
	piece.cracks = nil
	if force then
		throw(piece.part, view.center, view.base.Y, force)
	else
		piece.part:Destroy()
	end
end

-- Mostra as rachaduras e solta os pedaços deste ponto do dano. `quiet`: ele já estava assim quando apareceu.
local function applyDamage(view: View, quiet: boolean): number
	local dropped = 0
	local pieces = view.builder.pieces
	for index = #pieces, 1, -1 do
		local piece = pieces[index]
		if view.damage >= piece.breaksAt then
			table.remove(pieces, index)
			dropPiece(view, piece, if quiet then nil else 0.8)
			dropped += 1
		end
		for _, crack in piece.cracks or {} do
			if view.damage >= crack.breaksAt then
				if not crack.part.Parent then
					crack.part.CFrame = view.base * crack.offset
					crack.part.Parent = view.folder
				end
			end
		end
	end
	return dropped
end

local function chip(view: View)
	local panel = view.builder.panels[random:NextInteger(1, #view.builder.panels)]
	local color = panel.part.Color
	for _ = 1, CHIPS do
		local part = EffectParts.new(color, Enum.Material.SmoothPlastic, viewsFolder)
		part.Size = Vector3.new(random:NextNumber(0.25, 0.6), random:NextNumber(0.2, 0.5), 0.25)
		local side = random:NextUnitVector() * Vector3.new(1, 0.6, 1)
		part.Position = view.center + side * view.size * 0.62
		throw(part, view.center, view.base.Y, 0.8)
	end
end

-- Onda de luz rente ao chão.
local function shockwave(view: View, width: number)
	local wave = EffectParts.new(view.look.glow, Enum.Material.Neon, Workspace)
	wave.Shape = Enum.PartType.Cylinder
	wave.CastShadow = false
	wave.Transparency = 0.3
	wave.Size = Vector3.new(0.3, 2, 2)
	wave.CFrame = view.base * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.pi / 2)
	local tween = TweenService:Create(wave, TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.05, width, width),
		Transparency = 1,
	})
	tween.Completed:Once(function()
		wave:Destroy()
	end)
	tween:Play()
end

-- Coluna de energia que escapa de dentro dele.
local function pillar(view: View)
	local height = 14 + view.look.beam * 0.6
	local column = EffectParts.new(view.look.glow, Enum.Material.Neon, Workspace)
	column.Shape = Enum.PartType.Cylinder
	column.CastShadow = false
	column.Transparency = 0.15
	column.Size = Vector3.new(height, view.size * 0.8, view.size * 0.8)
	column.CFrame = view.base * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
	local tween = TweenService:Create(column, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = Vector3.new(height, 0.1, 0.1),
		Transparency = 0.8,
	})
	tween.Completed:Once(function()
		column:Destroy()
	end)
	tween:Play()
end

local function shatter(view: View)
	local pieces = view.builder.pieces
	-- Sorteados, para o excesso sumir por igual.
	random:Shuffle(pieces)
	for index, piece in pieces do
		dropPiece(view, piece, if index <= MAX_DEBRIS then 1.5 else nil)
		if index <= MAX_DEBRIS then
			piece.part.Parent = Workspace -- a pasta some já
		end
	end
	EffectParts.burst(view.center, view.look.glow, 45, view.size * 2.4)
	shockwave(view, view.size * 7)
	pillar(view)
	EffectParts.worldSound(view.center, SoundConfig.world.crateBreak)
	EffectParts.worldSound(view.center, SoundConfig.world.crateLand)
end

-- O que ele perdeu desde a última vida desenhada.
local function popDamage(view: View, left: number, maximum: number)
	DamagePop.show(view.center, view.size, (1 - view.damage) * maximum - left, BAR_DISTANCE)
end

local function setHealth(view: View, left: number, maximum: number, quiet: boolean)
	local silent = quiet or not view.shown
	if not silent then
		popDamage(view, left, maximum)
	end
	view.damage = 1 - math.clamp(left / maximum, 0, 1)
	-- Para cima: nunca mostra 0 com o caixote inteiro.
	view.label.Text = `{Format.number(math.ceil(left))} / {Format.number(math.ceil(maximum))}`
	TweenService:Create(view.bar, TweenInfo.new(0.2), { Size = UDim2.fromScale(1 - view.damage, 1) }):Play()
	local dropped = applyDamage(view, silent)
	if silent then
		return
	end
	view.shake = HIT_SHAKE
	view.light.Brightness = LIGHT * 3
	chip(view)
	EffectParts.worldSound(view.center, SoundConfig.world.crateHit)
	if dropped > 0 then
		EffectParts.worldSound(view.center, SoundConfig.world.crateCrack)
	end
end

local function createBar(anchor: BasePart, size: number, color: Color3): (Frame, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Health"
	gui.Size = UDim2.fromScale(4 + size * 0.3, 0.95)
	-- Na frente dos enfeites e dos anéis, para a câmera.
	gui.StudsOffset = Vector3.new(0, 0, size * 1.4)
	gui.MaxDistance = BAR_DISTANCE
	gui.LightInfluence = 0
	local function round(frame: Frame)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = frame
	end
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(22, 20, 32)
	round(back)
	local inside = Instance.new("Frame")
	inside.BackgroundTransparency = 1
	inside.AnchorPoint = Vector2.new(0.5, 0.5)
	inside.Position = UDim2.fromScale(0.5, 0.5)
	inside.Size = UDim2.fromScale(0.97, 0.76)
	inside.Parent = back
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(1, 1)
	bar.BackgroundColor3 = Color3.new(1, 1, 1)
	round(bar)
	local fill = Instance.new("UIGradient")
	fill.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.25), color:Lerp(Color3.new(), 0.35))
	fill.Rotation = 90
	fill.Parent = bar
	bar.Parent = inside
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.94, 0.86)
	label.TextScaled = true
	TextStyle.apply(label, { Color3.new(1, 1, 1), Color3.fromRGB(230, 230, 240) })
	label.Parent = back
	back.Parent = gui
	gui.Adornee = anchor
	gui.Parent = anchor
	return bar, label
end

local function createAura(view: { look: CrateLooks.Look, size: number }, anchor: BasePart): (PointLight, ParticleEmitter)
	local look, size = view.look, view.size
	local light = Instance.new("PointLight")
	light.Color = look.glow
	light.Range = look.light
	light.Brightness = LIGHT
	light.Parent = anchor

	local motes = Instance.new("ParticleEmitter")
	motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	motes.Color = ColorSequence.new(Color3.new(1, 1, 1), look.glow)
	motes.LightEmission = 1
	motes.LightInfluence = 0
	motes.Rate = look.motes
	motes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.25 + size * 0.05),
		NumberSequenceKeypoint.new(1, 0),
	})
	motes.Lifetime = NumberRange.new(1.4, 2.4)
	motes.Speed = NumberRange.new(1.5, 3)
	motes.EmissionDirection = Enum.NormalId.Top
	motes.SpreadAngle = Vector2.new(15, 15)
	motes.Parent = anchor

	if look.beam > 0 then
		local bottom, top = Instance.new("Attachment"), Instance.new("Attachment")
		top.Position = Vector3.yAxis * look.beam
		bottom.Parent, top.Parent = anchor, anchor
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = bottom, top
		beam.FaceCamera = true
		beam.Color = ColorSequence.new(look.glow)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Width0, beam.Width1 = size * 0.75, size * 1.3
		beam.Segments = 1
		beam.Transparency = NumberSequence.new(0.72, 1)
		beam.Parent = anchor
	end
	return light, motes
end

-- Do chão ao ponto mais alto, com os enfeites.
local function getHeight(pieces: { Piece }): number
	local height = 0
	for _, piece in pieces do
		local size, turn = piece.part.Size, piece.offset
		local half = (math.abs(turn.RightVector.Y) * size.X + math.abs(turn.UpVector.Y) * size.Y + math.abs(turn.LookVector.Y) * size.Z) / 2
		local center = if piece.spin then (piece.spin.center * piece.offset).Y else turn.Y
		height = math.max(height, center + half)
	end
	return height
end

local function add(model: Instance)
	if not model:IsA("Model") or views[model] then
		return
	end
	local root = model.PrimaryPart or model:WaitForChild("Root") :: BasePart
	local regionId = model:GetAttribute("RegionId") :: number
	local maximum = model:GetAttribute("MaxHealth") :: number
	local look = CrateLooks[regionId]
	local size = CrateConfig.sizes[regionId]
	local folder = Instance.new("Folder")
	folder.Name = `Crate{regionId}`
	local builder = CrateBuilder.new(folder, random:NextInteger(1, 1e6))
	look.build(builder)

	-- A frente dele olha para a zona segura, de onde o jogador vem.
	local base = CFrame.new(root.Position - Vector3.yAxis * size / 2) * CFrame.Angles(0, math.pi, 0)
	local anchor = EffectParts.new(look.glow, Enum.Material.SmoothPlastic, folder)
	anchor.Transparency = 1
	anchor.Size = Vector3.new(size * 1.7, size, size * 1.7)
	anchor.CFrame = base * CFrame.new(0, size / 2, 0)
	local above = EffectParts.new(look.glow, Enum.Material.SmoothPlastic, folder)
	above.Transparency = 1
	above.Size = Vector3.one * 0.1
	above.CFrame = base * CFrame.new(0, size + 0.4, 0)

	local bar, label = createBar(above, size, look.glow)
	local light, motes = createAura({ look = look, size = size }, anchor)
	local view: View = {
		look = look,
		size = size,
		base = base,
		center = root.Position,
		folder = folder,
		shown = true,
		builder = builder,
		landsAt = model:GetAttribute("LandsAt") :: number,
		landed = false,
		damage = 0,
		shake = 0,
		shaken = true,
		bar = bar,
		label = label,
		light = light,
		motes = motes,
	}
	view.landed = Workspace:GetServerTimeNow() >= view.landsAt
	setHealth(view, model:GetAttribute("HealthLeft") :: number, maximum, true)
	views[model] = view
	folder.Parent = viewsFolder
	CrateSign.add(model, (base * CFrame.new(0, getHeight(builder.pieces), 0)).Position, view.landsAt)

	model:GetAttributeChangedSignal("HealthLeft"):Connect(function()
		if views[model] ~= view then
			return
		end
		local left = model:GetAttribute("HealthLeft") :: number
		if left > 0 then
			setHealth(view, left, maximum, false)
		else
			views[model] = nil
			CrateSign.remove(model)
			if view.shown then
				popDamage(view, 0, maximum)
				shatter(view)
			end
			folder:Destroy()
		end
	end)
end

local function remove(model: Instance)
	local view = views[model :: Model]
	if view then -- saiu de perto, sem quebrar
		views[model :: Model] = nil
		CrateSign.remove(model :: Model)
		view.folder:Destroy()
	end
end

local parts: { BasePart } = {}
local frames: { CFrame } = {}

local function move(view: View, dt: number)
	local now = Workspace:GetServerTimeNow()
	local height = 0
	if not view.landed then
		local progress = 1 - (view.landsAt - now) / CrateConfig.fallSeconds
		if progress >= 1 then
			view.landed = true
			if progress < 1.3 then -- senão, ele caiu enquanto estava longe
				view.shake = LAND_SHAKE
				shockwave(view, view.size * 5)
				EffectParts.burst(view.base.Position + Vector3.yAxis, view.look.glow, 20, view.size * 1.4)
				EffectParts.worldSound(view.center, SoundConfig.world.crateLand)
			end
		else
			height = CrateConfig.fallHeight * (1 - math.max(progress, 0) ^ 2)
		end
	end
	local frame = view.base * CFrame.new(0, height, 0)
	if view.shake > 0 then
		view.shake = math.max(view.shake - dt / SHAKE_SECONDS, 0)
		local power = view.shake ^ 2
		local clock = os.clock() * 55
		frame *= CFrame.new(math.sin(clock) * 0.22 * power, 0, math.cos(clock * 1.3) * 0.22 * power)
			* CFrame.Angles(math.sin(clock * 0.9) * 0.07 * power, 0, math.cos(clock) * 0.07 * power)
	end
	view.light.Brightness += (LIGHT + math.sin(os.clock() * 2) * 0.2 - view.light.Brightness) * math.min(dt * 6, 1)

	local moving = view.shaken or view.shake > 0 or not view.landed
	view.shaken = view.shake > 0 or not view.landed
	for _, piece in view.builder.pieces do
		local spin = piece.spin
		if spin then
			local clock = os.clock()
			table.insert(parts, piece.part)
			table.insert(
				frames,
				frame
					* spin.center
					* CFrame.new(0, math.sin(clock * 1.7 + spin.speed * 40) * spin.bob, 0)
					* CFrame.Angles(0, clock * spin.speed * 2 * math.pi, 0)
					* piece.offset
			)
		elseif moving then
			table.insert(parts, piece.part)
			table.insert(frames, frame * piece.offset)
			for _, crack in piece.cracks or {} do
				if crack.part.Parent then
					table.insert(parts, crack.part)
					table.insert(frames, frame * crack.offset)
				end
			end
		end
	end
end

local function update(dt: number)
	table.clear(parts)
	table.clear(frames)
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for _, view in views do
		local shown = (view.center - eye).Magnitude < SHOWN_DISTANCE
		if shown ~= view.shown then
			view.shown = shown
			view.shaken = true -- a queda pode ter acabado enquanto ele estava fora
			view.folder.Parent = if shown then viewsFolder else nil
		end
		if shown then
			move(view, dt)
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	moveDebris(dt)
end

function CrateView.start()
	viewsFolder = Instance.new("Folder")
	viewsFolder.Name = "CrateViews"
	viewsFolder.Parent = Workspace
	task.spawn(function()
		local crates = Workspace:WaitForChild("Crates")
		crates.ChildAdded:Connect(add)
		crates.ChildRemoved:Connect(remove)
		for _, crate in crates:GetChildren() do
			add(crate)
		end
	end)
	RunService.Heartbeat:Connect(update)
end

return CrateView
