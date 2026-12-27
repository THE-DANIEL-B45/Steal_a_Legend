--!strict
-- Faz pulsar o "Pronto!" em cima dos ovos que já podem ser chocados.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "EggReady" -- World/NameTag, no servidor
local PULSE_SECONDS = 0.9

local ReadyEggs = {}

function ReadyEggs.start()
	RunService.Heartbeat:Connect(function()
		local wave = math.abs(math.sin(os.clock() / PULSE_SECONDS * math.pi))
		for _, label in CollectionService:GetTagged(TAG) do
			local scale = label:FindFirstChildOfClass("UIScale")
			if not scale then
				scale = Instance.new("UIScale")
				scale.Parent = label
			end
			(scale :: UIScale).Scale = 0.88 + 0.2 * wave
		end
	end)
end

return ReadyEggs
