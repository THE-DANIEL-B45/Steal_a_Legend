--!strict
-- Animações do personagem do jogador. Tudo [TESTAR].
-- As de movimento são animações oficiais do Roblox. As do bastão são poses próprias, que client/World/BatPose desenha.

-- Ângulos em graus. Braços: { altura (0 = para baixo, 90 = à frente, 180 = para cima), giro (+ esquerda, - direita), torção }.
-- Resto do corpo: { inclinação (+ para trás; nas pernas, + ergue à frente), giro (+ esquerda), lado }. `hop`: studs que o corpo sobe.
export type Pose = { [string]: { number } }
-- `at`: segundos desde o começo do golpe. `ease`: como chega à pose ("out" = freia no fim, "in" = acelera).
export type Key = { at: number, ease: string?, hop: number?, pose: Pose }
-- Arco de luz: graus do começo ao fim (negativo = direita), `tilt` deita ou põe em pé.
export type Arc = { at: number, seconds: number, from: number, to: number, tilt: number, radius: number, pieces: number }
export type Motion = { keys: { Key } }
export type Swing = Motion & { arc: Arc, slam: boolean? }

local swings: { Swing } = {
	-- 1: tacada, da direita para a esquerda, com o corpo todo.
	{
		arc = { at = 0.09, seconds = 0.3, from = -95, to = 85, tilt = 12, radius = 5.2, pieces = 16 },
		keys = {
			{
				at = 0.09,
				ease = "out",
				pose = {
					LowerTorso = { -4, -30, 0 },
					UpperTorso = { 6, -48, -6 },
					Head = { 0, 62, 0 },
					RightUpperArm = { 88, -58, 0 },
					RightLowerArm = { 78, 0, 0 },
					RightHand = { -20, 0, 0 },
					LeftUpperArm = { 74, -46, 0 },
					LeftLowerArm = { 46, 0, 0 },
					LeftUpperLeg = { 34, 0, 0 },
					LeftLowerLeg = { -40, 0, 0 },
					RightUpperLeg = { -8, 0, 12 },
					RightLowerLeg = { -24, 0, 0 },
				},
			},
			{
				at = 0.145,
				ease = "in",
				pose = {
					LowerTorso = { -8, -6, 0 },
					UpperTorso = { -4, -10, 2 },
					Head = { 4, 14, 0 },
					RightUpperArm = { 86, -34, 0 },
					RightLowerArm = { 14, 0, 0 },
					RightHand = { -74, 0, 0 },
					LeftUpperArm = { 30, -14, 0 },
					LeftLowerArm = { 46, 0, 0 },
					LeftUpperLeg = { 46, 0, 0 },
					LeftLowerLeg = { -48, 0, 0 },
					RightUpperLeg = { -22, 0, 12 },
					RightLowerLeg = { -18, 0, 0 },
				},
			},
			{
				at = 0.2,
				pose = {
					LowerTorso = { -10, 26, 0 },
					UpperTorso = { -12, 48, 8 },
					Head = { 8, -56, 0 },
					RightUpperArm = { 82, 34, 0 },
					RightLowerArm = { 6, 0, 0 },
					RightHand = { -78, 0, 0 },
					LeftUpperArm = { -38, 30, 0 },
					LeftLowerArm = { 40, 0, 0 },
					LeftUpperLeg = { 48, 0, 0 },
					LeftLowerLeg = { -48, 0, 0 },
					RightUpperLeg = { -34, 0, 10 },
					RightLowerLeg = { -14, 0, 0 },
				},
			},
			{
				at = 0.36,
				ease = "out",
				pose = {
					LowerTorso = { -8, 34, 0 },
					UpperTorso = { -10, 62, 10 },
					Head = { 8, -70, 0 },
					RightUpperArm = { 92, 62, 0 },
					RightLowerArm = { 34, 0, 0 },
					RightHand = { -84, 0, 0 },
					LeftUpperArm = { -50, 34, 0 },
					LeftLowerArm = { 52, 0, 0 },
					LeftUpperLeg = { 44, 0, 0 },
					LeftLowerLeg = { -46, 0, 0 },
					RightUpperLeg = { -36, 0, 10 },
					RightLowerLeg = { -18, 0, 0 },
				},
			},
		},
	},
	-- 2: giro completo, com o bastão esticado.
	{
		arc = { at = 0.1, seconds = 0.42, from = -120, to = 220, tilt = 4, radius = 5.4, pieces = 30 },
		keys = {
			{
				at = 0.1,
				ease = "out",
				hop = -0.35,
				pose = {
					LowerTorso = { -10, -50, 0 },
					UpperTorso = { -6, -34, 0 },
					Head = { 6, 60, 0 },
					RightUpperArm = { 70, -70, 0 },
					RightLowerArm = { 60, 0, 0 },
					RightHand = { -40, 0, 0 },
					LeftUpperArm = { 76, -40, 0 },
					LeftLowerArm = { 70, 0, 0 },
					LeftUpperLeg = { 38, 0, -8 },
					LeftLowerLeg = { -62, 0, 0 },
					RightUpperLeg = { 22, 0, 10 },
					RightLowerLeg = { -56, 0, 0 },
				},
			},
			{
				at = 0.17,
				ease = "in",
				hop = 0.2,
				pose = {
					LowerTorso = { -8, 10, 0 },
					UpperTorso = { -8, -4, -4 },
					Head = { 6, 30, 0 },
					RightUpperArm = { 84, -66, 0 },
					RightLowerArm = { 8, 0, 0 },
					RightHand = { -78, 0, 0 },
					LeftUpperArm = { 80, 30, 0 },
					LeftLowerArm = { 30, 0, 0 },
					LeftUpperLeg = { 24, 0, -10 },
					LeftLowerLeg = { -38, 0, 0 },
					RightUpperLeg = { 22, 0, 14 },
					RightLowerLeg = { -72, 0, 0 },
				},
			},
			{
				at = 0.42,
				hop = 0.7,
				pose = {
					LowerTorso = { -6, 300, 0 },
					UpperTorso = { -8, 26, -8 },
					Head = { 6, 10, 0 },
					RightUpperArm = { 86, -64, 0 },
					RightLowerArm = { 4, 0, 0 },
					RightHand = { -80, 0, 0 },
					LeftUpperArm = { 80, 84, 0 },
					LeftLowerArm = { 12, 0, 0 },
					LeftUpperLeg = { 12, 0, -12 },
					LeftLowerLeg = { -20, 0, 0 },
					RightUpperLeg = { 20, 0, 16 },
					RightLowerLeg = { -84, 0, 0 },
				},
			},
			{
				at = 0.58,
				ease = "out",
				hop = -0.3,
				pose = {
					LowerTorso = { -10, 372, 0 },
					UpperTorso = { -10, 34, 0 },
					Head = { 8, -36, 0 },
					RightUpperArm = { 84, 26, 0 },
					RightLowerArm = { 20, 0, 0 },
					RightHand = { -80, 0, 0 },
					LeftUpperArm = { -30, 40, 0 },
					LeftLowerArm = { 40, 0, 0 },
					LeftUpperLeg = { 44, 0, -4 },
					LeftLowerLeg = { -60, 0, 0 },
					RightUpperLeg = { -18, 0, 10 },
					RightLowerLeg = { -30, 0, 0 },
				},
			},
		},
	},
	-- 3: salta e desce o bastão de cima, com as duas mãos.
	{
		slam = true,
		arc = { at = 0.16, seconds = 0.26, from = -115, to = 28, tilt = 90, radius = 5.4, pieces = 16 },
		keys = {
			{
				at = 0.16,
				ease = "out",
				hop = 1.7,
				pose = {
					LowerTorso = { 14, 0, 0 },
					UpperTorso = { 26, -8, 0 },
					Head = { -22, 6, 0 },
					RightUpperArm = { 186, 8, 0 },
					RightLowerArm = { 66, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 180, -14, 0 },
					LeftLowerArm = { 62, 0, 0 },
					LeftUpperLeg = { 30, 0, 0 },
					LeftLowerLeg = { -92, 0, 0 },
					RightUpperLeg = { -14, 0, 4 },
					RightLowerLeg = { -80, 0, 0 },
				},
			},
			{
				at = 0.27,
				ease = "in",
				hop = -0.7,
				pose = {
					LowerTorso = { -22, 0, 0 },
					UpperTorso = { -34, 4, 0 },
					Head = { 34, 0, 0 },
					RightUpperArm = { 72, 14, 0 },
					RightLowerArm = { 4, 0, 0 },
					RightHand = { -62, 0, 0 },
					LeftUpperArm = { 70, -18, 0 },
					LeftLowerArm = { 14, 0, 0 },
					LeftUpperLeg = { 82, 0, -6 },
					LeftLowerLeg = { -84, 0, 0 },
					RightUpperLeg = { -4, 0, 8 },
					RightLowerLeg = { -52, 0, 0 },
				},
			},
			{
				at = 0.46,
				ease = "out",
				hop = -0.6,
				pose = {
					LowerTorso = { -18, 0, 0 },
					UpperTorso = { -28, 4, 0 },
					Head = { 28, 0, 0 },
					RightUpperArm = { 66, 14, 0 },
					RightLowerArm = { 8, 0, 0 },
					RightHand = { -58, 0, 0 },
					LeftUpperArm = { 62, -16, 0 },
					LeftLowerArm = { 18, 0, 0 },
					LeftUpperLeg = { 78, 0, -6 },
					LeftLowerLeg = { -80, 0, 0 },
					RightUpperLeg = { -4, 0, 8 },
					RightLowerLeg = { -50, 0, 0 },
				},
			},
		},
	},
}

-- Defesa: o bastão atravessado na frente do rosto, com a mão esquerda segurando a outra ponta.
-- Sem quadril nem pernas, para o jogador continuar correndo enquanto defende.
local GUARD_ARMS: Pose = {
	RightUpperArm = { 80, -60, 71 },
	RightLowerArm = { 67, 0, 0 },
	RightHand = { -13, 0, 0 },
	LeftUpperArm = { 100, -14, -23 },
	LeftLowerArm = { 36, 0, 0 },
	LeftHand = { 50, 0, 0 },
}
local function guardPose(torso: number, head: number): Pose
	local pose = table.clone(GUARD_ARMS)
	pose.UpperTorso = { torso, 14, 0 }
	pose.Head = { head, -14, 0 }
	return pose
end

return table.freeze({
	-- Por pasta do script Animate, na ordem das animações dela.
	movement = {
		run = { 616117076 }, -- joelhos altos, braços dobrados e corpo inclinado
		walk = { 616122287 },
		jump = { 18537367238 }, -- cambalhota
		fall = { 616108001 },
		idle = { 18537376492, 18537371272 }, -- neutra: em pé, pés afastados, braços soltos
	} :: { [string]: { number } },

	-- Bastão apoiado no ombro, com o personagem parado ou correndo.
	carry = {
		RightUpperArm = { 38, -12, 0 },
		RightLowerArm = { 112, 0, 0 },
		RightHand = { -8, 0, 0 },
	} :: Pose,
	carrySeconds = 0.18, -- para levar o bastão ao ombro
	carryBob = 7, -- graus que o braço balança com a corrida

	swings = swings, -- tocam em sequência
	-- Levanta depressa, encolhido atrás do bastão, e segura até o fim da defesa (CombatConfig.parrySeconds).
	guard = {
		keys = {
			{ at = 0.09, ease = "out", pose = guardPose(-16, 2) },
			{ at = 0.18, ease = "out", pose = guardPose(-10, 4) },
			{ at = 0.5, pose = guardPose(-10, 4) },
		},
	} :: Motion,
	-- Defendeu: o golpe empurra o corpo para trás, e ele devolve com o bastão para a frente.
	block = {
		keys = {
			{ at = 0, pose = guardPose(-10, 4) }, -- continua da defesa, sem passar pelo ombro
			{ at = 0.05, ease = "out", pose = guardPose(14, -12) },
			{ at = 0.17, ease = "in", pose = guardPose(-24, 14) },
			{ at = 0.4, ease = "out", pose = guardPose(-16, 8) },
		},
	} :: Motion,
	swingIn = 0.05, -- segundos até a pose do golpe tomar o corpo
	swingOut = 0.22, -- e para devolvê-lo
	legsSpeed = 10, -- acima desta velocidade, em studs/s, as pernas continuam correndo durante o golpe
	hitPause = 0.07, -- o golpe trava por um instante quando acerta
})
