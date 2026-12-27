--!strict
-- Pancada do Oni: três rastros de terra em leque, um na direção do perseguido e um para cada lado.
-- Pular não adianta: ele precisa sair da faixa. O cliente desenha; o servidor decide o acerto.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local WorldConfig = require(Shared.Config.WorldConfig)
local Remotes = require(Shared.Remotes)
local corridor = require(script.Parent.corridor)
local getViewDelay = require(script.Parent.getViewDelay)

local config = GuardianConfig.quake

export type Trail = { direction: Vector3, length: number }
export type Volley = {
	strikesAt: number, -- Workspace:GetServerTimeNow(); quando os rastros partem
	origin: Vector3, -- no chão
	trails: { Trail },
	speed: number, -- studs/s
}

local Quake = {}

-- Até a parede ou a linha segura.
local function clip(origin: Vector3, direction: Vector3, length: number): number
	local halfWidth = WorldConfig.corridorWidth / 2
	if direction.X ~= 0 then
		length = math.min(length, (halfWidth - origin.X * math.sign(direction.X)) / math.abs(direction.X))
	end
	if direction.Z > 0 then
		length = math.min(length, -origin.Z / direction.Z)
	end
	return math.max(length, 0)
end

function Quake.start(player: Player, root: BasePart, guardianPosition: Vector3, walkSpeed: number): Volley
	local flat = Vector3.new(1, 0, 1)
	local from, target = guardianPosition * flat, root.Position * flat
	local toTarget = target - from
	-- Ele continua correndo durante o aviso: os rastros saem de onde vai estar na hora da pancada.
	local run = math.min(walkSpeed * config.warningSeconds, math.max(toTarget.Magnitude - GuardianConfig.hitDistance, 0))
	local origin = from + (if toTarget.Magnitude > 0 then toTarget.Unit * run else Vector3.zero)
	-- Mira onde o jogador vai estar se continuar reto.
	local ahead = corridor.clamp(target + root.AssemblyLinearVelocity * flat * config.warningSeconds, 1)
	local offset = ahead - origin
	local forward = if offset.Magnitude > 0.1 then offset.Unit else Vector3.zAxis
	local speed = walkSpeed * config.speedScale
	local maxLength = math.max(config.minLength, speed * config.maxSeconds)
	local length = math.clamp(offset.Magnitude * config.lengthScale, config.minLength, maxLength)

	local trails: { Trail } = {}
	for _, degrees in { 0, -config.sideDegrees, config.sideDegrees } do
		local direction = CFrame.Angles(0, math.rad(degrees), 0):VectorToWorldSpace(forward)
		table.insert(trails, { direction = direction, length = clip(origin, direction, length) })
	end
	local volley: Volley = {
		strikesAt = Workspace:GetServerTimeNow() + config.warningSeconds,
		origin = origin,
		trails = trails,
		speed = speed,
	}
	Remotes.event("QuakeStruck"):FireAllClients(player.UserId, volley.strikesAt, origin, trails, volley.speed)
	return volley
end

-- "hit" vem com a direção do golpe, a do rastro.
function Quake.update(volley: Volley, player: Player, root: BasePart): ("active" | "over" | "hit", Vector3?)
	local elapsed = Workspace:GetServerTimeNow() - getViewDelay(player) - volley.strikesAt
	if elapsed < 0 then
		return "active"
	end
	local front = volley.speed * elapsed
	local offset = (root.Position - volley.origin) * Vector3.new(1, 0, 1)
	local isOver = true
	for _, trail in volley.trails do
		if front - config.depth <= trail.length then
			isOver = false
			local along = offset:Dot(trail.direction)
			local sideways = (offset - trail.direction * along).Magnitude
			if
				along >= math.max(front - config.depth, 0)
				and along <= math.min(front, trail.length)
				and sideways <= config.width / 2 + config.hitMargin
			then
				return "hit", trail.direction
			end
		end
	end
	return if isOver then "over" else "active"
end

return Quake
