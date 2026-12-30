--!strict
-- Gerado por tools/exportar_criatura.py a partir do .blend da artista; não edite à mão.
-- Unidades do Blender, já nos eixos do Roblox. Cada amostra: x, y, z e quaternion, em relação ao pivô pai.
return {
	pieces = { -- centro da malha em relação ao pivô, e tamanho dela; pais antes dos filhos
		{ name = "Body", center = {-.0025,1.1673,0}, size = {3.0062,2.3345,2.7427} },
		{ name = "Leaf01", parent = "Body", center = {-.3377,-.161,.3483}, size = {.8425,.6372,.8673} },
		{ name = "Leaf02", parent = "Body", center = {.2654,-.2652,.0369}, size = {.7112,.7115,.353} },
		{ name = "Leaf03", parent = "Body", center = {.2832,.1302,.1166}, size = {.7676,.4684,.3648} },
		{ name = "TailBase", parent = "Body", center = {-.1374,0,.2496}, size = {1.0433,1.1931,.8938} },
		{ name = "Tail01", parent = "TailBase", center = {-.113,.0578,.216}, size = {1.2624,1.3396,1.0643} },
		{ name = "Tail02", parent = "Tail01", center = {-.1012,.0604,.1635}, size = {1.3351,1.4477,1.1741} },
		{ name = "Tail03", parent = "Tail02", center = {-.0915,.0511,.1458}, size = {1.3869,1.4738,1.3107} },
		{ name = "Tail04", parent = "Tail03", center = {-.0805,.0463,.0984}, size = {1.4,1.3859,1.41} },
		{ name = "Tail05", parent = "Tail04", center = {-.0802,.015,.0704}, size = {1.4236,1.2122,1.4457} },
		{ name = "TailTip", parent = "Tail05", center = {-.015,.0666,.0085}, size = {1.3528,1.196,1.357} },
		{ name = "TanukiUpperBody", parent = "Body", center = {0,-.0345,-.162}, size = {2.2107,1.104,2.3092} },
		{ name = "BowCenter", parent = "TanukiUpperBody", center = {0,0,-.1093}, size = {.276,.368,.2645} },
		{ name = "BowLeft", parent = "BowCenter", center = {-.2415,-.0862,-.0405}, size = {.529,.7245,.3799} },
		{ name = "BowRight", parent = "BowCenter", center = {.2415,-.0862,-.0405}, size = {.529,.7245,.3799} },
		{ name = "TanukiHead", parent = "TanukiUpperBody", center = {0,.851,-.0683}, size = {3.013,1.771,2.1145} },
		{ name = "Eyelids", parent = "TanukiHead", center = {.001,.8066,-1.0506}, size = {1.5451,.4713,.26} },
		{ name = "LidHat", parent = "TanukiHead", center = {-.0055,.2123,.005}, size = {2.428,1.7179,2.2558} },
		{ name = "LidLeaf", parent = "LidHat", center = {-.3349,.2487,.2597}, size = {.8481,.6399,.6767} },
		{ name = "TanukiEarL", parent = "TanukiHead", center = {-.1873,.23,.0307}, size = {.7825,.8461,.4731} },
		{ name = "TanukiEarR", parent = "TanukiHead", center = {.1873,.23,.0307}, size = {.7825,.8461,.4731} },
		{ name = "TanukiMuzzle", parent = "TanukiHead", center = {0,-.023,.0234}, size = {.966,.7986,.9208} },
		{ name = "TanukiPawL", parent = "TanukiUpperBody", center = {.0223,-.0258,-.0652}, size = {.5661,.4604,.9592} },
		{ name = "TanukiPawR", parent = "TanukiUpperBody", center = {-.0251,-.0258,-.0652}, size = {.5605,.4604,.9592} },
	},
	idle = require(script:WaitForChild("idle")),
	move = require(script:WaitForChild("move")),
	attack = require(script:WaitForChild("attack")),
}
