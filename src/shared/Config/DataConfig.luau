--!strict
return table.freeze({
	storeName = "PlayerData",
	tradeStoreName = "Trades", -- o que cada troca decidiu; some quando os dois saves terminam
	version = 17, -- aumentar e migrar sempre que o formato do save mudar
	autosaveSeconds = 60, -- [TESTAR]
	maxAttempts = 5, -- [TESTAR]
	lockExpireSeconds = 180, -- [TESTAR] trava de sessão sem renovação
})
