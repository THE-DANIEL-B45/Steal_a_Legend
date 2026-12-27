--!strict
-- Tela com todas as chances dos ovos, lidas da configuração.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggConfig = require(ReplicatedStorage.Shared.Config.EggConfig)

local Format = require(ReplicatedStorage.Shared.Format)
local Kit = require(script.Parent.Kit)

local Odds = {}

local window: Kit.Window

local function section(title: string, note: string, list: { { id: string, multiplier: number, chance: number } })
	Kit.text(window.body, title, Kit.textSize.large)
	Kit.text(window.body, note, Kit.textSize.small)
	for _, entry in list do
		local multiplier = string.gsub(tostring(entry.multiplier), "%.", ",")
		local name = Kit.text(window.body, `{entry.id} ({multiplier}x)`, Kit.textSize.normal)
		name.TextXAlignment = Enum.TextXAlignment.Left
		local chance = Kit.text(name, Format.percent(entry.chance), Kit.textSize.normal)
		chance.TextXAlignment = Enum.TextXAlignment.Right
	end
end

function Odds.start()
	window = Kit.window("Chances")
	Kit.text(window.body, "A renda é a base da região vezes a raridade, o modificador e a qualidade.", Kit.textSize.small)
	section("Raridade", "Sorteada quando o ovo aparece no ninho.", EggConfig.rarities :: any)
	section("Modificador", "Sorteado quando o ovo aparece no ninho.", EggConfig.modifiers :: any)
	section("Qualidade", "Sorteada quando o ovo racha.", EggConfig.qualities :: any)
end

function Odds.open()
	window.open()
end

return Odds
