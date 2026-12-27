--!strict
-- Revelação da criatura que nasceu: salto, contagem da chance, câmera de perto e roleta de qualidade. Tudo aqui é [TESTAR].
export type Result = {
	cheer: string, -- acima do nome da qualidade
	confetti: number,
	rings: number,
	punch: number, -- quanto a câmera avança no impacto, em graus de abertura
	volume: number, -- multiplica o volume do som do resultado
}
export type SoundSettings = {
	id: string,
	volume: number,
	speed: number, -- tom no começo
	endSpeed: number, -- tom no fim, nos que sobem
	skip: number, -- segundos pulados no começo do arquivo
	interval: number, -- tempo mínimo entre dois toques, em segundos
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

	-- Sons, escolhidos pelo dono. Da biblioteca oficial, menos `result`, que é de outro usuário (Agrur1i) e pode sair do ar.
	sounds = {
		appear = { id = "rbxassetid://9125635426", volume = 0.7, speed = 1, endSpeed = 1, skip = 0.15, interval = 0 }, -- a criatura salta
		count = { id = "rbxassetid://15675032796", volume = 1.2, speed = 1, endSpeed = 1.6, skip = 0, interval = 0.085 }, -- a chance sobe
		rarity = { id = "rbxassetid://9117019900", volume = 2, speed = 1.2, endSpeed = 1.2, skip = 0, interval = 0 }, -- a cor muda de raridade
		countEnd = { id = "rbxassetid://9114302017", volume = 1.2, speed = 1, endSpeed = 1, skip = 0.15, interval = 0 }, -- número final
		reel = { id = "rbxassetid://9117029050", volume = 1, speed = 0.95, endSpeed = 1.15, skip = 0.01, interval = 0.045 }, -- cada faixa
		result = { id = "rbxassetid://96659579913194", volume = 0.5, speed = 1, endSpeed = 1, skip = 0, interval = 0 }, -- a moldura fecha
	} :: { [string]: SoundSettings },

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
		["Normal"] = { cheer = "Boa!", confetti = 10, rings = 1, punch = 1, volume = 0.8 },
		["Bom"] = { cheer = "Legal!", confetti = 18, rings = 1, punch = 2, volume = 0.9 },
		["Ótimo"] = { cheer = "Muito bom!", confetti = 30, rings = 2, punch = 3, volume = 1 },
		["Perfeito"] = { cheer = "Incrível!", confetti = 50, rings = 3, punch = 5, volume = 1.15 },
		["Imaculado"] = { cheer = "Inacreditável!", confetti = 80, rings = 4, punch = 7, volume = 1.3 },
	} :: { [string]: Result },
})
