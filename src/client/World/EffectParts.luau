--!strict
-- Peças dos ataques dos guardiões: só visuais, sem colisão.
local RED = Color3.fromRGB(255, 50, 40)

local EffectParts = {}

function EffectParts.new(color: Color3, material: Enum.Material, parent: Instance): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Color = color
	part.Material = material
	part.Parent = parent
	return part
end

-- Círculo vermelho no chão: aviso de onde algo vai acertar.
function EffectParts.warning(spot: Vector3, width: number, parent: Instance): Part
	local mark = EffectParts.new(RED, Enum.Material.Neon, parent)
	mark.Shape = Enum.PartType.Cylinder
	mark.Transparency = 0.4
	mark.CastShadow = false
	mark.Size = Vector3.new(0.2, width, width)
	mark.CFrame = CFrame.new(spot + Vector3.yAxis * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
	return mark
end

return EffectParts
