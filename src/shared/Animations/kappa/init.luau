--!strict
-- Gerado por tools/exportar_criatura.py a partir do .blend da artista; não edite à mão.
-- Unidades do Blender, já nos eixos do Roblox. Cada amostra: x, y, z e quaternion, em relação ao pivô pai.
return {
	pieces = { -- centro da malha em relação ao pivô, e tamanho dela; pais antes dos filhos
		{ name = "Body", center = {0,.3634,-.0541}, size = {1.0315,1.3144,1.0188} },
		{ name = "KappaHead", parent = "Body", center = {-.0101,.7766,.1087}, size = {2.8599,1.9578,2.7475} },
		{ name = "Eyelids", parent = "KappaHead", center = {0,.8191,-.8839}, size = {1.7094,.756,.3625} },
		{ name = "Hair01", parent = "KappaHead", center = {.3739,-.3745,.1045}, size = {1.561,1.7197,1.2247} },
		{ name = "Hair02", parent = "KappaHead", center = {-.3739,-.3745,.1045}, size = {1.561,1.7197,1.2247} },
		{ name = "Hair03", parent = "KappaHead", center = {-.0868,-.2532,-.161}, size = {.7639,.5012,.4515} },
		{ name = "Hair04", parent = "KappaHead", center = {.2243,-.2232,-.0841}, size = {1.3334,.9603,1.418} },
		{ name = "Hair05", parent = "KappaHead", center = {-.2243,-.2232,-.0841}, size = {1.3334,.9603,1.418} },
		{ name = "KappaIrisL", parent = "KappaHead", center = {.0363,-.0128,-.0402}, size = {.3935,.5348,.263} },
		{ name = "KappaIrisR", parent = "KappaHead", center = {-.0363,-.0128,-.0379}, size = {.3935,.5348,.2583} },
		{ name = "VictoriaRegiaRoot", parent = "KappaHead", center = {.0007,.0106,.265}, size = {3.9193,1.0494,3.1492} },
		{ name = "LegL", parent = "Body", center = {-.0076,-.0911,-.0168}, size = {.4134,.4994,.5064} },
		{ name = "LowerLegL", parent = "LegL", center = {-.0048,-.0804,.0243}, size = {.2942,.3555,.3423} },
		{ name = "FootL", parent = "LowerLegL", center = {-.0789,-.0632,-.1186}, size = {.4773,.1495,.6337} },
		{ name = "LegR", parent = "Body", center = {.0076,-.0911,-.0168}, size = {.4134,.4994,.5064} },
		{ name = "LowerLegR", parent = "LegR", center = {.0048,-.0804,.0243}, size = {.2942,.3555,.3423} },
		{ name = "FootR", parent = "LowerLegR", center = {.0789,-.0632,-.1186}, size = {.4773,.1495,.6337} },
		{ name = "Tail", parent = "Body", center = {0,.0214,.1514}, size = {1.426,.4459,.8013} },
		{ name = "UpperArmL", parent = "Body", center = {-.1964,-.064,.1149}, size = {.7241,.4847,.5771} },
		{ name = "ForearmL", parent = "UpperArmL", center = {.0992,-.1462,-.1103}, size = {.4971,.5971,.5148} },
		{ name = "HandL", parent = "ForearmL", center = {.0596,-.0606,-.0752}, size = {.2909,.2876,.3377} },
		{ name = "UpperArmR", parent = "Body", center = {.1964,-.064,.1149}, size = {.7241,.4847,.5771} },
		{ name = "ForearmR", parent = "UpperArmR", center = {-.1037,-.1462,-.1103}, size = {.4881,.5971,.5148} },
		{ name = "HandR", parent = "ForearmR", center = {-.0631,-.0606,-.0752}, size = {.2839,.2876,.3377} },
	},
	idle = require(script:WaitForChild("idle")),
	move = require(script:WaitForChild("move")),
	attack = require(script:WaitForChild("attack")),
}
