--!strict
-- A mão gigante de Zeus e o raio que ela lança, na cena de entrada (Entrance). Feitos de peças simples.
-- No braço, -Z vai do cotovelo para os dedos, e o raio atravessa o punho em Y.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EntranceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EntranceConfig"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local EntranceRift = require(script.Parent:WaitForChild("EntranceRift"))

local CONFIG = EntranceConfig.zeus
local MATTE, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local GRIP = Vector3.new(-1.2, 0, -31.2) -- onde o raio passa
-- Raio em zigue-zague, desenhado em X e Y, com a ponta embaixo.
local SHAPE = {
	Vector2.new(-1, 20),
	Vector2.new(6, 20),
	Vector2.new(1.5, 4.5),
	Vector2.new(6.5, 4.5),
	Vector2.new(-4, -20),
	Vector2.new(-0.5, -1),
	Vector2.new(-6, -1),
}
local FACES = { { 1, 2, 3 }, { 1, 3, 7 }, { 7, 3, 6 }, { 3, 4, 6 }, { 4, 5, 6 } }

-- O mesmo desenho, com a borda `margin` para fora.
local function expand(margin: number): { Vector2 }
	local result = {}
	for index, point in SHAPE do
		local before, after = SHAPE[(index - 2) % #SHAPE + 1], SHAPE[index % #SHAPE + 1]
		local a, b = (point - before).Unit, (after - point).Unit
		local out = Vector2.new(-a.Y, a.X) + Vector2.new(-b.Y, b.X) -- os pontos seguem no sentido horário
		table.insert(result, point + (if out.Magnitude > 0.2 then out.Unit else out) * margin * 1.3)
	end
	return result
end

export type Pose = { elbow: Vector3, direction: Vector3 }
export type Hand = {
	-- `grip`: 1 = punho fechado, 0 = aberta. Devolve onde fica o raio na mão.
	set: (from: Pose, to: Pose, amount: number, shake: Vector3, grip: number) -> CFrame,
}
export type Bolt = {
	set: (cframe: CFrame, scale: number) -> (),
	destroy: () -> (),
}

local ZeusHand = {}

-- `frame`: a do rasgo. `scale`: outro tamanho (EventScene).
function ZeusHand.create(frame: CFrame, parent: Instance, scale: number?): Hand
	local SCALE = scale or CONFIG.scale
	local folder = Instance.new("Folder")
	folder.Name = "ZeusHand"

	local fixed: { { part: Part, offset: CFrame } } = {}
	local function add(shape: Enum.PartType, size: Vector3, offset: CFrame, color: Color3): Part
		local part = EffectParts.new(color, MATTE, folder)
		part.Shape = shape
		part.CastShadow = false
		part.Size = size * SCALE
		table.insert(fixed, { part = part, offset = offset.Rotation + offset.Position * SCALE })
		return part
	end
	-- Tubo ao longo do braço, de `from` a `to` studs do cotovelo.
	local function tube(from: number, to: number, radius: number, color: Color3)
		add(
			Enum.PartType.Cylinder,
			Vector3.new(to - from, radius * 2, radius * 2),
			CFrame.new(0, 0, -(from + to) / 2) * CFrame.Angles(0, math.pi / 2, 0),
			color
		)
	end
	tube(-34, 7, 7.4, CONFIG.cloth) -- manga
	tube(6, 7.6, 7.9, CONFIG.gold)
	tube(0, 15, 5, CONFIG.skin)
	tube(14, 26, 4.3, CONFIG.skin)
	tube(16, 23, 4.8, CONFIG.gold) -- bracelete
	tube(15.4, 16.8, 5.3, CONFIG.gold)
	tube(22.4, 23.8, 5.1, CONFIG.gold)
	-- Palma arredondada.
	local palm = add(Enum.PartType.Block, Vector3.new(6.6, 10, 8.6), CFrame.new(1.4, 0, -28.6), CONFIG.skin)
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Sphere
	round.Scale = Vector3.one * 1.12
	round.Parent = palm

	-- Cada dedo: três ossos e quatro juntas, entre a posição fechada e a aberta.
	type Finger = { closed: { Vector3 }, open: { Vector3 }, radius: number, bones: { Part }, joints: { Part } }
	local fingers: { Finger } = {}
	local function finger(closed: { Vector3 }, open: { Vector3 }, radius: number)
		local bones, joints = {}, {}
		for index = 1, #closed do
			local joint = EffectParts.new(CONFIG.skin, MATTE, folder)
			joint.Shape = Enum.PartType.Ball
			joint.CastShadow = false
			joint.Size = Vector3.one * radius * 2 * SCALE
			table.insert(joints, joint)
			if index > 1 then
				local bone = EffectParts.new(CONFIG.skin, MATTE, folder)
				bone.Shape = Enum.PartType.Cylinder
				bone.CastShadow = false
				table.insert(bones, bone)
			end
		end
		table.insert(fingers, { closed = closed, open = open, radius = radius, bones = bones, joints = joints })
	end
	for index, y in { 3.7, 1.25, -1.25, -3.7 } do
		local reach = ({ 0.94, 1, 0.97, 0.84 })[index]
		finger({
			Vector3.new(3, y, -31),
			Vector3.new(0.4, y, -34.4 * (0.98 + reach * 0.02)),
			Vector3.new(-3.6, y, -32.8),
			Vector3.new(-2.8, y, -29.6),
		}, {
			Vector3.new(2.6, y, -32),
			Vector3.new(1.8, y * 1.25, -32 - 5 * reach),
			Vector3.new(0.4, y * 1.4, -32 - 8.6 * reach),
			Vector3.new(-1.4, y * 1.5, -32 - 11.4 * reach),
		}, 1.35)
	end
	finger(
		{ Vector3.new(0.5, 4.6, -26.5), Vector3.new(-2.8, 5.6, -29), Vector3.new(-3.2, 3.6, -32.6) },
		{ Vector3.new(0.5, 4.6, -26.5), Vector3.new(-2.6, 8, -29), Vector3.new(-3.8, 10.4, -32) },
		1.5
	)

	local function set(from: Pose, to: Pose, amount: number, shake: Vector3, grip: number): CFrame
		local elbow = from.elbow:Lerp(to.elbow, amount) + shake
		local direction = from.direction.Unit:Lerp(to.direction.Unit, amount)
		-- O raio aparece na diagonal para quem olha.
		local arm = frame * CFrame.lookAlong(elbow, direction, Vector3.new(0.75, 0.65, 0))
		for _, item in fixed do
			item.part.CFrame = arm * item.offset
		end
		for _, item in fingers do
			local last: Vector3?
			for index, joint in item.joints do
				local spot = arm * (item.open[index]:Lerp(item.closed[index], grip) * SCALE)
				joint.CFrame = CFrame.new(spot)
				if last then
					local bone = item.bones[index - 1]
					bone.Size = Vector3.new((spot - last).Magnitude, item.radius * 2 * SCALE, item.radius * 2 * SCALE)
					bone.CFrame = CFrame.lookAt((spot + last) / 2, spot) * CFrame.Angles(0, math.pi / 2, 0)
				end
				last = spot
			end
		end
		return arm * CFrame.new(GRIP * SCALE)
	end
	return {
		set = function(from, to, amount, shake, grip)
			folder.Parent = parent -- só entra em cena no primeiro movimento
			return set(from, to, amount, shake, grip)
		end,
	}
end

type Layer = { faces: { EntranceRift.Triangle }, shape: { Vector2 }, thickness: number }

local function createLayers(folder: Instance, coreColor: Color3): { Layer }
	local layers: { Layer } = {}
	-- Miolo claro e, em volta, um contorno dourado maior e mais fino.
	for _, layer in { { color = coreColor, grow = 0, thickness = 2.6 }, { color = EntranceConfig.bolt.glow, grow = 0.9, thickness = 1.4 } } do
		local faces = {}
		for _ in FACES do
			table.insert(faces, EntranceRift.newTriangle(layer.color, folder))
		end
		table.insert(layers, { faces = faces, shape = expand(layer.grow), thickness = layer.thickness })
	end
	return layers
end

local function setLayers(layers: { Layer }, cframe: CFrame, scale: number)
	for _, layer in layers do
		for index, face in FACES do
			local corners = {}
			for _, corner in face do
				local point = layer.shape[corner]
				table.insert(corners, cframe * (Vector3.new(point.X, point.Y, 0) * scale))
			end
			EntranceRift.setTriangle(layer.faces[index], corners[1], corners[2], corners[3], layer.thickness * scale)
		end
	end
end

-- Só as peças do raio, para segurar na mão. Aponta para -Y do CFrame.
function ZeusHand.createSmallBolt(cframe: CFrame, scale: number, coreColor: Color3, parent: Instance)
	setLayers(createLayers(parent, coreColor), cframe, scale)
end

-- O raio em forma de raio. Aponta para -Y do CFrame.
function ZeusHand.createBolt(parent: Instance): Bolt
	local config = EntranceConfig.bolt
	local folder = Instance.new("Folder")
	folder.Name = "ZeusBolt"
	folder.Parent = parent
	local layers = createLayers(folder, config.core)
	local core = EffectParts.new(config.glow, NEON, folder)
	core.Transparency = 1
	core.Size = Vector3.new(6, 34, 3)
	local light = Instance.new("PointLight")
	light.Color = config.glow
	light.Range = 40
	light.Brightness = 1
	light.Parent = core
	local glow: any = Instance.new("ParticleEmitter")
	glow.Texture = "rbxasset://textures/particles/smoke_main.dds"
	glow.Color = ColorSequence.new(config.glow)
	glow.LightEmission, glow.LightInfluence = 1, 0
	glow.Rate = 45
	glow.Lifetime = NumberRange.new(0.2, 0.35)
	glow.Speed = NumberRange.new(0)
	glow.LockedToPart = true
	glow.Rotation = NumberRange.new(0, 360)
	glow.Size = NumberSequence.new(9, 13)
	glow.Transparency = NumberSequence.new(0.7, 1)
	glow.Parent = core

	local function set(cframe: CFrame, scale: number)
		core.CFrame = cframe
		core.Size = Vector3.new(6, 34, 3) * scale
		setLayers(layers, cframe, scale)
	end
	return {
		set = set,
		destroy = function()
			folder:Destroy()
		end,
	}
end

return ZeusHand
