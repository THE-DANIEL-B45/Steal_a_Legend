--!strict
-- O ovo que caiu vezes demais (EggConfig.maxDrops) se parte em cascas e solta um balão vermelho. Todos perto veem.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SoundConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SoundConfig"))

local Icons = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Icons"))
local Balloon = require(script.Parent:WaitForChild("Balloon"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local MAX_DISTANCE = 200 -- da câmera
local EGG_SIZE = 3
local SHELLS = 10
local SECONDS = 0.9
local GRAVITY = 60
local rgb = Color3.fromRGB
local SHELL_COLORS = { rgb(255, 246, 224), rgb(240, 222, 190) }
local YOLK = rgb(255, 190, 40)
local KIND: Balloon.Kind = {
	text = "The egg cracked!",
	icon = Icons.sadEgg,
	fill = { rgb(255, 95, 85), rgb(185, 20, 45) },
	letters = { rgb(255, 255, 255), rgb(255, 215, 205) },
}

local EggCrack = {}

local random = Random.new()

-- Baixa a carinha antes: o balão some rápido demais para esperar por ela.
task.spawn(function()
	local image = Instance.new("ImageLabel")
	image.Image = Icons.sadEgg
	ContentProvider:PreloadAsync({ image })
	image:Destroy()
end)

function EggCrack.show(position: Vector3)
	if (Workspace.CurrentCamera.CFrame.Position - position).Magnitude > MAX_DISTANCE then
		return
	end
	local center = position + Vector3.yAxis * EGG_SIZE / 2
	EffectParts.worldSound(center, SoundConfig.world.eggCrack)
	EffectParts.burst(center, YOLK, 14, 7)
	Balloon.launch(center, EGG_SIZE, KIND, 1)

	local shells: { { part: Part, speed: Vector3, spin: CFrame } } = {}
	for index = 1, SHELLS do
		local shell = EffectParts.new(SHELL_COLORS[index % 2 + 1], Enum.Material.SmoothPlastic, Workspace)
		shell.Name = "EggShell"
		shell.Size = Vector3.new(random:NextNumber(0.6, 1.2), 0.2, random:NextNumber(0.6, 1.2))
		local angle = index / SHELLS * math.pi * 2
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		shell.CFrame = CFrame.new(center + out * 0.8) * CFrame.Angles(angle, angle * 2, 0)
		table.insert(shells, {
			part = shell,
			speed = out * random:NextNumber(6, 13) + Vector3.yAxis * random:NextNumber(14, 24),
			spin = CFrame.Angles(random:NextNumber(-9, 9) / 60, 0, random:NextNumber(-9, 9) / 60),
		})
	end
	local age = 0
	local connection: RBXScriptConnection
	connection = RunService.PreRender:Connect(function(dt)
		age += dt
		for _, shell in shells do
			if age >= SECONDS then
				shell.part:Destroy()
				continue
			end
			shell.speed -= Vector3.yAxis * GRAVITY * dt
			local at = shell.part.Position + shell.speed * dt
			shell.part.CFrame = shell.part.CFrame.Rotation * shell.spin + Vector3.new(at.X, math.max(at.Y, 0.2), at.Z)
			shell.part.Transparency = math.clamp((age / SECONDS - 0.6) / 0.4, 0, 1)
		end
		if age >= SECONDS then
			connection:Disconnect()
		end
	end)
end

return EggCrack
