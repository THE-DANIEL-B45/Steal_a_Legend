--!strict
-- Desfile dos Cem Demônios, do Oni: um exército de yokais que repete dois ataques até o fim da perseguição.
-- 1. Círculo: corre junto com o perseguido, trava e fecha. Só se sai pela abertura, que desliza para um lado e
--    passa para o outro se ficaria contra a parede.
-- 2. Emboscada: yokais brotam do chão, em ondas, onde ele vai estar se continuar reto.
-- O cliente desenha; o servidor decide o acerto.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local ParadeMath = require(Shared.ParadeMath)
local Remotes = require(Shared.Remotes)
local corridor = require(script.Parent.corridor)
local getViewDelay = require(script.Parent.getViewDelay)

local ringConfig = GuardianConfig.parade.ring
local ambushConfig = GuardianConfig.parade.ambush
local FLAT = Vector3.new(1, 0, 1)

type Wave = { risesAt: number, spots: { Vector3 } }

-- Um só por perseguição: ele mesmo passa de um ataque para o outro.
export type Volley = {
	walkSpeed: number,
	phase: "rest" | "ring" | "ambush",
	nextPhase: "ring" | "ambush",
	restUntil: number, -- Workspace:GetServerTimeNow(), como os outros horários
	ring: ParadeMath.Ring?,
	center: Vector3?, -- do círculo travado
	waves: { Wave },
	wavesLeft: number,
	nextWaveAt: number,
}

local Parade = {}
local rng = Random.new()

local function rest(volley: Volley, nextPhase: "ring" | "ambush")
	volley.phase = "rest"
	volley.nextPhase = nextPhase
	volley.restUntil = Workspace:GetServerTimeNow() + GuardianConfig.parade.restSeconds
	volley.ring = nil
	volley.center = nil
end

local function startAmbush(volley: Volley)
	volley.phase = "ambush"
	volley.wavesLeft = ambushConfig.waves
	volley.nextWaveAt = 0
	table.clear(volley.waves)
end

local function startRing(volley: Volley, player: Player, root: BasePart, guardianPosition: Vector3)
	local lockZ = root.Position.Z + volley.walkSpeed * ringConfig.warningSeconds
	if lockZ > -ParadeMath.ringRadius(volley.walkSpeed) then
		startAmbush(volley) -- o círculo fecharia já na zona segura
		return
	end
	-- Perto de uma parede, a abertura fica do lado do meio.
	local x = root.Position.X
	local side = if math.abs(x) > ringConfig.centerWidth then -math.sign(x) elseif rng:NextNumber() < 0.5 then -1 else 1
	local ring = ParadeMath.newRing(Workspace:GetServerTimeNow(), volley.walkSpeed, side, rng:NextNumber())
	volley.phase = "ring"
	volley.ring = ring
	volley.center = nil
	Remotes.event("SpiritRing"):FireAllClients(player.UserId, ring, guardianPosition)
end

local function launchWave(volley: Volley, player: Player, root: BasePart)
	local velocity = root.AssemblyLinearVelocity * FLAT
	local ahead = root.Position + velocity * (ambushConfig.warningSeconds + getViewDelay(player))
	local spots = corridor.scatter(
		ahead,
		ambushConfig.count,
		ambushConfig.width + ambushConfig.gap,
		ambushConfig.width / 2,
		function()
			local angle = rng:NextNumber(0, 2 * math.pi)
			local distance = ambushConfig.spread * math.sqrt(rng:NextNumber()) -- espalha por igual na área
			return ahead + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance
		end
	)
	local wave: Wave = { risesAt = Workspace:GetServerTimeNow() + ambushConfig.warningSeconds, spots = spots }
	table.insert(volley.waves, wave)
	Remotes.event("SpiritsRising"):FireAllClients(player.UserId, wave.risesAt, spots)
end

function Parade.start(_player: Player, _root: BasePart, _guardianPosition: Vector3, walkSpeed: number): Volley
	return {
		walkSpeed = walkSpeed,
		phase = "rest",
		nextPhase = "ring",
		restUntil = 0,
		ring = nil,
		center = nil,
		waves = {},
		wavesLeft = 0,
		nextWaveAt = 0,
	}
end

local function updateRing(volley: Volley, player: Player, root: BasePart, seenAt: number): Vector3?
	local ring = volley.ring :: ParadeMath.Ring
	if seenAt < ring.locksAt then
		-- Onde ele está agora, na tela dele.
		local x = root.Position.X + root.AssemblyLinearVelocity.X * getViewDelay(player)
		local turned = ParadeMath.turn(ring, Workspace:GetServerTimeNow(), x)
		if turned then
			volley.ring = turned
			Remotes.event("SpiritRingTurned"):FireAllClients(player.UserId, turned)
		end
		return nil
	end
	local position = root.Position * FLAT
	local center = volley.center
	if not center then
		-- Onde o jogador estava, na tela dele, quando o círculo travou.
		volley.center = position
		Remotes.event("SpiritRingLocked"):FireAllClients(player.UserId, position)
		return nil
	end
	local offset = position - center
	local outcome = ParadeMath.check(ring, seenAt, offset.X, offset.Z)
	if outcome == "inside" then
		return nil
	end
	Remotes.event("SpiritRingOver"):FireAllClients(player.UserId)
	if outcome == "escaped" then
		rest(volley, "ambush")
		return nil
	end
	return if offset.Magnitude > 0.1 then -offset else -Vector3.zAxis -- de volta para dentro
end

local function updateAmbush(volley: Volley, player: Player, root: BasePart, seenAt: number): Vector3?
	local now = Workspace:GetServerTimeNow()
	if volley.wavesLeft > 0 and now >= volley.nextWaveAt then
		volley.wavesLeft -= 1
		volley.nextWaveAt = now + ambushConfig.intervalSeconds
		launchWave(volley, player, root)
	end
	for index = #volley.waves, 1, -1 do
		local wave = volley.waves[index]
		if seenAt >= wave.risesAt + ambushConfig.grabSeconds then
			table.remove(volley.waves, index)
		elseif seenAt >= wave.risesAt then
			for _, spot in wave.spots do
				local offset = (root.Position - spot) * FLAT
				if offset.Magnitude <= ambushConfig.width / 2 + ambushConfig.hitMargin then
					return if offset.Magnitude > 0.1 then offset else -Vector3.zAxis
				end
			end
		end
	end
	if volley.wavesLeft == 0 and #volley.waves == 0 then
		rest(volley, "ring")
	end
	return nil
end

-- "hit" vem com a direção do golpe.
function Parade.update(
	volley: Volley,
	player: Player,
	root: BasePart,
	guardianPosition: Vector3
): ("active" | "hit", Vector3?)
	local now = Workspace:GetServerTimeNow()
	local seenAt = now - getViewDelay(player)
	local direction: Vector3? = nil
	if volley.phase == "ring" then
		direction = updateRing(volley, player, root, seenAt)
	elseif volley.phase == "ambush" then
		direction = updateAmbush(volley, player, root, seenAt)
	elseif now >= volley.restUntil then
		if volley.nextPhase == "ring" then
			startRing(volley, player, root, guardianPosition)
		else
			startAmbush(volley)
		end
	end
	if direction then
		return "hit", direction
	end
	return "active"
end

return Parade
