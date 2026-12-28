--!strict
-- Peças dos ataques dos guardiões: só visuais, sem colisão.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SoundConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SoundConfig"))

local SoundMixer = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("SoundMixer"))

local RED = Color3.fromRGB(255, 50, 40)

local EffectParts = {}

local random = Random.new()

-- Só dos ataques lançados contra o jogador local.
local mine: { [Folder]: boolean } = {}

-- Pasta de um ataque contra `targetId`. Quem a cria também a destrói no fim do efeito.
function EffectParts.chaseFolder(name: string, targetId: number): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = Workspace
	if targetId == Players.LocalPlayer.UserId then
		mine[folder] = true
		folder.Destroying:Once(function()
			mine[folder] = nil
		end)
	end
	return folder
end

-- Fim da perseguição: os ataques contra o jogador deixam de acertar, então somem.
function EffectParts.chaseChanged(regionId: number?)
	if not regionId then
		for folder in table.clone(mine) do
			folder:Destroy()
		end
	end
end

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

local function anchor(position: Vector3, seconds: number): Part
	local part = EffectParts.new(Color3.new(), Enum.Material.SmoothPlastic, Workspace)
	part.Name = "Effect"
	part.Transparency = 1
	part.Size = Vector3.one * 0.1
	part.Position = position
	Debris:AddItem(part, seconds)
	return part
end

function EffectParts.sound(position: Vector3, id: string, volume: number, pitch: number, skip: number?)
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.SoundGroup = SoundMixer.groups.effects
	sound.Volume = volume
	sound.PlaybackSpeed = pitch
	sound.RollOffMaxDistance = 90
	sound.Parent = anchor(position, 2)
	sound:Play()
	sound.TimePosition = skip or 0
end

-- Som de SoundConfig.world, com o tom sorteado entre `speed` e `endSpeed`.
function EffectParts.worldSound(position: Vector3, config: SoundConfig.Settings)
	local speed = config.speed or 1
	local pitch = speed + ((config.endSpeed or speed) - speed) * random:NextNumber()
	EffectParts.sound(position, config.id, config.volume, pitch, config.skip)
end

-- Explosão de faíscas com uma onda que cresce até `width` studs.
function EffectParts.burst(position: Vector3, color: Color3, sparks: number, width: number)
	local part = anchor(position, 1)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new(width * 0.12, 0)
	emitter.Lifetime = NumberRange.new(0.25, 0.55)
	emitter.Speed = NumberRange.new(width, width * 2.4)
	emitter.Drag = 3
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Parent = part
	emitter:Emit(sparks)
	local wave = EffectParts.new(color, Enum.Material.Neon, Workspace)
	wave.Shape = Enum.PartType.Ball
	wave.CastShadow = false
	wave.Transparency = 0.35
	wave.Size = Vector3.one * width * 0.2
	wave.Position = position
	TweenService:Create(wave, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.one * width,
		Transparency = 1,
	}):Play()
	Debris:AddItem(wave, 0.3)
end

return EffectParts
