--!strict
-- A placa em cima de cada caixote (client/World/Crates/CrateSign): eles se confundiam com o cenário.
return table.freeze({
	text = "Break this crate!",
	icon = "rbxassetid://79800053259788", -- martelo
	gap = 0.8, -- [TESTAR] studs entre o ponto mais alto do caixote e a seta
	maxDistance = 200, -- [TESTAR] studs da câmera; mais longe, a placa some
	-- Tamanho na tela
	maxWidth = 290, -- [TESTAR] pixels
	screenShare = 0.25, -- [TESTAR] largura máxima, em parte da tela
	fullDistance = 40, -- [TESTAR] studs da câmera: a partir daqui, encolhe
	minScale = 0.45, -- [TESTAR] nunca fica menor que esta parte do tamanho máximo
	top = 0.13, -- não sobe mais que isto, para não cobrir os avisos do alto
})
