--!strict
-- Aplica a aparência de um modificador (ModifierLookConfig) a uma criatura já montada, de blocos ou
-- da artista, ou a um ovo. Os efeitos ficam dentro do modelo, então ScaleTo e PivotTo valem para eles também.
local ModifierLookConfig = require(script.Parent.Config.ModifierLookConfig)

local TEXTURES = {
	sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
}
local HALO_HEIGHT = 0.35 -- acima do ponto mais alto
local HALO_RADIUS = 0.75
local HALO_WIDTH = 0.2
local QUARTER_CURVE = 0.5523 -- quatro curvas com esta tensão formam um círculo

local ModifierLook = {}

local function addPart(name: string, size: Vector3, cframe: CFrame, model: Model): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	part.Transparency = 1
	part.Size = size
	part.CFrame = cframe
	part.Parent = model
	return part
end

function ModifierLook.addParticles(config: ModifierLookConfig.Particles, parent: BasePart)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = TEXTURES[config.texture]
	local keys = {}
	for index, color in config.colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / math.max(1, #config.colors - 1), color))
	end
	emitter.Color = if #keys == 1 then ColorSequence.new(config.colors[1]) else ColorSequence.new(keys)
	emitter.Rate = config.rate
	emitter.Lifetime = NumberRange.new(config.seconds * 0.7, config.seconds * 1.3)
	emitter.Speed = NumberRange.new(config.speed * 0.6, config.speed * 1.4)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.SpreadAngle = Vector2.new(25, 25)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-60, 60)
	emitter.LightEmission = config.glow
	emitter.LightInfluence = 1 - config.glow
	-- Nascem e somem aos poucos, para piscar.
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, config.size * 0.2),
		NumberSequenceKeypoint.new(0.4, config.size),
		NumberSequenceKeypoint.new(1, if config.texture == "smoke" then config.size * 1.3 else 0),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, config.transparency),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.Parent = parent
end

-- Um anel de quatro feixes, que aparece de qualquer ângulo.
local function addHalo(color: Color3, model: Model, centered: boolean?)
	local highest: BasePart?, top = nil, -math.huge
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local half = part.Size / 2
			local cframe = part.CFrame
			local y = cframe.Y
				+ math.abs(cframe.RightVector.Y) * half.X
				+ math.abs(cframe.UpVector.Y) * half.Y
				+ math.abs(cframe.LookVector.Y) * half.Z
			if y > top then
				highest, top = part, y
			end
		end
	end
	if not highest then
		return
	end
	local middle = if centered then model:GetPivot().Position else highest.Position
	local halo = addPart(
		"Halo",
		Vector3.one * 0.2,
		CFrame.new(middle.X, top + HALO_HEIGHT, middle.Z),
		model
	)
	-- Nas criaturas animadas, a auréola acompanha a cabeça (client/World/CreatureAnimator).
	halo:SetAttribute("Piece", highest.Name)
	halo:SetAttribute("Offset", highest.CFrame:ToObjectSpace(halo.CFrame))

	local points: { Attachment } = {}
	for index = 1, 4 do
		local point = Instance.new("Attachment")
		-- O feixe sai pela direita do ponto, na direção da volta.
		point.CFrame = CFrame.Angles(0, index * math.pi / 2, 0) * CFrame.new(0, 0, HALO_RADIUS)
		point.Parent = halo
		points[index] = point
	end
	for index, point in points do
		local beam = Instance.new("Beam")
		beam.Attachment0 = point
		beam.Attachment1 = points[index % 4 + 1]
		beam.CurveSize0 = HALO_RADIUS * QUARTER_CURVE
		beam.CurveSize1 = HALO_RADIUS * QUARTER_CURVE
		beam.Width0 = HALO_WIDTH
		beam.Width1 = HALO_WIDTH
		beam.Segments = 8
		beam.FaceCamera = true
		beam.Color = ColorSequence.new(color)
		beam.Transparency = NumberSequence.new(0)
		beam.LightEmission = 0.6
		beam.LightInfluence = 0
		beam.Brightness = 2
		beam.Parent = halo
	end
end

-- Só as cores, sem luz, partículas nem contorno: para as fotos e para o que gira em volta dos ovos.
function ModifierLook.paint(model: Instance, modifier: string?)
	local look = modifier and ModifierLookConfig[modifier]
	if not look then
		return
	end
	for _, object in model:GetDescendants() do
		if object:IsA("SurfaceAppearance") then
			object.Color = look.textureTint
			object.EmissiveTint = look.glowColor
			object.EmissiveStrength = look.glowStrength
		elseif object:IsA("BasePart") and object.Transparency < 1 then
			object.Color = object.Color:Lerp(look.blockTint, look.blockStrength)
			object.Reflectance = look.reflectance
		end
	end
end

-- `centered`: a auréola fica no meio do modelo (ovos), e não sobre a peça mais alta, que nas criaturas é a cabeça.
function ModifierLook.apply(model: Model, modifier: string?, centered: boolean?)
	local look = modifier and ModifierLookConfig[modifier]
	if not look then
		return
	end
	ModifierLook.paint(model, modifier)
	model:SetAttribute("Modifier", modifier)

	local center, size = model:GetBoundingBox()
	local aura = addPart("Aura", size, center, model)
	for _, particles in look.particles do
		ModifierLook.addParticles(particles, aura)
	end
	if look.light then
		local light = Instance.new("PointLight")
		light.Color = look.light.color
		light.Brightness = look.light.brightness
		light.Range = look.light.range
		light.Shadows = false
		light.Parent = aura
	end
	if look.outline then
		local highlight = Instance.new("Highlight")
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.OutlineColor = look.outline.color
		highlight.FillColor = look.outline.color
		highlight.FillTransparency = look.outline.fillTransparency
		highlight.Parent = model
	end
	if look.halo then
		addHalo(look.halo, model, centered)
	end
end

-- Cor do instante `seconds`, para os modificadores que mudam de cor.
function ModifierLook.cycleColor(look: ModifierLookConfig.Look, seconds: number): Color3
	local colors = look.cycle :: { Color3 }
	local position = seconds / (look.cycleSeconds or 1) * #colors
	local index = math.floor(position)
	return colors[index % #colors + 1]:Lerp(colors[(index + 1) % #colors + 1], position - index)
end

return ModifierLook
