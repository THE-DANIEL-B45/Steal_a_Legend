--!strict
-- O Cervo Celestial das cenas (DeerScene): uma cópia do modelo que galopa, anda, mexe a cabeça (DeerMotion) e deixa um
-- rastro verde com folhas caindo. Se o modelo da artista não carregou, os blocos de ModelShapes só deslizam.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureRig = require(Shared:WaitForChild("CreatureRig"))
local DeerConfig = require(Shared:WaitForChild("Config"):WaitForChild("DeerConfig"))
local DeerMotion = require(script.Parent:WaitForChild("DeerMotion"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local COLORS = DeerConfig.colors
local LEAVES = DeerConfig.leaves
local GAIT = DeerConfig.gait
local FOREHEAD = Vector3.new(0, 0.1, -0.25) -- a partir da junta da cabeça, na unidade do Blender
local BLOCK_FOREHEAD = Vector3.new(0, 4.3, -2) -- no modelo de blocos, em studs

type Piece = { part: BasePart, transparency: number }
type Leaf = { part: Part, velocity: Vector3, spin: Vector3, age: number, turn: CFrame }

export type Body = {
	cframe: CFrame, -- no chão, embaixo do meio do corpo; a frente é -Z
	stride: number, -- 0 = parado, até 0.7 = passo, 1 = galope
	head: number, -- graus; negativo abaixa
	headYaw: number, -- graus; positivo olha para a esquerda dele
	trailing: boolean, -- rastro e folhas
	step: (dt: number) -> (),
	setVisible: (visible: boolean) -> (),
	getHead: () -> Vector3,
	destroy: () -> (),
}

local DeerBody = {}

local random = Random.new()

local function newTrail(anchor: Part, height: number, half: number, seconds: number): Trail
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, height - half, 0), Vector3.new(0, height + half, 0)
	a.Parent, b.Parent = anchor, anchor
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = a, b
	trail.Color = ColorSequence.new(COLORS.glow, COLORS.trail)
	trail.Transparency = NumberSequence.new(0.25, 1)
	trail.WidthScale = NumberSequence.new(1, 0.15)
	trail.Lifetime = seconds
	trail.LightEmission = 0.15
	trail.LightInfluence = 0
	trail.FaceCamera = true
	trail.Parent = anchor
	return trail
end

function DeerBody.create(parent: Instance): Body
	local source = ReplicatedStorage:WaitForChild("CreatureModels"):WaitForChild(DeerConfig.creatureId) :: Model
	local model = source:Clone()
	local scale = DeerConfig.scale
	model:ScaleTo(scale)
	local rig = if model:GetAttribute("Rig") then CreatureRig.get(DeerConfig.creatureId) else nil
	local unit = if rig then CreatureRig.getScale(rig, model) else scale
	local pieces: { Piece } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			table.insert(pieces, { part = part, transparency = part.Transparency })
		end
	end
	model.Parent = parent

	local anchor = EffectParts.new(Color3.new(), Enum.Material.SmoothPlastic, parent)
	anchor.Size = Vector3.one * 0.1
	anchor.Transparency = 1
	local trails = { newTrail(anchor, 1.1 * scale, 0.75 * scale, 1.8), newTrail(anchor, 2.6 * scale, 0.35 * scale, 1.3) }
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkles.Color = ColorSequence.new(COLORS.glow, COLORS.trail)
	sparkles.LightEmission = 0.5
	sparkles.Size = NumberSequence.new(0.7, 0)
	sparkles.Lifetime = NumberRange.new(0.6, 1.5)
	sparkles.Speed = NumberRange.new(1, 4)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Rate = 45
	sparkles.Parent = anchor
	local light = Instance.new("PointLight")
	light.Color = COLORS.trail
	light.Range = 16
	light.Brightness = 0.35
	light.Parent = anchor

	local body = { cframe = CFrame.new(0, -500, 0), stride = 0, head = 0, headYaw = 0, trailing = true } :: any
	local motion: DeerMotion.Motion =
		{ idle = 0, gallop = 0, walk = 0, walking = 0, galloping = 0, reach = GAIT.reach[1], head = 0, headYaw = 0 }
	local shownSpeed = 0 -- na unidade do Blender por segundo
	local lastPosition: Vector3? = nil
	local leaves: { Leaf } = {}
	local leafDebt = 0
	local visible = true

	local function dropLeaf()
		local size = random:NextNumber(0.28, 0.6)
		local part = EffectParts.new(COLORS.leaves[random:NextInteger(1, #COLORS.leaves)], Enum.Material.SmoothPlastic, parent)
		part.Size = Vector3.new(size, 0.06, size * 0.6)
		part.CastShadow = false
		local spread = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(0.6, 3.4), random:NextNumber(-1.6, 1.6)) * scale
		local turn = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6))
		part.CFrame = CFrame.new(body.cframe:PointToWorldSpace(spread)) * turn
		table.insert(leaves, {
			part = part,
			velocity = Vector3.new(random:NextNumber(-2, 2), random:NextNumber(-3.5, -1), random:NextNumber(-2, 2)),
			spin = Vector3.new(random:NextNumber(-3, 3), random:NextNumber(-3, 3), random:NextNumber(-3, 3)),
			age = 0,
			turn = turn,
		})
	end

	local function moveLeaves(dt: number)
		leafDebt += if body.trailing and visible then dt / LEAVES.everySeconds else 0
		while leafDebt >= 1 do
			leafDebt -= 1
			if #leaves < LEAVES.limit then
				dropLeaf()
			end
		end
		for index = #leaves, 1, -1 do
			local leaf = leaves[index]
			leaf.age += dt
			if leaf.age >= LEAVES.seconds then
				leaf.part:Destroy()
				leaves[index] = leaves[#leaves]
				leaves[#leaves] = nil
			else
				local sway = Vector3.new(math.sin(leaf.age * 4 + leaf.spin.X), 0, math.cos(leaf.age * 3 + leaf.spin.Y)) * 1.5
				leaf.turn *= CFrame.Angles(leaf.spin.X * dt, leaf.spin.Y * dt, leaf.spin.Z * dt)
				leaf.part.CFrame = CFrame.new(leaf.part.Position + (leaf.velocity + sway) * dt) * leaf.turn
				leaf.part.Transparency = math.max(0, leaf.age / LEAVES.seconds * 2 - 1)
			end
		end
	end

	function body.step(dt: number)
		local ease = 1 - math.exp(-7 * dt)
		local position = body.cframe.Position
		if lastPosition and dt > 0 then
			-- Um corte da cena não é velocidade.
			local speed = math.min((position - lastPosition).Magnitude / dt / unit, GAIT.maxSpeed)
			shownSpeed += (speed - shownSpeed) * ease
		end
		lastPosition = position
		local galloping = body.stride >= 1
		motion.walking += ((if body.stride > 0 and not galloping then 1 else 0) - motion.walking) * ease
		motion.galloping += ((if galloping then 1 else 0) - motion.galloping) * ease
		motion.head += (body.head - motion.head) * ease
		motion.headYaw += (body.headYaw - motion.headYaw) * ease
		motion.idle += dt
		motion.gallop += dt * GAIT.gallopSpeed
		-- O passo acompanha o chão, para os cascos não deslizarem; ao girar no lugar, ele marca passo.
		local pace = math.max(shownSpeed, GAIT.minSpeed)
		motion.reach = math.clamp(GAIT.reach[1] + (pace - GAIT.minSpeed) * GAIT.reachPerSpeed, GAIT.reach[1], GAIT.reach[2])
		motion.walk = (motion.walk + dt * pace / DeerMotion.getCycleLength(motion.reach)) % 1

		model:PivotTo(body.cframe)
		if rig then
			CreatureRig.apply(rig, model, DeerMotion.getPose(rig, motion))
		end
		anchor.CFrame = body.cframe
		for _, trail in trails do
			trail.Enabled = body.trailing and visible
		end
		sparkles.Enabled = visible
		moveLeaves(dt)
	end

	function body.setVisible(value: boolean)
		visible = value
		light.Enabled = value
		for _, piece in pieces do
			piece.part.Transparency = if value then piece.transparency else 1
		end
	end

	function body.getHead(): Vector3
		if not rig then
			return body.cframe:PointToWorldSpace(BLOCK_FOREHEAD * scale)
		end
		local pose = DeerMotion.getPose(rig, motion)
		local at = pose.Body * pose.Chest * pose.Neck * pose.Head * FOREHEAD
		return body.cframe:PointToWorldSpace(at * unit)
	end

	function body.destroy()
		model:Destroy()
		anchor:Destroy()
		for _, leaf in leaves do
			leaf.part:Destroy()
		end
		table.clear(leaves)
	end
	return body
end

return DeerBody
