--!strict
-- Gerado por tools/exportar_criatura.py a partir do .blend da artista; não edite à mão.
-- Unidades do Blender, já nos eixos do Roblox. Cada amostra: x, y, z e quaternion, em relação ao pivô pai.
return {
	pieces = { -- centro da malha em relação ao pivô, e tamanho dela; pais antes dos filhos
		{ name = "Body", center = {0,-.9,.3673}, size = {1.9741,1.95,2.0104} },
		{ name = "KimonoBack", parent = "Body", center = {0,-.8913,.3657}, size = {1.6871,1.8469,1.1563} },
		{ name = "KimonoFrontL", parent = "Body", center = {-.1877,-.9074,.2025}, size = {1.0603,1.8714,.8899} },
		{ name = "KimonoFrontR", parent = "Body", center = {.1877,-.9074,.2025}, size = {1.0603,1.8714,.8899} },
		{ name = "KimonoSideL", parent = "Body", center = {-.1825,-.8912,.3638}, size = {.6569,1.8439,1.2938} },
		{ name = "KimonoSideR", parent = "Body", center = {.1825,-.8912,.3638}, size = {.6569,1.8439,1.2938} },
		{ name = "KimonoUpper", center = {0,.6,-.1538}, size = {1.1729,1.45,1.381} },
		{ name = "Head", parent = "KimonoUpper", center = {0,.3029,.3073}, size = {2.4649,3.8557,2.4355} },
		{ name = "EyebrowL", parent = "Head", center = {-.03,-.0008,.0702}, size = {.3218,.1603,.2787} },
		{ name = "EyebrowR", parent = "Head", center = {.0302,-.0008,.0696}, size = {.3219,.1603,.2788} },
		{ name = "EyelidL", parent = "Head", center = {-.0359,-.0195,.0172}, size = {.5387,.2639,.5424} },
		{ name = "EyelidR", parent = "Head", center = {.0359,-.0195,.0168}, size = {.5386,.2639,.5416} },
		{ name = "HairBack", parent = "Head", center = {0,-.3821,-.0016}, size = {2.3999,3.6412,1.2737} },
		{ name = "HairBackTips", parent = "HairBack", center = {0,-.8801,.1294}, size = {2.5049,2.3222,.6603} },
		{ name = "HairLeft", parent = "Head", center = {-.1069,-.2819,.2696}, size = {1.2224,2.0079,2.0303} },
		{ name = "HairLeftMid", parent = "Head", center = {-.4566,-.8895,.8694}, size = {1.3499,2.8479,2.587} },
		{ name = "HairRight", parent = "Head", center = {.1069,-.2819,.2696}, size = {1.2224,2.0079,2.0303} },
		{ name = "HairRightMid", parent = "Head", center = {.4566,-.8895,.8694}, size = {1.3499,2.8479,2.587} },
		{ name = "HairTipsL", parent = "Head", center = {-.4566,-.9068,.7316}, size = {1.5278,3.1702,2.343} },
		{ name = "HairTipsR", parent = "Head", center = {.4566,-.9068,.7316}, size = {1.5278,3.1702,2.343} },
		{ name = "MouthClosed", parent = "Head", center = {.0009,-.001,.0252}, size = {.1768,.0504,.074} },
		{ name = "MouthOpen", parent = "Head", center = {0,0,.0389}, size = {.165,.14,.2071} },
		{ name = "SleeveL", parent = "KimonoUpper", center = {-.1339,-.9063,-.0318}, size = {.8072,2.1375,1.3635} },
		{ name = "SleeveR", parent = "KimonoUpper", center = {.1339,-.9063,-.0318}, size = {.8072,2.1375,1.3635} },
	},
	idle = require(script:WaitForChild("idle")),
	move = require(script:WaitForChild("move")),
	attack = require(script:WaitForChild("attack")),
}
