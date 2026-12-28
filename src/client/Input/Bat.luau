--!strict
-- Clique ou toque com o bastão na mão: pede o golpe ao servidor e diz quem o arco tocou nesta tela.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local BatMath = require(Shared:WaitForChild("BatMath"))
local CombatConfig = require(Shared.Config.CombatConfig)

local UI = script.Parent.Parent.UI
local BatBar = require(UI:WaitForChild("BatBar"))
local Rhythm = require(UI:WaitForChild("Rhythm"))
local request = require(UI.request)

local Bat = {}

local function getRoot(character: Instance?): BasePart?
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- Enquanto o arco está na tela. O servidor aceita um só por golpe e recusa quem não pode apanhar.
local function findHits(tool: Tool)
	local tried: { [Player]: boolean } = {}
	local endsAt = os.clock() + CombatConfig.batHitSeconds
	while os.clock() < endsAt and tool.Parent == Players.LocalPlayer.Character do
		local root = getRoot(tool.Parent)
		local reached: { { player: Player, distance: number } } = {}
		for _, player in Players:GetPlayers() do
			local target = if player ~= Players.LocalPlayer and not tried[player] then getRoot(player.Character) else nil
			local distance = if root and target
				then BatMath.getReach(root.CFrame.LookVector, target.Position - root.Position)
				else nil
			if distance then
				table.insert(reached, { player = player, distance = distance })
			end
		end
		table.sort(reached, function(a, b)
			return a.distance < b.distance
		end)
		for _, entry in reached do
			tried[entry.player] = true
			task.spawn(request, "HitWithBat", entry.player.UserId)
		end
		RunService.Heartbeat:Wait()
	end
end

local function swing(tool: Tool)
	if Rhythm.isPlaying() then
		return
	end
	local clickedAt = os.clock()
	if not request("SwingBat") then
		return
	end
	BatBar.show(clickedAt, tool:GetAttribute("Cooldown") :: number)
	task.spawn(findHits, tool)
	local humanoid = tool.Parent and tool.Parent:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.RigType == Enum.HumanoidRigType.R6 then
		-- O R15 usa World/BatPose. No R6, o script de animação padrão do Roblox lê este valor e toca o golpe.
		local animation = Instance.new("StringValue")
		animation.Name = "toolanim"
		animation.Value = "Slash"
		animation.Parent = tool
	end
end

local function watch(character: Model)
	local connection: RBXScriptConnection?
	character.ChildAdded:Connect(function(child: Instance)
		if child:IsA("Tool") and child:GetAttribute("IsBat") then
			if connection then
				connection:Disconnect()
			end
			connection = child.Activated:Connect(function()
				swing(child)
			end)
		end
	end)
end

function Bat.start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(watch)
	if player.Character then
		watch(player.Character)
	end
end

return Bat
