--!strict
-- O que o jogador ganhou sai de dentro do caixote em balões que sobem e somem. Só ele vê os dele.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CrateConfig = require(Shared:WaitForChild("Config"):WaitForChild("CrateConfig"))
local Format = require(Shared:WaitForChild("Format"))
local Types = require(Shared:WaitForChild("Types"))

local UI = script.Parent.Parent.Parent:WaitForChild("UI")
local GameSounds = require(UI:WaitForChild("GameSounds"))
local Icons = require(UI:WaitForChild("Icons"))
local Balloon = require(script.Parent.Parent:WaitForChild("Balloon"))

local BETWEEN_SECONDS = 0.6 -- [TESTAR]

local rgb = Color3.fromRGB

local CratePrizes = {}

local function getKinds(gains: Types.Gains): { Balloon.Kind }
	local kinds: { Balloon.Kind } = {}
	if gains.money then
		table.insert(kinds, {
			text = `+${Format.number(gains.money)}`,
			icon = Icons.money,
			fill = { rgb(75, 190, 85), rgb(20, 105, 55) },
			letters = { rgb(255, 255, 255), rgb(205, 255, 185) },
		})
	end
	if gains.velocidade then
		table.insert(kinds, {
			text = `+{Format.number(gains.velocidade)}`,
			icon = Icons.velocidade,
			fill = { rgb(255, 175, 60), rgb(215, 85, 25) },
			letters = { rgb(255, 255, 255), rgb(255, 240, 185) },
		})
	end
	if gains.diamonds then
		table.insert(kinds, {
			text = `+{Format.number(gains.diamonds)}`,
			icon = Icons.diamond,
			fill = { rgb(75, 185, 255), rgb(35, 85, 215) },
			letters = { rgb(255, 255, 255), rgb(195, 240, 255) },
		})
	end
	return kinds
end

local function launch(position: Vector3, size: number, kind: Balloon.Kind, side: number)
	GameSounds.play("cratePrize")
	Balloon.launch(position, size, kind, side)
end

function CratePrizes.show(position: Vector3, regionId: number, gains: Types.Gains)
	for index, kind in getKinds(gains) do
		-- O próximo sai atrás do primeiro, para o outro lado.
		task.delay((index - 1) * BETWEEN_SECONDS, launch, position, CrateConfig.sizes[regionId], kind, if index % 2 == 0 then 1 else -1)
	end
end

return CratePrizes
