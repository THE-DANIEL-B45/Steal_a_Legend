--!strict
-- Revelação da criatura que nasceu: salto, contagem da chance, câmera de perto e roleta de qualidade. Tudo aqui é [TESTAR].
export type Result = {
	cheer: string, -- acima do nome da qualidade
	confetti: number,
	rings: number,
	punch: number, -- quanto a câmera avança no impacto, em graus de abertura
}

return table.freeze({
	maxDistance = 45, -- studs até o slot; mais longe, mostra só a janela

	-- Salto e giro em cima do slot.
	popSeconds = 0.55,
	startScale = 0.1,
	overshoot = 2.2, -- força do salto (Back Out)
	lift = 1.6, -- studs acima do slot
	turns = 4, -- voltas até a contagem acabar
	-- A contagem dura mais para as criaturas raras.
	countBaseSeconds = 1.1,
	countSecondsPerDigit = 0.4, -- a cada zero a mais na chance
	countMaxSeconds = 3.6,
	countHoldSeconds = 0.55, -- parado no número final

	-- Câmera.
	cameraSeconds = 0.75,
	returnSeconds = 0.55,
	fieldOfView = 50,
	facingDegrees = 22, -- a criatura fica virada um pouco para a roleta

	-- Roleta.
	reelSeconds = 4.6,
	reelLaps = 6, -- vezes que a lista passa inteira
	skipSeconds = 0.35, -- o que resta do giro depois de apertar Pular
	resultSeconds = 2.8, -- resultado na tela antes de fechar sozinha

	-- "Tchim" da moldura fechando na qualidade: os dois tocam juntos.
	lockSounds = {
		{ id = "rbxassetid://9120101200", volume = 0.7, speed = 1.1 },
		{ id = "rbxassetid://9116687128", volume = 0.45, speed = 1.5 },
	},

	-- Imagens da roleta, desenhadas por tools/desenhar_roleta.mjs. O anel e o brilho são brancos: o jogo pinta.
	strips = {
		["Normal"] = "rbxassetid://131655984523205",
		["Bom"] = "rbxassetid://76085829657544",
		["Ótimo"] = "rbxassetid://96014724088895",
		["Perfeito"] = "rbxassetid://106589443796873",
		["Imaculado"] = "rbxassetid://84610128303364",
	} :: { [string]: string },
	images = {
		ring = "rbxassetid://107247606366978",
		sparkle = "rbxassetid://81496727605514",
		arrow = "rbxassetid://85034926872488",
	},

	results = {
		["Normal"] = { cheer = "Boa!", confetti = 10, rings = 1, punch = 1 },
		["Bom"] = { cheer = "Legal!", confetti = 18, rings = 1, punch = 2 },
		["Ótimo"] = { cheer = "Muito bom!", confetti = 30, rings = 2, punch = 3 },
		["Perfeito"] = { cheer = "Incrível!", confetti = 50, rings = 3, punch = 5 },
		["Imaculado"] = { cheer = "Inacreditável!", confetti = 80, rings = 4, punch = 7 },
	} :: { [string]: Result },
})
