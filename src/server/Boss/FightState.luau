--!strict
-- Estado de uma luta e o que os ataques usam para atingir os jogadores.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local BossConfig = require(Shared.Config.BossConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local Arena = require(script.Parent.Arena)
local getLiving = require(script.Parent.Parent.Chase.getLiving)

export type Fighter = {
	player: Player,
	character: Model,
	spawn: CFrame,
	income: number, -- da criatura que luta
	petDamage: number, -- por segundo
	shotDamage: number, -- por tiro
	alive: boolean,
	petHitsAt: number?, -- os.clock(); nil = ainda ao lado do dono
	nextShotAt: number, -- os.clock()
	bittenAt: number, -- os.clock()
}
export type Snake = { root: BasePart, health: number, target: Fighter }
export type Fight = {
	services: Contracts.Services,
	arena: Arena.Arena,
	fighters: { [Player]: Fighter },
	health: number,
	maxHealth: number,
	endsAt: number, -- Workspace:GetServerTimeNow()
	over: boolean,
	rocks: Folder,
	snakesFolder: Folder,
	snakes: { Snake },
	restores: { [Player]: () -> () }, -- desfaz a aparência de pedra
}

local FightState = {}

-- Quem ainda luta, com o personagem de quando a luta começou.
function FightState.getAlive(fight: Fight): { { fighter: Fighter, living: getLiving.Living } }
	local list = {}
	for player, fighter in fight.fighters do
		local living = getLiving(player)
		if fighter.alive and living and living.character == fighter.character then
			table.insert(list, { fighter = fighter, living = living })
		end
	end
	return list
end

function FightState.send(fight: Fight, name: string, ...: any)
	for player in fight.fighters do
		Remotes.event(name):FireClient(player, ...)
	end
end

function FightState.sendState(fight: Fight)
	local alive = {}
	for player, fighter in fight.fighters do
		if fighter.alive then
			table.insert(alive, player.UserId)
		end
	end
	local state: Types.BossFight =
		{ endsAt = fight.endsAt, health = fight.health, maxHealth = fight.maxHealth, alive = alive }
	FightState.send(fight, "BossFight", state)
end

function FightState.sendAttack(fight: Fight, attack: Types.BossAttack)
	FightState.send(fight, "BossAttack", attack)
end

-- Todo golpe tira o mesmo. Devolve se o jogador continua vivo.
function FightState.damage(player: Player): boolean
	local living = getLiving(player)
	if living then
		living.humanoid:TakeDamage(BossConfig.hitDamage)
	end
	return living ~= nil and living.humanoid.Health > 0
end

-- Dano com empurrão e queda. `seconds` nil = queda comum.
function FightState.hurt(fight: Fight, player: Player, direction: Vector3, seconds: number?)
	if FightState.damage(player) then
		fight.services.CombatService.knockDown(player, direction, seconds)
	end
end

return FightState
