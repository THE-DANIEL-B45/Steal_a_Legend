--!strict
-- Gerado por tools/exportar_criatura.py a partir do .blend da artista; não edite à mão.
-- Unidades do Blender, já nos eixos do Roblox. Cada amostra: x, y, z e quaternion, em relação ao pivô pai.
return {
	pieces = { -- centro da malha em relação ao pivô, e tamanho dela; pais antes dos filhos
		{ name = "Body", center = {0,.2739,.7102}, size = {2.9535,2.4493,1.6297} },
		{ name = "Head", parent = "Body", center = {.0015,.4062,-.9787}, size = {2.0578,1.7795,1.9575} },
		{ name = "Eyelids", parent = "Head", center = {.0001,.1258,-.8682}, size = {1.9276,.2915,.372} },
		{ name = "JawLower", parent = "Head", center = {0,-.5863,-.4286}, size = {1.998,1.1764,1.1812} },
		{ name = "PectoralFinL", parent = "Body", center = {-.2123,-.2499,.6024}, size = {.9261,1.1041,2.1498} },
		{ name = "PectoralFinTipL", parent = "PectoralFinL", center = {-.4809,-.3638,.432}, size = {1.1441,1.1085,1.512} },
		{ name = "PectoralFinR", parent = "Body", center = {.2123,-.2499,.5941}, size = {.9261,1.1041,2.1332} },
		{ name = "PectoralFinTipR", parent = "PectoralFinR", center = {.4809,-.3638,.432}, size = {1.1441,1.1085,1.512} },
		{ name = "Spine02", parent = "Body", center = {-.0019,-.1242,.7191}, size = {2.4334,2.7489,1.8067} },
		{ name = "DorsalFin", parent = "Spine02", center = {0,.81,.081}, size = {.4092,1.62,1.323} },
		{ name = "Spine03", parent = "Spine02", center = {-.0145,.2087,.4257}, size = {2.0815,2.2013,1.1804} },
		{ name = "Tail01", parent = "Spine03", center = {0,.0814,.275}, size = {1.6646,1.4498,.9071} },
		{ name = "AnalFin", parent = "Tail01", center = {0,-.1193,.0481}, size = {.2025,.6795,.6598} },
		{ name = "PelvicFinL", parent = "Tail01", center = {-.1827,-.1873,.351}, size = {.5526,.6514,1.296} },
		{ name = "PelvicFinR", parent = "Tail01", center = {.1827,-.1873,.351}, size = {.5526,.6514,1.296} },
		{ name = "Tail02", parent = "Tail01", center = {0,.0692,.5945}, size = {1.0289,1.6518,1.5163} },
		{ name = "Tail03", parent = "Tail02", center = {.0042,.0446,.2992}, size = {.6238,.7045,.9014} },
		{ name = "Tail04", parent = "Tail03", center = {-.0002,.1732,.3721}, size = {.5377,.7743,1.0193} },
		{ name = "TailFinLower", parent = "Tail04", center = {-.0002,-.432,.4995}, size = {.3957,1.08,1.485} },
		{ name = "TailFinUpper", parent = "Tail04", center = {0,.5124,.5433}, size = {.4266,1.2432,1.5727} },
		{ name = "TailFinUpperTip", parent = "TailFinUpper", center = {.0005,.3375,.2903}, size = {.3157,.999,1.2555} },
	},
	idle = require(script:WaitForChild("idle")),
	move = require(script:WaitForChild("move")),
	attack = require(script:WaitForChild("attack")),
}
