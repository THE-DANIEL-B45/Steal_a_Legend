--!strict
-- Tool do estilingue, só durante a luta. O cliente o reconhece pelo atributo IsSlingshot.
local function createSlingshot(): Tool
	local tool = Instance.new("Tool")
	tool.Name = "Estilingue"
	tool.ToolTip = "Segure para atirar sem parar"
	tool.CanBeDropped = false
	tool.ManualActivationOnly = true
	tool:SetAttribute("IsSlingshot", true)

	local function part(name: string, size: Vector3, offset: CFrame, color: Color3): Part
		local piece = Instance.new("Part")
		piece.Name = name
		piece.Size = size
		piece.CFrame = offset
		piece.Color = color
		piece.Material = Enum.Material.SmoothPlastic
		piece.CanCollide = false
		piece.CanTouch = false
		piece.CanQuery = false
		piece.Massless = true
		piece.Parent = tool
		return piece
	end
	local wood = Color3.fromRGB(130, 85, 50)
	local handle = part("Handle", Vector3.new(0.4, 1.8, 0.4), CFrame.identity, wood)
	for _, side in { -1, 1 } do
		local arm = part(
			"Arm",
			Vector3.new(0.3, 1.3, 0.3),
			CFrame.new(side * 0.4, 1.4, 0) * CFrame.Angles(0, 0, -side * 0.45),
			wood
		)
		local constraint = Instance.new("WeldConstraint")
		constraint.Part0 = handle
		constraint.Part1 = arm
		constraint.Parent = arm
	end
	local band = part("Band", Vector3.new(1.4, 0.15, 0.15), CFrame.new(0, 1.9, 0), Color3.fromRGB(190, 45, 60))
	local constraint = Instance.new("WeldConstraint")
	constraint.Part0 = handle
	constraint.Part1 = band
	constraint.Parent = band
	return tool
end

return createSlingshot
