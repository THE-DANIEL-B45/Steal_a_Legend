--!strict
return table.freeze({
	refreshSeconds = 1, -- [TESTAR] quadro e pódio do mapa e placar da tela
	velocidadeIcon = "rbxassetid://98292714980053", -- no mural do mapa
	-- A partir de cada valor, o ícone e o número mudam de cor no placar da tela [TESTAR].
	incomeTiers = { 1e4, 1e6, 1e9 },
	velocidadeTiers = { 25e3, 600e3 }, -- as exigências das regiões 5 e 7
	globalSaveSeconds = 120, -- [TESTAR] entre gravações do placar global
	-- Nome cadastrado no Creator Hub: se mudar aqui, cadastrar de novo lá.
	globalStoreName = "GlobalVelocidade",
})
