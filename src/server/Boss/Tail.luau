--!strict
-- Ataque 1: a cauda se desenrola e dá uma volta na arena. Quem pula na hora certa escapa.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BossConfig = require(Shared.Config.BossConfig)
local BossMath = require(Shared.BossMath)
local FightState = require(script.Parent.FightState)

local REPLICATION_SECONDS = 0.2 -- atraso do movimento até o servidor, além do ping
local MAX_DELAY = 0.4
local random = Random.new()

local function run(fight: FightState.Fight)
	local start = random:NextNumber(0, 2 * math.pi)
	local now = Workspace:GetServerTimeNow()
	FightState.sendAttack(fight, { kind = "tail", startsAt = now, angle = start })
	task.wait(BossConfig.tailWarningSeconds)

	local sweepsAt = now + BossConfig.tailWarningSeconds
	local previous: { [Player]: number } = {} -- até onde a cauda já foi conferida para cada um
	local hit: { [Player]: boolean } = {}
	while Workspace:GetServerTimeNow() < sweepsAt + BossConfig.tailSeconds + MAX_DELAY do
		for _, entry in FightState.getAlive(fight) do
			local player, living = entry.fighter.player, entry.living
			-- O servidor vê o jogador um pouco no passado: compara com a cauda daquele instante,
			-- que é a que ele tinha na tela ao pular.
			local delay = math.min(REPLICATION_SECONDS + player:GetNetworkPing(), MAX_DELAY)
			local elapsed = Workspace:GetServerTimeNow() - delay - sweepsAt
			local angle = start + 2 * math.pi * math.clamp(elapsed / BossConfig.tailSeconds, 0, 1)
			local from = previous[player] or start
			angle = math.max(angle, from) -- o ping varia
			previous[player] = angle

			local offset = living.root.Position - fight.arena.center
			local feet = offset.Y - living.humanoid.HipHeight - living.root.Size.Y / 2
			local position = BossMath.angleOf(offset.X, offset.Z)
			if
				angle > from
				and not hit[player]
				and feet < BossConfig.tailHeight
				and BossMath.sweptOver(from, angle, position)
			then
				hit[player] = true
				-- No sentido em que a cauda passa.
				FightState.hurt(fight, player, Vector3.new(-math.cos(angle), 0, math.sin(angle)))
			end
		end
		task.wait()
	end
	task.wait(BossConfig.tailRestSeconds)
end

return run
