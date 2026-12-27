--!strict
-- Caixotes que caem nas regiões e o ataque dos seguidores a eles.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local CrateConfig = require(Shared.Config.CrateConfig)
local DiamondConfig = require(Shared.Config.DiamondConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local RegionConfig = require(Shared.Config.RegionConfig)
local Remotes = require(Shared.Remotes)
local Types = require(Shared.Types)
local getLiving = require(script.Parent.getLiving)

local TICK_SECONDS = 0.25
local EMPTY = 1e-6 -- vida; folga para a soma de frações não deixar um resto invisível
local BREAK_SECONDS = 0.1 -- até sumir, para os clientes receberem a vida zerada e tocarem o som
local FOLLOWER_DISTANCE = 4 -- do centro do caixote à criatura que o ataca

type Crate = {
	regionId: number,
	position: Vector3,
	model: Model,
	health: number,
	maxHealth: number,
	bar: Frame,
	label: TextLabel,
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

local function createHealthBar(model: Model): (Frame, TextLabel)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Health"
	gui.Size = UDim2.fromScale(6, 1)
	gui.StudsOffsetWorldSpace = Vector3.new(0, model:GetExtentsSize().Y / 2 + 1.5, 0)
	gui.MaxDistance = 80
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
	back.BorderSizePixel = 0
	back.Parent = gui
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromScale(1, 1)
	bar.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
	bar.BorderSizePixel = 0
	bar.Parent = back
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = back
	gui.Adornee = model.PrimaryPart
	gui.Parent = model
	return bar, label
end

local function showHealth(crate: Crate)
	crate.model:SetAttribute("HealthLeft", if crate.health <= EMPTY then 0 else crate.health) -- para os sons (CrateSounds)
	crate.bar.Size = UDim2.fromScale(math.clamp(crate.health / crate.maxHealth, 0, 1), 1)
	-- Para cima: nunca mostra 0 com o caixote inteiro.
	crate.label.Text = `{Format.number(math.ceil(crate.health))} / {Format.number(math.ceil(crate.maxHealth))}`
end

local function stopAttack(player: Player)
	if attacks[player] then
		attacks[player] = nil
		services.TempleService.recallFollower(player)
	end
end

local function startAttack(player: Player, crate: Crate)
	local current = attacks[player]
	if crate.broken or (current and current.crate == crate) then
		return
	end
	if services.TutorialService.isActive(player) then
		notify(player, "Termine o tutorial para quebrar caixotes.")
		return
	end
	local living = getLiving(player)
	local follower = services.TempleService.getFollower(player)
	if not living or flatDistance(living.root.Position, crate.position) > CrateConfig.attackDistance then
		return
	end
	if not follower then
		notify(player, "Escolha uma criatura para seguir você: ela quebra o caixote.")
		return
	end
	attacks[player] = { crate = crate, creatureId = follower.id, nextHitAt = os.clock() + CrateConfig.hitSeconds }

	-- Do lado de onde o jogador está, de frente para o caixote.
	local offset = (living.root.Position - crate.position) * Vector3.new(1, 0, 1)
	local side = if offset.Magnitude > 0.01 then offset.Unit else Vector3.zAxis
	services.TempleService.sendFollower(
		player,
		CFrame.lookAt(crate.position + side * FOLLOWER_DISTANCE, crate.position)
	)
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
			services.RewardService.givePrize(player, prize, crate.regionId)
		else
			notify(player, `Cause pelo menos {Format.percent(CrateConfig.minDamageShare)} do dano para ganhar o prêmio.`)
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
		local free = flatDistance(position, services.WorldService.getGuardianCFrame(regionId).Position)
			>= CrateConfig.guardianDistance
		for _, crate in crates do
			free = free and flatDistance(position, crate.position) >= CrateConfig.crateDistance
		end
		if free then
			return position
		end
	end
	return nil
end

local function fall(model: Model, position: Vector3)
	local startedAt = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function()
		local progress = math.min((os.clock() - startedAt) / CrateConfig.fallSeconds, 1)
		if model.Parent then
			model:PivotTo(CFrame.new(position + Vector3.yAxis * CrateConfig.fallHeight * (1 - progress ^ 2)))
		end
		if progress == 1 or not model.Parent then
			connection:Disconnect()
		end
	end)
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
	attacks[player] = nil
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

	local model = services.ModelService.createCrate()
	local bar, label = createHealthBar(model)
	local maxHealth = Formulas.crateHealth(regionId)
	local crate: Crate = {
		regionId = regionId,
		position = position,
		model = model,
		health = maxHealth,
		maxHealth = maxHealth,
		bar = bar,
		label = label,
		damage = {},
		broken = false,
	}
	showHealth(crate)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Atacar"
	prompt.ObjectText = "Caixote"
	prompt.MaxActivationDistance = CrateConfig.promptDistance
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player: Player)
		startAttack(player, crate)
	end)
	prompt.Parent = model.PrimaryPart

	table.insert(crates, crate)
	model:PivotTo(CFrame.new(position + Vector3.yAxis * CrateConfig.fallHeight))
	model.Parent = folder
	fall(model, position)
	return position
end

return CrateService
