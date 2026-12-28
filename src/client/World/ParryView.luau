--!strict
-- Parry, visto por todos: o corpo se protege com o bastão (BatPose), com uma bolha em volta, e faíscas quando um golpe
-- é defendido.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local AnimationConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("AnimationConfig"))
local CombatConfig = require(ReplicatedStorage.Shared.Config.CombatConfig)
local BatPose = require(script.Parent:WaitForChild("BatPose"))
local EffectParts = require(script.Parent.EffectParts)

local SHIELD = Color3.fromRGB(70, 170, 255)
local BLOCKED = Color3.fromRGB(255, 190, 40)
local SIZE = 8
local OPEN_SECONDS = 0.12 -- a bolha abre crescendo e some no fim
local FADE_SECONDS = 0.15
local BLOCKED_SIZE = 13
local BLOCKED_SECONDS = 0.35
local SPARKS = 30

local ParryView = {}

local function addSparks(part: Part)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Color = ColorSequence.new(BLOCKED)
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new(0.5, 0)
	emitter.Lifetime = NumberRange.new(0.2, BLOCKED_SECONDS)
	emitter.Speed = NumberRange.new(15, 30)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Parent = part
	emitter:Emit(SPARKS)
end

-- `blocked`: defendeu um golpe; senão, só levantou a defesa.
function ParryView.show(userId: number, blocked: boolean)
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not root or not root:IsA("BasePart") then
		return
	end
	BatPose.swing(character, if blocked then AnimationConfig.block else AnimationConfig.guard)
	local bubble = EffectParts.new(if blocked then BLOCKED else SHIELD, Enum.Material.ForceField, Workspace)
	bubble.Name = "Parry"
	bubble.Shape = Enum.PartType.Ball
	bubble.CastShadow = false
	bubble.Size = Vector3.one * SIZE
	bubble.Position = root.Position
	if blocked then
		addSparks(bubble)
	end

	local duration = if blocked then BLOCKED_SECONDS else CombatConfig.parrySeconds
	local elapsed = 0
	local connection: RBXScriptConnection
	connection = RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= duration or not root.Parent then
			connection:Disconnect()
			bubble:Destroy()
			return
		end
		bubble.Position = root.Position
		if blocked then
			local progress = elapsed / duration
			bubble.Size = Vector3.one * (SIZE + (BLOCKED_SIZE - SIZE) * progress)
			bubble.Transparency = progress
		else
			local open = math.min(elapsed / OPEN_SECONDS, 1)
			bubble.Size = Vector3.one * SIZE * (0.5 + 0.5 * (1 - (1 - open) ^ 3))
			bubble.Transparency = math.clamp(1 - (duration - elapsed) / FADE_SECONDS, 0, 1)
		end
	end)
end

return ParryView
