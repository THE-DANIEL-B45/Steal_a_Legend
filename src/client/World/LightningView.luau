--!strict
-- Um raio da Fúria dos Deuses: círculo no chão, raio e clarão. O acerto é do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local EventConfig = require(ReplicatedStorage.Shared.Config.EventConfig)
local SoundConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("SoundConfig"))
local EffectParts = require(script.Parent.EffectParts)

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

function LightningView.show(landsAt: number, spot: Vector3)
	if (spot - Workspace.CurrentCamera.CFrame.Position).Magnitude > VIEW_DISTANCE then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Lightning"
	folder.Parent = Workspace
	EffectParts.warning(spot, EventConfig.fury.width, folder)
	task.wait(landsAt - SoundConfig.lightningLeadSeconds - Workspace:GetServerTimeNow())
	EffectParts.worldSound(spot, SoundConfig.world.lightning)
	task.wait(landsAt - Workspace:GetServerTimeNow())
	folder:ClearAllChildren()
	addBolt(spot, folder)
	task.wait(BOLT_SECONDS)
	folder:Destroy()
end

return LightningView
