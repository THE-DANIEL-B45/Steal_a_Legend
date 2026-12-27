--!strict
-- Foto 3D de uma criatura, tirada do modelo em ReplicatedStorage.CreatureModels.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModifierTint = require(ReplicatedStorage.Shared:WaitForChild("ModifierTint"))
local Kit = require(script.Parent.Kit)

local BACKGROUND = Color3.fromRGB(150, 158, 180) -- claro, para a silhueta preta do Índice aparecer
local FIELD_OF_VIEW = 30

local function createPhoto(parent: Instance, creatureId: string, height: number, modifier: string?): ViewportFrame
	-- Fundo separado: o preto da silhueta pinta também o fundo do próprio ViewportFrame.
	local background = Kit.panel(parent, UDim2.new(1, 0, 0, height))
	background.BackgroundColor3 = BACKGROUND
	background.BackgroundTransparency = 0
	local photo = Instance.new("ViewportFrame")
	photo.Size = UDim2.fromScale(1, 1)
	photo.BackgroundTransparency = 1
	photo.Ambient = Color3.fromRGB(170, 170, 170)
	photo.LightDirection = Vector3.new(1, -1, 1)
	photo.Parent = background

	task.spawn(function()
		local source = ReplicatedStorage:WaitForChild("CreatureModels"):WaitForChild(creatureId) :: Model
		local model = source:Clone()
		if modifier then
			for _, part in model:GetDescendants() do
				if part:IsA("BasePart") then
					part.Color = ModifierTint.apply(part.Color, modifier)
				end
			end
		end
		local center, size = model:GetBoundingBox()
		local camera = Instance.new("Camera")
		camera.FieldOfView = FIELD_OF_VIEW
		-- A frente dos modelos é -Z; um pouco de lado, para mostrar o volume.
		local distance = size.Magnitude / 2 / math.sin(math.rad(FIELD_OF_VIEW / 2))
		local from = center.Position + Vector3.new(0.45, 0.25, -1).Unit * distance
		camera.CFrame = CFrame.lookAt(from, center.Position)
		camera.Parent = photo
		photo.CurrentCamera = camera
		model.Parent = photo
	end)
	return photo
end

return createPhoto
