--!strict
-- O que os avatares do pódio seguram: o raio de Zeus, o cálice de vinho e a moeda. Presos à mão direita.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EntranceConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EntranceConfig"))

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))
local ZeusHand = require(script.Parent:WaitForChild("ZeusHand"))

local MATTE, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local GOLD = Color3.fromRGB(255, 196, 50)
local LIGHT_GOLD = Color3.fromRGB(255, 226, 120)
local DARK_GOLD = Color3.fromRGB(206, 134, 24)
local WINE = Color3.fromRGB(140, 14, 44)
local BOLT_SCALE = 0.14
local BOLT_CORE = Color3.fromRGB(255, 222, 105) -- o Neon clareia muito
local CUP_SCALE = 0.72
local COIN_SCALE = 0.85
local HAND_SIZE = 0.85 -- altura da mão para a qual os objetos foram desenhados

local PodiumItems = {}

local function sparkle(part: BasePart, color: Color3, rate: number, size: number)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(color)
	emitter.LightEmission = 1
	emitter.Rate = rate
	emitter.Lifetime = NumberRange.new(0.4, 0.8)
	emitter.Speed = NumberRange.new(0.4, 1.2)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, size),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Parent = part
end

-- Na mão, -Y vai para os dedos e -Z é a direção em que uma ferramenta aponta.
local BUILD: { [string]: (grip: CFrame, scale: number, parent: Instance) -> () } = {}

function BUILD.bolt(grip, scale, parent)
	-- A ponta para -Z, com o desenho de lado para a mão.
	local at = grip * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
	ZeusHand.createSmallBolt(at, BOLT_SCALE * scale, BOLT_CORE, parent)
	local core = EffectParts.new(EntranceConfig.bolt.glow, NEON, parent)
	core.Transparency = 1
	core.Size = Vector3.new(0.6, 5, 0.6) * scale
	core.CFrame = at
	local light = Instance.new("PointLight")
	light.Color = EntranceConfig.bolt.glow
	light.Range = 10
	light.Brightness = 0.8
	light.Parent = core
	sparkle(core, EntranceConfig.bolt.glow, 9, 0.6)
end

function BUILD.cup(grip, scale, parent)
	scale *= CUP_SCALE
	local up = grip * CFrame.Angles(-math.pi / 2, 0, 0) -- +Y do cálice
	local function disc(width: number, height: number, y: number, color: Color3): Part
		local part = EffectParts.new(color, MATTE, parent)
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(height, width, width) * scale
		part.CFrame = up * CFrame.new(0, y * scale, 0) * CFrame.Angles(0, 0, math.pi / 2)
		return part
	end
	disc(0.95, 0.12, -0.72, GOLD)
	disc(0.6, 0.12, -0.62, DARK_GOLD)
	disc(0.24, 1, -0.2, GOLD)
	disc(0.42, 0.16, -0.05, LIGHT_GOLD)
	disc(0.8, 0.2, 0.34, DARK_GOLD)
	disc(1.12, 0.3, 0.56, GOLD)
	disc(1.24, 0.42, 0.88, GOLD)
	disc(1.32, 0.12, 1.1, LIGHT_GOLD)
	disc(1.08, 0.04, 1.16, WINE)
	for index = 1, 6 do -- pedras em volta
		local angle = index / 6 * math.pi * 2
		local gem = EffectParts.new(Color3.fromRGB(214, 30, 60), MATTE, parent)
		gem.Size = Vector3.new(0.2, 0.2, 0.12) * scale
		gem.CFrame = up * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.86 * scale, 0.62 * scale) * CFrame.Angles(0, 0, math.pi / 4)
	end
end

function BUILD.coin(grip, scale, parent)
	scale *= COIN_SCALE
	-- Na ponta dos dedos, com as faces para a frente e para trás.
	local at = grip * CFrame.new(0, -1.05 * scale, 0)
	local function disc(width: number, thickness: number, color: Color3): Part
		local part = EffectParts.new(color, MATTE, parent)
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(thickness, width, width) * scale
		part.CFrame = at * CFrame.Angles(0, math.pi / 2, 0)
		return part
	end
	local rim = disc(1.5, 0.24, GOLD)
	disc(1.18, 0.27, DARK_GOLD)
	disc(1.04, 0.3, LIGHT_GOLD)
	local mark = EffectParts.new(DARK_GOLD, MATTE, parent)
	mark.Size = Vector3.new(0.46, 0.46, 0.35) * scale
	mark.CFrame = at * CFrame.Angles(0, 0, math.pi / 4)
	sparkle(rim, LIGHT_GOLD, 4, 0.7)
end

function PodiumItems.attach(character: Model, item: string)
	local hand = character:FindFirstChild("RightHand")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "PodiumItem"
	BUILD[item](hand.CFrame * CFrame.new(0, -hand.Size.Y * 0.2, 0), hand.Size.Y / HAND_SIZE, folder)
	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = part
			weld.Parent = part
			part.Massless = true
			part.Anchored = false
		end
	end
	folder.Parent = character
end

return PodiumItems
