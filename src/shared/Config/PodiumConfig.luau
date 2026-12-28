--!strict
-- Pódio dos três maiores velocistas: pilares gregos (server/World/PodiumPillars) e a pose de cada avatar, com o
-- objeto na mão direita (client/World/PodiumView). Tudo [TESTAR].
local AnimationConfig = require(script.Parent.AnimationConfig)

local rgb = Color3.fromRGB

-- `at`: segundos desde o começo da sequência, que se repete. Os ângulos seguem as regras de AnimationConfig.
export type Key = { at: number, pose: AnimationConfig.Pose }
export type Metal = { base: Color3, light: Color3, dark: Color3 }
export type Place = {
	x: number, -- a partir do meio do pódio
	height: number, -- do chão até onde o avatar pisa
	metal: Metal,
	name: Color3,
	item: "bolt" | "cup" | "coin",
	seconds: number, -- duração da sequência
	stance: AnimationConfig.Pose, -- quadril e pernas, sempre iguais, para os pés não escorregarem
	keys: { Key },
}

local places: { Place } = {
	-- 1º: ouro. Prepara o arremesso do raio, como Zeus.
	{
		x = 0,
		height = 9.4,
		metal = { base = rgb(245, 182, 44), light = rgb(255, 218, 104), dark = rgb(196, 126, 22) },
		name = rgb(255, 205, 70),
		item = "bolt",
		seconds = 6.4,
		stance = {
			LowerTorso = { 0, -24, 0 },
			LeftUpperLeg = { 34, 14, -8 },
			LeftLowerLeg = { -38, 0, 0 },
			LeftFoot = { 6, 0, 0 },
			RightUpperLeg = { -20, -16, 12 },
			RightLowerLeg = { -14, 0, 0 },
			RightFoot = { 30, 0, -8 },
		},
		keys = {
			{
				at = 0,
				pose = {
					UpperTorso = { 6, -20, -4 },
					Head = { -4, 42, 0 },
					RightUpperArm = { 104, -72, 0 },
					RightLowerArm = { 78, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 92, 44, 0 },
					LeftLowerArm = { 8, 0, 0 },
					LeftHand = { 14, 0, 0 },
				},
			},
			{ -- recua mais
				at = 3.2,
				pose = {
					UpperTorso = { 12, -34, -6 },
					Head = { -8, 54, 0 },
					RightUpperArm = { 112, -84, 0 },
					RightLowerArm = { 86, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 100, 56, 0 },
					LeftLowerArm = { 4, 0, 0 },
					LeftHand = { 18, 0, 0 },
				},
			},
			{ -- ameaça lançar
				at = 3.75,
				pose = {
					UpperTorso = { -8, 4, 2 },
					Head = { 6, 20, 0 },
					RightUpperArm = { 118, -44, 0 },
					RightLowerArm = { 62, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 62, 40, 0 },
					LeftLowerArm = { 34, 0, 0 },
					LeftHand = { 0, 0, 0 },
				},
			},
			{
				at = 4.5,
				pose = {
					UpperTorso = { -6, 2, 2 },
					Head = { 4, 22, 0 },
					RightUpperArm = { 116, -46, 0 },
					RightLowerArm = { 64, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 64, 40, 0 },
					LeftLowerArm = { 32, 0, 0 },
					LeftHand = { 0, 0, 0 },
				},
			},
		},
	},
	-- 2º: prata. Mão na cintura, queixo erguido e um cálice de vinho.
	{
		x = -7.6,
		height = 7.7,
		metal = { base = rgb(196, 204, 218), light = rgb(238, 243, 250), dark = rgb(138, 148, 168) },
		name = rgb(215, 220, 230),
		item = "cup",
		seconds = 9,
		stance = {
			LowerTorso = { 0, 10, 4 },
			LeftUpperLeg = { 14, 22, -10 },
			LeftLowerLeg = { -14, 0, 0 },
			RightUpperLeg = { 0, 0, 0 },
		},
		keys = {
			{
				at = 0,
				pose = {
					UpperTorso = { 6, 6, -6 },
					Head = { 14, 16, 6 },
					RightUpperArm = { 34, -34, 0 },
					RightLowerArm = { 92, 0, 0 },
					RightHand = { -36, 0, 0 },
					LeftUpperArm = { 48, 100, 180 },
					LeftLowerArm = { 98, 0, 0 },
					LeftHand = { 0, 0, 0 },
				},
			},
			{ -- olha de cima, para o outro lado
				at = 3,
				pose = {
					UpperTorso = { 8, -4, -4 },
					Head = { 16, -30, -6 },
					RightUpperArm = { 38, -44, 0 },
					RightLowerArm = { 84, 0, 0 },
					RightHand = { -32, 0, 0 },
					LeftUpperArm = { 48, 96, 180 },
					LeftLowerArm = { 98, 0, 0 },
					LeftHand = { 0, 0, 0 },
				},
			},
			{ -- leva o cálice à boca
				at = 5,
				pose = {
					UpperTorso = { 8, 2, -4 },
					Head = { 10, -8, 0 },
					RightUpperArm = { 66, 8, 0 },
					RightLowerArm = { 118, 0, 0 },
					RightHand = { -58, 0, 0 },
					LeftUpperArm = { 48, 100, 180 },
					LeftLowerArm = { 98, 0, 0 },
					LeftHand = { 0, 0, 0 },
				},
			},
			{
				at = 6.2,
				pose = {
					UpperTorso = { 11, 2, -4 },
					Head = { 22, -8, 0 },
					RightUpperArm = { 72, 8, 0 },
					RightLowerArm = { 120, 0, 0 },
					RightHand = { -44, 0, 0 },
					LeftUpperArm = { 48, 100, 180 },
					LeftLowerArm = { 98, 0, 0 },
					LeftHand = { 0, 0, 0 },
				},
			},
		},
	},
	-- 3º: bronze. Curvado sobre a moeda, desconfiado de todo mundo.
	{
		x = 7.6,
		height = 6.3,
		metal = { base = rgb(198, 118, 62), light = rgb(232, 158, 98), dark = rgb(138, 74, 36) },
		name = rgb(225, 150, 90),
		item = "coin",
		seconds = 8,
		stance = {
			LowerTorso = { -8, 0, 0 },
			LeftUpperLeg = { 34, 14, -10 },
			LeftLowerLeg = { -44, 0, 0 },
			LeftFoot = { 18, 0, 6 },
			RightUpperLeg = { 34, -14, 10 },
			RightLowerLeg = { -44, 0, 0 },
			RightFoot = { 18, 0, -6 },
		},
		keys = {
			{ -- admira a moeda
				at = 0,
				pose = {
					UpperTorso = { -18, 0, 0 },
					Head = { 14, -6, 8 },
					RightUpperArm = { 74, 4, 0 },
					RightLowerArm = { 82, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 62, -8, 0 },
					LeftLowerArm = { 84, 0, 0 },
					LeftHand = { -20, 0, 0 },
				},
			},
			{
				at = 2.6,
				pose = {
					UpperTorso = { -22, -4, 0 },
					Head = { 12, -4, -8 },
					RightUpperArm = { 78, 10, 0 },
					RightLowerArm = { 92, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 66, -16, 0 },
					LeftLowerArm = { 88, 0, 0 },
					LeftHand = { -34, 0, 0 },
				},
			},
			{ -- esconde junto ao peito e olha para um lado
				at = 3.4,
				pose = {
					UpperTorso = { -24, 10, 0 },
					Head = { 18, 52, 0 },
					RightUpperArm = { 44, 14, 0 },
					RightLowerArm = { 112, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 48, -20, 0 },
					LeftLowerArm = { 104, 0, 0 },
					LeftHand = { -30, 0, 0 },
				},
			},
			{
				at = 4.6,
				pose = {
					UpperTorso = { -24, 10, 0 },
					Head = { 18, 54, 0 },
					RightUpperArm = { 44, 14, 0 },
					RightLowerArm = { 112, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 48, -20, 0 },
					LeftLowerArm = { 104, 0, 0 },
					LeftHand = { -30, 0, 0 },
				},
			},
			{ -- e para o outro
				at = 5.2,
				pose = {
					UpperTorso = { -24, -12, 0 },
					Head = { 18, -52, 0 },
					RightUpperArm = { 44, 16, 0 },
					RightLowerArm = { 112, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 48, -22, 0 },
					LeftLowerArm = { 104, 0, 0 },
					LeftHand = { -30, 0, 0 },
				},
			},
			{
				at = 6.4,
				pose = {
					UpperTorso = { -24, -12, 0 },
					Head = { 18, -54, 0 },
					RightUpperArm = { 44, 16, 0 },
					RightLowerArm = { 112, 0, 0 },
					RightHand = { 0, 0, 0 },
					LeftUpperArm = { 48, -22, 0 },
					LeftLowerArm = { 104, 0, 0 },
					LeftHand = { -30, 0, 0 },
				},
			},
		},
	},
}

return table.freeze({
	tag = "PodiumAvatar", -- o avatar também leva o atributo Place
	places = places,
	breath = { degrees = 1.6, seconds = 3.2 },
	animateDistance = 160, -- studs da câmera; mais longe, a pose fica parada
	marble = { base = rgb(236, 229, 212), light = rgb(250, 246, 236), dark = rgb(204, 194, 172) },
})
