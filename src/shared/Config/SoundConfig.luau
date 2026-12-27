--!strict
-- Sons do jogo, escolhidos pelo dono. Todos da biblioteca oficial (Roblox e Pro Sound Effects), menos `hatchResult`.
-- Outro som da lista, `delay` segundos depois. `speed` troca o tom dele.
export type Layer = { sound: string, delay: number, speed: number? }
export type Settings = {
	id: string,
	volume: number,
	speed: number?, -- tom; 1 = normal
	endSpeed: number?, -- tom no fim, nos que sobem ou variam
	skip: number?, -- segundos pulados no começo do arquivo
	interval: number?, -- tempo mínimo entre dois toques, em segundos
	voices: number?, -- quantos toques podem soar ao mesmo tempo
	also: { Layer }?, -- tocam junto
}

local BELL = "rbxassetid://17208361335"
local COINS = "rbxassetid://9113849651"
local FANFARE = "rbxassetid://15675043410"

return table.freeze({
	stepSeconds = 0.3, -- entre os passos de quem corre na esteira

	sounds = {
		button = { id = "rbxassetid://10066931761", volume = 1, interval = 0.05, voices = 4 }, -- qualquer botão da interface
		offline = { id = BELL, volume = 0.5, also = { { sound = "coins", delay = 0 } } }, -- resgate ao voltar ao jogo
		coins = { id = COINS, volume = 0.4 },
		claim = { id = BELL, volume = 0.6 }, -- Índice, Diário e Recompensas
		purchase = { id = "rbxassetid://10066947742", volume = 1.2 }, -- loja de Robux e amuletos
		collect = { id = COINS, volume = 0.5 }, -- subiu no botão de coletar
		step = { id = "rbxassetid://9114523345", volume = 0.8, speed = 0.97, endSpeed = 1.1, interval = 0.1, voices = 4 }, -- esteira
		upgrade = { id = "rbxassetid://9120798134", volume = 0.35, also = { { sound = "upgradeBell", delay = 0.12 } } }, -- templo e esteira
		upgradeBell = { id = BELL, volume = 0.5, speed = 1.2 },
		sell = { id = "rbxassetid://9113849445", volume = 2.4, speed = 1.2 },
		fuse = { id = "rbxassetid://9125640290", volume = 1.1 }, -- no clarão da máquina

		-- Rebirth: três notas iguais e um acorde mais agudo, com um sino por cima.
		rebirth = {
			id = FANFARE,
			volume = 0.5,
			also = {
				{ sound = "fanfare", delay = 0.16 },
				{ sound = "fanfare", delay = 0.32 },
				{ sound = "fanfare", delay = 0.52, speed = 1.335 },
				{ sound = "fanfare", delay = 0.52, speed = 1.682 },
				{ sound = "fanfare", delay = 0.52, speed = 2 },
				{ sound = "fanfareBell", delay = 0.55 },
			},
		},
		fanfare = { id = FANFARE, volume = 0.5, voices = 5 },
		fanfareBell = { id = "rbxassetid://9126073318", volume = 1.2, speed = 0.75, skip = 0.12 },

		-- Revelação da criatura
		hatchAppear = { id = "rbxassetid://9125635426", volume = 0.7, skip = 0.15 }, -- a criatura salta
		hatchCount = { id = "rbxassetid://15675032796", volume = 1.2, endSpeed = 1.6, interval = 0.085, voices = 4 }, -- a chance sobe
		hatchRarity = { id = "rbxassetid://9117019900", volume = 2, speed = 1.2 }, -- a cor muda de raridade
		hatchCountEnd = { id = "rbxassetid://9114302017", volume = 1.2, skip = 0.15 }, -- número final
		hatchReel = { id = "rbxassetid://9117029050", volume = 1, speed = 0.95, endSpeed = 1.15, skip = 0.01, interval = 0.045, voices = 4 }, -- cada faixa
		hatchResult = { id = "rbxassetid://96659579913194", volume = 0.5 }, -- a moldura fecha. De outro usuário (Agrur1i): pode sair do ar
	} :: { [string]: Settings },

	-- No mundo: quem está perto também ouve, mais baixo com a distância.
	world = {
		crateHit = { id = "rbxassetid://9126267639", volume = 1.1, speed = 0.95, endSpeed = 1.08 },
		crateBreak = { id = "rbxassetid://9120801590", volume = 0.8 },
	} :: { [string]: Settings },
})
