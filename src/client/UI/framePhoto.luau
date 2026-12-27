--!strict
-- Põe um modelo em um ViewportFrame, já enquadrado. O modelo passa a ser da foto.
local FIELD_OF_VIEW = 30

-- `zoom` maior que 1 aproxima.
local function framePhoto(photo: ViewportFrame, model: Model, zoom: number?)
	photo.BackgroundTransparency = 1
	photo.Ambient = Color3.fromRGB(170, 170, 170)
	photo.LightDirection = Vector3.new(1, -1, 1)
	local center, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	-- A frente dos modelos é -Z; um pouco de lado, para mostrar o volume.
	local distance = size.Magnitude / 2 / math.sin(math.rad(FIELD_OF_VIEW / 2)) / (zoom or 1)
	local from = center.Position + Vector3.new(0.45, 0.25, -1).Unit * distance
	camera.CFrame = CFrame.lookAt(from, center.Position)
	camera.Parent = photo
	photo.CurrentCamera = camera
	model.Parent = photo
end

return framePhoto
