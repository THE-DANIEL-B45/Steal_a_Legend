--!strict
-- Desenha os portais da Esfinge: sobem do chão, brilham em azul ou vermelho e descem ao fechar.
-- O servidor decide por onde o jogador passou.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.portals
local STONE = Color3.fromRGB(215, 175, 95)
local SAFE = Color3.fromRGB(40, 130, 255)
local WRONG = Color3.fromRGB(230, 45, 45)
local PILLAR = 1
local MOVE_SECONDS = 0.3 -- para subir e para descer

local PortalView = {}

function PortalView.show(targetId: number, closesAt: number, spots: { Vector3 }, safeIndex: number)
	local folder = EffectParts.chaseFolder("Portals", targetId)
	local model = Instance.new("Model")
	model.Parent = folder

	local function add(spot: Vector3, size: Vector3, offset: Vector3, color: Color3, material: Enum.Material): Part
		local part = EffectParts.new(color, material, model)
		part.Size = size
		part.CFrame = CFrame.new(spot + offset)
		return part
	end
	for index, spot in spots do
		local color = if index == safeIndex then SAFE else WRONG
		local inside = config.width - 2 * PILLAR
		local pane = add(spot, Vector3.new(inside, config.height, 0.3), Vector3.yAxis * config.height / 2, color, Enum.Material.Neon)
		pane.Transparency = 0.45
		pane.CastShadow = false
		for _, side in { -1, 1 } do
			local offset = Vector3.new(side * (config.width - PILLAR) / 2, config.height / 2, 0)
			add(spot, Vector3.new(PILLAR, config.height, 1.4), offset, STONE, Enum.Material.SmoothPlastic)
		end
		local top = Vector3.yAxis * (config.height + PILLAR / 2)
		add(spot, Vector3.new(config.width + 0.6, PILLAR, 1.8), top, STONE, Enum.Material.SmoothPlastic)
	end

	model.WorldPivot = CFrame.new(spots[2])
	local home = model:GetPivot()
	local depth = config.height + PILLAR
	local opensAt = Workspace:GetServerTimeNow()
	while folder.Parent and Workspace:GetServerTimeNow() < closesAt do
		local now = Workspace:GetServerTimeNow()
		local shown = math.clamp(math.min(now - opensAt, closesAt - now) / MOVE_SECONDS, 0, 1)
		model:PivotTo(home - Vector3.yAxis * depth * (1 - shown))
		RunService.PreRender:Wait()
	end
	folder:Destroy()
end

return PortalView
