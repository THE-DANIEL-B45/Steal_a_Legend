--!strict
-- Foto de uma Tool (ovo, bastão ou estilingue), feita com uma cópia das peças visíveis dela.
local framePhoto = require(script.Parent:WaitForChild("framePhoto"))

local function copyParts(tool: Instance): Model
	local model = Instance.new("Model")
	for _, part in tool:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local copy = part:Clone()
			copy.Anchored = true
			for _, child in copy:GetDescendants() do
				if not (child:IsA("DataModelMesh") or child:IsA("SurfaceAppearance") or child:IsA("Decal")) then
					child:Destroy()
				end
			end
			copy.Parent = model
		end
	end
	return model
end

-- `long`: peça comprida, posta na diagonal para ocupar o quadro.
local function toolPhoto(photo: ViewportFrame, tool: Instance, long: boolean)
	local model = copyParts(tool)
	if long then
		-- De pé pelo cabo, esteja como estiver na mão, e com a ponta para cima à direita.
		local center = model:GetBoundingBox()
		local handle = tool:FindFirstChild("Handle") :: BasePart
		model.WorldPivot = handle.CFrame.Rotation + center.Position
		model:PivotTo(CFrame.Angles(0, 0, math.rad(38)))
	end
	framePhoto(photo, model, 1.25)
end

return toolPhoto
