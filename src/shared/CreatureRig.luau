--!strict
-- Põe as peças de uma criatura da artista na pose de um instante da animação.
-- O servidor usa na montagem do modelo; o cliente, a cada quadro (client/World/CreatureAnimator).
local CreatureMeshConfig = require(script.Parent.Config.CreatureMeshConfig)

type Piece = { name: string, parent: string?, center: { number }, size: { number } }
type Source = {
	looped: boolean,
	sampleRate: number,
	tracks: { [string]: any }, -- { { number } }, com "at" quando a peça só gira: as amostras são só o quaternion
	rates: { [string]: number }?, -- quantas vezes mais amostras uma peça tem, como as pálpebras
}
type Animation = {
	looped: boolean,
	seconds: number,
	sampleRate: number,
	tracks: { [string]: { CFrame } },
	rates: { [string]: number },
}
export type Pose = { [string]: CFrame } -- cada pivô em relação ao pivô pai, na unidade do Blender
export type Rig = {
	scale: number,
	pieces: { { name: string, parent: string?, offset: CFrame } }, -- pais antes dos filhos
	animations: { [string]: Animation },
	effects: { [string]: { { number } } }, -- do ataque: x, y, z e escala
}

-- As malhas chegam ao Roblox viradas para trás em relação ao modelo.
local TURN = CFrame.Angles(0, math.pi, 0)

local CreatureRig = {}

local rigs: { [string]: Rig } = {}

local function load(creatureId: string): Rig
	local data = (require :: any)(script.Parent.Animations:WaitForChild(creatureId))
	local rig: Rig = {
		scale = CreatureMeshConfig[creatureId].scale,
		pieces = {},
		animations = {},
		effects = data.attack.effects,
	}
	for index, piece: Piece in data.pieces do
		local center = piece.center
		rig.pieces[index] = {
			name = piece.name,
			parent = piece.parent,
			offset = CFrame.new(center[1], center[2], center[3]) * TURN,
		}
	end
	for _, name in { "idle", "move", "attack", "look", "stop", "wake", "windup", "charge" } do
		local source: Source? = data[name]
		if not source then
			continue -- só "idle", "move" e "attack" são obrigatórias
		end
		local tracks: { [string]: { CFrame } } = {}
		local rates = source.rates or {}
		local count = 1
		for piece, samples in source.tracks do
			local frames = table.create(#samples)
			local at = samples.at
			for index, s in ipairs(samples) do
				frames[index] = if at
					then CFrame.new(at[1], at[2], at[3], s[1], s[2], s[3], s[4])
					else CFrame.new(s[1], s[2], s[3], s[4], s[5], s[6], s[7])
			end
			tracks[piece] = frames
			count = math.max(count, #samples / (rates[piece] or 1))
		end
		rig.animations[name] = {
			looped = source.looped,
			seconds = (if source.looped then count else count - 1) / source.sampleRate,
			sampleRate = source.sampleRate,
			tracks = tracks,
			rates = rates,
		}
	end
	return rig
end

-- nil para as criaturas feitas de blocos.
function CreatureRig.get(creatureId: string): Rig?
	if not CreatureMeshConfig[creatureId] then
		return nil
	end
	local rig = rigs[creatureId] or load(creatureId)
	rigs[creatureId] = rig
	return rig
end

function CreatureRig.pose(rig: Rig, name: string, seconds: number): Pose
	local animation = rig.animations[name]
	local time = if animation.looped then seconds % animation.seconds else math.min(seconds, animation.seconds)
	local pose: Pose = {}
	for piece, frames in animation.tracks do
		local position = time * animation.sampleRate * (animation.rates[piece] or 1)
		local index = math.floor(position)
		local from = frames[index % #frames + 1]
		local to = frames[(index + 1) % #frames + 1]
		pose[piece] = if #frames == 1 or index + 1 >= #frames and not animation.looped
			then frames[math.min(index + 1, #frames)]
			else from:Lerp(to, position - index)
	end
	return pose
end

-- Posição e escala de um efeito do ataque, na unidade do Blender.
function CreatureRig.effect(rig: Rig, name: string, seconds: number): (Vector3, number)
	local samples = rig.effects[name]
	local position = seconds * rig.animations.attack.sampleRate
	local index = math.min(math.floor(position) + 1, #samples)
	local from, to = samples[index], samples[math.min(index + 1, #samples)]
	local alpha = position % 1
	return Vector3.new(from[1], from[2], from[3]):Lerp(Vector3.new(to[1], to[2], to[3]), alpha),
		from[4] + (to[4] - from[4]) * alpha
end

function CreatureRig.blend(from: Pose, to: Pose, alpha: number): Pose
	local pose: Pose = {}
	for piece, cframe in to do
		pose[piece] = from[piece]:Lerp(cframe, alpha)
	end
	return pose
end

local function scaled(cframe: CFrame, scale: number): CFrame
	return cframe.Rotation + cframe.Position * scale
end

-- Studs por unidade do Blender, já com o ScaleTo do modelo.
function CreatureRig.getScale(rig: Rig, model: Model): number
	return rig.scale * model:GetScale()
end

function CreatureRig.apply(rig: Rig, model: Model, pose: Pose)
	local origin = model:GetPivot()
	local scale = CreatureRig.getScale(rig, model)
	local pivots: { [string]: CFrame } = {}
	for _, piece in rig.pieces do
		local name = piece.name
		local parent = if piece.parent then pivots[piece.parent] else origin
		local pivot = parent * scaled(pose[name], scale)
		pivots[name] = pivot
		-- Longe do jogador, uma peça pode ainda não ter chegado.
		local part = model:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			local goal = pivot * scaled(piece.offset, scale)
			-- Peça parada não custa nada: numa base cheia, quase todas estão assim.
			if not part.CFrame:FuzzyEq(goal, 1e-4) then
				part.CFrame = goal
			end
		end
	end
end

return CreatureRig
