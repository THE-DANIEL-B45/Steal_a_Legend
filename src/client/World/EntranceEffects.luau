--!strict
-- Efeitos da cena de entrada (Entrance): raio, energia do jogador, explosão e marca no chão. Só o jogador local vê.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local EntranceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EntranceConfig"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local GRAVITY = Vector3.new(0, -70, 0)
local NEON, MATTE = Enum.Material.Neon, Enum.Material.SmoothPlastic

local EntranceEffects = {}

local random = Random.new()

local function sequence(points: { { number } }): NumberSequence
	local keys = {}
	for _, point in points do
		table.insert(keys, NumberSequenceKeypoint.new(point[1], point[2], point[3] or 0))
	end
	return NumberSequence.new(keys)
end

local function newEmitter(parent: Instance, properties: { [string]: any }): ParticleEmitter
	local emitter: any = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	for name, value in properties do
		emitter[name] = value
	end
	emitter.Parent = parent
	return emitter
end

local function newStage(name: string, size: Vector3, cframe: CFrame, parent: Instance): Part
	local part = EffectParts.new(Color3.new(), MATTE, parent)
	part.Name = name
	part.Transparency = 1
	part.CastShadow = false
	part.Size = size
	part.CFrame = cframe
	return part
end

-- Caminho em zigue-zague: divide cada trecho ao meio e desloca o ponto, cada vez menos.
local function zigzag(from: Vector3, to: Vector3, sway: number, splits: number): { Vector3 }
	local points = { from, to }
	for _ = 1, splits do
		local finer = { points[1] }
		for index = 2, #points do
			local a, b = points[index - 1], points[index]
			local offset = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-0.4, 0.4), random:NextNumber(-1, 1)) * sway
			table.insert(finer, (a + b) / 2 + offset)
			table.insert(finer, b)
		end
		points = finer
		sway *= 0.52
	end
	return points
end

-- Um trecho do raio: miolo branco e duas faixas de brilho, a mais larga mais fraca.
local function addSegment(from: Vector3, to: Vector3, width: number, glow: boolean, parent: Instance)
	local config = EntranceConfig.bolt
	local length = (to - from).Magnitude
	local part = EffectParts.new(config.core, NEON, parent)
	part.CastShadow = false
	part.Size = Vector3.new(width, width, length + width * 0.6)
	part.CFrame = CFrame.lookAt((from + to) / 2, to)
	if not glow then
		return
	end
	local start, finish = Instance.new("Attachment"), Instance.new("Attachment")
	start.Position, finish.Position = Vector3.zAxis * part.Size.Z / 2, -Vector3.zAxis * part.Size.Z / 2
	start.Parent, finish.Parent = part, part
	for index, spread in { 2.4, 4 } do
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = start, finish
		beam.FaceCamera = true
		beam.Width0, beam.Width1 = width * spread, width * spread
		beam.Color = ColorSequence.new(config.glow)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = 2
		beam.Transparency = NumberSequence.new(0.42 + index * 0.18)
		beam.Segments = 1
		beam.Parent = part
	end
end

local function drawBolt(from: Vector3, to: Vector3, width: number, parent: Instance)
	local config = EntranceConfig.bolt
	local points = zigzag(from, to, config.sway, 5)
	local count = #points - 1
	for index = 1, count do
		addSegment(points[index], points[index + 1], width * (1.15 - 0.35 * index / count), true, parent)
	end
	-- Brilho macio em volta.
	for index = 1, count, 3 do
		local point = newStage("EntranceBoltGlow", Vector3.one, CFrame.new(points[index]), parent)
		newEmitter(point, {
			Texture = SMOKE,
			Color = ColorSequence.new(config.glow),
			LightEmission = 1,
			LightInfluence = 0,
			Brightness = 1.5,
			Lifetime = NumberRange.new(0.35),
			Speed = NumberRange.new(0),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(width * 11),
			Transparency = NumberSequence.new(0.72, 1),
		})
	end
	for _ = 1, config.branches do
		local index = random:NextInteger(3, math.floor(count * 0.8))
		local origin = points[index]
		local down = (to - from) * random:NextNumber(0.14, 0.32)
		local side = Vector3.new(random:NextNumber(-1, 1), 0, random:NextNumber(-0.5, 0.5)) * 30
		local branch = zigzag(origin, origin + down + side, 5, 3)
		for step = 1, #branch - 1 do
			addSegment(branch[step], branch[step + 1], width * 0.45 * (1 - step / #branch * 0.7), true, parent)
		end
	end
end

-- O raio pisca algumas vezes, com um desenho novo em cada uma, e se apaga afinando.
function EntranceEffects.bolt(from: Vector3, to: Vector3, parent: Instance)
	local config = EntranceConfig.bolt
	task.spawn(function()
		local folder: Folder
		for stroke = 1, config.strokes do
			if folder then
				folder:Destroy()
				task.wait(0.025)
			end
			if not parent.Parent then
				return
			end
			folder = Instance.new("Folder")
			drawBolt(from, to, config.width * (if stroke == 1 then 1.3 else 1), folder)
			folder.Parent = parent
			for _, object in folder:GetDescendants() do
				if object:IsA("ParticleEmitter") then
					object:Emit(1)
				end
			end
			task.wait(config.strokeSeconds)
		end
		local info = TweenInfo.new(config.fadeSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		for _, object in folder:GetDescendants() do
			if object:IsA("BasePart") then
				TweenService:Create(object, info, { Size = Vector3.new(0.05, 0.05, object.Size.Z), Color = config.glow }):Play()
			elseif object:IsA("Beam") then
				TweenService:Create(object, info, { Width0 = 0, Width1 = 0 }):Play()
			end
		end
		Debris:AddItem(folder, config.fadeSeconds)
	end)
end

-- O raio que cai, em volta do jogador: chamado várias vezes, cada desenho dura um instante.
function EntranceEffects.trail(from: Vector3, to: Vector3, parent: Instance)
	local config = EntranceConfig.bolt
	local folder = Instance.new("Folder")
	-- Dois fios que se cruzam, grossos perto do jogador e finos na ponta.
	for strand = 1, 2 do
		local points = zigzag(from, to, config.sway * 0.45, 5)
		for index = 1, #points - 1 do
			local width = config.width * (if strand == 1 then 0.75 else 0.35) * (1 - 0.6 * (index / #points) ^ 6)
			addSegment(points[index], points[index + 1], width, true, folder)
		end
	end
	folder.Parent = parent
	Debris:AddItem(folder, 0.05)
end

-- Corpo tomado pela energia. `setStrength`, de 1 a 0, a deixa ir embora; em 0, tudo é desfeito.
function EntranceEffects.aura(character: Model, parent: Instance): (strength: number) -> ()
	local config = EntranceConfig.aura
	local shell = Instance.new("Highlight")
	shell.FillColor, shell.OutlineColor = config.fill, config.outline
	shell.DepthMode = Enum.HighlightDepthMode.Occluded
	shell.Adornee = character
	shell.Parent = parent
	local emitters: { { emitter: ParticleEmitter, rate: number } } = {}
	local lights: { PointLight } = {}
	local function add(part: BasePart, rate: number, properties: { [string]: any })
		properties.LightEmission, properties.LightInfluence = 1, 0
		properties.Rate = rate
		local emitter = newEmitter(part, properties)
		emitter.Enabled = true
		table.insert(emitters, { emitter = emitter, rate = rate })
	end
	for _, part in character:GetChildren() do
		if not part:IsA("BasePart") or part.Name == "HumanoidRootPart" then
			continue
		end
		-- Névoa brilhante colada ao corpo e fagulhas que se soltam para cima.
		add(part, 14, {
			Texture = SMOKE,
			Color = ColorSequence.new(config.fill),
			LockedToPart = true,
			Lifetime = NumberRange.new(0.25, 0.5),
			Speed = NumberRange.new(0.5),
			Rotation = NumberRange.new(0, 360),
			Size = sequence({ { 0, 1 }, { 1, 2.4 } }),
			Transparency = sequence({ { 0, 1 }, { 0.3, 0.72 }, { 1, 1 } }),
		})
		add(part, 9, {
			Texture = SPARKLE,
			Color = ColorSequence.new(config.outline, config.fill),
			Brightness = 3,
			Lifetime = NumberRange.new(0.5, 1.1),
			Speed = NumberRange.new(1, 3),
			Acceleration = Vector3.new(0, 9, 0),
			SpreadAngle = Vector2.new(180, 180),
			Size = sequence({ { 0, 0.35, 0.15 }, { 1, 0 } }),
		})
	end
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if torso then
		local light = Instance.new("PointLight")
		light.Color = config.fill
		light.Range = 22
		light.Parent = torso
		table.insert(lights, light)
	end
	local function setStrength(strength: number)
		if strength <= 0 then
			shell:Destroy()
			for _, item in emitters do
				item.emitter.Enabled = false
				Debris:AddItem(item.emitter, 1.2)
			end
			table.clear(emitters)
			for _, light in lights do
				light:Destroy()
			end
			return
		end
		-- Pulsa enquanto se apaga.
		local pulse = 0.88 + 0.12 * math.noise(os.clock() * 14, 3)
		shell.FillTransparency = 1 - 0.85 * strength * pulse
		shell.OutlineTransparency = 1 - math.min(strength * 1.6, 1)
		for _, item in emitters do
			item.emitter.Rate = item.rate * strength
		end
		for _, light in lights do
			light.Brightness = 5 * strength * pulse
		end
	end
	setStrength(1)
	return setStrength
end

-- Raiozinhos que correm em volta de `getCenter()` por `seconds`.
function EntranceEffects.arcs(getCenter: () -> Vector3, ground: number, seconds: number, parent: Instance)
	task.spawn(function()
		local startedAt = os.clock()
		while parent.Parent and os.clock() - startedAt < seconds do
			local left = 1 - (os.clock() - startedAt) / seconds
			local folder = Instance.new("Folder")
			for _ = 1, math.ceil(3 * left) do
				local center = getCenter()
				local angle = random:NextNumber(0, 2 * math.pi)
				local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
				local top = center + out * random:NextNumber(0.6, 1.3) + Vector3.yAxis * random:NextNumber(-0.8, 1)
				local foot = Vector3.new(center.X, ground + 0.1, center.Z) + out * random:NextNumber(2, 4.5)
				local points = zigzag(top, foot, 0.7, 3)
				for index = 1, #points - 1 do
					addSegment(points[index], points[index + 1], 0.06, true, folder)
				end
			end
			folder.Parent = parent
			Debris:AddItem(folder, 0.07)
			task.wait(random:NextNumber(0.07, 0.07 + 0.2 * (1 - left)))
		end
	end)
end

-- Pedras lançadas para fora, que caem e somem.
local function throwRocks(spot: Vector3, parent: Instance)
	local config = EntranceConfig.impact
	local rocks: { { part: Part, position: Vector3, speed: Vector3, turn: Vector3, angle: Vector3 } } = {}
	for index = 1, config.rocks do
		local hot = index % 4 == 0
		local part = EffectParts.new(if hot then config.ember else Color3.fromRGB(52, 48, 50), if hot then NEON else MATTE, parent)
		part.Size = Vector3.new(random:NextNumber(0.4, 1.3), random:NextNumber(0.4, 1), random:NextNumber(0.4, 1.3)) * (if hot then 0.45 else 1)
		local angle = random:NextNumber(0, 2 * math.pi)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		table.insert(rocks, {
			part = part,
			position = spot + out,
			speed = out * random:NextNumber(8, 28) + Vector3.yAxis * random:NextNumber(18, 46),
			turn = Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-9, 9), random:NextNumber(-9, 9)),
			angle = Vector3.zero,
		})
	end
	local elapsed = 0
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function(deltaTime)
		elapsed += deltaTime
		if elapsed > 2.2 or not parent.Parent then
			connection:Disconnect()
			for _, rock in rocks do
				rock.part:Destroy()
			end
			return
		end
		for _, rock in rocks do
			rock.speed += GRAVITY * deltaTime
			rock.position += rock.speed * deltaTime
			if rock.position.Y < spot.Y + 0.2 then
				rock.position = Vector3.new(rock.position.X, spot.Y + 0.2, rock.position.Z)
				rock.speed = rock.speed * Vector3.new(0.4, -0.25, 0.4)
				rock.turn *= 0.4
			end
			rock.angle += rock.turn * deltaTime
			rock.part.CFrame = CFrame.new(rock.position) * CFrame.Angles(rock.angle.X, rock.angle.Y, rock.angle.Z)
			rock.part.Transparency = math.clamp((elapsed - 1.7) / 0.5, 0, 1)
		end
	end)
end

-- Faíscas em risco, que sobem e caem.
local function sparks(part: Part, count: number, speed: number)
	newEmitter(part, {
		Texture = SPARKLE,
		Color = ColorSequence.new(Color3.fromRGB(255, 245, 210), EntranceConfig.impact.ember),
		LightEmission = 1,
		LightInfluence = 0,
		Brightness = 4,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Squash = NumberSequence.new(-1.6),
		Size = sequence({ { 0, 0.7, 0.3 }, { 1, 0 } }),
		Lifetime = NumberRange.new(0.5, 1.5),
		Speed = NumberRange.new(speed * 0.35, speed),
		SpreadAngle = Vector2.new(82, 82),
		EmissionDirection = Enum.NormalId.Top,
		Acceleration = GRAVITY * 0.7,
		Drag = 1.2,
	}):Emit(count)
end

local function dust(part: Part, count: number, speed: number, size: number)
	-- Rente ao chão, para todos os lados.
	newEmitter(part, {
		Texture = SMOKE,
		Color = ColorSequence.new(Color3.fromRGB(66, 62, 70), Color3.fromRGB(110, 106, 116)),
		LightInfluence = 0.6,
		Shape = Enum.ParticleEmitterShape.Cylinder,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		Lifetime = NumberRange.new(0.6, 1.4),
		Speed = NumberRange.new(speed * 0.5, speed),
		Drag = 3,
		Size = sequence({ { 0, size * 0.4 }, { 1, size, size * 0.3 } }),
		Transparency = sequence({ { 0, 0.2 }, { 0.4, 0.45 }, { 1, 1 } }),
	}):Emit(count)
end

-- Anel que cresce rente ao chão.
local function ring(spot: Vector3, width: number, color: Color3, parent: Instance)
	local count = 28
	local parts: { Part } = {}
	for _ = 1, count do
		local part = EffectParts.new(color, NEON, parent)
		part.CastShadow = false
		table.insert(parts, part)
	end
	task.spawn(function()
		local seconds, elapsed = 0.45, 0
		while elapsed < seconds and parent.Parent do
			elapsed += RunService.RenderStepped:Wait()
			local progress = math.min(elapsed / seconds, 1)
			local radius = width / 2 * (1 - (1 - progress) ^ 3)
			for index, part in parts do
				part.Size = Vector3.new(2 * math.pi * radius / count * 1.15, 0.25, 1.6 * (1 - progress) + 0.05)
				part.CFrame = CFrame.new(spot) * CFrame.Angles(0, index / count * 2 * math.pi, 0) * CFrame.new(0, 0.3, -radius)
				part.Transparency = progress ^ 2
			end
		end
		for _, part in parts do
			part:Destroy()
		end
	end)
end

local function soot(spot: Vector3, width: number, parent: Instance)
	local config = EntranceConfig.scorch
	local total = config.holdSeconds + config.fadeSeconds
	local part = newStage("EntranceScorch", Vector3.new(width * 0.35, 0.1, width * 0.35), CFrame.new(spot + Vector3.yAxis * 0.14), parent)
	newEmitter(part, {
		Texture = SMOKE,
		Color = ColorSequence.new(Color3.fromRGB(8, 7, 9)),
		LightInfluence = 0,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.002),
		SpreadAngle = Vector2.zero,
		Rotation = NumberRange.new(0, 360),
		Lifetime = NumberRange.new(total),
		Size = sequence({ { 0, width * 0.2 }, { 0.02, width * 0.38, width * 0.08 }, { 1, width * 0.38, width * 0.08 } }),
		Transparency = sequence({ { 0, 0.35 }, { config.holdSeconds / total, 0.4 }, { 1, 1 } }),
	}):Emit(14)
end

-- Marca queimada: fuligem macia e rachaduras em brasa, que esfriam. Some sozinha, mesmo depois da cena.
-- `floor`: altura do chão em volta, mais baixo que o círculo onde o jogador cai.
local function scorch(spot: Vector3, floor: number, parent: Instance)
	local config = EntranceConfig.scorch
	soot(spot, config.width, parent)
	soot(Vector3.new(spot.X, floor, spot.Z), config.floorWidth, parent)
	for index = 1, config.cracks do
		local angle = (index + random:NextNumber(-0.3, 0.3)) / config.cracks * 2 * math.pi
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local length = config.width * random:NextNumber(0.28, 0.5)
		local points = zigzag(spot + out * 0.6, spot + out * length, 1.1, 3)
		for step = 1, #points - 1 do
			local a = Vector3.new(points[step].X, spot.Y + 0.05, points[step].Z)
			local b = Vector3.new(points[step + 1].X, spot.Y + 0.05, points[step + 1].Z)
			local crack = EffectParts.new(Color3.fromRGB(255, 170, 70), NEON, parent)
			crack.CastShadow = false
			crack.Size = Vector3.new(0.2 * (1 - step / #points) + 0.04, 0.06, (b - a).Magnitude + 0.04)
			crack.CFrame = CFrame.lookAt((a + b) / 2, b)
			TweenService:Create(crack, TweenInfo.new(config.crackSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Color = Color3.fromRGB(16, 12, 12),
			}):Play()
			TweenService:Create(
				crack,
				TweenInfo.new(config.fadeSeconds, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, config.holdSeconds),
				{ Transparency = 1 }
			):Play()
		end
	end
end

local function flare(part: Part, color: Color3, brightness: number, seconds: number)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 60
	light.Brightness = brightness
	light.Parent = part
	TweenService:Create(light, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
end

-- O raio bate no chão.
function EntranceEffects.impact(spot: Vector3, floor: number, parent: Instance)
	local config = EntranceConfig.impact
	local part = newStage("EntranceImpact", Vector3.new(3, 0.5, 3), CFrame.new(spot + Vector3.yAxis * 0.4), parent)
	flare(part, config.light, 8, 1.2)
	sparks(part, config.sparks, 75)
	dust(part, 34, 70, 9)
	ring(spot, config.width, config.light, parent)
	throwRocks(spot, parent)
	scorch(spot, floor, parent)
end

-- Fios de fumaça que sobem da marca durante a pose.
function EntranceEffects.smolder(spot: Vector3, seconds: number, parent: Instance)
	local size = EntranceConfig.scorch.width * 0.5
	local part = newStage("EntranceSmolder", Vector3.new(size, 0.2, size), CFrame.new(spot + Vector3.yAxis * 0.3), parent)
	local smoke = newEmitter(part, {
		Texture = SMOKE,
		Color = ColorSequence.new(Color3.fromRGB(70, 68, 78)),
		LightInfluence = 0.5,
		Rate = 9,
		Lifetime = NumberRange.new(1.2, 2.2),
		Speed = NumberRange.new(1.5, 3),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-25, 25),
		Size = NumberSequence.new(0.8, 3),
		Transparency = sequence({ { 0, 1 }, { 0.2, 0.7 }, { 1, 1 } }),
	})
	local embers = newEmitter(part, {
		Texture = SPARKLE,
		Color = ColorSequence.new(EntranceConfig.impact.ember),
		LightEmission = 1,
		LightInfluence = 0,
		Brightness = 3,
		Rate = 26,
		Lifetime = NumberRange.new(0.8, 1.8),
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(25, 25),
		Size = sequence({ { 0, 0.22, 0.1 }, { 1, 0 } }),
	})
	smoke.Enabled, embers.Enabled = true, true
	task.delay(seconds, function()
		smoke.Enabled, embers.Enabled = false, false
	end)
end

return EntranceEffects
