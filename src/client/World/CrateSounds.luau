--!strict
-- Golpes no caixote e o caixote quebrando. O servidor guarda a vida que resta no atributo HealthLeft.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SoundConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SoundConfig"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local CrateSounds = {}

local random = Random.new()

local function play(crate: Model, config: SoundConfig.Settings)
	local speed = config.speed or 1
	local pitch = speed + ((config.endSpeed or speed) - speed) * random:NextNumber()
	EffectParts.sound(crate:GetPivot().Position, config.id, config.volume, pitch)
end

local function watch(crate: Instance)
	if crate:IsA("Model") then
		crate:GetAttributeChangedSignal("HealthLeft"):Connect(function()
			local broken = crate:GetAttribute("HealthLeft") == 0
			play(crate, if broken then SoundConfig.world.crateBreak else SoundConfig.world.crateHit)
		end)
	end
end

function CrateSounds.start()
	task.spawn(function()
		local folder = Workspace:WaitForChild("Crates")
		folder.ChildAdded:Connect(watch)
		for _, crate in folder:GetChildren() do
			watch(crate)
		end
	end)
end

return CrateSounds
