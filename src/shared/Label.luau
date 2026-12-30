--!strict
-- Nome na tela, em inglês, de cada raridade, modificador e qualidade.
-- No código e no save eles são as palavras em português ("Comum", "Divino"...): nunca as traduza lá, ou o jogador perde o que tem.
local NAMES: { [string]: string } = {
	["Comum"] = "Common",
	["Incomum"] = "Uncommon",
	["Raro"] = "Rare",
	["Épico"] = "Epic",
	["Lendário"] = "Legendary",
	["Mítico"] = "Mythic",
	["Exclusiva"] = "Exclusive",

	["Nenhum"] = "None",
	["Secreto"] = "Secret",
	["Diamante"] = "Diamond",
	["Cósmico"] = "Cosmic",
	["Divino"] = "Divine",

	["Normal"] = "Normal",
	["Bom"] = "Good",
	["Ótimo"] = "Great",
	["Perfeito"] = "Perfect",
	["Imaculado"] = "Flawless",
}

local Label = {}

function Label.of(id: string): string
	return NAMES[id] or id
end

function Label.egg(rarity: string): string
	return `{Label.of(rarity)} Egg`
end

return table.freeze(Label)
