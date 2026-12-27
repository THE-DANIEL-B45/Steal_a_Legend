--!strict
-- Notas de dinheiro que saltam do botão de coletar. Só visual, e só para quem coletou.
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local Icons = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Icons"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

-- Uma nota por segundo de renda coletada, além das primeiras.
local MIN_NOTES, MAX_NOTES = 6, 45
local LIFETIME = NumberRange.new(0.8, 1.3)
local GRAVITY = Vector3.new(0, -48, 0)

local MoneyBurst = {}

function MoneyBurst.play(button: BasePart, seconds: number)
	local part = EffectParts.new(Color3.new(), Enum.Material.SmoothPlastic, Workspace)
	part.Name = "MoneyBurst"
	part.Transparency = 1
	part.Size = Vector3.new(3, 0.2, 3)
	part.Position = button.Position + Vector3.yAxis * (button.Size.Y / 2 + 0.5)

	local notes = Instance.new("ParticleEmitter")
	notes.Enabled = false
	notes.Texture = Icons.money
	notes.LightInfluence = 0
	notes.EmissionDirection = Enum.NormalId.Top
	notes.SpreadAngle = Vector2.new(50, 50)
	notes.Speed = NumberRange.new(16, 30)
	notes.Acceleration = GRAVITY
	notes.Lifetime = LIFETIME
	notes.Rotation = NumberRange.new(-40, 40)
	notes.RotSpeed = NumberRange.new(-160, 160)
	notes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(0.15, 1.5, 0.3),
		NumberSequenceKeypoint.new(1, 1.2, 0.3),
	})
	notes.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.75, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	notes.Parent = part
	notes:Emit(math.clamp(MIN_NOTES + math.round(seconds), MIN_NOTES, MAX_NOTES))
	Debris:AddItem(part, LIFETIME.Max + 0.2)
end

return MoneyBurst
