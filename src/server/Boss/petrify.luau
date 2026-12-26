--!strict
-- Deixa o personagem com aparência de pedra por um tempo. Só aparência: quem paralisa é o knockDown.
local FightState = require(script.Parent.FightState)

local STONE = Color3.fromRGB(125, 125, 120)

local function petrify(fight: FightState.Fight, player: Player, seconds: number)
	local character = player.Character
	if not character or fight.restores[player] then
		return
	end
	local undo: { () -> () } = {}
	for _, object in character:GetDescendants() do
		if object:IsA("BasePart") then
			local color, material = object.Color, object.Material
			object.Color, object.Material = STONE, Enum.Material.Slate
			local texture = if object:IsA("MeshPart") then object.TextureID else ""
			if object:IsA("MeshPart") then
				object.TextureID = ""
			end
			table.insert(undo, function()
				object.Color, object.Material = color, material
				if object:IsA("MeshPart") then
					object.TextureID = texture
				end
			end)
		elseif object:IsA("SpecialMesh") then
			local texture = object.TextureId
			object.TextureId = ""
			table.insert(undo, function()
				object.TextureId = texture
			end)
		elseif object:IsA("Clothing") or object:IsA("ShirtGraphic") or object:IsA("SurfaceAppearance") then
			-- Cobririam a pedra.
			local parent = object.Parent
			object.Parent = nil
			table.insert(undo, function()
				if parent and parent.Parent then
					object.Parent = parent
				end
			end)
		end
	end

	local function restore()
		if fight.restores[player] ~= restore then
			return
		end
		fight.restores[player] = nil
		for _, action in undo do
			action()
		end
	end
	fight.restores[player] = restore
	task.delay(seconds, restore)
end

return petrify
