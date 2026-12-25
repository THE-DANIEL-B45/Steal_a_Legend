--!strict
-- Cópia da criatura seguidora, presa atrás do jogador ou solta para atacar. A original continua no slot.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SCALE = 0.6
local MOVE_SECONDS = 0.4
local OFFSET = Vector3.new(3, 0, 4) -- à direita e atrás

local FollowerModel = {}

local models: { [Player]: Model } = {}
local away: { [Player]: boolean } = {} -- solto do jogador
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
	away[player] = nil
end

local function attach(player: Player, model: Model): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid then
		return false
	end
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
	return true
end

function FollowerModel.show(player: Player, model: Model)
	FollowerModel.clear(player)
	model:ScaleTo(SCALE)
	if not attach(player, model) then
		model:Destroy()
		return
	end
	model.Parent = folder
	models[player] = model
end

-- Solta a criatura e a leva até `target`, no chão.
function FollowerModel.send(player: Player, target: CFrame)
	local model = models[player]
	if not model then
		return
	end
	away[player] = true
	for _, object in model:GetDescendants() do
		if object:IsA("WeldConstraint") then
			object:Destroy()
		elseif object:IsA("BasePart") then
			object.Anchored = true
		end
	end
	local from = model:GetPivot()
	local startedAt = os.clock()
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function()
		local progress = math.min((os.clock() - startedAt) / MOVE_SECONDS, 1)
		-- Voltou ou foi trocada no caminho.
		if models[player] ~= model or not away[player] then
			connection:Disconnect()
			return
		end
		model:PivotTo(from:Lerp(target, progress))
		if progress == 1 then
			connection:Disconnect()
		end
	end)
end

function FollowerModel.recall(player: Player)
	local model = models[player]
	if model and away[player] then
		away[player] = nil
		attach(player, model)
	end
end

return FollowerModel
