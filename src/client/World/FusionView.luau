--!strict
-- As duas criaturas se juntam em um clarão na frente da máquina de fusão. Só quem fundiu vê.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ModifierLook = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ModifierLook"))

local GameSounds = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("GameSounds"))
local EffectParts = require(script.Parent.EffectParts)

local JOIN_SECONDS = 0.8
local FLASH_SECONDS = 0.5
local SHOW_SECONDS = 1.5
local SIDE = 5
local OFFSET = Vector3.new(0, 4, 8) -- na frente da máquina, acima de quem está diante dela
local FLASH_COLOR = Color3.fromRGB(255, 240, 170)

local FusionView = {}

function FusionView.play(creatureId: string, modifier: string, newModifier: string)
	local counter = Workspace:WaitForChild("Map"):FindFirstChild("FusionCounter", true) :: BasePart
	local source = ReplicatedStorage:WaitForChild("CreatureModels"):WaitForChild(creatureId) :: Model
	-- De frente para a praça; a frente dos modelos é -Z.
	local center = CFrame.new(counter.Position + OFFSET) * CFrame.Angles(0, math.pi, 0)
	local folder = Instance.new("Folder")
	folder.Name = "Fusion"
	folder.Parent = Workspace
	Debris:AddItem(folder, JOIN_SECONDS + FLASH_SECONDS + SHOW_SECONDS)

	local function add(shown: string): Model
		local model = source:Clone()
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = false
			end
		end
		ModifierLook.apply(model, shown)
		model.Parent = folder
		return model
	end

	local left, right = add(modifier), add(modifier)
	local startedAt = os.clock()
	local connection
	connection = RunService.RenderStepped:Connect(function()
		local progress = math.min((os.clock() - startedAt) / JOIN_SECONDS, 1)
		local offset = SIDE * (1 - progress * progress)
		left:PivotTo(center * CFrame.new(-offset, 0, 0))
		right:PivotTo(center * CFrame.new(offset, 0, 0))
		if progress < 1 then
			return
		end
		connection:Disconnect()
		left:Destroy()
		right:Destroy()
		add(newModifier):PivotTo(center)
		GameSounds.play("fuse")
		local flash = EffectParts.new(FLASH_COLOR, Enum.Material.Neon, folder)
		flash.Shape = Enum.PartType.Ball
		flash.Size = Vector3.one * 2
		flash.CFrame = center
		TweenService:Create(flash, TweenInfo.new(FLASH_SECONDS), { Size = Vector3.one * 14, Transparency = 1 }):Play()
	end)
end

return FusionView
