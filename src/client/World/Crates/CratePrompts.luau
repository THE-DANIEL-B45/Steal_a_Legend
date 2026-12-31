--!strict
-- Esconde o "Attack" do caixote que a criatura do jogador já está atacando: basta apertar uma vez.
-- O servidor marca quem ataca com um atributo no caixote (CrateService); os outros jogadores continuam vendo o botão.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local CratePrompts = {}

local attribute = `AttackedBy{Players.LocalPlayer.UserId}`

local function refresh(crate: Instance)
	local prompt = crate:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		prompt.Enabled = not crate:GetAttribute(attribute)
	end
end

local function added(crate: Instance)
	refresh(crate)
	crate:GetAttributeChangedSignal(attribute):Connect(function()
		refresh(crate)
	end)
	-- O botão só nasce quando o caixote chega ao chão.
	crate.DescendantAdded:Connect(function()
		refresh(crate)
	end)
end

function CratePrompts.start()
	task.spawn(function()
		local folder = Workspace:WaitForChild("Crates")
		folder.ChildAdded:Connect(added)
		for _, crate in folder:GetChildren() do
			added(crate)
		end
	end)
end

return CratePrompts
