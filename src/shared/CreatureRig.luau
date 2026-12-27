--!strict
-- Põe as peças de uma criatura da artista na pose de um instante da animação.
-- O servidor usa na montagem do modelo; o cliente, a cada quadro (client/World/CreatureAnimator).
local CreatureMeshConfig = require(script.Parent.Config.CreatureMeshConfig)

type Piece = { parent: string?, center: { number }, size: { number } }
type Source = { looped: boolean, tracks: { [string]: { { number } } }, orb: { { number } }?, wave: { { number } }? }
type Animation = { looped: boolean, seconds: number, tracks: { [string]: { CFrame } } }
export type Pose = { [string]: CFrame } -- cada pivô em relação ao pivô pai, na unidade do Blender
export type Rig = {
	scale: number,
	sampleRate: number,
	pieces: { [string]: { parent: string?, offset: CFrame } },
	order: { string }, -- pais antes dos filhos
	animations: { [string]: Animation },
	effects: { [string]: { { number } } },
}

-- As malhas chegam ao Roblox viradas para trás em relação ao modelo.
local TURN = CFrame.Angles(0, math.pi, 0)

local CreatureRig = {}

local rigs: { [string]: Rig } = {}

local function load(creatureId: string): Rig
	local data = (require :: any)(script.Parent.Animations:WaitForChild(creatureId))
	local rig: Rig = {
		scale = CreatureMeshConfig[creatureId].scale,
		sampleRate = data.sampleRate,
		pieces = {},
		order = {},
		animations = {},
		effects = { orb = data.attack.orb, wave = data.attack.wave },
	}
	for name, piece: Piece in data.pieces do
		local center = piece.center
		rig.pieces[name] =
			{ parent = piece.parent, offset = CFrame.new(center[1], center[2], center[3]) * TURN }
		table.insert(rig.order, if piece.parent then #rig.order + 1 else 1, name)
	end
	for _, name in { "idle", "move", "attack" } do
		local source: Source = data[name]
		local tracks: { [string]: { CFrame } } = {}
		local count = 1
		for piece, samples in source.tracks do
			local frames = table.create(#samples)
			for index, s in samples do
				frames[index] = CFrame.new(s[1], s[2], s[3], s[4], s[5], s[6], s[7])
			end
			tracks[piece] = frames
			count = math.max(count, #samples)
		end
		rig.animations[name] = {
			looped = source.looped,
			seconds = (if source.looped then count else count - 1) / data.sampleRate,
			tracks = tracks,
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
	local position = time * rig.sampleRate
	local index = math.floor(position)
	local pose: Pose = {}
	for piece, frames in animation.tracks do
		local from = frames[index % #frames + 1]
		local to = frames[(index + 1) % #frames + 1]
		pose[piece] = if #frames == 1 or index + 1 >= #frames and not animation.looped
			then frames[math.min(index + 1, #frames)]
			else from:Lerp(to, position - index)
	end
	return pose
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
	for _, name in rig.order do
		local piece = rig.pieces[name]
		local parent = if piece.parent then pivots[piece.parent] else origin
		local pivot = parent * scaled(pose[name], scale)
		pivots[name] = pivot
		-- Longe do jogador, uma peça pode ainda não ter chegado.
		local part = model:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			part.CFrame = pivot * scaled(piece.offset, scale)
		end
	end
end

return CreatureRig
