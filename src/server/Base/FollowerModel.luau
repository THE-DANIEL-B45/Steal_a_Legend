--!strict
-- Cópia da criatura que acompanha o jogador. A original continua no slot.
-- O servidor só diz de quem ela é e o que ataca; cada cliente a move (client/World/Followers).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local FollowerConfig = require(ReplicatedStorage.Shared.Config.FollowerConfig)

local FollowerModel = {}

local models: { [Player]: Model } = {}
local folder: Folder

function FollowerModel.init()
	folder = Instance.new("Folder")
	folder.Name = "Followers"
	folder.Parent = Workspace
end

function FollowerModel.clear(player: Player)
	if models[player] then
		models[player]:Destroy()
		models[player] = nil
	end
end

function FollowerModel.show(player: Player, model: Model)
	FollowerModel.clear(player)
	model:ScaleTo(FollowerConfig.scale)
	-- No servidor o modelo não sai do lugar: sem isto, sumiria para quem está longe dele.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model:SetAttribute("OwnerUserId", player.UserId)
	model.Parent = folder
	models[player] = model
end

-- Manda a criatura até `target`, no chão, para atacar o que está à frente dela.
function FollowerModel.send(player: Player, target: CFrame)
	local model = models[player]
	if model then
		model:SetAttribute("AttackFrom", target)
	end
end

function FollowerModel.recall(player: Player)
	local model = models[player]
	if model then
		model:SetAttribute("AttackFrom", nil)
	end
end

return FollowerModel
