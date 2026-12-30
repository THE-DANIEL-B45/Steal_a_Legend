--!strict
-- Dono dos ovos no ninho, na mão e no chão.
--
-- Fuga: começa quando um jogador pega um ovo e termina quando o ovo volta ao ninho, chega à zona
-- segura, muda de dono ou o jogador sai. Continua enquanto o ovo está no chão. Cada jogador tem
-- no máximo uma, e só endRun a encerra, para eggGone ser chamado exatamente uma vez.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local EggConfig = require(Shared.Config.EggConfig)
local EggLookConfig = require(Shared.Config.EggLookConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local TutorialConfig = require(Shared.Config.TutorialConfig)
local Types = require(Shared.Types)
local WorldConfig = require(Shared.Config.WorldConfig)
local Formulas = require(Shared.Formulas)
local Label = require(Shared.Label)
local Remotes = require(Shared.Remotes)
local Contracts = require(script.Parent.Parent.Contracts)
local NameTag = require(script.Parent.Parent.World.NameTag)
local getLiving = require(script.Parent.getLiving)

type Egg = {
	regionId: number,
	rarity: string,
	modifier: string,
	normal: { rarity: string, modifier: string }?, -- como era antes do evento que o melhorou
	state: "nest" | "carried" | "dropped" | "gone",
	owner: Player?, -- de quem é a fuga atual
	character: Model?, -- quem segura o ovo
	reservedFor: Player?, -- ovo do tutorial: só esse jogador pega
	drops: number, -- quedas desde que saiu do ninho, com qualquer jogador
	returnsAt: number, -- os.clock(), só no chão
	countdown: TextLabel?, -- só no chão
	model: Model?,
}

-- O ovo pertence ao ninho até ser entregue ou renovado, mesmo na mão ou no chão.
type Nest = { regionId: number, cframe: CFrame, egg: Egg? }

local EggService = {}

local services: Contracts.Services
local nests: { Nest } = {}
local runs: { [Player]: Egg } = {}
local reserved: { { player: Player, nest: Nest } } = {} -- também estão em nests
local raise: "rarity" | "modifier" | nil = nil -- o que os ovos dos ninhos ganham durante um evento
local random = Random.new()
local folder: Folder

local function notify(player: Player, message: string)
	Remotes.event("Notify"):FireClient(player, message)
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- O modelo é refeito a cada troca de lugar: assim nada do estado anterior sobra nele, e o ovo
-- sobrevive mesmo que o personagem que o carregava tenha sido destruído.
local function clearModel(egg: Egg)
	if egg.model then
		egg.model:Destroy()
		egg.model = nil
	end
	egg.countdown = nil
end

local function newModel(egg: Egg, wild: boolean): Model
	clearModel(egg)
	local model = services.ModelService.createEgg(egg.regionId, egg.rarity, egg.modifier, wild)
	if egg.reservedFor then
		model:SetAttribute("OnlyFor", egg.reservedFor.UserId) -- EggPrompts esconde dos outros
	end
	egg.model = model
	return model
end

local function endRun(egg: Egg)
	local owner = egg.owner
	if owner then
		egg.owner = nil
		egg.character = nil
		runs[owner] = nil
		services.GuardianService.eggGone(owner, egg.regionId)
	end
end

-- Mão esquerda: a direita fica livre para o item equipado da mochila.
local function showInHand(egg: Egg, character: Model)
	local model = newModel(egg, false)
	local size = model:GetExtentsSize()
	local hand = (
		character:FindFirstChild("LeftHand")
		or character:FindFirstChild("Left Arm")
		or character:FindFirstChild("HumanoidRootPart")
	) :: BasePart
	-- Em pé, à frente da mão.
	local grip = CFrame.new(0, -size.Y / 2, -size.Z / 2)
	model:PivotTo(hand.CFrame * grip)
	local pivot = model:GetPivot()
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local weld = Instance.new("Weld")
			weld.Part0 = hand
			weld.Part1 = part
			weld.C0 = grip
			weld.C1 = part.CFrame:ToObjectSpace(pivot)
			weld.Parent = part
			part.CanCollide = false
			part.Massless = true
			part.Anchored = false
		end
	end
	model.Parent = folder
end

local function pickUp(player: Player, egg: Egg)
	if egg.state ~= "nest" and egg.state ~= "dropped" then
		return
	end
	local model = egg.model
	local living = getLiving(player)
	if not model or not living or services.CombatService.isDown(player) then
		return
	end
	local position = living.root.Position
	if
		services.WorldService.isInSafeZone(position)
		or flatDistance(position, model:GetPivot().Position) > EggConfig.pickupDistance + EggConfig.pickupTolerance
	then
		return
	end
	-- Novato só pega o próprio ovo, e ninguém pega o dele. O cliente já esconde essas opções.
	if egg.reservedFor ~= (if services.TutorialService.isActive(player) then player else nil) then
		return
	end
	if EggService.isCarrying(player) then
		notify(player, "You're already carrying an egg.")
		return
	end
	if not services.TempleService.hasInventorySpace(player) then
		notify(player, "Your inventory is full.")
		return
	end

	local recovered = egg.owner == player
	if not recovered then
		endRun(egg)
		-- Pegar outro ovo abandona o que o jogador tinha deixado no chão.
		local abandoned = runs[player]
		if abandoned then
			endRun(abandoned)
		end
	end
	egg.state = "carried"
	egg.owner = player
	egg.character = living.character
	runs[player] = egg
	showInHand(egg, living.character)
	-- Para fugir já podendo bater e defender. No tutorial o bastão não funciona.
	if not services.TutorialService.isActive(player) then
		services.CombatService.equipBat(player)
	end

	if not recovered then
		services.GuardianService.eggStolen(player, egg.regionId)
	end
end

-- Devolve também a altura do topo do texto (NameTag.addToEgg).
local function showOnGround(egg: Egg, cframe: CFrame): (Model, number)
	local model = newModel(egg, true)
	model:PivotTo(cframe)
	local textTop = NameTag.addToEgg(model, egg.rarity, egg.modifier)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Grab egg"
	prompt.ObjectText = Label.egg(egg.rarity)
	prompt.MaxActivationDistance = EggConfig.pickupDistance
	prompt.HoldDuration = EggConfig.pickupHoldSeconds
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player: Player)
		pickUp(player, egg)
	end)
	prompt.Parent = model.PrimaryPart

	model.Parent = folder
	return model, textTop
end

-- O ovo do tutorial fica no chão: não há ninho no lugar dele.
local function showInNest(nest: Nest, egg: Egg)
	showOnGround(egg, nest.cframe * CFrame.new(0, if egg.reservedFor then 0 else EggLookConfig.nestHeight, 0))
end

-- Logo acima do nome do ovo.
local function addCountdown(egg: Egg, model: Model, textTop: number)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Countdown"
	gui.Size = UDim2.fromOffset(60, 60)
	gui.StudsOffsetWorldSpace = Vector3.new(0, textTop, 0)
	gui.SizeOffset = Vector2.new(0, 0.5) -- cresce para cima, sem cobrir o nome de longe
	gui.AlwaysOnTop = true
	gui.Adornee = model.PrimaryPart
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = tostring(EggConfig.droppedSeconds)
	label.Parent = gui
	gui.Parent = model
	egg.countdown = label
end

-- O que um evento melhorou volta a ser como era.
local function restore(egg: Egg)
	if egg.normal then
		egg.rarity, egg.modifier = egg.normal.rarity, egg.normal.modifier
		egg.normal = nil
	end
end

local function putInNest(nest: Nest, egg: Egg)
	egg.state = "nest"
	egg.drops = 0
	-- O evento acabou com ele na mão ou no chão.
	if not raise then
		restore(egg)
	end
	showInNest(nest, egg)
	endRun(egg)
end

local function findNest(egg: Egg): Nest?
	for _, nest in nests do
		if nest.egg == egg then
			return nest
		end
	end
	return nil
end

local function newEgg(regionId: number, rarity: string, modifier: string): Egg
	return {
		regionId = regionId,
		rarity = rarity,
		modifier = modifier,
		normal = nil,
		state = "nest",
		owner = nil,
		character = nil,
		reservedFor = nil,
		drops = 0,
		returnsAt = 0,
		countdown = nil,
		model = nil,
	}
end

local function applyRaise(egg: Egg)
	restore(egg)
	if raise then
		egg.normal = { rarity = egg.rarity, modifier = egg.modifier }
	end
	if raise == "rarity" then
		egg.rarity = Formulas.raiseRarity(egg.rarity)
	elseif raise == "modifier" then
		egg.modifier = Formulas.raiseModifier(egg.modifier)
	end
end

-- Tira do mapa o ninho reservado. O ovo dele, se estiver com o jogador, vai junto.
local function clearReserved(player: Player)
	for index, nest in reserved do
		if nest.player == player then
			table.remove(reserved, index)
			local nestIndex = table.find(nests, nest.nest)
			if nestIndex then
				table.remove(nests, nestIndex)
			end
			local egg = nest.nest.egg
			if egg then
				nest.nest.egg = nil
				egg.state = "gone"
				clearModel(egg)
				endRun(egg)
			end
			return
		end
	end
end

local function deliver(nest: Nest, egg: Egg, player: Player)
	-- Tira o ovo do mundo antes de entregar: um erro em addEgg não pode entregar duas vezes.
	egg.state = "gone"
	nest.egg = nil
	clearModel(egg)
	endRun(egg)
	if not services.TempleService.addEgg(player, egg.regionId, egg.rarity, egg.modifier, false, egg.reservedFor ~= nil) then
		nest.egg = egg
		putInNest(nest, egg)
		notify(player, "Couldn't store the egg. It went back to the nest.")
	else
		clearReserved(player)
		services.TradeService.regionReached(player, egg.regionId)
	end
end

local function updateCarried(nest: Nest, egg: Egg)
	local player = egg.owner :: Player
	local living = getLiving(player)
	-- Morreu, reiniciou, renasceu ou saiu.
	if not living or living.character ~= egg.character then
		putInNest(nest, egg)
	elseif services.WorldService.isInSafeZone(living.root.Position) then
		deliver(nest, egg, player)
	end
end

local function updateDropped(nest: Nest, egg: Egg)
	local remaining = egg.returnsAt - os.clock()
	if remaining <= 0 then
		putInNest(nest, egg)
	elseif egg.countdown then
		egg.countdown.Text = tostring(math.ceil(remaining))
	end
end

-- Caiu vezes demais: o ninho fica vazio até a noite, como se o ovo tivesse sido entregue.
local function crack(nest: Nest, egg: Egg, position: Vector3)
	egg.state = "gone"
	nest.egg = nil
	clearModel(egg)
	endRun(egg)
	Remotes.event("EggCracked"):FireAllClients(position)
end

function EggService.init(allServices: Contracts.Services)
	services = allServices
end

function EggService.start()
	folder = Instance.new("Folder")
	folder.Name = "Eggs"
	folder.Parent = Workspace
	for regionId in RegionConfig do
		for _, cframe in services.WorldService.getEggCFrames(regionId) do
			table.insert(nests, { regionId = regionId, cframe = cframe })
		end
	end
	EggService.renewAll()

	RunService.Heartbeat:Connect(function()
		for _, nest in nests do
			local egg = nest.egg
			if egg and egg.state == "carried" then
				updateCarried(nest, egg)
			elseif egg and egg.state == "dropped" then
				updateDropped(nest, egg)
			end
		end
	end)
end

function EggService.playerRemoving(player: Player)
	clearReserved(player)
	local egg = runs[player]
	if not egg then
		return
	end
	if egg.state == "carried" then
		EggService.returnEgg(player)
	else
		-- O ovo no chão continua disponível até o contador acabar.
		endRun(egg)
	end
end

function EggService.isCarrying(player: Player): boolean
	local egg = runs[player]
	return egg ~= nil and egg.state == "carried"
end

function EggService.dropEgg(player: Player)
	local egg = runs[player]
	if not egg or egg.state ~= "carried" then
		return
	end
	local living = getLiving(player)
	local nest = findNest(egg)
	if not living or not nest then
		EggService.returnEgg(player)
		return
	end

	local halfWidth = WorldConfig.corridorWidth / 2 - EggConfig.dropMargin
	local length = #RegionConfig * WorldConfig.regionLength
	local position = living.root.Position
	local ground = Vector3.new(
		math.clamp(position.X, -halfWidth, halfWidth),
		nest.cframe.Y,
		math.clamp(position.Z, -length + EggConfig.dropMargin, -EggConfig.dropMargin)
	)
	-- O do tutorial é de um jogador só: não há com quem fazer escadinha.
	if not egg.reservedFor then
		egg.drops += 1
		if egg.drops > EggConfig.maxDrops then
			crack(nest, egg, ground)
			return
		end
	end
	egg.state = "dropped"
	egg.character = nil
	egg.returnsAt = os.clock() + EggConfig.droppedSeconds
	addCountdown(egg, showOnGround(egg, nest.cframe.Rotation + ground))
end

function EggService.returnEgg(player: Player)
	local egg = runs[player]
	local nest = egg and findNest(egg)
	if egg and nest then
		putInNest(nest, egg)
	end
end

function EggService.getEggState(player: Player): string?
	local egg = runs[player]
	return egg and egg.state
end

-- Onde está o ovo do tutorial desse jogador, no ninho ou no chão.
function EggService.getTutorialEgg(player: Player): Vector3
	for _, entry in reserved do
		local egg = entry.nest.egg
		if entry.player == player and egg and egg.model then
			return egg.model:GetPivot().Position
		end
	end
	clearReserved(player)
	local cframe = services.WorldService.getTutorialEggCFrame(TutorialConfig.regionId)
	local egg = newEgg(TutorialConfig.regionId, TutorialConfig.eggRarity, "Nenhum")
	egg.reservedFor = player
	local nest: Nest = { regionId = TutorialConfig.regionId, cframe = cframe, egg = egg }
	table.insert(nests, nest)
	table.insert(reserved, { player = player, nest = nest })
	showInNest(nest, egg)
	return cframe.Position
end

function EggService.renewAll()
	while reserved[1] do
		clearReserved(reserved[1].player)
	end
	for _, nest in nests do
		local old = nest.egg
		if old then
			old.state = "gone"
			clearModel(old)
			endRun(old)
		end
		local egg = newEgg(
			nest.regionId,
			Formulas.rollRarity(random:NextNumber()),
			Formulas.rollModifier(random:NextNumber())
		)
		applyRaise(egg)
		nest.egg = egg
		showInNest(nest, egg)
	end
end

function EggService.getModifiedEggs(): { Types.NestEgg }
	local eggs: { Types.NestEgg } = {}
	for _, nest in nests do
		local egg = nest.egg
		if egg and egg.state == "nest" and egg.modifier ~= "Nenhum" then
			table.insert(eggs, { regionId = egg.regionId, rarity = egg.rarity, modifier = egg.modifier })
		end
	end
	return eggs
end

function EggService.setRaise(kind: "rarity" | "modifier" | nil)
	raise = kind
	for _, nest in nests do
		local egg = nest.egg
		if egg and egg.state == "nest" and not egg.reservedFor and (kind or egg.normal) then
			applyRaise(egg)
			showInNest(nest, egg)
		end
	end
end

return EggService
