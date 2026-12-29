--!strict
-- Esconde um item do templo só nesta tela, inclusive as peças que ainda vão chegar do servidor.
-- Devolve a função que mostra de novo. As peças não saem do lugar: movê-las com o modelo incompleto o estragaria.
local Workspace = game:GetService("Workspace")

return function(itemId: string): () -> ()
	local folder = Workspace:WaitForChild("TempleItems")
	local faded: { any } = {}
	local disabled: { any } = {}
	local connections: { RBXScriptConnection } = {}

	local function hide(object: any)
		if object:IsA("BasePart") or object:IsA("Decal") or object:IsA("ParticleEmitter") or object:IsA("Beam") or object:IsA("Trail") then
			object.LocalTransparencyModifier = 1
			table.insert(faded, object)
		elseif (object:IsA("LayerCollector") or object:IsA("Light") or object:IsA("Highlight")) and object.Enabled then
			object.Enabled = false
			table.insert(disabled, object)
		end
	end
	local function check(model: Instance)
		if model:GetAttribute("ItemId") ~= itemId then
			return
		end
		table.insert(connections, model.DescendantAdded:Connect(hide))
		for _, object in model:GetDescendants() do
			hide(object)
		end
	end
	table.insert(connections, folder.ChildAdded:Connect(check))
	for _, model in folder:GetChildren() do
		check(model)
	end

	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
		for _, object in faded do
			object.LocalTransparencyModifier = 0
		end
		for _, object in disabled do
			object.Enabled = true
		end
	end
end
