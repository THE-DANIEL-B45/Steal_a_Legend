--!strict
-- Peças das ferramentas (bastão e estilingue), presas ao Handle, e o brilho delas.
local ToolParts = {}

ToolParts.colors = table.freeze({
	gold = Color3.fromRGB(255, 190, 45),
	darkGold = Color3.fromRGB(205, 125, 25),
	marble = Color3.fromRGB(245, 240, 228),
	leather = Color3.fromRGB(45, 60, 130),
	energy = Color3.fromRGB(70, 215, 255), -- em Neon, clareia muito
	halo = Color3.fromRGB(255, 200, 70),
})

export type Add = (name: string, size: Vector3, at: CFrame, color: Color3, options: Options?) -> Part
type Options = { shape: Enum.PartType?, neon: boolean? }

-- Devolve a função que cria as peças. A primeira tem de ser o "Handle".
function ToolParts.builder(tool: Tool): Add
	local handle: Part?
	return function(name, size, at, color, options)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = at
		part.Color = color
		part.Material = if options and options.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		if options and options.shape then
			part.Shape = options.shape
		end
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		part.Parent = tool
		if handle then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = handle
			weld.Part1 = part
			weld.Parent = part
		else
			handle = part
		end
		return part
	end
end

-- Disco ou anel em pé: o cilindro do Roblox é deitado, com a altura em X.
function ToolParts.disc(add: Add, name: string, height: number, width: number, y: number, color: Color3, neon: boolean?): Part
	local at = CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2)
	return add(name, Vector3.new(height, width, width), at, color, { shape = Enum.PartType.Cylinder, neon = neon })
end

-- Asa de três penas de cada lado, saindo de `y`.
function ToolParts.wings(add: Add, y: number, scale: number)
	for _, side in { -1, 1 } do
		for index = 1, 3 do
			local length = (1.25 - index * 0.25) * scale
			local angle = math.rad(38 - index * 24) * side
			local root = CFrame.new(side * 0.2 * scale, y - (index - 1) * 0.17 * scale, 0) * CFrame.Angles(0, 0, angle)
			local color = if index == 1 then ToolParts.colors.gold else ToolParts.colors.marble
			add("Feather", Vector3.new(length, 0.17 * scale, 0.14 * scale), root * CFrame.new(side * length / 2, 0, 0), color)
		end
	end
end

function ToolParts.attachment(part: BasePart, name: string, position: Vector3): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position
	attachment.Parent = part
	return attachment
end

-- Estrelinhas que sobem devagar e uma luz fraca: 7 jogadores podem estar juntos.
function ToolParts.glow(attachment: Attachment, color: Color3, rate: number)
	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = "Sparkles"
	sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkles.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	sparkles.LightEmission = 0.8
	sparkles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.25, 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparkles.Lifetime = NumberRange.new(0.5, 1)
	sparkles.Speed = NumberRange.new(0.6, 1.6)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Rotation = NumberRange.new(0, 360)
	sparkles.Rate = rate
	sparkles.Parent = attachment
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 0.8
	light.Range = 7
	light.Parent = attachment
end

return ToolParts
