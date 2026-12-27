--!strict
-- Tool do bastão. O cliente reconhece pelo atributo IsBat e pede o golpe ao servidor.
local function createBat(): Tool
	local tool = Instance.new("Tool")
	tool.Name = "Bastão"
	tool.ToolTip = "Clique: bate. Botão direito: defende. Só no corredor"
	tool.CanBeDropped = false
	tool:SetAttribute("IsBat", true)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.5, 4, 0.5)
	handle.Color = Color3.fromRGB(130, 85, 50)
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Parent = tool
	-- Segura pela ponta de baixo.
	tool.Grip = CFrame.new(0, -1.5, 0)
	return tool
end

return createBat
