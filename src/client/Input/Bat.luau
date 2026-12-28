--!strict
-- Clique ou toque com o bastão na mão: pede o golpe ao servidor.
local Players = game:GetService("Players")

local request = require(script.Parent.Parent.UI.request)

local Bat = {}

local function swing(tool: Tool)
	local humanoid = request("SwingBat") and tool.Parent and tool.Parent:FindFirstChildOfClass("Humanoid")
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
