--!strict
-- Bastão, parry, knockback e queda.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimationConfig = require(ReplicatedStorage.Shared.Config.AnimationConfig)
local CombatConfig = require(ReplicatedStorage.Shared.Config.CombatConfig)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.getLiving)
local createBat = require(script.Parent.createBat)
local recentPath = require(script.Parent.recentPath)

local HIT_DELAY_SECONDS = 0.6 -- folga para a ida e a volta até quem bate

local CombatService = {}

local services: Contracts.Services
-- O personagem que caiu: quem renasce não continua caído.
local down: { [Player]: Model } = {}
local protectedUntil: { [Player]: number } = {} -- os.clock(); contra o bastão, os raios e os vampiros, não contra guardiões
local parriedAt: { [Player]: number } = {} -- os.clock() em que levantou a defesa
local swings: { [Player]: { at: number, hit: boolean } } = {} -- o último golpe; os.clock()
local swingCount: { [Player]: number } = {}
local held: { [Player]: { character: Model, release: () -> () } } = {}

function CombatService.init(allServices: Contracts.Services)
	services = allServices
end

function CombatService.playerRemoving(player: Player)
	down[player] = nil
	parriedAt[player] = nil
	protectedUntil[player] = nil
	swings[player] = nil
	swingCount[player] = nil
	held[player] = nil
end

-- O cliente simula o próprio personagem e ignora impulsos do servidor, mas obedece a
-- constraints replicadas. Por isso o empurrão é feito com elas.
local function push(root: BasePart, direction: Vector3)
	local attachment = Instance.new("Attachment")
	attachment.Name = "Knockback"

	local linear = Instance.new("LinearVelocity")
	linear.Attachment0 = attachment
	linear.RelativeTo = Enum.ActuatorRelativeTo.World
	linear.VectorVelocity = direction * CombatConfig.knockbackSpeed + Vector3.yAxis * CombatConfig.knockbackUpSpeed
	linear.MaxForce = root.AssemblyMass * CombatConfig.knockbackAcceleration
	linear.Parent = attachment

	local angular = Instance.new("AngularVelocity")
	angular.Attachment0 = attachment
	angular.RelativeTo = Enum.ActuatorRelativeTo.World
	angular.AngularVelocity = Vector3.yAxis:Cross(direction) * CombatConfig.knockbackSpin
	angular.MaxTorque = root.AssemblyMass * CombatConfig.knockbackAcceleration
	angular.Parent = attachment

	attachment.Parent = root
	task.delay(CombatConfig.knockbackSeconds, function()
		attachment:Destroy()
	end)
end

function CombatService.isDown(player: Player): boolean
	local character = down[player]
	return character ~= nil and character == player.Character
end

-- Acabou de se levantar.
function CombatService.isProtected(player: Player): boolean
	return os.clock() < (protectedUntil[player] or 0)
end

function CombatService.protect(player: Player, seconds: number)
	protectedUntil[player] = math.max(protectedUntil[player] or 0, os.clock() + seconds)
end

function CombatService.isHeld(player: Player): boolean
	local entry = held[player]
	return entry ~= nil and entry.character == player.Character
end

-- Prende o jogador em `position`, sem derrubar nem tirar o ovo. Ser derrubado o solta.
function CombatService.hold(player: Player, position: Vector3, seconds: number)
	local living = getLiving(player)
	if not living or CombatService.isDown(player) or CombatService.isHeld(player) then
		return
	end
	local humanoid, root = living.humanoid, living.root
	-- Ele já passou um pouco do ponto na própria tela: o puxão o traz de volta. Só na horizontal.
	local attachment = Instance.new("Attachment")
	attachment.Name = "Hold"
	local align = Instance.new("AlignPosition")
	align.Mode = Enum.PositionAlignmentMode.OneAttachment
	align.Attachment0 = attachment
	align.Position = position
	align.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	align.MaxAxesForce = Vector3.new(1, 0, 1) * root.AssemblyMass * CombatConfig.knockbackAcceleration
	align.Responsiveness = 40
	align.Parent = attachment
	attachment.Parent = root
	local jumpHeight = humanoid.JumpHeight
	humanoid.JumpHeight = 0

	local entry
	entry = {
		character = living.character,
		release = function()
			if held[player] ~= entry then
				return
			end
			held[player] = nil
			attachment:Destroy()
			humanoid.JumpHeight = jumpHeight
			services.SpeedService.refreshWalkSpeed(player)
		end,
	}
	held[player] = entry
	services.SpeedService.refreshWalkSpeed(player)
	task.delay(seconds, entry.release)
end

function CombatService.releaseHold(player: Player)
	if held[player] then
		held[player].release()
	end
end

function CombatService.knockDown(player: Player, direction: Vector3, seconds: number?)
	local living = getLiving(player)
	if not living or CombatService.isDown(player) then
		return
	end
	local character, humanoid = living.character, living.humanoid
	CombatService.releaseHold(player)

	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude < 0.01 then
		flat = -living.root.CFrame.LookVector * Vector3.new(1, 0, 1)
	end
	-- Quem já está tombado pode não ter frente horizontal.
	flat = if flat.Magnitude < 0.01 then Vector3.zAxis else flat.Unit

	down[player] = character
	humanoid.PlatformStand = true
	services.SpeedService.refreshWalkSpeed(player)
	push(living.root, flat)

	task.delay(seconds or CombatConfig.knockdownSeconds, function()
		-- Renasceu ou saiu enquanto estava caído.
		if down[player] ~= character then
			return
		end
		down[player] = nil
		if player.Character == character then
			humanoid.PlatformStand = false
			protectedUntil[player] = os.clock() + CombatConfig.standUpProtectionSeconds
			services.SpeedService.refreshWalkSpeed(player)
		end
	end)
end

local function isHoldingBat(character: Model): boolean
	local tool = character:FindFirstChildOfClass("Tool")
	return tool ~= nil and tool:GetAttribute("IsBat") == true
end

local function getBatLevel(player: Player): number
	local data = services.DataService.get(player)
	return math.clamp((if data then data.rebirths else 0) + 1, 1, #CombatConfig.bats)
end

local function removeBat(container: Instance?)
	for _, tool in if container then container:GetChildren() else {} do
		if tool:IsA("Tool") and tool:GetAttribute("IsBat") then
			tool:Destroy()
		end
	end
end

-- O do rebirth atual, no lugar do antigo; quem estava com ele na mão continua com o bastão na mão.
-- StarterGear é copiado pelo Roblox a cada nascimento, antes dos itens do jogador.
function CombatService.giveBat(player: Player)
	local gear = player:WaitForChild("StarterGear", 10)
	local level = getBatLevel(player)
	local character = player.Character
	local wasHeld = character ~= nil and isHoldingBat(character)
	local backpack = player:FindFirstChildOfClass("Backpack")
	removeBat(gear)
	removeBat(character)
	removeBat(backpack)
	createBat(level).Parent = gear
	if backpack then
		createBat(level).Parent = backpack
	end
	if wasHeld then
		CombatService.equipBat(player)
	end
end

function CombatService.equipBat(player: Player)
	local living = getLiving(player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	for _, tool in if living and backpack then backpack:GetChildren() else {} do
		if tool:IsA("Tool") and tool:GetAttribute("IsBat") then
			(living :: any).humanoid:EquipTool(tool)
			return
		end
	end
end

-- Quem bate vê o golpe na própria tela, e é ela que diz quem o arco tocou (client/Input/Bat). Aqui só se
-- confere se era possível: o alvo passou há pouco perto dele.
local function checkHit(attacker: getLiving.Living, target: Player): Vector3?
	local living = getLiving(target)
	if
		not living
		or CombatService.isDown(target)
		or CombatService.isProtected(target)
		or services.TutorialService.isActive(target)
		or services.WorldService.isInSafeZone(living.root.Position)
	then
		return nil
	end
	local offset = recentPath(target, living.root, attacker.root.Position) - attacker.root.Position
	local distance = (offset * Vector3.new(1, 0, 1)).Magnitude
	return if distance <= CombatConfig.batRange + CombatConfig.batTolerance then offset else nil
end

-- Quem pode usar o bastão agora; senão, o motivo.
local function checkBat(player: Player): (getLiving.Living?, Types.Result)
	local living = getLiving(player)
	if not living or CombatService.isDown(player) or not isHoldingBat(living.character) then
		return nil, { ok = false }
	end
	if services.WorldService.isInSafeZone(living.root.Position) then
		return nil, { ok = false, message = "The bat only works in the corridor." }
	end
	if services.TutorialService.isActive(player) then
		return nil, { ok = false, message = "The bat unlocks at the end of the tutorial." }
	end
	return living, { ok = true }
end

local function isParrying(player: Player): boolean
	return os.clock() - (parriedAt[player] or -math.huge) <= CombatConfig.parrySeconds
end

local function parry(player: Player): Types.Result
	local living, result = checkBat(player)
	if not living then
		return result
	end
	local now = os.clock()
	if now - (parriedAt[player] or -math.huge) < CombatConfig.parryCooldownSeconds then
		return { ok = false }
	end
	parriedAt[player] = now
	Remotes.event("Parried"):FireAllClients(player.UserId, false)
	return result
end

local function hitWithBat(player: Player, userId: any): Types.Result
	local living, result = checkBat(player)
	local target = if type(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	local swing = swings[player]
	if not living or not target or target == player or not swing or swing.hit then
		return { ok = false }
	elseif os.clock() - swing.at > CombatConfig.batHitSeconds + HIT_DELAY_SECONDS then
		return { ok = false }
	end
	local offset = checkHit(living, target)
	if not offset then
		return { ok = false }
	end
	swing.hit = true
	local bat = living.character:FindFirstChildOfClass("Tool") :: Tool
	local targetRoot = (getLiving(target) :: getLiving.Living).root
	local fallen, direction = target, targetRoot.Position - living.root.Position
	if isParrying(target) then
		fallen, direction = player, -direction
		Remotes.event("Parried"):FireAllClients(target.UserId, true)
	else
		bat:SetAttribute("HitAt", living.root.Position + offset)
	end
	-- Não conta como golpe do guardião: os golpes ficam com GuardianService.
	services.EggService.dropEgg(fallen)
	CombatService.knockDown(fallen, direction)
	return result
end

local function swingBat(player: Player): Types.Result
	local living, result = checkBat(player)
	if not living then
		return result
	end
	local now = os.clock()
	local last = swings[player]
	if last and now - last.at < CombatConfig.bats[getBatLevel(player)].cooldownSeconds then
		return { ok = false }
	end
	swings[player] = { at = now, hit = false }
	local bat = living.character:FindFirstChildOfClass("Tool") :: Tool
	swingCount[player] = (swingCount[player] or 0) % #AnimationConfig.swings + 1
	bat:SetAttribute("Swing", swingCount[player]) -- qual das sequências de golpe
	bat:SetAttribute("SwungAt", now) -- client/World/BatEffects
	return result
end

-- Um de cada, para as fotos da janela de Rebirth.
local function showBats()
	local folder = Instance.new("Folder")
	folder.Name = "Bats"
	for level in CombatConfig.bats do
		local bat = createBat(level)
		bat.Name = tostring(level)
		bat.Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

function CombatService.start()
	showBats()
	Remotes.func("SwingBat").OnServerInvoke = swingBat
	Remotes.func("HitWithBat").OnServerInvoke = hitWithBat
	Remotes.func("Parry").OnServerInvoke = parry
end

function CombatService.playerReady(player: Player)
	CombatService.giveBat(player)
end

return CombatService
