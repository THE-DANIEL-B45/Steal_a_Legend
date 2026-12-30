--!strict
-- Gerado por tools/exportar_criatura.py a partir do .blend da artista; não edite à mão.
-- Unidades do Blender, já nos eixos do Roblox. Cada amostra: x, y, z e quaternion, em relação ao pivô pai.
return {
	pieces = { -- centro da malha em relação ao pivô, e tamanho dela; pais antes dos filhos
		{ name = "Body", center = {-.0858,.293,-.0406}, size = {2.6137,.586,2.6247} },
		{ name = "Tentacle02", parent = "Body", center = {-.0974,.0869,-.0531}, size = {2.4366,.9887,2.4408} },
		{ name = "Tentacle03", parent = "Tentacle02", center = {-.0875,-.1947,-.0466}, size = {2.2355,1.286,2.2396} },
		{ name = "Tentacle04", parent = "Tentacle03", center = {-.0752,-.1888,-.0381}, size = {2.0408,1.2692,2.0453} },
		{ name = "Tentacle05", parent = "Tentacle04", center = {-.0562,-.1359,-.0256}, size = {1.8526,1.2013,1.8546} },
		{ name = "Tentacle06", parent = "Tentacle05", center = {-.0447,-.0775,-.0186}, size = {1.661,1.1083,1.6647} },
		{ name = "Tentacle07", parent = "Tentacle06", center = {-.0376,-.0506,-.0139}, size = {1.4849,1.0707,1.4883} },
		{ name = "Tentacle08", parent = "Tentacle07", center = {-.0345,-.0445,-.0134}, size = {1.3151,.9788,1.3179} },
		{ name = "Tentacle09", parent = "Tentacle08", center = {-.0306,-.0171,-.012}, size = {1.1566,.9032,1.1589} },
		{ name = "Tentacle10", parent = "Tentacle09", center = {-.0274,-.0054,-.0111}, size = {.9987,.7975,1} },
		{ name = "Tentacle11", parent = "Tentacle10", center = {-.0256,.0312,-.0117}, size = {.8413,.7323,.8424} },
		{ name = "Tentacle12", parent = "Tentacle11", center = {-.0245,.0725,-.0123}, size = {.6852,.6678,.6861} },
		{ name = "Tentacle13", parent = "Tentacle12", center = {-.0207,.0942,-.0111}, size = {.5257,.6027,.5265} },
		{ name = "Tentacle14", parent = "Tentacle13", center = {-.0149,.1177,-.0079}, size = {.3543,.5191,.356} },
	},
	idle = require(script:WaitForChild("idle")),
	grab = require(script:WaitForChild("grab")),
}
