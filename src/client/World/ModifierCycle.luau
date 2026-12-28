--!strict
-- Muda aos poucos a cor das criaturas e dos ovos cujo modificador tem `cycle`. É só visual.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ModifierLookConfig = require(Shared:WaitForChild("Config"):WaitForChild("ModifierLookConfig"))
local ModifierLook = require(Shared:WaitForChild("ModifierLook"))

local STEP_SECONDS = 0.1

local ModifierCycle = {}

local function paint(model: Instance, color: Color3)
	for _, object in model:GetDescendants() do
		if object:IsA("Highlight") then
			object.OutlineColor = color
			object.FillColor = color
		elseif object:IsA("PointLight") and object.Parent and object.Parent.Name == "Aura" then -- a outra luz do ovo é da raridade
			object.Color = color
		elseif object:IsA("SurfaceAppearance") then
			object.EmissiveTint = color
		end
	end
end

function ModifierCycle.start()
	local folders = { Workspace:WaitForChild("Followers"), Workspace:WaitForChild("TempleItems"), Workspace:WaitForChild("Eggs") }
	task.spawn(function()
		while true do
			for _, folder in folders do
				for _, model in folder:GetChildren() do
					local modifier = model:GetAttribute("Modifier")
					local look = if type(modifier) == "string" then ModifierLookConfig[modifier] else nil
					if look and look.cycle then
						paint(model, ModifierLook.cycleColor(look, os.clock()))
					end
				end
			end
			task.wait(STEP_SECONDS)
		end
	end)
end

return ModifierCycle
