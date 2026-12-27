--!strict
-- Raios da Fúria dos Deuses: círculo no chão, raio e clarão. Os acertos são do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EventConfig = require(ReplicatedStorage.Shared.Config.EventConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = EventConfig.fury
local VIEW_DISTANCE = 250 -- mais longe que isto não é desenhado
local BOLT_COLOR = Color3.fromRGB(255, 245, 160)
local BOLT_SECONDS = 0.3
local HEIGHT = 70
local SEGMENTS = 6
local SWAY = 5
local rng = Random.new()

local LightningView = {}

-- Do chão para cima, em zigue-zague.
local function addBolt(spot: Vector3, parent: Instance)
	local from = spot
	for index = 1, SEGMENTS do
		local to = spot + Vector3.new(rng:NextNumber(-SWAY, SWAY), HEIGHT * index / SEGMENTS, rng:NextNumber(-SWAY, SWAY))
		local part = EffectParts.new(BOLT_COLOR, Enum.Material.Neon, parent)
		part.CastShadow = false
		part.Size = Vector3.new(1, 1, (to - from).Magnitude)
		part.CFrame = CFrame.lookAt((from + to) / 2, to)
		if index == 1 then
			local light = Instance.new("PointLight")
			light.Color = BOLT_COLOR
			light.Range = 40
			light.Brightness = 6
			light.Parent = part
		end
		from = to
	end
end

function LightningView.show(landsAt: number, spots: { Vector3 })
	local folder = Instance.new("Folder")
	folder.Name = "Lightning"
	folder.Parent = Workspace
	local near = {}
	local viewer = Workspace.CurrentCamera.CFrame.Position
	for _, spot in spots do
		if (spot - viewer).Magnitude <= VIEW_DISTANCE then
			table.insert(near, spot)
			EffectParts.warning(spot, config.width, folder)
		end
	end
	task.wait(landsAt - Workspace:GetServerTimeNow())
	folder:ClearAllChildren()
	for _, spot in near do
		addBolt(spot, folder)
	end
	task.wait(BOLT_SECONDS)
	folder:Destroy()
end

return LightningView
