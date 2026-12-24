--!strict
-- Cópia da criatura seguidora, presa atrás do jogador. A original continua no slot.
local Workspace = game:GetService("Workspace")

local SCALE = 0.6
local OFFSET = Vector3.new(3, 0, 4) -- à direita e atrás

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
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid then
		model:Destroy()
		return
	end
	model:ScaleTo(SCALE)
	-- O pivô do modelo fica no chão.
	local ground = humanoid.HipHeight + root.Size.Y / 2
	model:PivotTo(root.CFrame * CFrame.new(OFFSET - Vector3.yAxis * ground))
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = part
			weld.Parent = part
			part.Anchored = false
		end
	end
	model.Parent = folder
	models[player] = model
end

return FollowerModel
