--!strict
-- O vampiro do Eclipse, montado com peças e articulado: `pose` recebe os graus de cada osso. A frente é -Z e a base, Y = 0.
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local rgb = Color3.fromRGB
local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

local SUIT = rgb(76, 62, 112)
local PANTS = rgb(58, 48, 86)
local HAIR = rgb(34, 28, 48)
local CAPE = rgb(82, 56, 128)
local LINING = rgb(200, 30, 55)
local SKIN = rgb(214, 204, 236)
local SKIN_DARK = rgb(180, 166, 210)
local SHIRT = rgb(240, 236, 246)
local GOLD = rgb(255, 200, 70)
local EYES = rgb(255, 40, 40)

export type Pose = { [string]: Vector3 } -- graus de cada osso: X positivo leva um braço para a frente e o tronco para trás
export type Vampire = {
	folder: Folder,
	pose: (base: CFrame, pose: Pose, lift: number) -> (),
	getHead: () -> BasePart,
}
type Bone = { name: string, parent: string?, at: Vector3 }

-- Em ordem: o pai sempre antes. `at`: a junta, a partir da junta do pai.
local BONES: { Bone } = {
	{ name = "Hips", at = Vector3.new(0, 2.5, 0) },
	{ name = "Chest", parent = "Hips", at = Vector3.new(0, 0.1, 0) },
	{ name = "Head", parent = "Chest", at = Vector3.new(0, 2.2, 0) },
	{ name = "LeftArm", parent = "Chest", at = Vector3.new(-1.2, 1.85, 0) },
	{ name = "LeftHand", parent = "LeftArm", at = Vector3.new(0, -1.1, 0) },
	{ name = "RightArm", parent = "Chest", at = Vector3.new(1.2, 1.85, 0) },
	{ name = "RightHand", parent = "RightArm", at = Vector3.new(0, -1.1, 0) },
	{ name = "LeftLeg", parent = "Hips", at = Vector3.new(-0.46, 0, 0) },
	{ name = "RightLeg", parent = "Hips", at = Vector3.new(0.46, 0, 0) },
	{ name = "Cape1", parent = "Chest", at = Vector3.new(0, 2, 0.6) },
	{ name = "Cape2", parent = "Cape1", at = Vector3.new(0, -1.35, 0) },
	{ name = "Cape3", parent = "Cape2", at = Vector3.new(0, -1.35, 0) },
}

local VampireModel = {}

local function turn(x: number, y: number, z: number): CFrame
	return CFrame.fromEulerAnglesYXZ(math.rad(x), math.rad(y), math.rad(z))
end

function VampireModel.create(parent: Instance): Vampire
	local folder = Instance.new("Folder")
	folder.Name = "Vampire"
	local parts: { BasePart } = {}
	local bones: { string } = {}
	local offsets: { CFrame } = {}

	local function add(bone: string, color: Color3, size: Vector3, offset: CFrame, material: Enum.Material?, shape: Enum.PartType?): Part
		local part = EffectParts.new(color, material or SMOOTH, folder)
		part.Size = size
		part.CastShadow = size.X * size.Y > 1
		if shape then
			part.Shape = shape
		end
		table.insert(parts, part)
		table.insert(bones, bone)
		table.insert(offsets, offset)
		return part
	end
	local function box(bone: string, color: Color3, size: Vector3, x: number, y: number, z: number)
		return add(bone, color, size, CFrame.new(x, y, z))
	end

	-- Tronco: colete, camisa, laço e medalhão.
	box("Chest", SUIT, Vector3.new(1.9, 1.15, 1), 0, 1.45, 0)
	box("Chest", SUIT, Vector3.new(1.65, 1.05, 0.9), 0, 0.45, 0)
	box("Chest", LINING, Vector3.new(1.72, 0.26, 0.98), 0, 0.02, 0)
	add("Chest", GOLD, Vector3.new(0.36, 0.3, 0.12), CFrame.new(0, 0.02, -0.5))
	box("Chest", SHIRT, Vector3.new(0.72, 1.6, 0.1), 0, 1.15, -0.5)
	for _, side in { -1, 1 } do
		add("Chest", LINING, Vector3.new(0.34, 1.5, 0.12), CFrame.new(side * 0.42, 1.2, -0.52) * turn(0, 0, side * 9)) -- lapela
		add("Chest", LINING, Vector3.new(0.4, 0.3, 0.14), CFrame.new(side * 0.22, 1.82, -0.58) * turn(0, 0, side * 18)) -- laço
		-- Gola alta, aberta para fora.
		add("Chest", CAPE, Vector3.new(0.14, 1.5, 1.15), CFrame.new(side * 1, 2.55, 0.22) * turn(0, side * 14, side * -20))
		add("Chest", LINING, Vector3.new(0.1, 1.36, 1), CFrame.new(side * 0.9, 2.55, 0.2) * turn(0, side * 14, side * -20))
	end
	add("Chest", GOLD, Vector3.new(0.12, 0.4, 0.4), CFrame.new(0, 1.42, -0.6) * turn(0, 90, 0), nil, Enum.PartType.Cylinder)
	add("Chest", EYES, Vector3.new(0.16, 0.22, 0.22), CFrame.new(0, 1.42, -0.6) * turn(0, 90, 0), NEON, Enum.PartType.Cylinder)
	add("Chest", CAPE, Vector3.new(1.9, 1.5, 0.14), CFrame.new(0, 2.55, 0.78) * turn(12, 0, 0))
	add("Chest", LINING, Vector3.new(1.7, 1.36, 0.1), CFrame.new(0, 2.55, 0.68) * turn(12, 0, 0))

	-- Cabeça: queixo fino, orelhas pontudas, sobrancelhas bravas e presas.
	box("Head", SKIN, Vector3.new(1.4, 1.05, 1.25), 0, 0.95, 0)
	box("Head", SKIN, Vector3.new(1.05, 0.5, 1.05), 0, 0.28, -0.04)
	add("Head", SKIN_DARK, Vector3.new(0.22, 0.42, 0.24), CFrame.new(0, 0.72, -0.68) * turn(-14, 0, 0))
	box("Head", HAIR, Vector3.new(1.52, 0.42, 1.4), 0, 1.6, 0.04)
	box("Head", HAIR, Vector3.new(1.5, 1.15, 0.4), 0, 1.02, 0.52)
	add("Head", HAIR, Vector3.new(0.52, 0.52, 0.12), CFrame.new(0, 1.42, -0.63) * turn(0, 0, 45)) -- bico de viúva
	add("Head", HAIR, Vector3.new(1.1, 0.3, 0.9), CFrame.new(0, 1.86, 0.16) * turn(10, 0, 0))
	box("Head", rgb(60, 12, 30), Vector3.new(0.62, 0.2, 0.08), 0, 0.3, -0.56)
	for _, side in { -1, 1 } do
		add("Head", EYES, Vector3.new(0.34, 0.2, 0.08), CFrame.new(side * 0.34, 0.95, -0.62) * turn(0, 0, side * 12), NEON)
		add("Head", HAIR, Vector3.new(0.5, 0.13, 0.1), CFrame.new(side * 0.34, 1.16, -0.64) * turn(0, 0, side * 22))
		box("Head", SHIRT, Vector3.new(0.13, 0.28, 0.1), side * 0.2, 0.2, -0.6)
		add("Head", HAIR, Vector3.new(0.12, 0.6, 0.4), CFrame.new(side * 0.72, 1.15, -0.1)) -- costeleta
		add("Head", SKIN, Vector3.new(0.14, 0.8, 0.4), CFrame.new(side * 0.86, 1.05, 0.12) * turn(-24, 0, side * -22))
	end

	for side, name in { [-1] = "Left", [1] = "Right" } do
		local arm, hand, leg = name .. "Arm", name .. "Hand", name .. "Leg"
		box(arm, SUIT, Vector3.new(0.72, 0.5, 0.82), 0, -0.05, 0)
		box(arm, SUIT, Vector3.new(0.58, 1.05, 0.66), 0, -0.6, 0)
		box(hand, SUIT, Vector3.new(0.52, 0.8, 0.6), 0, -0.36, 0)
		box(hand, SHIRT, Vector3.new(0.6, 0.18, 0.68), 0, -0.82, 0)
		box(hand, SKIN, Vector3.new(0.42, 0.42, 0.5), 0, -1.1, 0)
		for finger = -1, 1 do
			add(hand, HAIR, Vector3.new(0.12, 0.38, 0.12), CFrame.new(-side * 0.06, -1.44, finger * 0.18) * turn(finger * -10, 0, side * -8))
		end
		box(leg, PANTS, Vector3.new(0.72, 2.1, 0.78), 0, -1.05, 0)
		box(leg, HAIR, Vector3.new(0.78, 0.4, 1.2), 0, -2.3, -0.18)
	end

	-- Capa em três gomos, com pontas de morcego.
	for index, width in { 2.1, 2.7, 3.2 } do
		local bone = `Cape{index}`
		box(bone, CAPE, Vector3.new(width, 1.45, 0.12), 0, -0.68, 0.06)
		box(bone, LINING, Vector3.new(width - 0.16, 1.45, 0.08), 0, -0.68, -0.03)
	end
	for tip = -1, 1 do
		add("Cape3", CAPE, Vector3.new(0.76, 0.76, 0.12), CFrame.new(tip * 1.06, -1.38, 0.06) * turn(0, 0, 45))
	end

	local head = parts[1]
	for index, bone in bones do
		if bone == "Head" then
			head = parts[index]
			break
		end
	end
	folder.Parent = parent

	local cframes: { CFrame } = table.create(#parts)
	local function pose(base: CFrame, angles: Pose, lift: number)
		local placed: { [string]: CFrame } = {}
		for _, bone in BONES do
			local from = if bone.parent then placed[bone.parent] else base + Vector3.yAxis * lift
			local angle = angles[bone.name]
			local frame = from * CFrame.new(bone.at)
			placed[bone.name] = if angle then frame * turn(angle.X, angle.Y, angle.Z) else frame
		end
		for index, bone in bones do
			cframes[index] = placed[bone] * offsets[index]
		end
		workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end

	return {
		folder = folder,
		pose = pose,
		getHead = function()
			return head
		end,
	}
end

return VampireModel
