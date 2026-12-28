--!strict
-- Criaturas com modelo 3D da artista. As outras usam os blocos de ModelShapes.
-- Cada uma precisa também do módulo de movimento em Shared/Animations, com o mesmo id.
export type CreatureMesh = {
	assetId: number, -- modelo enviado ao Roblox
	scale: number, -- studs por unidade do Blender
	slotScale: number?, -- vezes maior só no slot do templo (6 x 6 studs); não muda quem segue nem a mão
	attackEffect: "HoofStomp" | "MagicOrb" | "VenomBite" | "ClawSlash", -- módulo em client/World/AttackEffects
	transparency: { [string]: number }?, -- por peça
}

return {
	fada = {
		assetId = 133535091303237,
		scale = 2.8, -- [TESTAR] uns 4 studs de altura, como as outras criaturas
		attackEffect = "MagicOrb",
		transparency = { WingLeft = 0.1, WingRight = 0.1 },
	},
	centauro = {
		assetId = 121865049482454,
		scale = 0.7, -- [TESTAR] uns 5 studs de altura
		slotScale = 1.35, -- [TESTAR] 6,7 studs na base: um pouco maior que o jogador
		attackEffect = "HoofStomp",
	},
	basilisco = {
		assetId = 84560655834896,
		scale = 0.95, -- [TESTAR] uns 5 studs de altura
		attackEffect = "VenomBite",
	},
	manticora = {
		assetId = 125613687616207,
		scale = 0.85, -- [TESTAR] uns 4 studs de altura e 7 de comprimento, com a cauda
		attackEffect = "ClawSlash",
	},
} :: { [string]: CreatureMesh }
