--!strict
-- Desenha o veneno de Jörmungandr: círculos de aviso, gotas voando da boca dele e poças no chão.
-- Os acertos são do servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.venom
local VENOM = Color3.fromRGB(85, 175, 40)
local MOUTH_HEIGHT = 11
local ARC_HEIGHT = 12
local FADE_SECONDS = 0.3

local VenomView = {}

-- Só as linhas lançadas contra o jogador local.
local mine: { [Folder]: boolean } = {}

function VenomView.show(targetId: number, from: Vector3, landsAt: number, spots: { Vector3 })
	local folder = Instance.new("Folder")
	folder.Name = "Venom"
	folder.Parent = Workspace
	if targetId == Players.LocalPlayer.UserId then
		mine[folder] = true
	end

	local mouth = from * Vector3.new(1, 0, 1) + Vector3.yAxis * MOUTH_HEIGHT
	local puddles: { Part }, drops: { Part } = {}, {}
	for index, spot in spots do
		puddles[index] = EffectParts.warning(spot, config.width, folder)
		local drop = EffectParts.new(VENOM, Enum.Material.SmoothPlastic, folder)
		drop.Shape = Enum.PartType.Ball
		drop.Size = Vector3.one * 1.5
		drops[index] = drop
	end

	while folder.Parent and Workspace:GetServerTimeNow() < landsAt do
		local progress = math.clamp(1 - (landsAt - Workspace:GetServerTimeNow()) / config.warningSeconds, 0, 1)
		for index, drop in drops do
			local arc = Vector3.yAxis * ARC_HEIGHT * 4 * progress * (1 - progress)
			drop.Position = mouth:Lerp(spots[index], progress) + arc
		end
		RunService.PreRender:Wait()
	end
	for index, drop in drops do
		drop:Destroy()
		puddles[index].Color = VENOM
		puddles[index].Material = Enum.Material.SmoothPlastic
		puddles[index].Transparency = 0
	end

	local endsAt = landsAt + config.staySeconds
	while folder.Parent and Workspace:GetServerTimeNow() < endsAt do
		local left = (endsAt - Workspace:GetServerTimeNow()) / FADE_SECONDS
		if left < 1 then
			for _, puddle in puddles do
				puddle.Transparency = 1 - left
			end
		end
		RunService.PreRender:Wait()
	end
	mine[folder] = nil
	folder:Destroy()
end

-- Fim da perseguição: o veneno lançado contra o jogador deixa de acertar, então some.
function VenomView.chaseChanged(regionId: number?)
	if not regionId then
		for folder in mine do
			folder:Destroy()
		end
		table.clear(mine)
	end
end

return VenomView
