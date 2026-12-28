--!strict
-- Aparência dos ovos e dos ninhos: tamanho e aura de cada raridade. As formas ficam em shared/Eggs, um arquivo
-- por região. Tudo aqui é [TESTAR].
export type Look = {
	size: number, -- no ninho e no chão; 1 = 2,8 studs de altura
	heldSize: number, -- na mão e no templo, onde há menos espaço
	-- Pedras, luz e partículas. O Neon aparece bem mais claro que o RGB.
	tone: Color3,
	motes: number, -- brilhos por segundo
	smoke: number, -- névoa colorida por segundo
	light: number, -- alcance, em studs; 0 = sem luz
	sigil: number, -- pontas da marca de luz no chão; 0 = sem marca
	beam: number, -- altura do feixe, em studs; 0 = sem feixe
}

local rgb = Color3.fromRGB

local looks: { [string]: Look } = {
	["Comum"] = { size = 1.25, heldSize = 1.05, tone = rgb(215, 220, 230), motes = 0, smoke = 0, light = 0, sigil = 0, beam = 0 },
	["Incomum"] = { size = 1.35, heldSize = 1.1, tone = rgb(40, 190, 60), motes = 2, smoke = 0, light = 0, sigil = 0, beam = 0 },
	["Raro"] = { size = 1.5, heldSize = 1.15, tone = rgb(20, 95, 235), motes = 5, smoke = 0, light = 7, sigil = 4, beam = 0 },
	["Épico"] = { size = 1.65, heldSize = 1.2, tone = rgb(135, 35, 225), motes = 9, smoke = 3, light = 10, sigil = 6, beam = 9 },
	["Lendário"] = { size = 1.72, heldSize = 1.22, tone = rgb(235, 140, 0), motes = 14, smoke = 5, light = 13, sigil = 8, beam = 20 },
	["Mítico"] = { size = 1.8, heldSize = 1.25, tone = rgb(225, 15, 50), motes = 22, smoke = 8, light = 17, sigil = 12, beam = 45 },
}

return table.freeze({
	looks = looks,
	nestHeight = 0.6, -- do chão até onde o ovo se apoia no ninho
	nestDistance = 190, -- da câmera; mais longe, o ninho sai do mundo
	auraDistance = 150, -- idem, a aura
	lightBrightness = 0.4,
	templeLight = 0.4, -- parte da luz que sobra no templo e na mão, onde muitos ovos ficam juntos
})
