--!strict
-- Caixotes que caem nas regiões e o ataque dos seguidores a eles. Aqui cada um é só uma peça invisível.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local CrateConfig = require(Shared.Config.CrateConfig)
local DiamondConfig = require(Shared.Config.DiamondConfig)
local FollowerConfig = require(Shared.Config.FollowerConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local RegionConfig = require(Shared.Config.RegionConfig)
local Remotes = require(Shared.Remotes)
local SignMath = require(Shared.SignMath)
local Types = require(Shared.Types)
local VampireMath = require(Shared.VampireMath)
local getLiving = require(script.Parent.getLiving)

local TICK_SECONDS = 0.25
local EMPTY = 1e-6 -- vida; folga para a soma de frações não deixar um resto invisível
local BREAK_SECONDS = 0.1 -- até sumir, para os clientes receberem a vida zerada e mostrarem a quebra
local FOLLOWER_GAP = 1.8 * FollowerConfig.gapScale -- da face do caixote à criatura que o ataca

type Crate = {
	regionId: number,
	position: Vector3,
	model: Model,
	health: number,
	maxHealth: number,
	damage: { [Player]: number }, -- quanto cada um já tirou
	broken: boolean,
}
type Attack = { crate: Crate, creatureId: string, nextHitAt: number }

local CrateService = {}

local services: Contracts.Services
local crates: { Crate } = {}
local attacks: { [Player]: Attack } = {}
local random = Random.new()
local folder: Folder

local function notify(player: Player, message: string)
	Remotes.event("Notify"):FireClient(player, message)
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- A aparência, a barra de vida e a quebra são desenhadas em cada cliente (client/World/CrateView).
local function showHealth(crate: Crate)
	crate.model:SetAttribute("HealthLeft", if crate.health <= EMPTY then 0 else crate.health)
end

-- Marca no caixote quem o ataca: a tela desse jogador esconde o botão (client/World/Crates/CratePrompts).
local function setAttack(player: Player, attack: Attack?)
	local name = `AttackedBy{player.UserId}`
	local old = attacks[player]
	if old then
		old.crate.model:SetAttribute(name, nil)
	end
	attacks[player] = attack
	if attack then
		attack.crate.model:SetAttribute(name, true)
	end
end

local function stopAttack(player: Player)
	if attacks[player] then
		setAttack(player, nil)
		services.TempleService.recallFollower(player)
	end
end

local function startAttack(player: Player, crate: Crate)
	local current = attacks[player]
	if crate.broken or (current and current.crate == crate) then
		return
	end
	if services.TutorialService.isActive(player) then
		Remotes.event("CrateRefused"):FireClient(player, "tutorial")
		return
	end
	local living = getLiving(player)
	local follower = services.TempleService.getFollower(player)
	if not living or flatDistance(living.root.Position, crate.position) > CrateConfig.attackDistance then
		return
	end
	if not follower then
		Remotes.event("CrateRefused"):FireClient(player, "noCreature")
		return
	end
	if not Formulas.canAttackCrate(follower.regionId, crate.regionId) then
		Remotes.event("CrateRefused"):FireClient(player, "tooWeak", follower.creatureId, follower.modifier)
		return
	end
	setAttack(player, { crate = crate, creatureId = follower.id, nextHitAt = os.clock() + CrateConfig.hitSeconds })

	-- Do lado de onde o jogador está, de frente para o caixote.
	local offset = (living.root.Position - crate.position) * Vector3.new(1, 0, 1)
	local side = if offset.Magnitude > 0.01 then offset.Unit else Vector3.zAxis
	local distance = CrateConfig.sizes[crate.regionId] / 2 + FOLLOWER_GAP
	services.TempleService.sendFollower(player, CFrame.lookAt(crate.position + side * distance, crate.position))
end

local function breakCrate(crate: Crate)
	crate.broken = true
	table.remove(crates, table.find(crates, crate))
	task.delay(BREAK_SECONDS, crate.model.Destroy, crate.model)
	for player, attack in attacks do
		if attack.crate == crate then
			stopAttack(player)
		end
	end
	-- Um sorteio por caixote. O prêmio é o da região dele, com os multiplicadores de cada um, sem dividir.
	local prize: Types.Prize = if random:NextNumber() < CrateConfig.moneyChance
		then { moneySeconds = CrateConfig.rewardSeconds }
		else { velocidadeSeconds = CrateConfig.rewardSeconds }
	if random:NextNumber() < DiamondConfig.crateChance then
		prize.diamonds = DiamondConfig.crateDiamonds
	end
	local winners = Formulas.crateWinners(crate.damage, crate.maxHealth)
	for player in crate.damage do
		if player.Parent ~= Players then
			continue
		elseif winners[player] then
			local gains = services.RewardService.giveCratePrize(player, prize, crate.regionId)
			Remotes.event("CratePrize"):FireClient(player, crate.position, crate.regionId, gains)
		else
			notify(player, `Deal at least {Format.percent(CrateConfig.minDamageShare)} of the damage to win the prize.`)
		end
	end
end

-- O ataque continua enquanto o jogador está perto e a mesma criatura o segue.
local function stepAttack(player: Player, attack: Attack)
	local living = getLiving(player)
	local follower = services.TempleService.getFollower(player)
	if
		not living
		or not follower
		or follower.id ~= attack.creatureId
		or flatDistance(living.root.Position, attack.crate.position) > CrateConfig.attackDistance
	then
		stopAttack(player)
		return
	end
	if os.clock() < attack.nextHitAt then
		return
	end
	attack.nextHitAt += CrateConfig.hitSeconds
	local crate = attack.crate
	local income =
		Formulas.incomePerSecond(follower.regionId, follower.rarity, follower.modifier, follower.quality)
	-- Só conta o que o caixote ainda tinha.
	local damage = math.min(Formulas.crateDamage(income) * CrateConfig.hitSeconds, crate.health)
	crate.health -= damage
	crate.damage[player] = (crate.damage[player] or 0) + damage
	showHealth(crate)
	if crate.health <= EMPTY then
		breakCrate(crate)
	end
end

local function findPosition(regionId: number): Vector3?
	for _ = 1, 30 do
		local position = services.WorldService.getRandomPoint(regionId, CrateConfig.wallMargin)
		local guardian = services.WorldService.getGuardianCFrame(regionId).Position
		local free = flatDistance(position, guardian) >= CrateConfig.guardianDistance
			and SignMath.getViewDistance(guardian, position) >= CrateConfig.signDistance
		-- Os postes do Eclipse ficam no meio do corredor.
		for _, lamp in VampireMath.getLamps() do
			free = free and flatDistance(position, lamp) >= CrateConfig.crateDistance
		end
		for _, crate in crates do
			free = free and flatDistance(position, crate.position) >= CrateConfig.crateDistance
		end
		if free then
			return position
		end
	end
	return nil
end

function CrateService.init(given: Contracts.Services)
	services = given
	folder = Instance.new("Folder")
	folder.Name = "Crates"
	folder.Parent = Workspace
end

function CrateService.start()
	for regionId in RegionConfig do
		task.spawn(function()
			while true do
				task.wait(random:NextNumber(CrateConfig.minIntervalSeconds, CrateConfig.maxIntervalSeconds))
				CrateService.spawn(regionId)
			end
		end)
	end
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for player, attack in table.clone(attacks) do
				-- Outro jogador pode ter quebrado o mesmo caixote nesta volta.
				if attacks[player] == attack then
					stepAttack(player, attack)
				end
			end
		end
	end)
end

function CrateService.playerRemoving(player: Player)
	setAttack(player, nil)
	for _, crate in crates do
		crate.damage[player] = nil
	end
end

-- Também usado nos testes. Devolve nil se a região já está no limite.
function CrateService.spawn(regionId: number): Vector3?
	local count = 0
	for _, crate in crates do
		if crate.regionId == regionId then
			count += 1
		end
	end
	local position = if count < CrateConfig.maxPerRegion then findPosition(regionId) else nil
	if not position then
		return nil
	end

	local size = CrateConfig.sizes[regionId]
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.Transparency = 1
	root.Size = Vector3.one * size
	root.Position = position + Vector3.yAxis * size / 2
	local model = Instance.new("Model")
	model.Name = "Crate"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	root.Parent = model
	model.PrimaryPart = root

	local maxHealth = Formulas.crateHealth(regionId)
	local crate: Crate = {
		regionId = regionId,
		position = position,
		model = model,
		health = maxHealth,
		maxHealth = maxHealth,
		damage = {},
		broken = false,
	}
	model:SetAttribute("RegionId", regionId)
	model:SetAttribute("MaxHealth", maxHealth)
	model:SetAttribute("LandsAt", Workspace:GetServerTimeNow() + CrateConfig.fallSeconds)
	showHealth(crate)
	table.insert(crates, crate)
	model.Parent = folder

	-- Só dá para atacar depois que ele chega ao chão.
	task.delay(CrateConfig.fallSeconds, function()
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Attack"
		prompt.ObjectText = "Crate"
		prompt.MaxActivationDistance = CrateConfig.promptDistance
		prompt.RequiresLineOfSight = false
		prompt.Triggered:Connect(function(player: Player)
			startAttack(player, crate)
		end)
		prompt.Parent = root
	end)
	return position
end

return CrateService
