--!strict
-- O Cervo Celestial das cenas (DeerScene): uma cópia do modelo que trota, mexe a cabeça e deixa um rastro verde com
-- folhas caindo. Usa as peças com nome de ModelShapes (Head, LegFront, LegBack e Tail).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeerConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("DeerConfig"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local COLORS = DeerConfig.colors
local LEAVES = DeerConfig.leaves
-- Onde cada parte gira, no modelo de tamanho normal. As pernas têm um lado: o X vem da própria peça.
local HEAD = Vector3.new(0, 2.7, -1.1)
local TAIL = Vector3.new(0, 2.7, 1.7)
local LEGS = { LegFront = Vector3.new(0.42, 1.85, -0.95), LegBack = Vector3.new(0.42, 1.85, 1.3) }

type Piece = { part: BasePart, offset: CFrame, name: string, side: number }
type Leaf = { part: Part, velocity: Vector3, spin: Vector3, age: number, turn: CFrame }

export type Body = {
	cframe: CFrame, -- no chão, embaixo do meio do corpo; a frente é -Z
	stride: number, -- 0 = parado, 1 = trote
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

local function around(pivot: Vector3, turn: CFrame): CFrame
	return CFrame.new(pivot) * turn * CFrame.new(-pivot)
end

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
	model:PivotTo(CFrame.identity)
	local pieces: { Piece } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			table.insert(pieces, { part = part, offset = part.CFrame, name = part.Name, side = math.sign(part.Position.X) })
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
	local phase, shownStride, shownHead, shownYaw = 0, 0, 0, 0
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
		shownStride += (body.stride - shownStride) * ease
		shownHead += (body.head - shownHead) * ease
		shownYaw += (body.headYaw - shownYaw) * ease
		phase = (phase + dt * DeerConfig.trot.hertz * 2 * math.pi) % (2 * math.pi)
		local breath = math.sin(os.clock() * 2)
		local bob = math.abs(math.sin(phase)) * DeerConfig.trot.bob * shownStride * scale
		local frame = body.cframe * CFrame.new(0, bob, 0)
		local head = around(HEAD * scale, CFrame.Angles(math.rad(shownHead + breath * 1.5 + math.sin(phase * 2) * 4 * shownStride), math.rad(shownYaw), 0))
		local tail = around(TAIL * scale, CFrame.Angles(0, math.sin(os.clock() * 6) * 0.3, 0))
		local swing = math.rad(DeerConfig.trot.legDegrees) * shownStride
		for _, piece in pieces do
			local turn = CFrame.identity
			local leg = LEGS[piece.name]
			if leg then
				-- No trote, as pernas andam em diagonal.
				local offbeat = if (piece.name == "LegFront") == (piece.side > 0) then 0 else math.pi
				turn = around(leg * Vector3.new(piece.side, 1, 1) * scale, CFrame.Angles(math.sin(phase + offbeat) * swing, 0, 0))
			elseif piece.name == "Head" then
				turn = head
			elseif piece.name == "Tail" then
				turn = tail
			end
			piece.part.CFrame = frame * turn * piece.offset
		end
		anchor.CFrame = frame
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
			piece.part.Transparency = if value then 0 else 1
		end
	end

	function body.getHead(): Vector3
		return (body.cframe * around(HEAD * scale, CFrame.Angles(math.rad(shownHead), math.rad(shownYaw), 0))):PointToWorldSpace(
			Vector3.new(0, 4.3, -2) * scale
		)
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
