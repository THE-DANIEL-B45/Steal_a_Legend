--!strict
-- Faz as esteiras se mexerem: lona, peças e partículas, pelo TreadmillMotionConfig. Só visual, em cada aparelho.
-- O servidor guarda em cada peça a posição de repouso (Rest), o eixo (Pivot) e o percurso (Travel).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local SceneryConfig = require(Config:WaitForChild("SceneryConfig"))
local TreadmillMotionConfig = require(Config:WaitForChild("TreadmillMotionConfig"))

local TEXTURES = {
	sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
}
local TAU = math.pi * 2

type Piece = {
	part: BasePart,
	motion: TreadmillMotionConfig.Motion,
	rest: CFrame,
	pivot: Vector3,
	travel: Vector3?,
	surface: any, -- SurfaceAppearance
}
type Emitter = { emitter: ParticleEmitter, look: TreadmillMotionConfig.Particles }
type Rig = {
	art: Model,
	count: number, -- de filhos: muda quando o Roblox carrega ou descarrega uma peça
	origin: CFrame,
	pieces: { Piece },
	belts: { Texture },
	emitters: { Emitter },
	effects: Folder,
	clock: number,
	busy: number, -- de 0 a 1
}

local TreadmillMotion = {}

local rigs: { [Instance]: Rig } = {}

local function buildEmitters(rig: Rig, looks: { TreadmillMotionConfig.Particles })
	for _, look in looks do
		local holder = Instance.new("Part")
		holder.Anchored = true
		holder.CanCollide, holder.CanTouch, holder.CanQuery = false, false, false
		holder.CastShadow = false
		holder.Transparency = 1
		holder.Size = look.area
		holder.CFrame = rig.origin * CFrame.new(look.center)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Texture = TEXTURES[look.look]
		local keys = {}
		for index, color in look.colors do
			table.insert(keys, ColorSequenceKeypoint.new((index - 1) / math.max(#look.colors - 1, 1), color))
		end
		emitter.Color = if #keys > 1 then ColorSequence.new(keys) else ColorSequence.new(look.colors[1])
		local smoke = look.look == "smoke"
		emitter.Size = if smoke
			then NumberSequence.new(look.size * 0.5, look.size * 1.8)
			else NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.4, look.size),
				NumberSequenceKeypoint.new(1, 0),
			})
		emitter.Transparency = if smoke then NumberSequence.new(0.4, 1) else NumberSequence.new(0)
		emitter.LightEmission = look.lightEmission
		emitter.Lifetime = NumberRange.new(look.lifetime * 0.7, look.lifetime)
		emitter.Speed = NumberRange.new(look.speed * 0.6, look.speed)
		emitter.SpreadAngle = Vector2.new(25, 25)
		emitter.EmissionDirection = look.direction
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Rate = look.rate
		emitter.Parent = holder
		holder.Parent = rig.effects
		table.insert(rig.emitters, { emitter = emitter, look = look })
	end
end

local function buildRig(art: Model, clock: number, busy: number): Rig
	local effects = Instance.new("Folder")
	effects.Name = "TreadmillEffects"
	local rig: Rig = {
		art = art,
		count = #art:GetChildren(),
		origin = art:GetPivot(),
		pieces = {},
		belts = {},
		emitters = {},
		effects = effects,
		clock = clock,
		busy = busy,
	}
	for _, part in art:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end
		local belt = part:FindFirstChild("Belt")
		if belt and belt:IsA("Texture") then
			table.insert(rig.belts, belt)
		end
		local motion = TreadmillMotionConfig.find(art.Name, part.Name)
		local rest = part:GetAttribute("Rest")
		if motion and typeof(rest) == "CFrame" then
			table.insert(rig.pieces, {
				part = part,
				motion = motion,
				rest = rest,
				pivot = (part:GetAttribute("Pivot") :: Vector3?) or rest.Position,
				travel = part:GetAttribute("Travel") :: Vector3?,
				surface = part:FindFirstChildOfClass("SurfaceAppearance"),
			})
		end
	end
	buildEmitters(rig, TreadmillMotionConfig.treadmills[art.Name].particles)
	effects.Parent = Workspace
	return rig
end

local function wave(clock: number, seconds: number, phase: number?): number
	return math.sin((clock / seconds + (phase or 0)) * TAU)
end

-- Giro, balanço e subida em volta do eixo da peça, a partir do repouso.
local function getTurn(motion: TreadmillMotionConfig.Motion, pivot: Vector3, clock: number, busy: number): CFrame
	local amount = if motion.busyOnly then busy else 1
	local turn = CFrame.identity
	if motion.spin then
		turn *= CFrame.fromAxisAngle(motion.spin.axis, (clock / motion.spin.turnSeconds % 1) * TAU)
	end
	for _, sway in motion.sway or {} do
		turn *= CFrame.fromAxisAngle(sway.axis, math.rad(sway.degrees) * wave(clock, sway.seconds, sway.phase) * amount)
	end
	local lift = if motion.lift
		then motion.lift.studs * wave(clock, motion.lift.seconds, motion.lift.phase) * amount
		else 0
	return CFrame.new(pivot + Vector3.yAxis * lift) * turn * CFrame.new(-pivot)
end

local function drawPiece(rig: Rig, piece: Piece)
	local motion, clock = piece.motion, rig.clock
	local surface = piece.surface
	if surface and motion.glow then
		local glow = motion.glow
		local strength = glow.low + (glow.high - glow.low) * (wave(clock, glow.seconds) + 1) / 2
		surface.EmissiveStrength = strength * SceneryConfig.glow
	elseif surface and motion.flash then
		-- Duas piscadas rápidas e o resto do tempo calmo.
		local at = clock % motion.flash.seconds
		local lit = at < 0.12 or (at > 0.22 and at < 0.42)
		surface.EmissiveStrength = (if lit then 4 else 0.6) * SceneryConfig.glow
	end
	if motion.blink then
		piece.part.Transparency = 0.5 - 0.5 * wave(clock, motion.blink.seconds, motion.blink.phase + 0.25)
	end
end

local function getCFrame(rig: Rig, piece: Piece): CFrame?
	local motion = piece.motion
	if motion.travel and piece.travel then
		local progress = (rig.clock / motion.travel.seconds + motion.travel.phase) % 1
		piece.part.Transparency = progress ^ 4
		return rig.origin * CFrame.new(piece.travel * progress) * piece.rest
	end
	if not (motion.spin or motion.sway or motion.lift or motion.parent) then
		return nil
	end
	local turn = getTurn(motion, piece.pivot, rig.clock, rig.busy)
	if motion.parent then
		for _, other in rig.pieces do
			if other.part.Name == motion.parent then
				turn = getTurn(other.motion, other.pivot, rig.clock, rig.busy) * turn
				break
			end
		end
	end
	return rig.origin * turn * piece.rest
end

local function findArt(base: Instance): Model?
	for name in TreadmillMotionConfig.treadmills do
		local art = base:FindFirstChild(name)
		if art and art:IsA("Model") then
			return art
		end
	end
	return nil
end

-- A cada quadro. `inUse` tem as bases com alguém correndo na esteira.
function TreadmillMotion.update(map: Instance, inUse: { [Instance]: boolean }, deltaTime: number)
	local camera = Workspace.CurrentCamera.CFrame.Position
	local parts: { BasePart }, cframes: { CFrame } = {}, {}
	for index = 1, 8 do
		local base = map:FindFirstChild(`Base{index}`)
		local art = base and findArt(base)
		local near = art ~= nil and (art:GetPivot().Position - camera).Magnitude < TreadmillMotionConfig.maxDistance
		local rig = base and rigs[base]
		if rig and (not near or rig.art ~= art or rig.count ~= #rig.art:GetChildren()) then
			rig.effects:Destroy()
			rigs[base :: Instance] = nil
		end
		if not base or not art or not near then
			continue
		end
		local current = rigs[base]
		if not current then
			current = buildRig(art, if rig then rig.clock else index * 0.7, if rig then rig.busy else 0)
			rigs[base] = current
		end

		local goal, step = if inUse[base] then 1 else 0, deltaTime / TreadmillMotionConfig.busyFadeSeconds
		current.busy += math.clamp(goal - current.busy, -step, step)
		current.clock += deltaTime * (1 + (TreadmillMotionConfig.busySpeed - 1) * current.busy)

		local beltSpeed = SceneryConfig.beltIdleSpeed
			+ (SceneryConfig.beltSpeed - SceneryConfig.beltIdleSpeed) * current.busy
		for _, belt in current.belts do
			belt.OffsetStudsV = (belt.OffsetStudsV - beltSpeed * deltaTime) % belt.StudsPerTileV
		end
		for _, item in current.emitters do
			local rate = if inUse[base] then item.look.busyRate else item.look.rate
			if item.emitter.Rate ~= rate then
				item.emitter.Rate = rate
			end
		end
		for _, piece in current.pieces do
			drawPiece(current, piece)
			local cframe = getCFrame(current, piece)
			if cframe then
				table.insert(parts, piece.part)
				table.insert(cframes, cframe)
			end
		end
	end
	Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

return TreadmillMotion
