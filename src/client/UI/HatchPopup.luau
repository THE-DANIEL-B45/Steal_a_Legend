--!strict
-- Janela com a criatura ganha: prêmios, que vão para a mochila, e quem nasce longe do jogador.
-- As que nascem em um slot perto dele têm a revelação (World/HatchShow).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Formulas = require(ReplicatedStorage.Shared.Formulas)
local Types = require(ReplicatedStorage.Shared.Types)

local Format = require(ReplicatedStorage.Shared.Format)
local ItemText = require(ReplicatedStorage.Shared.ItemText)
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)

local HatchPopup = {}

local window: Kit.Window

function HatchPopup.start()
	window = Kit.window("Nova criatura!", { icon = Icons.creatures, theme = "orange" })
end

function HatchPopup.show(creature: Types.Creature, isNew: boolean)
	local income = Formulas.incomePerSecond(creature.regionId, creature.rarity, creature.modifier, creature.quality)
	Kit.clear(window.body)
	Kit.text(window.body, ItemText.title(creature), Kit.textSize.large)
	if isNew then
		Kit.text(window.body, "Nova no Índice!", Kit.textSize.normal).TextColor3 = Kit.colors.bonus
	end
	Kit.text(window.body, `Raridade: {ItemText.rarity(creature.creatureId, creature.rarity)}`, Kit.textSize.normal)
	Kit.text(window.body, `Qualidade: {creature.quality}`, Kit.textSize.normal)
	Kit.text(window.body, `Modificador: {creature.modifier}`, Kit.textSize.normal)
	local incomeLabel = Kit.text(window.body, `Renda: ${Format.number(income)}/s`, Kit.textSize.normal)
	incomeLabel.TextColor3 = Kit.colors.money
	Kit.text(window.body, `Dano: {Format.number(Formulas.creatureDamage(creature))}`, Kit.textSize.normal)
	Kit.button(window.body, "Continuar", UDim2.new(1, 0, 0, 52), Kit.colors.button, window.close)
	window.open()
end

return HatchPopup
