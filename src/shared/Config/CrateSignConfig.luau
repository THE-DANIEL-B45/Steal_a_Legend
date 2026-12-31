--!strict
-- A placa em cima de cada caixote (client/World/Crates/CrateSign): eles se confundiam com o cenário.
return table.freeze({
	text = "Break this crate!",
	icon = "rbxassetid://79800053259788", -- martelo
	gap = 0.8, -- [TESTAR] studs entre o ponto mais alto do caixote e a seta
	maxDistance = 90, -- [TESTAR] studs da câmera; mais longe, a placa some. Uma região tem 144
	keepShare = 0.8, -- a placa só passa para outro caixote se ele estiver a menos que esta parte da distância do atual
	-- Tamanho na tela
	maxWidth = 210, -- [TESTAR] pixels
	screenShare = 0.2, -- [TESTAR] largura máxima, em parte da tela
	fullDistance = 40, -- [TESTAR] studs da câmera: a partir daqui, encolhe
	minScale = 0.6, -- [TESTAR] nunca fica menor que esta parte do tamanho máximo
	top = 0.13, -- não sobe mais que isto, para não cobrir os avisos do alto
})
