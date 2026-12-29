--!strict
-- Aura de fogo de quem joga o ritmo da esteira, de qualquer jogador: cresce e muda de cor a cada nível (AuraConfig).
-- O servidor publica o multiplicador em `TreadmillBonus` (SpeedService); o nível sai dele.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local AuraConfig = require(Config:WaitForChild("AuraConfig"))
local RhythmConfig = require(Config:WaitForChild("RhythmConfig"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local FIRE = "rbxasset://textures/particles/smoke_main.dds" -- com brilho e estas cores, parece fogo melhor que a de fogo
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local WHITE = Color3.new(1, 1, 1)
local QUARTER_CURVE = 0.5523 -- quatro curvas com esta tensão formam um círculo
local FADE_SECONDS = 1.3 -- para as últimas chamas se apagarem
local BOLT_POINTS = 5
local BOLT_SECONDS = 0.07 -- cada desenho do raio

type Orbit = { top: Attachment, bottom: Attachment, phase: number }
type Bolt = { points: { Attachment }, beams: { Beam }, redrawAt: number }
type View = {
	level: number,
	folder: Folder,
	stage: Part, -- em volta do corpo
	spin: Part, -- nos pés, girando
	orbits: { Orbit },
	bolts: { Bolt },
	color: Color3,
}

local PerfectionAura = {}

local random = Random.new()
local views: { [Player]: View } = {}

local function toSequence(colors: { Color3 }): ColorSequence
	local keys = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

local function newPart(name: string, size: Vector3, parent: Instance): Part
	local part = EffectParts.new(WHITE, Enum.Material.SmoothPlastic, parent)
	part.Name = name
	part.Transparency = 1
	part.CastShadow = false
	part.Size = size
	return part
end

local function newPoint(parent: Instance, cframe: CFrame): Attachment
	local point = Instance.new("Attachment")
	point.CFrame = cframe
	point.Parent = parent
	return point
end

local function newBeam(from: Attachment, to: Attachment, color: ColorSequence, width: number, transparency: NumberSequence): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = from, to
	beam.Color = color
	beam.Width0, beam.Width1 = width, width
	beam.Transparency = transparency
	beam.FaceCamera = true
	beam.LightEmission = 0.6
	beam.LightInfluence = 0
	beam.Brightness = 1.2
	beam.Segments = 1
	beam.Parent = from
	return beam
end

local function addFlames(stage: Part, colors: ColorSequence, size: number, rate: number)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = FIRE
	emitter.Color = colors
	emitter.Rate = rate
	emitter.Lifetime = NumberRange.new(0.45, 0.85)
	emitter.Speed = NumberRange.new(size * 1.6, size * 2.8)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.SpreadAngle = Vector2.new(12, 12)
	emitter.Rotation = NumberRange.new(-180, 180)
	emitter.RotSpeed = NumberRange.new(-50, 50)
	emitter.LightEmission = 0.4
	emitter.Brightness = AuraConfig.flameBrightness
	emitter.LightInfluence = 0
	emitter.LockedToPart = true
	emitter.ZOffset = -AuraConfig.behind
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, size * 0.6),
		NumberSequenceKeypoint.new(0.3, size),
		NumberSequenceKeypoint.new(1, size * 0.15),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.15, AuraConfig.flameTransparency),
		NumberSequenceKeypoint.new(0.6, AuraConfig.flameTransparency + 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = stage
end

local function addSparks(stage: Part, color: Color3, rate: number)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = SPARKLE
	emitter.Color = ColorSequence.new(WHITE, color)
	emitter.Rate = rate
	emitter.Lifetime = NumberRange.new(0.6, 1.3)
	emitter.Speed = NumberRange.new(4, 9)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.SpreadAngle = Vector2.new(35, 35)
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.ZOffset = -AuraConfig.behind
	emitter.Size = NumberSequence.new(0.3, 0)
	emitter.Parent = stage
end

-- Círculo deitado, de quatro feixes.
local function addCircle(parent: Part, height: number, radius: number, color: Color3, width: number, flat: boolean)
	local points = {}
	for index = 1, 4 do
		points[index] = newPoint(parent, CFrame.new(0, height, 0) * CFrame.Angles(0, index * math.pi / 2, 0) * CFrame.new(0, 0, radius))
	end
	for index, point in points do
		local beam = newBeam(point, points[index % 4 + 1], ColorSequence.new(color), width, NumberSequence.new(0.15))
		beam.CurveSize0, beam.CurveSize1 = radius * QUARTER_CURVE, radius * QUARTER_CURVE
		beam.Segments = 12
		beam.FaceCamera = true
		if flat then
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(0.5, 0.6),
				NumberSequenceKeypoint.new(1, 0.1),
			})
		end
	end
end

local function addRays(spin: Part, count: number, radius: number, color: Color3)
	for index = 1, count do
		local turn = CFrame.Angles(0, index / count * math.pi * 2, 0)
		local height = AuraConfig.rayHeight * (if index % 2 == 0 then 1 else 0.65)
		local bottom = newPoint(spin, turn * CFrame.new(0, 0, radius))
		local top = newPoint(spin, turn * CFrame.new(0, height, radius * 1.35))
		local beam = newBeam(bottom, top, ColorSequence.new(color), 0.6, NumberSequence.new(0.75, 1))
		beam.Width1 = 1.2
	end
end

local function addOrbits(stage: Part, count: number, color: Color3): { Orbit }
	local orbits = {}
	for index = 1, count do
		local top, bottom = newPoint(stage, CFrame.identity), newPoint(stage, CFrame.identity)
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = top, bottom
		trail.Color = ColorSequence.new(WHITE, color)
		trail.Transparency = NumberSequence.new(0.1, 1)
		trail.WidthScale = NumberSequence.new(1, 0)
		trail.Lifetime = 0.45
		trail.MinLength = 0.05
		trail.LightEmission = 0.6
		trail.LightInfluence = 0
		trail.Brightness = 1.5
		trail.Parent = stage
		table.insert(orbits, { top = top, bottom = bottom, phase = index / count * math.pi * 2 })
	end
	return orbits
end

local function addBolts(stage: Part, count: number, color: Color3): { Bolt }
	local bolts = {}
	for _ = 1, count do
		local points, beams = {}, {}
		for index = 1, BOLT_POINTS do
			points[index] = newPoint(stage, CFrame.identity)
			if index > 1 then
				local beam = newBeam(points[index - 1], points[index], ColorSequence.new(WHITE, color), 0.22, NumberSequence.new(0))
				beam.Enabled = false
				table.insert(beams, beam)
			end
		end
		table.insert(bolts, { points = points, beams = beams, redrawAt = 0 })
	end
	return bolts
end

local function create(level: number): View
	local aura = AuraConfig.levels[level]
	local color = aura.flames[2]
	local folder = Instance.new("Folder")
	folder.Name = "PerfectionAura"
	local stage = newPart("Stage", Vector3.new(2.6 + level * 0.25, 3.4, 1.8 + level * 0.2), folder)
	local spin = newPart("Spin", Vector3.one * 0.2, folder)
	addFlames(stage, toSequence(aura.flames), aura.flameSize, aura.flameRate)
	addFlames(stage, ColorSequence.new(aura.core, aura.flames[1]), aura.flameSize * 0.55, aura.flameRate * 0.5)
	addSparks(stage, aura.sparks, aura.sparkRate)

	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = aura.light.brightness
	light.Range = aura.light.range
	light.Shadows = false
	light.Parent = stage

	if aura.ring then
		addCircle(spin, 0.15, aura.ring, color, 0.45, true)
		addCircle(spin, 0.15, aura.ring * 0.78, aura.core, 0.16, true)
	end
	if aura.rays then
		addRays(spin, aura.rays, aura.ring or 3, color)
	end
	if aura.halo then
		addCircle(stage, 4.1, 1.25, aura.flames[2], 0.3, false)
		addCircle(stage, 4.1, 1.25, aura.core, 0.12, false)
	end
	return {
		level = level,
		folder = folder,
		stage = stage,
		spin = spin,
		orbits = addOrbits(stage, aura.orbits or 0, color),
		bolts = addBolts(stage, aura.bolts or 0, color),
		color = color,
	}
end

-- As chamas que já saíram terminam de subir; o resto some na hora.
local function remove(owner: Player)
	local view = views[owner]
	if not view then
		return
	end
	views[owner] = nil
	for _, object in view.folder:GetDescendants() do
		if object:IsA("ParticleEmitter") or object:IsA("Beam") or object:IsA("Trail") or object:IsA("PointLight") then
			object.Enabled = false
		end
	end
	Debris:AddItem(view.folder, FADE_SECONDS)
end

local function drawBolt(bolt: Bolt, now: number)
	if now < bolt.redrawAt then
		return
	end
	-- Estala por uns instantes e descansa.
	local visible = random:NextNumber() < 0.55
	bolt.redrawAt = now + (if visible then BOLT_SECONDS else random:NextNumber(0.08, 0.3))
	for _, beam in bolt.beams do
		beam.Enabled = visible
	end
	if not visible then
		return
	end
	local angle = random:NextNumber(0, math.pi * 2)
	local turn = random:NextNumber(-1.4, 1.4)
	local from, to = random:NextNumber(-2.8, -1), random:NextNumber(0.8, 3.4)
	for index, point in bolt.points do
		local along = (index - 1) / (BOLT_POINTS - 1)
		local radius = random:NextNumber(1.7, 2.7)
		local at = angle + turn * along
		point.Position = Vector3.new(math.cos(at) * radius, from + (to - from) * along, math.sin(at) * radius)
	end
end

local function draw(view: View, humanoid: Humanoid, root: BasePart, now: number)
	local feet = root.Size.Y / 2 + humanoid.HipHeight + (if humanoid.RigType == Enum.HumanoidRigType.R6 then 2 else 0)
	view.stage.CFrame = CFrame.new(root.Position)
	view.spin.CFrame = CFrame.new(root.Position - Vector3.yAxis * feet) * CFrame.Angles(0, now * AuraConfig.spinSpeed, 0)
	for index, orbit in view.orbits do
		local direction = if index % 2 == 0 then -1 else 1
		local angle = now * AuraConfig.orbitSpeed * direction + orbit.phase
		local height = math.sin(now * 1.7 + orbit.phase * 2) * 2.3
		local position = Vector3.new(math.cos(angle) * 2.5, height, math.sin(angle) * 2.5)
		orbit.top.Position = position + Vector3.yAxis * 0.22
		orbit.bottom.Position = position - Vector3.yAxis * 0.22
	end
	for _, bolt in view.bolts do
		drawBolt(bolt, now)
	end
end

local function getLevel(owner: Player): number
	local bonus = owner:GetAttribute("TreadmillBonus")
	local found = 0
	for index, level in RhythmConfig.levels do
		if type(bonus) == "number" and bonus >= level.multiplier then
			found = index
		end
	end
	return found
end

local function update()
	local camera = Workspace.CurrentCamera
	local now = os.clock()
	for _, owner in Players:GetPlayers() do
		local level = getLevel(owner)
		local character = owner.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			level == 0
			or not humanoid
			or humanoid.Health <= 0
			or not root
			or not root:IsA("BasePart")
			or not camera
			or (camera.CFrame.Position - root.Position).Magnitude > AuraConfig.maxDistance
		then
			remove(owner)
			continue
		end
		local view = views[owner]
		if not view or view.level ~= level then
			local rose = level > (if view then view.level else 0)
			remove(owner)
			view = create(level)
			views[owner] = view
			draw(view, humanoid, root, now)
			view.folder.Parent = Workspace
			if rose then
				EffectParts.burst(root.Position, view.color, 10 + level * 6, 5 + level * 1.5)
			end
		end
		draw(view, humanoid, root, now)
	end
end

function PerfectionAura.start()
	RunService.RenderStepped:Connect(update)
	Players.PlayerRemoving:Connect(remove)
end

return PerfectionAura
