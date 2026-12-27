--!strict
-- A letra arredondada com degradê e contorno, usada em cima dos ovos e criaturas e nos avisos.
local NameTagConfig = require(script.Parent.Config.NameTagConfig)

local TextStyle = {}

-- De cima para baixo.
local function gradient(colors: { Color3 }): ColorSequence
	local keys = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	return ColorSequence.new(keys)
end

function TextStyle.apply(label: TextLabel, colors: { Color3 })
	label.BackgroundTransparency = 1
	label.Font = NameTagConfig.font
	label.TextColor3 = Color3.new(1, 1, 1) -- o degradê multiplica esta cor

	local fill = Instance.new("UIGradient")
	fill.Color = gradient(colors)
	fill.Rotation = 90
	fill.Parent = label

	local outline = Instance.new("UIStroke")
	outline.Color = NameTagConfig.outline
	-- Proporcional à letra: em pixels, ficaria grosso demais de longe.
	outline.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	outline.Thickness = NameTagConfig.outlineThickness
	outline.Parent = label
end

-- Troca as cores de um texto que já passou por `apply`.
function TextStyle.setColors(label: TextLabel, colors: { Color3 })
	(label:FindFirstChildOfClass("UIGradient") :: UIGradient).Color = gradient(colors)
end

return TextStyle
