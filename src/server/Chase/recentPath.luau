--!strict
-- Por onde cada jogador passou há pouco. Quem ataca vê os outros um pouco no passado, com um atraso que muda
-- a cada instante: para conferir um golpe, vale o ponto mais próximo desse caminho.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local KEPT_SECONDS = 0.6
local FLAT = Vector3.new(1, 0, 1)

type Sample = { at: number, root: BasePart, position: Vector3 }

local samples: { [Player]: { Sample } } = {}

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local list = samples[player] or {}
			samples[player] = list
			table.insert(list, { at = now, root = root, position = root.Position })
			while now - list[1].at > KEPT_SECONDS do
				table.remove(list, 1)
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(player)
	samples[player] = nil
end)

-- O ponto do caminho desse corpo mais perto de `from`, na horizontal.
local function recentPath(player: Player, root: BasePart, from: Vector3): Vector3
	local best = root.Position
	for _, sample in samples[player] or {} do
		if sample.root == root and ((sample.position - from) * FLAT).Magnitude < ((best - from) * FLAT).Magnitude then
			best = sample.position
		end
	end
	return best
end

return recentPath
