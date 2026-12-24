--!strict
-- Knockback e queda.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatConfig = require(ReplicatedStorage.Shared.Config.CombatConfig)
local Contracts = require(script.Parent.Parent.Contracts)
local getLiving = require(script.Parent.getLiving)

local CombatService = {}

local services: Contracts.Services
-- O personagem que caiu: quem renasce não continua caído.
local down: { [Player]: Model } = {}

function CombatService.init(allServices: Contracts.Services)
	services = allServices
end

function CombatService.playerRemoving(player: Player)
	down[player] = nil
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

function CombatService.knockDown(player: Player, direction: Vector3)
	local living = getLiving(player)
	if not living or CombatService.isDown(player) then
		return
	end
	local character, humanoid = living.character, living.humanoid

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

	task.delay(CombatConfig.knockdownSeconds, function()
		-- Renasceu ou saiu enquanto estava caído.
		if down[player] ~= character then
			return
		end
		down[player] = nil
		if player.Character == character then
			humanoid.PlatformStand = false
			services.SpeedService.refreshWalkSpeed(player)
		end
	end)
end

return CombatService
