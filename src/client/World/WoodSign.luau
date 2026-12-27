--!strict
-- Placa de madeira que só existe neste cliente. Montada na origem, com o chão em Y = 0 e a frente para -Z.
local WOOD = Color3.fromRGB(150, 96, 52)
local DARK_WOOD = Color3.fromRGB(70, 42, 28)

local WoodSign = {}

-- `size` é a do quadro e `height`, a distância do chão até ele, em studs. A tela fica presa ao quadro e começa ligada.
function WoodSign.create(name: string, size: Vector2, height: number, pixelsPerStud: number): (Model, SurfaceGui)
	local model = Instance.new("Model")
	model.Name = name
	local function add(partName: string, partSize: Vector3, at: CFrame, color: Color3): Part
		local part = Instance.new("Part")
		part.Name = partName
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.Size = partSize
		part.CFrame = at
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Parent = model
		return part
	end
	local middle = height + size.Y / 2
	-- O poste e a moldura engrossam com o quadro.
	local thick = 0.3 * math.max(1, size.X / 4)
	add("Post", Vector3.new(thick * 1.5, height + 0.4, thick * 1.3), CFrame.new(0, (height + 0.4) / 2, thick * 0.85), WOOD)
	local board = add("Board", Vector3.new(size.X, size.Y, 0.2), CFrame.new(0, middle, 0), DARK_WOOD)
	for _, side in { -1, 1 } do
		local x = side * (size.X / 2 + thick / 6)
		add("Frame", Vector3.new(thick, size.Y + thick * 1.3, 0.36), CFrame.new(x, middle, 0), WOOD)
		local y = middle + side * (size.Y / 2 + thick / 6)
		add("Frame", Vector3.new(size.X + thick * 2, thick, 0.4), CFrame.new(0, y, 0), WOOD)
	end
	model.WorldPivot = CFrame.identity

	local gui = Instance.new("SurfaceGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud
	gui.LightInfluence = 0
	gui.Adornee = board
	return model, gui
end

return WoodSign
